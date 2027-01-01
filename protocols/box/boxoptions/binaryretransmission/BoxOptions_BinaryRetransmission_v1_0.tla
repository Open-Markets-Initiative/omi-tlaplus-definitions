--------------- MODULE BoxOptions_BinaryRetransmission_v1_0 ----------------
(***************************************************************************)
(* Box Options Market Binary Retransmission v1.0                           *)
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
(* Login Message: 32 bytes                                                 *)
(***************************************************************************)

LoginMessage ==
    [ user     : Sample(16),
      password : Sample(16) ]

EncodeLoginMessage(message) ==
    message.user
        \o message.password

DecodeLoginMessage(bytes) ==
    LET user == ReadBytes(bytes, 16) IN IF ~user.ok THEN Fail ELSE
    LET password == ReadBytes(user.rest, 16) IN IF ~password.ok THEN Fail ELSE
    Ok([ user     |-> user.value,
         password |-> password.value ], password.rest)

ZeroLoginMessage ==
    [ user     |-> [i \in 1 .. 16 |-> 0],
      password |-> [i \in 1 .. 16 |-> 0] ]

(* Login Message at zero, then each field in turn at the values it is checked at *)
CheckedLoginMessage ==
    { ZeroLoginMessage }
        \cup { [ZeroLoginMessage EXCEPT !.user = one] : one \in Sample(16) }
        \cup { [ZeroLoginMessage EXCEPT !.password = one] : one \in Sample(16) }

(***************************************************************************)
(* Retransmission Request Message: 24 bytes                                *)
(***************************************************************************)

RetransmissionRequestMessage ==
    [ lineName                   : Sample(1),
      filler7                    : Sample(7),
      startMessageSequenceNumber : Sample(8),
      endMessageSequenceNumber   : Sample(8) ]

EncodeRetransmissionRequestMessage(message) ==
    message.lineName
        \o message.filler7
        \o message.startMessageSequenceNumber
        \o message.endMessageSequenceNumber

DecodeRetransmissionRequestMessage(bytes) ==
    LET lineName == ReadBytes(bytes, 1) IN IF ~lineName.ok THEN Fail ELSE
    LET filler7 == ReadBytes(lineName.rest, 7) IN IF ~filler7.ok THEN Fail ELSE
    LET startMessageSequenceNumber == ReadBytes(filler7.rest, 8) IN IF ~startMessageSequenceNumber.ok THEN Fail ELSE
    LET endMessageSequenceNumber == ReadBytes(startMessageSequenceNumber.rest, 8) IN IF ~endMessageSequenceNumber.ok THEN Fail ELSE
    Ok([ lineName                   |-> lineName.value,
         filler7                    |-> filler7.value,
         startMessageSequenceNumber |-> startMessageSequenceNumber.value,
         endMessageSequenceNumber   |-> endMessageSequenceNumber.value ], endMessageSequenceNumber.rest)

ZeroRetransmissionRequestMessage ==
    [ lineName                   |-> [i \in 1 .. 1 |-> 0],
      filler7                    |-> [i \in 1 .. 7 |-> 0],
      startMessageSequenceNumber |-> [i \in 1 .. 8 |-> 0],
      endMessageSequenceNumber   |-> [i \in 1 .. 8 |-> 0] ]

(* Retransmission Request Message at zero, then each field in turn at the values it is checked at *)
CheckedRetransmissionRequestMessage ==
    { ZeroRetransmissionRequestMessage }
        \cup { [ZeroRetransmissionRequestMessage EXCEPT !.lineName = one] : one \in Sample(1) }
        \cup { [ZeroRetransmissionRequestMessage EXCEPT !.filler7 = one] : one \in Sample(7) }
        \cup { [ZeroRetransmissionRequestMessage EXCEPT !.startMessageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroRetransmissionRequestMessage EXCEPT !.endMessageSequenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Line: 16 bytes                                                          *)
(***************************************************************************)

Line ==
    [ lineName                  : Sample(1),
      filler7                   : Sample(7),
      lastMessageSequenceNumber : Sample(8) ]

EncodeLine(message) ==
    message.lineName
        \o message.filler7
        \o message.lastMessageSequenceNumber

DecodeLine(bytes) ==
    LET lineName == ReadBytes(bytes, 1) IN IF ~lineName.ok THEN Fail ELSE
    LET filler7 == ReadBytes(lineName.rest, 7) IN IF ~filler7.ok THEN Fail ELSE
    LET lastMessageSequenceNumber == ReadBytes(filler7.rest, 8) IN IF ~lastMessageSequenceNumber.ok THEN Fail ELSE
    Ok([ lineName                  |-> lineName.value,
         filler7                   |-> filler7.value,
         lastMessageSequenceNumber |-> lastMessageSequenceNumber.value ], lastMessageSequenceNumber.rest)

ZeroLine ==
    [ lineName                  |-> [i \in 1 .. 1 |-> 0],
      filler7                   |-> [i \in 1 .. 7 |-> 0],
      lastMessageSequenceNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Line at zero, then each field in turn at the values it is checked at *)
CheckedLine ==
    { ZeroLine }
        \cup { [ZeroLine EXCEPT !.lineName = one] : one \in Sample(1) }
        \cup { [ZeroLine EXCEPT !.filler7 = one] : one \in Sample(7) }
        \cup { [ZeroLine EXCEPT !.lastMessageSequenceNumber = one] : one \in Sample(8) }

(* A run of Line, written one after another *)
RECURSIVE EncodeLineList(_)
EncodeLineList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLine(Head(messages)) \o EncodeLineList(Tail(messages))

(* As many Line as the field that counts them says *)
RECURSIVE ReadLineList(_, _)
ReadLineList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLine(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLineList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Line of each kind, for the lists that carry them *)
OneLine == { ZeroLine }

(***************************************************************************)
(* Retransmission Line Status Message                                      *)
(***************************************************************************)

RetransmissionLineStatusMessage ==
    [ filler7 : Sample(7),
      line    : SampleLists(OneLine) ]

EncodeRetransmissionLineStatusMessage(message) ==
    message.filler7
        \o EncodeUIntBE(Len(message.line), 1)
        \o EncodeLineList(message.line)

DecodeRetransmissionLineStatusMessage(bytes) ==
    LET filler7 == ReadBytes(bytes, 7) IN IF ~filler7.ok THEN Fail ELSE
    LET numberOfLines == ReadUIntBE(filler7.rest, 1) IN IF ~numberOfLines.ok THEN Fail ELSE
    LET line == ReadLineList(numberOfLines.rest, numberOfLines.value) IN IF ~line.ok THEN Fail ELSE
    Ok([ filler7 |-> filler7.value,
         line    |-> line.value ], line.rest)

ZeroRetransmissionLineStatusMessage ==
    [ filler7 |-> [i \in 1 .. 7 |-> 0],
      line    |-> << >> ]

(* Retransmission Line Status Message at zero, then each field in turn at the values it is checked at *)
CheckedRetransmissionLineStatusMessage ==
    { ZeroRetransmissionLineStatusMessage }
        \cup { [ZeroRetransmissionLineStatusMessage EXCEPT !.filler7 = one] : one \in Sample(7) }
        \cup { [ZeroRetransmissionLineStatusMessage EXCEPT !.line = one] : one \in SampleLists(OneLine) }

(***************************************************************************)
(* Heartbeat Message: 8 bytes                                              *)
(***************************************************************************)

HeartbeatMessage ==
    [ time : Sample(8) ]

EncodeHeartbeatMessage(message) ==
    message.time

DecodeHeartbeatMessage(bytes) ==
    LET time == ReadBytes(bytes, 8) IN IF ~time.ok THEN Fail ELSE
    Ok([ time |-> time.value ], time.rest)

ZeroHeartbeatMessage ==
    [ time |-> [i \in 1 .. 8 |-> 0] ]

(* Heartbeat Message at zero, then each field in turn at the values it is checked at *)
CheckedHeartbeatMessage ==
    { ZeroHeartbeatMessage }
        \cup { [ZeroHeartbeatMessage EXCEPT !.time = one] : one \in Sample(8) }

(***************************************************************************)
(* Error Message: 88 bytes                                                 *)
(***************************************************************************)

ErrorMessage ==
    [ messageTypeInError : Sample(1),
      errorCode          : Sample(1),
      filler6            : Sample(6),
      errorText          : Sample(80) ]

EncodeErrorMessage(message) ==
    message.messageTypeInError
        \o message.errorCode
        \o message.filler6
        \o message.errorText

DecodeErrorMessage(bytes) ==
    LET messageTypeInError == ReadBytes(bytes, 1) IN IF ~messageTypeInError.ok THEN Fail ELSE
    LET errorCode == ReadBytes(messageTypeInError.rest, 1) IN IF ~errorCode.ok THEN Fail ELSE
    LET filler6 == ReadBytes(errorCode.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET errorText == ReadBytes(filler6.rest, 80) IN IF ~errorText.ok THEN Fail ELSE
    Ok([ messageTypeInError |-> messageTypeInError.value,
         errorCode          |-> errorCode.value,
         filler6            |-> filler6.value,
         errorText          |-> errorText.value ], errorText.rest)

ZeroErrorMessage ==
    [ messageTypeInError |-> [i \in 1 .. 1 |-> 0],
      errorCode          |-> [i \in 1 .. 1 |-> 0],
      filler6            |-> [i \in 1 .. 6 |-> 0],
      errorText          |-> [i \in 1 .. 80 |-> 0] ]

(* Error Message at zero, then each field in turn at the values it is checked at *)
CheckedErrorMessage ==
    { ZeroErrorMessage }
        \cup { [ZeroErrorMessage EXCEPT !.messageTypeInError = one] : one \in Sample(1) }
        \cup { [ZeroErrorMessage EXCEPT !.errorCode = one] : one \in Sample(1) }
        \cup { [ZeroErrorMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroErrorMessage EXCEPT !.errorText = one] : one \in Sample(80) }

(***************************************************************************)
(* Non Flex Option Instrument Message: 56 bytes                            *)
(***************************************************************************)

NonFlexOptionInstrumentMessage ==
    [ productId              : Sample(4),
      uniqueGroupId          : Sample(2),
      group                  : Sample(2),
      instrumentId           : Sample(4),
      rootSymbol             : Sample(6),
      expirationYear         : Sample(2),
      expirationMonth        : Sample(1),
      expirationDay          : Sample(1),
      callPutCode            : Sample(1),
      optionType             : Sample(1),
      strikePrice            : Sample(8),
      underlyingSymbol       : Sample(10),
      tickIncrementIndicator : Sample(2),
      postingAction          : Sample(1),
      filler11               : Sample(11) ]

EncodeNonFlexOptionInstrumentMessage(message) ==
    message.productId
        \o message.uniqueGroupId
        \o message.group
        \o message.instrumentId
        \o message.rootSymbol
        \o message.expirationYear
        \o message.expirationMonth
        \o message.expirationDay
        \o message.callPutCode
        \o message.optionType
        \o message.strikePrice
        \o message.underlyingSymbol
        \o message.tickIncrementIndicator
        \o message.postingAction
        \o message.filler11

DecodeNonFlexOptionInstrumentMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET uniqueGroupId == ReadBytes(productId.rest, 2) IN IF ~uniqueGroupId.ok THEN Fail ELSE
    LET group == ReadBytes(uniqueGroupId.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(group.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(instrumentId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expirationYear == ReadBytes(rootSymbol.rest, 2) IN IF ~expirationYear.ok THEN Fail ELSE
    LET expirationMonth == ReadBytes(expirationYear.rest, 1) IN IF ~expirationMonth.ok THEN Fail ELSE
    LET expirationDay == ReadBytes(expirationMonth.rest, 1) IN IF ~expirationDay.ok THEN Fail ELSE
    LET callPutCode == ReadBytes(expirationDay.rest, 1) IN IF ~callPutCode.ok THEN Fail ELSE
    LET optionType == ReadBytes(callPutCode.rest, 1) IN IF ~optionType.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(optionType.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    LET underlyingSymbol == ReadBytes(strikePrice.rest, 10) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET tickIncrementIndicator == ReadBytes(underlyingSymbol.rest, 2) IN IF ~tickIncrementIndicator.ok THEN Fail ELSE
    LET postingAction == ReadBytes(tickIncrementIndicator.rest, 1) IN IF ~postingAction.ok THEN Fail ELSE
    LET filler11 == ReadBytes(postingAction.rest, 11) IN IF ~filler11.ok THEN Fail ELSE
    Ok([ productId              |-> productId.value,
         uniqueGroupId          |-> uniqueGroupId.value,
         group                  |-> group.value,
         instrumentId           |-> instrumentId.value,
         rootSymbol             |-> rootSymbol.value,
         expirationYear         |-> expirationYear.value,
         expirationMonth        |-> expirationMonth.value,
         expirationDay          |-> expirationDay.value,
         callPutCode            |-> callPutCode.value,
         optionType             |-> optionType.value,
         strikePrice            |-> strikePrice.value,
         underlyingSymbol       |-> underlyingSymbol.value,
         tickIncrementIndicator |-> tickIncrementIndicator.value,
         postingAction          |-> postingAction.value,
         filler11               |-> filler11.value ], filler11.rest)

ZeroNonFlexOptionInstrumentMessage ==
    [ productId              |-> [i \in 1 .. 4 |-> 0],
      uniqueGroupId          |-> [i \in 1 .. 2 |-> 0],
      group                  |-> [i \in 1 .. 2 |-> 0],
      instrumentId           |-> [i \in 1 .. 4 |-> 0],
      rootSymbol             |-> [i \in 1 .. 6 |-> 0],
      expirationYear         |-> [i \in 1 .. 2 |-> 0],
      expirationMonth        |-> [i \in 1 .. 1 |-> 0],
      expirationDay          |-> [i \in 1 .. 1 |-> 0],
      callPutCode            |-> [i \in 1 .. 1 |-> 0],
      optionType             |-> [i \in 1 .. 1 |-> 0],
      strikePrice            |-> [i \in 1 .. 8 |-> 0],
      underlyingSymbol       |-> [i \in 1 .. 10 |-> 0],
      tickIncrementIndicator |-> [i \in 1 .. 2 |-> 0],
      postingAction          |-> [i \in 1 .. 1 |-> 0],
      filler11               |-> [i \in 1 .. 11 |-> 0] ]

(* Non Flex Option Instrument Message at zero, then each field in turn at the values it is checked at *)
CheckedNonFlexOptionInstrumentMessage ==
    { ZeroNonFlexOptionInstrumentMessage }
        \cup { [ZeroNonFlexOptionInstrumentMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroNonFlexOptionInstrumentMessage EXCEPT !.uniqueGroupId = one] : one \in Sample(2) }
        \cup { [ZeroNonFlexOptionInstrumentMessage EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroNonFlexOptionInstrumentMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroNonFlexOptionInstrumentMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroNonFlexOptionInstrumentMessage EXCEPT !.expirationYear = one] : one \in Sample(2) }
        \cup { [ZeroNonFlexOptionInstrumentMessage EXCEPT !.expirationMonth = one] : one \in Sample(1) }
        \cup { [ZeroNonFlexOptionInstrumentMessage EXCEPT !.expirationDay = one] : one \in Sample(1) }
        \cup { [ZeroNonFlexOptionInstrumentMessage EXCEPT !.callPutCode = one] : one \in Sample(1) }
        \cup { [ZeroNonFlexOptionInstrumentMessage EXCEPT !.optionType = one] : one \in Sample(1) }
        \cup { [ZeroNonFlexOptionInstrumentMessage EXCEPT !.strikePrice = one] : one \in Sample(8) }
        \cup { [ZeroNonFlexOptionInstrumentMessage EXCEPT !.underlyingSymbol = one] : one \in Sample(10) }
        \cup { [ZeroNonFlexOptionInstrumentMessage EXCEPT !.tickIncrementIndicator = one] : one \in Sample(2) }
        \cup { [ZeroNonFlexOptionInstrumentMessage EXCEPT !.postingAction = one] : one \in Sample(1) }
        \cup { [ZeroNonFlexOptionInstrumentMessage EXCEPT !.filler11 = one] : one \in Sample(11) }

(***************************************************************************)
(* Flex Option Instrument Message: 56 bytes                                *)
(***************************************************************************)

FlexOptionInstrumentMessage ==
    [ productId              : Sample(4),
      uniqueGroupId          : Sample(2),
      group                  : Sample(2),
      instrumentId           : Sample(4),
      rootSymbol             : Sample(6),
      expirationYear         : Sample(2),
      expirationMonth        : Sample(1),
      expirationDay          : Sample(1),
      callPutCode            : Sample(1),
      optionType             : Sample(1),
      strikePrice            : Sample(8),
      underlyingSymbol       : Sample(10),
      tickIncrementIndicator : Sample(2),
      postingAction          : Sample(1),
      filler11               : Sample(11) ]

EncodeFlexOptionInstrumentMessage(message) ==
    message.productId
        \o message.uniqueGroupId
        \o message.group
        \o message.instrumentId
        \o message.rootSymbol
        \o message.expirationYear
        \o message.expirationMonth
        \o message.expirationDay
        \o message.callPutCode
        \o message.optionType
        \o message.strikePrice
        \o message.underlyingSymbol
        \o message.tickIncrementIndicator
        \o message.postingAction
        \o message.filler11

DecodeFlexOptionInstrumentMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET uniqueGroupId == ReadBytes(productId.rest, 2) IN IF ~uniqueGroupId.ok THEN Fail ELSE
    LET group == ReadBytes(uniqueGroupId.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(group.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(instrumentId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expirationYear == ReadBytes(rootSymbol.rest, 2) IN IF ~expirationYear.ok THEN Fail ELSE
    LET expirationMonth == ReadBytes(expirationYear.rest, 1) IN IF ~expirationMonth.ok THEN Fail ELSE
    LET expirationDay == ReadBytes(expirationMonth.rest, 1) IN IF ~expirationDay.ok THEN Fail ELSE
    LET callPutCode == ReadBytes(expirationDay.rest, 1) IN IF ~callPutCode.ok THEN Fail ELSE
    LET optionType == ReadBytes(callPutCode.rest, 1) IN IF ~optionType.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(optionType.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    LET underlyingSymbol == ReadBytes(strikePrice.rest, 10) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET tickIncrementIndicator == ReadBytes(underlyingSymbol.rest, 2) IN IF ~tickIncrementIndicator.ok THEN Fail ELSE
    LET postingAction == ReadBytes(tickIncrementIndicator.rest, 1) IN IF ~postingAction.ok THEN Fail ELSE
    LET filler11 == ReadBytes(postingAction.rest, 11) IN IF ~filler11.ok THEN Fail ELSE
    Ok([ productId              |-> productId.value,
         uniqueGroupId          |-> uniqueGroupId.value,
         group                  |-> group.value,
         instrumentId           |-> instrumentId.value,
         rootSymbol             |-> rootSymbol.value,
         expirationYear         |-> expirationYear.value,
         expirationMonth        |-> expirationMonth.value,
         expirationDay          |-> expirationDay.value,
         callPutCode            |-> callPutCode.value,
         optionType             |-> optionType.value,
         strikePrice            |-> strikePrice.value,
         underlyingSymbol       |-> underlyingSymbol.value,
         tickIncrementIndicator |-> tickIncrementIndicator.value,
         postingAction          |-> postingAction.value,
         filler11               |-> filler11.value ], filler11.rest)

ZeroFlexOptionInstrumentMessage ==
    [ productId              |-> [i \in 1 .. 4 |-> 0],
      uniqueGroupId          |-> [i \in 1 .. 2 |-> 0],
      group                  |-> [i \in 1 .. 2 |-> 0],
      instrumentId           |-> [i \in 1 .. 4 |-> 0],
      rootSymbol             |-> [i \in 1 .. 6 |-> 0],
      expirationYear         |-> [i \in 1 .. 2 |-> 0],
      expirationMonth        |-> [i \in 1 .. 1 |-> 0],
      expirationDay          |-> [i \in 1 .. 1 |-> 0],
      callPutCode            |-> [i \in 1 .. 1 |-> 0],
      optionType             |-> [i \in 1 .. 1 |-> 0],
      strikePrice            |-> [i \in 1 .. 8 |-> 0],
      underlyingSymbol       |-> [i \in 1 .. 10 |-> 0],
      tickIncrementIndicator |-> [i \in 1 .. 2 |-> 0],
      postingAction          |-> [i \in 1 .. 1 |-> 0],
      filler11               |-> [i \in 1 .. 11 |-> 0] ]

(* Flex Option Instrument Message at zero, then each field in turn at the values it is checked at *)
CheckedFlexOptionInstrumentMessage ==
    { ZeroFlexOptionInstrumentMessage }
        \cup { [ZeroFlexOptionInstrumentMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroFlexOptionInstrumentMessage EXCEPT !.uniqueGroupId = one] : one \in Sample(2) }
        \cup { [ZeroFlexOptionInstrumentMessage EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroFlexOptionInstrumentMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroFlexOptionInstrumentMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFlexOptionInstrumentMessage EXCEPT !.expirationYear = one] : one \in Sample(2) }
        \cup { [ZeroFlexOptionInstrumentMessage EXCEPT !.expirationMonth = one] : one \in Sample(1) }
        \cup { [ZeroFlexOptionInstrumentMessage EXCEPT !.expirationDay = one] : one \in Sample(1) }
        \cup { [ZeroFlexOptionInstrumentMessage EXCEPT !.callPutCode = one] : one \in Sample(1) }
        \cup { [ZeroFlexOptionInstrumentMessage EXCEPT !.optionType = one] : one \in Sample(1) }
        \cup { [ZeroFlexOptionInstrumentMessage EXCEPT !.strikePrice = one] : one \in Sample(8) }
        \cup { [ZeroFlexOptionInstrumentMessage EXCEPT !.underlyingSymbol = one] : one \in Sample(10) }
        \cup { [ZeroFlexOptionInstrumentMessage EXCEPT !.tickIncrementIndicator = one] : one \in Sample(2) }
        \cup { [ZeroFlexOptionInstrumentMessage EXCEPT !.postingAction = one] : one \in Sample(1) }
        \cup { [ZeroFlexOptionInstrumentMessage EXCEPT !.filler11 = one] : one \in Sample(11) }

(***************************************************************************)
(* Leg: 8 bytes                                                            *)
(***************************************************************************)

Leg ==
    [ legProductId : Sample(4),
      legRatio     : Sample(4) ]

EncodeLeg(message) ==
    message.legProductId
        \o message.legRatio

DecodeLeg(bytes) ==
    LET legProductId == ReadBytes(bytes, 4) IN IF ~legProductId.ok THEN Fail ELSE
    LET legRatio == ReadBytes(legProductId.rest, 4) IN IF ~legRatio.ok THEN Fail ELSE
    Ok([ legProductId |-> legProductId.value,
         legRatio     |-> legRatio.value ], legRatio.rest)

ZeroLeg ==
    [ legProductId |-> [i \in 1 .. 4 |-> 0],
      legRatio     |-> [i \in 1 .. 4 |-> 0] ]

(* Leg at zero, then each field in turn at the values it is checked at *)
CheckedLeg ==
    { ZeroLeg }
        \cup { [ZeroLeg EXCEPT !.legProductId = one] : one \in Sample(4) }
        \cup { [ZeroLeg EXCEPT !.legRatio = one] : one \in Sample(4) }

(* A run of Leg, written one after another *)
RECURSIVE EncodeLegList(_)
EncodeLegList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLeg(Head(messages)) \o EncodeLegList(Tail(messages))

(* As many Leg as the field that counts them says *)
RECURSIVE ReadLegList(_, _)
ReadLegList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLeg(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLegList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Leg of each kind, for the lists that carry them *)
OneLeg == { ZeroLeg }

(***************************************************************************)
(* Complex Non Flex Instrument Message                                     *)
(***************************************************************************)

ComplexNonFlexInstrumentMessage ==
    [ productId               : Sample(4),
      group                   : Sample(2),
      instrumentId            : Sample(4),
      complexInstrumentSymbol : Sample(30),
      minimumPriceLimit       : Sample(8),
      maximumPriceLimit       : Sample(8),
      tickIncrementIndicator  : Sample(2),
      filler5                 : Sample(5),
      leg                     : SampleLists(OneLeg) ]

EncodeComplexNonFlexInstrumentMessage(message) ==
    message.productId
        \o message.group
        \o message.instrumentId
        \o message.complexInstrumentSymbol
        \o message.minimumPriceLimit
        \o message.maximumPriceLimit
        \o message.tickIncrementIndicator
        \o message.filler5
        \o EncodeUIntBE(Len(message.leg), 1)
        \o EncodeLegList(message.leg)

DecodeComplexNonFlexInstrumentMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET group == ReadBytes(productId.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(group.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET complexInstrumentSymbol == ReadBytes(instrumentId.rest, 30) IN IF ~complexInstrumentSymbol.ok THEN Fail ELSE
    LET minimumPriceLimit == ReadBytes(complexInstrumentSymbol.rest, 8) IN IF ~minimumPriceLimit.ok THEN Fail ELSE
    LET maximumPriceLimit == ReadBytes(minimumPriceLimit.rest, 8) IN IF ~maximumPriceLimit.ok THEN Fail ELSE
    LET tickIncrementIndicator == ReadBytes(maximumPriceLimit.rest, 2) IN IF ~tickIncrementIndicator.ok THEN Fail ELSE
    LET filler5 == ReadBytes(tickIncrementIndicator.rest, 5) IN IF ~filler5.ok THEN Fail ELSE
    LET numberOfLegs == ReadUIntBE(filler5.rest, 1) IN IF ~numberOfLegs.ok THEN Fail ELSE
    LET leg == ReadLegList(numberOfLegs.rest, numberOfLegs.value) IN IF ~leg.ok THEN Fail ELSE
    Ok([ productId               |-> productId.value,
         group                   |-> group.value,
         instrumentId            |-> instrumentId.value,
         complexInstrumentSymbol |-> complexInstrumentSymbol.value,
         minimumPriceLimit       |-> minimumPriceLimit.value,
         maximumPriceLimit       |-> maximumPriceLimit.value,
         tickIncrementIndicator  |-> tickIncrementIndicator.value,
         filler5                 |-> filler5.value,
         leg                     |-> leg.value ], leg.rest)

ZeroComplexNonFlexInstrumentMessage ==
    [ productId               |-> [i \in 1 .. 4 |-> 0],
      group                   |-> [i \in 1 .. 2 |-> 0],
      instrumentId            |-> [i \in 1 .. 4 |-> 0],
      complexInstrumentSymbol |-> [i \in 1 .. 30 |-> 0],
      minimumPriceLimit       |-> [i \in 1 .. 8 |-> 0],
      maximumPriceLimit       |-> [i \in 1 .. 8 |-> 0],
      tickIncrementIndicator  |-> [i \in 1 .. 2 |-> 0],
      filler5                 |-> [i \in 1 .. 5 |-> 0],
      leg                     |-> << >> ]

(* Complex Non Flex Instrument Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexNonFlexInstrumentMessage ==
    { ZeroComplexNonFlexInstrumentMessage }
        \cup { [ZeroComplexNonFlexInstrumentMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroComplexNonFlexInstrumentMessage EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroComplexNonFlexInstrumentMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroComplexNonFlexInstrumentMessage EXCEPT !.complexInstrumentSymbol = one] : one \in Sample(30) }
        \cup { [ZeroComplexNonFlexInstrumentMessage EXCEPT !.minimumPriceLimit = one] : one \in Sample(8) }
        \cup { [ZeroComplexNonFlexInstrumentMessage EXCEPT !.maximumPriceLimit = one] : one \in Sample(8) }
        \cup { [ZeroComplexNonFlexInstrumentMessage EXCEPT !.tickIncrementIndicator = one] : one \in Sample(2) }
        \cup { [ZeroComplexNonFlexInstrumentMessage EXCEPT !.filler5 = one] : one \in Sample(5) }
        \cup { [ZeroComplexNonFlexInstrumentMessage EXCEPT !.leg = one] : one \in SampleLists(OneLeg) }

(***************************************************************************)
(* Leg: 8 bytes                                                            *)
(***************************************************************************)

Leg2 ==
    [ legProductId : Sample(4),
      legRatio     : Sample(4) ]

EncodeLeg2(message) ==
    message.legProductId
        \o message.legRatio

DecodeLeg2(bytes) ==
    LET legProductId == ReadBytes(bytes, 4) IN IF ~legProductId.ok THEN Fail ELSE
    LET legRatio == ReadBytes(legProductId.rest, 4) IN IF ~legRatio.ok THEN Fail ELSE
    Ok([ legProductId |-> legProductId.value,
         legRatio     |-> legRatio.value ], legRatio.rest)

ZeroLeg2 ==
    [ legProductId |-> [i \in 1 .. 4 |-> 0],
      legRatio     |-> [i \in 1 .. 4 |-> 0] ]

(* Leg at zero, then each field in turn at the values it is checked at *)
CheckedLeg2 ==
    { ZeroLeg2 }
        \cup { [ZeroLeg2 EXCEPT !.legProductId = one] : one \in Sample(4) }
        \cup { [ZeroLeg2 EXCEPT !.legRatio = one] : one \in Sample(4) }

(* A run of Leg, written one after another *)
RECURSIVE EncodeLeg2List(_)
EncodeLeg2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLeg2(Head(messages)) \o EncodeLeg2List(Tail(messages))

(* As many Leg as the field that counts them says *)
RECURSIVE ReadLeg2List(_, _)
ReadLeg2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLeg2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLeg2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Leg of each kind, for the lists that carry them *)
OneLeg2 == { ZeroLeg2 }

(***************************************************************************)
(* Complex Flex Instrument Message                                         *)
(***************************************************************************)

ComplexFlexInstrumentMessage ==
    [ productId               : Sample(4),
      group                   : Sample(2),
      instrumentId            : Sample(4),
      complexInstrumentSymbol : Sample(30),
      minimumPriceLimit       : Sample(8),
      maximumPriceLimit       : Sample(8),
      tickIncrementIndicator  : Sample(2),
      filler5                 : Sample(5),
      leg                     : SampleLists(OneLeg2) ]

EncodeComplexFlexInstrumentMessage(message) ==
    message.productId
        \o message.group
        \o message.instrumentId
        \o message.complexInstrumentSymbol
        \o message.minimumPriceLimit
        \o message.maximumPriceLimit
        \o message.tickIncrementIndicator
        \o message.filler5
        \o EncodeUIntBE(Len(message.leg), 1)
        \o EncodeLeg2List(message.leg)

DecodeComplexFlexInstrumentMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET group == ReadBytes(productId.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(group.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET complexInstrumentSymbol == ReadBytes(instrumentId.rest, 30) IN IF ~complexInstrumentSymbol.ok THEN Fail ELSE
    LET minimumPriceLimit == ReadBytes(complexInstrumentSymbol.rest, 8) IN IF ~minimumPriceLimit.ok THEN Fail ELSE
    LET maximumPriceLimit == ReadBytes(minimumPriceLimit.rest, 8) IN IF ~maximumPriceLimit.ok THEN Fail ELSE
    LET tickIncrementIndicator == ReadBytes(maximumPriceLimit.rest, 2) IN IF ~tickIncrementIndicator.ok THEN Fail ELSE
    LET filler5 == ReadBytes(tickIncrementIndicator.rest, 5) IN IF ~filler5.ok THEN Fail ELSE
    LET numberOfLegs == ReadUIntBE(filler5.rest, 1) IN IF ~numberOfLegs.ok THEN Fail ELSE
    LET leg == ReadLeg2List(numberOfLegs.rest, numberOfLegs.value) IN IF ~leg.ok THEN Fail ELSE
    Ok([ productId               |-> productId.value,
         group                   |-> group.value,
         instrumentId            |-> instrumentId.value,
         complexInstrumentSymbol |-> complexInstrumentSymbol.value,
         minimumPriceLimit       |-> minimumPriceLimit.value,
         maximumPriceLimit       |-> maximumPriceLimit.value,
         tickIncrementIndicator  |-> tickIncrementIndicator.value,
         filler5                 |-> filler5.value,
         leg                     |-> leg.value ], leg.rest)

ZeroComplexFlexInstrumentMessage ==
    [ productId               |-> [i \in 1 .. 4 |-> 0],
      group                   |-> [i \in 1 .. 2 |-> 0],
      instrumentId            |-> [i \in 1 .. 4 |-> 0],
      complexInstrumentSymbol |-> [i \in 1 .. 30 |-> 0],
      minimumPriceLimit       |-> [i \in 1 .. 8 |-> 0],
      maximumPriceLimit       |-> [i \in 1 .. 8 |-> 0],
      tickIncrementIndicator  |-> [i \in 1 .. 2 |-> 0],
      filler5                 |-> [i \in 1 .. 5 |-> 0],
      leg                     |-> << >> ]

(* Complex Flex Instrument Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexFlexInstrumentMessage ==
    { ZeroComplexFlexInstrumentMessage }
        \cup { [ZeroComplexFlexInstrumentMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroComplexFlexInstrumentMessage EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroComplexFlexInstrumentMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroComplexFlexInstrumentMessage EXCEPT !.complexInstrumentSymbol = one] : one \in Sample(30) }
        \cup { [ZeroComplexFlexInstrumentMessage EXCEPT !.minimumPriceLimit = one] : one \in Sample(8) }
        \cup { [ZeroComplexFlexInstrumentMessage EXCEPT !.maximumPriceLimit = one] : one \in Sample(8) }
        \cup { [ZeroComplexFlexInstrumentMessage EXCEPT !.tickIncrementIndicator = one] : one \in Sample(2) }
        \cup { [ZeroComplexFlexInstrumentMessage EXCEPT !.filler5 = one] : one \in Sample(5) }
        \cup { [ZeroComplexFlexInstrumentMessage EXCEPT !.leg = one] : one \in SampleLists(OneLeg2) }

(***************************************************************************)
(* Option Opening Price Message: 48 bytes                                  *)
(***************************************************************************)

OptionOpeningPriceMessage ==
    [ productId              : Sample(4),
      status                 : Sample(1),
      openingPriceBitField   : Sample(1),
      filler2                : Sample(2),
      openingPrice           : Sample(8),
      bidSizeLong            : Sample(4),
      publicCustomerBidSize  : Sample(4),
      marketOnOpeningBidSize : Sample(4),
      totalNumberOfBidOrders : Sample(4),
      askSizeLong            : Sample(4),
      publicCustomerAskSize  : Sample(4),
      marketOnOpeningAskSize : Sample(4),
      totalNumberOfAskOrders : Sample(4) ]

EncodeOptionOpeningPriceMessage(message) ==
    message.productId
        \o message.status
        \o message.openingPriceBitField
        \o message.filler2
        \o message.openingPrice
        \o message.bidSizeLong
        \o message.publicCustomerBidSize
        \o message.marketOnOpeningBidSize
        \o message.totalNumberOfBidOrders
        \o message.askSizeLong
        \o message.publicCustomerAskSize
        \o message.marketOnOpeningAskSize
        \o message.totalNumberOfAskOrders

DecodeOptionOpeningPriceMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET status == ReadBytes(productId.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET openingPriceBitField == ReadBytes(status.rest, 1) IN IF ~openingPriceBitField.ok THEN Fail ELSE
    LET filler2 == ReadBytes(openingPriceBitField.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET openingPrice == ReadBytes(filler2.rest, 8) IN IF ~openingPrice.ok THEN Fail ELSE
    LET bidSizeLong == ReadBytes(openingPrice.rest, 4) IN IF ~bidSizeLong.ok THEN Fail ELSE
    LET publicCustomerBidSize == ReadBytes(bidSizeLong.rest, 4) IN IF ~publicCustomerBidSize.ok THEN Fail ELSE
    LET marketOnOpeningBidSize == ReadBytes(publicCustomerBidSize.rest, 4) IN IF ~marketOnOpeningBidSize.ok THEN Fail ELSE
    LET totalNumberOfBidOrders == ReadBytes(marketOnOpeningBidSize.rest, 4) IN IF ~totalNumberOfBidOrders.ok THEN Fail ELSE
    LET askSizeLong == ReadBytes(totalNumberOfBidOrders.rest, 4) IN IF ~askSizeLong.ok THEN Fail ELSE
    LET publicCustomerAskSize == ReadBytes(askSizeLong.rest, 4) IN IF ~publicCustomerAskSize.ok THEN Fail ELSE
    LET marketOnOpeningAskSize == ReadBytes(publicCustomerAskSize.rest, 4) IN IF ~marketOnOpeningAskSize.ok THEN Fail ELSE
    LET totalNumberOfAskOrders == ReadBytes(marketOnOpeningAskSize.rest, 4) IN IF ~totalNumberOfAskOrders.ok THEN Fail ELSE
    Ok([ productId              |-> productId.value,
         status                 |-> status.value,
         openingPriceBitField   |-> openingPriceBitField.value,
         filler2                |-> filler2.value,
         openingPrice           |-> openingPrice.value,
         bidSizeLong            |-> bidSizeLong.value,
         publicCustomerBidSize  |-> publicCustomerBidSize.value,
         marketOnOpeningBidSize |-> marketOnOpeningBidSize.value,
         totalNumberOfBidOrders |-> totalNumberOfBidOrders.value,
         askSizeLong            |-> askSizeLong.value,
         publicCustomerAskSize  |-> publicCustomerAskSize.value,
         marketOnOpeningAskSize |-> marketOnOpeningAskSize.value,
         totalNumberOfAskOrders |-> totalNumberOfAskOrders.value ], totalNumberOfAskOrders.rest)

ZeroOptionOpeningPriceMessage ==
    [ productId              |-> [i \in 1 .. 4 |-> 0],
      status                 |-> [i \in 1 .. 1 |-> 0],
      openingPriceBitField   |-> [i \in 1 .. 1 |-> 0],
      filler2                |-> [i \in 1 .. 2 |-> 0],
      openingPrice           |-> [i \in 1 .. 8 |-> 0],
      bidSizeLong            |-> [i \in 1 .. 4 |-> 0],
      publicCustomerBidSize  |-> [i \in 1 .. 4 |-> 0],
      marketOnOpeningBidSize |-> [i \in 1 .. 4 |-> 0],
      totalNumberOfBidOrders |-> [i \in 1 .. 4 |-> 0],
      askSizeLong            |-> [i \in 1 .. 4 |-> 0],
      publicCustomerAskSize  |-> [i \in 1 .. 4 |-> 0],
      marketOnOpeningAskSize |-> [i \in 1 .. 4 |-> 0],
      totalNumberOfAskOrders |-> [i \in 1 .. 4 |-> 0] ]

(* Option Opening Price Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionOpeningPriceMessage ==
    { ZeroOptionOpeningPriceMessage }
        \cup { [ZeroOptionOpeningPriceMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroOptionOpeningPriceMessage EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroOptionOpeningPriceMessage EXCEPT !.openingPriceBitField = one] : one \in Sample(1) }
        \cup { [ZeroOptionOpeningPriceMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroOptionOpeningPriceMessage EXCEPT !.openingPrice = one] : one \in Sample(8) }
        \cup { [ZeroOptionOpeningPriceMessage EXCEPT !.bidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroOptionOpeningPriceMessage EXCEPT !.publicCustomerBidSize = one] : one \in Sample(4) }
        \cup { [ZeroOptionOpeningPriceMessage EXCEPT !.marketOnOpeningBidSize = one] : one \in Sample(4) }
        \cup { [ZeroOptionOpeningPriceMessage EXCEPT !.totalNumberOfBidOrders = one] : one \in Sample(4) }
        \cup { [ZeroOptionOpeningPriceMessage EXCEPT !.askSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroOptionOpeningPriceMessage EXCEPT !.publicCustomerAskSize = one] : one \in Sample(4) }
        \cup { [ZeroOptionOpeningPriceMessage EXCEPT !.marketOnOpeningAskSize = one] : one \in Sample(4) }
        \cup { [ZeroOptionOpeningPriceMessage EXCEPT !.totalNumberOfAskOrders = one] : one \in Sample(4) }

(***************************************************************************)
(* Market Depth Long Level: 40 bytes                                       *)
(***************************************************************************)

MarketDepthLongLevel ==
    [ marketLevel           : Sample(1),
      marketLevelBitfield   : Sample(1),
      filler6               : Sample(6),
      bidPriceLong          : Sample(8),
      bidSizeLong           : Sample(4),
      numberOfBidOrdersLong : Sample(4),
      askPriceLong          : Sample(8),
      askSizeLong           : Sample(4),
      numberOfAskOrdersLong : Sample(4) ]

EncodeMarketDepthLongLevel(message) ==
    message.marketLevel
        \o message.marketLevelBitfield
        \o message.filler6
        \o message.bidPriceLong
        \o message.bidSizeLong
        \o message.numberOfBidOrdersLong
        \o message.askPriceLong
        \o message.askSizeLong
        \o message.numberOfAskOrdersLong

DecodeMarketDepthLongLevel(bytes) ==
    LET marketLevel == ReadBytes(bytes, 1) IN IF ~marketLevel.ok THEN Fail ELSE
    LET marketLevelBitfield == ReadBytes(marketLevel.rest, 1) IN IF ~marketLevelBitfield.ok THEN Fail ELSE
    LET filler6 == ReadBytes(marketLevelBitfield.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET bidPriceLong == ReadBytes(filler6.rest, 8) IN IF ~bidPriceLong.ok THEN Fail ELSE
    LET bidSizeLong == ReadBytes(bidPriceLong.rest, 4) IN IF ~bidSizeLong.ok THEN Fail ELSE
    LET numberOfBidOrdersLong == ReadBytes(bidSizeLong.rest, 4) IN IF ~numberOfBidOrdersLong.ok THEN Fail ELSE
    LET askPriceLong == ReadBytes(numberOfBidOrdersLong.rest, 8) IN IF ~askPriceLong.ok THEN Fail ELSE
    LET askSizeLong == ReadBytes(askPriceLong.rest, 4) IN IF ~askSizeLong.ok THEN Fail ELSE
    LET numberOfAskOrdersLong == ReadBytes(askSizeLong.rest, 4) IN IF ~numberOfAskOrdersLong.ok THEN Fail ELSE
    Ok([ marketLevel           |-> marketLevel.value,
         marketLevelBitfield   |-> marketLevelBitfield.value,
         filler6               |-> filler6.value,
         bidPriceLong          |-> bidPriceLong.value,
         bidSizeLong           |-> bidSizeLong.value,
         numberOfBidOrdersLong |-> numberOfBidOrdersLong.value,
         askPriceLong          |-> askPriceLong.value,
         askSizeLong           |-> askSizeLong.value,
         numberOfAskOrdersLong |-> numberOfAskOrdersLong.value ], numberOfAskOrdersLong.rest)

ZeroMarketDepthLongLevel ==
    [ marketLevel           |-> [i \in 1 .. 1 |-> 0],
      marketLevelBitfield   |-> [i \in 1 .. 1 |-> 0],
      filler6               |-> [i \in 1 .. 6 |-> 0],
      bidPriceLong          |-> [i \in 1 .. 8 |-> 0],
      bidSizeLong           |-> [i \in 1 .. 4 |-> 0],
      numberOfBidOrdersLong |-> [i \in 1 .. 4 |-> 0],
      askPriceLong          |-> [i \in 1 .. 8 |-> 0],
      askSizeLong           |-> [i \in 1 .. 4 |-> 0],
      numberOfAskOrdersLong |-> [i \in 1 .. 4 |-> 0] ]

(* Market Depth Long Level at zero, then each field in turn at the values it is checked at *)
CheckedMarketDepthLongLevel ==
    { ZeroMarketDepthLongLevel }
        \cup { [ZeroMarketDepthLongLevel EXCEPT !.marketLevel = one] : one \in Sample(1) }
        \cup { [ZeroMarketDepthLongLevel EXCEPT !.marketLevelBitfield = one] : one \in Sample(1) }
        \cup { [ZeroMarketDepthLongLevel EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroMarketDepthLongLevel EXCEPT !.bidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroMarketDepthLongLevel EXCEPT !.bidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroMarketDepthLongLevel EXCEPT !.numberOfBidOrdersLong = one] : one \in Sample(4) }
        \cup { [ZeroMarketDepthLongLevel EXCEPT !.askPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroMarketDepthLongLevel EXCEPT !.askSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroMarketDepthLongLevel EXCEPT !.numberOfAskOrdersLong = one] : one \in Sample(4) }

(* A run of Market Depth Long Level, written one after another *)
RECURSIVE EncodeMarketDepthLongLevelList(_)
EncodeMarketDepthLongLevelList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMarketDepthLongLevel(Head(messages)) \o EncodeMarketDepthLongLevelList(Tail(messages))

(* As many Market Depth Long Level as the field that counts them says *)
RECURSIVE ReadMarketDepthLongLevelList(_, _)
ReadMarketDepthLongLevelList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMarketDepthLongLevel(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMarketDepthLongLevelList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Market Depth Long Level of each kind, for the lists that carry them *)
OneMarketDepthLongLevel == { ZeroMarketDepthLongLevel }

(***************************************************************************)
(* Option Market Depth Long Message                                        *)
(***************************************************************************)

OptionMarketDepthLongMessage ==
    [ productId            : Sample(4),
      status               : Sample(1),
      filler2              : Sample(2),
      marketDepthLongLevel : SampleLists(OneMarketDepthLongLevel) ]

EncodeOptionMarketDepthLongMessage(message) ==
    message.productId
        \o message.status
        \o message.filler2
        \o EncodeUIntBE(Len(message.marketDepthLongLevel), 1)
        \o EncodeMarketDepthLongLevelList(message.marketDepthLongLevel)

DecodeOptionMarketDepthLongMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET status == ReadBytes(productId.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET filler2 == ReadBytes(status.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET numberOfLevels == ReadUIntBE(filler2.rest, 1) IN IF ~numberOfLevels.ok THEN Fail ELSE
    LET marketDepthLongLevel == ReadMarketDepthLongLevelList(numberOfLevels.rest, numberOfLevels.value) IN IF ~marketDepthLongLevel.ok THEN Fail ELSE
    Ok([ productId            |-> productId.value,
         status               |-> status.value,
         filler2              |-> filler2.value,
         marketDepthLongLevel |-> marketDepthLongLevel.value ], marketDepthLongLevel.rest)

ZeroOptionMarketDepthLongMessage ==
    [ productId            |-> [i \in 1 .. 4 |-> 0],
      status               |-> [i \in 1 .. 1 |-> 0],
      filler2              |-> [i \in 1 .. 2 |-> 0],
      marketDepthLongLevel |-> << >> ]

(* Option Market Depth Long Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionMarketDepthLongMessage ==
    { ZeroOptionMarketDepthLongMessage }
        \cup { [ZeroOptionMarketDepthLongMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroOptionMarketDepthLongMessage EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroOptionMarketDepthLongMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroOptionMarketDepthLongMessage EXCEPT !.marketDepthLongLevel = one] : one \in SampleLists(OneMarketDepthLongLevel) }

(***************************************************************************)
(* Market Depth Long Level: 40 bytes                                       *)
(***************************************************************************)

MarketDepthLongLevel2 ==
    [ marketLevel           : Sample(1),
      marketLevelBitfield   : Sample(1),
      filler6               : Sample(6),
      bidPriceLong          : Sample(8),
      bidSizeLong           : Sample(4),
      numberOfBidOrdersLong : Sample(4),
      askPriceLong          : Sample(8),
      askSizeLong           : Sample(4),
      numberOfAskOrdersLong : Sample(4) ]

EncodeMarketDepthLongLevel2(message) ==
    message.marketLevel
        \o message.marketLevelBitfield
        \o message.filler6
        \o message.bidPriceLong
        \o message.bidSizeLong
        \o message.numberOfBidOrdersLong
        \o message.askPriceLong
        \o message.askSizeLong
        \o message.numberOfAskOrdersLong

DecodeMarketDepthLongLevel2(bytes) ==
    LET marketLevel == ReadBytes(bytes, 1) IN IF ~marketLevel.ok THEN Fail ELSE
    LET marketLevelBitfield == ReadBytes(marketLevel.rest, 1) IN IF ~marketLevelBitfield.ok THEN Fail ELSE
    LET filler6 == ReadBytes(marketLevelBitfield.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET bidPriceLong == ReadBytes(filler6.rest, 8) IN IF ~bidPriceLong.ok THEN Fail ELSE
    LET bidSizeLong == ReadBytes(bidPriceLong.rest, 4) IN IF ~bidSizeLong.ok THEN Fail ELSE
    LET numberOfBidOrdersLong == ReadBytes(bidSizeLong.rest, 4) IN IF ~numberOfBidOrdersLong.ok THEN Fail ELSE
    LET askPriceLong == ReadBytes(numberOfBidOrdersLong.rest, 8) IN IF ~askPriceLong.ok THEN Fail ELSE
    LET askSizeLong == ReadBytes(askPriceLong.rest, 4) IN IF ~askSizeLong.ok THEN Fail ELSE
    LET numberOfAskOrdersLong == ReadBytes(askSizeLong.rest, 4) IN IF ~numberOfAskOrdersLong.ok THEN Fail ELSE
    Ok([ marketLevel           |-> marketLevel.value,
         marketLevelBitfield   |-> marketLevelBitfield.value,
         filler6               |-> filler6.value,
         bidPriceLong          |-> bidPriceLong.value,
         bidSizeLong           |-> bidSizeLong.value,
         numberOfBidOrdersLong |-> numberOfBidOrdersLong.value,
         askPriceLong          |-> askPriceLong.value,
         askSizeLong           |-> askSizeLong.value,
         numberOfAskOrdersLong |-> numberOfAskOrdersLong.value ], numberOfAskOrdersLong.rest)

ZeroMarketDepthLongLevel2 ==
    [ marketLevel           |-> [i \in 1 .. 1 |-> 0],
      marketLevelBitfield   |-> [i \in 1 .. 1 |-> 0],
      filler6               |-> [i \in 1 .. 6 |-> 0],
      bidPriceLong          |-> [i \in 1 .. 8 |-> 0],
      bidSizeLong           |-> [i \in 1 .. 4 |-> 0],
      numberOfBidOrdersLong |-> [i \in 1 .. 4 |-> 0],
      askPriceLong          |-> [i \in 1 .. 8 |-> 0],
      askSizeLong           |-> [i \in 1 .. 4 |-> 0],
      numberOfAskOrdersLong |-> [i \in 1 .. 4 |-> 0] ]

(* Market Depth Long Level at zero, then each field in turn at the values it is checked at *)
CheckedMarketDepthLongLevel2 ==
    { ZeroMarketDepthLongLevel2 }
        \cup { [ZeroMarketDepthLongLevel2 EXCEPT !.marketLevel = one] : one \in Sample(1) }
        \cup { [ZeroMarketDepthLongLevel2 EXCEPT !.marketLevelBitfield = one] : one \in Sample(1) }
        \cup { [ZeroMarketDepthLongLevel2 EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroMarketDepthLongLevel2 EXCEPT !.bidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroMarketDepthLongLevel2 EXCEPT !.bidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroMarketDepthLongLevel2 EXCEPT !.numberOfBidOrdersLong = one] : one \in Sample(4) }
        \cup { [ZeroMarketDepthLongLevel2 EXCEPT !.askPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroMarketDepthLongLevel2 EXCEPT !.askSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroMarketDepthLongLevel2 EXCEPT !.numberOfAskOrdersLong = one] : one \in Sample(4) }

(* A run of Market Depth Long Level, written one after another *)
RECURSIVE EncodeMarketDepthLongLevel2List(_)
EncodeMarketDepthLongLevel2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMarketDepthLongLevel2(Head(messages)) \o EncodeMarketDepthLongLevel2List(Tail(messages))

(* As many Market Depth Long Level as the field that counts them says *)
RECURSIVE ReadMarketDepthLongLevel2List(_, _)
ReadMarketDepthLongLevel2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMarketDepthLongLevel2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMarketDepthLongLevel2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Market Depth Long Level of each kind, for the lists that carry them *)
OneMarketDepthLongLevel2 == { ZeroMarketDepthLongLevel2 }

(***************************************************************************)
(* Complex Market Depth Long Message                                       *)
(***************************************************************************)

ComplexMarketDepthLongMessage ==
    [ productId            : Sample(4),
      status               : Sample(1),
      filler2              : Sample(2),
      marketDepthLongLevel : SampleLists(OneMarketDepthLongLevel2) ]

EncodeComplexMarketDepthLongMessage(message) ==
    message.productId
        \o message.status
        \o message.filler2
        \o EncodeUIntBE(Len(message.marketDepthLongLevel), 1)
        \o EncodeMarketDepthLongLevel2List(message.marketDepthLongLevel)

DecodeComplexMarketDepthLongMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET status == ReadBytes(productId.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET filler2 == ReadBytes(status.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET numberOfLevels == ReadUIntBE(filler2.rest, 1) IN IF ~numberOfLevels.ok THEN Fail ELSE
    LET marketDepthLongLevel == ReadMarketDepthLongLevel2List(numberOfLevels.rest, numberOfLevels.value) IN IF ~marketDepthLongLevel.ok THEN Fail ELSE
    Ok([ productId            |-> productId.value,
         status               |-> status.value,
         filler2              |-> filler2.value,
         marketDepthLongLevel |-> marketDepthLongLevel.value ], marketDepthLongLevel.rest)

ZeroComplexMarketDepthLongMessage ==
    [ productId            |-> [i \in 1 .. 4 |-> 0],
      status               |-> [i \in 1 .. 1 |-> 0],
      filler2              |-> [i \in 1 .. 2 |-> 0],
      marketDepthLongLevel |-> << >> ]

(* Complex Market Depth Long Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexMarketDepthLongMessage ==
    { ZeroComplexMarketDepthLongMessage }
        \cup { [ZeroComplexMarketDepthLongMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroComplexMarketDepthLongMessage EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroComplexMarketDepthLongMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroComplexMarketDepthLongMessage EXCEPT !.marketDepthLongLevel = one] : one \in SampleLists(OneMarketDepthLongLevel2) }

(***************************************************************************)
(* Market Depth Short Level: 16 bytes                                      *)
(***************************************************************************)

MarketDepthShortLevel ==
    [ marketLevel            : Sample(1),
      marketLevelBitfield    : Sample(1),
      filler2                : Sample(2),
      bidPriceShort          : Sample(2),
      bidSizeShort           : Sample(2),
      numberOfBidOrdersShort : Sample(2),
      askPriceShort          : Sample(2),
      askSizeShort           : Sample(2),
      numberOfAskOrdersShort : Sample(2) ]

EncodeMarketDepthShortLevel(message) ==
    message.marketLevel
        \o message.marketLevelBitfield
        \o message.filler2
        \o message.bidPriceShort
        \o message.bidSizeShort
        \o message.numberOfBidOrdersShort
        \o message.askPriceShort
        \o message.askSizeShort
        \o message.numberOfAskOrdersShort

DecodeMarketDepthShortLevel(bytes) ==
    LET marketLevel == ReadBytes(bytes, 1) IN IF ~marketLevel.ok THEN Fail ELSE
    LET marketLevelBitfield == ReadBytes(marketLevel.rest, 1) IN IF ~marketLevelBitfield.ok THEN Fail ELSE
    LET filler2 == ReadBytes(marketLevelBitfield.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET bidPriceShort == ReadBytes(filler2.rest, 2) IN IF ~bidPriceShort.ok THEN Fail ELSE
    LET bidSizeShort == ReadBytes(bidPriceShort.rest, 2) IN IF ~bidSizeShort.ok THEN Fail ELSE
    LET numberOfBidOrdersShort == ReadBytes(bidSizeShort.rest, 2) IN IF ~numberOfBidOrdersShort.ok THEN Fail ELSE
    LET askPriceShort == ReadBytes(numberOfBidOrdersShort.rest, 2) IN IF ~askPriceShort.ok THEN Fail ELSE
    LET askSizeShort == ReadBytes(askPriceShort.rest, 2) IN IF ~askSizeShort.ok THEN Fail ELSE
    LET numberOfAskOrdersShort == ReadBytes(askSizeShort.rest, 2) IN IF ~numberOfAskOrdersShort.ok THEN Fail ELSE
    Ok([ marketLevel            |-> marketLevel.value,
         marketLevelBitfield    |-> marketLevelBitfield.value,
         filler2                |-> filler2.value,
         bidPriceShort          |-> bidPriceShort.value,
         bidSizeShort           |-> bidSizeShort.value,
         numberOfBidOrdersShort |-> numberOfBidOrdersShort.value,
         askPriceShort          |-> askPriceShort.value,
         askSizeShort           |-> askSizeShort.value,
         numberOfAskOrdersShort |-> numberOfAskOrdersShort.value ], numberOfAskOrdersShort.rest)

ZeroMarketDepthShortLevel ==
    [ marketLevel            |-> [i \in 1 .. 1 |-> 0],
      marketLevelBitfield    |-> [i \in 1 .. 1 |-> 0],
      filler2                |-> [i \in 1 .. 2 |-> 0],
      bidPriceShort          |-> [i \in 1 .. 2 |-> 0],
      bidSizeShort           |-> [i \in 1 .. 2 |-> 0],
      numberOfBidOrdersShort |-> [i \in 1 .. 2 |-> 0],
      askPriceShort          |-> [i \in 1 .. 2 |-> 0],
      askSizeShort           |-> [i \in 1 .. 2 |-> 0],
      numberOfAskOrdersShort |-> [i \in 1 .. 2 |-> 0] ]

(* Market Depth Short Level at zero, then each field in turn at the values it is checked at *)
CheckedMarketDepthShortLevel ==
    { ZeroMarketDepthShortLevel }
        \cup { [ZeroMarketDepthShortLevel EXCEPT !.marketLevel = one] : one \in Sample(1) }
        \cup { [ZeroMarketDepthShortLevel EXCEPT !.marketLevelBitfield = one] : one \in Sample(1) }
        \cup { [ZeroMarketDepthShortLevel EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroMarketDepthShortLevel EXCEPT !.bidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroMarketDepthShortLevel EXCEPT !.bidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroMarketDepthShortLevel EXCEPT !.numberOfBidOrdersShort = one] : one \in Sample(2) }
        \cup { [ZeroMarketDepthShortLevel EXCEPT !.askPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroMarketDepthShortLevel EXCEPT !.askSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroMarketDepthShortLevel EXCEPT !.numberOfAskOrdersShort = one] : one \in Sample(2) }

(* A run of Market Depth Short Level, written one after another *)
RECURSIVE EncodeMarketDepthShortLevelList(_)
EncodeMarketDepthShortLevelList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMarketDepthShortLevel(Head(messages)) \o EncodeMarketDepthShortLevelList(Tail(messages))

(* As many Market Depth Short Level as the field that counts them says *)
RECURSIVE ReadMarketDepthShortLevelList(_, _)
ReadMarketDepthShortLevelList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMarketDepthShortLevel(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMarketDepthShortLevelList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Market Depth Short Level of each kind, for the lists that carry them *)
OneMarketDepthShortLevel == { ZeroMarketDepthShortLevel }

(***************************************************************************)
(* Option Market Depth Short Message                                       *)
(***************************************************************************)

OptionMarketDepthShortMessage ==
    [ productId             : Sample(4),
      status                : Sample(1),
      filler2               : Sample(2),
      marketDepthShortLevel : SampleLists(OneMarketDepthShortLevel) ]

EncodeOptionMarketDepthShortMessage(message) ==
    message.productId
        \o message.status
        \o message.filler2
        \o EncodeUIntBE(Len(message.marketDepthShortLevel), 1)
        \o EncodeMarketDepthShortLevelList(message.marketDepthShortLevel)

DecodeOptionMarketDepthShortMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET status == ReadBytes(productId.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET filler2 == ReadBytes(status.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET numberOfLevels == ReadUIntBE(filler2.rest, 1) IN IF ~numberOfLevels.ok THEN Fail ELSE
    LET marketDepthShortLevel == ReadMarketDepthShortLevelList(numberOfLevels.rest, numberOfLevels.value) IN IF ~marketDepthShortLevel.ok THEN Fail ELSE
    Ok([ productId             |-> productId.value,
         status                |-> status.value,
         filler2               |-> filler2.value,
         marketDepthShortLevel |-> marketDepthShortLevel.value ], marketDepthShortLevel.rest)

ZeroOptionMarketDepthShortMessage ==
    [ productId             |-> [i \in 1 .. 4 |-> 0],
      status                |-> [i \in 1 .. 1 |-> 0],
      filler2               |-> [i \in 1 .. 2 |-> 0],
      marketDepthShortLevel |-> << >> ]

(* Option Market Depth Short Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionMarketDepthShortMessage ==
    { ZeroOptionMarketDepthShortMessage }
        \cup { [ZeroOptionMarketDepthShortMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroOptionMarketDepthShortMessage EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroOptionMarketDepthShortMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroOptionMarketDepthShortMessage EXCEPT !.marketDepthShortLevel = one] : one \in SampleLists(OneMarketDepthShortLevel) }

(***************************************************************************)
(* Option 2 Sided Quote Long Message: 56 bytes                             *)
(***************************************************************************)

Option2SidedQuoteLongMessage ==
    [ productId                 : Sample(4),
      status                    : Sample(1),
      quoteIndicatorBitfield    : Sample(1),
      filler2                   : Sample(2),
      bidPriceLong              : Sample(8),
      bidSizeLong               : Sample(4),
      bidPublicCustomerSizeLong : Sample(4),
      numberOfBidOrdersLong     : Sample(4),
      filler4                   : Sample(4),
      askPriceLong              : Sample(8),
      askSizeLong               : Sample(4),
      askPublicCustomerSizeLong : Sample(4),
      numberOfAskOrdersLong     : Sample(4),
      secondFiller4             : Sample(4) ]

EncodeOption2SidedQuoteLongMessage(message) ==
    message.productId
        \o message.status
        \o message.quoteIndicatorBitfield
        \o message.filler2
        \o message.bidPriceLong
        \o message.bidSizeLong
        \o message.bidPublicCustomerSizeLong
        \o message.numberOfBidOrdersLong
        \o message.filler4
        \o message.askPriceLong
        \o message.askSizeLong
        \o message.askPublicCustomerSizeLong
        \o message.numberOfAskOrdersLong
        \o message.secondFiller4

DecodeOption2SidedQuoteLongMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET status == ReadBytes(productId.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET quoteIndicatorBitfield == ReadBytes(status.rest, 1) IN IF ~quoteIndicatorBitfield.ok THEN Fail ELSE
    LET filler2 == ReadBytes(quoteIndicatorBitfield.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET bidPriceLong == ReadBytes(filler2.rest, 8) IN IF ~bidPriceLong.ok THEN Fail ELSE
    LET bidSizeLong == ReadBytes(bidPriceLong.rest, 4) IN IF ~bidSizeLong.ok THEN Fail ELSE
    LET bidPublicCustomerSizeLong == ReadBytes(bidSizeLong.rest, 4) IN IF ~bidPublicCustomerSizeLong.ok THEN Fail ELSE
    LET numberOfBidOrdersLong == ReadBytes(bidPublicCustomerSizeLong.rest, 4) IN IF ~numberOfBidOrdersLong.ok THEN Fail ELSE
    LET filler4 == ReadBytes(numberOfBidOrdersLong.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET askPriceLong == ReadBytes(filler4.rest, 8) IN IF ~askPriceLong.ok THEN Fail ELSE
    LET askSizeLong == ReadBytes(askPriceLong.rest, 4) IN IF ~askSizeLong.ok THEN Fail ELSE
    LET askPublicCustomerSizeLong == ReadBytes(askSizeLong.rest, 4) IN IF ~askPublicCustomerSizeLong.ok THEN Fail ELSE
    LET numberOfAskOrdersLong == ReadBytes(askPublicCustomerSizeLong.rest, 4) IN IF ~numberOfAskOrdersLong.ok THEN Fail ELSE
    LET secondFiller4 == ReadBytes(numberOfAskOrdersLong.rest, 4) IN IF ~secondFiller4.ok THEN Fail ELSE
    Ok([ productId                 |-> productId.value,
         status                    |-> status.value,
         quoteIndicatorBitfield    |-> quoteIndicatorBitfield.value,
         filler2                   |-> filler2.value,
         bidPriceLong              |-> bidPriceLong.value,
         bidSizeLong               |-> bidSizeLong.value,
         bidPublicCustomerSizeLong |-> bidPublicCustomerSizeLong.value,
         numberOfBidOrdersLong     |-> numberOfBidOrdersLong.value,
         filler4                   |-> filler4.value,
         askPriceLong              |-> askPriceLong.value,
         askSizeLong               |-> askSizeLong.value,
         askPublicCustomerSizeLong |-> askPublicCustomerSizeLong.value,
         numberOfAskOrdersLong     |-> numberOfAskOrdersLong.value,
         secondFiller4             |-> secondFiller4.value ], secondFiller4.rest)

ZeroOption2SidedQuoteLongMessage ==
    [ productId                 |-> [i \in 1 .. 4 |-> 0],
      status                    |-> [i \in 1 .. 1 |-> 0],
      quoteIndicatorBitfield    |-> [i \in 1 .. 1 |-> 0],
      filler2                   |-> [i \in 1 .. 2 |-> 0],
      bidPriceLong              |-> [i \in 1 .. 8 |-> 0],
      bidSizeLong               |-> [i \in 1 .. 4 |-> 0],
      bidPublicCustomerSizeLong |-> [i \in 1 .. 4 |-> 0],
      numberOfBidOrdersLong     |-> [i \in 1 .. 4 |-> 0],
      filler4                   |-> [i \in 1 .. 4 |-> 0],
      askPriceLong              |-> [i \in 1 .. 8 |-> 0],
      askSizeLong               |-> [i \in 1 .. 4 |-> 0],
      askPublicCustomerSizeLong |-> [i \in 1 .. 4 |-> 0],
      numberOfAskOrdersLong     |-> [i \in 1 .. 4 |-> 0],
      secondFiller4             |-> [i \in 1 .. 4 |-> 0] ]

(* Option 2 Sided Quote Long Message at zero, then each field in turn at the values it is checked at *)
CheckedOption2SidedQuoteLongMessage ==
    { ZeroOption2SidedQuoteLongMessage }
        \cup { [ZeroOption2SidedQuoteLongMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroOption2SidedQuoteLongMessage EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroOption2SidedQuoteLongMessage EXCEPT !.quoteIndicatorBitfield = one] : one \in Sample(1) }
        \cup { [ZeroOption2SidedQuoteLongMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroOption2SidedQuoteLongMessage EXCEPT !.bidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroOption2SidedQuoteLongMessage EXCEPT !.bidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroOption2SidedQuoteLongMessage EXCEPT !.bidPublicCustomerSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroOption2SidedQuoteLongMessage EXCEPT !.numberOfBidOrdersLong = one] : one \in Sample(4) }
        \cup { [ZeroOption2SidedQuoteLongMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroOption2SidedQuoteLongMessage EXCEPT !.askPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroOption2SidedQuoteLongMessage EXCEPT !.askSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroOption2SidedQuoteLongMessage EXCEPT !.askPublicCustomerSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroOption2SidedQuoteLongMessage EXCEPT !.numberOfAskOrdersLong = one] : one \in Sample(4) }
        \cup { [ZeroOption2SidedQuoteLongMessage EXCEPT !.secondFiller4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Complex 2 Sided Quote Long Message: 56 bytes                            *)
(***************************************************************************)

Complex2SidedQuoteLongMessage ==
    [ productId                 : Sample(4),
      status                    : Sample(1),
      quoteIndicatorBitfield    : Sample(1),
      filler2                   : Sample(2),
      bidPriceLong              : Sample(8),
      bidSizeLong               : Sample(4),
      bidPublicCustomerSizeLong : Sample(4),
      numberOfBidOrdersLong     : Sample(4),
      filler4                   : Sample(4),
      askPriceLong              : Sample(8),
      askSizeLong               : Sample(4),
      askPublicCustomerSizeLong : Sample(4),
      numberOfAskOrdersLong     : Sample(4),
      secondFiller4             : Sample(4) ]

EncodeComplex2SidedQuoteLongMessage(message) ==
    message.productId
        \o message.status
        \o message.quoteIndicatorBitfield
        \o message.filler2
        \o message.bidPriceLong
        \o message.bidSizeLong
        \o message.bidPublicCustomerSizeLong
        \o message.numberOfBidOrdersLong
        \o message.filler4
        \o message.askPriceLong
        \o message.askSizeLong
        \o message.askPublicCustomerSizeLong
        \o message.numberOfAskOrdersLong
        \o message.secondFiller4

DecodeComplex2SidedQuoteLongMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET status == ReadBytes(productId.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET quoteIndicatorBitfield == ReadBytes(status.rest, 1) IN IF ~quoteIndicatorBitfield.ok THEN Fail ELSE
    LET filler2 == ReadBytes(quoteIndicatorBitfield.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET bidPriceLong == ReadBytes(filler2.rest, 8) IN IF ~bidPriceLong.ok THEN Fail ELSE
    LET bidSizeLong == ReadBytes(bidPriceLong.rest, 4) IN IF ~bidSizeLong.ok THEN Fail ELSE
    LET bidPublicCustomerSizeLong == ReadBytes(bidSizeLong.rest, 4) IN IF ~bidPublicCustomerSizeLong.ok THEN Fail ELSE
    LET numberOfBidOrdersLong == ReadBytes(bidPublicCustomerSizeLong.rest, 4) IN IF ~numberOfBidOrdersLong.ok THEN Fail ELSE
    LET filler4 == ReadBytes(numberOfBidOrdersLong.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET askPriceLong == ReadBytes(filler4.rest, 8) IN IF ~askPriceLong.ok THEN Fail ELSE
    LET askSizeLong == ReadBytes(askPriceLong.rest, 4) IN IF ~askSizeLong.ok THEN Fail ELSE
    LET askPublicCustomerSizeLong == ReadBytes(askSizeLong.rest, 4) IN IF ~askPublicCustomerSizeLong.ok THEN Fail ELSE
    LET numberOfAskOrdersLong == ReadBytes(askPublicCustomerSizeLong.rest, 4) IN IF ~numberOfAskOrdersLong.ok THEN Fail ELSE
    LET secondFiller4 == ReadBytes(numberOfAskOrdersLong.rest, 4) IN IF ~secondFiller4.ok THEN Fail ELSE
    Ok([ productId                 |-> productId.value,
         status                    |-> status.value,
         quoteIndicatorBitfield    |-> quoteIndicatorBitfield.value,
         filler2                   |-> filler2.value,
         bidPriceLong              |-> bidPriceLong.value,
         bidSizeLong               |-> bidSizeLong.value,
         bidPublicCustomerSizeLong |-> bidPublicCustomerSizeLong.value,
         numberOfBidOrdersLong     |-> numberOfBidOrdersLong.value,
         filler4                   |-> filler4.value,
         askPriceLong              |-> askPriceLong.value,
         askSizeLong               |-> askSizeLong.value,
         askPublicCustomerSizeLong |-> askPublicCustomerSizeLong.value,
         numberOfAskOrdersLong     |-> numberOfAskOrdersLong.value,
         secondFiller4             |-> secondFiller4.value ], secondFiller4.rest)

ZeroComplex2SidedQuoteLongMessage ==
    [ productId                 |-> [i \in 1 .. 4 |-> 0],
      status                    |-> [i \in 1 .. 1 |-> 0],
      quoteIndicatorBitfield    |-> [i \in 1 .. 1 |-> 0],
      filler2                   |-> [i \in 1 .. 2 |-> 0],
      bidPriceLong              |-> [i \in 1 .. 8 |-> 0],
      bidSizeLong               |-> [i \in 1 .. 4 |-> 0],
      bidPublicCustomerSizeLong |-> [i \in 1 .. 4 |-> 0],
      numberOfBidOrdersLong     |-> [i \in 1 .. 4 |-> 0],
      filler4                   |-> [i \in 1 .. 4 |-> 0],
      askPriceLong              |-> [i \in 1 .. 8 |-> 0],
      askSizeLong               |-> [i \in 1 .. 4 |-> 0],
      askPublicCustomerSizeLong |-> [i \in 1 .. 4 |-> 0],
      numberOfAskOrdersLong     |-> [i \in 1 .. 4 |-> 0],
      secondFiller4             |-> [i \in 1 .. 4 |-> 0] ]

(* Complex 2 Sided Quote Long Message at zero, then each field in turn at the values it is checked at *)
CheckedComplex2SidedQuoteLongMessage ==
    { ZeroComplex2SidedQuoteLongMessage }
        \cup { [ZeroComplex2SidedQuoteLongMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroComplex2SidedQuoteLongMessage EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroComplex2SidedQuoteLongMessage EXCEPT !.quoteIndicatorBitfield = one] : one \in Sample(1) }
        \cup { [ZeroComplex2SidedQuoteLongMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroComplex2SidedQuoteLongMessage EXCEPT !.bidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroComplex2SidedQuoteLongMessage EXCEPT !.bidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroComplex2SidedQuoteLongMessage EXCEPT !.bidPublicCustomerSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroComplex2SidedQuoteLongMessage EXCEPT !.numberOfBidOrdersLong = one] : one \in Sample(4) }
        \cup { [ZeroComplex2SidedQuoteLongMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroComplex2SidedQuoteLongMessage EXCEPT !.askPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroComplex2SidedQuoteLongMessage EXCEPT !.askSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroComplex2SidedQuoteLongMessage EXCEPT !.askPublicCustomerSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroComplex2SidedQuoteLongMessage EXCEPT !.numberOfAskOrdersLong = one] : one \in Sample(4) }
        \cup { [ZeroComplex2SidedQuoteLongMessage EXCEPT !.secondFiller4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Option 2 Sided Quote Short Message: 24 bytes                            *)
(***************************************************************************)

Option2SidedQuoteShortMessage ==
    [ productId                  : Sample(4),
      status                     : Sample(1),
      quoteIndicatorBitfield     : Sample(1),
      filler2                    : Sample(2),
      bidPriceShort              : Sample(2),
      bidSizeShort               : Sample(2),
      bidPublicCustomerSizeShort : Sample(2),
      numberOfBidOrdersShort     : Sample(2),
      askPriceShort              : Sample(2),
      askSizeShort               : Sample(2),
      askPublicCustomerSizeShort : Sample(2),
      numberOfAskOrdersShort     : Sample(2) ]

EncodeOption2SidedQuoteShortMessage(message) ==
    message.productId
        \o message.status
        \o message.quoteIndicatorBitfield
        \o message.filler2
        \o message.bidPriceShort
        \o message.bidSizeShort
        \o message.bidPublicCustomerSizeShort
        \o message.numberOfBidOrdersShort
        \o message.askPriceShort
        \o message.askSizeShort
        \o message.askPublicCustomerSizeShort
        \o message.numberOfAskOrdersShort

DecodeOption2SidedQuoteShortMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET status == ReadBytes(productId.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET quoteIndicatorBitfield == ReadBytes(status.rest, 1) IN IF ~quoteIndicatorBitfield.ok THEN Fail ELSE
    LET filler2 == ReadBytes(quoteIndicatorBitfield.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET bidPriceShort == ReadBytes(filler2.rest, 2) IN IF ~bidPriceShort.ok THEN Fail ELSE
    LET bidSizeShort == ReadBytes(bidPriceShort.rest, 2) IN IF ~bidSizeShort.ok THEN Fail ELSE
    LET bidPublicCustomerSizeShort == ReadBytes(bidSizeShort.rest, 2) IN IF ~bidPublicCustomerSizeShort.ok THEN Fail ELSE
    LET numberOfBidOrdersShort == ReadBytes(bidPublicCustomerSizeShort.rest, 2) IN IF ~numberOfBidOrdersShort.ok THEN Fail ELSE
    LET askPriceShort == ReadBytes(numberOfBidOrdersShort.rest, 2) IN IF ~askPriceShort.ok THEN Fail ELSE
    LET askSizeShort == ReadBytes(askPriceShort.rest, 2) IN IF ~askSizeShort.ok THEN Fail ELSE
    LET askPublicCustomerSizeShort == ReadBytes(askSizeShort.rest, 2) IN IF ~askPublicCustomerSizeShort.ok THEN Fail ELSE
    LET numberOfAskOrdersShort == ReadBytes(askPublicCustomerSizeShort.rest, 2) IN IF ~numberOfAskOrdersShort.ok THEN Fail ELSE
    Ok([ productId                  |-> productId.value,
         status                     |-> status.value,
         quoteIndicatorBitfield     |-> quoteIndicatorBitfield.value,
         filler2                    |-> filler2.value,
         bidPriceShort              |-> bidPriceShort.value,
         bidSizeShort               |-> bidSizeShort.value,
         bidPublicCustomerSizeShort |-> bidPublicCustomerSizeShort.value,
         numberOfBidOrdersShort     |-> numberOfBidOrdersShort.value,
         askPriceShort              |-> askPriceShort.value,
         askSizeShort               |-> askSizeShort.value,
         askPublicCustomerSizeShort |-> askPublicCustomerSizeShort.value,
         numberOfAskOrdersShort     |-> numberOfAskOrdersShort.value ], numberOfAskOrdersShort.rest)

ZeroOption2SidedQuoteShortMessage ==
    [ productId                  |-> [i \in 1 .. 4 |-> 0],
      status                     |-> [i \in 1 .. 1 |-> 0],
      quoteIndicatorBitfield     |-> [i \in 1 .. 1 |-> 0],
      filler2                    |-> [i \in 1 .. 2 |-> 0],
      bidPriceShort              |-> [i \in 1 .. 2 |-> 0],
      bidSizeShort               |-> [i \in 1 .. 2 |-> 0],
      bidPublicCustomerSizeShort |-> [i \in 1 .. 2 |-> 0],
      numberOfBidOrdersShort     |-> [i \in 1 .. 2 |-> 0],
      askPriceShort              |-> [i \in 1 .. 2 |-> 0],
      askSizeShort               |-> [i \in 1 .. 2 |-> 0],
      askPublicCustomerSizeShort |-> [i \in 1 .. 2 |-> 0],
      numberOfAskOrdersShort     |-> [i \in 1 .. 2 |-> 0] ]

(* Option 2 Sided Quote Short Message at zero, then each field in turn at the values it is checked at *)
CheckedOption2SidedQuoteShortMessage ==
    { ZeroOption2SidedQuoteShortMessage }
        \cup { [ZeroOption2SidedQuoteShortMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroOption2SidedQuoteShortMessage EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroOption2SidedQuoteShortMessage EXCEPT !.quoteIndicatorBitfield = one] : one \in Sample(1) }
        \cup { [ZeroOption2SidedQuoteShortMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroOption2SidedQuoteShortMessage EXCEPT !.bidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroOption2SidedQuoteShortMessage EXCEPT !.bidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroOption2SidedQuoteShortMessage EXCEPT !.bidPublicCustomerSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroOption2SidedQuoteShortMessage EXCEPT !.numberOfBidOrdersShort = one] : one \in Sample(2) }
        \cup { [ZeroOption2SidedQuoteShortMessage EXCEPT !.askPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroOption2SidedQuoteShortMessage EXCEPT !.askSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroOption2SidedQuoteShortMessage EXCEPT !.askPublicCustomerSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroOption2SidedQuoteShortMessage EXCEPT !.numberOfAskOrdersShort = one] : one \in Sample(2) }

(***************************************************************************)
(* Option 1 Sided Quote Long Message: 32 bytes                             *)
(***************************************************************************)

Option1SidedQuoteLongMessage ==
    [ productId              : Sample(4),
      status                 : Sample(1),
      quoteIndicatorBitfield : Sample(1),
      filler1                : Sample(1),
      side                   : Sample(1),
      priceLong              : Sample(8),
      sizeLong               : Sample(4),
      customerSizeLong       : Sample(4),
      numberOfOrdersLong     : Sample(4),
      filler4                : Sample(4) ]

EncodeOption1SidedQuoteLongMessage(message) ==
    message.productId
        \o message.status
        \o message.quoteIndicatorBitfield
        \o message.filler1
        \o message.side
        \o message.priceLong
        \o message.sizeLong
        \o message.customerSizeLong
        \o message.numberOfOrdersLong
        \o message.filler4

DecodeOption1SidedQuoteLongMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET status == ReadBytes(productId.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET quoteIndicatorBitfield == ReadBytes(status.rest, 1) IN IF ~quoteIndicatorBitfield.ok THEN Fail ELSE
    LET filler1 == ReadBytes(quoteIndicatorBitfield.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET side == ReadBytes(filler1.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET priceLong == ReadBytes(side.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET sizeLong == ReadBytes(priceLong.rest, 4) IN IF ~sizeLong.ok THEN Fail ELSE
    LET customerSizeLong == ReadBytes(sizeLong.rest, 4) IN IF ~customerSizeLong.ok THEN Fail ELSE
    LET numberOfOrdersLong == ReadBytes(customerSizeLong.rest, 4) IN IF ~numberOfOrdersLong.ok THEN Fail ELSE
    LET filler4 == ReadBytes(numberOfOrdersLong.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    Ok([ productId              |-> productId.value,
         status                 |-> status.value,
         quoteIndicatorBitfield |-> quoteIndicatorBitfield.value,
         filler1                |-> filler1.value,
         side                   |-> side.value,
         priceLong              |-> priceLong.value,
         sizeLong               |-> sizeLong.value,
         customerSizeLong       |-> customerSizeLong.value,
         numberOfOrdersLong     |-> numberOfOrdersLong.value,
         filler4                |-> filler4.value ], filler4.rest)

ZeroOption1SidedQuoteLongMessage ==
    [ productId              |-> [i \in 1 .. 4 |-> 0],
      status                 |-> [i \in 1 .. 1 |-> 0],
      quoteIndicatorBitfield |-> [i \in 1 .. 1 |-> 0],
      filler1                |-> [i \in 1 .. 1 |-> 0],
      side                   |-> [i \in 1 .. 1 |-> 0],
      priceLong              |-> [i \in 1 .. 8 |-> 0],
      sizeLong               |-> [i \in 1 .. 4 |-> 0],
      customerSizeLong       |-> [i \in 1 .. 4 |-> 0],
      numberOfOrdersLong     |-> [i \in 1 .. 4 |-> 0],
      filler4                |-> [i \in 1 .. 4 |-> 0] ]

(* Option 1 Sided Quote Long Message at zero, then each field in turn at the values it is checked at *)
CheckedOption1SidedQuoteLongMessage ==
    { ZeroOption1SidedQuoteLongMessage }
        \cup { [ZeroOption1SidedQuoteLongMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroOption1SidedQuoteLongMessage EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroOption1SidedQuoteLongMessage EXCEPT !.quoteIndicatorBitfield = one] : one \in Sample(1) }
        \cup { [ZeroOption1SidedQuoteLongMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOption1SidedQuoteLongMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOption1SidedQuoteLongMessage EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroOption1SidedQuoteLongMessage EXCEPT !.sizeLong = one] : one \in Sample(4) }
        \cup { [ZeroOption1SidedQuoteLongMessage EXCEPT !.customerSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroOption1SidedQuoteLongMessage EXCEPT !.numberOfOrdersLong = one] : one \in Sample(4) }
        \cup { [ZeroOption1SidedQuoteLongMessage EXCEPT !.filler4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Complex 1 Sided Quote Long Message: 32 bytes                            *)
(***************************************************************************)

Complex1SidedQuoteLongMessage ==
    [ productId              : Sample(4),
      status                 : Sample(1),
      quoteIndicatorBitfield : Sample(1),
      filler1                : Sample(1),
      side                   : Sample(1),
      priceLong              : Sample(8),
      sizeLong               : Sample(4),
      customerSizeLong       : Sample(4),
      numberOfOrdersLong     : Sample(4),
      filler4                : Sample(4) ]

EncodeComplex1SidedQuoteLongMessage(message) ==
    message.productId
        \o message.status
        \o message.quoteIndicatorBitfield
        \o message.filler1
        \o message.side
        \o message.priceLong
        \o message.sizeLong
        \o message.customerSizeLong
        \o message.numberOfOrdersLong
        \o message.filler4

DecodeComplex1SidedQuoteLongMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET status == ReadBytes(productId.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET quoteIndicatorBitfield == ReadBytes(status.rest, 1) IN IF ~quoteIndicatorBitfield.ok THEN Fail ELSE
    LET filler1 == ReadBytes(quoteIndicatorBitfield.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET side == ReadBytes(filler1.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET priceLong == ReadBytes(side.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET sizeLong == ReadBytes(priceLong.rest, 4) IN IF ~sizeLong.ok THEN Fail ELSE
    LET customerSizeLong == ReadBytes(sizeLong.rest, 4) IN IF ~customerSizeLong.ok THEN Fail ELSE
    LET numberOfOrdersLong == ReadBytes(customerSizeLong.rest, 4) IN IF ~numberOfOrdersLong.ok THEN Fail ELSE
    LET filler4 == ReadBytes(numberOfOrdersLong.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    Ok([ productId              |-> productId.value,
         status                 |-> status.value,
         quoteIndicatorBitfield |-> quoteIndicatorBitfield.value,
         filler1                |-> filler1.value,
         side                   |-> side.value,
         priceLong              |-> priceLong.value,
         sizeLong               |-> sizeLong.value,
         customerSizeLong       |-> customerSizeLong.value,
         numberOfOrdersLong     |-> numberOfOrdersLong.value,
         filler4                |-> filler4.value ], filler4.rest)

ZeroComplex1SidedQuoteLongMessage ==
    [ productId              |-> [i \in 1 .. 4 |-> 0],
      status                 |-> [i \in 1 .. 1 |-> 0],
      quoteIndicatorBitfield |-> [i \in 1 .. 1 |-> 0],
      filler1                |-> [i \in 1 .. 1 |-> 0],
      side                   |-> [i \in 1 .. 1 |-> 0],
      priceLong              |-> [i \in 1 .. 8 |-> 0],
      sizeLong               |-> [i \in 1 .. 4 |-> 0],
      customerSizeLong       |-> [i \in 1 .. 4 |-> 0],
      numberOfOrdersLong     |-> [i \in 1 .. 4 |-> 0],
      filler4                |-> [i \in 1 .. 4 |-> 0] ]

(* Complex 1 Sided Quote Long Message at zero, then each field in turn at the values it is checked at *)
CheckedComplex1SidedQuoteLongMessage ==
    { ZeroComplex1SidedQuoteLongMessage }
        \cup { [ZeroComplex1SidedQuoteLongMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroComplex1SidedQuoteLongMessage EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroComplex1SidedQuoteLongMessage EXCEPT !.quoteIndicatorBitfield = one] : one \in Sample(1) }
        \cup { [ZeroComplex1SidedQuoteLongMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroComplex1SidedQuoteLongMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroComplex1SidedQuoteLongMessage EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroComplex1SidedQuoteLongMessage EXCEPT !.sizeLong = one] : one \in Sample(4) }
        \cup { [ZeroComplex1SidedQuoteLongMessage EXCEPT !.customerSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroComplex1SidedQuoteLongMessage EXCEPT !.numberOfOrdersLong = one] : one \in Sample(4) }
        \cup { [ZeroComplex1SidedQuoteLongMessage EXCEPT !.filler4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Option 1 Sided Quote Short Message: 16 bytes                            *)
(***************************************************************************)

Option1SidedQuoteShortMessage ==
    [ productId              : Sample(4),
      status                 : Sample(1),
      quoteIndicatorBitfield : Sample(1),
      filler1                : Sample(1),
      side                   : Sample(1),
      priceShort             : Sample(2),
      sizeShort              : Sample(2),
      customerSizeShort      : Sample(2),
      numberOfOrdersShort    : Sample(2) ]

EncodeOption1SidedQuoteShortMessage(message) ==
    message.productId
        \o message.status
        \o message.quoteIndicatorBitfield
        \o message.filler1
        \o message.side
        \o message.priceShort
        \o message.sizeShort
        \o message.customerSizeShort
        \o message.numberOfOrdersShort

DecodeOption1SidedQuoteShortMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET status == ReadBytes(productId.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET quoteIndicatorBitfield == ReadBytes(status.rest, 1) IN IF ~quoteIndicatorBitfield.ok THEN Fail ELSE
    LET filler1 == ReadBytes(quoteIndicatorBitfield.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET side == ReadBytes(filler1.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET priceShort == ReadBytes(side.rest, 2) IN IF ~priceShort.ok THEN Fail ELSE
    LET sizeShort == ReadBytes(priceShort.rest, 2) IN IF ~sizeShort.ok THEN Fail ELSE
    LET customerSizeShort == ReadBytes(sizeShort.rest, 2) IN IF ~customerSizeShort.ok THEN Fail ELSE
    LET numberOfOrdersShort == ReadBytes(customerSizeShort.rest, 2) IN IF ~numberOfOrdersShort.ok THEN Fail ELSE
    Ok([ productId              |-> productId.value,
         status                 |-> status.value,
         quoteIndicatorBitfield |-> quoteIndicatorBitfield.value,
         filler1                |-> filler1.value,
         side                   |-> side.value,
         priceShort             |-> priceShort.value,
         sizeShort              |-> sizeShort.value,
         customerSizeShort      |-> customerSizeShort.value,
         numberOfOrdersShort    |-> numberOfOrdersShort.value ], numberOfOrdersShort.rest)

ZeroOption1SidedQuoteShortMessage ==
    [ productId              |-> [i \in 1 .. 4 |-> 0],
      status                 |-> [i \in 1 .. 1 |-> 0],
      quoteIndicatorBitfield |-> [i \in 1 .. 1 |-> 0],
      filler1                |-> [i \in 1 .. 1 |-> 0],
      side                   |-> [i \in 1 .. 1 |-> 0],
      priceShort             |-> [i \in 1 .. 2 |-> 0],
      sizeShort              |-> [i \in 1 .. 2 |-> 0],
      customerSizeShort      |-> [i \in 1 .. 2 |-> 0],
      numberOfOrdersShort    |-> [i \in 1 .. 2 |-> 0] ]

(* Option 1 Sided Quote Short Message at zero, then each field in turn at the values it is checked at *)
CheckedOption1SidedQuoteShortMessage ==
    { ZeroOption1SidedQuoteShortMessage }
        \cup { [ZeroOption1SidedQuoteShortMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroOption1SidedQuoteShortMessage EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroOption1SidedQuoteShortMessage EXCEPT !.quoteIndicatorBitfield = one] : one \in Sample(1) }
        \cup { [ZeroOption1SidedQuoteShortMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOption1SidedQuoteShortMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOption1SidedQuoteShortMessage EXCEPT !.priceShort = one] : one \in Sample(2) }
        \cup { [ZeroOption1SidedQuoteShortMessage EXCEPT !.sizeShort = one] : one \in Sample(2) }
        \cup { [ZeroOption1SidedQuoteShortMessage EXCEPT !.customerSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroOption1SidedQuoteShortMessage EXCEPT !.numberOfOrdersShort = one] : one \in Sample(2) }

(***************************************************************************)
(* Option Request For Quote Message: 8 bytes                               *)
(***************************************************************************)

OptionRequestForQuoteMessage ==
    [ productId : Sample(4),
      sizeLong  : Sample(4) ]

EncodeOptionRequestForQuoteMessage(message) ==
    message.productId
        \o message.sizeLong

DecodeOptionRequestForQuoteMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET sizeLong == ReadBytes(productId.rest, 4) IN IF ~sizeLong.ok THEN Fail ELSE
    Ok([ productId |-> productId.value,
         sizeLong  |-> sizeLong.value ], sizeLong.rest)

ZeroOptionRequestForQuoteMessage ==
    [ productId |-> [i \in 1 .. 4 |-> 0],
      sizeLong  |-> [i \in 1 .. 4 |-> 0] ]

(* Option Request For Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionRequestForQuoteMessage ==
    { ZeroOptionRequestForQuoteMessage }
        \cup { [ZeroOptionRequestForQuoteMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroOptionRequestForQuoteMessage EXCEPT !.sizeLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Option Trade Message: 48 bytes                                          *)
(***************************************************************************)

OptionTradeMessage ==
    [ productId              : Sample(4),
      tradeNumber            : Sample(4),
      tradePrice             : Sample(8),
      tradeVolume            : Sample(4),
      tradeIndicatorOpraCode : Sample(1),
      customerIndicator      : Sample(1),
      filler2                : Sample(2),
      matchNumber            : Sample(8),
      auctionId              : Sample(4),
      filler12               : Sample(12) ]

EncodeOptionTradeMessage(message) ==
    message.productId
        \o message.tradeNumber
        \o message.tradePrice
        \o message.tradeVolume
        \o message.tradeIndicatorOpraCode
        \o message.customerIndicator
        \o message.filler2
        \o message.matchNumber
        \o message.auctionId
        \o message.filler12

DecodeOptionTradeMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(productId.rest, 4) IN IF ~tradeNumber.ok THEN Fail ELSE
    LET tradePrice == ReadBytes(tradeNumber.rest, 8) IN IF ~tradePrice.ok THEN Fail ELSE
    LET tradeVolume == ReadBytes(tradePrice.rest, 4) IN IF ~tradeVolume.ok THEN Fail ELSE
    LET tradeIndicatorOpraCode == ReadBytes(tradeVolume.rest, 1) IN IF ~tradeIndicatorOpraCode.ok THEN Fail ELSE
    LET customerIndicator == ReadBytes(tradeIndicatorOpraCode.rest, 1) IN IF ~customerIndicator.ok THEN Fail ELSE
    LET filler2 == ReadBytes(customerIndicator.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(filler2.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    LET auctionId == ReadBytes(matchNumber.rest, 4) IN IF ~auctionId.ok THEN Fail ELSE
    LET filler12 == ReadBytes(auctionId.rest, 12) IN IF ~filler12.ok THEN Fail ELSE
    Ok([ productId              |-> productId.value,
         tradeNumber            |-> tradeNumber.value,
         tradePrice             |-> tradePrice.value,
         tradeVolume            |-> tradeVolume.value,
         tradeIndicatorOpraCode |-> tradeIndicatorOpraCode.value,
         customerIndicator      |-> customerIndicator.value,
         filler2                |-> filler2.value,
         matchNumber            |-> matchNumber.value,
         auctionId              |-> auctionId.value,
         filler12               |-> filler12.value ], filler12.rest)

ZeroOptionTradeMessage ==
    [ productId              |-> [i \in 1 .. 4 |-> 0],
      tradeNumber            |-> [i \in 1 .. 4 |-> 0],
      tradePrice             |-> [i \in 1 .. 8 |-> 0],
      tradeVolume            |-> [i \in 1 .. 4 |-> 0],
      tradeIndicatorOpraCode |-> [i \in 1 .. 1 |-> 0],
      customerIndicator      |-> [i \in 1 .. 1 |-> 0],
      filler2                |-> [i \in 1 .. 2 |-> 0],
      matchNumber            |-> [i \in 1 .. 8 |-> 0],
      auctionId              |-> [i \in 1 .. 4 |-> 0],
      filler12               |-> [i \in 1 .. 12 |-> 0] ]

(* Option Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionTradeMessage ==
    { ZeroOptionTradeMessage }
        \cup { [ZeroOptionTradeMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.tradeNumber = one] : one \in Sample(4) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.tradePrice = one] : one \in Sample(8) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.tradeVolume = one] : one \in Sample(4) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.tradeIndicatorOpraCode = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.customerIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.auctionId = one] : one \in Sample(4) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.filler12 = one] : one \in Sample(12) }

(***************************************************************************)
(* Option Trade Cancel Message: 48 bytes                                   *)
(***************************************************************************)

OptionTradeCancelMessage ==
    [ productId              : Sample(4),
      tradeNumber            : Sample(4),
      tradePrice             : Sample(8),
      tradeVolume            : Sample(4),
      tradeIndicatorOpraCode : Sample(1),
      customerIndicator      : Sample(1),
      filler2                : Sample(2),
      matchNumber            : Sample(8),
      auctionId              : Sample(4),
      filler12               : Sample(12) ]

EncodeOptionTradeCancelMessage(message) ==
    message.productId
        \o message.tradeNumber
        \o message.tradePrice
        \o message.tradeVolume
        \o message.tradeIndicatorOpraCode
        \o message.customerIndicator
        \o message.filler2
        \o message.matchNumber
        \o message.auctionId
        \o message.filler12

DecodeOptionTradeCancelMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(productId.rest, 4) IN IF ~tradeNumber.ok THEN Fail ELSE
    LET tradePrice == ReadBytes(tradeNumber.rest, 8) IN IF ~tradePrice.ok THEN Fail ELSE
    LET tradeVolume == ReadBytes(tradePrice.rest, 4) IN IF ~tradeVolume.ok THEN Fail ELSE
    LET tradeIndicatorOpraCode == ReadBytes(tradeVolume.rest, 1) IN IF ~tradeIndicatorOpraCode.ok THEN Fail ELSE
    LET customerIndicator == ReadBytes(tradeIndicatorOpraCode.rest, 1) IN IF ~customerIndicator.ok THEN Fail ELSE
    LET filler2 == ReadBytes(customerIndicator.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(filler2.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    LET auctionId == ReadBytes(matchNumber.rest, 4) IN IF ~auctionId.ok THEN Fail ELSE
    LET filler12 == ReadBytes(auctionId.rest, 12) IN IF ~filler12.ok THEN Fail ELSE
    Ok([ productId              |-> productId.value,
         tradeNumber            |-> tradeNumber.value,
         tradePrice             |-> tradePrice.value,
         tradeVolume            |-> tradeVolume.value,
         tradeIndicatorOpraCode |-> tradeIndicatorOpraCode.value,
         customerIndicator      |-> customerIndicator.value,
         filler2                |-> filler2.value,
         matchNumber            |-> matchNumber.value,
         auctionId              |-> auctionId.value,
         filler12               |-> filler12.value ], filler12.rest)

ZeroOptionTradeCancelMessage ==
    [ productId              |-> [i \in 1 .. 4 |-> 0],
      tradeNumber            |-> [i \in 1 .. 4 |-> 0],
      tradePrice             |-> [i \in 1 .. 8 |-> 0],
      tradeVolume            |-> [i \in 1 .. 4 |-> 0],
      tradeIndicatorOpraCode |-> [i \in 1 .. 1 |-> 0],
      customerIndicator      |-> [i \in 1 .. 1 |-> 0],
      filler2                |-> [i \in 1 .. 2 |-> 0],
      matchNumber            |-> [i \in 1 .. 8 |-> 0],
      auctionId              |-> [i \in 1 .. 4 |-> 0],
      filler12               |-> [i \in 1 .. 12 |-> 0] ]

(* Option Trade Cancel Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionTradeCancelMessage ==
    { ZeroOptionTradeCancelMessage }
        \cup { [ZeroOptionTradeCancelMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroOptionTradeCancelMessage EXCEPT !.tradeNumber = one] : one \in Sample(4) }
        \cup { [ZeroOptionTradeCancelMessage EXCEPT !.tradePrice = one] : one \in Sample(8) }
        \cup { [ZeroOptionTradeCancelMessage EXCEPT !.tradeVolume = one] : one \in Sample(4) }
        \cup { [ZeroOptionTradeCancelMessage EXCEPT !.tradeIndicatorOpraCode = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeCancelMessage EXCEPT !.customerIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeCancelMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroOptionTradeCancelMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }
        \cup { [ZeroOptionTradeCancelMessage EXCEPT !.auctionId = one] : one \in Sample(4) }
        \cup { [ZeroOptionTradeCancelMessage EXCEPT !.filler12 = one] : one \in Sample(12) }

(***************************************************************************)
(* Complex Order Trade Message: 48 bytes                                   *)
(***************************************************************************)

ComplexOrderTradeMessage ==
    [ productId              : Sample(4),
      tradeNumber            : Sample(4),
      tradePrice             : Sample(8),
      tradeVolume            : Sample(4),
      tradeIndicatorOpraCode : Sample(1),
      customerIndicator      : Sample(1),
      filler2                : Sample(2),
      matchNumber            : Sample(8),
      auctionId              : Sample(4),
      filler12               : Sample(12) ]

EncodeComplexOrderTradeMessage(message) ==
    message.productId
        \o message.tradeNumber
        \o message.tradePrice
        \o message.tradeVolume
        \o message.tradeIndicatorOpraCode
        \o message.customerIndicator
        \o message.filler2
        \o message.matchNumber
        \o message.auctionId
        \o message.filler12

DecodeComplexOrderTradeMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(productId.rest, 4) IN IF ~tradeNumber.ok THEN Fail ELSE
    LET tradePrice == ReadBytes(tradeNumber.rest, 8) IN IF ~tradePrice.ok THEN Fail ELSE
    LET tradeVolume == ReadBytes(tradePrice.rest, 4) IN IF ~tradeVolume.ok THEN Fail ELSE
    LET tradeIndicatorOpraCode == ReadBytes(tradeVolume.rest, 1) IN IF ~tradeIndicatorOpraCode.ok THEN Fail ELSE
    LET customerIndicator == ReadBytes(tradeIndicatorOpraCode.rest, 1) IN IF ~customerIndicator.ok THEN Fail ELSE
    LET filler2 == ReadBytes(customerIndicator.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(filler2.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    LET auctionId == ReadBytes(matchNumber.rest, 4) IN IF ~auctionId.ok THEN Fail ELSE
    LET filler12 == ReadBytes(auctionId.rest, 12) IN IF ~filler12.ok THEN Fail ELSE
    Ok([ productId              |-> productId.value,
         tradeNumber            |-> tradeNumber.value,
         tradePrice             |-> tradePrice.value,
         tradeVolume            |-> tradeVolume.value,
         tradeIndicatorOpraCode |-> tradeIndicatorOpraCode.value,
         customerIndicator      |-> customerIndicator.value,
         filler2                |-> filler2.value,
         matchNumber            |-> matchNumber.value,
         auctionId              |-> auctionId.value,
         filler12               |-> filler12.value ], filler12.rest)

ZeroComplexOrderTradeMessage ==
    [ productId              |-> [i \in 1 .. 4 |-> 0],
      tradeNumber            |-> [i \in 1 .. 4 |-> 0],
      tradePrice             |-> [i \in 1 .. 8 |-> 0],
      tradeVolume            |-> [i \in 1 .. 4 |-> 0],
      tradeIndicatorOpraCode |-> [i \in 1 .. 1 |-> 0],
      customerIndicator      |-> [i \in 1 .. 1 |-> 0],
      filler2                |-> [i \in 1 .. 2 |-> 0],
      matchNumber            |-> [i \in 1 .. 8 |-> 0],
      auctionId              |-> [i \in 1 .. 4 |-> 0],
      filler12               |-> [i \in 1 .. 12 |-> 0] ]

(* Complex Order Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexOrderTradeMessage ==
    { ZeroComplexOrderTradeMessage }
        \cup { [ZeroComplexOrderTradeMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroComplexOrderTradeMessage EXCEPT !.tradeNumber = one] : one \in Sample(4) }
        \cup { [ZeroComplexOrderTradeMessage EXCEPT !.tradePrice = one] : one \in Sample(8) }
        \cup { [ZeroComplexOrderTradeMessage EXCEPT !.tradeVolume = one] : one \in Sample(4) }
        \cup { [ZeroComplexOrderTradeMessage EXCEPT !.tradeIndicatorOpraCode = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderTradeMessage EXCEPT !.customerIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderTradeMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroComplexOrderTradeMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }
        \cup { [ZeroComplexOrderTradeMessage EXCEPT !.auctionId = one] : one \in Sample(4) }
        \cup { [ZeroComplexOrderTradeMessage EXCEPT !.filler12 = one] : one \in Sample(12) }

(***************************************************************************)
(* Complex Order Trade Cancel Message: 48 bytes                            *)
(***************************************************************************)

ComplexOrderTradeCancelMessage ==
    [ productId              : Sample(4),
      tradeNumber            : Sample(4),
      tradePrice             : Sample(8),
      tradeVolume            : Sample(4),
      tradeIndicatorOpraCode : Sample(1),
      customerIndicator      : Sample(1),
      filler2                : Sample(2),
      matchNumber            : Sample(8),
      auctionId              : Sample(4),
      filler12               : Sample(12) ]

EncodeComplexOrderTradeCancelMessage(message) ==
    message.productId
        \o message.tradeNumber
        \o message.tradePrice
        \o message.tradeVolume
        \o message.tradeIndicatorOpraCode
        \o message.customerIndicator
        \o message.filler2
        \o message.matchNumber
        \o message.auctionId
        \o message.filler12

DecodeComplexOrderTradeCancelMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(productId.rest, 4) IN IF ~tradeNumber.ok THEN Fail ELSE
    LET tradePrice == ReadBytes(tradeNumber.rest, 8) IN IF ~tradePrice.ok THEN Fail ELSE
    LET tradeVolume == ReadBytes(tradePrice.rest, 4) IN IF ~tradeVolume.ok THEN Fail ELSE
    LET tradeIndicatorOpraCode == ReadBytes(tradeVolume.rest, 1) IN IF ~tradeIndicatorOpraCode.ok THEN Fail ELSE
    LET customerIndicator == ReadBytes(tradeIndicatorOpraCode.rest, 1) IN IF ~customerIndicator.ok THEN Fail ELSE
    LET filler2 == ReadBytes(customerIndicator.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(filler2.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    LET auctionId == ReadBytes(matchNumber.rest, 4) IN IF ~auctionId.ok THEN Fail ELSE
    LET filler12 == ReadBytes(auctionId.rest, 12) IN IF ~filler12.ok THEN Fail ELSE
    Ok([ productId              |-> productId.value,
         tradeNumber            |-> tradeNumber.value,
         tradePrice             |-> tradePrice.value,
         tradeVolume            |-> tradeVolume.value,
         tradeIndicatorOpraCode |-> tradeIndicatorOpraCode.value,
         customerIndicator      |-> customerIndicator.value,
         filler2                |-> filler2.value,
         matchNumber            |-> matchNumber.value,
         auctionId              |-> auctionId.value,
         filler12               |-> filler12.value ], filler12.rest)

ZeroComplexOrderTradeCancelMessage ==
    [ productId              |-> [i \in 1 .. 4 |-> 0],
      tradeNumber            |-> [i \in 1 .. 4 |-> 0],
      tradePrice             |-> [i \in 1 .. 8 |-> 0],
      tradeVolume            |-> [i \in 1 .. 4 |-> 0],
      tradeIndicatorOpraCode |-> [i \in 1 .. 1 |-> 0],
      customerIndicator      |-> [i \in 1 .. 1 |-> 0],
      filler2                |-> [i \in 1 .. 2 |-> 0],
      matchNumber            |-> [i \in 1 .. 8 |-> 0],
      auctionId              |-> [i \in 1 .. 4 |-> 0],
      filler12               |-> [i \in 1 .. 12 |-> 0] ]

(* Complex Order Trade Cancel Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexOrderTradeCancelMessage ==
    { ZeroComplexOrderTradeCancelMessage }
        \cup { [ZeroComplexOrderTradeCancelMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroComplexOrderTradeCancelMessage EXCEPT !.tradeNumber = one] : one \in Sample(4) }
        \cup { [ZeroComplexOrderTradeCancelMessage EXCEPT !.tradePrice = one] : one \in Sample(8) }
        \cup { [ZeroComplexOrderTradeCancelMessage EXCEPT !.tradeVolume = one] : one \in Sample(4) }
        \cup { [ZeroComplexOrderTradeCancelMessage EXCEPT !.tradeIndicatorOpraCode = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderTradeCancelMessage EXCEPT !.customerIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderTradeCancelMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroComplexOrderTradeCancelMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }
        \cup { [ZeroComplexOrderTradeCancelMessage EXCEPT !.auctionId = one] : one \in Sample(4) }
        \cup { [ZeroComplexOrderTradeCancelMessage EXCEPT !.filler12 = one] : one \in Sample(12) }

(***************************************************************************)
(* Option Auction Message: 48 bytes                                        *)
(***************************************************************************)

OptionAuctionMessage ==
    [ productId          : Sample(4),
      auctionIdOrOrderId : Sample(4),
      type               : Sample(1),
      auctionStatus      : Sample(1),
      filler5            : Sample(5),
      side               : Sample(1),
      priceLong          : Sample(8),
      sizeLong           : Sample(4),
      customerIndicator  : Sample(1),
      filler9            : Sample(9),
      firmId             : Sample(2),
      endTime            : Sample(8) ]

EncodeOptionAuctionMessage(message) ==
    message.productId
        \o message.auctionIdOrOrderId
        \o message.type
        \o message.auctionStatus
        \o message.filler5
        \o message.side
        \o message.priceLong
        \o message.sizeLong
        \o message.customerIndicator
        \o message.filler9
        \o message.firmId
        \o message.endTime

DecodeOptionAuctionMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET auctionIdOrOrderId == ReadBytes(productId.rest, 4) IN IF ~auctionIdOrOrderId.ok THEN Fail ELSE
    LET type == ReadBytes(auctionIdOrOrderId.rest, 1) IN IF ~type.ok THEN Fail ELSE
    LET auctionStatus == ReadBytes(type.rest, 1) IN IF ~auctionStatus.ok THEN Fail ELSE
    LET filler5 == ReadBytes(auctionStatus.rest, 5) IN IF ~filler5.ok THEN Fail ELSE
    LET side == ReadBytes(filler5.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET priceLong == ReadBytes(side.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET sizeLong == ReadBytes(priceLong.rest, 4) IN IF ~sizeLong.ok THEN Fail ELSE
    LET customerIndicator == ReadBytes(sizeLong.rest, 1) IN IF ~customerIndicator.ok THEN Fail ELSE
    LET filler9 == ReadBytes(customerIndicator.rest, 9) IN IF ~filler9.ok THEN Fail ELSE
    LET firmId == ReadBytes(filler9.rest, 2) IN IF ~firmId.ok THEN Fail ELSE
    LET endTime == ReadBytes(firmId.rest, 8) IN IF ~endTime.ok THEN Fail ELSE
    Ok([ productId          |-> productId.value,
         auctionIdOrOrderId |-> auctionIdOrOrderId.value,
         type               |-> type.value,
         auctionStatus      |-> auctionStatus.value,
         filler5            |-> filler5.value,
         side               |-> side.value,
         priceLong          |-> priceLong.value,
         sizeLong           |-> sizeLong.value,
         customerIndicator  |-> customerIndicator.value,
         filler9            |-> filler9.value,
         firmId             |-> firmId.value,
         endTime            |-> endTime.value ], endTime.rest)

ZeroOptionAuctionMessage ==
    [ productId          |-> [i \in 1 .. 4 |-> 0],
      auctionIdOrOrderId |-> [i \in 1 .. 4 |-> 0],
      type               |-> [i \in 1 .. 1 |-> 0],
      auctionStatus      |-> [i \in 1 .. 1 |-> 0],
      filler5            |-> [i \in 1 .. 5 |-> 0],
      side               |-> [i \in 1 .. 1 |-> 0],
      priceLong          |-> [i \in 1 .. 8 |-> 0],
      sizeLong           |-> [i \in 1 .. 4 |-> 0],
      customerIndicator  |-> [i \in 1 .. 1 |-> 0],
      filler9            |-> [i \in 1 .. 9 |-> 0],
      firmId             |-> [i \in 1 .. 2 |-> 0],
      endTime            |-> [i \in 1 .. 8 |-> 0] ]

(* Option Auction Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionAuctionMessage ==
    { ZeroOptionAuctionMessage }
        \cup { [ZeroOptionAuctionMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroOptionAuctionMessage EXCEPT !.auctionIdOrOrderId = one] : one \in Sample(4) }
        \cup { [ZeroOptionAuctionMessage EXCEPT !.type = one] : one \in Sample(1) }
        \cup { [ZeroOptionAuctionMessage EXCEPT !.auctionStatus = one] : one \in Sample(1) }
        \cup { [ZeroOptionAuctionMessage EXCEPT !.filler5 = one] : one \in Sample(5) }
        \cup { [ZeroOptionAuctionMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOptionAuctionMessage EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroOptionAuctionMessage EXCEPT !.sizeLong = one] : one \in Sample(4) }
        \cup { [ZeroOptionAuctionMessage EXCEPT !.customerIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOptionAuctionMessage EXCEPT !.filler9 = one] : one \in Sample(9) }
        \cup { [ZeroOptionAuctionMessage EXCEPT !.firmId = one] : one \in Sample(2) }
        \cup { [ZeroOptionAuctionMessage EXCEPT !.endTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Option Exposition Message: 48 bytes                                     *)
(***************************************************************************)

OptionExpositionMessage ==
    [ productId          : Sample(4),
      auctionIdOrOrderId : Sample(4),
      type               : Sample(1),
      auctionStatus      : Sample(1),
      filler5            : Sample(5),
      side               : Sample(1),
      priceLong          : Sample(8),
      sizeLong           : Sample(4),
      customerIndicator  : Sample(1),
      filler9            : Sample(9),
      firmId             : Sample(2),
      endTime            : Sample(8) ]

EncodeOptionExpositionMessage(message) ==
    message.productId
        \o message.auctionIdOrOrderId
        \o message.type
        \o message.auctionStatus
        \o message.filler5
        \o message.side
        \o message.priceLong
        \o message.sizeLong
        \o message.customerIndicator
        \o message.filler9
        \o message.firmId
        \o message.endTime

DecodeOptionExpositionMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET auctionIdOrOrderId == ReadBytes(productId.rest, 4) IN IF ~auctionIdOrOrderId.ok THEN Fail ELSE
    LET type == ReadBytes(auctionIdOrOrderId.rest, 1) IN IF ~type.ok THEN Fail ELSE
    LET auctionStatus == ReadBytes(type.rest, 1) IN IF ~auctionStatus.ok THEN Fail ELSE
    LET filler5 == ReadBytes(auctionStatus.rest, 5) IN IF ~filler5.ok THEN Fail ELSE
    LET side == ReadBytes(filler5.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET priceLong == ReadBytes(side.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET sizeLong == ReadBytes(priceLong.rest, 4) IN IF ~sizeLong.ok THEN Fail ELSE
    LET customerIndicator == ReadBytes(sizeLong.rest, 1) IN IF ~customerIndicator.ok THEN Fail ELSE
    LET filler9 == ReadBytes(customerIndicator.rest, 9) IN IF ~filler9.ok THEN Fail ELSE
    LET firmId == ReadBytes(filler9.rest, 2) IN IF ~firmId.ok THEN Fail ELSE
    LET endTime == ReadBytes(firmId.rest, 8) IN IF ~endTime.ok THEN Fail ELSE
    Ok([ productId          |-> productId.value,
         auctionIdOrOrderId |-> auctionIdOrOrderId.value,
         type               |-> type.value,
         auctionStatus      |-> auctionStatus.value,
         filler5            |-> filler5.value,
         side               |-> side.value,
         priceLong          |-> priceLong.value,
         sizeLong           |-> sizeLong.value,
         customerIndicator  |-> customerIndicator.value,
         filler9            |-> filler9.value,
         firmId             |-> firmId.value,
         endTime            |-> endTime.value ], endTime.rest)

ZeroOptionExpositionMessage ==
    [ productId          |-> [i \in 1 .. 4 |-> 0],
      auctionIdOrOrderId |-> [i \in 1 .. 4 |-> 0],
      type               |-> [i \in 1 .. 1 |-> 0],
      auctionStatus      |-> [i \in 1 .. 1 |-> 0],
      filler5            |-> [i \in 1 .. 5 |-> 0],
      side               |-> [i \in 1 .. 1 |-> 0],
      priceLong          |-> [i \in 1 .. 8 |-> 0],
      sizeLong           |-> [i \in 1 .. 4 |-> 0],
      customerIndicator  |-> [i \in 1 .. 1 |-> 0],
      filler9            |-> [i \in 1 .. 9 |-> 0],
      firmId             |-> [i \in 1 .. 2 |-> 0],
      endTime            |-> [i \in 1 .. 8 |-> 0] ]

(* Option Exposition Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionExpositionMessage ==
    { ZeroOptionExpositionMessage }
        \cup { [ZeroOptionExpositionMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroOptionExpositionMessage EXCEPT !.auctionIdOrOrderId = one] : one \in Sample(4) }
        \cup { [ZeroOptionExpositionMessage EXCEPT !.type = one] : one \in Sample(1) }
        \cup { [ZeroOptionExpositionMessage EXCEPT !.auctionStatus = one] : one \in Sample(1) }
        \cup { [ZeroOptionExpositionMessage EXCEPT !.filler5 = one] : one \in Sample(5) }
        \cup { [ZeroOptionExpositionMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOptionExpositionMessage EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroOptionExpositionMessage EXCEPT !.sizeLong = one] : one \in Sample(4) }
        \cup { [ZeroOptionExpositionMessage EXCEPT !.customerIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOptionExpositionMessage EXCEPT !.filler9 = one] : one \in Sample(9) }
        \cup { [ZeroOptionExpositionMessage EXCEPT !.firmId = one] : one \in Sample(2) }
        \cup { [ZeroOptionExpositionMessage EXCEPT !.endTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Complex Order Auction Message: 48 bytes                                 *)
(***************************************************************************)

ComplexOrderAuctionMessage ==
    [ productId          : Sample(4),
      auctionIdOrOrderId : Sample(4),
      type               : Sample(1),
      auctionStatus      : Sample(1),
      filler5            : Sample(5),
      side               : Sample(1),
      priceLong          : Sample(8),
      sizeLong           : Sample(4),
      customerIndicator  : Sample(1),
      filler9            : Sample(9),
      firmId             : Sample(2),
      endTime            : Sample(8) ]

EncodeComplexOrderAuctionMessage(message) ==
    message.productId
        \o message.auctionIdOrOrderId
        \o message.type
        \o message.auctionStatus
        \o message.filler5
        \o message.side
        \o message.priceLong
        \o message.sizeLong
        \o message.customerIndicator
        \o message.filler9
        \o message.firmId
        \o message.endTime

DecodeComplexOrderAuctionMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET auctionIdOrOrderId == ReadBytes(productId.rest, 4) IN IF ~auctionIdOrOrderId.ok THEN Fail ELSE
    LET type == ReadBytes(auctionIdOrOrderId.rest, 1) IN IF ~type.ok THEN Fail ELSE
    LET auctionStatus == ReadBytes(type.rest, 1) IN IF ~auctionStatus.ok THEN Fail ELSE
    LET filler5 == ReadBytes(auctionStatus.rest, 5) IN IF ~filler5.ok THEN Fail ELSE
    LET side == ReadBytes(filler5.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET priceLong == ReadBytes(side.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET sizeLong == ReadBytes(priceLong.rest, 4) IN IF ~sizeLong.ok THEN Fail ELSE
    LET customerIndicator == ReadBytes(sizeLong.rest, 1) IN IF ~customerIndicator.ok THEN Fail ELSE
    LET filler9 == ReadBytes(customerIndicator.rest, 9) IN IF ~filler9.ok THEN Fail ELSE
    LET firmId == ReadBytes(filler9.rest, 2) IN IF ~firmId.ok THEN Fail ELSE
    LET endTime == ReadBytes(firmId.rest, 8) IN IF ~endTime.ok THEN Fail ELSE
    Ok([ productId          |-> productId.value,
         auctionIdOrOrderId |-> auctionIdOrOrderId.value,
         type               |-> type.value,
         auctionStatus      |-> auctionStatus.value,
         filler5            |-> filler5.value,
         side               |-> side.value,
         priceLong          |-> priceLong.value,
         sizeLong           |-> sizeLong.value,
         customerIndicator  |-> customerIndicator.value,
         filler9            |-> filler9.value,
         firmId             |-> firmId.value,
         endTime            |-> endTime.value ], endTime.rest)

ZeroComplexOrderAuctionMessage ==
    [ productId          |-> [i \in 1 .. 4 |-> 0],
      auctionIdOrOrderId |-> [i \in 1 .. 4 |-> 0],
      type               |-> [i \in 1 .. 1 |-> 0],
      auctionStatus      |-> [i \in 1 .. 1 |-> 0],
      filler5            |-> [i \in 1 .. 5 |-> 0],
      side               |-> [i \in 1 .. 1 |-> 0],
      priceLong          |-> [i \in 1 .. 8 |-> 0],
      sizeLong           |-> [i \in 1 .. 4 |-> 0],
      customerIndicator  |-> [i \in 1 .. 1 |-> 0],
      filler9            |-> [i \in 1 .. 9 |-> 0],
      firmId             |-> [i \in 1 .. 2 |-> 0],
      endTime            |-> [i \in 1 .. 8 |-> 0] ]

(* Complex Order Auction Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexOrderAuctionMessage ==
    { ZeroComplexOrderAuctionMessage }
        \cup { [ZeroComplexOrderAuctionMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroComplexOrderAuctionMessage EXCEPT !.auctionIdOrOrderId = one] : one \in Sample(4) }
        \cup { [ZeroComplexOrderAuctionMessage EXCEPT !.type = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderAuctionMessage EXCEPT !.auctionStatus = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderAuctionMessage EXCEPT !.filler5 = one] : one \in Sample(5) }
        \cup { [ZeroComplexOrderAuctionMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderAuctionMessage EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroComplexOrderAuctionMessage EXCEPT !.sizeLong = one] : one \in Sample(4) }
        \cup { [ZeroComplexOrderAuctionMessage EXCEPT !.customerIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderAuctionMessage EXCEPT !.filler9 = one] : one \in Sample(9) }
        \cup { [ZeroComplexOrderAuctionMessage EXCEPT !.firmId = one] : one \in Sample(2) }
        \cup { [ZeroComplexOrderAuctionMessage EXCEPT !.endTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Complex Order Exposition Message: 48 bytes                              *)
(***************************************************************************)

ComplexOrderExpositionMessage ==
    [ productId          : Sample(4),
      auctionIdOrOrderId : Sample(4),
      type               : Sample(1),
      auctionStatus      : Sample(1),
      filler5            : Sample(5),
      side               : Sample(1),
      priceLong          : Sample(8),
      sizeLong           : Sample(4),
      customerIndicator  : Sample(1),
      filler9            : Sample(9),
      firmId             : Sample(2),
      endTime            : Sample(8) ]

EncodeComplexOrderExpositionMessage(message) ==
    message.productId
        \o message.auctionIdOrOrderId
        \o message.type
        \o message.auctionStatus
        \o message.filler5
        \o message.side
        \o message.priceLong
        \o message.sizeLong
        \o message.customerIndicator
        \o message.filler9
        \o message.firmId
        \o message.endTime

DecodeComplexOrderExpositionMessage(bytes) ==
    LET productId == ReadBytes(bytes, 4) IN IF ~productId.ok THEN Fail ELSE
    LET auctionIdOrOrderId == ReadBytes(productId.rest, 4) IN IF ~auctionIdOrOrderId.ok THEN Fail ELSE
    LET type == ReadBytes(auctionIdOrOrderId.rest, 1) IN IF ~type.ok THEN Fail ELSE
    LET auctionStatus == ReadBytes(type.rest, 1) IN IF ~auctionStatus.ok THEN Fail ELSE
    LET filler5 == ReadBytes(auctionStatus.rest, 5) IN IF ~filler5.ok THEN Fail ELSE
    LET side == ReadBytes(filler5.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET priceLong == ReadBytes(side.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET sizeLong == ReadBytes(priceLong.rest, 4) IN IF ~sizeLong.ok THEN Fail ELSE
    LET customerIndicator == ReadBytes(sizeLong.rest, 1) IN IF ~customerIndicator.ok THEN Fail ELSE
    LET filler9 == ReadBytes(customerIndicator.rest, 9) IN IF ~filler9.ok THEN Fail ELSE
    LET firmId == ReadBytes(filler9.rest, 2) IN IF ~firmId.ok THEN Fail ELSE
    LET endTime == ReadBytes(firmId.rest, 8) IN IF ~endTime.ok THEN Fail ELSE
    Ok([ productId          |-> productId.value,
         auctionIdOrOrderId |-> auctionIdOrOrderId.value,
         type               |-> type.value,
         auctionStatus      |-> auctionStatus.value,
         filler5            |-> filler5.value,
         side               |-> side.value,
         priceLong          |-> priceLong.value,
         sizeLong           |-> sizeLong.value,
         customerIndicator  |-> customerIndicator.value,
         filler9            |-> filler9.value,
         firmId             |-> firmId.value,
         endTime            |-> endTime.value ], endTime.rest)

ZeroComplexOrderExpositionMessage ==
    [ productId          |-> [i \in 1 .. 4 |-> 0],
      auctionIdOrOrderId |-> [i \in 1 .. 4 |-> 0],
      type               |-> [i \in 1 .. 1 |-> 0],
      auctionStatus      |-> [i \in 1 .. 1 |-> 0],
      filler5            |-> [i \in 1 .. 5 |-> 0],
      side               |-> [i \in 1 .. 1 |-> 0],
      priceLong          |-> [i \in 1 .. 8 |-> 0],
      sizeLong           |-> [i \in 1 .. 4 |-> 0],
      customerIndicator  |-> [i \in 1 .. 1 |-> 0],
      filler9            |-> [i \in 1 .. 9 |-> 0],
      firmId             |-> [i \in 1 .. 2 |-> 0],
      endTime            |-> [i \in 1 .. 8 |-> 0] ]

(* Complex Order Exposition Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexOrderExpositionMessage ==
    { ZeroComplexOrderExpositionMessage }
        \cup { [ZeroComplexOrderExpositionMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroComplexOrderExpositionMessage EXCEPT !.auctionIdOrOrderId = one] : one \in Sample(4) }
        \cup { [ZeroComplexOrderExpositionMessage EXCEPT !.type = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderExpositionMessage EXCEPT !.auctionStatus = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderExpositionMessage EXCEPT !.filler5 = one] : one \in Sample(5) }
        \cup { [ZeroComplexOrderExpositionMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderExpositionMessage EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroComplexOrderExpositionMessage EXCEPT !.sizeLong = one] : one \in Sample(4) }
        \cup { [ZeroComplexOrderExpositionMessage EXCEPT !.customerIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderExpositionMessage EXCEPT !.filler9 = one] : one \in Sample(9) }
        \cup { [ZeroComplexOrderExpositionMessage EXCEPT !.firmId = one] : one \in Sample(2) }
        \cup { [ZeroComplexOrderExpositionMessage EXCEPT !.endTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Trading Status Message: 40 bytes                                        *)
(***************************************************************************)

TradingStatusMessage ==
    [ group                   : Sample(2),
      uniqueGroupId           : Sample(2),
      underlyingSymbol        : Sample(10),
      status                  : Sample(1),
      openingType             : Sample(1),
      groupTradingEligibility : Sample(1),
      currentTradingSession   : Sample(1),
      filler6                 : Sample(6),
      scheduledOpeningTime    : Sample(8),
      quotingWidth            : Sample(2),
      quotingWidthType        : Sample(1),
      filler5                 : Sample(5) ]

EncodeTradingStatusMessage(message) ==
    message.group
        \o message.uniqueGroupId
        \o message.underlyingSymbol
        \o message.status
        \o message.openingType
        \o message.groupTradingEligibility
        \o message.currentTradingSession
        \o message.filler6
        \o message.scheduledOpeningTime
        \o message.quotingWidth
        \o message.quotingWidthType
        \o message.filler5

DecodeTradingStatusMessage(bytes) ==
    LET group == ReadBytes(bytes, 2) IN IF ~group.ok THEN Fail ELSE
    LET uniqueGroupId == ReadBytes(group.rest, 2) IN IF ~uniqueGroupId.ok THEN Fail ELSE
    LET underlyingSymbol == ReadBytes(uniqueGroupId.rest, 10) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET status == ReadBytes(underlyingSymbol.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET openingType == ReadBytes(status.rest, 1) IN IF ~openingType.ok THEN Fail ELSE
    LET groupTradingEligibility == ReadBytes(openingType.rest, 1) IN IF ~groupTradingEligibility.ok THEN Fail ELSE
    LET currentTradingSession == ReadBytes(groupTradingEligibility.rest, 1) IN IF ~currentTradingSession.ok THEN Fail ELSE
    LET filler6 == ReadBytes(currentTradingSession.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET scheduledOpeningTime == ReadBytes(filler6.rest, 8) IN IF ~scheduledOpeningTime.ok THEN Fail ELSE
    LET quotingWidth == ReadBytes(scheduledOpeningTime.rest, 2) IN IF ~quotingWidth.ok THEN Fail ELSE
    LET quotingWidthType == ReadBytes(quotingWidth.rest, 1) IN IF ~quotingWidthType.ok THEN Fail ELSE
    LET filler5 == ReadBytes(quotingWidthType.rest, 5) IN IF ~filler5.ok THEN Fail ELSE
    Ok([ group                   |-> group.value,
         uniqueGroupId           |-> uniqueGroupId.value,
         underlyingSymbol        |-> underlyingSymbol.value,
         status                  |-> status.value,
         openingType             |-> openingType.value,
         groupTradingEligibility |-> groupTradingEligibility.value,
         currentTradingSession   |-> currentTradingSession.value,
         filler6                 |-> filler6.value,
         scheduledOpeningTime    |-> scheduledOpeningTime.value,
         quotingWidth            |-> quotingWidth.value,
         quotingWidthType        |-> quotingWidthType.value,
         filler5                 |-> filler5.value ], filler5.rest)

ZeroTradingStatusMessage ==
    [ group                   |-> [i \in 1 .. 2 |-> 0],
      uniqueGroupId           |-> [i \in 1 .. 2 |-> 0],
      underlyingSymbol        |-> [i \in 1 .. 10 |-> 0],
      status                  |-> [i \in 1 .. 1 |-> 0],
      openingType             |-> [i \in 1 .. 1 |-> 0],
      groupTradingEligibility |-> [i \in 1 .. 1 |-> 0],
      currentTradingSession   |-> [i \in 1 .. 1 |-> 0],
      filler6                 |-> [i \in 1 .. 6 |-> 0],
      scheduledOpeningTime    |-> [i \in 1 .. 8 |-> 0],
      quotingWidth            |-> [i \in 1 .. 2 |-> 0],
      quotingWidthType        |-> [i \in 1 .. 1 |-> 0],
      filler5                 |-> [i \in 1 .. 5 |-> 0] ]

(* Trading Status Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingStatusMessage ==
    { ZeroTradingStatusMessage }
        \cup { [ZeroTradingStatusMessage EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.uniqueGroupId = one] : one \in Sample(2) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.underlyingSymbol = one] : one \in Sample(10) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.openingType = one] : one \in Sample(1) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.groupTradingEligibility = one] : one \in Sample(1) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.currentTradingSession = one] : one \in Sample(1) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.scheduledOpeningTime = one] : one \in Sample(8) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.quotingWidth = one] : one \in Sample(2) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.quotingWidthType = one] : one \in Sample(1) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.filler5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

LoginMessageCode == 1  \* 0x01
LoginAcknowledgementMessageCode == 2  \* 0x02
LogoutMessageCode == 3  \* 0x03
LogoutAcknowledgementMessageCode == 4  \* 0x04
RetransmissionRequestMessageCode == 5  \* 0x05
RetransmissionBeginMessageCode == 6  \* 0x06
RetransmissionEndMessageCode == 7  \* 0x07
RetransmissionLineStatusMessageCode == 8  \* 0x08
HeartbeatMessageCode == 9  \* 0x09
EndOfTransmissionMessageCode == 11  \* 0x0b
ErrorMessageCode == 12  \* 0x0c
NonFlexOptionInstrumentMessageCode == 20  \* 0x14
FlexOptionInstrumentMessageCode == 21  \* 0x15
ComplexNonFlexInstrumentMessageCode == 25  \* 0x19
ComplexFlexInstrumentMessageCode == 26  \* 0x1a
OptionOpeningPriceMessageCode == 58  \* 0x3a
OptionMarketDepthLongMessageCode == 30  \* 0x1e
ComplexMarketDepthLongMessageCode == 40  \* 0x28
OptionMarketDepthShortMessageCode == 32  \* 0x20
Option2SidedQuoteLongMessageCode == 50  \* 0x32
Complex2SidedQuoteLongMessageCode == 60  \* 0x3c
Option2SidedQuoteShortMessageCode == 52  \* 0x34
Option1SidedQuoteLongMessageCode == 70  \* 0x46
Complex1SidedQuoteLongMessageCode == 80  \* 0x50
Option1SidedQuoteShortMessageCode == 72  \* 0x48
OptionRequestForQuoteMessageCode == 59  \* 0x3b
OptionTradeMessageCode == 90  \* 0x5a
OptionTradeCancelMessageCode == 91  \* 0x5b
ComplexOrderTradeMessageCode == 95  \* 0x5f
ComplexOrderTradeCancelMessageCode == 96  \* 0x60
OptionAuctionMessageCode == 100  \* 0x64
OptionExpositionMessageCode == 101  \* 0x65
ComplexOrderAuctionMessageCode == 105  \* 0x69
ComplexOrderExpositionMessageCode == 106  \* 0x6a
TradingStatusMessageCode == 110  \* 0x6e

Payload ==
    [ tag : {LoginMessageCode}, body : LoginMessage ]
        \cup [ tag : {LoginAcknowledgementMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {LogoutMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {LogoutAcknowledgementMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {RetransmissionRequestMessageCode}, body : RetransmissionRequestMessage ]
        \cup [ tag : {RetransmissionBeginMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {RetransmissionEndMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {RetransmissionLineStatusMessageCode}, body : RetransmissionLineStatusMessage ]
        \cup [ tag : {HeartbeatMessageCode}, body : HeartbeatMessage ]
        \cup [ tag : {EndOfTransmissionMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {ErrorMessageCode}, body : ErrorMessage ]
        \cup [ tag : {NonFlexOptionInstrumentMessageCode}, body : NonFlexOptionInstrumentMessage ]
        \cup [ tag : {FlexOptionInstrumentMessageCode}, body : FlexOptionInstrumentMessage ]
        \cup [ tag : {ComplexNonFlexInstrumentMessageCode}, body : ComplexNonFlexInstrumentMessage ]
        \cup [ tag : {ComplexFlexInstrumentMessageCode}, body : ComplexFlexInstrumentMessage ]
        \cup [ tag : {OptionOpeningPriceMessageCode}, body : OptionOpeningPriceMessage ]
        \cup [ tag : {OptionMarketDepthLongMessageCode}, body : OptionMarketDepthLongMessage ]
        \cup [ tag : {ComplexMarketDepthLongMessageCode}, body : ComplexMarketDepthLongMessage ]
        \cup [ tag : {OptionMarketDepthShortMessageCode}, body : OptionMarketDepthShortMessage ]
        \cup [ tag : {Option2SidedQuoteLongMessageCode}, body : Option2SidedQuoteLongMessage ]
        \cup [ tag : {Complex2SidedQuoteLongMessageCode}, body : Complex2SidedQuoteLongMessage ]
        \cup [ tag : {Option2SidedQuoteShortMessageCode}, body : Option2SidedQuoteShortMessage ]
        \cup [ tag : {Option1SidedQuoteLongMessageCode}, body : Option1SidedQuoteLongMessage ]
        \cup [ tag : {Complex1SidedQuoteLongMessageCode}, body : Complex1SidedQuoteLongMessage ]
        \cup [ tag : {Option1SidedQuoteShortMessageCode}, body : Option1SidedQuoteShortMessage ]
        \cup [ tag : {OptionRequestForQuoteMessageCode}, body : OptionRequestForQuoteMessage ]
        \cup [ tag : {OptionTradeMessageCode}, body : OptionTradeMessage ]
        \cup [ tag : {OptionTradeCancelMessageCode}, body : OptionTradeCancelMessage ]
        \cup [ tag : {ComplexOrderTradeMessageCode}, body : ComplexOrderTradeMessage ]
        \cup [ tag : {ComplexOrderTradeCancelMessageCode}, body : ComplexOrderTradeCancelMessage ]
        \cup [ tag : {OptionAuctionMessageCode}, body : OptionAuctionMessage ]
        \cup [ tag : {OptionExpositionMessageCode}, body : OptionExpositionMessage ]
        \cup [ tag : {ComplexOrderAuctionMessageCode}, body : ComplexOrderAuctionMessage ]
        \cup [ tag : {ComplexOrderExpositionMessageCode}, body : ComplexOrderExpositionMessage ]
        \cup [ tag : {TradingStatusMessageCode}, body : TradingStatusMessage ]

EncodePayload(message) ==
    CASE message.tag = LoginMessageCode -> EncodeLoginMessage(message.body)
      [] message.tag = LoginAcknowledgementMessageCode -> << >>
      [] message.tag = LogoutMessageCode -> << >>
      [] message.tag = LogoutAcknowledgementMessageCode -> << >>
      [] message.tag = RetransmissionRequestMessageCode -> EncodeRetransmissionRequestMessage(message.body)
      [] message.tag = RetransmissionBeginMessageCode -> << >>
      [] message.tag = RetransmissionEndMessageCode -> << >>
      [] message.tag = RetransmissionLineStatusMessageCode -> EncodeRetransmissionLineStatusMessage(message.body)
      [] message.tag = HeartbeatMessageCode -> EncodeHeartbeatMessage(message.body)
      [] message.tag = EndOfTransmissionMessageCode -> << >>
      [] message.tag = ErrorMessageCode -> EncodeErrorMessage(message.body)
      [] message.tag = NonFlexOptionInstrumentMessageCode -> EncodeNonFlexOptionInstrumentMessage(message.body)
      [] message.tag = FlexOptionInstrumentMessageCode -> EncodeFlexOptionInstrumentMessage(message.body)
      [] message.tag = ComplexNonFlexInstrumentMessageCode -> EncodeComplexNonFlexInstrumentMessage(message.body)
      [] message.tag = ComplexFlexInstrumentMessageCode -> EncodeComplexFlexInstrumentMessage(message.body)
      [] message.tag = OptionOpeningPriceMessageCode -> EncodeOptionOpeningPriceMessage(message.body)
      [] message.tag = OptionMarketDepthLongMessageCode -> EncodeOptionMarketDepthLongMessage(message.body)
      [] message.tag = ComplexMarketDepthLongMessageCode -> EncodeComplexMarketDepthLongMessage(message.body)
      [] message.tag = OptionMarketDepthShortMessageCode -> EncodeOptionMarketDepthShortMessage(message.body)
      [] message.tag = Option2SidedQuoteLongMessageCode -> EncodeOption2SidedQuoteLongMessage(message.body)
      [] message.tag = Complex2SidedQuoteLongMessageCode -> EncodeComplex2SidedQuoteLongMessage(message.body)
      [] message.tag = Option2SidedQuoteShortMessageCode -> EncodeOption2SidedQuoteShortMessage(message.body)
      [] message.tag = Option1SidedQuoteLongMessageCode -> EncodeOption1SidedQuoteLongMessage(message.body)
      [] message.tag = Complex1SidedQuoteLongMessageCode -> EncodeComplex1SidedQuoteLongMessage(message.body)
      [] message.tag = Option1SidedQuoteShortMessageCode -> EncodeOption1SidedQuoteShortMessage(message.body)
      [] message.tag = OptionRequestForQuoteMessageCode -> EncodeOptionRequestForQuoteMessage(message.body)
      [] message.tag = OptionTradeMessageCode -> EncodeOptionTradeMessage(message.body)
      [] message.tag = OptionTradeCancelMessageCode -> EncodeOptionTradeCancelMessage(message.body)
      [] message.tag = ComplexOrderTradeMessageCode -> EncodeComplexOrderTradeMessage(message.body)
      [] message.tag = ComplexOrderTradeCancelMessageCode -> EncodeComplexOrderTradeCancelMessage(message.body)
      [] message.tag = OptionAuctionMessageCode -> EncodeOptionAuctionMessage(message.body)
      [] message.tag = OptionExpositionMessageCode -> EncodeOptionExpositionMessage(message.body)
      [] message.tag = ComplexOrderAuctionMessageCode -> EncodeComplexOrderAuctionMessage(message.body)
      [] message.tag = ComplexOrderExpositionMessageCode -> EncodeComplexOrderExpositionMessage(message.body)
      [] message.tag = TradingStatusMessageCode -> EncodeTradingStatusMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = LoginMessageCode -> DecodeLoginMessage(bytes)
              [] tag = LoginAcknowledgementMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = LogoutMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = LogoutAcknowledgementMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = RetransmissionRequestMessageCode -> DecodeRetransmissionRequestMessage(bytes)
              [] tag = RetransmissionBeginMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = RetransmissionEndMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = RetransmissionLineStatusMessageCode -> DecodeRetransmissionLineStatusMessage(bytes)
              [] tag = HeartbeatMessageCode -> DecodeHeartbeatMessage(bytes)
              [] tag = EndOfTransmissionMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = ErrorMessageCode -> DecodeErrorMessage(bytes)
              [] tag = NonFlexOptionInstrumentMessageCode -> DecodeNonFlexOptionInstrumentMessage(bytes)
              [] tag = FlexOptionInstrumentMessageCode -> DecodeFlexOptionInstrumentMessage(bytes)
              [] tag = ComplexNonFlexInstrumentMessageCode -> DecodeComplexNonFlexInstrumentMessage(bytes)
              [] tag = ComplexFlexInstrumentMessageCode -> DecodeComplexFlexInstrumentMessage(bytes)
              [] tag = OptionOpeningPriceMessageCode -> DecodeOptionOpeningPriceMessage(bytes)
              [] tag = OptionMarketDepthLongMessageCode -> DecodeOptionMarketDepthLongMessage(bytes)
              [] tag = ComplexMarketDepthLongMessageCode -> DecodeComplexMarketDepthLongMessage(bytes)
              [] tag = OptionMarketDepthShortMessageCode -> DecodeOptionMarketDepthShortMessage(bytes)
              [] tag = Option2SidedQuoteLongMessageCode -> DecodeOption2SidedQuoteLongMessage(bytes)
              [] tag = Complex2SidedQuoteLongMessageCode -> DecodeComplex2SidedQuoteLongMessage(bytes)
              [] tag = Option2SidedQuoteShortMessageCode -> DecodeOption2SidedQuoteShortMessage(bytes)
              [] tag = Option1SidedQuoteLongMessageCode -> DecodeOption1SidedQuoteLongMessage(bytes)
              [] tag = Complex1SidedQuoteLongMessageCode -> DecodeComplex1SidedQuoteLongMessage(bytes)
              [] tag = Option1SidedQuoteShortMessageCode -> DecodeOption1SidedQuoteShortMessage(bytes)
              [] tag = OptionRequestForQuoteMessageCode -> DecodeOptionRequestForQuoteMessage(bytes)
              [] tag = OptionTradeMessageCode -> DecodeOptionTradeMessage(bytes)
              [] tag = OptionTradeCancelMessageCode -> DecodeOptionTradeCancelMessage(bytes)
              [] tag = ComplexOrderTradeMessageCode -> DecodeComplexOrderTradeMessage(bytes)
              [] tag = ComplexOrderTradeCancelMessageCode -> DecodeComplexOrderTradeCancelMessage(bytes)
              [] tag = OptionAuctionMessageCode -> DecodeOptionAuctionMessage(bytes)
              [] tag = OptionExpositionMessageCode -> DecodeOptionExpositionMessage(bytes)
              [] tag = ComplexOrderAuctionMessageCode -> DecodeComplexOrderAuctionMessage(bytes)
              [] tag = ComplexOrderExpositionMessageCode -> DecodeComplexOrderExpositionMessage(bytes)
              [] tag = TradingStatusMessageCode -> DecodeTradingStatusMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> LoginMessageCode, body |-> ZeroLoginMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> LoginMessageCode, body |-> one] : one \in CheckedLoginMessage }
        \cup { [tag |-> LoginAcknowledgementMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> LogoutMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> LogoutAcknowledgementMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> RetransmissionRequestMessageCode, body |-> one] : one \in CheckedRetransmissionRequestMessage }
        \cup { [tag |-> RetransmissionBeginMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> RetransmissionEndMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> RetransmissionLineStatusMessageCode, body |-> one] : one \in CheckedRetransmissionLineStatusMessage }
        \cup { [tag |-> HeartbeatMessageCode, body |-> one] : one \in CheckedHeartbeatMessage }
        \cup { [tag |-> EndOfTransmissionMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> ErrorMessageCode, body |-> one] : one \in CheckedErrorMessage }
        \cup { [tag |-> NonFlexOptionInstrumentMessageCode, body |-> one] : one \in CheckedNonFlexOptionInstrumentMessage }
        \cup { [tag |-> FlexOptionInstrumentMessageCode, body |-> one] : one \in CheckedFlexOptionInstrumentMessage }
        \cup { [tag |-> ComplexNonFlexInstrumentMessageCode, body |-> one] : one \in CheckedComplexNonFlexInstrumentMessage }
        \cup { [tag |-> ComplexFlexInstrumentMessageCode, body |-> one] : one \in CheckedComplexFlexInstrumentMessage }
        \cup { [tag |-> OptionOpeningPriceMessageCode, body |-> one] : one \in CheckedOptionOpeningPriceMessage }
        \cup { [tag |-> OptionMarketDepthLongMessageCode, body |-> one] : one \in CheckedOptionMarketDepthLongMessage }
        \cup { [tag |-> ComplexMarketDepthLongMessageCode, body |-> one] : one \in CheckedComplexMarketDepthLongMessage }
        \cup { [tag |-> OptionMarketDepthShortMessageCode, body |-> one] : one \in CheckedOptionMarketDepthShortMessage }
        \cup { [tag |-> Option2SidedQuoteLongMessageCode, body |-> one] : one \in CheckedOption2SidedQuoteLongMessage }
        \cup { [tag |-> Complex2SidedQuoteLongMessageCode, body |-> one] : one \in CheckedComplex2SidedQuoteLongMessage }
        \cup { [tag |-> Option2SidedQuoteShortMessageCode, body |-> one] : one \in CheckedOption2SidedQuoteShortMessage }
        \cup { [tag |-> Option1SidedQuoteLongMessageCode, body |-> one] : one \in CheckedOption1SidedQuoteLongMessage }
        \cup { [tag |-> Complex1SidedQuoteLongMessageCode, body |-> one] : one \in CheckedComplex1SidedQuoteLongMessage }
        \cup { [tag |-> Option1SidedQuoteShortMessageCode, body |-> one] : one \in CheckedOption1SidedQuoteShortMessage }
        \cup { [tag |-> OptionRequestForQuoteMessageCode, body |-> one] : one \in CheckedOptionRequestForQuoteMessage }
        \cup { [tag |-> OptionTradeMessageCode, body |-> one] : one \in CheckedOptionTradeMessage }
        \cup { [tag |-> OptionTradeCancelMessageCode, body |-> one] : one \in CheckedOptionTradeCancelMessage }
        \cup { [tag |-> ComplexOrderTradeMessageCode, body |-> one] : one \in CheckedComplexOrderTradeMessage }
        \cup { [tag |-> ComplexOrderTradeCancelMessageCode, body |-> one] : one \in CheckedComplexOrderTradeCancelMessage }
        \cup { [tag |-> OptionAuctionMessageCode, body |-> one] : one \in CheckedOptionAuctionMessage }
        \cup { [tag |-> OptionExpositionMessageCode, body |-> one] : one \in CheckedOptionExpositionMessage }
        \cup { [tag |-> ComplexOrderAuctionMessageCode, body |-> one] : one \in CheckedComplexOrderAuctionMessage }
        \cup { [tag |-> ComplexOrderExpositionMessageCode, body |-> one] : one \in CheckedComplexOrderExpositionMessage }
        \cup { [tag |-> TradingStatusMessageCode, body |-> one] : one \in CheckedTradingStatusMessage }

(***************************************************************************)
(* Message, framed by Message Length                                       *)
(***************************************************************************)

Message ==
    [ messageHeaderFiller         : Sample(1),
      timeOffsetFromReferenceTime : Sample(4),
      payload                     : Payload ]

EncodeMessageBody(message) ==
    EncodeUIntBE(message.payload.tag, 1)
        \o message.messageHeaderFiller
        \o message.timeOffsetFromReferenceTime
        \o EncodePayload(message.payload)

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeMessageBody(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET messageHeaderFiller == ReadBytes(messageType.rest, 1) IN IF ~messageHeaderFiller.ok THEN Fail ELSE
    LET timeOffsetFromReferenceTime == ReadBytes(messageHeaderFiller.rest, 4) IN IF ~timeOffsetFromReferenceTime.ok THEN Fail ELSE
    LET payload == DecodePayload(messageType.value, timeOffsetFromReferenceTime.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ messageHeaderFiller         |-> messageHeaderFiller.value,
         timeOffsetFromReferenceTime |-> timeOffsetFromReferenceTime.value,
         payload                     |-> payload.value ], payload.rest)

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
    [ messageHeaderFiller         |-> [i \in 1 .. 1 |-> 0],
      timeOffsetFromReferenceTime |-> [i \in 1 .. 4 |-> 0],
      payload                     |-> ZeroPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.messageHeaderFiller = one] : one \in Sample(1) }
        \cup { [ZeroMessage EXCEPT !.timeOffsetFromReferenceTime = one] : one \in Sample(4) }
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
      [ZeroMessage EXCEPT !.payload = [tag |-> LoginAcknowledgementMessageCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogoutMessageCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogoutAcknowledgementMessageCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RetransmissionRequestMessageCode, body |-> ZeroRetransmissionRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RetransmissionBeginMessageCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RetransmissionEndMessageCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RetransmissionLineStatusMessageCode, body |-> ZeroRetransmissionLineStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> HeartbeatMessageCode, body |-> ZeroHeartbeatMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> EndOfTransmissionMessageCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ErrorMessageCode, body |-> ZeroErrorMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NonFlexOptionInstrumentMessageCode, body |-> ZeroNonFlexOptionInstrumentMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> FlexOptionInstrumentMessageCode, body |-> ZeroFlexOptionInstrumentMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ComplexNonFlexInstrumentMessageCode, body |-> ZeroComplexNonFlexInstrumentMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ComplexFlexInstrumentMessageCode, body |-> ZeroComplexFlexInstrumentMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OptionOpeningPriceMessageCode, body |-> ZeroOptionOpeningPriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OptionMarketDepthLongMessageCode, body |-> ZeroOptionMarketDepthLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ComplexMarketDepthLongMessageCode, body |-> ZeroComplexMarketDepthLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OptionMarketDepthShortMessageCode, body |-> ZeroOptionMarketDepthShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> Option2SidedQuoteLongMessageCode, body |-> ZeroOption2SidedQuoteLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> Complex2SidedQuoteLongMessageCode, body |-> ZeroComplex2SidedQuoteLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> Option2SidedQuoteShortMessageCode, body |-> ZeroOption2SidedQuoteShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> Option1SidedQuoteLongMessageCode, body |-> ZeroOption1SidedQuoteLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> Complex1SidedQuoteLongMessageCode, body |-> ZeroComplex1SidedQuoteLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> Option1SidedQuoteShortMessageCode, body |-> ZeroOption1SidedQuoteShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OptionRequestForQuoteMessageCode, body |-> ZeroOptionRequestForQuoteMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OptionTradeMessageCode, body |-> ZeroOptionTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OptionTradeCancelMessageCode, body |-> ZeroOptionTradeCancelMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ComplexOrderTradeMessageCode, body |-> ZeroComplexOrderTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ComplexOrderTradeCancelMessageCode, body |-> ZeroComplexOrderTradeCancelMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OptionAuctionMessageCode, body |-> ZeroOptionAuctionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OptionExpositionMessageCode, body |-> ZeroOptionExpositionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ComplexOrderAuctionMessageCode, body |-> ZeroComplexOrderAuctionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ComplexOrderExpositionMessageCode, body |-> ZeroComplexOrderExpositionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradingStatusMessageCode, body |-> ZeroTradingStatusMessage]] }

(***************************************************************************)
(* Block, framed by Block Size                                             *)
(***************************************************************************)

Block ==
    [ numberOfMessagesInBlock : Sample(2),
      blockContentBitField    : Sample(4),
      lineName                : Sample(1),
      blockHeaderFiller       : Sample(7),
      referenceTimestamp      : Sample(8),
      messageSequenceNumber   : Sample(8),
      message                 : SampleLists(OneMessage) ]

EncodeBlockBody(message) ==
    message.numberOfMessagesInBlock
        \o message.blockContentBitField
        \o message.lineName
        \o message.blockHeaderFiller
        \o message.referenceTimestamp
        \o message.messageSequenceNumber
        \o EncodeMessageList(message.message)

(* Block Size counts the bytes it frames, so it is written from them *)
EncodeBlock(message) ==
    LET body == EncodeBlockBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeBlockBody(bytes) ==
    LET numberOfMessagesInBlock == ReadBytes(bytes, 2) IN IF ~numberOfMessagesInBlock.ok THEN Fail ELSE
    LET blockContentBitField == ReadBytes(numberOfMessagesInBlock.rest, 4) IN IF ~blockContentBitField.ok THEN Fail ELSE
    LET lineName == ReadBytes(blockContentBitField.rest, 1) IN IF ~lineName.ok THEN Fail ELSE
    LET blockHeaderFiller == ReadBytes(lineName.rest, 7) IN IF ~blockHeaderFiller.ok THEN Fail ELSE
    LET referenceTimestamp == ReadBytes(blockHeaderFiller.rest, 8) IN IF ~referenceTimestamp.ok THEN Fail ELSE
    LET messageSequenceNumber == ReadBytes(referenceTimestamp.rest, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET message == ReadMessageAll(messageSequenceNumber.rest) IN IF ~message.ok THEN Fail ELSE
    Ok([ numberOfMessagesInBlock |-> numberOfMessagesInBlock.value,
         blockContentBitField    |-> blockContentBitField.value,
         lineName                |-> lineName.value,
         blockHeaderFiller       |-> blockHeaderFiller.value,
         referenceTimestamp      |-> referenceTimestamp.value,
         messageSequenceNumber   |-> messageSequenceNumber.value,
         message                 |-> message.value ], message.rest)

DecodeBlock(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeBlockBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroBlock ==
    [ numberOfMessagesInBlock |-> [i \in 1 .. 2 |-> 0],
      blockContentBitField    |-> [i \in 1 .. 4 |-> 0],
      lineName                |-> [i \in 1 .. 1 |-> 0],
      blockHeaderFiller       |-> [i \in 1 .. 7 |-> 0],
      referenceTimestamp      |-> [i \in 1 .. 8 |-> 0],
      messageSequenceNumber   |-> [i \in 1 .. 8 |-> 0],
      message                 |-> << >> ]

(* Block at zero, then each field in turn at the values it is checked at *)
CheckedBlock ==
    { ZeroBlock }
        \cup { [ZeroBlock EXCEPT !.numberOfMessagesInBlock = one] : one \in Sample(2) }
        \cup { [ZeroBlock EXCEPT !.blockContentBitField = one] : one \in Sample(4) }
        \cup { [ZeroBlock EXCEPT !.lineName = one] : one \in Sample(1) }
        \cup { [ZeroBlock EXCEPT !.blockHeaderFiller = one] : one \in Sample(7) }
        \cup { [ZeroBlock EXCEPT !.referenceTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroBlock EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroBlock EXCEPT !.message = one] : one \in SampleLists(OneMessage) }

(* A run of Block, written one after another *)
RECURSIVE EncodeBlockList(_)
EncodeBlockList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBlock(Head(messages)) \o EncodeBlockList(Tail(messages))

(* As many Block as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadBlockAll(_)
ReadBlockAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeBlock(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBlockAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Block of each kind, for the lists that carry them *)
OneBlock == { ZeroBlock }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ block : SampleLists(OneBlock) ]

EncodePacket(message) ==
    EncodeBlockList(message.block)

DecodePacket(bytes) ==
    LET block == ReadBlockAll(bytes) IN IF ~block.ok THEN Fail ELSE
    Ok([ block |-> block.value ], block.rest)

ZeroPacket ==
    [ block |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.block = one] : one \in SampleLists(OneBlock) }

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

(* Every Retransmission Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmissionRequestMessage ==
    \A message \in CheckedRetransmissionRequestMessage :
        LET read == DecodeRetransmissionRequestMessage(EncodeRetransmissionRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Line decodes back to what was encoded, and leaves nothing over *)
RoundTripLine ==
    \A message \in CheckedLine :
        LET read == DecodeLine(EncodeLine(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retransmission Line Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmissionLineStatusMessage ==
    \A message \in CheckedRetransmissionLineStatusMessage :
        LET read == DecodeRetransmissionLineStatusMessage(EncodeRetransmissionLineStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Heartbeat Message decodes back to what was encoded, and leaves nothing over *)
RoundTripHeartbeatMessage ==
    \A message \in CheckedHeartbeatMessage :
        LET read == DecodeHeartbeatMessage(EncodeHeartbeatMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Error Message decodes back to what was encoded, and leaves nothing over *)
RoundTripErrorMessage ==
    \A message \in CheckedErrorMessage :
        LET read == DecodeErrorMessage(EncodeErrorMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Non Flex Option Instrument Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNonFlexOptionInstrumentMessage ==
    \A message \in CheckedNonFlexOptionInstrumentMessage :
        LET read == DecodeNonFlexOptionInstrumentMessage(EncodeNonFlexOptionInstrumentMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Flex Option Instrument Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFlexOptionInstrumentMessage ==
    \A message \in CheckedFlexOptionInstrumentMessage :
        LET read == DecodeFlexOptionInstrumentMessage(EncodeFlexOptionInstrumentMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Leg decodes back to what was encoded, and leaves nothing over *)
RoundTripLeg ==
    \A message \in CheckedLeg :
        LET read == DecodeLeg(EncodeLeg(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Non Flex Instrument Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexNonFlexInstrumentMessage ==
    \A message \in CheckedComplexNonFlexInstrumentMessage :
        LET read == DecodeComplexNonFlexInstrumentMessage(EncodeComplexNonFlexInstrumentMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Leg decodes back to what was encoded, and leaves nothing over *)
RoundTripLeg2 ==
    \A message \in CheckedLeg2 :
        LET read == DecodeLeg2(EncodeLeg2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Flex Instrument Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexFlexInstrumentMessage ==
    \A message \in CheckedComplexFlexInstrumentMessage :
        LET read == DecodeComplexFlexInstrumentMessage(EncodeComplexFlexInstrumentMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Opening Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionOpeningPriceMessage ==
    \A message \in CheckedOptionOpeningPriceMessage :
        LET read == DecodeOptionOpeningPriceMessage(EncodeOptionOpeningPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Depth Long Level decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDepthLongLevel ==
    \A message \in CheckedMarketDepthLongLevel :
        LET read == DecodeMarketDepthLongLevel(EncodeMarketDepthLongLevel(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Market Depth Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionMarketDepthLongMessage ==
    \A message \in CheckedOptionMarketDepthLongMessage :
        LET read == DecodeOptionMarketDepthLongMessage(EncodeOptionMarketDepthLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Depth Long Level decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDepthLongLevel2 ==
    \A message \in CheckedMarketDepthLongLevel2 :
        LET read == DecodeMarketDepthLongLevel2(EncodeMarketDepthLongLevel2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Market Depth Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexMarketDepthLongMessage ==
    \A message \in CheckedComplexMarketDepthLongMessage :
        LET read == DecodeComplexMarketDepthLongMessage(EncodeComplexMarketDepthLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Depth Short Level decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDepthShortLevel ==
    \A message \in CheckedMarketDepthShortLevel :
        LET read == DecodeMarketDepthShortLevel(EncodeMarketDepthShortLevel(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Market Depth Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionMarketDepthShortMessage ==
    \A message \in CheckedOptionMarketDepthShortMessage :
        LET read == DecodeOptionMarketDepthShortMessage(EncodeOptionMarketDepthShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option 2 Sided Quote Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOption2SidedQuoteLongMessage ==
    \A message \in CheckedOption2SidedQuoteLongMessage :
        LET read == DecodeOption2SidedQuoteLongMessage(EncodeOption2SidedQuoteLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex 2 Sided Quote Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplex2SidedQuoteLongMessage ==
    \A message \in CheckedComplex2SidedQuoteLongMessage :
        LET read == DecodeComplex2SidedQuoteLongMessage(EncodeComplex2SidedQuoteLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option 2 Sided Quote Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOption2SidedQuoteShortMessage ==
    \A message \in CheckedOption2SidedQuoteShortMessage :
        LET read == DecodeOption2SidedQuoteShortMessage(EncodeOption2SidedQuoteShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option 1 Sided Quote Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOption1SidedQuoteLongMessage ==
    \A message \in CheckedOption1SidedQuoteLongMessage :
        LET read == DecodeOption1SidedQuoteLongMessage(EncodeOption1SidedQuoteLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex 1 Sided Quote Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplex1SidedQuoteLongMessage ==
    \A message \in CheckedComplex1SidedQuoteLongMessage :
        LET read == DecodeComplex1SidedQuoteLongMessage(EncodeComplex1SidedQuoteLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option 1 Sided Quote Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOption1SidedQuoteShortMessage ==
    \A message \in CheckedOption1SidedQuoteShortMessage :
        LET read == DecodeOption1SidedQuoteShortMessage(EncodeOption1SidedQuoteShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Request For Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionRequestForQuoteMessage ==
    \A message \in CheckedOptionRequestForQuoteMessage :
        LET read == DecodeOptionRequestForQuoteMessage(EncodeOptionRequestForQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionTradeMessage ==
    \A message \in CheckedOptionTradeMessage :
        LET read == DecodeOptionTradeMessage(EncodeOptionTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Trade Cancel Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionTradeCancelMessage ==
    \A message \in CheckedOptionTradeCancelMessage :
        LET read == DecodeOptionTradeCancelMessage(EncodeOptionTradeCancelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Order Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexOrderTradeMessage ==
    \A message \in CheckedComplexOrderTradeMessage :
        LET read == DecodeComplexOrderTradeMessage(EncodeComplexOrderTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Order Trade Cancel Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexOrderTradeCancelMessage ==
    \A message \in CheckedComplexOrderTradeCancelMessage :
        LET read == DecodeComplexOrderTradeCancelMessage(EncodeComplexOrderTradeCancelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Auction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionAuctionMessage ==
    \A message \in CheckedOptionAuctionMessage :
        LET read == DecodeOptionAuctionMessage(EncodeOptionAuctionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Exposition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionExpositionMessage ==
    \A message \in CheckedOptionExpositionMessage :
        LET read == DecodeOptionExpositionMessage(EncodeOptionExpositionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Order Auction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexOrderAuctionMessage ==
    \A message \in CheckedComplexOrderAuctionMessage :
        LET read == DecodeComplexOrderAuctionMessage(EncodeComplexOrderAuctionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Order Exposition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexOrderExpositionMessage ==
    \A message \in CheckedComplexOrderExpositionMessage :
        LET read == DecodeComplexOrderExpositionMessage(EncodeComplexOrderExpositionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingStatusMessage ==
    \A message \in CheckedTradingStatusMessage :
        LET read == DecodeTradingStatusMessage(EncodeTradingStatusMessage(message))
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

(* Every Block decodes back to what was encoded, and leaves nothing over *)
RoundTripBlock ==
    \A message \in CheckedBlock :
        LET read == DecodeBlock(EncodeBlock(message))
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
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 0

(* Block Size is written from the bytes it frames *)
FramesBlock ==
    \A message \in CheckedBlock :
        LET bytes == EncodeBlock(message)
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
    << [ value |-> [ user     |-> Placed(1, 16),
                     password |-> Placed(17, 16) ],
         sent  |-> Placed(1, 32) ] >>

(* Login Message writes every byte where the model places it, and reads it from there *)
LayoutLoginMessage ==
    \A at \in DOMAIN LaidLoginMessage :
        LET laid == LaidLoginMessage[at]
            read == DecodeLoginMessage(laid.sent)
        IN  /\ EncodeLoginMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmission Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmissionRequestMessage ==
    << [ value |-> [ lineName                   |-> Placed(1, 1),
                     filler7                    |-> Placed(2, 7),
                     startMessageSequenceNumber |-> Placed(9, 8),
                     endMessageSequenceNumber   |-> Placed(17, 8) ],
         sent  |-> Placed(1, 24) ] >>

(* Retransmission Request Message writes every byte where the model places it, and reads it from there *)
LayoutRetransmissionRequestMessage ==
    \A at \in DOMAIN LaidRetransmissionRequestMessage :
        LET laid == LaidRetransmissionRequestMessage[at]
            read == DecodeRetransmissionRequestMessage(laid.sent)
        IN  /\ EncodeRetransmissionRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Line laid out: what each field holds, and the bytes the model sends it as *)
LaidLine ==
    << [ value |-> [ lineName                  |-> Placed(1, 1),
                     filler7                   |-> Placed(2, 7),
                     lastMessageSequenceNumber |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Line writes every byte where the model places it, and reads it from there *)
LayoutLine ==
    \A at \in DOMAIN LaidLine :
        LET laid == LaidLine[at]
            read == DecodeLine(laid.sent)
        IN  /\ EncodeLine(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmission Line Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmissionLineStatusMessage ==
    << [ value |-> [ filler7 |-> Placed(1, 7),
                     line    |-> <<LaidLine[1].value, LaidLine[1].value>> ],
         sent  |-> Placed(1, 7) \o <<2>> \o LaidLine[1].sent \o LaidLine[1].sent ] >>

(* Retransmission Line Status Message writes every byte where the model places it, and reads it from there *)
LayoutRetransmissionLineStatusMessage ==
    \A at \in DOMAIN LaidRetransmissionLineStatusMessage :
        LET laid == LaidRetransmissionLineStatusMessage[at]
            read == DecodeRetransmissionLineStatusMessage(laid.sent)
        IN  /\ EncodeRetransmissionLineStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Heartbeat Message laid out: what each field holds, and the bytes the model sends it as *)
LaidHeartbeatMessage ==
    << [ value |-> [ time |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Heartbeat Message writes every byte where the model places it, and reads it from there *)
LayoutHeartbeatMessage ==
    \A at \in DOMAIN LaidHeartbeatMessage :
        LET laid == LaidHeartbeatMessage[at]
            read == DecodeHeartbeatMessage(laid.sent)
        IN  /\ EncodeHeartbeatMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Error Message laid out: what each field holds, and the bytes the model sends it as *)
LaidErrorMessage ==
    << [ value |-> [ messageTypeInError |-> Placed(1, 1),
                     errorCode          |-> Placed(2, 1),
                     filler6            |-> Placed(3, 6),
                     errorText          |-> Placed(9, 80) ],
         sent  |-> Placed(1, 88) ] >>

(* Error Message writes every byte where the model places it, and reads it from there *)
LayoutErrorMessage ==
    \A at \in DOMAIN LaidErrorMessage :
        LET laid == LaidErrorMessage[at]
            read == DecodeErrorMessage(laid.sent)
        IN  /\ EncodeErrorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Non Flex Option Instrument Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNonFlexOptionInstrumentMessage ==
    << [ value |-> [ productId              |-> Placed(1, 4),
                     uniqueGroupId          |-> Placed(5, 2),
                     group                  |-> Placed(7, 2),
                     instrumentId           |-> Placed(9, 4),
                     rootSymbol             |-> Placed(13, 6),
                     expirationYear         |-> Placed(19, 2),
                     expirationMonth        |-> Placed(21, 1),
                     expirationDay          |-> Placed(22, 1),
                     callPutCode            |-> Placed(23, 1),
                     optionType             |-> Placed(24, 1),
                     strikePrice            |-> Placed(25, 8),
                     underlyingSymbol       |-> Placed(33, 10),
                     tickIncrementIndicator |-> Placed(43, 2),
                     postingAction          |-> Placed(45, 1),
                     filler11               |-> Placed(46, 11) ],
         sent  |-> Placed(1, 56) ] >>

(* Non Flex Option Instrument Message writes every byte where the model places it, and reads it from there *)
LayoutNonFlexOptionInstrumentMessage ==
    \A at \in DOMAIN LaidNonFlexOptionInstrumentMessage :
        LET laid == LaidNonFlexOptionInstrumentMessage[at]
            read == DecodeNonFlexOptionInstrumentMessage(laid.sent)
        IN  /\ EncodeNonFlexOptionInstrumentMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Flex Option Instrument Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFlexOptionInstrumentMessage ==
    << [ value |-> [ productId              |-> Placed(1, 4),
                     uniqueGroupId          |-> Placed(5, 2),
                     group                  |-> Placed(7, 2),
                     instrumentId           |-> Placed(9, 4),
                     rootSymbol             |-> Placed(13, 6),
                     expirationYear         |-> Placed(19, 2),
                     expirationMonth        |-> Placed(21, 1),
                     expirationDay          |-> Placed(22, 1),
                     callPutCode            |-> Placed(23, 1),
                     optionType             |-> Placed(24, 1),
                     strikePrice            |-> Placed(25, 8),
                     underlyingSymbol       |-> Placed(33, 10),
                     tickIncrementIndicator |-> Placed(43, 2),
                     postingAction          |-> Placed(45, 1),
                     filler11               |-> Placed(46, 11) ],
         sent  |-> Placed(1, 56) ] >>

(* Flex Option Instrument Message writes every byte where the model places it, and reads it from there *)
LayoutFlexOptionInstrumentMessage ==
    \A at \in DOMAIN LaidFlexOptionInstrumentMessage :
        LET laid == LaidFlexOptionInstrumentMessage[at]
            read == DecodeFlexOptionInstrumentMessage(laid.sent)
        IN  /\ EncodeFlexOptionInstrumentMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Leg laid out: what each field holds, and the bytes the model sends it as *)
LaidLeg ==
    << [ value |-> [ legProductId |-> Placed(1, 4),
                     legRatio     |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Leg writes every byte where the model places it, and reads it from there *)
LayoutLeg ==
    \A at \in DOMAIN LaidLeg :
        LET laid == LaidLeg[at]
            read == DecodeLeg(laid.sent)
        IN  /\ EncodeLeg(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Non Flex Instrument Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexNonFlexInstrumentMessage ==
    << [ value |-> [ productId               |-> Placed(1, 4),
                     group                   |-> Placed(5, 2),
                     instrumentId            |-> Placed(7, 4),
                     complexInstrumentSymbol |-> Placed(11, 30),
                     minimumPriceLimit       |-> Placed(41, 8),
                     maximumPriceLimit       |-> Placed(49, 8),
                     tickIncrementIndicator  |-> Placed(57, 2),
                     filler5                 |-> Placed(59, 5),
                     leg                     |-> <<LaidLeg[1].value, LaidLeg[1].value>> ],
         sent  |-> Placed(1, 63) \o <<2>> \o LaidLeg[1].sent \o LaidLeg[1].sent ] >>

(* Complex Non Flex Instrument Message writes every byte where the model places it, and reads it from there *)
LayoutComplexNonFlexInstrumentMessage ==
    \A at \in DOMAIN LaidComplexNonFlexInstrumentMessage :
        LET laid == LaidComplexNonFlexInstrumentMessage[at]
            read == DecodeComplexNonFlexInstrumentMessage(laid.sent)
        IN  /\ EncodeComplexNonFlexInstrumentMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Leg laid out: what each field holds, and the bytes the model sends it as *)
LaidLeg2 ==
    << [ value |-> [ legProductId |-> Placed(1, 4),
                     legRatio     |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Leg writes every byte where the model places it, and reads it from there *)
LayoutLeg2 ==
    \A at \in DOMAIN LaidLeg2 :
        LET laid == LaidLeg2[at]
            read == DecodeLeg2(laid.sent)
        IN  /\ EncodeLeg2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Flex Instrument Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexFlexInstrumentMessage ==
    << [ value |-> [ productId               |-> Placed(1, 4),
                     group                   |-> Placed(5, 2),
                     instrumentId            |-> Placed(7, 4),
                     complexInstrumentSymbol |-> Placed(11, 30),
                     minimumPriceLimit       |-> Placed(41, 8),
                     maximumPriceLimit       |-> Placed(49, 8),
                     tickIncrementIndicator  |-> Placed(57, 2),
                     filler5                 |-> Placed(59, 5),
                     leg                     |-> <<LaidLeg2[1].value, LaidLeg2[1].value>> ],
         sent  |-> Placed(1, 63) \o <<2>> \o LaidLeg2[1].sent \o LaidLeg2[1].sent ] >>

(* Complex Flex Instrument Message writes every byte where the model places it, and reads it from there *)
LayoutComplexFlexInstrumentMessage ==
    \A at \in DOMAIN LaidComplexFlexInstrumentMessage :
        LET laid == LaidComplexFlexInstrumentMessage[at]
            read == DecodeComplexFlexInstrumentMessage(laid.sent)
        IN  /\ EncodeComplexFlexInstrumentMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Opening Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionOpeningPriceMessage ==
    << [ value |-> [ productId              |-> Placed(1, 4),
                     status                 |-> Placed(5, 1),
                     openingPriceBitField   |-> Placed(6, 1),
                     filler2                |-> Placed(7, 2),
                     openingPrice           |-> Placed(9, 8),
                     bidSizeLong            |-> Placed(17, 4),
                     publicCustomerBidSize  |-> Placed(21, 4),
                     marketOnOpeningBidSize |-> Placed(25, 4),
                     totalNumberOfBidOrders |-> Placed(29, 4),
                     askSizeLong            |-> Placed(33, 4),
                     publicCustomerAskSize  |-> Placed(37, 4),
                     marketOnOpeningAskSize |-> Placed(41, 4),
                     totalNumberOfAskOrders |-> Placed(45, 4) ],
         sent  |-> Placed(1, 48) ] >>

(* Option Opening Price Message writes every byte where the model places it, and reads it from there *)
LayoutOptionOpeningPriceMessage ==
    \A at \in DOMAIN LaidOptionOpeningPriceMessage :
        LET laid == LaidOptionOpeningPriceMessage[at]
            read == DecodeOptionOpeningPriceMessage(laid.sent)
        IN  /\ EncodeOptionOpeningPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Depth Long Level laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDepthLongLevel ==
    << [ value |-> [ marketLevel           |-> Placed(1, 1),
                     marketLevelBitfield   |-> Placed(2, 1),
                     filler6               |-> Placed(3, 6),
                     bidPriceLong          |-> Placed(9, 8),
                     bidSizeLong           |-> Placed(17, 4),
                     numberOfBidOrdersLong |-> Placed(21, 4),
                     askPriceLong          |-> Placed(25, 8),
                     askSizeLong           |-> Placed(33, 4),
                     numberOfAskOrdersLong |-> Placed(37, 4) ],
         sent  |-> Placed(1, 40) ] >>

(* Market Depth Long Level writes every byte where the model places it, and reads it from there *)
LayoutMarketDepthLongLevel ==
    \A at \in DOMAIN LaidMarketDepthLongLevel :
        LET laid == LaidMarketDepthLongLevel[at]
            read == DecodeMarketDepthLongLevel(laid.sent)
        IN  /\ EncodeMarketDepthLongLevel(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Market Depth Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionMarketDepthLongMessage ==
    << [ value |-> [ productId            |-> Placed(1, 4),
                     status               |-> Placed(5, 1),
                     filler2              |-> Placed(6, 2),
                     marketDepthLongLevel |-> <<LaidMarketDepthLongLevel[1].value, LaidMarketDepthLongLevel[1].value>> ],
         sent  |-> Placed(1, 7) \o <<2>> \o LaidMarketDepthLongLevel[1].sent \o LaidMarketDepthLongLevel[1].sent ] >>

(* Option Market Depth Long Message writes every byte where the model places it, and reads it from there *)
LayoutOptionMarketDepthLongMessage ==
    \A at \in DOMAIN LaidOptionMarketDepthLongMessage :
        LET laid == LaidOptionMarketDepthLongMessage[at]
            read == DecodeOptionMarketDepthLongMessage(laid.sent)
        IN  /\ EncodeOptionMarketDepthLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Depth Long Level laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDepthLongLevel2 ==
    << [ value |-> [ marketLevel           |-> Placed(1, 1),
                     marketLevelBitfield   |-> Placed(2, 1),
                     filler6               |-> Placed(3, 6),
                     bidPriceLong          |-> Placed(9, 8),
                     bidSizeLong           |-> Placed(17, 4),
                     numberOfBidOrdersLong |-> Placed(21, 4),
                     askPriceLong          |-> Placed(25, 8),
                     askSizeLong           |-> Placed(33, 4),
                     numberOfAskOrdersLong |-> Placed(37, 4) ],
         sent  |-> Placed(1, 40) ] >>

(* Market Depth Long Level writes every byte where the model places it, and reads it from there *)
LayoutMarketDepthLongLevel2 ==
    \A at \in DOMAIN LaidMarketDepthLongLevel2 :
        LET laid == LaidMarketDepthLongLevel2[at]
            read == DecodeMarketDepthLongLevel2(laid.sent)
        IN  /\ EncodeMarketDepthLongLevel2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Market Depth Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexMarketDepthLongMessage ==
    << [ value |-> [ productId            |-> Placed(1, 4),
                     status               |-> Placed(5, 1),
                     filler2              |-> Placed(6, 2),
                     marketDepthLongLevel |-> <<LaidMarketDepthLongLevel2[1].value, LaidMarketDepthLongLevel2[1].value>> ],
         sent  |-> Placed(1, 7) \o <<2>> \o LaidMarketDepthLongLevel2[1].sent \o LaidMarketDepthLongLevel2[1].sent ] >>

(* Complex Market Depth Long Message writes every byte where the model places it, and reads it from there *)
LayoutComplexMarketDepthLongMessage ==
    \A at \in DOMAIN LaidComplexMarketDepthLongMessage :
        LET laid == LaidComplexMarketDepthLongMessage[at]
            read == DecodeComplexMarketDepthLongMessage(laid.sent)
        IN  /\ EncodeComplexMarketDepthLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Depth Short Level laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDepthShortLevel ==
    << [ value |-> [ marketLevel            |-> Placed(1, 1),
                     marketLevelBitfield    |-> Placed(2, 1),
                     filler2                |-> Placed(3, 2),
                     bidPriceShort          |-> Placed(5, 2),
                     bidSizeShort           |-> Placed(7, 2),
                     numberOfBidOrdersShort |-> Placed(9, 2),
                     askPriceShort          |-> Placed(11, 2),
                     askSizeShort           |-> Placed(13, 2),
                     numberOfAskOrdersShort |-> Placed(15, 2) ],
         sent  |-> Placed(1, 16) ] >>

(* Market Depth Short Level writes every byte where the model places it, and reads it from there *)
LayoutMarketDepthShortLevel ==
    \A at \in DOMAIN LaidMarketDepthShortLevel :
        LET laid == LaidMarketDepthShortLevel[at]
            read == DecodeMarketDepthShortLevel(laid.sent)
        IN  /\ EncodeMarketDepthShortLevel(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Market Depth Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionMarketDepthShortMessage ==
    << [ value |-> [ productId             |-> Placed(1, 4),
                     status                |-> Placed(5, 1),
                     filler2               |-> Placed(6, 2),
                     marketDepthShortLevel |-> <<LaidMarketDepthShortLevel[1].value, LaidMarketDepthShortLevel[1].value>> ],
         sent  |-> Placed(1, 7) \o <<2>> \o LaidMarketDepthShortLevel[1].sent \o LaidMarketDepthShortLevel[1].sent ] >>

(* Option Market Depth Short Message writes every byte where the model places it, and reads it from there *)
LayoutOptionMarketDepthShortMessage ==
    \A at \in DOMAIN LaidOptionMarketDepthShortMessage :
        LET laid == LaidOptionMarketDepthShortMessage[at]
            read == DecodeOptionMarketDepthShortMessage(laid.sent)
        IN  /\ EncodeOptionMarketDepthShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option 2 Sided Quote Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOption2SidedQuoteLongMessage ==
    << [ value |-> [ productId                 |-> Placed(1, 4),
                     status                    |-> Placed(5, 1),
                     quoteIndicatorBitfield    |-> Placed(6, 1),
                     filler2                   |-> Placed(7, 2),
                     bidPriceLong              |-> Placed(9, 8),
                     bidSizeLong               |-> Placed(17, 4),
                     bidPublicCustomerSizeLong |-> Placed(21, 4),
                     numberOfBidOrdersLong     |-> Placed(25, 4),
                     filler4                   |-> Placed(29, 4),
                     askPriceLong              |-> Placed(33, 8),
                     askSizeLong               |-> Placed(41, 4),
                     askPublicCustomerSizeLong |-> Placed(45, 4),
                     numberOfAskOrdersLong     |-> Placed(49, 4),
                     secondFiller4             |-> Placed(53, 4) ],
         sent  |-> Placed(1, 56) ] >>

(* Option 2 Sided Quote Long Message writes every byte where the model places it, and reads it from there *)
LayoutOption2SidedQuoteLongMessage ==
    \A at \in DOMAIN LaidOption2SidedQuoteLongMessage :
        LET laid == LaidOption2SidedQuoteLongMessage[at]
            read == DecodeOption2SidedQuoteLongMessage(laid.sent)
        IN  /\ EncodeOption2SidedQuoteLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex 2 Sided Quote Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplex2SidedQuoteLongMessage ==
    << [ value |-> [ productId                 |-> Placed(1, 4),
                     status                    |-> Placed(5, 1),
                     quoteIndicatorBitfield    |-> Placed(6, 1),
                     filler2                   |-> Placed(7, 2),
                     bidPriceLong              |-> Placed(9, 8),
                     bidSizeLong               |-> Placed(17, 4),
                     bidPublicCustomerSizeLong |-> Placed(21, 4),
                     numberOfBidOrdersLong     |-> Placed(25, 4),
                     filler4                   |-> Placed(29, 4),
                     askPriceLong              |-> Placed(33, 8),
                     askSizeLong               |-> Placed(41, 4),
                     askPublicCustomerSizeLong |-> Placed(45, 4),
                     numberOfAskOrdersLong     |-> Placed(49, 4),
                     secondFiller4             |-> Placed(53, 4) ],
         sent  |-> Placed(1, 56) ] >>

(* Complex 2 Sided Quote Long Message writes every byte where the model places it, and reads it from there *)
LayoutComplex2SidedQuoteLongMessage ==
    \A at \in DOMAIN LaidComplex2SidedQuoteLongMessage :
        LET laid == LaidComplex2SidedQuoteLongMessage[at]
            read == DecodeComplex2SidedQuoteLongMessage(laid.sent)
        IN  /\ EncodeComplex2SidedQuoteLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option 2 Sided Quote Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOption2SidedQuoteShortMessage ==
    << [ value |-> [ productId                  |-> Placed(1, 4),
                     status                     |-> Placed(5, 1),
                     quoteIndicatorBitfield     |-> Placed(6, 1),
                     filler2                    |-> Placed(7, 2),
                     bidPriceShort              |-> Placed(9, 2),
                     bidSizeShort               |-> Placed(11, 2),
                     bidPublicCustomerSizeShort |-> Placed(13, 2),
                     numberOfBidOrdersShort     |-> Placed(15, 2),
                     askPriceShort              |-> Placed(17, 2),
                     askSizeShort               |-> Placed(19, 2),
                     askPublicCustomerSizeShort |-> Placed(21, 2),
                     numberOfAskOrdersShort     |-> Placed(23, 2) ],
         sent  |-> Placed(1, 24) ] >>

(* Option 2 Sided Quote Short Message writes every byte where the model places it, and reads it from there *)
LayoutOption2SidedQuoteShortMessage ==
    \A at \in DOMAIN LaidOption2SidedQuoteShortMessage :
        LET laid == LaidOption2SidedQuoteShortMessage[at]
            read == DecodeOption2SidedQuoteShortMessage(laid.sent)
        IN  /\ EncodeOption2SidedQuoteShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option 1 Sided Quote Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOption1SidedQuoteLongMessage ==
    << [ value |-> [ productId              |-> Placed(1, 4),
                     status                 |-> Placed(5, 1),
                     quoteIndicatorBitfield |-> Placed(6, 1),
                     filler1                |-> Placed(7, 1),
                     side                   |-> Placed(8, 1),
                     priceLong              |-> Placed(9, 8),
                     sizeLong               |-> Placed(17, 4),
                     customerSizeLong       |-> Placed(21, 4),
                     numberOfOrdersLong     |-> Placed(25, 4),
                     filler4                |-> Placed(29, 4) ],
         sent  |-> Placed(1, 32) ] >>

(* Option 1 Sided Quote Long Message writes every byte where the model places it, and reads it from there *)
LayoutOption1SidedQuoteLongMessage ==
    \A at \in DOMAIN LaidOption1SidedQuoteLongMessage :
        LET laid == LaidOption1SidedQuoteLongMessage[at]
            read == DecodeOption1SidedQuoteLongMessage(laid.sent)
        IN  /\ EncodeOption1SidedQuoteLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex 1 Sided Quote Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplex1SidedQuoteLongMessage ==
    << [ value |-> [ productId              |-> Placed(1, 4),
                     status                 |-> Placed(5, 1),
                     quoteIndicatorBitfield |-> Placed(6, 1),
                     filler1                |-> Placed(7, 1),
                     side                   |-> Placed(8, 1),
                     priceLong              |-> Placed(9, 8),
                     sizeLong               |-> Placed(17, 4),
                     customerSizeLong       |-> Placed(21, 4),
                     numberOfOrdersLong     |-> Placed(25, 4),
                     filler4                |-> Placed(29, 4) ],
         sent  |-> Placed(1, 32) ] >>

(* Complex 1 Sided Quote Long Message writes every byte where the model places it, and reads it from there *)
LayoutComplex1SidedQuoteLongMessage ==
    \A at \in DOMAIN LaidComplex1SidedQuoteLongMessage :
        LET laid == LaidComplex1SidedQuoteLongMessage[at]
            read == DecodeComplex1SidedQuoteLongMessage(laid.sent)
        IN  /\ EncodeComplex1SidedQuoteLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option 1 Sided Quote Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOption1SidedQuoteShortMessage ==
    << [ value |-> [ productId              |-> Placed(1, 4),
                     status                 |-> Placed(5, 1),
                     quoteIndicatorBitfield |-> Placed(6, 1),
                     filler1                |-> Placed(7, 1),
                     side                   |-> Placed(8, 1),
                     priceShort             |-> Placed(9, 2),
                     sizeShort              |-> Placed(11, 2),
                     customerSizeShort      |-> Placed(13, 2),
                     numberOfOrdersShort    |-> Placed(15, 2) ],
         sent  |-> Placed(1, 16) ] >>

(* Option 1 Sided Quote Short Message writes every byte where the model places it, and reads it from there *)
LayoutOption1SidedQuoteShortMessage ==
    \A at \in DOMAIN LaidOption1SidedQuoteShortMessage :
        LET laid == LaidOption1SidedQuoteShortMessage[at]
            read == DecodeOption1SidedQuoteShortMessage(laid.sent)
        IN  /\ EncodeOption1SidedQuoteShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Request For Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionRequestForQuoteMessage ==
    << [ value |-> [ productId |-> Placed(1, 4),
                     sizeLong  |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Option Request For Quote Message writes every byte where the model places it, and reads it from there *)
LayoutOptionRequestForQuoteMessage ==
    \A at \in DOMAIN LaidOptionRequestForQuoteMessage :
        LET laid == LaidOptionRequestForQuoteMessage[at]
            read == DecodeOptionRequestForQuoteMessage(laid.sent)
        IN  /\ EncodeOptionRequestForQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionTradeMessage ==
    << [ value |-> [ productId              |-> Placed(1, 4),
                     tradeNumber            |-> Placed(5, 4),
                     tradePrice             |-> Placed(9, 8),
                     tradeVolume            |-> Placed(17, 4),
                     tradeIndicatorOpraCode |-> Placed(21, 1),
                     customerIndicator      |-> Placed(22, 1),
                     filler2                |-> Placed(23, 2),
                     matchNumber            |-> Placed(25, 8),
                     auctionId              |-> Placed(33, 4),
                     filler12               |-> Placed(37, 12) ],
         sent  |-> Placed(1, 48) ] >>

(* Option Trade Message writes every byte where the model places it, and reads it from there *)
LayoutOptionTradeMessage ==
    \A at \in DOMAIN LaidOptionTradeMessage :
        LET laid == LaidOptionTradeMessage[at]
            read == DecodeOptionTradeMessage(laid.sent)
        IN  /\ EncodeOptionTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Trade Cancel Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionTradeCancelMessage ==
    << [ value |-> [ productId              |-> Placed(1, 4),
                     tradeNumber            |-> Placed(5, 4),
                     tradePrice             |-> Placed(9, 8),
                     tradeVolume            |-> Placed(17, 4),
                     tradeIndicatorOpraCode |-> Placed(21, 1),
                     customerIndicator      |-> Placed(22, 1),
                     filler2                |-> Placed(23, 2),
                     matchNumber            |-> Placed(25, 8),
                     auctionId              |-> Placed(33, 4),
                     filler12               |-> Placed(37, 12) ],
         sent  |-> Placed(1, 48) ] >>

(* Option Trade Cancel Message writes every byte where the model places it, and reads it from there *)
LayoutOptionTradeCancelMessage ==
    \A at \in DOMAIN LaidOptionTradeCancelMessage :
        LET laid == LaidOptionTradeCancelMessage[at]
            read == DecodeOptionTradeCancelMessage(laid.sent)
        IN  /\ EncodeOptionTradeCancelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Order Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexOrderTradeMessage ==
    << [ value |-> [ productId              |-> Placed(1, 4),
                     tradeNumber            |-> Placed(5, 4),
                     tradePrice             |-> Placed(9, 8),
                     tradeVolume            |-> Placed(17, 4),
                     tradeIndicatorOpraCode |-> Placed(21, 1),
                     customerIndicator      |-> Placed(22, 1),
                     filler2                |-> Placed(23, 2),
                     matchNumber            |-> Placed(25, 8),
                     auctionId              |-> Placed(33, 4),
                     filler12               |-> Placed(37, 12) ],
         sent  |-> Placed(1, 48) ] >>

(* Complex Order Trade Message writes every byte where the model places it, and reads it from there *)
LayoutComplexOrderTradeMessage ==
    \A at \in DOMAIN LaidComplexOrderTradeMessage :
        LET laid == LaidComplexOrderTradeMessage[at]
            read == DecodeComplexOrderTradeMessage(laid.sent)
        IN  /\ EncodeComplexOrderTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Order Trade Cancel Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexOrderTradeCancelMessage ==
    << [ value |-> [ productId              |-> Placed(1, 4),
                     tradeNumber            |-> Placed(5, 4),
                     tradePrice             |-> Placed(9, 8),
                     tradeVolume            |-> Placed(17, 4),
                     tradeIndicatorOpraCode |-> Placed(21, 1),
                     customerIndicator      |-> Placed(22, 1),
                     filler2                |-> Placed(23, 2),
                     matchNumber            |-> Placed(25, 8),
                     auctionId              |-> Placed(33, 4),
                     filler12               |-> Placed(37, 12) ],
         sent  |-> Placed(1, 48) ] >>

(* Complex Order Trade Cancel Message writes every byte where the model places it, and reads it from there *)
LayoutComplexOrderTradeCancelMessage ==
    \A at \in DOMAIN LaidComplexOrderTradeCancelMessage :
        LET laid == LaidComplexOrderTradeCancelMessage[at]
            read == DecodeComplexOrderTradeCancelMessage(laid.sent)
        IN  /\ EncodeComplexOrderTradeCancelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Auction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionAuctionMessage ==
    << [ value |-> [ productId          |-> Placed(1, 4),
                     auctionIdOrOrderId |-> Placed(5, 4),
                     type               |-> Placed(9, 1),
                     auctionStatus      |-> Placed(10, 1),
                     filler5            |-> Placed(11, 5),
                     side               |-> Placed(16, 1),
                     priceLong          |-> Placed(17, 8),
                     sizeLong           |-> Placed(25, 4),
                     customerIndicator  |-> Placed(29, 1),
                     filler9            |-> Placed(30, 9),
                     firmId             |-> Placed(39, 2),
                     endTime            |-> Placed(41, 8) ],
         sent  |-> Placed(1, 48) ] >>

(* Option Auction Message writes every byte where the model places it, and reads it from there *)
LayoutOptionAuctionMessage ==
    \A at \in DOMAIN LaidOptionAuctionMessage :
        LET laid == LaidOptionAuctionMessage[at]
            read == DecodeOptionAuctionMessage(laid.sent)
        IN  /\ EncodeOptionAuctionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Exposition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionExpositionMessage ==
    << [ value |-> [ productId          |-> Placed(1, 4),
                     auctionIdOrOrderId |-> Placed(5, 4),
                     type               |-> Placed(9, 1),
                     auctionStatus      |-> Placed(10, 1),
                     filler5            |-> Placed(11, 5),
                     side               |-> Placed(16, 1),
                     priceLong          |-> Placed(17, 8),
                     sizeLong           |-> Placed(25, 4),
                     customerIndicator  |-> Placed(29, 1),
                     filler9            |-> Placed(30, 9),
                     firmId             |-> Placed(39, 2),
                     endTime            |-> Placed(41, 8) ],
         sent  |-> Placed(1, 48) ] >>

(* Option Exposition Message writes every byte where the model places it, and reads it from there *)
LayoutOptionExpositionMessage ==
    \A at \in DOMAIN LaidOptionExpositionMessage :
        LET laid == LaidOptionExpositionMessage[at]
            read == DecodeOptionExpositionMessage(laid.sent)
        IN  /\ EncodeOptionExpositionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Order Auction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexOrderAuctionMessage ==
    << [ value |-> [ productId          |-> Placed(1, 4),
                     auctionIdOrOrderId |-> Placed(5, 4),
                     type               |-> Placed(9, 1),
                     auctionStatus      |-> Placed(10, 1),
                     filler5            |-> Placed(11, 5),
                     side               |-> Placed(16, 1),
                     priceLong          |-> Placed(17, 8),
                     sizeLong           |-> Placed(25, 4),
                     customerIndicator  |-> Placed(29, 1),
                     filler9            |-> Placed(30, 9),
                     firmId             |-> Placed(39, 2),
                     endTime            |-> Placed(41, 8) ],
         sent  |-> Placed(1, 48) ] >>

(* Complex Order Auction Message writes every byte where the model places it, and reads it from there *)
LayoutComplexOrderAuctionMessage ==
    \A at \in DOMAIN LaidComplexOrderAuctionMessage :
        LET laid == LaidComplexOrderAuctionMessage[at]
            read == DecodeComplexOrderAuctionMessage(laid.sent)
        IN  /\ EncodeComplexOrderAuctionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Order Exposition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexOrderExpositionMessage ==
    << [ value |-> [ productId          |-> Placed(1, 4),
                     auctionIdOrOrderId |-> Placed(5, 4),
                     type               |-> Placed(9, 1),
                     auctionStatus      |-> Placed(10, 1),
                     filler5            |-> Placed(11, 5),
                     side               |-> Placed(16, 1),
                     priceLong          |-> Placed(17, 8),
                     sizeLong           |-> Placed(25, 4),
                     customerIndicator  |-> Placed(29, 1),
                     filler9            |-> Placed(30, 9),
                     firmId             |-> Placed(39, 2),
                     endTime            |-> Placed(41, 8) ],
         sent  |-> Placed(1, 48) ] >>

(* Complex Order Exposition Message writes every byte where the model places it, and reads it from there *)
LayoutComplexOrderExpositionMessage ==
    \A at \in DOMAIN LaidComplexOrderExpositionMessage :
        LET laid == LaidComplexOrderExpositionMessage[at]
            read == DecodeComplexOrderExpositionMessage(laid.sent)
        IN  /\ EncodeComplexOrderExpositionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingStatusMessage ==
    << [ value |-> [ group                   |-> Placed(1, 2),
                     uniqueGroupId           |-> Placed(3, 2),
                     underlyingSymbol        |-> Placed(5, 10),
                     status                  |-> Placed(15, 1),
                     openingType             |-> Placed(16, 1),
                     groupTradingEligibility |-> Placed(17, 1),
                     currentTradingSession   |-> Placed(18, 1),
                     filler6                 |-> Placed(19, 6),
                     scheduledOpeningTime    |-> Placed(25, 8),
                     quotingWidth            |-> Placed(33, 2),
                     quotingWidthType        |-> Placed(35, 1),
                     filler5                 |-> Placed(36, 5) ],
         sent  |-> Placed(1, 40) ] >>

(* Trading Status Message writes every byte where the model places it, and reads it from there *)
LayoutTradingStatusMessage ==
    \A at \in DOMAIN LaidTradingStatusMessage :
        LET laid == LaidTradingStatusMessage[at]
            read == DecodeTradingStatusMessage(laid.sent)
        IN  /\ EncodeTradingStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    LET first ==
            [ messageHeaderFiller         |-> Placed(4, 1),
              timeOffsetFromReferenceTime |-> Placed(5, 4),
              payload                     |-> [tag |-> LoginMessageCode, body |-> LaidLoginMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<40, 0, 1>> \o Placed(4, 5) \o LaidLoginMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LoginAcknowledgementMessageCode, body |-> [empty |-> 0]]],
         sent  |-> <<8, 0, 2>> \o Placed(4, 5) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogoutMessageCode, body |-> [empty |-> 0]]],
         sent  |-> <<8, 0, 3>> \o Placed(4, 5) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogoutAcknowledgementMessageCode, body |-> [empty |-> 0]]],
         sent  |-> <<8, 0, 4>> \o Placed(4, 5) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RetransmissionRequestMessageCode, body |-> LaidRetransmissionRequestMessage[1].value]],
         sent  |-> <<32, 0, 5>> \o Placed(4, 5) \o LaidRetransmissionRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RetransmissionBeginMessageCode, body |-> [empty |-> 0]]],
         sent  |-> <<8, 0, 6>> \o Placed(4, 5) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RetransmissionEndMessageCode, body |-> [empty |-> 0]]],
         sent  |-> <<8, 0, 7>> \o Placed(4, 5) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RetransmissionLineStatusMessageCode, body |-> LaidRetransmissionLineStatusMessage[1].value]],
         sent  |-> <<48, 0, 8>> \o Placed(4, 5) \o LaidRetransmissionLineStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> HeartbeatMessageCode, body |-> LaidHeartbeatMessage[1].value]],
         sent  |-> <<16, 0, 9>> \o Placed(4, 5) \o LaidHeartbeatMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> EndOfTransmissionMessageCode, body |-> [empty |-> 0]]],
         sent  |-> <<8, 0, 11>> \o Placed(4, 5) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ErrorMessageCode, body |-> LaidErrorMessage[1].value]],
         sent  |-> <<96, 0, 12>> \o Placed(4, 5) \o LaidErrorMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NonFlexOptionInstrumentMessageCode, body |-> LaidNonFlexOptionInstrumentMessage[1].value]],
         sent  |-> <<64, 0, 20>> \o Placed(4, 5) \o LaidNonFlexOptionInstrumentMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> FlexOptionInstrumentMessageCode, body |-> LaidFlexOptionInstrumentMessage[1].value]],
         sent  |-> <<64, 0, 21>> \o Placed(4, 5) \o LaidFlexOptionInstrumentMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ComplexNonFlexInstrumentMessageCode, body |-> LaidComplexNonFlexInstrumentMessage[1].value]],
         sent  |-> <<88, 0, 25>> \o Placed(4, 5) \o LaidComplexNonFlexInstrumentMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ComplexFlexInstrumentMessageCode, body |-> LaidComplexFlexInstrumentMessage[1].value]],
         sent  |-> <<88, 0, 26>> \o Placed(4, 5) \o LaidComplexFlexInstrumentMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OptionOpeningPriceMessageCode, body |-> LaidOptionOpeningPriceMessage[1].value]],
         sent  |-> <<56, 0, 58>> \o Placed(4, 5) \o LaidOptionOpeningPriceMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OptionMarketDepthLongMessageCode, body |-> LaidOptionMarketDepthLongMessage[1].value]],
         sent  |-> <<96, 0, 30>> \o Placed(4, 5) \o LaidOptionMarketDepthLongMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ComplexMarketDepthLongMessageCode, body |-> LaidComplexMarketDepthLongMessage[1].value]],
         sent  |-> <<96, 0, 40>> \o Placed(4, 5) \o LaidComplexMarketDepthLongMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OptionMarketDepthShortMessageCode, body |-> LaidOptionMarketDepthShortMessage[1].value]],
         sent  |-> <<48, 0, 32>> \o Placed(4, 5) \o LaidOptionMarketDepthShortMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> Option2SidedQuoteLongMessageCode, body |-> LaidOption2SidedQuoteLongMessage[1].value]],
         sent  |-> <<64, 0, 50>> \o Placed(4, 5) \o LaidOption2SidedQuoteLongMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> Complex2SidedQuoteLongMessageCode, body |-> LaidComplex2SidedQuoteLongMessage[1].value]],
         sent  |-> <<64, 0, 60>> \o Placed(4, 5) \o LaidComplex2SidedQuoteLongMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> Option2SidedQuoteShortMessageCode, body |-> LaidOption2SidedQuoteShortMessage[1].value]],
         sent  |-> <<32, 0, 52>> \o Placed(4, 5) \o LaidOption2SidedQuoteShortMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> Option1SidedQuoteLongMessageCode, body |-> LaidOption1SidedQuoteLongMessage[1].value]],
         sent  |-> <<40, 0, 70>> \o Placed(4, 5) \o LaidOption1SidedQuoteLongMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> Complex1SidedQuoteLongMessageCode, body |-> LaidComplex1SidedQuoteLongMessage[1].value]],
         sent  |-> <<40, 0, 80>> \o Placed(4, 5) \o LaidComplex1SidedQuoteLongMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> Option1SidedQuoteShortMessageCode, body |-> LaidOption1SidedQuoteShortMessage[1].value]],
         sent  |-> <<24, 0, 72>> \o Placed(4, 5) \o LaidOption1SidedQuoteShortMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OptionRequestForQuoteMessageCode, body |-> LaidOptionRequestForQuoteMessage[1].value]],
         sent  |-> <<16, 0, 59>> \o Placed(4, 5) \o LaidOptionRequestForQuoteMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OptionTradeMessageCode, body |-> LaidOptionTradeMessage[1].value]],
         sent  |-> <<56, 0, 90>> \o Placed(4, 5) \o LaidOptionTradeMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OptionTradeCancelMessageCode, body |-> LaidOptionTradeCancelMessage[1].value]],
         sent  |-> <<56, 0, 91>> \o Placed(4, 5) \o LaidOptionTradeCancelMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ComplexOrderTradeMessageCode, body |-> LaidComplexOrderTradeMessage[1].value]],
         sent  |-> <<56, 0, 95>> \o Placed(4, 5) \o LaidComplexOrderTradeMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ComplexOrderTradeCancelMessageCode, body |-> LaidComplexOrderTradeCancelMessage[1].value]],
         sent  |-> <<56, 0, 96>> \o Placed(4, 5) \o LaidComplexOrderTradeCancelMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OptionAuctionMessageCode, body |-> LaidOptionAuctionMessage[1].value]],
         sent  |-> <<56, 0, 100>> \o Placed(4, 5) \o LaidOptionAuctionMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OptionExpositionMessageCode, body |-> LaidOptionExpositionMessage[1].value]],
         sent  |-> <<56, 0, 101>> \o Placed(4, 5) \o LaidOptionExpositionMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ComplexOrderAuctionMessageCode, body |-> LaidComplexOrderAuctionMessage[1].value]],
         sent  |-> <<56, 0, 105>> \o Placed(4, 5) \o LaidComplexOrderAuctionMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ComplexOrderExpositionMessageCode, body |-> LaidComplexOrderExpositionMessage[1].value]],
         sent  |-> <<56, 0, 106>> \o Placed(4, 5) \o LaidComplexOrderExpositionMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradingStatusMessageCode, body |-> LaidTradingStatusMessage[1].value]],
         sent  |-> <<48, 0, 110>> \o Placed(4, 5) \o LaidTradingStatusMessage[1].sent ] >>

(* Message writes every byte where the model places it, and reads it from there *)
LayoutMessage ==
    \A at \in DOMAIN LaidMessage :
        LET laid == LaidMessage[at]
            read == DecodeMessage(laid.sent)
        IN  /\ EncodeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Block laid out: what each field holds, and the bytes the model sends it as *)
LaidBlock ==
    << [ value |-> [ numberOfMessagesInBlock |-> Placed(3, 2),
                     blockContentBitField    |-> Placed(5, 4),
                     lineName                |-> Placed(9, 1),
                     blockHeaderFiller       |-> Placed(10, 7),
                     referenceTimestamp      |-> Placed(17, 8),
                     messageSequenceNumber   |-> Placed(25, 8),
                     message                 |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> <<80, 0>> \o Placed(3, 30) \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

(* Block writes every byte where the model places it, and reads it from there *)
LayoutBlock ==
    \A at \in DOMAIN LaidBlock :
        LET laid == LaidBlock[at]
            read == DecodeBlock(laid.sent)
        IN  /\ EncodeBlock(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacket ==
    << [ value |-> [ block |-> <<LaidBlock[1].value, LaidBlock[1].value>> ],
         sent  |-> LaidBlock[1].sent \o LaidBlock[1].sent ] >>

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

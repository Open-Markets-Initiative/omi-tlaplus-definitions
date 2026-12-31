----------------- MODULE C1Options_ComplexTop_Spin_v1_1_66 -----------------
(***************************************************************************)
(* Chicago Board Options Exchange Complex Top v1.1.66                      *)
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
(* Note: a Message Count of 0 marks Heartbeat and carries no Message.      *)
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
(* Login Message: 20 bytes                                                 *)
(***************************************************************************)

LoginMessage ==
    [ sessionSubId : Sample(4),
      username     : Sample(4),
      filler       : Sample(2),
      password     : Sample(10) ]

EncodeLoginMessage(message) ==
    message.sessionSubId
        \o message.username
        \o message.filler
        \o message.password

DecodeLoginMessage(bytes) ==
    LET sessionSubId == ReadBytes(bytes, 4) IN IF ~sessionSubId.ok THEN Fail ELSE
    LET username == ReadBytes(sessionSubId.rest, 4) IN IF ~username.ok THEN Fail ELSE
    LET filler == ReadBytes(username.rest, 2) IN IF ~filler.ok THEN Fail ELSE
    LET password == ReadBytes(filler.rest, 10) IN IF ~password.ok THEN Fail ELSE
    Ok([ sessionSubId |-> sessionSubId.value,
         username     |-> username.value,
         filler       |-> filler.value,
         password     |-> password.value ], password.rest)

ZeroLoginMessage ==
    [ sessionSubId |-> [i \in 1 .. 4 |-> 0],
      username     |-> [i \in 1 .. 4 |-> 0],
      filler       |-> [i \in 1 .. 2 |-> 0],
      password     |-> [i \in 1 .. 10 |-> 0] ]

(* Login Message at zero, then each field in turn at the values it is checked at *)
CheckedLoginMessage ==
    { ZeroLoginMessage }
        \cup { [ZeroLoginMessage EXCEPT !.sessionSubId = one] : one \in Sample(4) }
        \cup { [ZeroLoginMessage EXCEPT !.username = one] : one \in Sample(4) }
        \cup { [ZeroLoginMessage EXCEPT !.filler = one] : one \in Sample(2) }
        \cup { [ZeroLoginMessage EXCEPT !.password = one] : one \in Sample(10) }

(***************************************************************************)
(* Login Response Message: 1 bytes                                         *)
(***************************************************************************)

LoginResponseMessage ==
    [ loginResponseStatus : Sample(1) ]

EncodeLoginResponseMessage(message) ==
    message.loginResponseStatus

DecodeLoginResponseMessage(bytes) ==
    LET loginResponseStatus == ReadBytes(bytes, 1) IN IF ~loginResponseStatus.ok THEN Fail ELSE
    Ok([ loginResponseStatus |-> loginResponseStatus.value ], loginResponseStatus.rest)

ZeroLoginResponseMessage ==
    [ loginResponseStatus |-> [i \in 1 .. 1 |-> 0] ]

(* Login Response Message at zero, then each field in turn at the values it is checked at *)
CheckedLoginResponseMessage ==
    { ZeroLoginResponseMessage }
        \cup { [ZeroLoginResponseMessage EXCEPT !.loginResponseStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Spin Image Available Message: 4 bytes                                   *)
(***************************************************************************)

SpinImageAvailableMessage ==
    [ sequence : Sample(4) ]

EncodeSpinImageAvailableMessage(message) ==
    message.sequence

DecodeSpinImageAvailableMessage(bytes) ==
    LET sequence == ReadBytes(bytes, 4) IN IF ~sequence.ok THEN Fail ELSE
    Ok([ sequence |-> sequence.value ], sequence.rest)

ZeroSpinImageAvailableMessage ==
    [ sequence |-> [i \in 1 .. 4 |-> 0] ]

(* Spin Image Available Message at zero, then each field in turn at the values it is checked at *)
CheckedSpinImageAvailableMessage ==
    { ZeroSpinImageAvailableMessage }
        \cup { [ZeroSpinImageAvailableMessage EXCEPT !.sequence = one] : one \in Sample(4) }

(***************************************************************************)
(* Spin Request Message: 4 bytes                                           *)
(***************************************************************************)

SpinRequestMessage ==
    [ sequence : Sample(4) ]

EncodeSpinRequestMessage(message) ==
    message.sequence

DecodeSpinRequestMessage(bytes) ==
    LET sequence == ReadBytes(bytes, 4) IN IF ~sequence.ok THEN Fail ELSE
    Ok([ sequence |-> sequence.value ], sequence.rest)

ZeroSpinRequestMessage ==
    [ sequence |-> [i \in 1 .. 4 |-> 0] ]

(* Spin Request Message at zero, then each field in turn at the values it is checked at *)
CheckedSpinRequestMessage ==
    { ZeroSpinRequestMessage }
        \cup { [ZeroSpinRequestMessage EXCEPT !.sequence = one] : one \in Sample(4) }

(***************************************************************************)
(* Spin Response Message: 9 bytes                                          *)
(***************************************************************************)

SpinResponseMessage ==
    [ sequence           : Sample(4),
      orderCount         : Sample(4),
      spinResponseStatus : Sample(1) ]

EncodeSpinResponseMessage(message) ==
    message.sequence
        \o message.orderCount
        \o message.spinResponseStatus

DecodeSpinResponseMessage(bytes) ==
    LET sequence == ReadBytes(bytes, 4) IN IF ~sequence.ok THEN Fail ELSE
    LET orderCount == ReadBytes(sequence.rest, 4) IN IF ~orderCount.ok THEN Fail ELSE
    LET spinResponseStatus == ReadBytes(orderCount.rest, 1) IN IF ~spinResponseStatus.ok THEN Fail ELSE
    Ok([ sequence           |-> sequence.value,
         orderCount         |-> orderCount.value,
         spinResponseStatus |-> spinResponseStatus.value ], spinResponseStatus.rest)

ZeroSpinResponseMessage ==
    [ sequence           |-> [i \in 1 .. 4 |-> 0],
      orderCount         |-> [i \in 1 .. 4 |-> 0],
      spinResponseStatus |-> [i \in 1 .. 1 |-> 0] ]

(* Spin Response Message at zero, then each field in turn at the values it is checked at *)
CheckedSpinResponseMessage ==
    { ZeroSpinResponseMessage }
        \cup { [ZeroSpinResponseMessage EXCEPT !.sequence = one] : one \in Sample(4) }
        \cup { [ZeroSpinResponseMessage EXCEPT !.orderCount = one] : one \in Sample(4) }
        \cup { [ZeroSpinResponseMessage EXCEPT !.spinResponseStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Spin Finished Message: 4 bytes                                          *)
(***************************************************************************)

SpinFinishedMessage ==
    [ sequence : Sample(4) ]

EncodeSpinFinishedMessage(message) ==
    message.sequence

DecodeSpinFinishedMessage(bytes) ==
    LET sequence == ReadBytes(bytes, 4) IN IF ~sequence.ok THEN Fail ELSE
    Ok([ sequence |-> sequence.value ], sequence.rest)

ZeroSpinFinishedMessage ==
    [ sequence |-> [i \in 1 .. 4 |-> 0] ]

(* Spin Finished Message at zero, then each field in turn at the values it is checked at *)
CheckedSpinFinishedMessage ==
    { ZeroSpinFinishedMessage }
        \cup { [ZeroSpinFinishedMessage EXCEPT !.sequence = one] : one \in Sample(4) }

(***************************************************************************)
(* Instrument Definition Request Message: 4 bytes                          *)
(***************************************************************************)

InstrumentDefinitionRequestMessage ==
    [ sequence : Sample(4) ]

EncodeInstrumentDefinitionRequestMessage(message) ==
    message.sequence

DecodeInstrumentDefinitionRequestMessage(bytes) ==
    LET sequence == ReadBytes(bytes, 4) IN IF ~sequence.ok THEN Fail ELSE
    Ok([ sequence |-> sequence.value ], sequence.rest)

ZeroInstrumentDefinitionRequestMessage ==
    [ sequence |-> [i \in 1 .. 4 |-> 0] ]

(* Instrument Definition Request Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentDefinitionRequestMessage ==
    { ZeroInstrumentDefinitionRequestMessage }
        \cup { [ZeroInstrumentDefinitionRequestMessage EXCEPT !.sequence = one] : one \in Sample(4) }

(***************************************************************************)
(* Instrument Definition Response Message: 9 bytes                         *)
(***************************************************************************)

InstrumentDefinitionResponseMessage ==
    [ sequence                           : Sample(4),
      instrumentCount                    : Sample(4),
      instrumentDefinitionResponseStatus : Sample(1) ]

EncodeInstrumentDefinitionResponseMessage(message) ==
    message.sequence
        \o message.instrumentCount
        \o message.instrumentDefinitionResponseStatus

DecodeInstrumentDefinitionResponseMessage(bytes) ==
    LET sequence == ReadBytes(bytes, 4) IN IF ~sequence.ok THEN Fail ELSE
    LET instrumentCount == ReadBytes(sequence.rest, 4) IN IF ~instrumentCount.ok THEN Fail ELSE
    LET instrumentDefinitionResponseStatus == ReadBytes(instrumentCount.rest, 1) IN IF ~instrumentDefinitionResponseStatus.ok THEN Fail ELSE
    Ok([ sequence                           |-> sequence.value,
         instrumentCount                    |-> instrumentCount.value,
         instrumentDefinitionResponseStatus |-> instrumentDefinitionResponseStatus.value ], instrumentDefinitionResponseStatus.rest)

ZeroInstrumentDefinitionResponseMessage ==
    [ sequence                           |-> [i \in 1 .. 4 |-> 0],
      instrumentCount                    |-> [i \in 1 .. 4 |-> 0],
      instrumentDefinitionResponseStatus |-> [i \in 1 .. 1 |-> 0] ]

(* Instrument Definition Response Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentDefinitionResponseMessage ==
    { ZeroInstrumentDefinitionResponseMessage }
        \cup { [ZeroInstrumentDefinitionResponseMessage EXCEPT !.sequence = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentDefinitionResponseMessage EXCEPT !.instrumentCount = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentDefinitionResponseMessage EXCEPT !.instrumentDefinitionResponseStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Time Reference Message: 16 bytes                                        *)
(***************************************************************************)

TimeReferenceMessage ==
    [ midnightReference : Sample(4),
      time              : Sample(4),
      timeOffset        : Sample(4),
      tradeDate         : Sample(4) ]

EncodeTimeReferenceMessage(message) ==
    message.midnightReference
        \o message.time
        \o message.timeOffset
        \o message.tradeDate

DecodeTimeReferenceMessage(bytes) ==
    LET midnightReference == ReadBytes(bytes, 4) IN IF ~midnightReference.ok THEN Fail ELSE
    LET time == ReadBytes(midnightReference.rest, 4) IN IF ~time.ok THEN Fail ELSE
    LET timeOffset == ReadBytes(time.rest, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(timeOffset.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    Ok([ midnightReference |-> midnightReference.value,
         time              |-> time.value,
         timeOffset        |-> timeOffset.value,
         tradeDate         |-> tradeDate.value ], tradeDate.rest)

ZeroTimeReferenceMessage ==
    [ midnightReference |-> [i \in 1 .. 4 |-> 0],
      time              |-> [i \in 1 .. 4 |-> 0],
      timeOffset        |-> [i \in 1 .. 4 |-> 0],
      tradeDate         |-> [i \in 1 .. 4 |-> 0] ]

(* Time Reference Message at zero, then each field in turn at the values it is checked at *)
CheckedTimeReferenceMessage ==
    { ZeroTimeReferenceMessage }
        \cup { [ZeroTimeReferenceMessage EXCEPT !.midnightReference = one] : one \in Sample(4) }
        \cup { [ZeroTimeReferenceMessage EXCEPT !.time = one] : one \in Sample(4) }
        \cup { [ZeroTimeReferenceMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroTimeReferenceMessage EXCEPT !.tradeDate = one] : one \in Sample(4) }

(***************************************************************************)
(* Time Message: 8 bytes                                                   *)
(***************************************************************************)

TimeMessage ==
    [ time      : Sample(4),
      epochTime : Sample(4) ]

EncodeTimeMessage(message) ==
    message.time
        \o message.epochTime

DecodeTimeMessage(bytes) ==
    LET time == ReadBytes(bytes, 4) IN IF ~time.ok THEN Fail ELSE
    LET epochTime == ReadBytes(time.rest, 4) IN IF ~epochTime.ok THEN Fail ELSE
    Ok([ time      |-> time.value,
         epochTime |-> epochTime.value ], epochTime.rest)

ZeroTimeMessage ==
    [ time      |-> [i \in 1 .. 4 |-> 0],
      epochTime |-> [i \in 1 .. 4 |-> 0] ]

(* Time Message at zero, then each field in turn at the values it is checked at *)
CheckedTimeMessage ==
    { ZeroTimeMessage }
        \cup { [ZeroTimeMessage EXCEPT !.time = one] : one \in Sample(4) }
        \cup { [ZeroTimeMessage EXCEPT !.epochTime = one] : one \in Sample(4) }

(***************************************************************************)
(* Symbol Mapping Message: 36 bytes                                        *)
(***************************************************************************)

SymbolMappingMessage ==
    [ feedSymbol      : Sample(6),
      osiSymbol       : Sample(21),
      symbolCondition : Sample(1),
      underlying      : Sample(8) ]

EncodeSymbolMappingMessage(message) ==
    message.feedSymbol
        \o message.osiSymbol
        \o message.symbolCondition
        \o message.underlying

DecodeSymbolMappingMessage(bytes) ==
    LET feedSymbol == ReadBytes(bytes, 6) IN IF ~feedSymbol.ok THEN Fail ELSE
    LET osiSymbol == ReadBytes(feedSymbol.rest, 21) IN IF ~osiSymbol.ok THEN Fail ELSE
    LET symbolCondition == ReadBytes(osiSymbol.rest, 1) IN IF ~symbolCondition.ok THEN Fail ELSE
    LET underlying == ReadBytes(symbolCondition.rest, 8) IN IF ~underlying.ok THEN Fail ELSE
    Ok([ feedSymbol      |-> feedSymbol.value,
         osiSymbol       |-> osiSymbol.value,
         symbolCondition |-> symbolCondition.value,
         underlying      |-> underlying.value ], underlying.rest)

ZeroSymbolMappingMessage ==
    [ feedSymbol      |-> [i \in 1 .. 6 |-> 0],
      osiSymbol       |-> [i \in 1 .. 21 |-> 0],
      symbolCondition |-> [i \in 1 .. 1 |-> 0],
      underlying      |-> [i \in 1 .. 8 |-> 0] ]

(* Symbol Mapping Message at zero, then each field in turn at the values it is checked at *)
CheckedSymbolMappingMessage ==
    { ZeroSymbolMappingMessage }
        \cup { [ZeroSymbolMappingMessage EXCEPT !.feedSymbol = one] : one \in Sample(6) }
        \cup { [ZeroSymbolMappingMessage EXCEPT !.osiSymbol = one] : one \in Sample(21) }
        \cup { [ZeroSymbolMappingMessage EXCEPT !.symbolCondition = one] : one \in Sample(1) }
        \cup { [ZeroSymbolMappingMessage EXCEPT !.underlying = one] : one \in Sample(8) }

(***************************************************************************)
(* Complex Leg: 13 bytes                                                   *)
(***************************************************************************)

ComplexLeg ==
    [ legSymbolLong   : Sample(8),
      legRatio        : Sample(4),
      legSecurityType : Sample(1) ]

EncodeComplexLeg(message) ==
    message.legSymbolLong
        \o message.legRatio
        \o message.legSecurityType

DecodeComplexLeg(bytes) ==
    LET legSymbolLong == ReadBytes(bytes, 8) IN IF ~legSymbolLong.ok THEN Fail ELSE
    LET legRatio == ReadBytes(legSymbolLong.rest, 4) IN IF ~legRatio.ok THEN Fail ELSE
    LET legSecurityType == ReadBytes(legRatio.rest, 1) IN IF ~legSecurityType.ok THEN Fail ELSE
    Ok([ legSymbolLong   |-> legSymbolLong.value,
         legRatio        |-> legRatio.value,
         legSecurityType |-> legSecurityType.value ], legSecurityType.rest)

ZeroComplexLeg ==
    [ legSymbolLong   |-> [i \in 1 .. 8 |-> 0],
      legRatio        |-> [i \in 1 .. 4 |-> 0],
      legSecurityType |-> [i \in 1 .. 1 |-> 0] ]

(* Complex Leg at zero, then each field in turn at the values it is checked at *)
CheckedComplexLeg ==
    { ZeroComplexLeg }
        \cup { [ZeroComplexLeg EXCEPT !.legSymbolLong = one] : one \in Sample(8) }
        \cup { [ZeroComplexLeg EXCEPT !.legRatio = one] : one \in Sample(4) }
        \cup { [ZeroComplexLeg EXCEPT !.legSecurityType = one] : one \in Sample(1) }

(* A run of Complex Leg, written one after another *)
RECURSIVE EncodeComplexLegList(_)
EncodeComplexLegList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeComplexLeg(Head(messages)) \o EncodeComplexLegList(Tail(messages))

(* As many Complex Leg as the field that counts them says *)
RECURSIVE ReadComplexLegList(_, _)
ReadComplexLegList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeComplexLeg(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadComplexLegList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Complex Leg of each kind, for the lists that carry them *)
OneComplexLeg == { ZeroComplexLeg }

(***************************************************************************)
(* Complex Instrument Definition Expanded Message                          *)
(***************************************************************************)

ComplexInstrumentDefinitionExpandedMessage ==
    [ timeOffset                  : Sample(4),
      complexInstrumentId         : Sample(6),
      complexInstrumentUnderlying : Sample(8),
      complexInstrumentType       : Sample(4),
      complexLeg                  : SampleLists(OneComplexLeg) ]

EncodeComplexInstrumentDefinitionExpandedMessage(message) ==
    message.timeOffset
        \o message.complexInstrumentId
        \o message.complexInstrumentUnderlying
        \o message.complexInstrumentType
        \o EncodeUIntBE(Len(message.complexLeg), 1)
        \o EncodeComplexLegList(message.complexLeg)

DecodeComplexInstrumentDefinitionExpandedMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET complexInstrumentId == ReadBytes(timeOffset.rest, 6) IN IF ~complexInstrumentId.ok THEN Fail ELSE
    LET complexInstrumentUnderlying == ReadBytes(complexInstrumentId.rest, 8) IN IF ~complexInstrumentUnderlying.ok THEN Fail ELSE
    LET complexInstrumentType == ReadBytes(complexInstrumentUnderlying.rest, 4) IN IF ~complexInstrumentType.ok THEN Fail ELSE
    LET legCount == ReadUIntBE(complexInstrumentType.rest, 1) IN IF ~legCount.ok THEN Fail ELSE
    LET complexLeg == ReadComplexLegList(legCount.rest, legCount.value) IN IF ~complexLeg.ok THEN Fail ELSE
    Ok([ timeOffset                  |-> timeOffset.value,
         complexInstrumentId         |-> complexInstrumentId.value,
         complexInstrumentUnderlying |-> complexInstrumentUnderlying.value,
         complexInstrumentType       |-> complexInstrumentType.value,
         complexLeg                  |-> complexLeg.value ], complexLeg.rest)

ZeroComplexInstrumentDefinitionExpandedMessage ==
    [ timeOffset                  |-> [i \in 1 .. 4 |-> 0],
      complexInstrumentId         |-> [i \in 1 .. 6 |-> 0],
      complexInstrumentUnderlying |-> [i \in 1 .. 8 |-> 0],
      complexInstrumentType       |-> [i \in 1 .. 4 |-> 0],
      complexLeg                  |-> << >> ]

(* Complex Instrument Definition Expanded Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexInstrumentDefinitionExpandedMessage ==
    { ZeroComplexInstrumentDefinitionExpandedMessage }
        \cup { [ZeroComplexInstrumentDefinitionExpandedMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroComplexInstrumentDefinitionExpandedMessage EXCEPT !.complexInstrumentId = one] : one \in Sample(6) }
        \cup { [ZeroComplexInstrumentDefinitionExpandedMessage EXCEPT !.complexInstrumentUnderlying = one] : one \in Sample(8) }
        \cup { [ZeroComplexInstrumentDefinitionExpandedMessage EXCEPT !.complexInstrumentType = one] : one \in Sample(4) }
        \cup { [ZeroComplexInstrumentDefinitionExpandedMessage EXCEPT !.complexLeg = one] : one \in SampleLists(OneComplexLeg) }

(***************************************************************************)
(* Edcid Leg: 10 bytes                                                     *)
(***************************************************************************)

EdcidLeg ==
    [ legSymbolShort : Sample(6),
      legRatio       : Sample(4) ]

EncodeEdcidLeg(message) ==
    message.legSymbolShort
        \o message.legRatio

DecodeEdcidLeg(bytes) ==
    LET legSymbolShort == ReadBytes(bytes, 6) IN IF ~legSymbolShort.ok THEN Fail ELSE
    LET legRatio == ReadBytes(legSymbolShort.rest, 4) IN IF ~legRatio.ok THEN Fail ELSE
    Ok([ legSymbolShort |-> legSymbolShort.value,
         legRatio       |-> legRatio.value ], legRatio.rest)

ZeroEdcidLeg ==
    [ legSymbolShort |-> [i \in 1 .. 6 |-> 0],
      legRatio       |-> [i \in 1 .. 4 |-> 0] ]

(* Edcid Leg at zero, then each field in turn at the values it is checked at *)
CheckedEdcidLeg ==
    { ZeroEdcidLeg }
        \cup { [ZeroEdcidLeg EXCEPT !.legSymbolShort = one] : one \in Sample(6) }
        \cup { [ZeroEdcidLeg EXCEPT !.legRatio = one] : one \in Sample(4) }

(* A run of Edcid Leg, written one after another *)
RECURSIVE EncodeEdcidLegList(_)
EncodeEdcidLegList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeEdcidLeg(Head(messages)) \o EncodeEdcidLegList(Tail(messages))

(* As many Edcid Leg as the field that counts them says *)
RECURSIVE ReadEdcidLegList(_, _)
ReadEdcidLegList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeEdcidLeg(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadEdcidLegList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Edcid Leg of each kind, for the lists that carry them *)
OneEdcidLeg == { ZeroEdcidLeg }

(***************************************************************************)
(* Exchange Designated Complex Instrument Definition Message               *)
(***************************************************************************)

ExchangeDesignatedComplexInstrumentDefinitionMessage ==
    [ timeOffset                  : Sample(4),
      complexInstrumentId         : Sample(6),
      complexInstrumentUnderlying : Sample(8),
      edciType                    : Sample(20),
      edciSubtype                 : Sample(20),
      reserved2                   : Sample(2),
      edcidLeg                    : SampleLists(OneEdcidLeg) ]

EncodeExchangeDesignatedComplexInstrumentDefinitionMessage(message) ==
    message.timeOffset
        \o message.complexInstrumentId
        \o message.complexInstrumentUnderlying
        \o message.edciType
        \o message.edciSubtype
        \o message.reserved2
        \o EncodeUIntBE(Len(message.edcidLeg), 1)
        \o EncodeEdcidLegList(message.edcidLeg)

DecodeExchangeDesignatedComplexInstrumentDefinitionMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET complexInstrumentId == ReadBytes(timeOffset.rest, 6) IN IF ~complexInstrumentId.ok THEN Fail ELSE
    LET complexInstrumentUnderlying == ReadBytes(complexInstrumentId.rest, 8) IN IF ~complexInstrumentUnderlying.ok THEN Fail ELSE
    LET edciType == ReadBytes(complexInstrumentUnderlying.rest, 20) IN IF ~edciType.ok THEN Fail ELSE
    LET edciSubtype == ReadBytes(edciType.rest, 20) IN IF ~edciSubtype.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(edciSubtype.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET legCount == ReadUIntBE(reserved2.rest, 1) IN IF ~legCount.ok THEN Fail ELSE
    LET edcidLeg == ReadEdcidLegList(legCount.rest, legCount.value) IN IF ~edcidLeg.ok THEN Fail ELSE
    Ok([ timeOffset                  |-> timeOffset.value,
         complexInstrumentId         |-> complexInstrumentId.value,
         complexInstrumentUnderlying |-> complexInstrumentUnderlying.value,
         edciType                    |-> edciType.value,
         edciSubtype                 |-> edciSubtype.value,
         reserved2                   |-> reserved2.value,
         edcidLeg                    |-> edcidLeg.value ], edcidLeg.rest)

ZeroExchangeDesignatedComplexInstrumentDefinitionMessage ==
    [ timeOffset                  |-> [i \in 1 .. 4 |-> 0],
      complexInstrumentId         |-> [i \in 1 .. 6 |-> 0],
      complexInstrumentUnderlying |-> [i \in 1 .. 8 |-> 0],
      edciType                    |-> [i \in 1 .. 20 |-> 0],
      edciSubtype                 |-> [i \in 1 .. 20 |-> 0],
      reserved2                   |-> [i \in 1 .. 2 |-> 0],
      edcidLeg                    |-> << >> ]

(* Exchange Designated Complex Instrument Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedExchangeDesignatedComplexInstrumentDefinitionMessage ==
    { ZeroExchangeDesignatedComplexInstrumentDefinitionMessage }
        \cup { [ZeroExchangeDesignatedComplexInstrumentDefinitionMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroExchangeDesignatedComplexInstrumentDefinitionMessage EXCEPT !.complexInstrumentId = one] : one \in Sample(6) }
        \cup { [ZeroExchangeDesignatedComplexInstrumentDefinitionMessage EXCEPT !.complexInstrumentUnderlying = one] : one \in Sample(8) }
        \cup { [ZeroExchangeDesignatedComplexInstrumentDefinitionMessage EXCEPT !.edciType = one] : one \in Sample(20) }
        \cup { [ZeroExchangeDesignatedComplexInstrumentDefinitionMessage EXCEPT !.edciSubtype = one] : one \in Sample(20) }
        \cup { [ZeroExchangeDesignatedComplexInstrumentDefinitionMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroExchangeDesignatedComplexInstrumentDefinitionMessage EXCEPT !.edcidLeg = one] : one \in SampleLists(OneEdcidLeg) }

(***************************************************************************)
(* Single Side Update Expanded Short Message: 18 bytes                     *)
(***************************************************************************)

SingleSideUpdateExpandedShortMessage ==
    [ timeOffset            : Sample(4),
      complexInstrumentId   : Sample(6),
      side                  : Sample(1),
      bitFields             : Sample(1),
      priceShort            : Sample(2),
      quantityShort         : Sample(2),
      customerQuantityShort : Sample(2) ]

EncodeSingleSideUpdateExpandedShortMessage(message) ==
    message.timeOffset
        \o message.complexInstrumentId
        \o message.side
        \o message.bitFields
        \o message.priceShort
        \o message.quantityShort
        \o message.customerQuantityShort

DecodeSingleSideUpdateExpandedShortMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET complexInstrumentId == ReadBytes(timeOffset.rest, 6) IN IF ~complexInstrumentId.ok THEN Fail ELSE
    LET side == ReadBytes(complexInstrumentId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET bitFields == ReadBytes(side.rest, 1) IN IF ~bitFields.ok THEN Fail ELSE
    LET priceShort == ReadBytes(bitFields.rest, 2) IN IF ~priceShort.ok THEN Fail ELSE
    LET quantityShort == ReadBytes(priceShort.rest, 2) IN IF ~quantityShort.ok THEN Fail ELSE
    LET customerQuantityShort == ReadBytes(quantityShort.rest, 2) IN IF ~customerQuantityShort.ok THEN Fail ELSE
    Ok([ timeOffset            |-> timeOffset.value,
         complexInstrumentId   |-> complexInstrumentId.value,
         side                  |-> side.value,
         bitFields             |-> bitFields.value,
         priceShort            |-> priceShort.value,
         quantityShort         |-> quantityShort.value,
         customerQuantityShort |-> customerQuantityShort.value ], customerQuantityShort.rest)

ZeroSingleSideUpdateExpandedShortMessage ==
    [ timeOffset            |-> [i \in 1 .. 4 |-> 0],
      complexInstrumentId   |-> [i \in 1 .. 6 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      bitFields             |-> [i \in 1 .. 1 |-> 0],
      priceShort            |-> [i \in 1 .. 2 |-> 0],
      quantityShort         |-> [i \in 1 .. 2 |-> 0],
      customerQuantityShort |-> [i \in 1 .. 2 |-> 0] ]

(* Single Side Update Expanded Short Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleSideUpdateExpandedShortMessage ==
    { ZeroSingleSideUpdateExpandedShortMessage }
        \cup { [ZeroSingleSideUpdateExpandedShortMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideUpdateExpandedShortMessage EXCEPT !.complexInstrumentId = one] : one \in Sample(6) }
        \cup { [ZeroSingleSideUpdateExpandedShortMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroSingleSideUpdateExpandedShortMessage EXCEPT !.bitFields = one] : one \in Sample(1) }
        \cup { [ZeroSingleSideUpdateExpandedShortMessage EXCEPT !.priceShort = one] : one \in Sample(2) }
        \cup { [ZeroSingleSideUpdateExpandedShortMessage EXCEPT !.quantityShort = one] : one \in Sample(2) }
        \cup { [ZeroSingleSideUpdateExpandedShortMessage EXCEPT !.customerQuantityShort = one] : one \in Sample(2) }

(***************************************************************************)
(* Single Side Update Expanded Long Message: 28 bytes                      *)
(***************************************************************************)

SingleSideUpdateExpandedLongMessage ==
    [ timeOffset           : Sample(4),
      complexInstrumentId  : Sample(6),
      side                 : Sample(1),
      bitFields            : Sample(1),
      priceLong            : Sample(8),
      quantityLong         : Sample(4),
      customerQuantityLong : Sample(4) ]

EncodeSingleSideUpdateExpandedLongMessage(message) ==
    message.timeOffset
        \o message.complexInstrumentId
        \o message.side
        \o message.bitFields
        \o message.priceLong
        \o message.quantityLong
        \o message.customerQuantityLong

DecodeSingleSideUpdateExpandedLongMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET complexInstrumentId == ReadBytes(timeOffset.rest, 6) IN IF ~complexInstrumentId.ok THEN Fail ELSE
    LET side == ReadBytes(complexInstrumentId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET bitFields == ReadBytes(side.rest, 1) IN IF ~bitFields.ok THEN Fail ELSE
    LET priceLong == ReadBytes(bitFields.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET quantityLong == ReadBytes(priceLong.rest, 4) IN IF ~quantityLong.ok THEN Fail ELSE
    LET customerQuantityLong == ReadBytes(quantityLong.rest, 4) IN IF ~customerQuantityLong.ok THEN Fail ELSE
    Ok([ timeOffset           |-> timeOffset.value,
         complexInstrumentId  |-> complexInstrumentId.value,
         side                 |-> side.value,
         bitFields            |-> bitFields.value,
         priceLong            |-> priceLong.value,
         quantityLong         |-> quantityLong.value,
         customerQuantityLong |-> customerQuantityLong.value ], customerQuantityLong.rest)

ZeroSingleSideUpdateExpandedLongMessage ==
    [ timeOffset           |-> [i \in 1 .. 4 |-> 0],
      complexInstrumentId  |-> [i \in 1 .. 6 |-> 0],
      side                 |-> [i \in 1 .. 1 |-> 0],
      bitFields            |-> [i \in 1 .. 1 |-> 0],
      priceLong            |-> [i \in 1 .. 8 |-> 0],
      quantityLong         |-> [i \in 1 .. 4 |-> 0],
      customerQuantityLong |-> [i \in 1 .. 4 |-> 0] ]

(* Single Side Update Expanded Long Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleSideUpdateExpandedLongMessage ==
    { ZeroSingleSideUpdateExpandedLongMessage }
        \cup { [ZeroSingleSideUpdateExpandedLongMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideUpdateExpandedLongMessage EXCEPT !.complexInstrumentId = one] : one \in Sample(6) }
        \cup { [ZeroSingleSideUpdateExpandedLongMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroSingleSideUpdateExpandedLongMessage EXCEPT !.bitFields = one] : one \in Sample(1) }
        \cup { [ZeroSingleSideUpdateExpandedLongMessage EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroSingleSideUpdateExpandedLongMessage EXCEPT !.quantityLong = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideUpdateExpandedLongMessage EXCEPT !.customerQuantityLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Two Side Update Expanded Short Message: 23 bytes                        *)
(***************************************************************************)

TwoSideUpdateExpandedShortMessage ==
    [ timeOffset               : Sample(4),
      complexInstrumentId      : Sample(6),
      bitFields                : Sample(1),
      bidPriceShort            : Sample(2),
      bidQuantityShort         : Sample(2),
      bidCustomerQuantityShort : Sample(2),
      askPriceShort            : Sample(2),
      askQuantityShort         : Sample(2),
      askCustomerQuantityShort : Sample(2) ]

EncodeTwoSideUpdateExpandedShortMessage(message) ==
    message.timeOffset
        \o message.complexInstrumentId
        \o message.bitFields
        \o message.bidPriceShort
        \o message.bidQuantityShort
        \o message.bidCustomerQuantityShort
        \o message.askPriceShort
        \o message.askQuantityShort
        \o message.askCustomerQuantityShort

DecodeTwoSideUpdateExpandedShortMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET complexInstrumentId == ReadBytes(timeOffset.rest, 6) IN IF ~complexInstrumentId.ok THEN Fail ELSE
    LET bitFields == ReadBytes(complexInstrumentId.rest, 1) IN IF ~bitFields.ok THEN Fail ELSE
    LET bidPriceShort == ReadBytes(bitFields.rest, 2) IN IF ~bidPriceShort.ok THEN Fail ELSE
    LET bidQuantityShort == ReadBytes(bidPriceShort.rest, 2) IN IF ~bidQuantityShort.ok THEN Fail ELSE
    LET bidCustomerQuantityShort == ReadBytes(bidQuantityShort.rest, 2) IN IF ~bidCustomerQuantityShort.ok THEN Fail ELSE
    LET askPriceShort == ReadBytes(bidCustomerQuantityShort.rest, 2) IN IF ~askPriceShort.ok THEN Fail ELSE
    LET askQuantityShort == ReadBytes(askPriceShort.rest, 2) IN IF ~askQuantityShort.ok THEN Fail ELSE
    LET askCustomerQuantityShort == ReadBytes(askQuantityShort.rest, 2) IN IF ~askCustomerQuantityShort.ok THEN Fail ELSE
    Ok([ timeOffset               |-> timeOffset.value,
         complexInstrumentId      |-> complexInstrumentId.value,
         bitFields                |-> bitFields.value,
         bidPriceShort            |-> bidPriceShort.value,
         bidQuantityShort         |-> bidQuantityShort.value,
         bidCustomerQuantityShort |-> bidCustomerQuantityShort.value,
         askPriceShort            |-> askPriceShort.value,
         askQuantityShort         |-> askQuantityShort.value,
         askCustomerQuantityShort |-> askCustomerQuantityShort.value ], askCustomerQuantityShort.rest)

ZeroTwoSideUpdateExpandedShortMessage ==
    [ timeOffset               |-> [i \in 1 .. 4 |-> 0],
      complexInstrumentId      |-> [i \in 1 .. 6 |-> 0],
      bitFields                |-> [i \in 1 .. 1 |-> 0],
      bidPriceShort            |-> [i \in 1 .. 2 |-> 0],
      bidQuantityShort         |-> [i \in 1 .. 2 |-> 0],
      bidCustomerQuantityShort |-> [i \in 1 .. 2 |-> 0],
      askPriceShort            |-> [i \in 1 .. 2 |-> 0],
      askQuantityShort         |-> [i \in 1 .. 2 |-> 0],
      askCustomerQuantityShort |-> [i \in 1 .. 2 |-> 0] ]

(* Two Side Update Expanded Short Message at zero, then each field in turn at the values it is checked at *)
CheckedTwoSideUpdateExpandedShortMessage ==
    { ZeroTwoSideUpdateExpandedShortMessage }
        \cup { [ZeroTwoSideUpdateExpandedShortMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroTwoSideUpdateExpandedShortMessage EXCEPT !.complexInstrumentId = one] : one \in Sample(6) }
        \cup { [ZeroTwoSideUpdateExpandedShortMessage EXCEPT !.bitFields = one] : one \in Sample(1) }
        \cup { [ZeroTwoSideUpdateExpandedShortMessage EXCEPT !.bidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroTwoSideUpdateExpandedShortMessage EXCEPT !.bidQuantityShort = one] : one \in Sample(2) }
        \cup { [ZeroTwoSideUpdateExpandedShortMessage EXCEPT !.bidCustomerQuantityShort = one] : one \in Sample(2) }
        \cup { [ZeroTwoSideUpdateExpandedShortMessage EXCEPT !.askPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroTwoSideUpdateExpandedShortMessage EXCEPT !.askQuantityShort = one] : one \in Sample(2) }
        \cup { [ZeroTwoSideUpdateExpandedShortMessage EXCEPT !.askCustomerQuantityShort = one] : one \in Sample(2) }

(***************************************************************************)
(* Two Side Update Expanded Long Message: 43 bytes                         *)
(***************************************************************************)

TwoSideUpdateExpandedLongMessage ==
    [ timeOffset              : Sample(4),
      complexInstrumentId     : Sample(6),
      bitFields               : Sample(1),
      bidPriceLong            : Sample(8),
      bidQuantityLong         : Sample(4),
      bidCustomerQuantityLong : Sample(4),
      askPriceLong            : Sample(8),
      askQuantityLong         : Sample(4),
      askCustomerQuantityLong : Sample(4) ]

EncodeTwoSideUpdateExpandedLongMessage(message) ==
    message.timeOffset
        \o message.complexInstrumentId
        \o message.bitFields
        \o message.bidPriceLong
        \o message.bidQuantityLong
        \o message.bidCustomerQuantityLong
        \o message.askPriceLong
        \o message.askQuantityLong
        \o message.askCustomerQuantityLong

DecodeTwoSideUpdateExpandedLongMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET complexInstrumentId == ReadBytes(timeOffset.rest, 6) IN IF ~complexInstrumentId.ok THEN Fail ELSE
    LET bitFields == ReadBytes(complexInstrumentId.rest, 1) IN IF ~bitFields.ok THEN Fail ELSE
    LET bidPriceLong == ReadBytes(bitFields.rest, 8) IN IF ~bidPriceLong.ok THEN Fail ELSE
    LET bidQuantityLong == ReadBytes(bidPriceLong.rest, 4) IN IF ~bidQuantityLong.ok THEN Fail ELSE
    LET bidCustomerQuantityLong == ReadBytes(bidQuantityLong.rest, 4) IN IF ~bidCustomerQuantityLong.ok THEN Fail ELSE
    LET askPriceLong == ReadBytes(bidCustomerQuantityLong.rest, 8) IN IF ~askPriceLong.ok THEN Fail ELSE
    LET askQuantityLong == ReadBytes(askPriceLong.rest, 4) IN IF ~askQuantityLong.ok THEN Fail ELSE
    LET askCustomerQuantityLong == ReadBytes(askQuantityLong.rest, 4) IN IF ~askCustomerQuantityLong.ok THEN Fail ELSE
    Ok([ timeOffset              |-> timeOffset.value,
         complexInstrumentId     |-> complexInstrumentId.value,
         bitFields               |-> bitFields.value,
         bidPriceLong            |-> bidPriceLong.value,
         bidQuantityLong         |-> bidQuantityLong.value,
         bidCustomerQuantityLong |-> bidCustomerQuantityLong.value,
         askPriceLong            |-> askPriceLong.value,
         askQuantityLong         |-> askQuantityLong.value,
         askCustomerQuantityLong |-> askCustomerQuantityLong.value ], askCustomerQuantityLong.rest)

ZeroTwoSideUpdateExpandedLongMessage ==
    [ timeOffset              |-> [i \in 1 .. 4 |-> 0],
      complexInstrumentId     |-> [i \in 1 .. 6 |-> 0],
      bitFields               |-> [i \in 1 .. 1 |-> 0],
      bidPriceLong            |-> [i \in 1 .. 8 |-> 0],
      bidQuantityLong         |-> [i \in 1 .. 4 |-> 0],
      bidCustomerQuantityLong |-> [i \in 1 .. 4 |-> 0],
      askPriceLong            |-> [i \in 1 .. 8 |-> 0],
      askQuantityLong         |-> [i \in 1 .. 4 |-> 0],
      askCustomerQuantityLong |-> [i \in 1 .. 4 |-> 0] ]

(* Two Side Update Expanded Long Message at zero, then each field in turn at the values it is checked at *)
CheckedTwoSideUpdateExpandedLongMessage ==
    { ZeroTwoSideUpdateExpandedLongMessage }
        \cup { [ZeroTwoSideUpdateExpandedLongMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroTwoSideUpdateExpandedLongMessage EXCEPT !.complexInstrumentId = one] : one \in Sample(6) }
        \cup { [ZeroTwoSideUpdateExpandedLongMessage EXCEPT !.bitFields = one] : one \in Sample(1) }
        \cup { [ZeroTwoSideUpdateExpandedLongMessage EXCEPT !.bidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroTwoSideUpdateExpandedLongMessage EXCEPT !.bidQuantityLong = one] : one \in Sample(4) }
        \cup { [ZeroTwoSideUpdateExpandedLongMessage EXCEPT !.bidCustomerQuantityLong = one] : one \in Sample(4) }
        \cup { [ZeroTwoSideUpdateExpandedLongMessage EXCEPT !.askPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroTwoSideUpdateExpandedLongMessage EXCEPT !.askQuantityLong = one] : one \in Sample(4) }
        \cup { [ZeroTwoSideUpdateExpandedLongMessage EXCEPT !.askCustomerQuantityLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Top Trade Message: 35 bytes                                             *)
(***************************************************************************)

TopTradeMessage ==
    [ timeOffset          : Sample(4),
      complexInstrumentId : Sample(6),
      quantityLong        : Sample(4),
      priceLong           : Sample(8),
      executionId         : Sample(8),
      totalVolume         : Sample(4),
      tradeCondition      : Sample(1) ]

EncodeTopTradeMessage(message) ==
    message.timeOffset
        \o message.complexInstrumentId
        \o message.quantityLong
        \o message.priceLong
        \o message.executionId
        \o message.totalVolume
        \o message.tradeCondition

DecodeTopTradeMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET complexInstrumentId == ReadBytes(timeOffset.rest, 6) IN IF ~complexInstrumentId.ok THEN Fail ELSE
    LET quantityLong == ReadBytes(complexInstrumentId.rest, 4) IN IF ~quantityLong.ok THEN Fail ELSE
    LET priceLong == ReadBytes(quantityLong.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET executionId == ReadBytes(priceLong.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    LET totalVolume == ReadBytes(executionId.rest, 4) IN IF ~totalVolume.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(totalVolume.rest, 1) IN IF ~tradeCondition.ok THEN Fail ELSE
    Ok([ timeOffset          |-> timeOffset.value,
         complexInstrumentId |-> complexInstrumentId.value,
         quantityLong        |-> quantityLong.value,
         priceLong           |-> priceLong.value,
         executionId         |-> executionId.value,
         totalVolume         |-> totalVolume.value,
         tradeCondition      |-> tradeCondition.value ], tradeCondition.rest)

ZeroTopTradeMessage ==
    [ timeOffset          |-> [i \in 1 .. 4 |-> 0],
      complexInstrumentId |-> [i \in 1 .. 6 |-> 0],
      quantityLong        |-> [i \in 1 .. 4 |-> 0],
      priceLong           |-> [i \in 1 .. 8 |-> 0],
      executionId         |-> [i \in 1 .. 8 |-> 0],
      totalVolume         |-> [i \in 1 .. 4 |-> 0],
      tradeCondition      |-> [i \in 1 .. 1 |-> 0] ]

(* Top Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedTopTradeMessage ==
    { ZeroTopTradeMessage }
        \cup { [ZeroTopTradeMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroTopTradeMessage EXCEPT !.complexInstrumentId = one] : one \in Sample(6) }
        \cup { [ZeroTopTradeMessage EXCEPT !.quantityLong = one] : one \in Sample(4) }
        \cup { [ZeroTopTradeMessage EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroTopTradeMessage EXCEPT !.executionId = one] : one \in Sample(8) }
        \cup { [ZeroTopTradeMessage EXCEPT !.totalVolume = one] : one \in Sample(4) }
        \cup { [ZeroTopTradeMessage EXCEPT !.tradeCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Trading Status Message: 16 bytes                                        *)
(***************************************************************************)

TradingStatusMessage ==
    [ timeOffset          : Sample(4),
      complexInstrumentId : Sample(6),
      reserved2           : Sample(2),
      tradingStatus       : Sample(1),
      reserved1           : Sample(1),
      gthTradingStatus    : Sample(1),
      secondReserved1     : Sample(1) ]

EncodeTradingStatusMessage(message) ==
    message.timeOffset
        \o message.complexInstrumentId
        \o message.reserved2
        \o message.tradingStatus
        \o message.reserved1
        \o message.gthTradingStatus
        \o message.secondReserved1

DecodeTradingStatusMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET complexInstrumentId == ReadBytes(timeOffset.rest, 6) IN IF ~complexInstrumentId.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(complexInstrumentId.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET tradingStatus == ReadBytes(reserved2.rest, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(tradingStatus.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET gthTradingStatus == ReadBytes(reserved1.rest, 1) IN IF ~gthTradingStatus.ok THEN Fail ELSE
    LET secondReserved1 == ReadBytes(gthTradingStatus.rest, 1) IN IF ~secondReserved1.ok THEN Fail ELSE
    Ok([ timeOffset          |-> timeOffset.value,
         complexInstrumentId |-> complexInstrumentId.value,
         reserved2           |-> reserved2.value,
         tradingStatus       |-> tradingStatus.value,
         reserved1           |-> reserved1.value,
         gthTradingStatus    |-> gthTradingStatus.value,
         secondReserved1     |-> secondReserved1.value ], secondReserved1.rest)

ZeroTradingStatusMessage ==
    [ timeOffset          |-> [i \in 1 .. 4 |-> 0],
      complexInstrumentId |-> [i \in 1 .. 6 |-> 0],
      reserved2           |-> [i \in 1 .. 2 |-> 0],
      tradingStatus       |-> [i \in 1 .. 1 |-> 0],
      reserved1           |-> [i \in 1 .. 1 |-> 0],
      gthTradingStatus    |-> [i \in 1 .. 1 |-> 0],
      secondReserved1     |-> [i \in 1 .. 1 |-> 0] ]

(* Trading Status Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingStatusMessage ==
    { ZeroTradingStatusMessage }
        \cup { [ZeroTradingStatusMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.complexInstrumentId = one] : one \in Sample(6) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.gthTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.secondReserved1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

LoginMessageCode == 1  \* 0x01
LoginResponseMessageCode == 2  \* 0x02
SpinImageAvailableMessageCode == 128  \* 0x80
SpinRequestMessageCode == 129  \* 0x81
SpinResponseMessageCode == 130  \* 0x82
SpinFinishedMessageCode == 131  \* 0x83
InstrumentDefinitionRequestMessageCode == 132  \* 0x84
InstrumentDefinitionResponseMessageCode == 133  \* 0x85
InstrumentDefinitionFinishedMessageCode == 134  \* 0x86
TimeReferenceMessageCode == 177  \* 0xb1
TimeMessageCode == 32  \* 0x20
SymbolMappingMessageCode == 47  \* 0x2f
ComplexInstrumentDefinitionExpandedMessageCode == 154  \* 0x9a
ExchangeDesignatedComplexInstrumentDefinitionMessageCode == 159  \* 0x9f
SingleSideUpdateExpandedShortMessageCode == 212  \* 0xd4
SingleSideUpdateExpandedLongMessageCode == 213  \* 0xd5
TwoSideUpdateExpandedShortMessageCode == 214  \* 0xd6
TwoSideUpdateExpandedLongMessageCode == 215  \* 0xd7
TopTradeMessageCode == 184  \* 0xb8
TradingStatusMessageCode == 49  \* 0x31

Payload ==
    [ tag : {LoginMessageCode}, body : LoginMessage ]
        \cup [ tag : {LoginResponseMessageCode}, body : LoginResponseMessage ]
        \cup [ tag : {SpinImageAvailableMessageCode}, body : SpinImageAvailableMessage ]
        \cup [ tag : {SpinRequestMessageCode}, body : SpinRequestMessage ]
        \cup [ tag : {SpinResponseMessageCode}, body : SpinResponseMessage ]
        \cup [ tag : {SpinFinishedMessageCode}, body : SpinFinishedMessage ]
        \cup [ tag : {InstrumentDefinitionRequestMessageCode}, body : InstrumentDefinitionRequestMessage ]
        \cup [ tag : {InstrumentDefinitionResponseMessageCode}, body : InstrumentDefinitionResponseMessage ]
        \cup [ tag : {InstrumentDefinitionFinishedMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {TimeReferenceMessageCode}, body : TimeReferenceMessage ]
        \cup [ tag : {TimeMessageCode}, body : TimeMessage ]
        \cup [ tag : {SymbolMappingMessageCode}, body : SymbolMappingMessage ]
        \cup [ tag : {ComplexInstrumentDefinitionExpandedMessageCode}, body : ComplexInstrumentDefinitionExpandedMessage ]
        \cup [ tag : {ExchangeDesignatedComplexInstrumentDefinitionMessageCode}, body : ExchangeDesignatedComplexInstrumentDefinitionMessage ]
        \cup [ tag : {SingleSideUpdateExpandedShortMessageCode}, body : SingleSideUpdateExpandedShortMessage ]
        \cup [ tag : {SingleSideUpdateExpandedLongMessageCode}, body : SingleSideUpdateExpandedLongMessage ]
        \cup [ tag : {TwoSideUpdateExpandedShortMessageCode}, body : TwoSideUpdateExpandedShortMessage ]
        \cup [ tag : {TwoSideUpdateExpandedLongMessageCode}, body : TwoSideUpdateExpandedLongMessage ]
        \cup [ tag : {TopTradeMessageCode}, body : TopTradeMessage ]
        \cup [ tag : {TradingStatusMessageCode}, body : TradingStatusMessage ]

EncodePayload(message) ==
    CASE message.tag = LoginMessageCode -> EncodeLoginMessage(message.body)
      [] message.tag = LoginResponseMessageCode -> EncodeLoginResponseMessage(message.body)
      [] message.tag = SpinImageAvailableMessageCode -> EncodeSpinImageAvailableMessage(message.body)
      [] message.tag = SpinRequestMessageCode -> EncodeSpinRequestMessage(message.body)
      [] message.tag = SpinResponseMessageCode -> EncodeSpinResponseMessage(message.body)
      [] message.tag = SpinFinishedMessageCode -> EncodeSpinFinishedMessage(message.body)
      [] message.tag = InstrumentDefinitionRequestMessageCode -> EncodeInstrumentDefinitionRequestMessage(message.body)
      [] message.tag = InstrumentDefinitionResponseMessageCode -> EncodeInstrumentDefinitionResponseMessage(message.body)
      [] message.tag = InstrumentDefinitionFinishedMessageCode -> << >>
      [] message.tag = TimeReferenceMessageCode -> EncodeTimeReferenceMessage(message.body)
      [] message.tag = TimeMessageCode -> EncodeTimeMessage(message.body)
      [] message.tag = SymbolMappingMessageCode -> EncodeSymbolMappingMessage(message.body)
      [] message.tag = ComplexInstrumentDefinitionExpandedMessageCode -> EncodeComplexInstrumentDefinitionExpandedMessage(message.body)
      [] message.tag = ExchangeDesignatedComplexInstrumentDefinitionMessageCode -> EncodeExchangeDesignatedComplexInstrumentDefinitionMessage(message.body)
      [] message.tag = SingleSideUpdateExpandedShortMessageCode -> EncodeSingleSideUpdateExpandedShortMessage(message.body)
      [] message.tag = SingleSideUpdateExpandedLongMessageCode -> EncodeSingleSideUpdateExpandedLongMessage(message.body)
      [] message.tag = TwoSideUpdateExpandedShortMessageCode -> EncodeTwoSideUpdateExpandedShortMessage(message.body)
      [] message.tag = TwoSideUpdateExpandedLongMessageCode -> EncodeTwoSideUpdateExpandedLongMessage(message.body)
      [] message.tag = TopTradeMessageCode -> EncodeTopTradeMessage(message.body)
      [] message.tag = TradingStatusMessageCode -> EncodeTradingStatusMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = LoginMessageCode -> DecodeLoginMessage(bytes)
              [] tag = LoginResponseMessageCode -> DecodeLoginResponseMessage(bytes)
              [] tag = SpinImageAvailableMessageCode -> DecodeSpinImageAvailableMessage(bytes)
              [] tag = SpinRequestMessageCode -> DecodeSpinRequestMessage(bytes)
              [] tag = SpinResponseMessageCode -> DecodeSpinResponseMessage(bytes)
              [] tag = SpinFinishedMessageCode -> DecodeSpinFinishedMessage(bytes)
              [] tag = InstrumentDefinitionRequestMessageCode -> DecodeInstrumentDefinitionRequestMessage(bytes)
              [] tag = InstrumentDefinitionResponseMessageCode -> DecodeInstrumentDefinitionResponseMessage(bytes)
              [] tag = InstrumentDefinitionFinishedMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = TimeReferenceMessageCode -> DecodeTimeReferenceMessage(bytes)
              [] tag = TimeMessageCode -> DecodeTimeMessage(bytes)
              [] tag = SymbolMappingMessageCode -> DecodeSymbolMappingMessage(bytes)
              [] tag = ComplexInstrumentDefinitionExpandedMessageCode -> DecodeComplexInstrumentDefinitionExpandedMessage(bytes)
              [] tag = ExchangeDesignatedComplexInstrumentDefinitionMessageCode -> DecodeExchangeDesignatedComplexInstrumentDefinitionMessage(bytes)
              [] tag = SingleSideUpdateExpandedShortMessageCode -> DecodeSingleSideUpdateExpandedShortMessage(bytes)
              [] tag = SingleSideUpdateExpandedLongMessageCode -> DecodeSingleSideUpdateExpandedLongMessage(bytes)
              [] tag = TwoSideUpdateExpandedShortMessageCode -> DecodeTwoSideUpdateExpandedShortMessage(bytes)
              [] tag = TwoSideUpdateExpandedLongMessageCode -> DecodeTwoSideUpdateExpandedLongMessage(bytes)
              [] tag = TopTradeMessageCode -> DecodeTopTradeMessage(bytes)
              [] tag = TradingStatusMessageCode -> DecodeTradingStatusMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> LoginMessageCode, body |-> ZeroLoginMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> LoginMessageCode, body |-> one] : one \in CheckedLoginMessage }
        \cup { [tag |-> LoginResponseMessageCode, body |-> one] : one \in CheckedLoginResponseMessage }
        \cup { [tag |-> SpinImageAvailableMessageCode, body |-> one] : one \in CheckedSpinImageAvailableMessage }
        \cup { [tag |-> SpinRequestMessageCode, body |-> one] : one \in CheckedSpinRequestMessage }
        \cup { [tag |-> SpinResponseMessageCode, body |-> one] : one \in CheckedSpinResponseMessage }
        \cup { [tag |-> SpinFinishedMessageCode, body |-> one] : one \in CheckedSpinFinishedMessage }
        \cup { [tag |-> InstrumentDefinitionRequestMessageCode, body |-> one] : one \in CheckedInstrumentDefinitionRequestMessage }
        \cup { [tag |-> InstrumentDefinitionResponseMessageCode, body |-> one] : one \in CheckedInstrumentDefinitionResponseMessage }
        \cup { [tag |-> InstrumentDefinitionFinishedMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> TimeReferenceMessageCode, body |-> one] : one \in CheckedTimeReferenceMessage }
        \cup { [tag |-> TimeMessageCode, body |-> one] : one \in CheckedTimeMessage }
        \cup { [tag |-> SymbolMappingMessageCode, body |-> one] : one \in CheckedSymbolMappingMessage }
        \cup { [tag |-> ComplexInstrumentDefinitionExpandedMessageCode, body |-> one] : one \in CheckedComplexInstrumentDefinitionExpandedMessage }
        \cup { [tag |-> ExchangeDesignatedComplexInstrumentDefinitionMessageCode, body |-> one] : one \in CheckedExchangeDesignatedComplexInstrumentDefinitionMessage }
        \cup { [tag |-> SingleSideUpdateExpandedShortMessageCode, body |-> one] : one \in CheckedSingleSideUpdateExpandedShortMessage }
        \cup { [tag |-> SingleSideUpdateExpandedLongMessageCode, body |-> one] : one \in CheckedSingleSideUpdateExpandedLongMessage }
        \cup { [tag |-> TwoSideUpdateExpandedShortMessageCode, body |-> one] : one \in CheckedTwoSideUpdateExpandedShortMessage }
        \cup { [tag |-> TwoSideUpdateExpandedLongMessageCode, body |-> one] : one \in CheckedTwoSideUpdateExpandedLongMessage }
        \cup { [tag |-> TopTradeMessageCode, body |-> one] : one \in CheckedTopTradeMessage }
        \cup { [tag |-> TradingStatusMessageCode, body |-> one] : one \in CheckedTradingStatusMessage }

(***************************************************************************)
(* Message, framed by Message Length                                       *)
(***************************************************************************)

Message ==
    [ payload : Payload ]

EncodeMessageBody(message) ==
    EncodeUIntBE(message.payload.tag, 1)
        \o EncodePayload(message.payload)

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntBE(Len(body) + 1, 1) \o body

DecodeMessageBody(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET payload == DecodePayload(messageType.value, messageType.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ payload |-> payload.value ], payload.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntBE(bytes, 1) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 1 IN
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> LoginMessageCode, body |-> ZeroLoginMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LoginResponseMessageCode, body |-> ZeroLoginResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SpinImageAvailableMessageCode, body |-> ZeroSpinImageAvailableMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SpinRequestMessageCode, body |-> ZeroSpinRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SpinResponseMessageCode, body |-> ZeroSpinResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SpinFinishedMessageCode, body |-> ZeroSpinFinishedMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> InstrumentDefinitionRequestMessageCode, body |-> ZeroInstrumentDefinitionRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> InstrumentDefinitionResponseMessageCode, body |-> ZeroInstrumentDefinitionResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> InstrumentDefinitionFinishedMessageCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TimeReferenceMessageCode, body |-> ZeroTimeReferenceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TimeMessageCode, body |-> ZeroTimeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SymbolMappingMessageCode, body |-> ZeroSymbolMappingMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ComplexInstrumentDefinitionExpandedMessageCode, body |-> ZeroComplexInstrumentDefinitionExpandedMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ExchangeDesignatedComplexInstrumentDefinitionMessageCode, body |-> ZeroExchangeDesignatedComplexInstrumentDefinitionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SingleSideUpdateExpandedShortMessageCode, body |-> ZeroSingleSideUpdateExpandedShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SingleSideUpdateExpandedLongMessageCode, body |-> ZeroSingleSideUpdateExpandedLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TwoSideUpdateExpandedShortMessageCode, body |-> ZeroTwoSideUpdateExpandedShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TwoSideUpdateExpandedLongMessageCode, body |-> ZeroTwoSideUpdateExpandedLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TopTradeMessageCode, body |-> ZeroTopTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradingStatusMessageCode, body |-> ZeroTradingStatusMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ length   : Sample(2),
      unit     : Sample(1),
      sequence : Sample(4),
      message  : SampleLists(OneMessage) ]

EncodePacket(message) ==
    message.length
        \o EncodeUIntBE(Len(message.message), 1)
        \o message.unit
        \o message.sequence
        \o EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET length == ReadBytes(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET messageCount == ReadUIntBE(length.rest, 1) IN IF ~messageCount.ok THEN Fail ELSE
    LET unit == ReadBytes(messageCount.rest, 1) IN IF ~unit.ok THEN Fail ELSE
    LET sequence == ReadBytes(unit.rest, 4) IN IF ~sequence.ok THEN Fail ELSE
    LET message == ReadMessageList(sequence.rest, messageCount.value) IN IF ~message.ok THEN Fail ELSE
    Ok([ length   |-> length.value,
         unit     |-> unit.value,
         sequence |-> sequence.value,
         message  |-> message.value ], message.rest)

ZeroPacket ==
    [ length   |-> [i \in 1 .. 2 |-> 0],
      unit     |-> [i \in 1 .. 1 |-> 0],
      sequence |-> [i \in 1 .. 4 |-> 0],
      message  |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.length = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.unit = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.sequence = one] : one \in Sample(4) }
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

(* Every Spin Image Available Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSpinImageAvailableMessage ==
    \A message \in CheckedSpinImageAvailableMessage :
        LET read == DecodeSpinImageAvailableMessage(EncodeSpinImageAvailableMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Spin Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSpinRequestMessage ==
    \A message \in CheckedSpinRequestMessage :
        LET read == DecodeSpinRequestMessage(EncodeSpinRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Spin Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSpinResponseMessage ==
    \A message \in CheckedSpinResponseMessage :
        LET read == DecodeSpinResponseMessage(EncodeSpinResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Spin Finished Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSpinFinishedMessage ==
    \A message \in CheckedSpinFinishedMessage :
        LET read == DecodeSpinFinishedMessage(EncodeSpinFinishedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Definition Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentDefinitionRequestMessage ==
    \A message \in CheckedInstrumentDefinitionRequestMessage :
        LET read == DecodeInstrumentDefinitionRequestMessage(EncodeInstrumentDefinitionRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Definition Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentDefinitionResponseMessage ==
    \A message \in CheckedInstrumentDefinitionResponseMessage :
        LET read == DecodeInstrumentDefinitionResponseMessage(EncodeInstrumentDefinitionResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Time Reference Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTimeReferenceMessage ==
    \A message \in CheckedTimeReferenceMessage :
        LET read == DecodeTimeReferenceMessage(EncodeTimeReferenceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Time Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTimeMessage ==
    \A message \in CheckedTimeMessage :
        LET read == DecodeTimeMessage(EncodeTimeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol Mapping Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbolMappingMessage ==
    \A message \in CheckedSymbolMappingMessage :
        LET read == DecodeSymbolMappingMessage(EncodeSymbolMappingMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Leg decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexLeg ==
    \A message \in CheckedComplexLeg :
        LET read == DecodeComplexLeg(EncodeComplexLeg(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Instrument Definition Expanded Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexInstrumentDefinitionExpandedMessage ==
    \A message \in CheckedComplexInstrumentDefinitionExpandedMessage :
        LET read == DecodeComplexInstrumentDefinitionExpandedMessage(EncodeComplexInstrumentDefinitionExpandedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Edcid Leg decodes back to what was encoded, and leaves nothing over *)
RoundTripEdcidLeg ==
    \A message \in CheckedEdcidLeg :
        LET read == DecodeEdcidLeg(EncodeEdcidLeg(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Exchange Designated Complex Instrument Definition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExchangeDesignatedComplexInstrumentDefinitionMessage ==
    \A message \in CheckedExchangeDesignatedComplexInstrumentDefinitionMessage :
        LET read == DecodeExchangeDesignatedComplexInstrumentDefinitionMessage(EncodeExchangeDesignatedComplexInstrumentDefinitionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Single Side Update Expanded Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleSideUpdateExpandedShortMessage ==
    \A message \in CheckedSingleSideUpdateExpandedShortMessage :
        LET read == DecodeSingleSideUpdateExpandedShortMessage(EncodeSingleSideUpdateExpandedShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Single Side Update Expanded Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleSideUpdateExpandedLongMessage ==
    \A message \in CheckedSingleSideUpdateExpandedLongMessage :
        LET read == DecodeSingleSideUpdateExpandedLongMessage(EncodeSingleSideUpdateExpandedLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Two Side Update Expanded Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTwoSideUpdateExpandedShortMessage ==
    \A message \in CheckedTwoSideUpdateExpandedShortMessage :
        LET read == DecodeTwoSideUpdateExpandedShortMessage(EncodeTwoSideUpdateExpandedShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Two Side Update Expanded Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTwoSideUpdateExpandedLongMessage ==
    \A message \in CheckedTwoSideUpdateExpandedLongMessage :
        LET read == DecodeTwoSideUpdateExpandedLongMessage(EncodeTwoSideUpdateExpandedLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Top Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTopTradeMessage ==
    \A message \in CheckedTopTradeMessage :
        LET read == DecodeTopTradeMessage(EncodeTopTradeMessage(message))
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
        IN  DecodeUIntBE(SubSeq(bytes, 1, 1)) = Len(bytes) - 0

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
    << [ value |-> [ sessionSubId |-> Placed(1, 4),
                     username     |-> Placed(5, 4),
                     filler       |-> Placed(9, 2),
                     password     |-> Placed(11, 10) ],
         sent  |-> Placed(1, 20) ] >>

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
    << [ value |-> [ loginResponseStatus |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Login Response Message writes every byte where the model places it, and reads it from there *)
LayoutLoginResponseMessage ==
    \A at \in DOMAIN LaidLoginResponseMessage :
        LET laid == LaidLoginResponseMessage[at]
            read == DecodeLoginResponseMessage(laid.sent)
        IN  /\ EncodeLoginResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Spin Image Available Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSpinImageAvailableMessage ==
    << [ value |-> [ sequence |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Spin Image Available Message writes every byte where the model places it, and reads it from there *)
LayoutSpinImageAvailableMessage ==
    \A at \in DOMAIN LaidSpinImageAvailableMessage :
        LET laid == LaidSpinImageAvailableMessage[at]
            read == DecodeSpinImageAvailableMessage(laid.sent)
        IN  /\ EncodeSpinImageAvailableMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Spin Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSpinRequestMessage ==
    << [ value |-> [ sequence |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Spin Request Message writes every byte where the model places it, and reads it from there *)
LayoutSpinRequestMessage ==
    \A at \in DOMAIN LaidSpinRequestMessage :
        LET laid == LaidSpinRequestMessage[at]
            read == DecodeSpinRequestMessage(laid.sent)
        IN  /\ EncodeSpinRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Spin Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSpinResponseMessage ==
    << [ value |-> [ sequence           |-> Placed(1, 4),
                     orderCount         |-> Placed(5, 4),
                     spinResponseStatus |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Spin Response Message writes every byte where the model places it, and reads it from there *)
LayoutSpinResponseMessage ==
    \A at \in DOMAIN LaidSpinResponseMessage :
        LET laid == LaidSpinResponseMessage[at]
            read == DecodeSpinResponseMessage(laid.sent)
        IN  /\ EncodeSpinResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Spin Finished Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSpinFinishedMessage ==
    << [ value |-> [ sequence |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Spin Finished Message writes every byte where the model places it, and reads it from there *)
LayoutSpinFinishedMessage ==
    \A at \in DOMAIN LaidSpinFinishedMessage :
        LET laid == LaidSpinFinishedMessage[at]
            read == DecodeSpinFinishedMessage(laid.sent)
        IN  /\ EncodeSpinFinishedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Definition Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentDefinitionRequestMessage ==
    << [ value |-> [ sequence |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Instrument Definition Request Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentDefinitionRequestMessage ==
    \A at \in DOMAIN LaidInstrumentDefinitionRequestMessage :
        LET laid == LaidInstrumentDefinitionRequestMessage[at]
            read == DecodeInstrumentDefinitionRequestMessage(laid.sent)
        IN  /\ EncodeInstrumentDefinitionRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Definition Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentDefinitionResponseMessage ==
    << [ value |-> [ sequence                           |-> Placed(1, 4),
                     instrumentCount                    |-> Placed(5, 4),
                     instrumentDefinitionResponseStatus |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Instrument Definition Response Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentDefinitionResponseMessage ==
    \A at \in DOMAIN LaidInstrumentDefinitionResponseMessage :
        LET laid == LaidInstrumentDefinitionResponseMessage[at]
            read == DecodeInstrumentDefinitionResponseMessage(laid.sent)
        IN  /\ EncodeInstrumentDefinitionResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Time Reference Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTimeReferenceMessage ==
    << [ value |-> [ midnightReference |-> Placed(1, 4),
                     time              |-> Placed(5, 4),
                     timeOffset        |-> Placed(9, 4),
                     tradeDate         |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Time Reference Message writes every byte where the model places it, and reads it from there *)
LayoutTimeReferenceMessage ==
    \A at \in DOMAIN LaidTimeReferenceMessage :
        LET laid == LaidTimeReferenceMessage[at]
            read == DecodeTimeReferenceMessage(laid.sent)
        IN  /\ EncodeTimeReferenceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Time Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTimeMessage ==
    << [ value |-> [ time      |-> Placed(1, 4),
                     epochTime |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Time Message writes every byte where the model places it, and reads it from there *)
LayoutTimeMessage ==
    \A at \in DOMAIN LaidTimeMessage :
        LET laid == LaidTimeMessage[at]
            read == DecodeTimeMessage(laid.sent)
        IN  /\ EncodeTimeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol Mapping Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbolMappingMessage ==
    << [ value |-> [ feedSymbol      |-> Placed(1, 6),
                     osiSymbol       |-> Placed(7, 21),
                     symbolCondition |-> Placed(28, 1),
                     underlying      |-> Placed(29, 8) ],
         sent  |-> Placed(1, 36) ] >>

(* Symbol Mapping Message writes every byte where the model places it, and reads it from there *)
LayoutSymbolMappingMessage ==
    \A at \in DOMAIN LaidSymbolMappingMessage :
        LET laid == LaidSymbolMappingMessage[at]
            read == DecodeSymbolMappingMessage(laid.sent)
        IN  /\ EncodeSymbolMappingMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Leg laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexLeg ==
    << [ value |-> [ legSymbolLong   |-> Placed(1, 8),
                     legRatio        |-> Placed(9, 4),
                     legSecurityType |-> Placed(13, 1) ],
         sent  |-> Placed(1, 13) ] >>

(* Complex Leg writes every byte where the model places it, and reads it from there *)
LayoutComplexLeg ==
    \A at \in DOMAIN LaidComplexLeg :
        LET laid == LaidComplexLeg[at]
            read == DecodeComplexLeg(laid.sent)
        IN  /\ EncodeComplexLeg(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Instrument Definition Expanded Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexInstrumentDefinitionExpandedMessage ==
    << [ value |-> [ timeOffset                  |-> Placed(1, 4),
                     complexInstrumentId         |-> Placed(5, 6),
                     complexInstrumentUnderlying |-> Placed(11, 8),
                     complexInstrumentType       |-> Placed(19, 4),
                     complexLeg                  |-> <<LaidComplexLeg[1].value, LaidComplexLeg[1].value>> ],
         sent  |-> Placed(1, 22) \o <<2>> \o LaidComplexLeg[1].sent \o LaidComplexLeg[1].sent ] >>

(* Complex Instrument Definition Expanded Message writes every byte where the model places it, and reads it from there *)
LayoutComplexInstrumentDefinitionExpandedMessage ==
    \A at \in DOMAIN LaidComplexInstrumentDefinitionExpandedMessage :
        LET laid == LaidComplexInstrumentDefinitionExpandedMessage[at]
            read == DecodeComplexInstrumentDefinitionExpandedMessage(laid.sent)
        IN  /\ EncodeComplexInstrumentDefinitionExpandedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Edcid Leg laid out: what each field holds, and the bytes the model sends it as *)
LaidEdcidLeg ==
    << [ value |-> [ legSymbolShort |-> Placed(1, 6),
                     legRatio       |-> Placed(7, 4) ],
         sent  |-> Placed(1, 10) ] >>

(* Edcid Leg writes every byte where the model places it, and reads it from there *)
LayoutEdcidLeg ==
    \A at \in DOMAIN LaidEdcidLeg :
        LET laid == LaidEdcidLeg[at]
            read == DecodeEdcidLeg(laid.sent)
        IN  /\ EncodeEdcidLeg(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Exchange Designated Complex Instrument Definition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExchangeDesignatedComplexInstrumentDefinitionMessage ==
    << [ value |-> [ timeOffset                  |-> Placed(1, 4),
                     complexInstrumentId         |-> Placed(5, 6),
                     complexInstrumentUnderlying |-> Placed(11, 8),
                     edciType                    |-> Placed(19, 20),
                     edciSubtype                 |-> Placed(39, 20),
                     reserved2                   |-> Placed(59, 2),
                     edcidLeg                    |-> <<LaidEdcidLeg[1].value, LaidEdcidLeg[1].value>> ],
         sent  |-> Placed(1, 60) \o <<2>> \o LaidEdcidLeg[1].sent \o LaidEdcidLeg[1].sent ] >>

(* Exchange Designated Complex Instrument Definition Message writes every byte where the model places it, and reads it from there *)
LayoutExchangeDesignatedComplexInstrumentDefinitionMessage ==
    \A at \in DOMAIN LaidExchangeDesignatedComplexInstrumentDefinitionMessage :
        LET laid == LaidExchangeDesignatedComplexInstrumentDefinitionMessage[at]
            read == DecodeExchangeDesignatedComplexInstrumentDefinitionMessage(laid.sent)
        IN  /\ EncodeExchangeDesignatedComplexInstrumentDefinitionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Side Update Expanded Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleSideUpdateExpandedShortMessage ==
    << [ value |-> [ timeOffset            |-> Placed(1, 4),
                     complexInstrumentId   |-> Placed(5, 6),
                     side                  |-> Placed(11, 1),
                     bitFields             |-> Placed(12, 1),
                     priceShort            |-> Placed(13, 2),
                     quantityShort         |-> Placed(15, 2),
                     customerQuantityShort |-> Placed(17, 2) ],
         sent  |-> Placed(1, 18) ] >>

(* Single Side Update Expanded Short Message writes every byte where the model places it, and reads it from there *)
LayoutSingleSideUpdateExpandedShortMessage ==
    \A at \in DOMAIN LaidSingleSideUpdateExpandedShortMessage :
        LET laid == LaidSingleSideUpdateExpandedShortMessage[at]
            read == DecodeSingleSideUpdateExpandedShortMessage(laid.sent)
        IN  /\ EncodeSingleSideUpdateExpandedShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Side Update Expanded Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleSideUpdateExpandedLongMessage ==
    << [ value |-> [ timeOffset           |-> Placed(1, 4),
                     complexInstrumentId  |-> Placed(5, 6),
                     side                 |-> Placed(11, 1),
                     bitFields            |-> Placed(12, 1),
                     priceLong            |-> Placed(13, 8),
                     quantityLong         |-> Placed(21, 4),
                     customerQuantityLong |-> Placed(25, 4) ],
         sent  |-> Placed(1, 28) ] >>

(* Single Side Update Expanded Long Message writes every byte where the model places it, and reads it from there *)
LayoutSingleSideUpdateExpandedLongMessage ==
    \A at \in DOMAIN LaidSingleSideUpdateExpandedLongMessage :
        LET laid == LaidSingleSideUpdateExpandedLongMessage[at]
            read == DecodeSingleSideUpdateExpandedLongMessage(laid.sent)
        IN  /\ EncodeSingleSideUpdateExpandedLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Two Side Update Expanded Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTwoSideUpdateExpandedShortMessage ==
    << [ value |-> [ timeOffset               |-> Placed(1, 4),
                     complexInstrumentId      |-> Placed(5, 6),
                     bitFields                |-> Placed(11, 1),
                     bidPriceShort            |-> Placed(12, 2),
                     bidQuantityShort         |-> Placed(14, 2),
                     bidCustomerQuantityShort |-> Placed(16, 2),
                     askPriceShort            |-> Placed(18, 2),
                     askQuantityShort         |-> Placed(20, 2),
                     askCustomerQuantityShort |-> Placed(22, 2) ],
         sent  |-> Placed(1, 23) ] >>

(* Two Side Update Expanded Short Message writes every byte where the model places it, and reads it from there *)
LayoutTwoSideUpdateExpandedShortMessage ==
    \A at \in DOMAIN LaidTwoSideUpdateExpandedShortMessage :
        LET laid == LaidTwoSideUpdateExpandedShortMessage[at]
            read == DecodeTwoSideUpdateExpandedShortMessage(laid.sent)
        IN  /\ EncodeTwoSideUpdateExpandedShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Two Side Update Expanded Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTwoSideUpdateExpandedLongMessage ==
    << [ value |-> [ timeOffset              |-> Placed(1, 4),
                     complexInstrumentId     |-> Placed(5, 6),
                     bitFields               |-> Placed(11, 1),
                     bidPriceLong            |-> Placed(12, 8),
                     bidQuantityLong         |-> Placed(20, 4),
                     bidCustomerQuantityLong |-> Placed(24, 4),
                     askPriceLong            |-> Placed(28, 8),
                     askQuantityLong         |-> Placed(36, 4),
                     askCustomerQuantityLong |-> Placed(40, 4) ],
         sent  |-> Placed(1, 43) ] >>

(* Two Side Update Expanded Long Message writes every byte where the model places it, and reads it from there *)
LayoutTwoSideUpdateExpandedLongMessage ==
    \A at \in DOMAIN LaidTwoSideUpdateExpandedLongMessage :
        LET laid == LaidTwoSideUpdateExpandedLongMessage[at]
            read == DecodeTwoSideUpdateExpandedLongMessage(laid.sent)
        IN  /\ EncodeTwoSideUpdateExpandedLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Top Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTopTradeMessage ==
    << [ value |-> [ timeOffset          |-> Placed(1, 4),
                     complexInstrumentId |-> Placed(5, 6),
                     quantityLong        |-> Placed(11, 4),
                     priceLong           |-> Placed(15, 8),
                     executionId         |-> Placed(23, 8),
                     totalVolume         |-> Placed(31, 4),
                     tradeCondition      |-> Placed(35, 1) ],
         sent  |-> Placed(1, 35) ] >>

(* Top Trade Message writes every byte where the model places it, and reads it from there *)
LayoutTopTradeMessage ==
    \A at \in DOMAIN LaidTopTradeMessage :
        LET laid == LaidTopTradeMessage[at]
            read == DecodeTopTradeMessage(laid.sent)
        IN  /\ EncodeTopTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingStatusMessage ==
    << [ value |-> [ timeOffset          |-> Placed(1, 4),
                     complexInstrumentId |-> Placed(5, 6),
                     reserved2           |-> Placed(11, 2),
                     tradingStatus       |-> Placed(13, 1),
                     reserved1           |-> Placed(14, 1),
                     gthTradingStatus    |-> Placed(15, 1),
                     secondReserved1     |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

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
    << [ value |-> [ payload |-> [tag |-> LoginMessageCode, body |-> LaidLoginMessage[1].value] ],
         sent  |-> <<22, 1>> \o LaidLoginMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> LoginResponseMessageCode, body |-> LaidLoginResponseMessage[1].value] ],
         sent  |-> <<3, 2>> \o LaidLoginResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SpinImageAvailableMessageCode, body |-> LaidSpinImageAvailableMessage[1].value] ],
         sent  |-> <<6, 128>> \o LaidSpinImageAvailableMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SpinRequestMessageCode, body |-> LaidSpinRequestMessage[1].value] ],
         sent  |-> <<6, 129>> \o LaidSpinRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SpinResponseMessageCode, body |-> LaidSpinResponseMessage[1].value] ],
         sent  |-> <<11, 130>> \o LaidSpinResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SpinFinishedMessageCode, body |-> LaidSpinFinishedMessage[1].value] ],
         sent  |-> <<6, 131>> \o LaidSpinFinishedMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> InstrumentDefinitionRequestMessageCode, body |-> LaidInstrumentDefinitionRequestMessage[1].value] ],
         sent  |-> <<6, 132>> \o LaidInstrumentDefinitionRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> InstrumentDefinitionResponseMessageCode, body |-> LaidInstrumentDefinitionResponseMessage[1].value] ],
         sent  |-> <<11, 133>> \o LaidInstrumentDefinitionResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> InstrumentDefinitionFinishedMessageCode, body |-> [empty |-> 0]] ],
         sent  |-> <<2, 134>> ],
       [ value |-> [ payload |-> [tag |-> TimeReferenceMessageCode, body |-> LaidTimeReferenceMessage[1].value] ],
         sent  |-> <<18, 177>> \o LaidTimeReferenceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TimeMessageCode, body |-> LaidTimeMessage[1].value] ],
         sent  |-> <<10, 32>> \o LaidTimeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SymbolMappingMessageCode, body |-> LaidSymbolMappingMessage[1].value] ],
         sent  |-> <<38, 47>> \o LaidSymbolMappingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ComplexInstrumentDefinitionExpandedMessageCode, body |-> LaidComplexInstrumentDefinitionExpandedMessage[1].value] ],
         sent  |-> <<51, 154>> \o LaidComplexInstrumentDefinitionExpandedMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ExchangeDesignatedComplexInstrumentDefinitionMessageCode, body |-> LaidExchangeDesignatedComplexInstrumentDefinitionMessage[1].value] ],
         sent  |-> <<83, 159>> \o LaidExchangeDesignatedComplexInstrumentDefinitionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SingleSideUpdateExpandedShortMessageCode, body |-> LaidSingleSideUpdateExpandedShortMessage[1].value] ],
         sent  |-> <<20, 212>> \o LaidSingleSideUpdateExpandedShortMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SingleSideUpdateExpandedLongMessageCode, body |-> LaidSingleSideUpdateExpandedLongMessage[1].value] ],
         sent  |-> <<30, 213>> \o LaidSingleSideUpdateExpandedLongMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TwoSideUpdateExpandedShortMessageCode, body |-> LaidTwoSideUpdateExpandedShortMessage[1].value] ],
         sent  |-> <<25, 214>> \o LaidTwoSideUpdateExpandedShortMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TwoSideUpdateExpandedLongMessageCode, body |-> LaidTwoSideUpdateExpandedLongMessage[1].value] ],
         sent  |-> <<45, 215>> \o LaidTwoSideUpdateExpandedLongMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TopTradeMessageCode, body |-> LaidTopTradeMessage[1].value] ],
         sent  |-> <<37, 184>> \o LaidTopTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradingStatusMessageCode, body |-> LaidTradingStatusMessage[1].value] ],
         sent  |-> <<18, 49>> \o LaidTradingStatusMessage[1].sent ] >>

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
    << [ value |-> [ length   |-> Placed(1, 2),
                     unit     |-> Placed(4, 1),
                     sequence |-> Placed(5, 4),
                     message  |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o Placed(4, 5) \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

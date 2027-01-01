-------------------- MODULE SseEquities_Standard_v19_5 ---------------------
(***************************************************************************)
(* Japan Exchange Group Standard v19.5                                     *)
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
(* Note: a Issue Classification Large Classification of any value but      *)
(* 12337 or 12338 or 8224 reads Other Issue Code.                          *)
(*                                                                         *)
(* Note: Tag Information is of no one width: each is read by its own       *)
(* fields, and since every reading of it takes at least 11 bytes off the   *)
(* reader the run ends where the data does.                                *)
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
(* Message Serial No: 11 bytes                                             *)
(***************************************************************************)

MessageSerialNo ==
    [ multicastGroupNumber : Sample(3),
      sequenceNumber       : Sample(8) ]

EncodeMessageSerialNo(message) ==
    message.multicastGroupNumber
        \o message.sequenceNumber

DecodeMessageSerialNo(bytes) ==
    LET multicastGroupNumber == ReadBytes(bytes, 3) IN IF ~multicastGroupNumber.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(multicastGroupNumber.rest, 8) IN IF ~sequenceNumber.ok THEN Fail ELSE
    Ok([ multicastGroupNumber |-> multicastGroupNumber.value,
         sequenceNumber       |-> sequenceNumber.value ], sequenceNumber.rest)

ZeroMessageSerialNo ==
    [ multicastGroupNumber |-> [i \in 1 .. 3 |-> 0],
      sequenceNumber       |-> [i \in 1 .. 8 |-> 0] ]

(* Message Serial No at zero, then each field in turn at the values it is checked at *)
CheckedMessageSerialNo ==
    { ZeroMessageSerialNo }
        \cup { [ZeroMessageSerialNo EXCEPT !.multicastGroupNumber = one] : one \in Sample(3) }
        \cup { [ZeroMessageSerialNo EXCEPT !.sequenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Message Type: 3 bytes                                                   *)
(***************************************************************************)

MessageType ==
    [ messageTypeLargeClassification  : 0 .. 255,
      messageTypeMediumClassification : Sample(2) ]

EncodeMessageType(message) ==
    EncodeUIntBE(message.messageTypeLargeClassification, 1)
        \o message.messageTypeMediumClassification

DecodeMessageType(bytes) ==
    LET messageTypeLargeClassification == ReadUIntBE(bytes, 1) IN IF ~messageTypeLargeClassification.ok THEN Fail ELSE
    LET messageTypeMediumClassification == ReadBytes(messageTypeLargeClassification.rest, 2) IN IF ~messageTypeMediumClassification.ok THEN Fail ELSE
    Ok([ messageTypeLargeClassification  |-> messageTypeLargeClassification.value,
         messageTypeMediumClassification |-> messageTypeMediumClassification.value ], messageTypeMediumClassification.rest)

ZeroMessageType ==
    [ messageTypeLargeClassification  |-> 0,
      messageTypeMediumClassification |-> [i \in 1 .. 2 |-> 0] ]

(* Message Type at zero, then each field in turn at the values it is checked at *)
CheckedMessageType ==
    { ZeroMessageType }
        \cup { [ZeroMessageType EXCEPT !.messageTypeLargeClassification = one] : one \in {0, 1, 255} }
        \cup { [ZeroMessageType EXCEPT !.messageTypeMediumClassification = one] : one \in Sample(2) }

(***************************************************************************)
(* Stock Issue Code: 12 bytes                                              *)
(***************************************************************************)

StockIssueCode ==
    [ stockSpace          : Sample(7),
      stockProperNameCode : Sample(4),
      stockReservedCode   : Sample(1) ]

EncodeStockIssueCode(message) ==
    message.stockSpace
        \o message.stockProperNameCode
        \o message.stockReservedCode

DecodeStockIssueCode(bytes) ==
    LET stockSpace == ReadBytes(bytes, 7) IN IF ~stockSpace.ok THEN Fail ELSE
    LET stockProperNameCode == ReadBytes(stockSpace.rest, 4) IN IF ~stockProperNameCode.ok THEN Fail ELSE
    LET stockReservedCode == ReadBytes(stockProperNameCode.rest, 1) IN IF ~stockReservedCode.ok THEN Fail ELSE
    Ok([ stockSpace          |-> stockSpace.value,
         stockProperNameCode |-> stockProperNameCode.value,
         stockReservedCode   |-> stockReservedCode.value ], stockReservedCode.rest)

ZeroStockIssueCode ==
    [ stockSpace          |-> [i \in 1 .. 7 |-> 0],
      stockProperNameCode |-> [i \in 1 .. 4 |-> 0],
      stockReservedCode   |-> [i \in 1 .. 1 |-> 0] ]

(* Stock Issue Code at zero, then each field in turn at the values it is checked at *)
CheckedStockIssueCode ==
    { ZeroStockIssueCode }
        \cup { [ZeroStockIssueCode EXCEPT !.stockSpace = one] : one \in Sample(7) }
        \cup { [ZeroStockIssueCode EXCEPT !.stockProperNameCode = one] : one \in Sample(4) }
        \cup { [ZeroStockIssueCode EXCEPT !.stockReservedCode = one] : one \in Sample(1) }

(***************************************************************************)
(* CB Issue Code: 12 bytes                                                 *)
(***************************************************************************)

CbIssueCode ==
    [ cbSpace          : Sample(3),
      cbReservedCode   : Sample(1),
      timeSymbol       : Sample(4),
      cbProperNameCode : Sample(4) ]

EncodeCbIssueCode(message) ==
    message.cbSpace
        \o message.cbReservedCode
        \o message.timeSymbol
        \o message.cbProperNameCode

DecodeCbIssueCode(bytes) ==
    LET cbSpace == ReadBytes(bytes, 3) IN IF ~cbSpace.ok THEN Fail ELSE
    LET cbReservedCode == ReadBytes(cbSpace.rest, 1) IN IF ~cbReservedCode.ok THEN Fail ELSE
    LET timeSymbol == ReadBytes(cbReservedCode.rest, 4) IN IF ~timeSymbol.ok THEN Fail ELSE
    LET cbProperNameCode == ReadBytes(timeSymbol.rest, 4) IN IF ~cbProperNameCode.ok THEN Fail ELSE
    Ok([ cbSpace          |-> cbSpace.value,
         cbReservedCode   |-> cbReservedCode.value,
         timeSymbol       |-> timeSymbol.value,
         cbProperNameCode |-> cbProperNameCode.value ], cbProperNameCode.rest)

ZeroCbIssueCode ==
    [ cbSpace          |-> [i \in 1 .. 3 |-> 0],
      cbReservedCode   |-> [i \in 1 .. 1 |-> 0],
      timeSymbol       |-> [i \in 1 .. 4 |-> 0],
      cbProperNameCode |-> [i \in 1 .. 4 |-> 0] ]

(* CB Issue Code at zero, then each field in turn at the values it is checked at *)
CheckedCbIssueCode ==
    { ZeroCbIssueCode }
        \cup { [ZeroCbIssueCode EXCEPT !.cbSpace = one] : one \in Sample(3) }
        \cup { [ZeroCbIssueCode EXCEPT !.cbReservedCode = one] : one \in Sample(1) }
        \cup { [ZeroCbIssueCode EXCEPT !.timeSymbol = one] : one \in Sample(4) }
        \cup { [ZeroCbIssueCode EXCEPT !.cbProperNameCode = one] : one \in Sample(4) }

(***************************************************************************)
(* Blank Issue Code: 12 bytes                                              *)
(***************************************************************************)

BlankIssueCode ==
    [ blankIssueCode : Sample(12) ]

EncodeBlankIssueCode(message) ==
    message.blankIssueCode

DecodeBlankIssueCode(bytes) ==
    LET blankIssueCode == ReadBytes(bytes, 12) IN IF ~blankIssueCode.ok THEN Fail ELSE
    Ok([ blankIssueCode |-> blankIssueCode.value ], blankIssueCode.rest)

ZeroBlankIssueCode ==
    [ blankIssueCode |-> [i \in 1 .. 12 |-> 0] ]

(* Blank Issue Code at zero, then each field in turn at the values it is checked at *)
CheckedBlankIssueCode ==
    { ZeroBlankIssueCode }
        \cup { [ZeroBlankIssueCode EXCEPT !.blankIssueCode = one] : one \in Sample(12) }

(***************************************************************************)
(* Other Issue Code: 12 bytes                                              *)
(***************************************************************************)

OtherIssueCode ==
    [ otherIssueCode : Sample(12) ]

EncodeOtherIssueCode(message) ==
    message.otherIssueCode

DecodeOtherIssueCode(bytes) ==
    LET otherIssueCode == ReadBytes(bytes, 12) IN IF ~otherIssueCode.ok THEN Fail ELSE
    Ok([ otherIssueCode |-> otherIssueCode.value ], otherIssueCode.rest)

ZeroOtherIssueCode ==
    [ otherIssueCode |-> [i \in 1 .. 12 |-> 0] ]

(* Other Issue Code at zero, then each field in turn at the values it is checked at *)
CheckedOtherIssueCode ==
    { ZeroOtherIssueCode }
        \cup { [ZeroOtherIssueCode EXCEPT !.otherIssueCode = one] : one \in Sample(12) }

(***************************************************************************)
(* Issue Code, selected by Issue Classification Large Classification       *)
(***************************************************************************)

StockIssueCodeCode == 12337  \* "01"
CbIssueCodeCode == 12338  \* "02"
BlankIssueCodeCode == 8224  \* "  "
OtherIssueCodeCode == 0  \* stands for every value no other case names

IssueCode ==
    [ tag : {StockIssueCodeCode}, body : StockIssueCode ]
        \cup [ tag : {CbIssueCodeCode}, body : CbIssueCode ]
        \cup [ tag : {BlankIssueCodeCode}, body : BlankIssueCode ]
        \cup [ tag : (0 .. 255) \ {StockIssueCodeCode, CbIssueCodeCode, BlankIssueCodeCode}, body : OtherIssueCode ]

EncodeIssueCode(message) ==
    CASE message.tag = StockIssueCodeCode -> EncodeStockIssueCode(message.body)
      [] message.tag = CbIssueCodeCode -> EncodeCbIssueCode(message.body)
      [] message.tag = BlankIssueCodeCode -> EncodeBlankIssueCode(message.body)
      [] OTHER -> EncodeOtherIssueCode(message.body)

DecodeIssueCode(tag, bytes) ==
    LET read ==
            CASE tag = StockIssueCodeCode -> DecodeStockIssueCode(bytes)
              [] tag = CbIssueCodeCode -> DecodeCbIssueCode(bytes)
              [] tag = BlankIssueCodeCode -> DecodeBlankIssueCode(bytes)
              [] OTHER -> DecodeOtherIssueCode(bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroIssueCode == [tag |-> StockIssueCodeCode, body |-> ZeroStockIssueCode]

(* Each Issue Code in turn, at the values the message it names is checked at *)
CheckedIssueCode ==
    { [tag |-> StockIssueCodeCode, body |-> one] : one \in CheckedStockIssueCode }
        \cup { [tag |-> CbIssueCodeCode, body |-> one] : one \in CheckedCbIssueCode }
        \cup { [tag |-> BlankIssueCodeCode, body |-> one] : one \in CheckedBlankIssueCode }
        \cup [ tag : {0, 1, 255} \ {StockIssueCodeCode, CbIssueCodeCode, BlankIssueCodeCode}, body : CheckedOtherIssueCode ]

(***************************************************************************)
(* Service Header                                                          *)
(***************************************************************************)

ServiceHeader ==
    [ messageLength                           : Sample(6),
      messageSerialNo                         : MessageSerialNo,
      messageType                             : MessageType,
      exchangeCode                            : Sample(1),
      sessionDistinction                      : Sample(2),
      issueClassificationMediumClassification : Sample(2),
      issueCode                               : IssueCode ]

EncodeServiceHeader(message) ==
    message.messageLength
        \o EncodeMessageSerialNo(message.messageSerialNo)
        \o EncodeMessageType(message.messageType)
        \o message.exchangeCode
        \o message.sessionDistinction
        \o EncodeUIntBE(message.issueCode.tag, 2)
        \o message.issueClassificationMediumClassification
        \o EncodeIssueCode(message.issueCode)

DecodeServiceHeader(bytes) ==
    LET messageLength == ReadBytes(bytes, 6) IN IF ~messageLength.ok THEN Fail ELSE
    LET messageSerialNo == DecodeMessageSerialNo(messageLength.rest) IN IF ~messageSerialNo.ok THEN Fail ELSE
    LET messageType == DecodeMessageType(messageSerialNo.rest) IN IF ~messageType.ok THEN Fail ELSE
    LET exchangeCode == ReadBytes(messageType.rest, 1) IN IF ~exchangeCode.ok THEN Fail ELSE
    LET sessionDistinction == ReadBytes(exchangeCode.rest, 2) IN IF ~sessionDistinction.ok THEN Fail ELSE
    LET issueClassificationLargeClassification == ReadUIntBE(sessionDistinction.rest, 2) IN IF ~issueClassificationLargeClassification.ok THEN Fail ELSE
    LET issueClassificationMediumClassification == ReadBytes(issueClassificationLargeClassification.rest, 2) IN IF ~issueClassificationMediumClassification.ok THEN Fail ELSE
    LET issueCode == DecodeIssueCode(issueClassificationLargeClassification.value, issueClassificationMediumClassification.rest) IN IF ~issueCode.ok THEN Fail ELSE
    Ok([ messageLength                           |-> messageLength.value,
         messageSerialNo                         |-> messageSerialNo.value,
         messageType                             |-> messageType.value,
         exchangeCode                            |-> exchangeCode.value,
         sessionDistinction                      |-> sessionDistinction.value,
         issueClassificationMediumClassification |-> issueClassificationMediumClassification.value,
         issueCode                               |-> issueCode.value ], issueCode.rest)

ZeroServiceHeader ==
    [ messageLength                           |-> [i \in 1 .. 6 |-> 0],
      messageSerialNo                         |-> ZeroMessageSerialNo,
      messageType                             |-> ZeroMessageType,
      exchangeCode                            |-> [i \in 1 .. 1 |-> 0],
      sessionDistinction                      |-> [i \in 1 .. 2 |-> 0],
      issueClassificationMediumClassification |-> [i \in 1 .. 2 |-> 0],
      issueCode                               |-> ZeroIssueCode ]

(* Service Header at zero, then each field in turn at the values it is checked at *)
CheckedServiceHeader ==
    { ZeroServiceHeader }
        \cup { [ZeroServiceHeader EXCEPT !.messageLength = one] : one \in Sample(6) }
        \cup { [ZeroServiceHeader EXCEPT !.messageSerialNo = one] : one \in CheckedMessageSerialNo }
        \cup { [ZeroServiceHeader EXCEPT !.messageType = one] : one \in CheckedMessageType }
        \cup { [ZeroServiceHeader EXCEPT !.exchangeCode = one] : one \in Sample(1) }
        \cup { [ZeroServiceHeader EXCEPT !.sessionDistinction = one] : one \in Sample(2) }
        \cup { [ZeroServiceHeader EXCEPT !.issueClassificationMediumClassification = one] : one \in Sample(2) }
        \cup { [ZeroServiceHeader EXCEPT !.issueCode = one] : one \in CheckedIssueCode }

(***************************************************************************)
(* Update No Message: 8 bytes                                              *)
(***************************************************************************)

UpdateNoMessage ==
    [ updateNo : Sample(8) ]

EncodeUpdateNoMessage(message) ==
    message.updateNo

DecodeUpdateNoMessage(bytes) ==
    LET updateNo == ReadBytes(bytes, 8) IN IF ~updateNo.ok THEN Fail ELSE
    Ok([ updateNo |-> updateNo.value ], updateNo.rest)

ZeroUpdateNoMessage ==
    [ updateNo |-> [i \in 1 .. 8 |-> 0] ]

(* Update No Message at zero, then each field in turn at the values it is checked at *)
CheckedUpdateNoMessage ==
    { ZeroUpdateNoMessage }
        \cup { [ZeroUpdateNoMessage EXCEPT !.updateNo = one] : one \in Sample(8) }

(***************************************************************************)
(* Status Information: 5 bytes                                             *)
(***************************************************************************)

StatusInformation ==
    [ issueStatus                : Sample(2),
      statusFlag                 : Sample(2),
      shortSellingRegulationFlag : Sample(1) ]

EncodeStatusInformation(message) ==
    message.issueStatus
        \o message.statusFlag
        \o message.shortSellingRegulationFlag

DecodeStatusInformation(bytes) ==
    LET issueStatus == ReadBytes(bytes, 2) IN IF ~issueStatus.ok THEN Fail ELSE
    LET statusFlag == ReadBytes(issueStatus.rest, 2) IN IF ~statusFlag.ok THEN Fail ELSE
    LET shortSellingRegulationFlag == ReadBytes(statusFlag.rest, 1) IN IF ~shortSellingRegulationFlag.ok THEN Fail ELSE
    Ok([ issueStatus                |-> issueStatus.value,
         statusFlag                 |-> statusFlag.value,
         shortSellingRegulationFlag |-> shortSellingRegulationFlag.value ], shortSellingRegulationFlag.rest)

ZeroStatusInformation ==
    [ issueStatus                |-> [i \in 1 .. 2 |-> 0],
      statusFlag                 |-> [i \in 1 .. 2 |-> 0],
      shortSellingRegulationFlag |-> [i \in 1 .. 1 |-> 0] ]

(* Status Information at zero, then each field in turn at the values it is checked at *)
CheckedStatusInformation ==
    { ZeroStatusInformation }
        \cup { [ZeroStatusInformation EXCEPT !.issueStatus = one] : one \in Sample(2) }
        \cup { [ZeroStatusInformation EXCEPT !.statusFlag = one] : one \in Sample(2) }
        \cup { [ZeroStatusInformation EXCEPT !.shortSellingRegulationFlag = one] : one \in Sample(1) }

(***************************************************************************)
(* Status Information Message: 24 bytes                                    *)
(***************************************************************************)

StatusInformationMessage ==
    [ reserved2         : Sample(2),
      changeFlag        : Sample(1),
      statusInformation : StatusInformation,
      preciseTime       : Sample(12),
      reserved4         : Sample(4) ]

EncodeStatusInformationMessage(message) ==
    message.reserved2
        \o message.changeFlag
        \o EncodeStatusInformation(message.statusInformation)
        \o message.preciseTime
        \o message.reserved4

DecodeStatusInformationMessage(bytes) ==
    LET reserved2 == ReadBytes(bytes, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET changeFlag == ReadBytes(reserved2.rest, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET statusInformation == DecodeStatusInformation(changeFlag.rest) IN IF ~statusInformation.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(statusInformation.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET reserved4 == ReadBytes(preciseTime.rest, 4) IN IF ~reserved4.ok THEN Fail ELSE
    Ok([ reserved2         |-> reserved2.value,
         changeFlag        |-> changeFlag.value,
         statusInformation |-> statusInformation.value,
         preciseTime       |-> preciseTime.value,
         reserved4         |-> reserved4.value ], reserved4.rest)

ZeroStatusInformationMessage ==
    [ reserved2         |-> [i \in 1 .. 2 |-> 0],
      changeFlag        |-> [i \in 1 .. 1 |-> 0],
      statusInformation |-> ZeroStatusInformation,
      preciseTime       |-> [i \in 1 .. 12 |-> 0],
      reserved4         |-> [i \in 1 .. 4 |-> 0] ]

(* Status Information Message at zero, then each field in turn at the values it is checked at *)
CheckedStatusInformationMessage ==
    { ZeroStatusInformationMessage }
        \cup { [ZeroStatusInformationMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroStatusInformationMessage EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroStatusInformationMessage EXCEPT !.statusInformation = one] : one \in CheckedStatusInformation }
        \cup { [ZeroStatusInformationMessage EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroStatusInformationMessage EXCEPT !.reserved4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice ==
    { ZeroPrice }
        \cup { [ZeroPrice EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Open: 23 bytes                                                          *)
(***************************************************************************)

Open ==
    [ price      : Price,
      time       : Sample(6),
      changeFlag : Sample(1) ]

EncodeOpen(message) ==
    EncodePrice(message.price)
        \o message.time
        \o message.changeFlag

DecodeOpen(bytes) ==
    LET price == DecodePrice(bytes) IN IF ~price.ok THEN Fail ELSE
    LET time == ReadBytes(price.rest, 6) IN IF ~time.ok THEN Fail ELSE
    LET changeFlag == ReadBytes(time.rest, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    Ok([ price      |-> price.value,
         time       |-> time.value,
         changeFlag |-> changeFlag.value ], changeFlag.rest)

ZeroOpen ==
    [ price      |-> ZeroPrice,
      time       |-> [i \in 1 .. 6 |-> 0],
      changeFlag |-> [i \in 1 .. 1 |-> 0] ]

(* Open at zero, then each field in turn at the values it is checked at *)
CheckedOpen ==
    { ZeroOpen }
        \cup { [ZeroOpen EXCEPT !.price = one] : one \in CheckedPrice }
        \cup { [ZeroOpen EXCEPT !.time = one] : one \in Sample(6) }
        \cup { [ZeroOpen EXCEPT !.changeFlag = one] : one \in Sample(1) }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price2 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice2(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice2(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice2 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice2 ==
    { ZeroPrice2 }
        \cup { [ZeroPrice2 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice2 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice2 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* High: 24 bytes                                                          *)
(***************************************************************************)

High ==
    [ limitUpFlag : Sample(1),
      price       : Price2,
      time        : Sample(6),
      changeFlag  : Sample(1) ]

EncodeHigh(message) ==
    message.limitUpFlag
        \o EncodePrice2(message.price)
        \o message.time
        \o message.changeFlag

DecodeHigh(bytes) ==
    LET limitUpFlag == ReadBytes(bytes, 1) IN IF ~limitUpFlag.ok THEN Fail ELSE
    LET price == DecodePrice2(limitUpFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET time == ReadBytes(price.rest, 6) IN IF ~time.ok THEN Fail ELSE
    LET changeFlag == ReadBytes(time.rest, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    Ok([ limitUpFlag |-> limitUpFlag.value,
         price       |-> price.value,
         time        |-> time.value,
         changeFlag  |-> changeFlag.value ], changeFlag.rest)

ZeroHigh ==
    [ limitUpFlag |-> [i \in 1 .. 1 |-> 0],
      price       |-> ZeroPrice2,
      time        |-> [i \in 1 .. 6 |-> 0],
      changeFlag  |-> [i \in 1 .. 1 |-> 0] ]

(* High at zero, then each field in turn at the values it is checked at *)
CheckedHigh ==
    { ZeroHigh }
        \cup { [ZeroHigh EXCEPT !.limitUpFlag = one] : one \in Sample(1) }
        \cup { [ZeroHigh EXCEPT !.price = one] : one \in CheckedPrice2 }
        \cup { [ZeroHigh EXCEPT !.time = one] : one \in Sample(6) }
        \cup { [ZeroHigh EXCEPT !.changeFlag = one] : one \in Sample(1) }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price3 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice3(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice3(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice3 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice3 ==
    { ZeroPrice3 }
        \cup { [ZeroPrice3 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice3 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice3 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Low: 24 bytes                                                           *)
(***************************************************************************)

Low ==
    [ limitDownFlag : Sample(1),
      price         : Price3,
      time          : Sample(6),
      changeFlag    : Sample(1) ]

EncodeLow(message) ==
    message.limitDownFlag
        \o EncodePrice3(message.price)
        \o message.time
        \o message.changeFlag

DecodeLow(bytes) ==
    LET limitDownFlag == ReadBytes(bytes, 1) IN IF ~limitDownFlag.ok THEN Fail ELSE
    LET price == DecodePrice3(limitDownFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET time == ReadBytes(price.rest, 6) IN IF ~time.ok THEN Fail ELSE
    LET changeFlag == ReadBytes(time.rest, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    Ok([ limitDownFlag |-> limitDownFlag.value,
         price         |-> price.value,
         time          |-> time.value,
         changeFlag    |-> changeFlag.value ], changeFlag.rest)

ZeroLow ==
    [ limitDownFlag |-> [i \in 1 .. 1 |-> 0],
      price         |-> ZeroPrice3,
      time          |-> [i \in 1 .. 6 |-> 0],
      changeFlag    |-> [i \in 1 .. 1 |-> 0] ]

(* Low at zero, then each field in turn at the values it is checked at *)
CheckedLow ==
    { ZeroLow }
        \cup { [ZeroLow EXCEPT !.limitDownFlag = one] : one \in Sample(1) }
        \cup { [ZeroLow EXCEPT !.price = one] : one \in CheckedPrice3 }
        \cup { [ZeroLow EXCEPT !.time = one] : one \in Sample(6) }
        \cup { [ZeroLow EXCEPT !.changeFlag = one] : one \in Sample(1) }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price4 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice4(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice4(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice4 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice4 ==
    { ZeroPrice4 }
        \cup { [ZeroPrice4 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice4 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice4 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Current: 32 bytes                                                       *)
(***************************************************************************)

Current ==
    [ price                 : Price4,
      preciseTime           : Sample(12),
      currentChangeFlag     : Sample(1),
      stqReferencePointFlag : Sample(1),
      reserved1             : Sample(1),
      closingPriceInputFlag : Sample(1) ]

EncodeCurrent(message) ==
    EncodePrice4(message.price)
        \o message.preciseTime
        \o message.currentChangeFlag
        \o message.stqReferencePointFlag
        \o message.reserved1
        \o message.closingPriceInputFlag

DecodeCurrent(bytes) ==
    LET price == DecodePrice4(bytes) IN IF ~price.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(price.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET currentChangeFlag == ReadBytes(preciseTime.rest, 1) IN IF ~currentChangeFlag.ok THEN Fail ELSE
    LET stqReferencePointFlag == ReadBytes(currentChangeFlag.rest, 1) IN IF ~stqReferencePointFlag.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(stqReferencePointFlag.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET closingPriceInputFlag == ReadBytes(reserved1.rest, 1) IN IF ~closingPriceInputFlag.ok THEN Fail ELSE
    Ok([ price                 |-> price.value,
         preciseTime           |-> preciseTime.value,
         currentChangeFlag     |-> currentChangeFlag.value,
         stqReferencePointFlag |-> stqReferencePointFlag.value,
         reserved1             |-> reserved1.value,
         closingPriceInputFlag |-> closingPriceInputFlag.value ], closingPriceInputFlag.rest)

ZeroCurrent ==
    [ price                 |-> ZeroPrice4,
      preciseTime           |-> [i \in 1 .. 12 |-> 0],
      currentChangeFlag     |-> [i \in 1 .. 1 |-> 0],
      stqReferencePointFlag |-> [i \in 1 .. 1 |-> 0],
      reserved1             |-> [i \in 1 .. 1 |-> 0],
      closingPriceInputFlag |-> [i \in 1 .. 1 |-> 0] ]

(* Current at zero, then each field in turn at the values it is checked at *)
CheckedCurrent ==
    { ZeroCurrent }
        \cup { [ZeroCurrent EXCEPT !.price = one] : one \in CheckedPrice4 }
        \cup { [ZeroCurrent EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroCurrent EXCEPT !.currentChangeFlag = one] : one \in Sample(1) }
        \cup { [ZeroCurrent EXCEPT !.stqReferencePointFlag = one] : one \in Sample(1) }
        \cup { [ZeroCurrent EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroCurrent EXCEPT !.closingPriceInputFlag = one] : one \in Sample(1) }

(***************************************************************************)
(* Open High Low And Current Price Message: 105 bytes                      *)
(***************************************************************************)

OpenHighLowAndCurrentPriceMessage ==
    [ reserved2 : Sample(2),
      open      : Open,
      high      : High,
      low       : Low,
      current   : Current ]

EncodeOpenHighLowAndCurrentPriceMessage(message) ==
    message.reserved2
        \o EncodeOpen(message.open)
        \o EncodeHigh(message.high)
        \o EncodeLow(message.low)
        \o EncodeCurrent(message.current)

DecodeOpenHighLowAndCurrentPriceMessage(bytes) ==
    LET reserved2 == ReadBytes(bytes, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET open == DecodeOpen(reserved2.rest) IN IF ~open.ok THEN Fail ELSE
    LET high == DecodeHigh(open.rest) IN IF ~high.ok THEN Fail ELSE
    LET low == DecodeLow(high.rest) IN IF ~low.ok THEN Fail ELSE
    LET current == DecodeCurrent(low.rest) IN IF ~current.ok THEN Fail ELSE
    Ok([ reserved2 |-> reserved2.value,
         open      |-> open.value,
         high      |-> high.value,
         low       |-> low.value,
         current   |-> current.value ], current.rest)

ZeroOpenHighLowAndCurrentPriceMessage ==
    [ reserved2 |-> [i \in 1 .. 2 |-> 0],
      open      |-> ZeroOpen,
      high      |-> ZeroHigh,
      low       |-> ZeroLow,
      current   |-> ZeroCurrent ]

(* Open High Low And Current Price Message at zero, then each field in turn at the values it is checked at *)
CheckedOpenHighLowAndCurrentPriceMessage ==
    { ZeroOpenHighLowAndCurrentPriceMessage }
        \cup { [ZeroOpenHighLowAndCurrentPriceMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroOpenHighLowAndCurrentPriceMessage EXCEPT !.open = one] : one \in CheckedOpen }
        \cup { [ZeroOpenHighLowAndCurrentPriceMessage EXCEPT !.high = one] : one \in CheckedHigh }
        \cup { [ZeroOpenHighLowAndCurrentPriceMessage EXCEPT !.low = one] : one \in CheckedLow }
        \cup { [ZeroOpenHighLowAndCurrentPriceMessage EXCEPT !.current = one] : one \in CheckedCurrent }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price5 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice5(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice5(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice5 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice5 ==
    { ZeroPrice5 }
        \cup { [ZeroPrice5 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice5 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice5 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity ==
    { ZeroQuoteQuantity }
        \cup { [ZeroQuoteQuantity EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Ask Quote: 46 bytes                                                     *)
(***************************************************************************)

AskQuote ==
    [ changeFlag    : Sample(1),
      price         : Price5,
      preciseTime   : Sample(12),
      quoteFlag     : Sample(1),
      quoteQuantity : QuoteQuantity ]

EncodeAskQuote(message) ==
    message.changeFlag
        \o EncodePrice5(message.price)
        \o message.preciseTime
        \o message.quoteFlag
        \o EncodeQuoteQuantity(message.quoteQuantity)

DecodeAskQuote(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET price == DecodePrice5(changeFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(price.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteFlag == ReadBytes(preciseTime.rest, 1) IN IF ~quoteFlag.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity(quoteFlag.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         price         |-> price.value,
         preciseTime   |-> preciseTime.value,
         quoteFlag     |-> quoteFlag.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroAskQuote ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      price         |-> ZeroPrice5,
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteFlag     |-> [i \in 1 .. 1 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity ]

(* Ask Quote at zero, then each field in turn at the values it is checked at *)
CheckedAskQuote ==
    { ZeroAskQuote }
        \cup { [ZeroAskQuote EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroAskQuote EXCEPT !.price = one] : one \in CheckedPrice5 }
        \cup { [ZeroAskQuote EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroAskQuote EXCEPT !.quoteFlag = one] : one \in Sample(1) }
        \cup { [ZeroAskQuote EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price6 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice6(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice6(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice6 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice6 ==
    { ZeroPrice6 }
        \cup { [ZeroPrice6 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice6 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice6 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity2 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity2(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity2(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity2 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity2 ==
    { ZeroQuoteQuantity2 }
        \cup { [ZeroQuoteQuantity2 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity2 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity2 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Bid Quote: 46 bytes                                                     *)
(***************************************************************************)

BidQuote ==
    [ changeFlag    : Sample(1),
      price         : Price6,
      preciseTime   : Sample(12),
      quoteFlag     : Sample(1),
      quoteQuantity : QuoteQuantity2 ]

EncodeBidQuote(message) ==
    message.changeFlag
        \o EncodePrice6(message.price)
        \o message.preciseTime
        \o message.quoteFlag
        \o EncodeQuoteQuantity2(message.quoteQuantity)

DecodeBidQuote(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET price == DecodePrice6(changeFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(price.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteFlag == ReadBytes(preciseTime.rest, 1) IN IF ~quoteFlag.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity2(quoteFlag.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         price         |-> price.value,
         preciseTime   |-> preciseTime.value,
         quoteFlag     |-> quoteFlag.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroBidQuote ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      price         |-> ZeroPrice6,
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteFlag     |-> [i \in 1 .. 1 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity2 ]

(* Bid Quote at zero, then each field in turn at the values it is checked at *)
CheckedBidQuote ==
    { ZeroBidQuote }
        \cup { [ZeroBidQuote EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroBidQuote EXCEPT !.price = one] : one \in CheckedPrice6 }
        \cup { [ZeroBidQuote EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroBidQuote EXCEPT !.quoteFlag = one] : one \in Sample(1) }
        \cup { [ZeroBidQuote EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity2 }

(***************************************************************************)
(* Quote 1 Message: 94 bytes                                               *)
(***************************************************************************)

Quote1Message ==
    [ reserved2 : Sample(2),
      askQuote  : AskQuote,
      bidQuote  : BidQuote ]

EncodeQuote1Message(message) ==
    message.reserved2
        \o EncodeAskQuote(message.askQuote)
        \o EncodeBidQuote(message.bidQuote)

DecodeQuote1Message(bytes) ==
    LET reserved2 == ReadBytes(bytes, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET askQuote == DecodeAskQuote(reserved2.rest) IN IF ~askQuote.ok THEN Fail ELSE
    LET bidQuote == DecodeBidQuote(askQuote.rest) IN IF ~bidQuote.ok THEN Fail ELSE
    Ok([ reserved2 |-> reserved2.value,
         askQuote  |-> askQuote.value,
         bidQuote  |-> bidQuote.value ], bidQuote.rest)

ZeroQuote1Message ==
    [ reserved2 |-> [i \in 1 .. 2 |-> 0],
      askQuote  |-> ZeroAskQuote,
      bidQuote  |-> ZeroBidQuote ]

(* Quote 1 Message at zero, then each field in turn at the values it is checked at *)
CheckedQuote1Message ==
    { ZeroQuote1Message }
        \cup { [ZeroQuote1Message EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroQuote1Message EXCEPT !.askQuote = one] : one \in CheckedAskQuote }
        \cup { [ZeroQuote1Message EXCEPT !.bidQuote = one] : one \in CheckedBidQuote }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price7 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice7(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice7(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice7 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice7 ==
    { ZeroPrice7 }
        \cup { [ZeroPrice7 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice7 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice7 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity3 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity3(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity3(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity3 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity3 ==
    { ZeroQuoteQuantity3 }
        \cup { [ZeroQuoteQuantity3 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity3 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity3 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Ask Quote: 46 bytes                                                     *)
(***************************************************************************)

AskQuote2 ==
    [ changeFlag    : Sample(1),
      price         : Price7,
      preciseTime   : Sample(12),
      quoteFlag     : Sample(1),
      quoteQuantity : QuoteQuantity3 ]

EncodeAskQuote2(message) ==
    message.changeFlag
        \o EncodePrice7(message.price)
        \o message.preciseTime
        \o message.quoteFlag
        \o EncodeQuoteQuantity3(message.quoteQuantity)

DecodeAskQuote2(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET price == DecodePrice7(changeFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(price.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteFlag == ReadBytes(preciseTime.rest, 1) IN IF ~quoteFlag.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity3(quoteFlag.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         price         |-> price.value,
         preciseTime   |-> preciseTime.value,
         quoteFlag     |-> quoteFlag.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroAskQuote2 ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      price         |-> ZeroPrice7,
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteFlag     |-> [i \in 1 .. 1 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity3 ]

(* Ask Quote at zero, then each field in turn at the values it is checked at *)
CheckedAskQuote2 ==
    { ZeroAskQuote2 }
        \cup { [ZeroAskQuote2 EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroAskQuote2 EXCEPT !.price = one] : one \in CheckedPrice7 }
        \cup { [ZeroAskQuote2 EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroAskQuote2 EXCEPT !.quoteFlag = one] : one \in Sample(1) }
        \cup { [ZeroAskQuote2 EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity3 }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price8 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice8(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice8(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice8 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice8 ==
    { ZeroPrice8 }
        \cup { [ZeroPrice8 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice8 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice8 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity4 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity4(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity4(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity4 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity4 ==
    { ZeroQuoteQuantity4 }
        \cup { [ZeroQuoteQuantity4 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity4 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity4 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Bid Quote: 46 bytes                                                     *)
(***************************************************************************)

BidQuote2 ==
    [ changeFlag    : Sample(1),
      price         : Price8,
      preciseTime   : Sample(12),
      quoteFlag     : Sample(1),
      quoteQuantity : QuoteQuantity4 ]

EncodeBidQuote2(message) ==
    message.changeFlag
        \o EncodePrice8(message.price)
        \o message.preciseTime
        \o message.quoteFlag
        \o EncodeQuoteQuantity4(message.quoteQuantity)

DecodeBidQuote2(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET price == DecodePrice8(changeFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(price.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteFlag == ReadBytes(preciseTime.rest, 1) IN IF ~quoteFlag.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity4(quoteFlag.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         price         |-> price.value,
         preciseTime   |-> preciseTime.value,
         quoteFlag     |-> quoteFlag.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroBidQuote2 ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      price         |-> ZeroPrice8,
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteFlag     |-> [i \in 1 .. 1 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity4 ]

(* Bid Quote at zero, then each field in turn at the values it is checked at *)
CheckedBidQuote2 ==
    { ZeroBidQuote2 }
        \cup { [ZeroBidQuote2 EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroBidQuote2 EXCEPT !.price = one] : one \in CheckedPrice8 }
        \cup { [ZeroBidQuote2 EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroBidQuote2 EXCEPT !.quoteFlag = one] : one \in Sample(1) }
        \cup { [ZeroBidQuote2 EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity4 }

(***************************************************************************)
(* Quote 2 Message: 94 bytes                                               *)
(***************************************************************************)

Quote2Message ==
    [ reserved2 : Sample(2),
      askQuote  : AskQuote2,
      bidQuote  : BidQuote2 ]

EncodeQuote2Message(message) ==
    message.reserved2
        \o EncodeAskQuote2(message.askQuote)
        \o EncodeBidQuote2(message.bidQuote)

DecodeQuote2Message(bytes) ==
    LET reserved2 == ReadBytes(bytes, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET askQuote == DecodeAskQuote2(reserved2.rest) IN IF ~askQuote.ok THEN Fail ELSE
    LET bidQuote == DecodeBidQuote2(askQuote.rest) IN IF ~bidQuote.ok THEN Fail ELSE
    Ok([ reserved2 |-> reserved2.value,
         askQuote  |-> askQuote.value,
         bidQuote  |-> bidQuote.value ], bidQuote.rest)

ZeroQuote2Message ==
    [ reserved2 |-> [i \in 1 .. 2 |-> 0],
      askQuote  |-> ZeroAskQuote2,
      bidQuote  |-> ZeroBidQuote2 ]

(* Quote 2 Message at zero, then each field in turn at the values it is checked at *)
CheckedQuote2Message ==
    { ZeroQuote2Message }
        \cup { [ZeroQuote2Message EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroQuote2Message EXCEPT !.askQuote = one] : one \in CheckedAskQuote2 }
        \cup { [ZeroQuote2Message EXCEPT !.bidQuote = one] : one \in CheckedBidQuote2 }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price9 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice9(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice9(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice9 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice9 ==
    { ZeroPrice9 }
        \cup { [ZeroPrice9 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice9 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice9 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity5 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity5(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity5(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity5 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity5 ==
    { ZeroQuoteQuantity5 }
        \cup { [ZeroQuoteQuantity5 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity5 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity5 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Ask Quote: 46 bytes                                                     *)
(***************************************************************************)

AskQuote3 ==
    [ changeFlag    : Sample(1),
      price         : Price9,
      preciseTime   : Sample(12),
      quoteFlag     : Sample(1),
      quoteQuantity : QuoteQuantity5 ]

EncodeAskQuote3(message) ==
    message.changeFlag
        \o EncodePrice9(message.price)
        \o message.preciseTime
        \o message.quoteFlag
        \o EncodeQuoteQuantity5(message.quoteQuantity)

DecodeAskQuote3(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET price == DecodePrice9(changeFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(price.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteFlag == ReadBytes(preciseTime.rest, 1) IN IF ~quoteFlag.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity5(quoteFlag.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         price         |-> price.value,
         preciseTime   |-> preciseTime.value,
         quoteFlag     |-> quoteFlag.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroAskQuote3 ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      price         |-> ZeroPrice9,
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteFlag     |-> [i \in 1 .. 1 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity5 ]

(* Ask Quote at zero, then each field in turn at the values it is checked at *)
CheckedAskQuote3 ==
    { ZeroAskQuote3 }
        \cup { [ZeroAskQuote3 EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroAskQuote3 EXCEPT !.price = one] : one \in CheckedPrice9 }
        \cup { [ZeroAskQuote3 EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroAskQuote3 EXCEPT !.quoteFlag = one] : one \in Sample(1) }
        \cup { [ZeroAskQuote3 EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity5 }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price10 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice10(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice10(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice10 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice10 ==
    { ZeroPrice10 }
        \cup { [ZeroPrice10 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice10 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice10 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity6 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity6(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity6(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity6 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity6 ==
    { ZeroQuoteQuantity6 }
        \cup { [ZeroQuoteQuantity6 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity6 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity6 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Bid Quote: 46 bytes                                                     *)
(***************************************************************************)

BidQuote3 ==
    [ changeFlag    : Sample(1),
      price         : Price10,
      preciseTime   : Sample(12),
      quoteFlag     : Sample(1),
      quoteQuantity : QuoteQuantity6 ]

EncodeBidQuote3(message) ==
    message.changeFlag
        \o EncodePrice10(message.price)
        \o message.preciseTime
        \o message.quoteFlag
        \o EncodeQuoteQuantity6(message.quoteQuantity)

DecodeBidQuote3(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET price == DecodePrice10(changeFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(price.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteFlag == ReadBytes(preciseTime.rest, 1) IN IF ~quoteFlag.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity6(quoteFlag.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         price         |-> price.value,
         preciseTime   |-> preciseTime.value,
         quoteFlag     |-> quoteFlag.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroBidQuote3 ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      price         |-> ZeroPrice10,
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteFlag     |-> [i \in 1 .. 1 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity6 ]

(* Bid Quote at zero, then each field in turn at the values it is checked at *)
CheckedBidQuote3 ==
    { ZeroBidQuote3 }
        \cup { [ZeroBidQuote3 EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroBidQuote3 EXCEPT !.price = one] : one \in CheckedPrice10 }
        \cup { [ZeroBidQuote3 EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroBidQuote3 EXCEPT !.quoteFlag = one] : one \in Sample(1) }
        \cup { [ZeroBidQuote3 EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity6 }

(***************************************************************************)
(* Quote 3 Message: 94 bytes                                               *)
(***************************************************************************)

Quote3Message ==
    [ reserved2 : Sample(2),
      askQuote  : AskQuote3,
      bidQuote  : BidQuote3 ]

EncodeQuote3Message(message) ==
    message.reserved2
        \o EncodeAskQuote3(message.askQuote)
        \o EncodeBidQuote3(message.bidQuote)

DecodeQuote3Message(bytes) ==
    LET reserved2 == ReadBytes(bytes, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET askQuote == DecodeAskQuote3(reserved2.rest) IN IF ~askQuote.ok THEN Fail ELSE
    LET bidQuote == DecodeBidQuote3(askQuote.rest) IN IF ~bidQuote.ok THEN Fail ELSE
    Ok([ reserved2 |-> reserved2.value,
         askQuote  |-> askQuote.value,
         bidQuote  |-> bidQuote.value ], bidQuote.rest)

ZeroQuote3Message ==
    [ reserved2 |-> [i \in 1 .. 2 |-> 0],
      askQuote  |-> ZeroAskQuote3,
      bidQuote  |-> ZeroBidQuote3 ]

(* Quote 3 Message at zero, then each field in turn at the values it is checked at *)
CheckedQuote3Message ==
    { ZeroQuote3Message }
        \cup { [ZeroQuote3Message EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroQuote3Message EXCEPT !.askQuote = one] : one \in CheckedAskQuote3 }
        \cup { [ZeroQuote3Message EXCEPT !.bidQuote = one] : one \in CheckedBidQuote3 }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price11 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice11(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice11(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice11 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice11 ==
    { ZeroPrice11 }
        \cup { [ZeroPrice11 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice11 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice11 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity7 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity7(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity7(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity7 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity7 ==
    { ZeroQuoteQuantity7 }
        \cup { [ZeroQuoteQuantity7 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity7 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity7 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Ask Quote: 46 bytes                                                     *)
(***************************************************************************)

AskQuote4 ==
    [ changeFlag    : Sample(1),
      price         : Price11,
      preciseTime   : Sample(12),
      quoteFlag     : Sample(1),
      quoteQuantity : QuoteQuantity7 ]

EncodeAskQuote4(message) ==
    message.changeFlag
        \o EncodePrice11(message.price)
        \o message.preciseTime
        \o message.quoteFlag
        \o EncodeQuoteQuantity7(message.quoteQuantity)

DecodeAskQuote4(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET price == DecodePrice11(changeFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(price.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteFlag == ReadBytes(preciseTime.rest, 1) IN IF ~quoteFlag.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity7(quoteFlag.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         price         |-> price.value,
         preciseTime   |-> preciseTime.value,
         quoteFlag     |-> quoteFlag.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroAskQuote4 ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      price         |-> ZeroPrice11,
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteFlag     |-> [i \in 1 .. 1 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity7 ]

(* Ask Quote at zero, then each field in turn at the values it is checked at *)
CheckedAskQuote4 ==
    { ZeroAskQuote4 }
        \cup { [ZeroAskQuote4 EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroAskQuote4 EXCEPT !.price = one] : one \in CheckedPrice11 }
        \cup { [ZeroAskQuote4 EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroAskQuote4 EXCEPT !.quoteFlag = one] : one \in Sample(1) }
        \cup { [ZeroAskQuote4 EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity7 }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price12 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice12(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice12(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice12 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice12 ==
    { ZeroPrice12 }
        \cup { [ZeroPrice12 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice12 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice12 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity8 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity8(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity8(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity8 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity8 ==
    { ZeroQuoteQuantity8 }
        \cup { [ZeroQuoteQuantity8 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity8 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity8 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Bid Quote: 46 bytes                                                     *)
(***************************************************************************)

BidQuote4 ==
    [ changeFlag    : Sample(1),
      price         : Price12,
      preciseTime   : Sample(12),
      quoteFlag     : Sample(1),
      quoteQuantity : QuoteQuantity8 ]

EncodeBidQuote4(message) ==
    message.changeFlag
        \o EncodePrice12(message.price)
        \o message.preciseTime
        \o message.quoteFlag
        \o EncodeQuoteQuantity8(message.quoteQuantity)

DecodeBidQuote4(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET price == DecodePrice12(changeFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(price.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteFlag == ReadBytes(preciseTime.rest, 1) IN IF ~quoteFlag.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity8(quoteFlag.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         price         |-> price.value,
         preciseTime   |-> preciseTime.value,
         quoteFlag     |-> quoteFlag.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroBidQuote4 ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      price         |-> ZeroPrice12,
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteFlag     |-> [i \in 1 .. 1 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity8 ]

(* Bid Quote at zero, then each field in turn at the values it is checked at *)
CheckedBidQuote4 ==
    { ZeroBidQuote4 }
        \cup { [ZeroBidQuote4 EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroBidQuote4 EXCEPT !.price = one] : one \in CheckedPrice12 }
        \cup { [ZeroBidQuote4 EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroBidQuote4 EXCEPT !.quoteFlag = one] : one \in Sample(1) }
        \cup { [ZeroBidQuote4 EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity8 }

(***************************************************************************)
(* Quote 4 Message: 94 bytes                                               *)
(***************************************************************************)

Quote4Message ==
    [ reserved2 : Sample(2),
      askQuote  : AskQuote4,
      bidQuote  : BidQuote4 ]

EncodeQuote4Message(message) ==
    message.reserved2
        \o EncodeAskQuote4(message.askQuote)
        \o EncodeBidQuote4(message.bidQuote)

DecodeQuote4Message(bytes) ==
    LET reserved2 == ReadBytes(bytes, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET askQuote == DecodeAskQuote4(reserved2.rest) IN IF ~askQuote.ok THEN Fail ELSE
    LET bidQuote == DecodeBidQuote4(askQuote.rest) IN IF ~bidQuote.ok THEN Fail ELSE
    Ok([ reserved2 |-> reserved2.value,
         askQuote  |-> askQuote.value,
         bidQuote  |-> bidQuote.value ], bidQuote.rest)

ZeroQuote4Message ==
    [ reserved2 |-> [i \in 1 .. 2 |-> 0],
      askQuote  |-> ZeroAskQuote4,
      bidQuote  |-> ZeroBidQuote4 ]

(* Quote 4 Message at zero, then each field in turn at the values it is checked at *)
CheckedQuote4Message ==
    { ZeroQuote4Message }
        \cup { [ZeroQuote4Message EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroQuote4Message EXCEPT !.askQuote = one] : one \in CheckedAskQuote4 }
        \cup { [ZeroQuote4Message EXCEPT !.bidQuote = one] : one \in CheckedBidQuote4 }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price13 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice13(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice13(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice13 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice13 ==
    { ZeroPrice13 }
        \cup { [ZeroPrice13 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice13 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice13 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity9 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity9(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity9(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity9 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity9 ==
    { ZeroQuoteQuantity9 }
        \cup { [ZeroQuoteQuantity9 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity9 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity9 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Ask Quote: 46 bytes                                                     *)
(***************************************************************************)

AskQuote5 ==
    [ changeFlag    : Sample(1),
      price         : Price13,
      preciseTime   : Sample(12),
      quoteFlag     : Sample(1),
      quoteQuantity : QuoteQuantity9 ]

EncodeAskQuote5(message) ==
    message.changeFlag
        \o EncodePrice13(message.price)
        \o message.preciseTime
        \o message.quoteFlag
        \o EncodeQuoteQuantity9(message.quoteQuantity)

DecodeAskQuote5(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET price == DecodePrice13(changeFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(price.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteFlag == ReadBytes(preciseTime.rest, 1) IN IF ~quoteFlag.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity9(quoteFlag.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         price         |-> price.value,
         preciseTime   |-> preciseTime.value,
         quoteFlag     |-> quoteFlag.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroAskQuote5 ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      price         |-> ZeroPrice13,
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteFlag     |-> [i \in 1 .. 1 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity9 ]

(* Ask Quote at zero, then each field in turn at the values it is checked at *)
CheckedAskQuote5 ==
    { ZeroAskQuote5 }
        \cup { [ZeroAskQuote5 EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroAskQuote5 EXCEPT !.price = one] : one \in CheckedPrice13 }
        \cup { [ZeroAskQuote5 EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroAskQuote5 EXCEPT !.quoteFlag = one] : one \in Sample(1) }
        \cup { [ZeroAskQuote5 EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity9 }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price14 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice14(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice14(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice14 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice14 ==
    { ZeroPrice14 }
        \cup { [ZeroPrice14 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice14 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice14 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity10 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity10(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity10(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity10 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity10 ==
    { ZeroQuoteQuantity10 }
        \cup { [ZeroQuoteQuantity10 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity10 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity10 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Bid Quote: 46 bytes                                                     *)
(***************************************************************************)

BidQuote5 ==
    [ changeFlag    : Sample(1),
      price         : Price14,
      preciseTime   : Sample(12),
      quoteFlag     : Sample(1),
      quoteQuantity : QuoteQuantity10 ]

EncodeBidQuote5(message) ==
    message.changeFlag
        \o EncodePrice14(message.price)
        \o message.preciseTime
        \o message.quoteFlag
        \o EncodeQuoteQuantity10(message.quoteQuantity)

DecodeBidQuote5(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET price == DecodePrice14(changeFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(price.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteFlag == ReadBytes(preciseTime.rest, 1) IN IF ~quoteFlag.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity10(quoteFlag.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         price         |-> price.value,
         preciseTime   |-> preciseTime.value,
         quoteFlag     |-> quoteFlag.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroBidQuote5 ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      price         |-> ZeroPrice14,
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteFlag     |-> [i \in 1 .. 1 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity10 ]

(* Bid Quote at zero, then each field in turn at the values it is checked at *)
CheckedBidQuote5 ==
    { ZeroBidQuote5 }
        \cup { [ZeroBidQuote5 EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroBidQuote5 EXCEPT !.price = one] : one \in CheckedPrice14 }
        \cup { [ZeroBidQuote5 EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroBidQuote5 EXCEPT !.quoteFlag = one] : one \in Sample(1) }
        \cup { [ZeroBidQuote5 EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity10 }

(***************************************************************************)
(* Quote 5 Message: 94 bytes                                               *)
(***************************************************************************)

Quote5Message ==
    [ reserved2 : Sample(2),
      askQuote  : AskQuote5,
      bidQuote  : BidQuote5 ]

EncodeQuote5Message(message) ==
    message.reserved2
        \o EncodeAskQuote5(message.askQuote)
        \o EncodeBidQuote5(message.bidQuote)

DecodeQuote5Message(bytes) ==
    LET reserved2 == ReadBytes(bytes, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET askQuote == DecodeAskQuote5(reserved2.rest) IN IF ~askQuote.ok THEN Fail ELSE
    LET bidQuote == DecodeBidQuote5(askQuote.rest) IN IF ~bidQuote.ok THEN Fail ELSE
    Ok([ reserved2 |-> reserved2.value,
         askQuote  |-> askQuote.value,
         bidQuote  |-> bidQuote.value ], bidQuote.rest)

ZeroQuote5Message ==
    [ reserved2 |-> [i \in 1 .. 2 |-> 0],
      askQuote  |-> ZeroAskQuote5,
      bidQuote  |-> ZeroBidQuote5 ]

(* Quote 5 Message at zero, then each field in turn at the values it is checked at *)
CheckedQuote5Message ==
    { ZeroQuote5Message }
        \cup { [ZeroQuote5Message EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroQuote5Message EXCEPT !.askQuote = one] : one \in CheckedAskQuote5 }
        \cup { [ZeroQuote5Message EXCEPT !.bidQuote = one] : one \in CheckedBidQuote5 }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price15 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice15(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice15(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice15 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice15 ==
    { ZeroPrice15 }
        \cup { [ZeroPrice15 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice15 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice15 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity11 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity11(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity11(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity11 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity11 ==
    { ZeroQuoteQuantity11 }
        \cup { [ZeroQuoteQuantity11 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity11 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity11 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Ask Quote: 46 bytes                                                     *)
(***************************************************************************)

AskQuote6 ==
    [ changeFlag    : Sample(1),
      price         : Price15,
      preciseTime   : Sample(12),
      quoteFlag     : Sample(1),
      quoteQuantity : QuoteQuantity11 ]

EncodeAskQuote6(message) ==
    message.changeFlag
        \o EncodePrice15(message.price)
        \o message.preciseTime
        \o message.quoteFlag
        \o EncodeQuoteQuantity11(message.quoteQuantity)

DecodeAskQuote6(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET price == DecodePrice15(changeFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(price.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteFlag == ReadBytes(preciseTime.rest, 1) IN IF ~quoteFlag.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity11(quoteFlag.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         price         |-> price.value,
         preciseTime   |-> preciseTime.value,
         quoteFlag     |-> quoteFlag.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroAskQuote6 ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      price         |-> ZeroPrice15,
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteFlag     |-> [i \in 1 .. 1 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity11 ]

(* Ask Quote at zero, then each field in turn at the values it is checked at *)
CheckedAskQuote6 ==
    { ZeroAskQuote6 }
        \cup { [ZeroAskQuote6 EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroAskQuote6 EXCEPT !.price = one] : one \in CheckedPrice15 }
        \cup { [ZeroAskQuote6 EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroAskQuote6 EXCEPT !.quoteFlag = one] : one \in Sample(1) }
        \cup { [ZeroAskQuote6 EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity11 }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price16 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice16(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice16(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice16 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice16 ==
    { ZeroPrice16 }
        \cup { [ZeroPrice16 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice16 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice16 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity12 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity12(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity12(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity12 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity12 ==
    { ZeroQuoteQuantity12 }
        \cup { [ZeroQuoteQuantity12 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity12 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity12 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Bid Quote: 46 bytes                                                     *)
(***************************************************************************)

BidQuote6 ==
    [ changeFlag    : Sample(1),
      price         : Price16,
      preciseTime   : Sample(12),
      quoteFlag     : Sample(1),
      quoteQuantity : QuoteQuantity12 ]

EncodeBidQuote6(message) ==
    message.changeFlag
        \o EncodePrice16(message.price)
        \o message.preciseTime
        \o message.quoteFlag
        \o EncodeQuoteQuantity12(message.quoteQuantity)

DecodeBidQuote6(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET price == DecodePrice16(changeFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(price.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteFlag == ReadBytes(preciseTime.rest, 1) IN IF ~quoteFlag.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity12(quoteFlag.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         price         |-> price.value,
         preciseTime   |-> preciseTime.value,
         quoteFlag     |-> quoteFlag.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroBidQuote6 ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      price         |-> ZeroPrice16,
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteFlag     |-> [i \in 1 .. 1 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity12 ]

(* Bid Quote at zero, then each field in turn at the values it is checked at *)
CheckedBidQuote6 ==
    { ZeroBidQuote6 }
        \cup { [ZeroBidQuote6 EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroBidQuote6 EXCEPT !.price = one] : one \in CheckedPrice16 }
        \cup { [ZeroBidQuote6 EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroBidQuote6 EXCEPT !.quoteFlag = one] : one \in Sample(1) }
        \cup { [ZeroBidQuote6 EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity12 }

(***************************************************************************)
(* Quote 6 Message: 94 bytes                                               *)
(***************************************************************************)

Quote6Message ==
    [ reserved2 : Sample(2),
      askQuote  : AskQuote6,
      bidQuote  : BidQuote6 ]

EncodeQuote6Message(message) ==
    message.reserved2
        \o EncodeAskQuote6(message.askQuote)
        \o EncodeBidQuote6(message.bidQuote)

DecodeQuote6Message(bytes) ==
    LET reserved2 == ReadBytes(bytes, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET askQuote == DecodeAskQuote6(reserved2.rest) IN IF ~askQuote.ok THEN Fail ELSE
    LET bidQuote == DecodeBidQuote6(askQuote.rest) IN IF ~bidQuote.ok THEN Fail ELSE
    Ok([ reserved2 |-> reserved2.value,
         askQuote  |-> askQuote.value,
         bidQuote  |-> bidQuote.value ], bidQuote.rest)

ZeroQuote6Message ==
    [ reserved2 |-> [i \in 1 .. 2 |-> 0],
      askQuote  |-> ZeroAskQuote6,
      bidQuote  |-> ZeroBidQuote6 ]

(* Quote 6 Message at zero, then each field in turn at the values it is checked at *)
CheckedQuote6Message ==
    { ZeroQuote6Message }
        \cup { [ZeroQuote6Message EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroQuote6Message EXCEPT !.askQuote = one] : one \in CheckedAskQuote6 }
        \cup { [ZeroQuote6Message EXCEPT !.bidQuote = one] : one \in CheckedBidQuote6 }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price17 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice17(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice17(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice17 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice17 ==
    { ZeroPrice17 }
        \cup { [ZeroPrice17 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice17 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice17 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity13 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity13(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity13(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity13 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity13 ==
    { ZeroQuoteQuantity13 }
        \cup { [ZeroQuoteQuantity13 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity13 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity13 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Ask Quote: 46 bytes                                                     *)
(***************************************************************************)

AskQuote7 ==
    [ changeFlag    : Sample(1),
      price         : Price17,
      preciseTime   : Sample(12),
      quoteFlag     : Sample(1),
      quoteQuantity : QuoteQuantity13 ]

EncodeAskQuote7(message) ==
    message.changeFlag
        \o EncodePrice17(message.price)
        \o message.preciseTime
        \o message.quoteFlag
        \o EncodeQuoteQuantity13(message.quoteQuantity)

DecodeAskQuote7(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET price == DecodePrice17(changeFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(price.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteFlag == ReadBytes(preciseTime.rest, 1) IN IF ~quoteFlag.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity13(quoteFlag.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         price         |-> price.value,
         preciseTime   |-> preciseTime.value,
         quoteFlag     |-> quoteFlag.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroAskQuote7 ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      price         |-> ZeroPrice17,
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteFlag     |-> [i \in 1 .. 1 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity13 ]

(* Ask Quote at zero, then each field in turn at the values it is checked at *)
CheckedAskQuote7 ==
    { ZeroAskQuote7 }
        \cup { [ZeroAskQuote7 EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroAskQuote7 EXCEPT !.price = one] : one \in CheckedPrice17 }
        \cup { [ZeroAskQuote7 EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroAskQuote7 EXCEPT !.quoteFlag = one] : one \in Sample(1) }
        \cup { [ZeroAskQuote7 EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity13 }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price18 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice18(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice18(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice18 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice18 ==
    { ZeroPrice18 }
        \cup { [ZeroPrice18 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice18 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice18 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity14 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity14(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity14(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity14 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity14 ==
    { ZeroQuoteQuantity14 }
        \cup { [ZeroQuoteQuantity14 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity14 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity14 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Bid Quote: 46 bytes                                                     *)
(***************************************************************************)

BidQuote7 ==
    [ changeFlag    : Sample(1),
      price         : Price18,
      preciseTime   : Sample(12),
      quoteFlag     : Sample(1),
      quoteQuantity : QuoteQuantity14 ]

EncodeBidQuote7(message) ==
    message.changeFlag
        \o EncodePrice18(message.price)
        \o message.preciseTime
        \o message.quoteFlag
        \o EncodeQuoteQuantity14(message.quoteQuantity)

DecodeBidQuote7(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET price == DecodePrice18(changeFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(price.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteFlag == ReadBytes(preciseTime.rest, 1) IN IF ~quoteFlag.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity14(quoteFlag.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         price         |-> price.value,
         preciseTime   |-> preciseTime.value,
         quoteFlag     |-> quoteFlag.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroBidQuote7 ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      price         |-> ZeroPrice18,
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteFlag     |-> [i \in 1 .. 1 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity14 ]

(* Bid Quote at zero, then each field in turn at the values it is checked at *)
CheckedBidQuote7 ==
    { ZeroBidQuote7 }
        \cup { [ZeroBidQuote7 EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroBidQuote7 EXCEPT !.price = one] : one \in CheckedPrice18 }
        \cup { [ZeroBidQuote7 EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroBidQuote7 EXCEPT !.quoteFlag = one] : one \in Sample(1) }
        \cup { [ZeroBidQuote7 EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity14 }

(***************************************************************************)
(* Quote 7 Message: 94 bytes                                               *)
(***************************************************************************)

Quote7Message ==
    [ reserved2 : Sample(2),
      askQuote  : AskQuote7,
      bidQuote  : BidQuote7 ]

EncodeQuote7Message(message) ==
    message.reserved2
        \o EncodeAskQuote7(message.askQuote)
        \o EncodeBidQuote7(message.bidQuote)

DecodeQuote7Message(bytes) ==
    LET reserved2 == ReadBytes(bytes, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET askQuote == DecodeAskQuote7(reserved2.rest) IN IF ~askQuote.ok THEN Fail ELSE
    LET bidQuote == DecodeBidQuote7(askQuote.rest) IN IF ~bidQuote.ok THEN Fail ELSE
    Ok([ reserved2 |-> reserved2.value,
         askQuote  |-> askQuote.value,
         bidQuote  |-> bidQuote.value ], bidQuote.rest)

ZeroQuote7Message ==
    [ reserved2 |-> [i \in 1 .. 2 |-> 0],
      askQuote  |-> ZeroAskQuote7,
      bidQuote  |-> ZeroBidQuote7 ]

(* Quote 7 Message at zero, then each field in turn at the values it is checked at *)
CheckedQuote7Message ==
    { ZeroQuote7Message }
        \cup { [ZeroQuote7Message EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroQuote7Message EXCEPT !.askQuote = one] : one \in CheckedAskQuote7 }
        \cup { [ZeroQuote7Message EXCEPT !.bidQuote = one] : one \in CheckedBidQuote7 }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price19 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice19(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice19(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice19 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice19 ==
    { ZeroPrice19 }
        \cup { [ZeroPrice19 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice19 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice19 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity15 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity15(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity15(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity15 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity15 ==
    { ZeroQuoteQuantity15 }
        \cup { [ZeroQuoteQuantity15 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity15 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity15 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Ask Quote: 46 bytes                                                     *)
(***************************************************************************)

AskQuote8 ==
    [ changeFlag    : Sample(1),
      price         : Price19,
      preciseTime   : Sample(12),
      quoteFlag     : Sample(1),
      quoteQuantity : QuoteQuantity15 ]

EncodeAskQuote8(message) ==
    message.changeFlag
        \o EncodePrice19(message.price)
        \o message.preciseTime
        \o message.quoteFlag
        \o EncodeQuoteQuantity15(message.quoteQuantity)

DecodeAskQuote8(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET price == DecodePrice19(changeFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(price.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteFlag == ReadBytes(preciseTime.rest, 1) IN IF ~quoteFlag.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity15(quoteFlag.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         price         |-> price.value,
         preciseTime   |-> preciseTime.value,
         quoteFlag     |-> quoteFlag.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroAskQuote8 ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      price         |-> ZeroPrice19,
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteFlag     |-> [i \in 1 .. 1 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity15 ]

(* Ask Quote at zero, then each field in turn at the values it is checked at *)
CheckedAskQuote8 ==
    { ZeroAskQuote8 }
        \cup { [ZeroAskQuote8 EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroAskQuote8 EXCEPT !.price = one] : one \in CheckedPrice19 }
        \cup { [ZeroAskQuote8 EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroAskQuote8 EXCEPT !.quoteFlag = one] : one \in Sample(1) }
        \cup { [ZeroAskQuote8 EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity15 }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price20 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice20(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice20(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice20 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice20 ==
    { ZeroPrice20 }
        \cup { [ZeroPrice20 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice20 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice20 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity16 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity16(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity16(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity16 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity16 ==
    { ZeroQuoteQuantity16 }
        \cup { [ZeroQuoteQuantity16 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity16 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity16 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Bid Quote: 46 bytes                                                     *)
(***************************************************************************)

BidQuote8 ==
    [ changeFlag    : Sample(1),
      price         : Price20,
      preciseTime   : Sample(12),
      quoteFlag     : Sample(1),
      quoteQuantity : QuoteQuantity16 ]

EncodeBidQuote8(message) ==
    message.changeFlag
        \o EncodePrice20(message.price)
        \o message.preciseTime
        \o message.quoteFlag
        \o EncodeQuoteQuantity16(message.quoteQuantity)

DecodeBidQuote8(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET price == DecodePrice20(changeFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(price.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteFlag == ReadBytes(preciseTime.rest, 1) IN IF ~quoteFlag.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity16(quoteFlag.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         price         |-> price.value,
         preciseTime   |-> preciseTime.value,
         quoteFlag     |-> quoteFlag.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroBidQuote8 ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      price         |-> ZeroPrice20,
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteFlag     |-> [i \in 1 .. 1 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity16 ]

(* Bid Quote at zero, then each field in turn at the values it is checked at *)
CheckedBidQuote8 ==
    { ZeroBidQuote8 }
        \cup { [ZeroBidQuote8 EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroBidQuote8 EXCEPT !.price = one] : one \in CheckedPrice20 }
        \cup { [ZeroBidQuote8 EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroBidQuote8 EXCEPT !.quoteFlag = one] : one \in Sample(1) }
        \cup { [ZeroBidQuote8 EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity16 }

(***************************************************************************)
(* Quote 8 Message: 94 bytes                                               *)
(***************************************************************************)

Quote8Message ==
    [ reserved2 : Sample(2),
      askQuote  : AskQuote8,
      bidQuote  : BidQuote8 ]

EncodeQuote8Message(message) ==
    message.reserved2
        \o EncodeAskQuote8(message.askQuote)
        \o EncodeBidQuote8(message.bidQuote)

DecodeQuote8Message(bytes) ==
    LET reserved2 == ReadBytes(bytes, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET askQuote == DecodeAskQuote8(reserved2.rest) IN IF ~askQuote.ok THEN Fail ELSE
    LET bidQuote == DecodeBidQuote8(askQuote.rest) IN IF ~bidQuote.ok THEN Fail ELSE
    Ok([ reserved2 |-> reserved2.value,
         askQuote  |-> askQuote.value,
         bidQuote  |-> bidQuote.value ], bidQuote.rest)

ZeroQuote8Message ==
    [ reserved2 |-> [i \in 1 .. 2 |-> 0],
      askQuote  |-> ZeroAskQuote8,
      bidQuote  |-> ZeroBidQuote8 ]

(* Quote 8 Message at zero, then each field in turn at the values it is checked at *)
CheckedQuote8Message ==
    { ZeroQuote8Message }
        \cup { [ZeroQuote8Message EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroQuote8Message EXCEPT !.askQuote = one] : one \in CheckedAskQuote8 }
        \cup { [ZeroQuote8Message EXCEPT !.bidQuote = one] : one \in CheckedBidQuote8 }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price21 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice21(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice21(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice21 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice21 ==
    { ZeroPrice21 }
        \cup { [ZeroPrice21 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice21 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice21 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity17 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity17(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity17(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity17 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity17 ==
    { ZeroQuoteQuantity17 }
        \cup { [ZeroQuoteQuantity17 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity17 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity17 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Ask Quote: 46 bytes                                                     *)
(***************************************************************************)

AskQuote9 ==
    [ changeFlag    : Sample(1),
      price         : Price21,
      preciseTime   : Sample(12),
      quoteFlag     : Sample(1),
      quoteQuantity : QuoteQuantity17 ]

EncodeAskQuote9(message) ==
    message.changeFlag
        \o EncodePrice21(message.price)
        \o message.preciseTime
        \o message.quoteFlag
        \o EncodeQuoteQuantity17(message.quoteQuantity)

DecodeAskQuote9(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET price == DecodePrice21(changeFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(price.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteFlag == ReadBytes(preciseTime.rest, 1) IN IF ~quoteFlag.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity17(quoteFlag.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         price         |-> price.value,
         preciseTime   |-> preciseTime.value,
         quoteFlag     |-> quoteFlag.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroAskQuote9 ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      price         |-> ZeroPrice21,
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteFlag     |-> [i \in 1 .. 1 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity17 ]

(* Ask Quote at zero, then each field in turn at the values it is checked at *)
CheckedAskQuote9 ==
    { ZeroAskQuote9 }
        \cup { [ZeroAskQuote9 EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroAskQuote9 EXCEPT !.price = one] : one \in CheckedPrice21 }
        \cup { [ZeroAskQuote9 EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroAskQuote9 EXCEPT !.quoteFlag = one] : one \in Sample(1) }
        \cup { [ZeroAskQuote9 EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity17 }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price22 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice22(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice22(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice22 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice22 ==
    { ZeroPrice22 }
        \cup { [ZeroPrice22 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice22 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice22 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity18 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity18(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity18(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity18 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity18 ==
    { ZeroQuoteQuantity18 }
        \cup { [ZeroQuoteQuantity18 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity18 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity18 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Bid Quote: 46 bytes                                                     *)
(***************************************************************************)

BidQuote9 ==
    [ changeFlag    : Sample(1),
      price         : Price22,
      preciseTime   : Sample(12),
      quoteFlag     : Sample(1),
      quoteQuantity : QuoteQuantity18 ]

EncodeBidQuote9(message) ==
    message.changeFlag
        \o EncodePrice22(message.price)
        \o message.preciseTime
        \o message.quoteFlag
        \o EncodeQuoteQuantity18(message.quoteQuantity)

DecodeBidQuote9(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET price == DecodePrice22(changeFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(price.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteFlag == ReadBytes(preciseTime.rest, 1) IN IF ~quoteFlag.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity18(quoteFlag.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         price         |-> price.value,
         preciseTime   |-> preciseTime.value,
         quoteFlag     |-> quoteFlag.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroBidQuote9 ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      price         |-> ZeroPrice22,
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteFlag     |-> [i \in 1 .. 1 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity18 ]

(* Bid Quote at zero, then each field in turn at the values it is checked at *)
CheckedBidQuote9 ==
    { ZeroBidQuote9 }
        \cup { [ZeroBidQuote9 EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroBidQuote9 EXCEPT !.price = one] : one \in CheckedPrice22 }
        \cup { [ZeroBidQuote9 EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroBidQuote9 EXCEPT !.quoteFlag = one] : one \in Sample(1) }
        \cup { [ZeroBidQuote9 EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity18 }

(***************************************************************************)
(* Quote 9 Message: 94 bytes                                               *)
(***************************************************************************)

Quote9Message ==
    [ reserved2 : Sample(2),
      askQuote  : AskQuote9,
      bidQuote  : BidQuote9 ]

EncodeQuote9Message(message) ==
    message.reserved2
        \o EncodeAskQuote9(message.askQuote)
        \o EncodeBidQuote9(message.bidQuote)

DecodeQuote9Message(bytes) ==
    LET reserved2 == ReadBytes(bytes, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET askQuote == DecodeAskQuote9(reserved2.rest) IN IF ~askQuote.ok THEN Fail ELSE
    LET bidQuote == DecodeBidQuote9(askQuote.rest) IN IF ~bidQuote.ok THEN Fail ELSE
    Ok([ reserved2 |-> reserved2.value,
         askQuote  |-> askQuote.value,
         bidQuote  |-> bidQuote.value ], bidQuote.rest)

ZeroQuote9Message ==
    [ reserved2 |-> [i \in 1 .. 2 |-> 0],
      askQuote  |-> ZeroAskQuote9,
      bidQuote  |-> ZeroBidQuote9 ]

(* Quote 9 Message at zero, then each field in turn at the values it is checked at *)
CheckedQuote9Message ==
    { ZeroQuote9Message }
        \cup { [ZeroQuote9Message EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroQuote9Message EXCEPT !.askQuote = one] : one \in CheckedAskQuote9 }
        \cup { [ZeroQuote9Message EXCEPT !.bidQuote = one] : one \in CheckedBidQuote9 }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price23 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice23(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice23(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice23 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice23 ==
    { ZeroPrice23 }
        \cup { [ZeroPrice23 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice23 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice23 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity19 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity19(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity19(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity19 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity19 ==
    { ZeroQuoteQuantity19 }
        \cup { [ZeroQuoteQuantity19 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity19 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity19 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Ask Quote: 46 bytes                                                     *)
(***************************************************************************)

AskQuote10 ==
    [ changeFlag    : Sample(1),
      price         : Price23,
      preciseTime   : Sample(12),
      quoteFlag     : Sample(1),
      quoteQuantity : QuoteQuantity19 ]

EncodeAskQuote10(message) ==
    message.changeFlag
        \o EncodePrice23(message.price)
        \o message.preciseTime
        \o message.quoteFlag
        \o EncodeQuoteQuantity19(message.quoteQuantity)

DecodeAskQuote10(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET price == DecodePrice23(changeFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(price.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteFlag == ReadBytes(preciseTime.rest, 1) IN IF ~quoteFlag.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity19(quoteFlag.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         price         |-> price.value,
         preciseTime   |-> preciseTime.value,
         quoteFlag     |-> quoteFlag.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroAskQuote10 ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      price         |-> ZeroPrice23,
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteFlag     |-> [i \in 1 .. 1 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity19 ]

(* Ask Quote at zero, then each field in turn at the values it is checked at *)
CheckedAskQuote10 ==
    { ZeroAskQuote10 }
        \cup { [ZeroAskQuote10 EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroAskQuote10 EXCEPT !.price = one] : one \in CheckedPrice23 }
        \cup { [ZeroAskQuote10 EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroAskQuote10 EXCEPT !.quoteFlag = one] : one \in Sample(1) }
        \cup { [ZeroAskQuote10 EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity19 }

(***************************************************************************)
(* Price: 16 bytes                                                         *)
(***************************************************************************)

Price24 ==
    [ unitFlag   : Sample(1),
      priceValue : Sample(14),
      sign       : Sample(1) ]

EncodePrice24(message) ==
    message.unitFlag
        \o message.priceValue
        \o message.sign

DecodePrice24(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET priceValue == ReadBytes(unitFlag.rest, 14) IN IF ~priceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(priceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ unitFlag   |-> unitFlag.value,
         priceValue |-> priceValue.value,
         sign       |-> sign.value ], sign.rest)

ZeroPrice24 ==
    [ unitFlag   |-> [i \in 1 .. 1 |-> 0],
      priceValue |-> [i \in 1 .. 14 |-> 0],
      sign       |-> [i \in 1 .. 1 |-> 0] ]

(* Price at zero, then each field in turn at the values it is checked at *)
CheckedPrice24 ==
    { ZeroPrice24 }
        \cup { [ZeroPrice24 EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroPrice24 EXCEPT !.priceValue = one] : one \in Sample(14) }
        \cup { [ZeroPrice24 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity20 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity20(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity20(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity20 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity20 ==
    { ZeroQuoteQuantity20 }
        \cup { [ZeroQuoteQuantity20 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity20 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity20 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Bid Quote: 46 bytes                                                     *)
(***************************************************************************)

BidQuote10 ==
    [ changeFlag    : Sample(1),
      price         : Price24,
      preciseTime   : Sample(12),
      quoteFlag     : Sample(1),
      quoteQuantity : QuoteQuantity20 ]

EncodeBidQuote10(message) ==
    message.changeFlag
        \o EncodePrice24(message.price)
        \o message.preciseTime
        \o message.quoteFlag
        \o EncodeQuoteQuantity20(message.quoteQuantity)

DecodeBidQuote10(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET price == DecodePrice24(changeFlag.rest) IN IF ~price.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(price.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteFlag == ReadBytes(preciseTime.rest, 1) IN IF ~quoteFlag.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity20(quoteFlag.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         price         |-> price.value,
         preciseTime   |-> preciseTime.value,
         quoteFlag     |-> quoteFlag.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroBidQuote10 ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      price         |-> ZeroPrice24,
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteFlag     |-> [i \in 1 .. 1 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity20 ]

(* Bid Quote at zero, then each field in turn at the values it is checked at *)
CheckedBidQuote10 ==
    { ZeroBidQuote10 }
        \cup { [ZeroBidQuote10 EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroBidQuote10 EXCEPT !.price = one] : one \in CheckedPrice24 }
        \cup { [ZeroBidQuote10 EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroBidQuote10 EXCEPT !.quoteFlag = one] : one \in Sample(1) }
        \cup { [ZeroBidQuote10 EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity20 }

(***************************************************************************)
(* Quote 10 Message: 94 bytes                                              *)
(***************************************************************************)

Quote10Message ==
    [ reserved2 : Sample(2),
      askQuote  : AskQuote10,
      bidQuote  : BidQuote10 ]

EncodeQuote10Message(message) ==
    message.reserved2
        \o EncodeAskQuote10(message.askQuote)
        \o EncodeBidQuote10(message.bidQuote)

DecodeQuote10Message(bytes) ==
    LET reserved2 == ReadBytes(bytes, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET askQuote == DecodeAskQuote10(reserved2.rest) IN IF ~askQuote.ok THEN Fail ELSE
    LET bidQuote == DecodeBidQuote10(askQuote.rest) IN IF ~bidQuote.ok THEN Fail ELSE
    Ok([ reserved2 |-> reserved2.value,
         askQuote  |-> askQuote.value,
         bidQuote  |-> bidQuote.value ], bidQuote.rest)

ZeroQuote10Message ==
    [ reserved2 |-> [i \in 1 .. 2 |-> 0],
      askQuote  |-> ZeroAskQuote10,
      bidQuote  |-> ZeroBidQuote10 ]

(* Quote 10 Message at zero, then each field in turn at the values it is checked at *)
CheckedQuote10Message ==
    { ZeroQuote10Message }
        \cup { [ZeroQuote10Message EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroQuote10Message EXCEPT !.askQuote = one] : one \in CheckedAskQuote10 }
        \cup { [ZeroQuote10Message EXCEPT !.bidQuote = one] : one \in CheckedBidQuote10 }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity21 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity21(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity21(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity21 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity21 ==
    { ZeroQuoteQuantity21 }
        \cup { [ZeroQuoteQuantity21 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity21 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity21 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Sell Order: 29 bytes                                                    *)
(***************************************************************************)

SellOrder ==
    [ changeFlag    : Sample(1),
      preciseTime   : Sample(12),
      quoteQuantity : QuoteQuantity21 ]

EncodeSellOrder(message) ==
    message.changeFlag
        \o message.preciseTime
        \o EncodeQuoteQuantity21(message.quoteQuantity)

DecodeSellOrder(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(changeFlag.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity21(preciseTime.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         preciseTime   |-> preciseTime.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroSellOrder ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity21 ]

(* Sell Order at zero, then each field in turn at the values it is checked at *)
CheckedSellOrder ==
    { ZeroSellOrder }
        \cup { [ZeroSellOrder EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroSellOrder EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroSellOrder EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity21 }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity22 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity22(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity22(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity22 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity22 ==
    { ZeroQuoteQuantity22 }
        \cup { [ZeroQuoteQuantity22 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity22 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity22 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Buy Order: 29 bytes                                                     *)
(***************************************************************************)

BuyOrder ==
    [ changeFlag    : Sample(1),
      preciseTime   : Sample(12),
      quoteQuantity : QuoteQuantity22 ]

EncodeBuyOrder(message) ==
    message.changeFlag
        \o message.preciseTime
        \o EncodeQuoteQuantity22(message.quoteQuantity)

DecodeBuyOrder(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(changeFlag.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity22(preciseTime.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         preciseTime   |-> preciseTime.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroBuyOrder ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity22 ]

(* Buy Order at zero, then each field in turn at the values it is checked at *)
CheckedBuyOrder ==
    { ZeroBuyOrder }
        \cup { [ZeroBuyOrder EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroBuyOrder EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroBuyOrder EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity22 }

(***************************************************************************)
(* Market Order Message: 60 bytes                                          *)
(***************************************************************************)

MarketOrderMessage ==
    [ reserved2 : Sample(2),
      sellOrder : SellOrder,
      buyOrder  : BuyOrder ]

EncodeMarketOrderMessage(message) ==
    message.reserved2
        \o EncodeSellOrder(message.sellOrder)
        \o EncodeBuyOrder(message.buyOrder)

DecodeMarketOrderMessage(bytes) ==
    LET reserved2 == ReadBytes(bytes, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET sellOrder == DecodeSellOrder(reserved2.rest) IN IF ~sellOrder.ok THEN Fail ELSE
    LET buyOrder == DecodeBuyOrder(sellOrder.rest) IN IF ~buyOrder.ok THEN Fail ELSE
    Ok([ reserved2 |-> reserved2.value,
         sellOrder |-> sellOrder.value,
         buyOrder  |-> buyOrder.value ], buyOrder.rest)

ZeroMarketOrderMessage ==
    [ reserved2 |-> [i \in 1 .. 2 |-> 0],
      sellOrder |-> ZeroSellOrder,
      buyOrder  |-> ZeroBuyOrder ]

(* Market Order Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketOrderMessage ==
    { ZeroMarketOrderMessage }
        \cup { [ZeroMarketOrderMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroMarketOrderMessage EXCEPT !.sellOrder = one] : one \in CheckedSellOrder }
        \cup { [ZeroMarketOrderMessage EXCEPT !.buyOrder = one] : one \in CheckedBuyOrder }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity23 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity23(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity23(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity23 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity23 ==
    { ZeroQuoteQuantity23 }
        \cup { [ZeroQuoteQuantity23 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity23 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity23 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Over Quote: 29 bytes                                                    *)
(***************************************************************************)

OverQuote ==
    [ changeFlag    : Sample(1),
      preciseTime   : Sample(12),
      quoteQuantity : QuoteQuantity23 ]

EncodeOverQuote(message) ==
    message.changeFlag
        \o message.preciseTime
        \o EncodeQuoteQuantity23(message.quoteQuantity)

DecodeOverQuote(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(changeFlag.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity23(preciseTime.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         preciseTime   |-> preciseTime.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroOverQuote ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity23 ]

(* Over Quote at zero, then each field in turn at the values it is checked at *)
CheckedOverQuote ==
    { ZeroOverQuote }
        \cup { [ZeroOverQuote EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroOverQuote EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroOverQuote EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity23 }

(***************************************************************************)
(* Quote Quantity: 16 bytes                                                *)
(***************************************************************************)

QuoteQuantity24 ==
    [ tradingVolumeTurnoverUnitFlag : Sample(1),
      quantity                      : Sample(14),
      sign                          : Sample(1) ]

EncodeQuoteQuantity24(message) ==
    message.tradingVolumeTurnoverUnitFlag
        \o message.quantity
        \o message.sign

DecodeQuoteQuantity24(bytes) ==
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(bytes, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET sign == ReadBytes(quantity.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         quantity                      |-> quantity.value,
         sign                          |-> sign.value ], sign.rest)

ZeroQuoteQuantity24 ==
    [ tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      quantity                      |-> [i \in 1 .. 14 |-> 0],
      sign                          |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuoteQuantity24 ==
    { ZeroQuoteQuantity24 }
        \cup { [ZeroQuoteQuantity24 EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteQuantity24 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroQuoteQuantity24 EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Under Quote: 29 bytes                                                   *)
(***************************************************************************)

UnderQuote ==
    [ changeFlag    : Sample(1),
      preciseTime   : Sample(12),
      quoteQuantity : QuoteQuantity24 ]

EncodeUnderQuote(message) ==
    message.changeFlag
        \o message.preciseTime
        \o EncodeQuoteQuantity24(message.quoteQuantity)

DecodeUnderQuote(bytes) ==
    LET changeFlag == ReadBytes(bytes, 1) IN IF ~changeFlag.ok THEN Fail ELSE
    LET preciseTime == ReadBytes(changeFlag.rest, 12) IN IF ~preciseTime.ok THEN Fail ELSE
    LET quoteQuantity == DecodeQuoteQuantity24(preciseTime.rest) IN IF ~quoteQuantity.ok THEN Fail ELSE
    Ok([ changeFlag    |-> changeFlag.value,
         preciseTime   |-> preciseTime.value,
         quoteQuantity |-> quoteQuantity.value ], quoteQuantity.rest)

ZeroUnderQuote ==
    [ changeFlag    |-> [i \in 1 .. 1 |-> 0],
      preciseTime   |-> [i \in 1 .. 12 |-> 0],
      quoteQuantity |-> ZeroQuoteQuantity24 ]

(* Under Quote at zero, then each field in turn at the values it is checked at *)
CheckedUnderQuote ==
    { ZeroUnderQuote }
        \cup { [ZeroUnderQuote EXCEPT !.changeFlag = one] : one \in Sample(1) }
        \cup { [ZeroUnderQuote EXCEPT !.preciseTime = one] : one \in Sample(12) }
        \cup { [ZeroUnderQuote EXCEPT !.quoteQuantity = one] : one \in CheckedQuoteQuantity24 }

(***************************************************************************)
(* Over Under Message: 60 bytes                                            *)
(***************************************************************************)

OverUnderMessage ==
    [ reserved2  : Sample(2),
      overQuote  : OverQuote,
      underQuote : UnderQuote ]

EncodeOverUnderMessage(message) ==
    message.reserved2
        \o EncodeOverQuote(message.overQuote)
        \o EncodeUnderQuote(message.underQuote)

DecodeOverUnderMessage(bytes) ==
    LET reserved2 == ReadBytes(bytes, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET overQuote == DecodeOverQuote(reserved2.rest) IN IF ~overQuote.ok THEN Fail ELSE
    LET underQuote == DecodeUnderQuote(overQuote.rest) IN IF ~underQuote.ok THEN Fail ELSE
    Ok([ reserved2  |-> reserved2.value,
         overQuote  |-> overQuote.value,
         underQuote |-> underQuote.value ], underQuote.rest)

ZeroOverUnderMessage ==
    [ reserved2  |-> [i \in 1 .. 2 |-> 0],
      overQuote  |-> ZeroOverQuote,
      underQuote |-> ZeroUnderQuote ]

(* Over Under Message at zero, then each field in turn at the values it is checked at *)
CheckedOverUnderMessage ==
    { ZeroOverUnderMessage }
        \cup { [ZeroOverUnderMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroOverUnderMessage EXCEPT !.overQuote = one] : one \in CheckedOverQuote }
        \cup { [ZeroOverUnderMessage EXCEPT !.underQuote = one] : one \in CheckedUnderQuote }

(***************************************************************************)
(* Trading Volume: 23 bytes                                                *)
(***************************************************************************)

TradingVolume ==
    [ reserved1                     : Sample(1),
      tradingVolumeTurnoverUnitFlag : Sample(1),
      tradingVolumeValue            : Sample(14),
      time                          : Sample(6),
      secondReserved1               : Sample(1) ]

EncodeTradingVolume(message) ==
    message.reserved1
        \o message.tradingVolumeTurnoverUnitFlag
        \o message.tradingVolumeValue
        \o message.time
        \o message.secondReserved1

DecodeTradingVolume(bytes) ==
    LET reserved1 == ReadBytes(bytes, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(reserved1.rest, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET tradingVolumeValue == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~tradingVolumeValue.ok THEN Fail ELSE
    LET time == ReadBytes(tradingVolumeValue.rest, 6) IN IF ~time.ok THEN Fail ELSE
    LET secondReserved1 == ReadBytes(time.rest, 1) IN IF ~secondReserved1.ok THEN Fail ELSE
    Ok([ reserved1                     |-> reserved1.value,
         tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         tradingVolumeValue            |-> tradingVolumeValue.value,
         time                          |-> time.value,
         secondReserved1               |-> secondReserved1.value ], secondReserved1.rest)

ZeroTradingVolume ==
    [ reserved1                     |-> [i \in 1 .. 1 |-> 0],
      tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      tradingVolumeValue            |-> [i \in 1 .. 14 |-> 0],
      time                          |-> [i \in 1 .. 6 |-> 0],
      secondReserved1               |-> [i \in 1 .. 1 |-> 0] ]

(* Trading Volume at zero, then each field in turn at the values it is checked at *)
CheckedTradingVolume ==
    { ZeroTradingVolume }
        \cup { [ZeroTradingVolume EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroTradingVolume EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradingVolume EXCEPT !.tradingVolumeValue = one] : one \in Sample(14) }
        \cup { [ZeroTradingVolume EXCEPT !.time = one] : one \in Sample(6) }
        \cup { [ZeroTradingVolume EXCEPT !.secondReserved1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Trading Volume Message: 25 bytes                                        *)
(***************************************************************************)

TradingVolumeMessage ==
    [ reserved2     : Sample(2),
      tradingVolume : TradingVolume ]

EncodeTradingVolumeMessage(message) ==
    message.reserved2
        \o EncodeTradingVolume(message.tradingVolume)

DecodeTradingVolumeMessage(bytes) ==
    LET reserved2 == ReadBytes(bytes, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET tradingVolume == DecodeTradingVolume(reserved2.rest) IN IF ~tradingVolume.ok THEN Fail ELSE
    Ok([ reserved2     |-> reserved2.value,
         tradingVolume |-> tradingVolume.value ], tradingVolume.rest)

ZeroTradingVolumeMessage ==
    [ reserved2     |-> [i \in 1 .. 2 |-> 0],
      tradingVolume |-> ZeroTradingVolume ]

(* Trading Volume Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingVolumeMessage ==
    { ZeroTradingVolumeMessage }
        \cup { [ZeroTradingVolumeMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroTradingVolumeMessage EXCEPT !.tradingVolume = one] : one \in CheckedTradingVolume }

(***************************************************************************)
(* Turnover In Yen Value: 23 bytes                                         *)
(***************************************************************************)

TurnoverInYenValue ==
    [ reserved1                     : Sample(1),
      tradingVolumeTurnoverUnitFlag : Sample(1),
      turnoverValue                 : Sample(14),
      time                          : Sample(6),
      secondReserved1               : Sample(1) ]

EncodeTurnoverInYenValue(message) ==
    message.reserved1
        \o message.tradingVolumeTurnoverUnitFlag
        \o message.turnoverValue
        \o message.time
        \o message.secondReserved1

DecodeTurnoverInYenValue(bytes) ==
    LET reserved1 == ReadBytes(bytes, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET tradingVolumeTurnoverUnitFlag == ReadBytes(reserved1.rest, 1) IN IF ~tradingVolumeTurnoverUnitFlag.ok THEN Fail ELSE
    LET turnoverValue == ReadBytes(tradingVolumeTurnoverUnitFlag.rest, 14) IN IF ~turnoverValue.ok THEN Fail ELSE
    LET time == ReadBytes(turnoverValue.rest, 6) IN IF ~time.ok THEN Fail ELSE
    LET secondReserved1 == ReadBytes(time.rest, 1) IN IF ~secondReserved1.ok THEN Fail ELSE
    Ok([ reserved1                     |-> reserved1.value,
         tradingVolumeTurnoverUnitFlag |-> tradingVolumeTurnoverUnitFlag.value,
         turnoverValue                 |-> turnoverValue.value,
         time                          |-> time.value,
         secondReserved1               |-> secondReserved1.value ], secondReserved1.rest)

ZeroTurnoverInYenValue ==
    [ reserved1                     |-> [i \in 1 .. 1 |-> 0],
      tradingVolumeTurnoverUnitFlag |-> [i \in 1 .. 1 |-> 0],
      turnoverValue                 |-> [i \in 1 .. 14 |-> 0],
      time                          |-> [i \in 1 .. 6 |-> 0],
      secondReserved1               |-> [i \in 1 .. 1 |-> 0] ]

(* Turnover In Yen Value at zero, then each field in turn at the values it is checked at *)
CheckedTurnoverInYenValue ==
    { ZeroTurnoverInYenValue }
        \cup { [ZeroTurnoverInYenValue EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroTurnoverInYenValue EXCEPT !.tradingVolumeTurnoverUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroTurnoverInYenValue EXCEPT !.turnoverValue = one] : one \in Sample(14) }
        \cup { [ZeroTurnoverInYenValue EXCEPT !.time = one] : one \in Sample(6) }
        \cup { [ZeroTurnoverInYenValue EXCEPT !.secondReserved1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Turnover Message: 25 bytes                                              *)
(***************************************************************************)

TurnoverMessage ==
    [ reserved2          : Sample(2),
      turnoverInYenValue : TurnoverInYenValue ]

EncodeTurnoverMessage(message) ==
    message.reserved2
        \o EncodeTurnoverInYenValue(message.turnoverInYenValue)

DecodeTurnoverMessage(bytes) ==
    LET reserved2 == ReadBytes(bytes, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET turnoverInYenValue == DecodeTurnoverInYenValue(reserved2.rest) IN IF ~turnoverInYenValue.ok THEN Fail ELSE
    Ok([ reserved2          |-> reserved2.value,
         turnoverInYenValue |-> turnoverInYenValue.value ], turnoverInYenValue.rest)

ZeroTurnoverMessage ==
    [ reserved2          |-> [i \in 1 .. 2 |-> 0],
      turnoverInYenValue |-> ZeroTurnoverInYenValue ]

(* Turnover Message at zero, then each field in turn at the values it is checked at *)
CheckedTurnoverMessage ==
    { ZeroTurnoverMessage }
        \cup { [ZeroTurnoverMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroTurnoverMessage EXCEPT !.turnoverInYenValue = one] : one \in CheckedTurnoverInYenValue }

(***************************************************************************)
(* All Day Vwap: 24 bytes                                                  *)
(***************************************************************************)

AllDayVwap ==
    [ reserved1       : Sample(1),
      lotSizeUnitFlag : Sample(1),
      allDayVwapValue : Sample(14),
      sign            : Sample(1),
      time            : Sample(6),
      secondReserved1 : Sample(1) ]

EncodeAllDayVwap(message) ==
    message.reserved1
        \o message.lotSizeUnitFlag
        \o message.allDayVwapValue
        \o message.sign
        \o message.time
        \o message.secondReserved1

DecodeAllDayVwap(bytes) ==
    LET reserved1 == ReadBytes(bytes, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET lotSizeUnitFlag == ReadBytes(reserved1.rest, 1) IN IF ~lotSizeUnitFlag.ok THEN Fail ELSE
    LET allDayVwapValue == ReadBytes(lotSizeUnitFlag.rest, 14) IN IF ~allDayVwapValue.ok THEN Fail ELSE
    LET sign == ReadBytes(allDayVwapValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    LET time == ReadBytes(sign.rest, 6) IN IF ~time.ok THEN Fail ELSE
    LET secondReserved1 == ReadBytes(time.rest, 1) IN IF ~secondReserved1.ok THEN Fail ELSE
    Ok([ reserved1       |-> reserved1.value,
         lotSizeUnitFlag |-> lotSizeUnitFlag.value,
         allDayVwapValue |-> allDayVwapValue.value,
         sign            |-> sign.value,
         time            |-> time.value,
         secondReserved1 |-> secondReserved1.value ], secondReserved1.rest)

ZeroAllDayVwap ==
    [ reserved1       |-> [i \in 1 .. 1 |-> 0],
      lotSizeUnitFlag |-> [i \in 1 .. 1 |-> 0],
      allDayVwapValue |-> [i \in 1 .. 14 |-> 0],
      sign            |-> [i \in 1 .. 1 |-> 0],
      time            |-> [i \in 1 .. 6 |-> 0],
      secondReserved1 |-> [i \in 1 .. 1 |-> 0] ]

(* All Day Vwap at zero, then each field in turn at the values it is checked at *)
CheckedAllDayVwap ==
    { ZeroAllDayVwap }
        \cup { [ZeroAllDayVwap EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroAllDayVwap EXCEPT !.lotSizeUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroAllDayVwap EXCEPT !.allDayVwapValue = one] : one \in Sample(14) }
        \cup { [ZeroAllDayVwap EXCEPT !.sign = one] : one \in Sample(1) }
        \cup { [ZeroAllDayVwap EXCEPT !.time = one] : one \in Sample(6) }
        \cup { [ZeroAllDayVwap EXCEPT !.secondReserved1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Current Session Vwap: 24 bytes                                          *)
(***************************************************************************)

CurrentSessionVwap ==
    [ reserved1               : Sample(1),
      lotSizeUnitFlag         : Sample(1),
      currentSessionVwapValue : Sample(14),
      sign                    : Sample(1),
      time                    : Sample(6),
      secondReserved1         : Sample(1) ]

EncodeCurrentSessionVwap(message) ==
    message.reserved1
        \o message.lotSizeUnitFlag
        \o message.currentSessionVwapValue
        \o message.sign
        \o message.time
        \o message.secondReserved1

DecodeCurrentSessionVwap(bytes) ==
    LET reserved1 == ReadBytes(bytes, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET lotSizeUnitFlag == ReadBytes(reserved1.rest, 1) IN IF ~lotSizeUnitFlag.ok THEN Fail ELSE
    LET currentSessionVwapValue == ReadBytes(lotSizeUnitFlag.rest, 14) IN IF ~currentSessionVwapValue.ok THEN Fail ELSE
    LET sign == ReadBytes(currentSessionVwapValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    LET time == ReadBytes(sign.rest, 6) IN IF ~time.ok THEN Fail ELSE
    LET secondReserved1 == ReadBytes(time.rest, 1) IN IF ~secondReserved1.ok THEN Fail ELSE
    Ok([ reserved1               |-> reserved1.value,
         lotSizeUnitFlag         |-> lotSizeUnitFlag.value,
         currentSessionVwapValue |-> currentSessionVwapValue.value,
         sign                    |-> sign.value,
         time                    |-> time.value,
         secondReserved1         |-> secondReserved1.value ], secondReserved1.rest)

ZeroCurrentSessionVwap ==
    [ reserved1               |-> [i \in 1 .. 1 |-> 0],
      lotSizeUnitFlag         |-> [i \in 1 .. 1 |-> 0],
      currentSessionVwapValue |-> [i \in 1 .. 14 |-> 0],
      sign                    |-> [i \in 1 .. 1 |-> 0],
      time                    |-> [i \in 1 .. 6 |-> 0],
      secondReserved1         |-> [i \in 1 .. 1 |-> 0] ]

(* Current Session Vwap at zero, then each field in turn at the values it is checked at *)
CheckedCurrentSessionVwap ==
    { ZeroCurrentSessionVwap }
        \cup { [ZeroCurrentSessionVwap EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroCurrentSessionVwap EXCEPT !.lotSizeUnitFlag = one] : one \in Sample(1) }
        \cup { [ZeroCurrentSessionVwap EXCEPT !.currentSessionVwapValue = one] : one \in Sample(14) }
        \cup { [ZeroCurrentSessionVwap EXCEPT !.sign = one] : one \in Sample(1) }
        \cup { [ZeroCurrentSessionVwap EXCEPT !.time = one] : one \in Sample(6) }
        \cup { [ZeroCurrentSessionVwap EXCEPT !.secondReserved1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Vwap Message: 50 bytes                                                  *)
(***************************************************************************)

VwapMessage ==
    [ reserved2          : Sample(2),
      allDayVwap         : AllDayVwap,
      currentSessionVwap : CurrentSessionVwap ]

EncodeVwapMessage(message) ==
    message.reserved2
        \o EncodeAllDayVwap(message.allDayVwap)
        \o EncodeCurrentSessionVwap(message.currentSessionVwap)

DecodeVwapMessage(bytes) ==
    LET reserved2 == ReadBytes(bytes, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET allDayVwap == DecodeAllDayVwap(reserved2.rest) IN IF ~allDayVwap.ok THEN Fail ELSE
    LET currentSessionVwap == DecodeCurrentSessionVwap(allDayVwap.rest) IN IF ~currentSessionVwap.ok THEN Fail ELSE
    Ok([ reserved2          |-> reserved2.value,
         allDayVwap         |-> allDayVwap.value,
         currentSessionVwap |-> currentSessionVwap.value ], currentSessionVwap.rest)

ZeroVwapMessage ==
    [ reserved2          |-> [i \in 1 .. 2 |-> 0],
      allDayVwap         |-> ZeroAllDayVwap,
      currentSessionVwap |-> ZeroCurrentSessionVwap ]

(* Vwap Message at zero, then each field in turn at the values it is checked at *)
CheckedVwapMessage ==
    { ZeroVwapMessage }
        \cup { [ZeroVwapMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroVwapMessage EXCEPT !.allDayVwap = one] : one \in CheckedAllDayVwap }
        \cup { [ZeroVwapMessage EXCEPT !.currentSessionVwap = one] : one \in CheckedCurrentSessionVwap }

(***************************************************************************)
(* Parity Estimated Price: 23 bytes                                        *)
(***************************************************************************)

ParityEstimatedPrice ==
    [ unitFlag                  : Sample(1),
      parityEstimatedPriceValue : Sample(14),
      sign                      : Sample(1),
      time                      : Sample(6),
      reserved1                 : Sample(1) ]

EncodeParityEstimatedPrice(message) ==
    message.unitFlag
        \o message.parityEstimatedPriceValue
        \o message.sign
        \o message.time
        \o message.reserved1

DecodeParityEstimatedPrice(bytes) ==
    LET unitFlag == ReadBytes(bytes, 1) IN IF ~unitFlag.ok THEN Fail ELSE
    LET parityEstimatedPriceValue == ReadBytes(unitFlag.rest, 14) IN IF ~parityEstimatedPriceValue.ok THEN Fail ELSE
    LET sign == ReadBytes(parityEstimatedPriceValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    LET time == ReadBytes(sign.rest, 6) IN IF ~time.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(time.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    Ok([ unitFlag                  |-> unitFlag.value,
         parityEstimatedPriceValue |-> parityEstimatedPriceValue.value,
         sign                      |-> sign.value,
         time                      |-> time.value,
         reserved1                 |-> reserved1.value ], reserved1.rest)

ZeroParityEstimatedPrice ==
    [ unitFlag                  |-> [i \in 1 .. 1 |-> 0],
      parityEstimatedPriceValue |-> [i \in 1 .. 14 |-> 0],
      sign                      |-> [i \in 1 .. 1 |-> 0],
      time                      |-> [i \in 1 .. 6 |-> 0],
      reserved1                 |-> [i \in 1 .. 1 |-> 0] ]

(* Parity Estimated Price at zero, then each field in turn at the values it is checked at *)
CheckedParityEstimatedPrice ==
    { ZeroParityEstimatedPrice }
        \cup { [ZeroParityEstimatedPrice EXCEPT !.unitFlag = one] : one \in Sample(1) }
        \cup { [ZeroParityEstimatedPrice EXCEPT !.parityEstimatedPriceValue = one] : one \in Sample(14) }
        \cup { [ZeroParityEstimatedPrice EXCEPT !.sign = one] : one \in Sample(1) }
        \cup { [ZeroParityEstimatedPrice EXCEPT !.time = one] : one \in Sample(6) }
        \cup { [ZeroParityEstimatedPrice EXCEPT !.reserved1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Parity Message: 25 bytes                                                *)
(***************************************************************************)

ParityMessage ==
    [ reserved2            : Sample(2),
      parityEstimatedPrice : ParityEstimatedPrice ]

EncodeParityMessage(message) ==
    message.reserved2
        \o EncodeParityEstimatedPrice(message.parityEstimatedPrice)

DecodeParityMessage(bytes) ==
    LET reserved2 == ReadBytes(bytes, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET parityEstimatedPrice == DecodeParityEstimatedPrice(reserved2.rest) IN IF ~parityEstimatedPrice.ok THEN Fail ELSE
    Ok([ reserved2            |-> reserved2.value,
         parityEstimatedPrice |-> parityEstimatedPrice.value ], parityEstimatedPrice.rest)

ZeroParityMessage ==
    [ reserved2            |-> [i \in 1 .. 2 |-> 0],
      parityEstimatedPrice |-> ZeroParityEstimatedPrice ]

(* Parity Message at zero, then each field in turn at the values it is checked at *)
CheckedParityMessage ==
    { ZeroParityMessage }
        \cup { [ZeroParityMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroParityMessage EXCEPT !.parityEstimatedPrice = one] : one \in CheckedParityEstimatedPrice }

(***************************************************************************)
(* Direct Yield: 9 bytes                                                   *)
(***************************************************************************)

DirectYield ==
    [ directYieldValue : Sample(8),
      sign             : Sample(1) ]

EncodeDirectYield(message) ==
    message.directYieldValue
        \o message.sign

DecodeDirectYield(bytes) ==
    LET directYieldValue == ReadBytes(bytes, 8) IN IF ~directYieldValue.ok THEN Fail ELSE
    LET sign == ReadBytes(directYieldValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ directYieldValue |-> directYieldValue.value,
         sign             |-> sign.value ], sign.rest)

ZeroDirectYield ==
    [ directYieldValue |-> [i \in 1 .. 8 |-> 0],
      sign             |-> [i \in 1 .. 1 |-> 0] ]

(* Direct Yield at zero, then each field in turn at the values it is checked at *)
CheckedDirectYield ==
    { ZeroDirectYield }
        \cup { [ZeroDirectYield EXCEPT !.directYieldValue = one] : one \in Sample(8) }
        \cup { [ZeroDirectYield EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Final Yield: 9 bytes                                                    *)
(***************************************************************************)

FinalYield ==
    [ finalYieldValue : Sample(8),
      sign            : Sample(1) ]

EncodeFinalYield(message) ==
    message.finalYieldValue
        \o message.sign

DecodeFinalYield(bytes) ==
    LET finalYieldValue == ReadBytes(bytes, 8) IN IF ~finalYieldValue.ok THEN Fail ELSE
    LET sign == ReadBytes(finalYieldValue.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    Ok([ finalYieldValue |-> finalYieldValue.value,
         sign            |-> sign.value ], sign.rest)

ZeroFinalYield ==
    [ finalYieldValue |-> [i \in 1 .. 8 |-> 0],
      sign            |-> [i \in 1 .. 1 |-> 0] ]

(* Final Yield at zero, then each field in turn at the values it is checked at *)
CheckedFinalYield ==
    { ZeroFinalYield }
        \cup { [ZeroFinalYield EXCEPT !.finalYieldValue = one] : one \in Sample(8) }
        \cup { [ZeroFinalYield EXCEPT !.sign = one] : one \in Sample(1) }

(***************************************************************************)
(* Yield Message: 27 bytes                                                 *)
(***************************************************************************)

YieldMessage ==
    [ reserved2   : Sample(2),
      directYield : DirectYield,
      finalYield  : FinalYield,
      time        : Sample(6),
      reserved1   : Sample(1) ]

EncodeYieldMessage(message) ==
    message.reserved2
        \o EncodeDirectYield(message.directYield)
        \o EncodeFinalYield(message.finalYield)
        \o message.time
        \o message.reserved1

DecodeYieldMessage(bytes) ==
    LET reserved2 == ReadBytes(bytes, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET directYield == DecodeDirectYield(reserved2.rest) IN IF ~directYield.ok THEN Fail ELSE
    LET finalYield == DecodeFinalYield(directYield.rest) IN IF ~finalYield.ok THEN Fail ELSE
    LET time == ReadBytes(finalYield.rest, 6) IN IF ~time.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(time.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    Ok([ reserved2   |-> reserved2.value,
         directYield |-> directYield.value,
         finalYield  |-> finalYield.value,
         time        |-> time.value,
         reserved1   |-> reserved1.value ], reserved1.rest)

ZeroYieldMessage ==
    [ reserved2   |-> [i \in 1 .. 2 |-> 0],
      directYield |-> ZeroDirectYield,
      finalYield  |-> ZeroFinalYield,
      time        |-> [i \in 1 .. 6 |-> 0],
      reserved1   |-> [i \in 1 .. 1 |-> 0] ]

(* Yield Message at zero, then each field in turn at the values it is checked at *)
CheckedYieldMessage ==
    { ZeroYieldMessage }
        \cup { [ZeroYieldMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroYieldMessage EXCEPT !.directYield = one] : one \in CheckedDirectYield }
        \cup { [ZeroYieldMessage EXCEPT !.finalYield = one] : one \in CheckedFinalYield }
        \cup { [ZeroYieldMessage EXCEPT !.time = one] : one \in Sample(6) }
        \cup { [ZeroYieldMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Control Message: 10 bytes                                               *)
(***************************************************************************)

ControlMessage ==
    [ reserved2    : Sample(2),
      testModeFlag : Sample(1),
      startEndFlag : Sample(1),
      time         : Sample(6) ]

EncodeControlMessage(message) ==
    message.reserved2
        \o message.testModeFlag
        \o message.startEndFlag
        \o message.time

DecodeControlMessage(bytes) ==
    LET reserved2 == ReadBytes(bytes, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET testModeFlag == ReadBytes(reserved2.rest, 1) IN IF ~testModeFlag.ok THEN Fail ELSE
    LET startEndFlag == ReadBytes(testModeFlag.rest, 1) IN IF ~startEndFlag.ok THEN Fail ELSE
    LET time == ReadBytes(startEndFlag.rest, 6) IN IF ~time.ok THEN Fail ELSE
    Ok([ reserved2    |-> reserved2.value,
         testModeFlag |-> testModeFlag.value,
         startEndFlag |-> startEndFlag.value,
         time         |-> time.value ], time.rest)

ZeroControlMessage ==
    [ reserved2    |-> [i \in 1 .. 2 |-> 0],
      testModeFlag |-> [i \in 1 .. 1 |-> 0],
      startEndFlag |-> [i \in 1 .. 1 |-> 0],
      time         |-> [i \in 1 .. 6 |-> 0] ]

(* Control Message at zero, then each field in turn at the values it is checked at *)
CheckedControlMessage ==
    { ZeroControlMessage }
        \cup { [ZeroControlMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroControlMessage EXCEPT !.testModeFlag = one] : one \in Sample(1) }
        \cup { [ZeroControlMessage EXCEPT !.startEndFlag = one] : one \in Sample(1) }
        \cup { [ZeroControlMessage EXCEPT !.time = one] : one \in Sample(6) }

(***************************************************************************)
(* Payload, selected by Tag ID                                             *)
(***************************************************************************)

UpdateNoMessageCode == 20047  \* "NO"
StatusInformationMessageCode == 21332  \* "ST"
OpenHighLowAndCurrentPriceMessageCode == 13392  \* "4P"
Quote1MessageCode == 20785  \* "Q1"
Quote2MessageCode == 20786  \* "Q2"
Quote3MessageCode == 20787  \* "Q3"
Quote4MessageCode == 20788  \* "Q4"
Quote5MessageCode == 20789  \* "Q5"
Quote6MessageCode == 20790  \* "Q6"
Quote7MessageCode == 20791  \* "Q7"
Quote8MessageCode == 20792  \* "Q8"
Quote9MessageCode == 20793  \* "Q9"
Quote10MessageCode == 20801  \* "QA"
MarketOrderMessageCode == 20813  \* "QM"
OverUnderMessageCode == 20815  \* "QO"
TradingVolumeMessageCode == 22092  \* "VL"
TurnoverMessageCode == 22081  \* "VA"
VwapMessageCode == 22103  \* "VW"
ParityMessageCode == 20545  \* "PA"
YieldMessageCode == 22857  \* "YI"
ControlMessageCode == 19523  \* "LC"

Payload ==
    [ tag : {UpdateNoMessageCode}, body : UpdateNoMessage ]
        \cup [ tag : {StatusInformationMessageCode}, body : StatusInformationMessage ]
        \cup [ tag : {OpenHighLowAndCurrentPriceMessageCode}, body : OpenHighLowAndCurrentPriceMessage ]
        \cup [ tag : {Quote1MessageCode}, body : Quote1Message ]
        \cup [ tag : {Quote2MessageCode}, body : Quote2Message ]
        \cup [ tag : {Quote3MessageCode}, body : Quote3Message ]
        \cup [ tag : {Quote4MessageCode}, body : Quote4Message ]
        \cup [ tag : {Quote5MessageCode}, body : Quote5Message ]
        \cup [ tag : {Quote6MessageCode}, body : Quote6Message ]
        \cup [ tag : {Quote7MessageCode}, body : Quote7Message ]
        \cup [ tag : {Quote8MessageCode}, body : Quote8Message ]
        \cup [ tag : {Quote9MessageCode}, body : Quote9Message ]
        \cup [ tag : {Quote10MessageCode}, body : Quote10Message ]
        \cup [ tag : {MarketOrderMessageCode}, body : MarketOrderMessage ]
        \cup [ tag : {OverUnderMessageCode}, body : OverUnderMessage ]
        \cup [ tag : {TradingVolumeMessageCode}, body : TradingVolumeMessage ]
        \cup [ tag : {TurnoverMessageCode}, body : TurnoverMessage ]
        \cup [ tag : {VwapMessageCode}, body : VwapMessage ]
        \cup [ tag : {ParityMessageCode}, body : ParityMessage ]
        \cup [ tag : {YieldMessageCode}, body : YieldMessage ]
        \cup [ tag : {ControlMessageCode}, body : ControlMessage ]

EncodePayload(message) ==
    CASE message.tag = UpdateNoMessageCode -> EncodeUpdateNoMessage(message.body)
      [] message.tag = StatusInformationMessageCode -> EncodeStatusInformationMessage(message.body)
      [] message.tag = OpenHighLowAndCurrentPriceMessageCode -> EncodeOpenHighLowAndCurrentPriceMessage(message.body)
      [] message.tag = Quote1MessageCode -> EncodeQuote1Message(message.body)
      [] message.tag = Quote2MessageCode -> EncodeQuote2Message(message.body)
      [] message.tag = Quote3MessageCode -> EncodeQuote3Message(message.body)
      [] message.tag = Quote4MessageCode -> EncodeQuote4Message(message.body)
      [] message.tag = Quote5MessageCode -> EncodeQuote5Message(message.body)
      [] message.tag = Quote6MessageCode -> EncodeQuote6Message(message.body)
      [] message.tag = Quote7MessageCode -> EncodeQuote7Message(message.body)
      [] message.tag = Quote8MessageCode -> EncodeQuote8Message(message.body)
      [] message.tag = Quote9MessageCode -> EncodeQuote9Message(message.body)
      [] message.tag = Quote10MessageCode -> EncodeQuote10Message(message.body)
      [] message.tag = MarketOrderMessageCode -> EncodeMarketOrderMessage(message.body)
      [] message.tag = OverUnderMessageCode -> EncodeOverUnderMessage(message.body)
      [] message.tag = TradingVolumeMessageCode -> EncodeTradingVolumeMessage(message.body)
      [] message.tag = TurnoverMessageCode -> EncodeTurnoverMessage(message.body)
      [] message.tag = VwapMessageCode -> EncodeVwapMessage(message.body)
      [] message.tag = ParityMessageCode -> EncodeParityMessage(message.body)
      [] message.tag = YieldMessageCode -> EncodeYieldMessage(message.body)
      [] message.tag = ControlMessageCode -> EncodeControlMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = UpdateNoMessageCode -> DecodeUpdateNoMessage(bytes)
              [] tag = StatusInformationMessageCode -> DecodeStatusInformationMessage(bytes)
              [] tag = OpenHighLowAndCurrentPriceMessageCode -> DecodeOpenHighLowAndCurrentPriceMessage(bytes)
              [] tag = Quote1MessageCode -> DecodeQuote1Message(bytes)
              [] tag = Quote2MessageCode -> DecodeQuote2Message(bytes)
              [] tag = Quote3MessageCode -> DecodeQuote3Message(bytes)
              [] tag = Quote4MessageCode -> DecodeQuote4Message(bytes)
              [] tag = Quote5MessageCode -> DecodeQuote5Message(bytes)
              [] tag = Quote6MessageCode -> DecodeQuote6Message(bytes)
              [] tag = Quote7MessageCode -> DecodeQuote7Message(bytes)
              [] tag = Quote8MessageCode -> DecodeQuote8Message(bytes)
              [] tag = Quote9MessageCode -> DecodeQuote9Message(bytes)
              [] tag = Quote10MessageCode -> DecodeQuote10Message(bytes)
              [] tag = MarketOrderMessageCode -> DecodeMarketOrderMessage(bytes)
              [] tag = OverUnderMessageCode -> DecodeOverUnderMessage(bytes)
              [] tag = TradingVolumeMessageCode -> DecodeTradingVolumeMessage(bytes)
              [] tag = TurnoverMessageCode -> DecodeTurnoverMessage(bytes)
              [] tag = VwapMessageCode -> DecodeVwapMessage(bytes)
              [] tag = ParityMessageCode -> DecodeParityMessage(bytes)
              [] tag = YieldMessageCode -> DecodeYieldMessage(bytes)
              [] tag = ControlMessageCode -> DecodeControlMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> UpdateNoMessageCode, body |-> ZeroUpdateNoMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> UpdateNoMessageCode, body |-> one] : one \in CheckedUpdateNoMessage }
        \cup { [tag |-> StatusInformationMessageCode, body |-> one] : one \in CheckedStatusInformationMessage }
        \cup { [tag |-> OpenHighLowAndCurrentPriceMessageCode, body |-> one] : one \in CheckedOpenHighLowAndCurrentPriceMessage }
        \cup { [tag |-> Quote1MessageCode, body |-> one] : one \in CheckedQuote1Message }
        \cup { [tag |-> Quote2MessageCode, body |-> one] : one \in CheckedQuote2Message }
        \cup { [tag |-> Quote3MessageCode, body |-> one] : one \in CheckedQuote3Message }
        \cup { [tag |-> Quote4MessageCode, body |-> one] : one \in CheckedQuote4Message }
        \cup { [tag |-> Quote5MessageCode, body |-> one] : one \in CheckedQuote5Message }
        \cup { [tag |-> Quote6MessageCode, body |-> one] : one \in CheckedQuote6Message }
        \cup { [tag |-> Quote7MessageCode, body |-> one] : one \in CheckedQuote7Message }
        \cup { [tag |-> Quote8MessageCode, body |-> one] : one \in CheckedQuote8Message }
        \cup { [tag |-> Quote9MessageCode, body |-> one] : one \in CheckedQuote9Message }
        \cup { [tag |-> Quote10MessageCode, body |-> one] : one \in CheckedQuote10Message }
        \cup { [tag |-> MarketOrderMessageCode, body |-> one] : one \in CheckedMarketOrderMessage }
        \cup { [tag |-> OverUnderMessageCode, body |-> one] : one \in CheckedOverUnderMessage }
        \cup { [tag |-> TradingVolumeMessageCode, body |-> one] : one \in CheckedTradingVolumeMessage }
        \cup { [tag |-> TurnoverMessageCode, body |-> one] : one \in CheckedTurnoverMessage }
        \cup { [tag |-> VwapMessageCode, body |-> one] : one \in CheckedVwapMessage }
        \cup { [tag |-> ParityMessageCode, body |-> one] : one \in CheckedParityMessage }
        \cup { [tag |-> YieldMessageCode, body |-> one] : one \in CheckedYieldMessage }
        \cup { [tag |-> ControlMessageCode, body |-> one] : one \in CheckedControlMessage }

(***************************************************************************)
(* Tag Information                                                         *)
(***************************************************************************)

TagInformation ==
    [ payload         : Payload,
      separationOfTag : Sample(1) ]

EncodeTagInformation(message) ==
    EncodeUIntBE(message.payload.tag, 2)
        \o EncodePayload(message.payload)
        \o message.separationOfTag

DecodeTagInformation(bytes) ==
    LET tagId == ReadUIntBE(bytes, 2) IN IF ~tagId.ok THEN Fail ELSE
    LET payload == DecodePayload(tagId.value, tagId.rest) IN IF ~payload.ok THEN Fail ELSE
    LET separationOfTag == ReadBytes(payload.rest, 1) IN IF ~separationOfTag.ok THEN Fail ELSE
    Ok([ payload         |-> payload.value,
         separationOfTag |-> separationOfTag.value ], separationOfTag.rest)

ZeroTagInformation ==
    [ payload         |-> ZeroPayload,
      separationOfTag |-> [i \in 1 .. 1 |-> 0] ]

(* Tag Information at zero, then each field in turn at the values it is checked at *)
CheckedTagInformation ==
    { ZeroTagInformation }
        \cup { [ZeroTagInformation EXCEPT !.payload = one] : one \in CheckedPayload }
        \cup { [ZeroTagInformation EXCEPT !.separationOfTag = one] : one \in Sample(1) }

(* A run of Tag Information, written one after another *)
RECURSIVE EncodeTagInformationList(_)
EncodeTagInformationList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTagInformation(Head(messages)) \o EncodeTagInformationList(Tail(messages))

(* As many Tag Information as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadTagInformationAll(_)
ReadTagInformationAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeTagInformation(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTagInformationAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Tag Information of each kind, for the lists that carry them *)
OneTagInformation ==
    { [ZeroTagInformation EXCEPT !.payload = [tag |-> UpdateNoMessageCode, body |-> ZeroUpdateNoMessage]],
      [ZeroTagInformation EXCEPT !.payload = [tag |-> StatusInformationMessageCode, body |-> ZeroStatusInformationMessage]],
      [ZeroTagInformation EXCEPT !.payload = [tag |-> OpenHighLowAndCurrentPriceMessageCode, body |-> ZeroOpenHighLowAndCurrentPriceMessage]],
      [ZeroTagInformation EXCEPT !.payload = [tag |-> Quote1MessageCode, body |-> ZeroQuote1Message]],
      [ZeroTagInformation EXCEPT !.payload = [tag |-> Quote2MessageCode, body |-> ZeroQuote2Message]],
      [ZeroTagInformation EXCEPT !.payload = [tag |-> Quote3MessageCode, body |-> ZeroQuote3Message]],
      [ZeroTagInformation EXCEPT !.payload = [tag |-> Quote4MessageCode, body |-> ZeroQuote4Message]],
      [ZeroTagInformation EXCEPT !.payload = [tag |-> Quote5MessageCode, body |-> ZeroQuote5Message]],
      [ZeroTagInformation EXCEPT !.payload = [tag |-> Quote6MessageCode, body |-> ZeroQuote6Message]],
      [ZeroTagInformation EXCEPT !.payload = [tag |-> Quote7MessageCode, body |-> ZeroQuote7Message]],
      [ZeroTagInformation EXCEPT !.payload = [tag |-> Quote8MessageCode, body |-> ZeroQuote8Message]],
      [ZeroTagInformation EXCEPT !.payload = [tag |-> Quote9MessageCode, body |-> ZeroQuote9Message]],
      [ZeroTagInformation EXCEPT !.payload = [tag |-> Quote10MessageCode, body |-> ZeroQuote10Message]],
      [ZeroTagInformation EXCEPT !.payload = [tag |-> MarketOrderMessageCode, body |-> ZeroMarketOrderMessage]],
      [ZeroTagInformation EXCEPT !.payload = [tag |-> OverUnderMessageCode, body |-> ZeroOverUnderMessage]],
      [ZeroTagInformation EXCEPT !.payload = [tag |-> TradingVolumeMessageCode, body |-> ZeroTradingVolumeMessage]],
      [ZeroTagInformation EXCEPT !.payload = [tag |-> TurnoverMessageCode, body |-> ZeroTurnoverMessage]],
      [ZeroTagInformation EXCEPT !.payload = [tag |-> VwapMessageCode, body |-> ZeroVwapMessage]],
      [ZeroTagInformation EXCEPT !.payload = [tag |-> ParityMessageCode, body |-> ZeroParityMessage]],
      [ZeroTagInformation EXCEPT !.payload = [tag |-> YieldMessageCode, body |-> ZeroYieldMessage]],
      [ZeroTagInformation EXCEPT !.payload = [tag |-> ControlMessageCode, body |-> ZeroControlMessage]] }

(***************************************************************************)
(* Udp Packet                                                              *)
(***************************************************************************)

UdpPacket ==
    [ startOfMessage                               : Sample(1),
      serviceHeader                                : ServiceHeader,
      separationBetweenServiceHeaderAndDataSection : Sample(1),
      tagInformation                               : SampleLists(OneTagInformation) ]

EncodeUdpPacket(message) ==
    message.startOfMessage
        \o EncodeServiceHeader(message.serviceHeader)
        \o message.separationBetweenServiceHeaderAndDataSection
        \o EncodeTagInformationList(message.tagInformation)

DecodeUdpPacket(bytes) ==
    LET startOfMessage == ReadBytes(bytes, 1) IN IF ~startOfMessage.ok THEN Fail ELSE
    LET serviceHeader == DecodeServiceHeader(startOfMessage.rest) IN IF ~serviceHeader.ok THEN Fail ELSE
    LET separationBetweenServiceHeaderAndDataSection == ReadBytes(serviceHeader.rest, 1) IN IF ~separationBetweenServiceHeaderAndDataSection.ok THEN Fail ELSE
    LET tagInformation == ReadTagInformationAll(separationBetweenServiceHeaderAndDataSection.rest) IN IF ~tagInformation.ok THEN Fail ELSE
    Ok([ startOfMessage                               |-> startOfMessage.value,
         serviceHeader                                |-> serviceHeader.value,
         separationBetweenServiceHeaderAndDataSection |-> separationBetweenServiceHeaderAndDataSection.value,
         tagInformation                               |-> tagInformation.value ], tagInformation.rest)

ZeroUdpPacket ==
    [ startOfMessage                               |-> [i \in 1 .. 1 |-> 0],
      serviceHeader                                |-> ZeroServiceHeader,
      separationBetweenServiceHeaderAndDataSection |-> [i \in 1 .. 1 |-> 0],
      tagInformation                               |-> << >> ]

(* Udp Packet at zero, then each field in turn at the values it is checked at *)
CheckedUdpPacket ==
    { ZeroUdpPacket }
        \cup { [ZeroUdpPacket EXCEPT !.startOfMessage = one] : one \in Sample(1) }
        \cup { [ZeroUdpPacket EXCEPT !.serviceHeader = one] : one \in CheckedServiceHeader }
        \cup { [ZeroUdpPacket EXCEPT !.separationBetweenServiceHeaderAndDataSection = one] : one \in Sample(1) }
        \cup { [ZeroUdpPacket EXCEPT !.tagInformation = one] : one \in SampleLists(OneTagInformation) }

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

(* Every Message Serial No decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageSerialNo ==
    \A message \in CheckedMessageSerialNo :
        LET read == DecodeMessageSerialNo(EncodeMessageSerialNo(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message Type decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageType ==
    \A message \in CheckedMessageType :
        LET read == DecodeMessageType(EncodeMessageType(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Stock Issue Code decodes back to what was encoded, and leaves nothing over *)
RoundTripStockIssueCode ==
    \A message \in CheckedStockIssueCode :
        LET read == DecodeStockIssueCode(EncodeStockIssueCode(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every CB Issue Code decodes back to what was encoded, and leaves nothing over *)
RoundTripCbIssueCode ==
    \A message \in CheckedCbIssueCode :
        LET read == DecodeCbIssueCode(EncodeCbIssueCode(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Blank Issue Code decodes back to what was encoded, and leaves nothing over *)
RoundTripBlankIssueCode ==
    \A message \in CheckedBlankIssueCode :
        LET read == DecodeBlankIssueCode(EncodeBlankIssueCode(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Other Issue Code decodes back to what was encoded, and leaves nothing over *)
RoundTripOtherIssueCode ==
    \A message \in CheckedOtherIssueCode :
        LET read == DecodeOtherIssueCode(EncodeOtherIssueCode(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Service Header decodes back to what was encoded, and leaves nothing over *)
RoundTripServiceHeader ==
    \A message \in CheckedServiceHeader :
        LET read == DecodeServiceHeader(EncodeServiceHeader(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Update No Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUpdateNoMessage ==
    \A message \in CheckedUpdateNoMessage :
        LET read == DecodeUpdateNoMessage(EncodeUpdateNoMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Status Information decodes back to what was encoded, and leaves nothing over *)
RoundTripStatusInformation ==
    \A message \in CheckedStatusInformation :
        LET read == DecodeStatusInformation(EncodeStatusInformation(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Status Information Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStatusInformationMessage ==
    \A message \in CheckedStatusInformationMessage :
        LET read == DecodeStatusInformationMessage(EncodeStatusInformationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice ==
    \A message \in CheckedPrice :
        LET read == DecodePrice(EncodePrice(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Open decodes back to what was encoded, and leaves nothing over *)
RoundTripOpen ==
    \A message \in CheckedOpen :
        LET read == DecodeOpen(EncodeOpen(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice2 ==
    \A message \in CheckedPrice2 :
        LET read == DecodePrice2(EncodePrice2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every High decodes back to what was encoded, and leaves nothing over *)
RoundTripHigh ==
    \A message \in CheckedHigh :
        LET read == DecodeHigh(EncodeHigh(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice3 ==
    \A message \in CheckedPrice3 :
        LET read == DecodePrice3(EncodePrice3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Low decodes back to what was encoded, and leaves nothing over *)
RoundTripLow ==
    \A message \in CheckedLow :
        LET read == DecodeLow(EncodeLow(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice4 ==
    \A message \in CheckedPrice4 :
        LET read == DecodePrice4(EncodePrice4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Current decodes back to what was encoded, and leaves nothing over *)
RoundTripCurrent ==
    \A message \in CheckedCurrent :
        LET read == DecodeCurrent(EncodeCurrent(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Open High Low And Current Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOpenHighLowAndCurrentPriceMessage ==
    \A message \in CheckedOpenHighLowAndCurrentPriceMessage :
        LET read == DecodeOpenHighLowAndCurrentPriceMessage(EncodeOpenHighLowAndCurrentPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice5 ==
    \A message \in CheckedPrice5 :
        LET read == DecodePrice5(EncodePrice5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity ==
    \A message \in CheckedQuoteQuantity :
        LET read == DecodeQuoteQuantity(EncodeQuoteQuantity(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ask Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripAskQuote ==
    \A message \in CheckedAskQuote :
        LET read == DecodeAskQuote(EncodeAskQuote(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice6 ==
    \A message \in CheckedPrice6 :
        LET read == DecodePrice6(EncodePrice6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity2 ==
    \A message \in CheckedQuoteQuantity2 :
        LET read == DecodeQuoteQuantity2(EncodeQuoteQuantity2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bid Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripBidQuote ==
    \A message \in CheckedBidQuote :
        LET read == DecodeBidQuote(EncodeBidQuote(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote 1 Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuote1Message ==
    \A message \in CheckedQuote1Message :
        LET read == DecodeQuote1Message(EncodeQuote1Message(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice7 ==
    \A message \in CheckedPrice7 :
        LET read == DecodePrice7(EncodePrice7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity3 ==
    \A message \in CheckedQuoteQuantity3 :
        LET read == DecodeQuoteQuantity3(EncodeQuoteQuantity3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ask Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripAskQuote2 ==
    \A message \in CheckedAskQuote2 :
        LET read == DecodeAskQuote2(EncodeAskQuote2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice8 ==
    \A message \in CheckedPrice8 :
        LET read == DecodePrice8(EncodePrice8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity4 ==
    \A message \in CheckedQuoteQuantity4 :
        LET read == DecodeQuoteQuantity4(EncodeQuoteQuantity4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bid Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripBidQuote2 ==
    \A message \in CheckedBidQuote2 :
        LET read == DecodeBidQuote2(EncodeBidQuote2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote 2 Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuote2Message ==
    \A message \in CheckedQuote2Message :
        LET read == DecodeQuote2Message(EncodeQuote2Message(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice9 ==
    \A message \in CheckedPrice9 :
        LET read == DecodePrice9(EncodePrice9(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity5 ==
    \A message \in CheckedQuoteQuantity5 :
        LET read == DecodeQuoteQuantity5(EncodeQuoteQuantity5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ask Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripAskQuote3 ==
    \A message \in CheckedAskQuote3 :
        LET read == DecodeAskQuote3(EncodeAskQuote3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice10 ==
    \A message \in CheckedPrice10 :
        LET read == DecodePrice10(EncodePrice10(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity6 ==
    \A message \in CheckedQuoteQuantity6 :
        LET read == DecodeQuoteQuantity6(EncodeQuoteQuantity6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bid Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripBidQuote3 ==
    \A message \in CheckedBidQuote3 :
        LET read == DecodeBidQuote3(EncodeBidQuote3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote 3 Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuote3Message ==
    \A message \in CheckedQuote3Message :
        LET read == DecodeQuote3Message(EncodeQuote3Message(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice11 ==
    \A message \in CheckedPrice11 :
        LET read == DecodePrice11(EncodePrice11(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity7 ==
    \A message \in CheckedQuoteQuantity7 :
        LET read == DecodeQuoteQuantity7(EncodeQuoteQuantity7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ask Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripAskQuote4 ==
    \A message \in CheckedAskQuote4 :
        LET read == DecodeAskQuote4(EncodeAskQuote4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice12 ==
    \A message \in CheckedPrice12 :
        LET read == DecodePrice12(EncodePrice12(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity8 ==
    \A message \in CheckedQuoteQuantity8 :
        LET read == DecodeQuoteQuantity8(EncodeQuoteQuantity8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bid Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripBidQuote4 ==
    \A message \in CheckedBidQuote4 :
        LET read == DecodeBidQuote4(EncodeBidQuote4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote 4 Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuote4Message ==
    \A message \in CheckedQuote4Message :
        LET read == DecodeQuote4Message(EncodeQuote4Message(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice13 ==
    \A message \in CheckedPrice13 :
        LET read == DecodePrice13(EncodePrice13(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity9 ==
    \A message \in CheckedQuoteQuantity9 :
        LET read == DecodeQuoteQuantity9(EncodeQuoteQuantity9(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ask Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripAskQuote5 ==
    \A message \in CheckedAskQuote5 :
        LET read == DecodeAskQuote5(EncodeAskQuote5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice14 ==
    \A message \in CheckedPrice14 :
        LET read == DecodePrice14(EncodePrice14(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity10 ==
    \A message \in CheckedQuoteQuantity10 :
        LET read == DecodeQuoteQuantity10(EncodeQuoteQuantity10(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bid Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripBidQuote5 ==
    \A message \in CheckedBidQuote5 :
        LET read == DecodeBidQuote5(EncodeBidQuote5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote 5 Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuote5Message ==
    \A message \in CheckedQuote5Message :
        LET read == DecodeQuote5Message(EncodeQuote5Message(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice15 ==
    \A message \in CheckedPrice15 :
        LET read == DecodePrice15(EncodePrice15(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity11 ==
    \A message \in CheckedQuoteQuantity11 :
        LET read == DecodeQuoteQuantity11(EncodeQuoteQuantity11(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ask Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripAskQuote6 ==
    \A message \in CheckedAskQuote6 :
        LET read == DecodeAskQuote6(EncodeAskQuote6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice16 ==
    \A message \in CheckedPrice16 :
        LET read == DecodePrice16(EncodePrice16(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity12 ==
    \A message \in CheckedQuoteQuantity12 :
        LET read == DecodeQuoteQuantity12(EncodeQuoteQuantity12(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bid Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripBidQuote6 ==
    \A message \in CheckedBidQuote6 :
        LET read == DecodeBidQuote6(EncodeBidQuote6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote 6 Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuote6Message ==
    \A message \in CheckedQuote6Message :
        LET read == DecodeQuote6Message(EncodeQuote6Message(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice17 ==
    \A message \in CheckedPrice17 :
        LET read == DecodePrice17(EncodePrice17(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity13 ==
    \A message \in CheckedQuoteQuantity13 :
        LET read == DecodeQuoteQuantity13(EncodeQuoteQuantity13(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ask Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripAskQuote7 ==
    \A message \in CheckedAskQuote7 :
        LET read == DecodeAskQuote7(EncodeAskQuote7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice18 ==
    \A message \in CheckedPrice18 :
        LET read == DecodePrice18(EncodePrice18(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity14 ==
    \A message \in CheckedQuoteQuantity14 :
        LET read == DecodeQuoteQuantity14(EncodeQuoteQuantity14(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bid Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripBidQuote7 ==
    \A message \in CheckedBidQuote7 :
        LET read == DecodeBidQuote7(EncodeBidQuote7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote 7 Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuote7Message ==
    \A message \in CheckedQuote7Message :
        LET read == DecodeQuote7Message(EncodeQuote7Message(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice19 ==
    \A message \in CheckedPrice19 :
        LET read == DecodePrice19(EncodePrice19(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity15 ==
    \A message \in CheckedQuoteQuantity15 :
        LET read == DecodeQuoteQuantity15(EncodeQuoteQuantity15(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ask Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripAskQuote8 ==
    \A message \in CheckedAskQuote8 :
        LET read == DecodeAskQuote8(EncodeAskQuote8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice20 ==
    \A message \in CheckedPrice20 :
        LET read == DecodePrice20(EncodePrice20(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity16 ==
    \A message \in CheckedQuoteQuantity16 :
        LET read == DecodeQuoteQuantity16(EncodeQuoteQuantity16(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bid Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripBidQuote8 ==
    \A message \in CheckedBidQuote8 :
        LET read == DecodeBidQuote8(EncodeBidQuote8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote 8 Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuote8Message ==
    \A message \in CheckedQuote8Message :
        LET read == DecodeQuote8Message(EncodeQuote8Message(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice21 ==
    \A message \in CheckedPrice21 :
        LET read == DecodePrice21(EncodePrice21(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity17 ==
    \A message \in CheckedQuoteQuantity17 :
        LET read == DecodeQuoteQuantity17(EncodeQuoteQuantity17(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ask Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripAskQuote9 ==
    \A message \in CheckedAskQuote9 :
        LET read == DecodeAskQuote9(EncodeAskQuote9(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice22 ==
    \A message \in CheckedPrice22 :
        LET read == DecodePrice22(EncodePrice22(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity18 ==
    \A message \in CheckedQuoteQuantity18 :
        LET read == DecodeQuoteQuantity18(EncodeQuoteQuantity18(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bid Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripBidQuote9 ==
    \A message \in CheckedBidQuote9 :
        LET read == DecodeBidQuote9(EncodeBidQuote9(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote 9 Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuote9Message ==
    \A message \in CheckedQuote9Message :
        LET read == DecodeQuote9Message(EncodeQuote9Message(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice23 ==
    \A message \in CheckedPrice23 :
        LET read == DecodePrice23(EncodePrice23(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity19 ==
    \A message \in CheckedQuoteQuantity19 :
        LET read == DecodeQuoteQuantity19(EncodeQuoteQuantity19(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ask Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripAskQuote10 ==
    \A message \in CheckedAskQuote10 :
        LET read == DecodeAskQuote10(EncodeAskQuote10(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price decodes back to what was encoded, and leaves nothing over *)
RoundTripPrice24 ==
    \A message \in CheckedPrice24 :
        LET read == DecodePrice24(EncodePrice24(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity20 ==
    \A message \in CheckedQuoteQuantity20 :
        LET read == DecodeQuoteQuantity20(EncodeQuoteQuantity20(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bid Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripBidQuote10 ==
    \A message \in CheckedBidQuote10 :
        LET read == DecodeBidQuote10(EncodeBidQuote10(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote 10 Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuote10Message ==
    \A message \in CheckedQuote10Message :
        LET read == DecodeQuote10Message(EncodeQuote10Message(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity21 ==
    \A message \in CheckedQuoteQuantity21 :
        LET read == DecodeQuoteQuantity21(EncodeQuoteQuantity21(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sell Order decodes back to what was encoded, and leaves nothing over *)
RoundTripSellOrder ==
    \A message \in CheckedSellOrder :
        LET read == DecodeSellOrder(EncodeSellOrder(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity22 ==
    \A message \in CheckedQuoteQuantity22 :
        LET read == DecodeQuoteQuantity22(EncodeQuoteQuantity22(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Buy Order decodes back to what was encoded, and leaves nothing over *)
RoundTripBuyOrder ==
    \A message \in CheckedBuyOrder :
        LET read == DecodeBuyOrder(EncodeBuyOrder(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketOrderMessage ==
    \A message \in CheckedMarketOrderMessage :
        LET read == DecodeMarketOrderMessage(EncodeMarketOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity23 ==
    \A message \in CheckedQuoteQuantity23 :
        LET read == DecodeQuoteQuantity23(EncodeQuoteQuantity23(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Over Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripOverQuote ==
    \A message \in CheckedOverQuote :
        LET read == DecodeOverQuote(EncodeOverQuote(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteQuantity24 ==
    \A message \in CheckedQuoteQuantity24 :
        LET read == DecodeQuoteQuantity24(EncodeQuoteQuantity24(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Under Quote decodes back to what was encoded, and leaves nothing over *)
RoundTripUnderQuote ==
    \A message \in CheckedUnderQuote :
        LET read == DecodeUnderQuote(EncodeUnderQuote(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Over Under Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOverUnderMessage ==
    \A message \in CheckedOverUnderMessage :
        LET read == DecodeOverUnderMessage(EncodeOverUnderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Volume decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingVolume ==
    \A message \in CheckedTradingVolume :
        LET read == DecodeTradingVolume(EncodeTradingVolume(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Volume Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingVolumeMessage ==
    \A message \in CheckedTradingVolumeMessage :
        LET read == DecodeTradingVolumeMessage(EncodeTradingVolumeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Turnover In Yen Value decodes back to what was encoded, and leaves nothing over *)
RoundTripTurnoverInYenValue ==
    \A message \in CheckedTurnoverInYenValue :
        LET read == DecodeTurnoverInYenValue(EncodeTurnoverInYenValue(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Turnover Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTurnoverMessage ==
    \A message \in CheckedTurnoverMessage :
        LET read == DecodeTurnoverMessage(EncodeTurnoverMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every All Day Vwap decodes back to what was encoded, and leaves nothing over *)
RoundTripAllDayVwap ==
    \A message \in CheckedAllDayVwap :
        LET read == DecodeAllDayVwap(EncodeAllDayVwap(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Current Session Vwap decodes back to what was encoded, and leaves nothing over *)
RoundTripCurrentSessionVwap ==
    \A message \in CheckedCurrentSessionVwap :
        LET read == DecodeCurrentSessionVwap(EncodeCurrentSessionVwap(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Vwap Message decodes back to what was encoded, and leaves nothing over *)
RoundTripVwapMessage ==
    \A message \in CheckedVwapMessage :
        LET read == DecodeVwapMessage(EncodeVwapMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Parity Estimated Price decodes back to what was encoded, and leaves nothing over *)
RoundTripParityEstimatedPrice ==
    \A message \in CheckedParityEstimatedPrice :
        LET read == DecodeParityEstimatedPrice(EncodeParityEstimatedPrice(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Parity Message decodes back to what was encoded, and leaves nothing over *)
RoundTripParityMessage ==
    \A message \in CheckedParityMessage :
        LET read == DecodeParityMessage(EncodeParityMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Direct Yield decodes back to what was encoded, and leaves nothing over *)
RoundTripDirectYield ==
    \A message \in CheckedDirectYield :
        LET read == DecodeDirectYield(EncodeDirectYield(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Final Yield decodes back to what was encoded, and leaves nothing over *)
RoundTripFinalYield ==
    \A message \in CheckedFinalYield :
        LET read == DecodeFinalYield(EncodeFinalYield(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Yield Message decodes back to what was encoded, and leaves nothing over *)
RoundTripYieldMessage ==
    \A message \in CheckedYieldMessage :
        LET read == DecodeYieldMessage(EncodeYieldMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Control Message decodes back to what was encoded, and leaves nothing over *)
RoundTripControlMessage ==
    \A message \in CheckedControlMessage :
        LET read == DecodeControlMessage(EncodeControlMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Tag Information decodes back to what was encoded, and leaves nothing over *)
RoundTripTagInformation ==
    \A message \in CheckedTagInformation :
        LET read == DecodeTagInformation(EncodeTagInformation(message))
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

(* A Issue Code is selected by the Issue Classification Large Classification it is written under *)
SelectsIssueCode ==
    \A message \in CheckedIssueCode :
        LET sent == EncodeIssueCode(message)
            read == DecodeIssueCode(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Payload is selected by the Tag ID it is written under *)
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

(* Message Serial No laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageSerialNo ==
    << [ value |-> [ multicastGroupNumber |-> Placed(1, 3),
                     sequenceNumber       |-> Placed(4, 8) ],
         sent  |-> Placed(1, 11) ] >>

(* Message Serial No writes every byte where the model places it, and reads it from there *)
LayoutMessageSerialNo ==
    \A at \in DOMAIN LaidMessageSerialNo :
        LET laid == LaidMessageSerialNo[at]
            read == DecodeMessageSerialNo(laid.sent)
        IN  /\ EncodeMessageSerialNo(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Type laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageType ==
    << [ value |-> [ messageTypeLargeClassification  |-> 1,
                     messageTypeMediumClassification |-> Placed(2, 2) ],
         sent  |-> <<1>> \o Placed(2, 2) ] >>

(* Message Type writes every byte where the model places it, and reads it from there *)
LayoutMessageType ==
    \A at \in DOMAIN LaidMessageType :
        LET laid == LaidMessageType[at]
            read == DecodeMessageType(laid.sent)
        IN  /\ EncodeMessageType(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Stock Issue Code laid out: what each field holds, and the bytes the model sends it as *)
LaidStockIssueCode ==
    << [ value |-> [ stockSpace          |-> Placed(1, 7),
                     stockProperNameCode |-> Placed(8, 4),
                     stockReservedCode   |-> Placed(12, 1) ],
         sent  |-> Placed(1, 12) ] >>

(* Stock Issue Code writes every byte where the model places it, and reads it from there *)
LayoutStockIssueCode ==
    \A at \in DOMAIN LaidStockIssueCode :
        LET laid == LaidStockIssueCode[at]
            read == DecodeStockIssueCode(laid.sent)
        IN  /\ EncodeStockIssueCode(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* CB Issue Code laid out: what each field holds, and the bytes the model sends it as *)
LaidCbIssueCode ==
    << [ value |-> [ cbSpace          |-> Placed(1, 3),
                     cbReservedCode   |-> Placed(4, 1),
                     timeSymbol       |-> Placed(5, 4),
                     cbProperNameCode |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* CB Issue Code writes every byte where the model places it, and reads it from there *)
LayoutCbIssueCode ==
    \A at \in DOMAIN LaidCbIssueCode :
        LET laid == LaidCbIssueCode[at]
            read == DecodeCbIssueCode(laid.sent)
        IN  /\ EncodeCbIssueCode(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Blank Issue Code laid out: what each field holds, and the bytes the model sends it as *)
LaidBlankIssueCode ==
    << [ value |-> [ blankIssueCode |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Blank Issue Code writes every byte where the model places it, and reads it from there *)
LayoutBlankIssueCode ==
    \A at \in DOMAIN LaidBlankIssueCode :
        LET laid == LaidBlankIssueCode[at]
            read == DecodeBlankIssueCode(laid.sent)
        IN  /\ EncodeBlankIssueCode(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Other Issue Code laid out: what each field holds, and the bytes the model sends it as *)
LaidOtherIssueCode ==
    << [ value |-> [ otherIssueCode |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Other Issue Code writes every byte where the model places it, and reads it from there *)
LayoutOtherIssueCode ==
    \A at \in DOMAIN LaidOtherIssueCode :
        LET laid == LaidOtherIssueCode[at]
            read == DecodeOtherIssueCode(laid.sent)
        IN  /\ EncodeOtherIssueCode(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Service Header laid out: what each field holds, and the bytes the model sends it as *)
LaidServiceHeader ==
    LET first ==
            [ messageLength                           |-> Placed(1, 6),
              messageSerialNo                         |-> LaidMessageSerialNo[1].value,
              messageType                             |-> LaidMessageType[1].value,
              exchangeCode                            |-> Placed(21, 1),
              sessionDistinction                      |-> Placed(22, 2),
              issueClassificationMediumClassification |-> Placed(26, 2),
              issueCode                               |-> [tag |-> StockIssueCodeCode, body |-> LaidStockIssueCode[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 6) \o LaidMessageSerialNo[1].sent \o LaidMessageType[1].sent \o Placed(21, 3) \o <<48, 49>> \o Placed(26, 2) \o LaidStockIssueCode[1].sent ],
       [ value |-> [first EXCEPT !.issueCode = [tag |-> CbIssueCodeCode, body |-> LaidCbIssueCode[1].value]],
         sent  |-> Placed(1, 6) \o LaidMessageSerialNo[1].sent \o LaidMessageType[1].sent \o Placed(21, 3) \o <<48, 50>> \o Placed(26, 2) \o LaidCbIssueCode[1].sent ],
       [ value |-> [first EXCEPT !.issueCode = [tag |-> BlankIssueCodeCode, body |-> LaidBlankIssueCode[1].value]],
         sent  |-> Placed(1, 6) \o LaidMessageSerialNo[1].sent \o LaidMessageType[1].sent \o Placed(21, 3) \o <<32, 32>> \o Placed(26, 2) \o LaidBlankIssueCode[1].sent ],
       [ value |-> [first EXCEPT !.issueCode = [tag |-> 6169, body |-> LaidOtherIssueCode[1].value]],
         sent  |-> Placed(1, 6) \o LaidMessageSerialNo[1].sent \o LaidMessageType[1].sent \o Placed(21, 3) \o <<24, 25>> \o Placed(26, 2) \o LaidOtherIssueCode[1].sent ] >>

(* Service Header writes every byte where the model places it, and reads it from there *)
LayoutServiceHeader ==
    \A at \in DOMAIN LaidServiceHeader :
        LET laid == LaidServiceHeader[at]
            read == DecodeServiceHeader(laid.sent)
        IN  /\ EncodeServiceHeader(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Update No Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUpdateNoMessage ==
    << [ value |-> [ updateNo |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Update No Message writes every byte where the model places it, and reads it from there *)
LayoutUpdateNoMessage ==
    \A at \in DOMAIN LaidUpdateNoMessage :
        LET laid == LaidUpdateNoMessage[at]
            read == DecodeUpdateNoMessage(laid.sent)
        IN  /\ EncodeUpdateNoMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Status Information laid out: what each field holds, and the bytes the model sends it as *)
LaidStatusInformation ==
    << [ value |-> [ issueStatus                |-> Placed(1, 2),
                     statusFlag                 |-> Placed(3, 2),
                     shortSellingRegulationFlag |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Status Information writes every byte where the model places it, and reads it from there *)
LayoutStatusInformation ==
    \A at \in DOMAIN LaidStatusInformation :
        LET laid == LaidStatusInformation[at]
            read == DecodeStatusInformation(laid.sent)
        IN  /\ EncodeStatusInformation(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Status Information Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStatusInformationMessage ==
    << [ value |-> [ reserved2         |-> Placed(1, 2),
                     changeFlag        |-> Placed(3, 1),
                     statusInformation |-> LaidStatusInformation[1].value,
                     preciseTime       |-> Placed(9, 12),
                     reserved4         |-> Placed(21, 4) ],
         sent  |-> Placed(1, 3) \o LaidStatusInformation[1].sent \o Placed(9, 16) ] >>

(* Status Information Message writes every byte where the model places it, and reads it from there *)
LayoutStatusInformationMessage ==
    \A at \in DOMAIN LaidStatusInformationMessage :
        LET laid == LaidStatusInformationMessage[at]
            read == DecodeStatusInformationMessage(laid.sent)
        IN  /\ EncodeStatusInformationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice ==
    \A at \in DOMAIN LaidPrice :
        LET laid == LaidPrice[at]
            read == DecodePrice(laid.sent)
        IN  /\ EncodePrice(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Open laid out: what each field holds, and the bytes the model sends it as *)
LaidOpen ==
    << [ value |-> [ price      |-> LaidPrice[1].value,
                     time       |-> Placed(17, 6),
                     changeFlag |-> Placed(23, 1) ],
         sent  |-> LaidPrice[1].sent \o Placed(17, 7) ] >>

(* Open writes every byte where the model places it, and reads it from there *)
LayoutOpen ==
    \A at \in DOMAIN LaidOpen :
        LET laid == LaidOpen[at]
            read == DecodeOpen(laid.sent)
        IN  /\ EncodeOpen(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice2 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice2 ==
    \A at \in DOMAIN LaidPrice2 :
        LET laid == LaidPrice2[at]
            read == DecodePrice2(laid.sent)
        IN  /\ EncodePrice2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* High laid out: what each field holds, and the bytes the model sends it as *)
LaidHigh ==
    << [ value |-> [ limitUpFlag |-> Placed(1, 1),
                     price       |-> LaidPrice2[1].value,
                     time        |-> Placed(18, 6),
                     changeFlag  |-> Placed(24, 1) ],
         sent  |-> Placed(1, 1) \o LaidPrice2[1].sent \o Placed(18, 7) ] >>

(* High writes every byte where the model places it, and reads it from there *)
LayoutHigh ==
    \A at \in DOMAIN LaidHigh :
        LET laid == LaidHigh[at]
            read == DecodeHigh(laid.sent)
        IN  /\ EncodeHigh(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice3 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice3 ==
    \A at \in DOMAIN LaidPrice3 :
        LET laid == LaidPrice3[at]
            read == DecodePrice3(laid.sent)
        IN  /\ EncodePrice3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Low laid out: what each field holds, and the bytes the model sends it as *)
LaidLow ==
    << [ value |-> [ limitDownFlag |-> Placed(1, 1),
                     price         |-> LaidPrice3[1].value,
                     time          |-> Placed(18, 6),
                     changeFlag    |-> Placed(24, 1) ],
         sent  |-> Placed(1, 1) \o LaidPrice3[1].sent \o Placed(18, 7) ] >>

(* Low writes every byte where the model places it, and reads it from there *)
LayoutLow ==
    \A at \in DOMAIN LaidLow :
        LET laid == LaidLow[at]
            read == DecodeLow(laid.sent)
        IN  /\ EncodeLow(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice4 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice4 ==
    \A at \in DOMAIN LaidPrice4 :
        LET laid == LaidPrice4[at]
            read == DecodePrice4(laid.sent)
        IN  /\ EncodePrice4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Current laid out: what each field holds, and the bytes the model sends it as *)
LaidCurrent ==
    << [ value |-> [ price                 |-> LaidPrice4[1].value,
                     preciseTime           |-> Placed(17, 12),
                     currentChangeFlag     |-> Placed(29, 1),
                     stqReferencePointFlag |-> Placed(30, 1),
                     reserved1             |-> Placed(31, 1),
                     closingPriceInputFlag |-> Placed(32, 1) ],
         sent  |-> LaidPrice4[1].sent \o Placed(17, 16) ] >>

(* Current writes every byte where the model places it, and reads it from there *)
LayoutCurrent ==
    \A at \in DOMAIN LaidCurrent :
        LET laid == LaidCurrent[at]
            read == DecodeCurrent(laid.sent)
        IN  /\ EncodeCurrent(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Open High Low And Current Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOpenHighLowAndCurrentPriceMessage ==
    << [ value |-> [ reserved2 |-> Placed(1, 2),
                     open      |-> LaidOpen[1].value,
                     high      |-> LaidHigh[1].value,
                     low       |-> LaidLow[1].value,
                     current   |-> LaidCurrent[1].value ],
         sent  |-> Placed(1, 2) \o LaidOpen[1].sent \o LaidHigh[1].sent \o LaidLow[1].sent \o LaidCurrent[1].sent ] >>

(* Open High Low And Current Price Message writes every byte where the model places it, and reads it from there *)
LayoutOpenHighLowAndCurrentPriceMessage ==
    \A at \in DOMAIN LaidOpenHighLowAndCurrentPriceMessage :
        LET laid == LaidOpenHighLowAndCurrentPriceMessage[at]
            read == DecodeOpenHighLowAndCurrentPriceMessage(laid.sent)
        IN  /\ EncodeOpenHighLowAndCurrentPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice5 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice5 ==
    \A at \in DOMAIN LaidPrice5 :
        LET laid == LaidPrice5[at]
            read == DecodePrice5(laid.sent)
        IN  /\ EncodePrice5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity ==
    \A at \in DOMAIN LaidQuoteQuantity :
        LET laid == LaidQuoteQuantity[at]
            read == DecodeQuoteQuantity(laid.sent)
        IN  /\ EncodeQuoteQuantity(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ask Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidAskQuote ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     price         |-> LaidPrice5[1].value,
                     preciseTime   |-> Placed(18, 12),
                     quoteFlag     |-> Placed(30, 1),
                     quoteQuantity |-> LaidQuoteQuantity[1].value ],
         sent  |-> Placed(1, 1) \o LaidPrice5[1].sent \o Placed(18, 13) \o LaidQuoteQuantity[1].sent ] >>

(* Ask Quote writes every byte where the model places it, and reads it from there *)
LayoutAskQuote ==
    \A at \in DOMAIN LaidAskQuote :
        LET laid == LaidAskQuote[at]
            read == DecodeAskQuote(laid.sent)
        IN  /\ EncodeAskQuote(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice6 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice6 ==
    \A at \in DOMAIN LaidPrice6 :
        LET laid == LaidPrice6[at]
            read == DecodePrice6(laid.sent)
        IN  /\ EncodePrice6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity2 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity2 ==
    \A at \in DOMAIN LaidQuoteQuantity2 :
        LET laid == LaidQuoteQuantity2[at]
            read == DecodeQuoteQuantity2(laid.sent)
        IN  /\ EncodeQuoteQuantity2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bid Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidBidQuote ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     price         |-> LaidPrice6[1].value,
                     preciseTime   |-> Placed(18, 12),
                     quoteFlag     |-> Placed(30, 1),
                     quoteQuantity |-> LaidQuoteQuantity2[1].value ],
         sent  |-> Placed(1, 1) \o LaidPrice6[1].sent \o Placed(18, 13) \o LaidQuoteQuantity2[1].sent ] >>

(* Bid Quote writes every byte where the model places it, and reads it from there *)
LayoutBidQuote ==
    \A at \in DOMAIN LaidBidQuote :
        LET laid == LaidBidQuote[at]
            read == DecodeBidQuote(laid.sent)
        IN  /\ EncodeBidQuote(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote 1 Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuote1Message ==
    << [ value |-> [ reserved2 |-> Placed(1, 2),
                     askQuote  |-> LaidAskQuote[1].value,
                     bidQuote  |-> LaidBidQuote[1].value ],
         sent  |-> Placed(1, 2) \o LaidAskQuote[1].sent \o LaidBidQuote[1].sent ] >>

(* Quote 1 Message writes every byte where the model places it, and reads it from there *)
LayoutQuote1Message ==
    \A at \in DOMAIN LaidQuote1Message :
        LET laid == LaidQuote1Message[at]
            read == DecodeQuote1Message(laid.sent)
        IN  /\ EncodeQuote1Message(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice7 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice7 ==
    \A at \in DOMAIN LaidPrice7 :
        LET laid == LaidPrice7[at]
            read == DecodePrice7(laid.sent)
        IN  /\ EncodePrice7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity3 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity3 ==
    \A at \in DOMAIN LaidQuoteQuantity3 :
        LET laid == LaidQuoteQuantity3[at]
            read == DecodeQuoteQuantity3(laid.sent)
        IN  /\ EncodeQuoteQuantity3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ask Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidAskQuote2 ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     price         |-> LaidPrice7[1].value,
                     preciseTime   |-> Placed(18, 12),
                     quoteFlag     |-> Placed(30, 1),
                     quoteQuantity |-> LaidQuoteQuantity3[1].value ],
         sent  |-> Placed(1, 1) \o LaidPrice7[1].sent \o Placed(18, 13) \o LaidQuoteQuantity3[1].sent ] >>

(* Ask Quote writes every byte where the model places it, and reads it from there *)
LayoutAskQuote2 ==
    \A at \in DOMAIN LaidAskQuote2 :
        LET laid == LaidAskQuote2[at]
            read == DecodeAskQuote2(laid.sent)
        IN  /\ EncodeAskQuote2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice8 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice8 ==
    \A at \in DOMAIN LaidPrice8 :
        LET laid == LaidPrice8[at]
            read == DecodePrice8(laid.sent)
        IN  /\ EncodePrice8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity4 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity4 ==
    \A at \in DOMAIN LaidQuoteQuantity4 :
        LET laid == LaidQuoteQuantity4[at]
            read == DecodeQuoteQuantity4(laid.sent)
        IN  /\ EncodeQuoteQuantity4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bid Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidBidQuote2 ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     price         |-> LaidPrice8[1].value,
                     preciseTime   |-> Placed(18, 12),
                     quoteFlag     |-> Placed(30, 1),
                     quoteQuantity |-> LaidQuoteQuantity4[1].value ],
         sent  |-> Placed(1, 1) \o LaidPrice8[1].sent \o Placed(18, 13) \o LaidQuoteQuantity4[1].sent ] >>

(* Bid Quote writes every byte where the model places it, and reads it from there *)
LayoutBidQuote2 ==
    \A at \in DOMAIN LaidBidQuote2 :
        LET laid == LaidBidQuote2[at]
            read == DecodeBidQuote2(laid.sent)
        IN  /\ EncodeBidQuote2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote 2 Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuote2Message ==
    << [ value |-> [ reserved2 |-> Placed(1, 2),
                     askQuote  |-> LaidAskQuote2[1].value,
                     bidQuote  |-> LaidBidQuote2[1].value ],
         sent  |-> Placed(1, 2) \o LaidAskQuote2[1].sent \o LaidBidQuote2[1].sent ] >>

(* Quote 2 Message writes every byte where the model places it, and reads it from there *)
LayoutQuote2Message ==
    \A at \in DOMAIN LaidQuote2Message :
        LET laid == LaidQuote2Message[at]
            read == DecodeQuote2Message(laid.sent)
        IN  /\ EncodeQuote2Message(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice9 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice9 ==
    \A at \in DOMAIN LaidPrice9 :
        LET laid == LaidPrice9[at]
            read == DecodePrice9(laid.sent)
        IN  /\ EncodePrice9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity5 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity5 ==
    \A at \in DOMAIN LaidQuoteQuantity5 :
        LET laid == LaidQuoteQuantity5[at]
            read == DecodeQuoteQuantity5(laid.sent)
        IN  /\ EncodeQuoteQuantity5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ask Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidAskQuote3 ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     price         |-> LaidPrice9[1].value,
                     preciseTime   |-> Placed(18, 12),
                     quoteFlag     |-> Placed(30, 1),
                     quoteQuantity |-> LaidQuoteQuantity5[1].value ],
         sent  |-> Placed(1, 1) \o LaidPrice9[1].sent \o Placed(18, 13) \o LaidQuoteQuantity5[1].sent ] >>

(* Ask Quote writes every byte where the model places it, and reads it from there *)
LayoutAskQuote3 ==
    \A at \in DOMAIN LaidAskQuote3 :
        LET laid == LaidAskQuote3[at]
            read == DecodeAskQuote3(laid.sent)
        IN  /\ EncodeAskQuote3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice10 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice10 ==
    \A at \in DOMAIN LaidPrice10 :
        LET laid == LaidPrice10[at]
            read == DecodePrice10(laid.sent)
        IN  /\ EncodePrice10(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity6 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity6 ==
    \A at \in DOMAIN LaidQuoteQuantity6 :
        LET laid == LaidQuoteQuantity6[at]
            read == DecodeQuoteQuantity6(laid.sent)
        IN  /\ EncodeQuoteQuantity6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bid Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidBidQuote3 ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     price         |-> LaidPrice10[1].value,
                     preciseTime   |-> Placed(18, 12),
                     quoteFlag     |-> Placed(30, 1),
                     quoteQuantity |-> LaidQuoteQuantity6[1].value ],
         sent  |-> Placed(1, 1) \o LaidPrice10[1].sent \o Placed(18, 13) \o LaidQuoteQuantity6[1].sent ] >>

(* Bid Quote writes every byte where the model places it, and reads it from there *)
LayoutBidQuote3 ==
    \A at \in DOMAIN LaidBidQuote3 :
        LET laid == LaidBidQuote3[at]
            read == DecodeBidQuote3(laid.sent)
        IN  /\ EncodeBidQuote3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote 3 Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuote3Message ==
    << [ value |-> [ reserved2 |-> Placed(1, 2),
                     askQuote  |-> LaidAskQuote3[1].value,
                     bidQuote  |-> LaidBidQuote3[1].value ],
         sent  |-> Placed(1, 2) \o LaidAskQuote3[1].sent \o LaidBidQuote3[1].sent ] >>

(* Quote 3 Message writes every byte where the model places it, and reads it from there *)
LayoutQuote3Message ==
    \A at \in DOMAIN LaidQuote3Message :
        LET laid == LaidQuote3Message[at]
            read == DecodeQuote3Message(laid.sent)
        IN  /\ EncodeQuote3Message(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice11 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice11 ==
    \A at \in DOMAIN LaidPrice11 :
        LET laid == LaidPrice11[at]
            read == DecodePrice11(laid.sent)
        IN  /\ EncodePrice11(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity7 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity7 ==
    \A at \in DOMAIN LaidQuoteQuantity7 :
        LET laid == LaidQuoteQuantity7[at]
            read == DecodeQuoteQuantity7(laid.sent)
        IN  /\ EncodeQuoteQuantity7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ask Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidAskQuote4 ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     price         |-> LaidPrice11[1].value,
                     preciseTime   |-> Placed(18, 12),
                     quoteFlag     |-> Placed(30, 1),
                     quoteQuantity |-> LaidQuoteQuantity7[1].value ],
         sent  |-> Placed(1, 1) \o LaidPrice11[1].sent \o Placed(18, 13) \o LaidQuoteQuantity7[1].sent ] >>

(* Ask Quote writes every byte where the model places it, and reads it from there *)
LayoutAskQuote4 ==
    \A at \in DOMAIN LaidAskQuote4 :
        LET laid == LaidAskQuote4[at]
            read == DecodeAskQuote4(laid.sent)
        IN  /\ EncodeAskQuote4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice12 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice12 ==
    \A at \in DOMAIN LaidPrice12 :
        LET laid == LaidPrice12[at]
            read == DecodePrice12(laid.sent)
        IN  /\ EncodePrice12(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity8 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity8 ==
    \A at \in DOMAIN LaidQuoteQuantity8 :
        LET laid == LaidQuoteQuantity8[at]
            read == DecodeQuoteQuantity8(laid.sent)
        IN  /\ EncodeQuoteQuantity8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bid Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidBidQuote4 ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     price         |-> LaidPrice12[1].value,
                     preciseTime   |-> Placed(18, 12),
                     quoteFlag     |-> Placed(30, 1),
                     quoteQuantity |-> LaidQuoteQuantity8[1].value ],
         sent  |-> Placed(1, 1) \o LaidPrice12[1].sent \o Placed(18, 13) \o LaidQuoteQuantity8[1].sent ] >>

(* Bid Quote writes every byte where the model places it, and reads it from there *)
LayoutBidQuote4 ==
    \A at \in DOMAIN LaidBidQuote4 :
        LET laid == LaidBidQuote4[at]
            read == DecodeBidQuote4(laid.sent)
        IN  /\ EncodeBidQuote4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote 4 Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuote4Message ==
    << [ value |-> [ reserved2 |-> Placed(1, 2),
                     askQuote  |-> LaidAskQuote4[1].value,
                     bidQuote  |-> LaidBidQuote4[1].value ],
         sent  |-> Placed(1, 2) \o LaidAskQuote4[1].sent \o LaidBidQuote4[1].sent ] >>

(* Quote 4 Message writes every byte where the model places it, and reads it from there *)
LayoutQuote4Message ==
    \A at \in DOMAIN LaidQuote4Message :
        LET laid == LaidQuote4Message[at]
            read == DecodeQuote4Message(laid.sent)
        IN  /\ EncodeQuote4Message(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice13 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice13 ==
    \A at \in DOMAIN LaidPrice13 :
        LET laid == LaidPrice13[at]
            read == DecodePrice13(laid.sent)
        IN  /\ EncodePrice13(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity9 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity9 ==
    \A at \in DOMAIN LaidQuoteQuantity9 :
        LET laid == LaidQuoteQuantity9[at]
            read == DecodeQuoteQuantity9(laid.sent)
        IN  /\ EncodeQuoteQuantity9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ask Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidAskQuote5 ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     price         |-> LaidPrice13[1].value,
                     preciseTime   |-> Placed(18, 12),
                     quoteFlag     |-> Placed(30, 1),
                     quoteQuantity |-> LaidQuoteQuantity9[1].value ],
         sent  |-> Placed(1, 1) \o LaidPrice13[1].sent \o Placed(18, 13) \o LaidQuoteQuantity9[1].sent ] >>

(* Ask Quote writes every byte where the model places it, and reads it from there *)
LayoutAskQuote5 ==
    \A at \in DOMAIN LaidAskQuote5 :
        LET laid == LaidAskQuote5[at]
            read == DecodeAskQuote5(laid.sent)
        IN  /\ EncodeAskQuote5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice14 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice14 ==
    \A at \in DOMAIN LaidPrice14 :
        LET laid == LaidPrice14[at]
            read == DecodePrice14(laid.sent)
        IN  /\ EncodePrice14(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity10 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity10 ==
    \A at \in DOMAIN LaidQuoteQuantity10 :
        LET laid == LaidQuoteQuantity10[at]
            read == DecodeQuoteQuantity10(laid.sent)
        IN  /\ EncodeQuoteQuantity10(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bid Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidBidQuote5 ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     price         |-> LaidPrice14[1].value,
                     preciseTime   |-> Placed(18, 12),
                     quoteFlag     |-> Placed(30, 1),
                     quoteQuantity |-> LaidQuoteQuantity10[1].value ],
         sent  |-> Placed(1, 1) \o LaidPrice14[1].sent \o Placed(18, 13) \o LaidQuoteQuantity10[1].sent ] >>

(* Bid Quote writes every byte where the model places it, and reads it from there *)
LayoutBidQuote5 ==
    \A at \in DOMAIN LaidBidQuote5 :
        LET laid == LaidBidQuote5[at]
            read == DecodeBidQuote5(laid.sent)
        IN  /\ EncodeBidQuote5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote 5 Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuote5Message ==
    << [ value |-> [ reserved2 |-> Placed(1, 2),
                     askQuote  |-> LaidAskQuote5[1].value,
                     bidQuote  |-> LaidBidQuote5[1].value ],
         sent  |-> Placed(1, 2) \o LaidAskQuote5[1].sent \o LaidBidQuote5[1].sent ] >>

(* Quote 5 Message writes every byte where the model places it, and reads it from there *)
LayoutQuote5Message ==
    \A at \in DOMAIN LaidQuote5Message :
        LET laid == LaidQuote5Message[at]
            read == DecodeQuote5Message(laid.sent)
        IN  /\ EncodeQuote5Message(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice15 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice15 ==
    \A at \in DOMAIN LaidPrice15 :
        LET laid == LaidPrice15[at]
            read == DecodePrice15(laid.sent)
        IN  /\ EncodePrice15(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity11 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity11 ==
    \A at \in DOMAIN LaidQuoteQuantity11 :
        LET laid == LaidQuoteQuantity11[at]
            read == DecodeQuoteQuantity11(laid.sent)
        IN  /\ EncodeQuoteQuantity11(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ask Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidAskQuote6 ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     price         |-> LaidPrice15[1].value,
                     preciseTime   |-> Placed(18, 12),
                     quoteFlag     |-> Placed(30, 1),
                     quoteQuantity |-> LaidQuoteQuantity11[1].value ],
         sent  |-> Placed(1, 1) \o LaidPrice15[1].sent \o Placed(18, 13) \o LaidQuoteQuantity11[1].sent ] >>

(* Ask Quote writes every byte where the model places it, and reads it from there *)
LayoutAskQuote6 ==
    \A at \in DOMAIN LaidAskQuote6 :
        LET laid == LaidAskQuote6[at]
            read == DecodeAskQuote6(laid.sent)
        IN  /\ EncodeAskQuote6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice16 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice16 ==
    \A at \in DOMAIN LaidPrice16 :
        LET laid == LaidPrice16[at]
            read == DecodePrice16(laid.sent)
        IN  /\ EncodePrice16(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity12 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity12 ==
    \A at \in DOMAIN LaidQuoteQuantity12 :
        LET laid == LaidQuoteQuantity12[at]
            read == DecodeQuoteQuantity12(laid.sent)
        IN  /\ EncodeQuoteQuantity12(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bid Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidBidQuote6 ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     price         |-> LaidPrice16[1].value,
                     preciseTime   |-> Placed(18, 12),
                     quoteFlag     |-> Placed(30, 1),
                     quoteQuantity |-> LaidQuoteQuantity12[1].value ],
         sent  |-> Placed(1, 1) \o LaidPrice16[1].sent \o Placed(18, 13) \o LaidQuoteQuantity12[1].sent ] >>

(* Bid Quote writes every byte where the model places it, and reads it from there *)
LayoutBidQuote6 ==
    \A at \in DOMAIN LaidBidQuote6 :
        LET laid == LaidBidQuote6[at]
            read == DecodeBidQuote6(laid.sent)
        IN  /\ EncodeBidQuote6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote 6 Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuote6Message ==
    << [ value |-> [ reserved2 |-> Placed(1, 2),
                     askQuote  |-> LaidAskQuote6[1].value,
                     bidQuote  |-> LaidBidQuote6[1].value ],
         sent  |-> Placed(1, 2) \o LaidAskQuote6[1].sent \o LaidBidQuote6[1].sent ] >>

(* Quote 6 Message writes every byte where the model places it, and reads it from there *)
LayoutQuote6Message ==
    \A at \in DOMAIN LaidQuote6Message :
        LET laid == LaidQuote6Message[at]
            read == DecodeQuote6Message(laid.sent)
        IN  /\ EncodeQuote6Message(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice17 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice17 ==
    \A at \in DOMAIN LaidPrice17 :
        LET laid == LaidPrice17[at]
            read == DecodePrice17(laid.sent)
        IN  /\ EncodePrice17(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity13 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity13 ==
    \A at \in DOMAIN LaidQuoteQuantity13 :
        LET laid == LaidQuoteQuantity13[at]
            read == DecodeQuoteQuantity13(laid.sent)
        IN  /\ EncodeQuoteQuantity13(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ask Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidAskQuote7 ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     price         |-> LaidPrice17[1].value,
                     preciseTime   |-> Placed(18, 12),
                     quoteFlag     |-> Placed(30, 1),
                     quoteQuantity |-> LaidQuoteQuantity13[1].value ],
         sent  |-> Placed(1, 1) \o LaidPrice17[1].sent \o Placed(18, 13) \o LaidQuoteQuantity13[1].sent ] >>

(* Ask Quote writes every byte where the model places it, and reads it from there *)
LayoutAskQuote7 ==
    \A at \in DOMAIN LaidAskQuote7 :
        LET laid == LaidAskQuote7[at]
            read == DecodeAskQuote7(laid.sent)
        IN  /\ EncodeAskQuote7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice18 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice18 ==
    \A at \in DOMAIN LaidPrice18 :
        LET laid == LaidPrice18[at]
            read == DecodePrice18(laid.sent)
        IN  /\ EncodePrice18(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity14 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity14 ==
    \A at \in DOMAIN LaidQuoteQuantity14 :
        LET laid == LaidQuoteQuantity14[at]
            read == DecodeQuoteQuantity14(laid.sent)
        IN  /\ EncodeQuoteQuantity14(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bid Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidBidQuote7 ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     price         |-> LaidPrice18[1].value,
                     preciseTime   |-> Placed(18, 12),
                     quoteFlag     |-> Placed(30, 1),
                     quoteQuantity |-> LaidQuoteQuantity14[1].value ],
         sent  |-> Placed(1, 1) \o LaidPrice18[1].sent \o Placed(18, 13) \o LaidQuoteQuantity14[1].sent ] >>

(* Bid Quote writes every byte where the model places it, and reads it from there *)
LayoutBidQuote7 ==
    \A at \in DOMAIN LaidBidQuote7 :
        LET laid == LaidBidQuote7[at]
            read == DecodeBidQuote7(laid.sent)
        IN  /\ EncodeBidQuote7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote 7 Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuote7Message ==
    << [ value |-> [ reserved2 |-> Placed(1, 2),
                     askQuote  |-> LaidAskQuote7[1].value,
                     bidQuote  |-> LaidBidQuote7[1].value ],
         sent  |-> Placed(1, 2) \o LaidAskQuote7[1].sent \o LaidBidQuote7[1].sent ] >>

(* Quote 7 Message writes every byte where the model places it, and reads it from there *)
LayoutQuote7Message ==
    \A at \in DOMAIN LaidQuote7Message :
        LET laid == LaidQuote7Message[at]
            read == DecodeQuote7Message(laid.sent)
        IN  /\ EncodeQuote7Message(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice19 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice19 ==
    \A at \in DOMAIN LaidPrice19 :
        LET laid == LaidPrice19[at]
            read == DecodePrice19(laid.sent)
        IN  /\ EncodePrice19(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity15 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity15 ==
    \A at \in DOMAIN LaidQuoteQuantity15 :
        LET laid == LaidQuoteQuantity15[at]
            read == DecodeQuoteQuantity15(laid.sent)
        IN  /\ EncodeQuoteQuantity15(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ask Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidAskQuote8 ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     price         |-> LaidPrice19[1].value,
                     preciseTime   |-> Placed(18, 12),
                     quoteFlag     |-> Placed(30, 1),
                     quoteQuantity |-> LaidQuoteQuantity15[1].value ],
         sent  |-> Placed(1, 1) \o LaidPrice19[1].sent \o Placed(18, 13) \o LaidQuoteQuantity15[1].sent ] >>

(* Ask Quote writes every byte where the model places it, and reads it from there *)
LayoutAskQuote8 ==
    \A at \in DOMAIN LaidAskQuote8 :
        LET laid == LaidAskQuote8[at]
            read == DecodeAskQuote8(laid.sent)
        IN  /\ EncodeAskQuote8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice20 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice20 ==
    \A at \in DOMAIN LaidPrice20 :
        LET laid == LaidPrice20[at]
            read == DecodePrice20(laid.sent)
        IN  /\ EncodePrice20(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity16 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity16 ==
    \A at \in DOMAIN LaidQuoteQuantity16 :
        LET laid == LaidQuoteQuantity16[at]
            read == DecodeQuoteQuantity16(laid.sent)
        IN  /\ EncodeQuoteQuantity16(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bid Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidBidQuote8 ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     price         |-> LaidPrice20[1].value,
                     preciseTime   |-> Placed(18, 12),
                     quoteFlag     |-> Placed(30, 1),
                     quoteQuantity |-> LaidQuoteQuantity16[1].value ],
         sent  |-> Placed(1, 1) \o LaidPrice20[1].sent \o Placed(18, 13) \o LaidQuoteQuantity16[1].sent ] >>

(* Bid Quote writes every byte where the model places it, and reads it from there *)
LayoutBidQuote8 ==
    \A at \in DOMAIN LaidBidQuote8 :
        LET laid == LaidBidQuote8[at]
            read == DecodeBidQuote8(laid.sent)
        IN  /\ EncodeBidQuote8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote 8 Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuote8Message ==
    << [ value |-> [ reserved2 |-> Placed(1, 2),
                     askQuote  |-> LaidAskQuote8[1].value,
                     bidQuote  |-> LaidBidQuote8[1].value ],
         sent  |-> Placed(1, 2) \o LaidAskQuote8[1].sent \o LaidBidQuote8[1].sent ] >>

(* Quote 8 Message writes every byte where the model places it, and reads it from there *)
LayoutQuote8Message ==
    \A at \in DOMAIN LaidQuote8Message :
        LET laid == LaidQuote8Message[at]
            read == DecodeQuote8Message(laid.sent)
        IN  /\ EncodeQuote8Message(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice21 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice21 ==
    \A at \in DOMAIN LaidPrice21 :
        LET laid == LaidPrice21[at]
            read == DecodePrice21(laid.sent)
        IN  /\ EncodePrice21(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity17 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity17 ==
    \A at \in DOMAIN LaidQuoteQuantity17 :
        LET laid == LaidQuoteQuantity17[at]
            read == DecodeQuoteQuantity17(laid.sent)
        IN  /\ EncodeQuoteQuantity17(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ask Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidAskQuote9 ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     price         |-> LaidPrice21[1].value,
                     preciseTime   |-> Placed(18, 12),
                     quoteFlag     |-> Placed(30, 1),
                     quoteQuantity |-> LaidQuoteQuantity17[1].value ],
         sent  |-> Placed(1, 1) \o LaidPrice21[1].sent \o Placed(18, 13) \o LaidQuoteQuantity17[1].sent ] >>

(* Ask Quote writes every byte where the model places it, and reads it from there *)
LayoutAskQuote9 ==
    \A at \in DOMAIN LaidAskQuote9 :
        LET laid == LaidAskQuote9[at]
            read == DecodeAskQuote9(laid.sent)
        IN  /\ EncodeAskQuote9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice22 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice22 ==
    \A at \in DOMAIN LaidPrice22 :
        LET laid == LaidPrice22[at]
            read == DecodePrice22(laid.sent)
        IN  /\ EncodePrice22(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity18 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity18 ==
    \A at \in DOMAIN LaidQuoteQuantity18 :
        LET laid == LaidQuoteQuantity18[at]
            read == DecodeQuoteQuantity18(laid.sent)
        IN  /\ EncodeQuoteQuantity18(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bid Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidBidQuote9 ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     price         |-> LaidPrice22[1].value,
                     preciseTime   |-> Placed(18, 12),
                     quoteFlag     |-> Placed(30, 1),
                     quoteQuantity |-> LaidQuoteQuantity18[1].value ],
         sent  |-> Placed(1, 1) \o LaidPrice22[1].sent \o Placed(18, 13) \o LaidQuoteQuantity18[1].sent ] >>

(* Bid Quote writes every byte where the model places it, and reads it from there *)
LayoutBidQuote9 ==
    \A at \in DOMAIN LaidBidQuote9 :
        LET laid == LaidBidQuote9[at]
            read == DecodeBidQuote9(laid.sent)
        IN  /\ EncodeBidQuote9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote 9 Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuote9Message ==
    << [ value |-> [ reserved2 |-> Placed(1, 2),
                     askQuote  |-> LaidAskQuote9[1].value,
                     bidQuote  |-> LaidBidQuote9[1].value ],
         sent  |-> Placed(1, 2) \o LaidAskQuote9[1].sent \o LaidBidQuote9[1].sent ] >>

(* Quote 9 Message writes every byte where the model places it, and reads it from there *)
LayoutQuote9Message ==
    \A at \in DOMAIN LaidQuote9Message :
        LET laid == LaidQuote9Message[at]
            read == DecodeQuote9Message(laid.sent)
        IN  /\ EncodeQuote9Message(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice23 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice23 ==
    \A at \in DOMAIN LaidPrice23 :
        LET laid == LaidPrice23[at]
            read == DecodePrice23(laid.sent)
        IN  /\ EncodePrice23(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity19 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity19 ==
    \A at \in DOMAIN LaidQuoteQuantity19 :
        LET laid == LaidQuoteQuantity19[at]
            read == DecodeQuoteQuantity19(laid.sent)
        IN  /\ EncodeQuoteQuantity19(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ask Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidAskQuote10 ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     price         |-> LaidPrice23[1].value,
                     preciseTime   |-> Placed(18, 12),
                     quoteFlag     |-> Placed(30, 1),
                     quoteQuantity |-> LaidQuoteQuantity19[1].value ],
         sent  |-> Placed(1, 1) \o LaidPrice23[1].sent \o Placed(18, 13) \o LaidQuoteQuantity19[1].sent ] >>

(* Ask Quote writes every byte where the model places it, and reads it from there *)
LayoutAskQuote10 ==
    \A at \in DOMAIN LaidAskQuote10 :
        LET laid == LaidAskQuote10[at]
            read == DecodeAskQuote10(laid.sent)
        IN  /\ EncodeAskQuote10(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price laid out: what each field holds, and the bytes the model sends it as *)
LaidPrice24 ==
    << [ value |-> [ unitFlag   |-> Placed(1, 1),
                     priceValue |-> Placed(2, 14),
                     sign       |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Price writes every byte where the model places it, and reads it from there *)
LayoutPrice24 ==
    \A at \in DOMAIN LaidPrice24 :
        LET laid == LaidPrice24[at]
            read == DecodePrice24(laid.sent)
        IN  /\ EncodePrice24(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity20 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity20 ==
    \A at \in DOMAIN LaidQuoteQuantity20 :
        LET laid == LaidQuoteQuantity20[at]
            read == DecodeQuoteQuantity20(laid.sent)
        IN  /\ EncodeQuoteQuantity20(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bid Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidBidQuote10 ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     price         |-> LaidPrice24[1].value,
                     preciseTime   |-> Placed(18, 12),
                     quoteFlag     |-> Placed(30, 1),
                     quoteQuantity |-> LaidQuoteQuantity20[1].value ],
         sent  |-> Placed(1, 1) \o LaidPrice24[1].sent \o Placed(18, 13) \o LaidQuoteQuantity20[1].sent ] >>

(* Bid Quote writes every byte where the model places it, and reads it from there *)
LayoutBidQuote10 ==
    \A at \in DOMAIN LaidBidQuote10 :
        LET laid == LaidBidQuote10[at]
            read == DecodeBidQuote10(laid.sent)
        IN  /\ EncodeBidQuote10(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote 10 Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuote10Message ==
    << [ value |-> [ reserved2 |-> Placed(1, 2),
                     askQuote  |-> LaidAskQuote10[1].value,
                     bidQuote  |-> LaidBidQuote10[1].value ],
         sent  |-> Placed(1, 2) \o LaidAskQuote10[1].sent \o LaidBidQuote10[1].sent ] >>

(* Quote 10 Message writes every byte where the model places it, and reads it from there *)
LayoutQuote10Message ==
    \A at \in DOMAIN LaidQuote10Message :
        LET laid == LaidQuote10Message[at]
            read == DecodeQuote10Message(laid.sent)
        IN  /\ EncodeQuote10Message(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity21 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity21 ==
    \A at \in DOMAIN LaidQuoteQuantity21 :
        LET laid == LaidQuoteQuantity21[at]
            read == DecodeQuoteQuantity21(laid.sent)
        IN  /\ EncodeQuoteQuantity21(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sell Order laid out: what each field holds, and the bytes the model sends it as *)
LaidSellOrder ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     preciseTime   |-> Placed(2, 12),
                     quoteQuantity |-> LaidQuoteQuantity21[1].value ],
         sent  |-> Placed(1, 13) \o LaidQuoteQuantity21[1].sent ] >>

(* Sell Order writes every byte where the model places it, and reads it from there *)
LayoutSellOrder ==
    \A at \in DOMAIN LaidSellOrder :
        LET laid == LaidSellOrder[at]
            read == DecodeSellOrder(laid.sent)
        IN  /\ EncodeSellOrder(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity22 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity22 ==
    \A at \in DOMAIN LaidQuoteQuantity22 :
        LET laid == LaidQuoteQuantity22[at]
            read == DecodeQuoteQuantity22(laid.sent)
        IN  /\ EncodeQuoteQuantity22(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Buy Order laid out: what each field holds, and the bytes the model sends it as *)
LaidBuyOrder ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     preciseTime   |-> Placed(2, 12),
                     quoteQuantity |-> LaidQuoteQuantity22[1].value ],
         sent  |-> Placed(1, 13) \o LaidQuoteQuantity22[1].sent ] >>

(* Buy Order writes every byte where the model places it, and reads it from there *)
LayoutBuyOrder ==
    \A at \in DOMAIN LaidBuyOrder :
        LET laid == LaidBuyOrder[at]
            read == DecodeBuyOrder(laid.sent)
        IN  /\ EncodeBuyOrder(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketOrderMessage ==
    << [ value |-> [ reserved2 |-> Placed(1, 2),
                     sellOrder |-> LaidSellOrder[1].value,
                     buyOrder  |-> LaidBuyOrder[1].value ],
         sent  |-> Placed(1, 2) \o LaidSellOrder[1].sent \o LaidBuyOrder[1].sent ] >>

(* Market Order Message writes every byte where the model places it, and reads it from there *)
LayoutMarketOrderMessage ==
    \A at \in DOMAIN LaidMarketOrderMessage :
        LET laid == LaidMarketOrderMessage[at]
            read == DecodeMarketOrderMessage(laid.sent)
        IN  /\ EncodeMarketOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity23 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity23 ==
    \A at \in DOMAIN LaidQuoteQuantity23 :
        LET laid == LaidQuoteQuantity23[at]
            read == DecodeQuoteQuantity23(laid.sent)
        IN  /\ EncodeQuoteQuantity23(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Over Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidOverQuote ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     preciseTime   |-> Placed(2, 12),
                     quoteQuantity |-> LaidQuoteQuantity23[1].value ],
         sent  |-> Placed(1, 13) \o LaidQuoteQuantity23[1].sent ] >>

(* Over Quote writes every byte where the model places it, and reads it from there *)
LayoutOverQuote ==
    \A at \in DOMAIN LaidOverQuote :
        LET laid == LaidOverQuote[at]
            read == DecodeOverQuote(laid.sent)
        IN  /\ EncodeOverQuote(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteQuantity24 ==
    << [ value |-> [ tradingVolumeTurnoverUnitFlag |-> Placed(1, 1),
                     quantity                      |-> Placed(2, 14),
                     sign                          |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Quote Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuoteQuantity24 ==
    \A at \in DOMAIN LaidQuoteQuantity24 :
        LET laid == LaidQuoteQuantity24[at]
            read == DecodeQuoteQuantity24(laid.sent)
        IN  /\ EncodeQuoteQuantity24(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Under Quote laid out: what each field holds, and the bytes the model sends it as *)
LaidUnderQuote ==
    << [ value |-> [ changeFlag    |-> Placed(1, 1),
                     preciseTime   |-> Placed(2, 12),
                     quoteQuantity |-> LaidQuoteQuantity24[1].value ],
         sent  |-> Placed(1, 13) \o LaidQuoteQuantity24[1].sent ] >>

(* Under Quote writes every byte where the model places it, and reads it from there *)
LayoutUnderQuote ==
    \A at \in DOMAIN LaidUnderQuote :
        LET laid == LaidUnderQuote[at]
            read == DecodeUnderQuote(laid.sent)
        IN  /\ EncodeUnderQuote(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Over Under Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOverUnderMessage ==
    << [ value |-> [ reserved2  |-> Placed(1, 2),
                     overQuote  |-> LaidOverQuote[1].value,
                     underQuote |-> LaidUnderQuote[1].value ],
         sent  |-> Placed(1, 2) \o LaidOverQuote[1].sent \o LaidUnderQuote[1].sent ] >>

(* Over Under Message writes every byte where the model places it, and reads it from there *)
LayoutOverUnderMessage ==
    \A at \in DOMAIN LaidOverUnderMessage :
        LET laid == LaidOverUnderMessage[at]
            read == DecodeOverUnderMessage(laid.sent)
        IN  /\ EncodeOverUnderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Volume laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingVolume ==
    << [ value |-> [ reserved1                     |-> Placed(1, 1),
                     tradingVolumeTurnoverUnitFlag |-> Placed(2, 1),
                     tradingVolumeValue            |-> Placed(3, 14),
                     time                          |-> Placed(17, 6),
                     secondReserved1               |-> Placed(23, 1) ],
         sent  |-> Placed(1, 23) ] >>

(* Trading Volume writes every byte where the model places it, and reads it from there *)
LayoutTradingVolume ==
    \A at \in DOMAIN LaidTradingVolume :
        LET laid == LaidTradingVolume[at]
            read == DecodeTradingVolume(laid.sent)
        IN  /\ EncodeTradingVolume(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Volume Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingVolumeMessage ==
    << [ value |-> [ reserved2     |-> Placed(1, 2),
                     tradingVolume |-> LaidTradingVolume[1].value ],
         sent  |-> Placed(1, 2) \o LaidTradingVolume[1].sent ] >>

(* Trading Volume Message writes every byte where the model places it, and reads it from there *)
LayoutTradingVolumeMessage ==
    \A at \in DOMAIN LaidTradingVolumeMessage :
        LET laid == LaidTradingVolumeMessage[at]
            read == DecodeTradingVolumeMessage(laid.sent)
        IN  /\ EncodeTradingVolumeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Turnover In Yen Value laid out: what each field holds, and the bytes the model sends it as *)
LaidTurnoverInYenValue ==
    << [ value |-> [ reserved1                     |-> Placed(1, 1),
                     tradingVolumeTurnoverUnitFlag |-> Placed(2, 1),
                     turnoverValue                 |-> Placed(3, 14),
                     time                          |-> Placed(17, 6),
                     secondReserved1               |-> Placed(23, 1) ],
         sent  |-> Placed(1, 23) ] >>

(* Turnover In Yen Value writes every byte where the model places it, and reads it from there *)
LayoutTurnoverInYenValue ==
    \A at \in DOMAIN LaidTurnoverInYenValue :
        LET laid == LaidTurnoverInYenValue[at]
            read == DecodeTurnoverInYenValue(laid.sent)
        IN  /\ EncodeTurnoverInYenValue(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Turnover Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTurnoverMessage ==
    << [ value |-> [ reserved2          |-> Placed(1, 2),
                     turnoverInYenValue |-> LaidTurnoverInYenValue[1].value ],
         sent  |-> Placed(1, 2) \o LaidTurnoverInYenValue[1].sent ] >>

(* Turnover Message writes every byte where the model places it, and reads it from there *)
LayoutTurnoverMessage ==
    \A at \in DOMAIN LaidTurnoverMessage :
        LET laid == LaidTurnoverMessage[at]
            read == DecodeTurnoverMessage(laid.sent)
        IN  /\ EncodeTurnoverMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* All Day Vwap laid out: what each field holds, and the bytes the model sends it as *)
LaidAllDayVwap ==
    << [ value |-> [ reserved1       |-> Placed(1, 1),
                     lotSizeUnitFlag |-> Placed(2, 1),
                     allDayVwapValue |-> Placed(3, 14),
                     sign            |-> Placed(17, 1),
                     time            |-> Placed(18, 6),
                     secondReserved1 |-> Placed(24, 1) ],
         sent  |-> Placed(1, 24) ] >>

(* All Day Vwap writes every byte where the model places it, and reads it from there *)
LayoutAllDayVwap ==
    \A at \in DOMAIN LaidAllDayVwap :
        LET laid == LaidAllDayVwap[at]
            read == DecodeAllDayVwap(laid.sent)
        IN  /\ EncodeAllDayVwap(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Current Session Vwap laid out: what each field holds, and the bytes the model sends it as *)
LaidCurrentSessionVwap ==
    << [ value |-> [ reserved1               |-> Placed(1, 1),
                     lotSizeUnitFlag         |-> Placed(2, 1),
                     currentSessionVwapValue |-> Placed(3, 14),
                     sign                    |-> Placed(17, 1),
                     time                    |-> Placed(18, 6),
                     secondReserved1         |-> Placed(24, 1) ],
         sent  |-> Placed(1, 24) ] >>

(* Current Session Vwap writes every byte where the model places it, and reads it from there *)
LayoutCurrentSessionVwap ==
    \A at \in DOMAIN LaidCurrentSessionVwap :
        LET laid == LaidCurrentSessionVwap[at]
            read == DecodeCurrentSessionVwap(laid.sent)
        IN  /\ EncodeCurrentSessionVwap(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Vwap Message laid out: what each field holds, and the bytes the model sends it as *)
LaidVwapMessage ==
    << [ value |-> [ reserved2          |-> Placed(1, 2),
                     allDayVwap         |-> LaidAllDayVwap[1].value,
                     currentSessionVwap |-> LaidCurrentSessionVwap[1].value ],
         sent  |-> Placed(1, 2) \o LaidAllDayVwap[1].sent \o LaidCurrentSessionVwap[1].sent ] >>

(* Vwap Message writes every byte where the model places it, and reads it from there *)
LayoutVwapMessage ==
    \A at \in DOMAIN LaidVwapMessage :
        LET laid == LaidVwapMessage[at]
            read == DecodeVwapMessage(laid.sent)
        IN  /\ EncodeVwapMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Parity Estimated Price laid out: what each field holds, and the bytes the model sends it as *)
LaidParityEstimatedPrice ==
    << [ value |-> [ unitFlag                  |-> Placed(1, 1),
                     parityEstimatedPriceValue |-> Placed(2, 14),
                     sign                      |-> Placed(16, 1),
                     time                      |-> Placed(17, 6),
                     reserved1                 |-> Placed(23, 1) ],
         sent  |-> Placed(1, 23) ] >>

(* Parity Estimated Price writes every byte where the model places it, and reads it from there *)
LayoutParityEstimatedPrice ==
    \A at \in DOMAIN LaidParityEstimatedPrice :
        LET laid == LaidParityEstimatedPrice[at]
            read == DecodeParityEstimatedPrice(laid.sent)
        IN  /\ EncodeParityEstimatedPrice(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Parity Message laid out: what each field holds, and the bytes the model sends it as *)
LaidParityMessage ==
    << [ value |-> [ reserved2            |-> Placed(1, 2),
                     parityEstimatedPrice |-> LaidParityEstimatedPrice[1].value ],
         sent  |-> Placed(1, 2) \o LaidParityEstimatedPrice[1].sent ] >>

(* Parity Message writes every byte where the model places it, and reads it from there *)
LayoutParityMessage ==
    \A at \in DOMAIN LaidParityMessage :
        LET laid == LaidParityMessage[at]
            read == DecodeParityMessage(laid.sent)
        IN  /\ EncodeParityMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Direct Yield laid out: what each field holds, and the bytes the model sends it as *)
LaidDirectYield ==
    << [ value |-> [ directYieldValue |-> Placed(1, 8),
                     sign             |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Direct Yield writes every byte where the model places it, and reads it from there *)
LayoutDirectYield ==
    \A at \in DOMAIN LaidDirectYield :
        LET laid == LaidDirectYield[at]
            read == DecodeDirectYield(laid.sent)
        IN  /\ EncodeDirectYield(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Final Yield laid out: what each field holds, and the bytes the model sends it as *)
LaidFinalYield ==
    << [ value |-> [ finalYieldValue |-> Placed(1, 8),
                     sign            |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Final Yield writes every byte where the model places it, and reads it from there *)
LayoutFinalYield ==
    \A at \in DOMAIN LaidFinalYield :
        LET laid == LaidFinalYield[at]
            read == DecodeFinalYield(laid.sent)
        IN  /\ EncodeFinalYield(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Yield Message laid out: what each field holds, and the bytes the model sends it as *)
LaidYieldMessage ==
    << [ value |-> [ reserved2   |-> Placed(1, 2),
                     directYield |-> LaidDirectYield[1].value,
                     finalYield  |-> LaidFinalYield[1].value,
                     time        |-> Placed(21, 6),
                     reserved1   |-> Placed(27, 1) ],
         sent  |-> Placed(1, 2) \o LaidDirectYield[1].sent \o LaidFinalYield[1].sent \o Placed(21, 7) ] >>

(* Yield Message writes every byte where the model places it, and reads it from there *)
LayoutYieldMessage ==
    \A at \in DOMAIN LaidYieldMessage :
        LET laid == LaidYieldMessage[at]
            read == DecodeYieldMessage(laid.sent)
        IN  /\ EncodeYieldMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Control Message laid out: what each field holds, and the bytes the model sends it as *)
LaidControlMessage ==
    << [ value |-> [ reserved2    |-> Placed(1, 2),
                     testModeFlag |-> Placed(3, 1),
                     startEndFlag |-> Placed(4, 1),
                     time         |-> Placed(5, 6) ],
         sent  |-> Placed(1, 10) ] >>

(* Control Message writes every byte where the model places it, and reads it from there *)
LayoutControlMessage ==
    \A at \in DOMAIN LaidControlMessage :
        LET laid == LaidControlMessage[at]
            read == DecodeControlMessage(laid.sent)
        IN  /\ EncodeControlMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Tag Information laid out: what each field holds, and the bytes the model sends it as *)
LaidTagInformation ==
    LET first ==
            [ payload         |-> [tag |-> UpdateNoMessageCode, body |-> LaidUpdateNoMessage[1].value],
              separationOfTag |-> Placed(11, 1) ]
    IN
    << [ value |-> first,
         sent  |-> <<78, 79>> \o LaidUpdateNoMessage[1].sent \o Placed(11, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> StatusInformationMessageCode, body |-> LaidStatusInformationMessage[1].value], !.separationOfTag = Placed(27, 1)],
         sent  |-> <<83, 84>> \o LaidStatusInformationMessage[1].sent \o Placed(27, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OpenHighLowAndCurrentPriceMessageCode, body |-> LaidOpenHighLowAndCurrentPriceMessage[1].value], !.separationOfTag = Placed(108, 1)],
         sent  |-> <<52, 80>> \o LaidOpenHighLowAndCurrentPriceMessage[1].sent \o Placed(108, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> Quote1MessageCode, body |-> LaidQuote1Message[1].value], !.separationOfTag = Placed(97, 1)],
         sent  |-> <<81, 49>> \o LaidQuote1Message[1].sent \o Placed(97, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> Quote2MessageCode, body |-> LaidQuote2Message[1].value], !.separationOfTag = Placed(97, 1)],
         sent  |-> <<81, 50>> \o LaidQuote2Message[1].sent \o Placed(97, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> Quote3MessageCode, body |-> LaidQuote3Message[1].value], !.separationOfTag = Placed(97, 1)],
         sent  |-> <<81, 51>> \o LaidQuote3Message[1].sent \o Placed(97, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> Quote4MessageCode, body |-> LaidQuote4Message[1].value], !.separationOfTag = Placed(97, 1)],
         sent  |-> <<81, 52>> \o LaidQuote4Message[1].sent \o Placed(97, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> Quote5MessageCode, body |-> LaidQuote5Message[1].value], !.separationOfTag = Placed(97, 1)],
         sent  |-> <<81, 53>> \o LaidQuote5Message[1].sent \o Placed(97, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> Quote6MessageCode, body |-> LaidQuote6Message[1].value], !.separationOfTag = Placed(97, 1)],
         sent  |-> <<81, 54>> \o LaidQuote6Message[1].sent \o Placed(97, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> Quote7MessageCode, body |-> LaidQuote7Message[1].value], !.separationOfTag = Placed(97, 1)],
         sent  |-> <<81, 55>> \o LaidQuote7Message[1].sent \o Placed(97, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> Quote8MessageCode, body |-> LaidQuote8Message[1].value], !.separationOfTag = Placed(97, 1)],
         sent  |-> <<81, 56>> \o LaidQuote8Message[1].sent \o Placed(97, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> Quote9MessageCode, body |-> LaidQuote9Message[1].value], !.separationOfTag = Placed(97, 1)],
         sent  |-> <<81, 57>> \o LaidQuote9Message[1].sent \o Placed(97, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> Quote10MessageCode, body |-> LaidQuote10Message[1].value], !.separationOfTag = Placed(97, 1)],
         sent  |-> <<81, 65>> \o LaidQuote10Message[1].sent \o Placed(97, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MarketOrderMessageCode, body |-> LaidMarketOrderMessage[1].value], !.separationOfTag = Placed(63, 1)],
         sent  |-> <<81, 77>> \o LaidMarketOrderMessage[1].sent \o Placed(63, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OverUnderMessageCode, body |-> LaidOverUnderMessage[1].value], !.separationOfTag = Placed(63, 1)],
         sent  |-> <<81, 79>> \o LaidOverUnderMessage[1].sent \o Placed(63, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradingVolumeMessageCode, body |-> LaidTradingVolumeMessage[1].value], !.separationOfTag = Placed(28, 1)],
         sent  |-> <<86, 76>> \o LaidTradingVolumeMessage[1].sent \o Placed(28, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TurnoverMessageCode, body |-> LaidTurnoverMessage[1].value], !.separationOfTag = Placed(28, 1)],
         sent  |-> <<86, 65>> \o LaidTurnoverMessage[1].sent \o Placed(28, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> VwapMessageCode, body |-> LaidVwapMessage[1].value], !.separationOfTag = Placed(53, 1)],
         sent  |-> <<86, 87>> \o LaidVwapMessage[1].sent \o Placed(53, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ParityMessageCode, body |-> LaidParityMessage[1].value], !.separationOfTag = Placed(28, 1)],
         sent  |-> <<80, 65>> \o LaidParityMessage[1].sent \o Placed(28, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> YieldMessageCode, body |-> LaidYieldMessage[1].value], !.separationOfTag = Placed(30, 1)],
         sent  |-> <<89, 73>> \o LaidYieldMessage[1].sent \o Placed(30, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ControlMessageCode, body |-> LaidControlMessage[1].value], !.separationOfTag = Placed(13, 1)],
         sent  |-> <<76, 67>> \o LaidControlMessage[1].sent \o Placed(13, 1) ] >>

(* Tag Information writes every byte where the model places it, and reads it from there *)
LayoutTagInformation ==
    \A at \in DOMAIN LaidTagInformation :
        LET laid == LaidTagInformation[at]
            read == DecodeTagInformation(laid.sent)
        IN  /\ EncodeTagInformation(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Udp Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidUdpPacket ==
    << [ value |-> [ startOfMessage                               |-> Placed(1, 1),
                     serviceHeader                                |-> LaidServiceHeader[1].value,
                     separationBetweenServiceHeaderAndDataSection |-> Placed(41, 1),
                     tagInformation                               |-> <<LaidTagInformation[1].value, LaidTagInformation[2].value>> ],
         sent  |-> Placed(1, 1) \o LaidServiceHeader[1].sent \o Placed(41, 1) \o LaidTagInformation[1].sent \o LaidTagInformation[2].sent ] >>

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

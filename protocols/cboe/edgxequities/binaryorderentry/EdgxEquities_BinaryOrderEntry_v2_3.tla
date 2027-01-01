---------------- MODULE EdgxEquities_BinaryOrderEntry_v2_3 -----------------
(***************************************************************************)
(* Chicago Board Options Exchange Binary Order Entry v2.3                  *)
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
(* Note: A field marked present by fields read before it is read only when *)
(* they say it is there, and the records checked hold it exactly where     *)
(* they do: one holding it anywhere else is no message the protocol sends. *)
(*                                                                         *)
(* Note: Login Request Message fills what is left of the frame Message     *)
(* Length states, which is what it is read from.                           *)
(*                                                                         *)
(* Note: Login Response Message fills what is left of the frame Message    *)
(* Length states, which is what it is read from.                           *)
(*                                                                         *)
(* Note: Logout Message fills what is left of the frame Message Length     *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: New Order Message fills what is left of the frame Message Length  *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Cancel Order Message fills what is left of the frame Message      *)
(* Length states, which is what it is read from.                           *)
(*                                                                         *)
(* Note: Modify Order Message fills what is left of the frame Message      *)
(* Length states, which is what it is read from.                           *)
(*                                                                         *)
(* Note: Purge Order Message fills what is left of the frame Message       *)
(* Length states, which is what it is read from.                           *)
(*                                                                         *)
(* Note: Order Acknowledgment Message fills what is left of the frame      *)
(* Message Length states, which is what it is read from.                   *)
(*                                                                         *)
(* Note: Order Rejected Message fills what is left of the frame Message    *)
(* Length states, which is what it is read from.                           *)
(*                                                                         *)
(* Note: Order Modified Message fills what is left of the frame Message    *)
(* Length states, which is what it is read from.                           *)
(*                                                                         *)
(* Note: Order Restated Message fills what is left of the frame Message    *)
(* Length states, which is what it is read from.                           *)
(*                                                                         *)
(* Note: User Modify Rejected Message fills what is left of the frame      *)
(* Message Length states, which is what it is read from.                   *)
(*                                                                         *)
(* Note: Order Cancelled Message fills what is left of the frame Message   *)
(* Length states, which is what it is read from.                           *)
(*                                                                         *)
(* Note: Cancel Rejected Message fills what is left of the frame Message   *)
(* Length states, which is what it is read from.                           *)
(*                                                                         *)
(* Note: Order Execution Message fills what is left of the frame Message   *)
(* Length states, which is what it is read from.                           *)
(*                                                                         *)
(* Note: Trade Cancel Or Correct Message fills what is left of the frame   *)
(* Message Length states, which is what it is read from.                   *)
(*                                                                         *)
(* Note: Mass Cancel Acknowledgment Message fills what is left of the      *)
(* frame Message Length states, which is what it is read from.             *)
(*                                                                         *)
(* Note: Purge Rejected Message fills what is left of the frame Message    *)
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

(* A field there only when what was read before it says so: read when it is, and held *)
(* as a sequence of the one value it read, or of none when it is not there. *)
ReadWhen(holds, read, bytes) ==
    IF ~holds
    THEN Ok(<< >>, bytes)
    ELSE IF ~read.ok THEN Fail ELSE Ok(<<read.value>>, read.rest)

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
(* Unit Sequences: 5 bytes                                                 *)
(***************************************************************************)

UnitSequences ==
    [ unitNumber   : Sample(1),
      unitSequence : Sample(4) ]

EncodeUnitSequences(message) ==
    message.unitNumber
        \o message.unitSequence

DecodeUnitSequences(bytes) ==
    LET unitNumber == ReadBytes(bytes, 1) IN IF ~unitNumber.ok THEN Fail ELSE
    LET unitSequence == ReadBytes(unitNumber.rest, 4) IN IF ~unitSequence.ok THEN Fail ELSE
    Ok([ unitNumber   |-> unitNumber.value,
         unitSequence |-> unitSequence.value ], unitSequence.rest)

ZeroUnitSequences ==
    [ unitNumber   |-> [i \in 1 .. 1 |-> 0],
      unitSequence |-> [i \in 1 .. 4 |-> 0] ]

(* Unit Sequences at zero, then each field in turn at the values it is checked at *)
CheckedUnitSequences ==
    { ZeroUnitSequences }
        \cup { [ZeroUnitSequences EXCEPT !.unitNumber = one] : one \in Sample(1) }
        \cup { [ZeroUnitSequences EXCEPT !.unitSequence = one] : one \in Sample(4) }

(* A run of Unit Sequences, written one after another *)
RECURSIVE EncodeUnitSequencesList(_)
EncodeUnitSequencesList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeUnitSequences(Head(messages)) \o EncodeUnitSequencesList(Tail(messages))

(* As many Unit Sequences as the field that counts them says *)
RECURSIVE ReadUnitSequencesList(_, _)
ReadUnitSequencesList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeUnitSequences(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadUnitSequencesList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Unit Sequences of each kind, for the lists that carry them *)
OneUnitSequences == { ZeroUnitSequences }

(***************************************************************************)
(* Unit Sequences Param Group                                              *)
(***************************************************************************)

UnitSequencesParamGroup ==
    [ noUnspecifiedUnitReplay : Sample(1),
      unitSequences           : SampleLists(OneUnitSequences) ]

EncodeUnitSequencesParamGroup(message) ==
    message.noUnspecifiedUnitReplay
        \o EncodeUIntBE(Len(message.unitSequences), 1)
        \o EncodeUnitSequencesList(message.unitSequences)

DecodeUnitSequencesParamGroup(bytes) ==
    LET noUnspecifiedUnitReplay == ReadBytes(bytes, 1) IN IF ~noUnspecifiedUnitReplay.ok THEN Fail ELSE
    LET numberOfUnits == ReadUIntBE(noUnspecifiedUnitReplay.rest, 1) IN IF ~numberOfUnits.ok THEN Fail ELSE
    LET unitSequences == ReadUnitSequencesList(numberOfUnits.rest, numberOfUnits.value) IN IF ~unitSequences.ok THEN Fail ELSE
    Ok([ noUnspecifiedUnitReplay |-> noUnspecifiedUnitReplay.value,
         unitSequences           |-> unitSequences.value ], unitSequences.rest)

ZeroUnitSequencesParamGroup ==
    [ noUnspecifiedUnitReplay |-> [i \in 1 .. 1 |-> 0],
      unitSequences           |-> << >> ]

(* Unit Sequences Param Group at zero, then each field in turn at the values it is checked at *)
CheckedUnitSequencesParamGroup ==
    { ZeroUnitSequencesParamGroup }
        \cup { [ZeroUnitSequencesParamGroup EXCEPT !.noUnspecifiedUnitReplay = one] : one \in Sample(1) }
        \cup { [ZeroUnitSequencesParamGroup EXCEPT !.unitSequences = one] : one \in SampleLists(OneUnitSequences) }

(***************************************************************************)
(* Return Bitfields Param Group                                            *)
(***************************************************************************)

ReturnBitfieldsParamGroup ==
    [ messageType             : Sample(1),
      numberOfReturnBitfields : 0 .. 255,
      returnBitfield1         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield2         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield3         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield4         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield5         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield6         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield7         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield8         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield9         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield10        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield11        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield12        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield13        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield14        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield15        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield16        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield17        : { << >> } \cup { <<held>> : held \in Sample(1) } ]

EncodeReturnBitfieldsParamGroup(message) ==
    message.messageType
        \o EncodeUIntBE(message.numberOfReturnBitfields, 1)
        \o (IF message.returnBitfield1 = << >> THEN << >> ELSE message.returnBitfield1[1])
        \o (IF message.returnBitfield2 = << >> THEN << >> ELSE message.returnBitfield2[1])
        \o (IF message.returnBitfield3 = << >> THEN << >> ELSE message.returnBitfield3[1])
        \o (IF message.returnBitfield4 = << >> THEN << >> ELSE message.returnBitfield4[1])
        \o (IF message.returnBitfield5 = << >> THEN << >> ELSE message.returnBitfield5[1])
        \o (IF message.returnBitfield6 = << >> THEN << >> ELSE message.returnBitfield6[1])
        \o (IF message.returnBitfield7 = << >> THEN << >> ELSE message.returnBitfield7[1])
        \o (IF message.returnBitfield8 = << >> THEN << >> ELSE message.returnBitfield8[1])
        \o (IF message.returnBitfield9 = << >> THEN << >> ELSE message.returnBitfield9[1])
        \o (IF message.returnBitfield10 = << >> THEN << >> ELSE message.returnBitfield10[1])
        \o (IF message.returnBitfield11 = << >> THEN << >> ELSE message.returnBitfield11[1])
        \o (IF message.returnBitfield12 = << >> THEN << >> ELSE message.returnBitfield12[1])
        \o (IF message.returnBitfield13 = << >> THEN << >> ELSE message.returnBitfield13[1])
        \o (IF message.returnBitfield14 = << >> THEN << >> ELSE message.returnBitfield14[1])
        \o (IF message.returnBitfield15 = << >> THEN << >> ELSE message.returnBitfield15[1])
        \o (IF message.returnBitfield16 = << >> THEN << >> ELSE message.returnBitfield16[1])
        \o (IF message.returnBitfield17 = << >> THEN << >> ELSE message.returnBitfield17[1])

DecodeReturnBitfieldsParamGroup(bytes) ==
    LET messageType == ReadBytes(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET numberOfReturnBitfields == ReadUIntBE(messageType.rest, 1) IN IF ~numberOfReturnBitfields.ok THEN Fail ELSE
    LET returnBitfield1 == ReadWhen(numberOfReturnBitfields.value >= 1, ReadBytes(numberOfReturnBitfields.rest, 1), numberOfReturnBitfields.rest) IN IF ~returnBitfield1.ok THEN Fail ELSE
    LET returnBitfield2 == ReadWhen(numberOfReturnBitfields.value >= 2, ReadBytes(returnBitfield1.rest, 1), returnBitfield1.rest) IN IF ~returnBitfield2.ok THEN Fail ELSE
    LET returnBitfield3 == ReadWhen(numberOfReturnBitfields.value >= 3, ReadBytes(returnBitfield2.rest, 1), returnBitfield2.rest) IN IF ~returnBitfield3.ok THEN Fail ELSE
    LET returnBitfield4 == ReadWhen(numberOfReturnBitfields.value >= 4, ReadBytes(returnBitfield3.rest, 1), returnBitfield3.rest) IN IF ~returnBitfield4.ok THEN Fail ELSE
    LET returnBitfield5 == ReadWhen(numberOfReturnBitfields.value >= 5, ReadBytes(returnBitfield4.rest, 1), returnBitfield4.rest) IN IF ~returnBitfield5.ok THEN Fail ELSE
    LET returnBitfield6 == ReadWhen(numberOfReturnBitfields.value >= 6, ReadBytes(returnBitfield5.rest, 1), returnBitfield5.rest) IN IF ~returnBitfield6.ok THEN Fail ELSE
    LET returnBitfield7 == ReadWhen(numberOfReturnBitfields.value >= 7, ReadBytes(returnBitfield6.rest, 1), returnBitfield6.rest) IN IF ~returnBitfield7.ok THEN Fail ELSE
    LET returnBitfield8 == ReadWhen(numberOfReturnBitfields.value >= 8, ReadBytes(returnBitfield7.rest, 1), returnBitfield7.rest) IN IF ~returnBitfield8.ok THEN Fail ELSE
    LET returnBitfield9 == ReadWhen(numberOfReturnBitfields.value >= 9, ReadBytes(returnBitfield8.rest, 1), returnBitfield8.rest) IN IF ~returnBitfield9.ok THEN Fail ELSE
    LET returnBitfield10 == ReadWhen(numberOfReturnBitfields.value >= 10, ReadBytes(returnBitfield9.rest, 1), returnBitfield9.rest) IN IF ~returnBitfield10.ok THEN Fail ELSE
    LET returnBitfield11 == ReadWhen(numberOfReturnBitfields.value >= 11, ReadBytes(returnBitfield10.rest, 1), returnBitfield10.rest) IN IF ~returnBitfield11.ok THEN Fail ELSE
    LET returnBitfield12 == ReadWhen(numberOfReturnBitfields.value >= 12, ReadBytes(returnBitfield11.rest, 1), returnBitfield11.rest) IN IF ~returnBitfield12.ok THEN Fail ELSE
    LET returnBitfield13 == ReadWhen(numberOfReturnBitfields.value >= 13, ReadBytes(returnBitfield12.rest, 1), returnBitfield12.rest) IN IF ~returnBitfield13.ok THEN Fail ELSE
    LET returnBitfield14 == ReadWhen(numberOfReturnBitfields.value >= 14, ReadBytes(returnBitfield13.rest, 1), returnBitfield13.rest) IN IF ~returnBitfield14.ok THEN Fail ELSE
    LET returnBitfield15 == ReadWhen(numberOfReturnBitfields.value >= 15, ReadBytes(returnBitfield14.rest, 1), returnBitfield14.rest) IN IF ~returnBitfield15.ok THEN Fail ELSE
    LET returnBitfield16 == ReadWhen(numberOfReturnBitfields.value >= 16, ReadBytes(returnBitfield15.rest, 1), returnBitfield15.rest) IN IF ~returnBitfield16.ok THEN Fail ELSE
    LET returnBitfield17 == ReadWhen(numberOfReturnBitfields.value >= 17, ReadBytes(returnBitfield16.rest, 1), returnBitfield16.rest) IN IF ~returnBitfield17.ok THEN Fail ELSE
    Ok([ messageType             |-> messageType.value,
         numberOfReturnBitfields |-> numberOfReturnBitfields.value,
         returnBitfield1         |-> returnBitfield1.value,
         returnBitfield2         |-> returnBitfield2.value,
         returnBitfield3         |-> returnBitfield3.value,
         returnBitfield4         |-> returnBitfield4.value,
         returnBitfield5         |-> returnBitfield5.value,
         returnBitfield6         |-> returnBitfield6.value,
         returnBitfield7         |-> returnBitfield7.value,
         returnBitfield8         |-> returnBitfield8.value,
         returnBitfield9         |-> returnBitfield9.value,
         returnBitfield10        |-> returnBitfield10.value,
         returnBitfield11        |-> returnBitfield11.value,
         returnBitfield12        |-> returnBitfield12.value,
         returnBitfield13        |-> returnBitfield13.value,
         returnBitfield14        |-> returnBitfield14.value,
         returnBitfield15        |-> returnBitfield15.value,
         returnBitfield16        |-> returnBitfield16.value,
         returnBitfield17        |-> returnBitfield17.value ], returnBitfield17.rest)

(* Return Bitfields Param Group with each field marked present by fields before it there exactly where they say *)
SettleReturnBitfieldsParamGroup(message) ==
    LET settled1 == [message EXCEPT !.returnBitfield1 = IF message.numberOfReturnBitfields >= 1 THEN (IF message.returnBitfield1 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE message.returnBitfield1) ELSE << >>]
        settled2 == [settled1 EXCEPT !.returnBitfield2 = IF settled1.numberOfReturnBitfields >= 2 THEN (IF settled1.returnBitfield2 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled1.returnBitfield2) ELSE << >>]
        settled3 == [settled2 EXCEPT !.returnBitfield3 = IF settled2.numberOfReturnBitfields >= 3 THEN (IF settled2.returnBitfield3 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled2.returnBitfield3) ELSE << >>]
        settled4 == [settled3 EXCEPT !.returnBitfield4 = IF settled3.numberOfReturnBitfields >= 4 THEN (IF settled3.returnBitfield4 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled3.returnBitfield4) ELSE << >>]
        settled5 == [settled4 EXCEPT !.returnBitfield5 = IF settled4.numberOfReturnBitfields >= 5 THEN (IF settled4.returnBitfield5 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled4.returnBitfield5) ELSE << >>]
        settled6 == [settled5 EXCEPT !.returnBitfield6 = IF settled5.numberOfReturnBitfields >= 6 THEN (IF settled5.returnBitfield6 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled5.returnBitfield6) ELSE << >>]
        settled7 == [settled6 EXCEPT !.returnBitfield7 = IF settled6.numberOfReturnBitfields >= 7 THEN (IF settled6.returnBitfield7 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled6.returnBitfield7) ELSE << >>]
        settled8 == [settled7 EXCEPT !.returnBitfield8 = IF settled7.numberOfReturnBitfields >= 8 THEN (IF settled7.returnBitfield8 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled7.returnBitfield8) ELSE << >>]
        settled9 == [settled8 EXCEPT !.returnBitfield9 = IF settled8.numberOfReturnBitfields >= 9 THEN (IF settled8.returnBitfield9 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled8.returnBitfield9) ELSE << >>]
        settled10 == [settled9 EXCEPT !.returnBitfield10 = IF settled9.numberOfReturnBitfields >= 10 THEN (IF settled9.returnBitfield10 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled9.returnBitfield10) ELSE << >>]
        settled11 == [settled10 EXCEPT !.returnBitfield11 = IF settled10.numberOfReturnBitfields >= 11 THEN (IF settled10.returnBitfield11 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled10.returnBitfield11) ELSE << >>]
        settled12 == [settled11 EXCEPT !.returnBitfield12 = IF settled11.numberOfReturnBitfields >= 12 THEN (IF settled11.returnBitfield12 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled11.returnBitfield12) ELSE << >>]
        settled13 == [settled12 EXCEPT !.returnBitfield13 = IF settled12.numberOfReturnBitfields >= 13 THEN (IF settled12.returnBitfield13 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled12.returnBitfield13) ELSE << >>]
        settled14 == [settled13 EXCEPT !.returnBitfield14 = IF settled13.numberOfReturnBitfields >= 14 THEN (IF settled13.returnBitfield14 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled13.returnBitfield14) ELSE << >>]
        settled15 == [settled14 EXCEPT !.returnBitfield15 = IF settled14.numberOfReturnBitfields >= 15 THEN (IF settled14.returnBitfield15 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled14.returnBitfield15) ELSE << >>]
        settled16 == [settled15 EXCEPT !.returnBitfield16 = IF settled15.numberOfReturnBitfields >= 16 THEN (IF settled15.returnBitfield16 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled15.returnBitfield16) ELSE << >>]
        settled17 == [settled16 EXCEPT !.returnBitfield17 = IF settled16.numberOfReturnBitfields >= 17 THEN (IF settled16.returnBitfield17 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled16.returnBitfield17) ELSE << >>]
    IN  settled17

ZeroReturnBitfieldsParamGroup ==
    SettleReturnBitfieldsParamGroup([ messageType             |-> [i \in 1 .. 1 |-> 0],
                                      numberOfReturnBitfields |-> 0,
                                      returnBitfield1         |-> << >>,
                                      returnBitfield2         |-> << >>,
                                      returnBitfield3         |-> << >>,
                                      returnBitfield4         |-> << >>,
                                      returnBitfield5         |-> << >>,
                                      returnBitfield6         |-> << >>,
                                      returnBitfield7         |-> << >>,
                                      returnBitfield8         |-> << >>,
                                      returnBitfield9         |-> << >>,
                                      returnBitfield10        |-> << >>,
                                      returnBitfield11        |-> << >>,
                                      returnBitfield12        |-> << >>,
                                      returnBitfield13        |-> << >>,
                                      returnBitfield14        |-> << >>,
                                      returnBitfield15        |-> << >>,
                                      returnBitfield16        |-> << >>,
                                      returnBitfield17        |-> << >> ])

(* Return Bitfields Param Group at zero, then each field in turn at the values it is checked at *)
CheckedReturnBitfieldsParamGroup ==
    { ZeroReturnBitfieldsParamGroup }
        \cup { SettleReturnBitfieldsParamGroup([ZeroReturnBitfieldsParamGroup EXCEPT !.messageType = one]) : one \in Sample(1) }
        \cup { SettleReturnBitfieldsParamGroup([ZeroReturnBitfieldsParamGroup EXCEPT !.numberOfReturnBitfields = one]) : one \in {0, 1, 255} }
        \cup { SettleReturnBitfieldsParamGroup([ZeroReturnBitfieldsParamGroup EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup([ZeroReturnBitfieldsParamGroup EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup([ZeroReturnBitfieldsParamGroup EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup([ZeroReturnBitfieldsParamGroup EXCEPT !.numberOfReturnBitfields = 4, !.returnBitfield4 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup([ZeroReturnBitfieldsParamGroup EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup([ZeroReturnBitfieldsParamGroup EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup([ZeroReturnBitfieldsParamGroup EXCEPT !.numberOfReturnBitfields = 7, !.returnBitfield7 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup([ZeroReturnBitfieldsParamGroup EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup([ZeroReturnBitfieldsParamGroup EXCEPT !.numberOfReturnBitfields = 9, !.returnBitfield9 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup([ZeroReturnBitfieldsParamGroup EXCEPT !.numberOfReturnBitfields = 10, !.returnBitfield10 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup([ZeroReturnBitfieldsParamGroup EXCEPT !.numberOfReturnBitfields = 11, !.returnBitfield11 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup([ZeroReturnBitfieldsParamGroup EXCEPT !.numberOfReturnBitfields = 12, !.returnBitfield12 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup([ZeroReturnBitfieldsParamGroup EXCEPT !.numberOfReturnBitfields = 13, !.returnBitfield13 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup([ZeroReturnBitfieldsParamGroup EXCEPT !.numberOfReturnBitfields = 14, !.returnBitfield14 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup([ZeroReturnBitfieldsParamGroup EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield15 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup([ZeroReturnBitfieldsParamGroup EXCEPT !.numberOfReturnBitfields = 16, !.returnBitfield16 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup([ZeroReturnBitfieldsParamGroup EXCEPT !.numberOfReturnBitfields = 17, !.returnBitfield17 = one]) : one \in { <<held>> : held \in Sample(1) } }

(***************************************************************************)
(* ParamGroupPayload, selected by Param Group Type                         *)
(***************************************************************************)

UnitSequencesParamGroupCode == 128  \* 0x80
ReturnBitfieldsParamGroupCode == 129  \* 0x81

Paramgrouppayload ==
    [ tag : {UnitSequencesParamGroupCode}, body : UnitSequencesParamGroup ]
        \cup [ tag : {ReturnBitfieldsParamGroupCode}, body : ReturnBitfieldsParamGroup ]

EncodeParamgrouppayload(message) ==
    CASE message.tag = UnitSequencesParamGroupCode -> EncodeUnitSequencesParamGroup(message.body)
      [] message.tag = ReturnBitfieldsParamGroupCode -> EncodeReturnBitfieldsParamGroup(message.body)

DecodeParamgrouppayload(tag, bytes) ==
    LET read ==
            CASE tag = UnitSequencesParamGroupCode -> DecodeUnitSequencesParamGroup(bytes)
              [] tag = ReturnBitfieldsParamGroupCode -> DecodeReturnBitfieldsParamGroup(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroParamgrouppayload == [tag |-> UnitSequencesParamGroupCode, body |-> ZeroUnitSequencesParamGroup]

(* Each ParamGroupPayload in turn, at the values the message it names is checked at *)
CheckedParamgrouppayload ==
    { [tag |-> UnitSequencesParamGroupCode, body |-> one] : one \in CheckedUnitSequencesParamGroup }
        \cup { [tag |-> ReturnBitfieldsParamGroupCode, body |-> one] : one \in CheckedReturnBitfieldsParamGroup }

(***************************************************************************)
(* Param Group                                                             *)
(***************************************************************************)

ParamGroup ==
    [ paramGroupLength  : Sample(2),
      paramgrouppayload : Paramgrouppayload ]

EncodeParamGroup(message) ==
    message.paramGroupLength
        \o EncodeUIntBE(message.paramgrouppayload.tag, 1)
        \o EncodeParamgrouppayload(message.paramgrouppayload)

DecodeParamGroup(bytes) ==
    LET paramGroupLength == ReadBytes(bytes, 2) IN IF ~paramGroupLength.ok THEN Fail ELSE
    LET paramGroupType == ReadUIntBE(paramGroupLength.rest, 1) IN IF ~paramGroupType.ok THEN Fail ELSE
    LET paramgrouppayload == DecodeParamgrouppayload(paramGroupType.value, paramGroupType.rest) IN IF ~paramgrouppayload.ok THEN Fail ELSE
    Ok([ paramGroupLength  |-> paramGroupLength.value,
         paramgrouppayload |-> paramgrouppayload.value ], paramgrouppayload.rest)

ZeroParamGroup ==
    [ paramGroupLength  |-> [i \in 1 .. 2 |-> 0],
      paramgrouppayload |-> ZeroParamgrouppayload ]

(* Param Group at zero, then each field in turn at the values it is checked at *)
CheckedParamGroup ==
    { ZeroParamGroup }
        \cup { [ZeroParamGroup EXCEPT !.paramGroupLength = one] : one \in Sample(2) }
        \cup { [ZeroParamGroup EXCEPT !.paramgrouppayload = one] : one \in CheckedParamgrouppayload }

(* A run of Param Group, written one after another *)
RECURSIVE EncodeParamGroupList(_)
EncodeParamGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeParamGroup(Head(messages)) \o EncodeParamGroupList(Tail(messages))

(* As many Param Group as the field that counts them says *)
RECURSIVE ReadParamGroupList(_, _)
ReadParamGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeParamGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadParamGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Param Group of each kind, for the lists that carry them *)
OneParamGroup ==
    { [ZeroParamGroup EXCEPT !.paramgrouppayload = [tag |-> UnitSequencesParamGroupCode, body |-> ZeroUnitSequencesParamGroup]],
      [ZeroParamGroup EXCEPT !.paramgrouppayload = [tag |-> ReturnBitfieldsParamGroupCode, body |-> ZeroReturnBitfieldsParamGroup]] }

(***************************************************************************)
(* Login Request Message                                                   *)
(***************************************************************************)

LoginRequestMessage ==
    [ sessionSubId : Sample(4),
      username     : Sample(4),
      password     : Sample(10),
      paramGroup   : SampleLists(OneParamGroup) ]

EncodeLoginRequestMessage(message) ==
    message.sessionSubId
        \o message.username
        \o message.password
        \o EncodeUIntBE(Len(message.paramGroup), 1)
        \o EncodeParamGroupList(message.paramGroup)

DecodeLoginRequestMessage(bytes) ==
    LET sessionSubId == ReadBytes(bytes, 4) IN IF ~sessionSubId.ok THEN Fail ELSE
    LET username == ReadBytes(sessionSubId.rest, 4) IN IF ~username.ok THEN Fail ELSE
    LET password == ReadBytes(username.rest, 10) IN IF ~password.ok THEN Fail ELSE
    LET numberOfParamGroups == ReadUIntBE(password.rest, 1) IN IF ~numberOfParamGroups.ok THEN Fail ELSE
    LET paramGroup == ReadParamGroupList(numberOfParamGroups.rest, numberOfParamGroups.value) IN IF ~paramGroup.ok THEN Fail ELSE
    Ok([ sessionSubId |-> sessionSubId.value,
         username     |-> username.value,
         password     |-> password.value,
         paramGroup   |-> paramGroup.value ], paramGroup.rest)

ZeroLoginRequestMessage ==
    [ sessionSubId |-> [i \in 1 .. 4 |-> 0],
      username     |-> [i \in 1 .. 4 |-> 0],
      password     |-> [i \in 1 .. 10 |-> 0],
      paramGroup   |-> << >> ]

(* Login Request Message at zero, then each field in turn at the values it is checked at *)
CheckedLoginRequestMessage ==
    { ZeroLoginRequestMessage }
        \cup { [ZeroLoginRequestMessage EXCEPT !.sessionSubId = one] : one \in Sample(4) }
        \cup { [ZeroLoginRequestMessage EXCEPT !.username = one] : one \in Sample(4) }
        \cup { [ZeroLoginRequestMessage EXCEPT !.password = one] : one \in Sample(10) }
        \cup { [ZeroLoginRequestMessage EXCEPT !.paramGroup = one] : one \in SampleLists(OneParamGroup) }

(***************************************************************************)
(* Unit Sequences: 5 bytes                                                 *)
(***************************************************************************)

UnitSequences2 ==
    [ unitNumber   : Sample(1),
      unitSequence : Sample(4) ]

EncodeUnitSequences2(message) ==
    message.unitNumber
        \o message.unitSequence

DecodeUnitSequences2(bytes) ==
    LET unitNumber == ReadBytes(bytes, 1) IN IF ~unitNumber.ok THEN Fail ELSE
    LET unitSequence == ReadBytes(unitNumber.rest, 4) IN IF ~unitSequence.ok THEN Fail ELSE
    Ok([ unitNumber   |-> unitNumber.value,
         unitSequence |-> unitSequence.value ], unitSequence.rest)

ZeroUnitSequences2 ==
    [ unitNumber   |-> [i \in 1 .. 1 |-> 0],
      unitSequence |-> [i \in 1 .. 4 |-> 0] ]

(* Unit Sequences at zero, then each field in turn at the values it is checked at *)
CheckedUnitSequences2 ==
    { ZeroUnitSequences2 }
        \cup { [ZeroUnitSequences2 EXCEPT !.unitNumber = one] : one \in Sample(1) }
        \cup { [ZeroUnitSequences2 EXCEPT !.unitSequence = one] : one \in Sample(4) }

(* A run of Unit Sequences, written one after another *)
RECURSIVE EncodeUnitSequences2List(_)
EncodeUnitSequences2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeUnitSequences2(Head(messages)) \o EncodeUnitSequences2List(Tail(messages))

(* As many Unit Sequences as the field that counts them says *)
RECURSIVE ReadUnitSequences2List(_, _)
ReadUnitSequences2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeUnitSequences2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadUnitSequences2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Unit Sequences of each kind, for the lists that carry them *)
OneUnitSequences2 == { ZeroUnitSequences2 }

(***************************************************************************)
(* Unit Sequences: 5 bytes                                                 *)
(***************************************************************************)

UnitSequences3 ==
    [ unitNumber   : Sample(1),
      unitSequence : Sample(4) ]

EncodeUnitSequences3(message) ==
    message.unitNumber
        \o message.unitSequence

DecodeUnitSequences3(bytes) ==
    LET unitNumber == ReadBytes(bytes, 1) IN IF ~unitNumber.ok THEN Fail ELSE
    LET unitSequence == ReadBytes(unitNumber.rest, 4) IN IF ~unitSequence.ok THEN Fail ELSE
    Ok([ unitNumber   |-> unitNumber.value,
         unitSequence |-> unitSequence.value ], unitSequence.rest)

ZeroUnitSequences3 ==
    [ unitNumber   |-> [i \in 1 .. 1 |-> 0],
      unitSequence |-> [i \in 1 .. 4 |-> 0] ]

(* Unit Sequences at zero, then each field in turn at the values it is checked at *)
CheckedUnitSequences3 ==
    { ZeroUnitSequences3 }
        \cup { [ZeroUnitSequences3 EXCEPT !.unitNumber = one] : one \in Sample(1) }
        \cup { [ZeroUnitSequences3 EXCEPT !.unitSequence = one] : one \in Sample(4) }

(* A run of Unit Sequences, written one after another *)
RECURSIVE EncodeUnitSequences3List(_)
EncodeUnitSequences3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeUnitSequences3(Head(messages)) \o EncodeUnitSequences3List(Tail(messages))

(* As many Unit Sequences as the field that counts them says *)
RECURSIVE ReadUnitSequences3List(_, _)
ReadUnitSequences3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeUnitSequences3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadUnitSequences3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Unit Sequences of each kind, for the lists that carry them *)
OneUnitSequences3 == { ZeroUnitSequences3 }

(***************************************************************************)
(* Unit Sequences Param Group                                              *)
(***************************************************************************)

UnitSequencesParamGroup2 ==
    [ noUnspecifiedUnitReplay : Sample(1),
      unitSequences           : SampleLists(OneUnitSequences3) ]

EncodeUnitSequencesParamGroup2(message) ==
    message.noUnspecifiedUnitReplay
        \o EncodeUIntBE(Len(message.unitSequences), 1)
        \o EncodeUnitSequences3List(message.unitSequences)

DecodeUnitSequencesParamGroup2(bytes) ==
    LET noUnspecifiedUnitReplay == ReadBytes(bytes, 1) IN IF ~noUnspecifiedUnitReplay.ok THEN Fail ELSE
    LET numberOfUnits == ReadUIntBE(noUnspecifiedUnitReplay.rest, 1) IN IF ~numberOfUnits.ok THEN Fail ELSE
    LET unitSequences == ReadUnitSequences3List(numberOfUnits.rest, numberOfUnits.value) IN IF ~unitSequences.ok THEN Fail ELSE
    Ok([ noUnspecifiedUnitReplay |-> noUnspecifiedUnitReplay.value,
         unitSequences           |-> unitSequences.value ], unitSequences.rest)

ZeroUnitSequencesParamGroup2 ==
    [ noUnspecifiedUnitReplay |-> [i \in 1 .. 1 |-> 0],
      unitSequences           |-> << >> ]

(* Unit Sequences Param Group at zero, then each field in turn at the values it is checked at *)
CheckedUnitSequencesParamGroup2 ==
    { ZeroUnitSequencesParamGroup2 }
        \cup { [ZeroUnitSequencesParamGroup2 EXCEPT !.noUnspecifiedUnitReplay = one] : one \in Sample(1) }
        \cup { [ZeroUnitSequencesParamGroup2 EXCEPT !.unitSequences = one] : one \in SampleLists(OneUnitSequences3) }

(***************************************************************************)
(* Return Bitfields Param Group                                            *)
(***************************************************************************)

ReturnBitfieldsParamGroup2 ==
    [ messageType             : Sample(1),
      numberOfReturnBitfields : 0 .. 255,
      returnBitfield1         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield2         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield3         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield4         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield5         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield6         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield7         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield8         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield9         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield10        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield11        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield12        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield13        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield14        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield15        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield16        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield17        : { << >> } \cup { <<held>> : held \in Sample(1) } ]

EncodeReturnBitfieldsParamGroup2(message) ==
    message.messageType
        \o EncodeUIntBE(message.numberOfReturnBitfields, 1)
        \o (IF message.returnBitfield1 = << >> THEN << >> ELSE message.returnBitfield1[1])
        \o (IF message.returnBitfield2 = << >> THEN << >> ELSE message.returnBitfield2[1])
        \o (IF message.returnBitfield3 = << >> THEN << >> ELSE message.returnBitfield3[1])
        \o (IF message.returnBitfield4 = << >> THEN << >> ELSE message.returnBitfield4[1])
        \o (IF message.returnBitfield5 = << >> THEN << >> ELSE message.returnBitfield5[1])
        \o (IF message.returnBitfield6 = << >> THEN << >> ELSE message.returnBitfield6[1])
        \o (IF message.returnBitfield7 = << >> THEN << >> ELSE message.returnBitfield7[1])
        \o (IF message.returnBitfield8 = << >> THEN << >> ELSE message.returnBitfield8[1])
        \o (IF message.returnBitfield9 = << >> THEN << >> ELSE message.returnBitfield9[1])
        \o (IF message.returnBitfield10 = << >> THEN << >> ELSE message.returnBitfield10[1])
        \o (IF message.returnBitfield11 = << >> THEN << >> ELSE message.returnBitfield11[1])
        \o (IF message.returnBitfield12 = << >> THEN << >> ELSE message.returnBitfield12[1])
        \o (IF message.returnBitfield13 = << >> THEN << >> ELSE message.returnBitfield13[1])
        \o (IF message.returnBitfield14 = << >> THEN << >> ELSE message.returnBitfield14[1])
        \o (IF message.returnBitfield15 = << >> THEN << >> ELSE message.returnBitfield15[1])
        \o (IF message.returnBitfield16 = << >> THEN << >> ELSE message.returnBitfield16[1])
        \o (IF message.returnBitfield17 = << >> THEN << >> ELSE message.returnBitfield17[1])

DecodeReturnBitfieldsParamGroup2(bytes) ==
    LET messageType == ReadBytes(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET numberOfReturnBitfields == ReadUIntBE(messageType.rest, 1) IN IF ~numberOfReturnBitfields.ok THEN Fail ELSE
    LET returnBitfield1 == ReadWhen(numberOfReturnBitfields.value >= 1, ReadBytes(numberOfReturnBitfields.rest, 1), numberOfReturnBitfields.rest) IN IF ~returnBitfield1.ok THEN Fail ELSE
    LET returnBitfield2 == ReadWhen(numberOfReturnBitfields.value >= 2, ReadBytes(returnBitfield1.rest, 1), returnBitfield1.rest) IN IF ~returnBitfield2.ok THEN Fail ELSE
    LET returnBitfield3 == ReadWhen(numberOfReturnBitfields.value >= 3, ReadBytes(returnBitfield2.rest, 1), returnBitfield2.rest) IN IF ~returnBitfield3.ok THEN Fail ELSE
    LET returnBitfield4 == ReadWhen(numberOfReturnBitfields.value >= 4, ReadBytes(returnBitfield3.rest, 1), returnBitfield3.rest) IN IF ~returnBitfield4.ok THEN Fail ELSE
    LET returnBitfield5 == ReadWhen(numberOfReturnBitfields.value >= 5, ReadBytes(returnBitfield4.rest, 1), returnBitfield4.rest) IN IF ~returnBitfield5.ok THEN Fail ELSE
    LET returnBitfield6 == ReadWhen(numberOfReturnBitfields.value >= 6, ReadBytes(returnBitfield5.rest, 1), returnBitfield5.rest) IN IF ~returnBitfield6.ok THEN Fail ELSE
    LET returnBitfield7 == ReadWhen(numberOfReturnBitfields.value >= 7, ReadBytes(returnBitfield6.rest, 1), returnBitfield6.rest) IN IF ~returnBitfield7.ok THEN Fail ELSE
    LET returnBitfield8 == ReadWhen(numberOfReturnBitfields.value >= 8, ReadBytes(returnBitfield7.rest, 1), returnBitfield7.rest) IN IF ~returnBitfield8.ok THEN Fail ELSE
    LET returnBitfield9 == ReadWhen(numberOfReturnBitfields.value >= 9, ReadBytes(returnBitfield8.rest, 1), returnBitfield8.rest) IN IF ~returnBitfield9.ok THEN Fail ELSE
    LET returnBitfield10 == ReadWhen(numberOfReturnBitfields.value >= 10, ReadBytes(returnBitfield9.rest, 1), returnBitfield9.rest) IN IF ~returnBitfield10.ok THEN Fail ELSE
    LET returnBitfield11 == ReadWhen(numberOfReturnBitfields.value >= 11, ReadBytes(returnBitfield10.rest, 1), returnBitfield10.rest) IN IF ~returnBitfield11.ok THEN Fail ELSE
    LET returnBitfield12 == ReadWhen(numberOfReturnBitfields.value >= 12, ReadBytes(returnBitfield11.rest, 1), returnBitfield11.rest) IN IF ~returnBitfield12.ok THEN Fail ELSE
    LET returnBitfield13 == ReadWhen(numberOfReturnBitfields.value >= 13, ReadBytes(returnBitfield12.rest, 1), returnBitfield12.rest) IN IF ~returnBitfield13.ok THEN Fail ELSE
    LET returnBitfield14 == ReadWhen(numberOfReturnBitfields.value >= 14, ReadBytes(returnBitfield13.rest, 1), returnBitfield13.rest) IN IF ~returnBitfield14.ok THEN Fail ELSE
    LET returnBitfield15 == ReadWhen(numberOfReturnBitfields.value >= 15, ReadBytes(returnBitfield14.rest, 1), returnBitfield14.rest) IN IF ~returnBitfield15.ok THEN Fail ELSE
    LET returnBitfield16 == ReadWhen(numberOfReturnBitfields.value >= 16, ReadBytes(returnBitfield15.rest, 1), returnBitfield15.rest) IN IF ~returnBitfield16.ok THEN Fail ELSE
    LET returnBitfield17 == ReadWhen(numberOfReturnBitfields.value >= 17, ReadBytes(returnBitfield16.rest, 1), returnBitfield16.rest) IN IF ~returnBitfield17.ok THEN Fail ELSE
    Ok([ messageType             |-> messageType.value,
         numberOfReturnBitfields |-> numberOfReturnBitfields.value,
         returnBitfield1         |-> returnBitfield1.value,
         returnBitfield2         |-> returnBitfield2.value,
         returnBitfield3         |-> returnBitfield3.value,
         returnBitfield4         |-> returnBitfield4.value,
         returnBitfield5         |-> returnBitfield5.value,
         returnBitfield6         |-> returnBitfield6.value,
         returnBitfield7         |-> returnBitfield7.value,
         returnBitfield8         |-> returnBitfield8.value,
         returnBitfield9         |-> returnBitfield9.value,
         returnBitfield10        |-> returnBitfield10.value,
         returnBitfield11        |-> returnBitfield11.value,
         returnBitfield12        |-> returnBitfield12.value,
         returnBitfield13        |-> returnBitfield13.value,
         returnBitfield14        |-> returnBitfield14.value,
         returnBitfield15        |-> returnBitfield15.value,
         returnBitfield16        |-> returnBitfield16.value,
         returnBitfield17        |-> returnBitfield17.value ], returnBitfield17.rest)

(* Return Bitfields Param Group with each field marked present by fields before it there exactly where they say *)
SettleReturnBitfieldsParamGroup2(message) ==
    LET settled1 == [message EXCEPT !.returnBitfield1 = IF message.numberOfReturnBitfields >= 1 THEN (IF message.returnBitfield1 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE message.returnBitfield1) ELSE << >>]
        settled2 == [settled1 EXCEPT !.returnBitfield2 = IF settled1.numberOfReturnBitfields >= 2 THEN (IF settled1.returnBitfield2 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled1.returnBitfield2) ELSE << >>]
        settled3 == [settled2 EXCEPT !.returnBitfield3 = IF settled2.numberOfReturnBitfields >= 3 THEN (IF settled2.returnBitfield3 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled2.returnBitfield3) ELSE << >>]
        settled4 == [settled3 EXCEPT !.returnBitfield4 = IF settled3.numberOfReturnBitfields >= 4 THEN (IF settled3.returnBitfield4 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled3.returnBitfield4) ELSE << >>]
        settled5 == [settled4 EXCEPT !.returnBitfield5 = IF settled4.numberOfReturnBitfields >= 5 THEN (IF settled4.returnBitfield5 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled4.returnBitfield5) ELSE << >>]
        settled6 == [settled5 EXCEPT !.returnBitfield6 = IF settled5.numberOfReturnBitfields >= 6 THEN (IF settled5.returnBitfield6 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled5.returnBitfield6) ELSE << >>]
        settled7 == [settled6 EXCEPT !.returnBitfield7 = IF settled6.numberOfReturnBitfields >= 7 THEN (IF settled6.returnBitfield7 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled6.returnBitfield7) ELSE << >>]
        settled8 == [settled7 EXCEPT !.returnBitfield8 = IF settled7.numberOfReturnBitfields >= 8 THEN (IF settled7.returnBitfield8 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled7.returnBitfield8) ELSE << >>]
        settled9 == [settled8 EXCEPT !.returnBitfield9 = IF settled8.numberOfReturnBitfields >= 9 THEN (IF settled8.returnBitfield9 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled8.returnBitfield9) ELSE << >>]
        settled10 == [settled9 EXCEPT !.returnBitfield10 = IF settled9.numberOfReturnBitfields >= 10 THEN (IF settled9.returnBitfield10 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled9.returnBitfield10) ELSE << >>]
        settled11 == [settled10 EXCEPT !.returnBitfield11 = IF settled10.numberOfReturnBitfields >= 11 THEN (IF settled10.returnBitfield11 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled10.returnBitfield11) ELSE << >>]
        settled12 == [settled11 EXCEPT !.returnBitfield12 = IF settled11.numberOfReturnBitfields >= 12 THEN (IF settled11.returnBitfield12 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled11.returnBitfield12) ELSE << >>]
        settled13 == [settled12 EXCEPT !.returnBitfield13 = IF settled12.numberOfReturnBitfields >= 13 THEN (IF settled12.returnBitfield13 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled12.returnBitfield13) ELSE << >>]
        settled14 == [settled13 EXCEPT !.returnBitfield14 = IF settled13.numberOfReturnBitfields >= 14 THEN (IF settled13.returnBitfield14 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled13.returnBitfield14) ELSE << >>]
        settled15 == [settled14 EXCEPT !.returnBitfield15 = IF settled14.numberOfReturnBitfields >= 15 THEN (IF settled14.returnBitfield15 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled14.returnBitfield15) ELSE << >>]
        settled16 == [settled15 EXCEPT !.returnBitfield16 = IF settled15.numberOfReturnBitfields >= 16 THEN (IF settled15.returnBitfield16 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled15.returnBitfield16) ELSE << >>]
        settled17 == [settled16 EXCEPT !.returnBitfield17 = IF settled16.numberOfReturnBitfields >= 17 THEN (IF settled16.returnBitfield17 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled16.returnBitfield17) ELSE << >>]
    IN  settled17

ZeroReturnBitfieldsParamGroup2 ==
    SettleReturnBitfieldsParamGroup2([ messageType             |-> [i \in 1 .. 1 |-> 0],
                                       numberOfReturnBitfields |-> 0,
                                       returnBitfield1         |-> << >>,
                                       returnBitfield2         |-> << >>,
                                       returnBitfield3         |-> << >>,
                                       returnBitfield4         |-> << >>,
                                       returnBitfield5         |-> << >>,
                                       returnBitfield6         |-> << >>,
                                       returnBitfield7         |-> << >>,
                                       returnBitfield8         |-> << >>,
                                       returnBitfield9         |-> << >>,
                                       returnBitfield10        |-> << >>,
                                       returnBitfield11        |-> << >>,
                                       returnBitfield12        |-> << >>,
                                       returnBitfield13        |-> << >>,
                                       returnBitfield14        |-> << >>,
                                       returnBitfield15        |-> << >>,
                                       returnBitfield16        |-> << >>,
                                       returnBitfield17        |-> << >> ])

(* Return Bitfields Param Group at zero, then each field in turn at the values it is checked at *)
CheckedReturnBitfieldsParamGroup2 ==
    { ZeroReturnBitfieldsParamGroup2 }
        \cup { SettleReturnBitfieldsParamGroup2([ZeroReturnBitfieldsParamGroup2 EXCEPT !.messageType = one]) : one \in Sample(1) }
        \cup { SettleReturnBitfieldsParamGroup2([ZeroReturnBitfieldsParamGroup2 EXCEPT !.numberOfReturnBitfields = one]) : one \in {0, 1, 255} }
        \cup { SettleReturnBitfieldsParamGroup2([ZeroReturnBitfieldsParamGroup2 EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup2([ZeroReturnBitfieldsParamGroup2 EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup2([ZeroReturnBitfieldsParamGroup2 EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup2([ZeroReturnBitfieldsParamGroup2 EXCEPT !.numberOfReturnBitfields = 4, !.returnBitfield4 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup2([ZeroReturnBitfieldsParamGroup2 EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup2([ZeroReturnBitfieldsParamGroup2 EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup2([ZeroReturnBitfieldsParamGroup2 EXCEPT !.numberOfReturnBitfields = 7, !.returnBitfield7 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup2([ZeroReturnBitfieldsParamGroup2 EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup2([ZeroReturnBitfieldsParamGroup2 EXCEPT !.numberOfReturnBitfields = 9, !.returnBitfield9 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup2([ZeroReturnBitfieldsParamGroup2 EXCEPT !.numberOfReturnBitfields = 10, !.returnBitfield10 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup2([ZeroReturnBitfieldsParamGroup2 EXCEPT !.numberOfReturnBitfields = 11, !.returnBitfield11 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup2([ZeroReturnBitfieldsParamGroup2 EXCEPT !.numberOfReturnBitfields = 12, !.returnBitfield12 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup2([ZeroReturnBitfieldsParamGroup2 EXCEPT !.numberOfReturnBitfields = 13, !.returnBitfield13 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup2([ZeroReturnBitfieldsParamGroup2 EXCEPT !.numberOfReturnBitfields = 14, !.returnBitfield14 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup2([ZeroReturnBitfieldsParamGroup2 EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield15 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup2([ZeroReturnBitfieldsParamGroup2 EXCEPT !.numberOfReturnBitfields = 16, !.returnBitfield16 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleReturnBitfieldsParamGroup2([ZeroReturnBitfieldsParamGroup2 EXCEPT !.numberOfReturnBitfields = 17, !.returnBitfield17 = one]) : one \in { <<held>> : held \in Sample(1) } }

(***************************************************************************)
(* ParamGroupPayload, selected by Param Group Type                         *)
(***************************************************************************)

UnitSequencesParamGroupCode2 == 128  \* 0x80
ReturnBitfieldsParamGroupCode2 == 129  \* 0x81

Paramgrouppayload2 ==
    [ tag : {UnitSequencesParamGroupCode2}, body : UnitSequencesParamGroup2 ]
        \cup [ tag : {ReturnBitfieldsParamGroupCode2}, body : ReturnBitfieldsParamGroup2 ]

EncodeParamgrouppayload2(message) ==
    CASE message.tag = UnitSequencesParamGroupCode2 -> EncodeUnitSequencesParamGroup2(message.body)
      [] message.tag = ReturnBitfieldsParamGroupCode2 -> EncodeReturnBitfieldsParamGroup2(message.body)

DecodeParamgrouppayload2(tag, bytes) ==
    LET read ==
            CASE tag = UnitSequencesParamGroupCode2 -> DecodeUnitSequencesParamGroup2(bytes)
              [] tag = ReturnBitfieldsParamGroupCode2 -> DecodeReturnBitfieldsParamGroup2(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroParamgrouppayload2 == [tag |-> UnitSequencesParamGroupCode2, body |-> ZeroUnitSequencesParamGroup2]

(* Each ParamGroupPayload in turn, at the values the message it names is checked at *)
CheckedParamgrouppayload2 ==
    { [tag |-> UnitSequencesParamGroupCode2, body |-> one] : one \in CheckedUnitSequencesParamGroup2 }
        \cup { [tag |-> ReturnBitfieldsParamGroupCode2, body |-> one] : one \in CheckedReturnBitfieldsParamGroup2 }

(***************************************************************************)
(* Param Group                                                             *)
(***************************************************************************)

ParamGroup2 ==
    [ paramGroupLength  : Sample(2),
      paramgrouppayload : Paramgrouppayload2 ]

EncodeParamGroup2(message) ==
    message.paramGroupLength
        \o EncodeUIntBE(message.paramgrouppayload.tag, 1)
        \o EncodeParamgrouppayload2(message.paramgrouppayload)

DecodeParamGroup2(bytes) ==
    LET paramGroupLength == ReadBytes(bytes, 2) IN IF ~paramGroupLength.ok THEN Fail ELSE
    LET paramGroupType == ReadUIntBE(paramGroupLength.rest, 1) IN IF ~paramGroupType.ok THEN Fail ELSE
    LET paramgrouppayload == DecodeParamgrouppayload2(paramGroupType.value, paramGroupType.rest) IN IF ~paramgrouppayload.ok THEN Fail ELSE
    Ok([ paramGroupLength  |-> paramGroupLength.value,
         paramgrouppayload |-> paramgrouppayload.value ], paramgrouppayload.rest)

ZeroParamGroup2 ==
    [ paramGroupLength  |-> [i \in 1 .. 2 |-> 0],
      paramgrouppayload |-> ZeroParamgrouppayload2 ]

(* Param Group at zero, then each field in turn at the values it is checked at *)
CheckedParamGroup2 ==
    { ZeroParamGroup2 }
        \cup { [ZeroParamGroup2 EXCEPT !.paramGroupLength = one] : one \in Sample(2) }
        \cup { [ZeroParamGroup2 EXCEPT !.paramgrouppayload = one] : one \in CheckedParamgrouppayload2 }

(* A run of Param Group, written one after another *)
RECURSIVE EncodeParamGroup2List(_)
EncodeParamGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeParamGroup2(Head(messages)) \o EncodeParamGroup2List(Tail(messages))

(* As many Param Group as the field that counts them says *)
RECURSIVE ReadParamGroup2List(_, _)
ReadParamGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeParamGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadParamGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Param Group of each kind, for the lists that carry them *)
OneParamGroup2 ==
    { [ZeroParamGroup2 EXCEPT !.paramgrouppayload = [tag |-> UnitSequencesParamGroupCode2, body |-> ZeroUnitSequencesParamGroup2]],
      [ZeroParamGroup2 EXCEPT !.paramgrouppayload = [tag |-> ReturnBitfieldsParamGroupCode2, body |-> ZeroReturnBitfieldsParamGroup2]] }

(***************************************************************************)
(* Login Response Message                                                  *)
(***************************************************************************)

LoginResponseMessage ==
    [ loginResponseStatus        : Sample(1),
      loginResponseText          : Sample(60),
      noUnspecifiedUnitReplay    : Sample(1),
      lastReceivedSequenceNumber : Sample(4),
      unitSequences              : SampleLists(OneUnitSequences2),
      paramGroup                 : SampleLists(OneParamGroup2) ]

EncodeLoginResponseMessage(message) ==
    message.loginResponseStatus
        \o message.loginResponseText
        \o message.noUnspecifiedUnitReplay
        \o message.lastReceivedSequenceNumber
        \o EncodeUIntBE(Len(message.unitSequences), 1)
        \o EncodeUnitSequences2List(message.unitSequences)
        \o EncodeUIntBE(Len(message.paramGroup), 1)
        \o EncodeParamGroup2List(message.paramGroup)

DecodeLoginResponseMessage(bytes) ==
    LET loginResponseStatus == ReadBytes(bytes, 1) IN IF ~loginResponseStatus.ok THEN Fail ELSE
    LET loginResponseText == ReadBytes(loginResponseStatus.rest, 60) IN IF ~loginResponseText.ok THEN Fail ELSE
    LET noUnspecifiedUnitReplay == ReadBytes(loginResponseText.rest, 1) IN IF ~noUnspecifiedUnitReplay.ok THEN Fail ELSE
    LET lastReceivedSequenceNumber == ReadBytes(noUnspecifiedUnitReplay.rest, 4) IN IF ~lastReceivedSequenceNumber.ok THEN Fail ELSE
    LET numberOfUnits == ReadUIntBE(lastReceivedSequenceNumber.rest, 1) IN IF ~numberOfUnits.ok THEN Fail ELSE
    LET unitSequences == ReadUnitSequences2List(numberOfUnits.rest, numberOfUnits.value) IN IF ~unitSequences.ok THEN Fail ELSE
    LET numberOfParamGroups == ReadUIntBE(unitSequences.rest, 1) IN IF ~numberOfParamGroups.ok THEN Fail ELSE
    LET paramGroup == ReadParamGroup2List(numberOfParamGroups.rest, numberOfParamGroups.value) IN IF ~paramGroup.ok THEN Fail ELSE
    Ok([ loginResponseStatus        |-> loginResponseStatus.value,
         loginResponseText          |-> loginResponseText.value,
         noUnspecifiedUnitReplay    |-> noUnspecifiedUnitReplay.value,
         lastReceivedSequenceNumber |-> lastReceivedSequenceNumber.value,
         unitSequences              |-> unitSequences.value,
         paramGroup                 |-> paramGroup.value ], paramGroup.rest)

ZeroLoginResponseMessage ==
    [ loginResponseStatus        |-> [i \in 1 .. 1 |-> 0],
      loginResponseText          |-> [i \in 1 .. 60 |-> 0],
      noUnspecifiedUnitReplay    |-> [i \in 1 .. 1 |-> 0],
      lastReceivedSequenceNumber |-> [i \in 1 .. 4 |-> 0],
      unitSequences              |-> << >>,
      paramGroup                 |-> << >> ]

(* Login Response Message at zero, then each field in turn at the values it is checked at *)
CheckedLoginResponseMessage ==
    { ZeroLoginResponseMessage }
        \cup { [ZeroLoginResponseMessage EXCEPT !.loginResponseStatus = one] : one \in Sample(1) }
        \cup { [ZeroLoginResponseMessage EXCEPT !.loginResponseText = one] : one \in Sample(60) }
        \cup { [ZeroLoginResponseMessage EXCEPT !.noUnspecifiedUnitReplay = one] : one \in Sample(1) }
        \cup { [ZeroLoginResponseMessage EXCEPT !.lastReceivedSequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroLoginResponseMessage EXCEPT !.unitSequences = one] : one \in SampleLists(OneUnitSequences2) }
        \cup { [ZeroLoginResponseMessage EXCEPT !.paramGroup = one] : one \in SampleLists(OneParamGroup2) }

(***************************************************************************)
(* Unit Sequences: 5 bytes                                                 *)
(***************************************************************************)

UnitSequences4 ==
    [ unitNumber   : Sample(1),
      unitSequence : Sample(4) ]

EncodeUnitSequences4(message) ==
    message.unitNumber
        \o message.unitSequence

DecodeUnitSequences4(bytes) ==
    LET unitNumber == ReadBytes(bytes, 1) IN IF ~unitNumber.ok THEN Fail ELSE
    LET unitSequence == ReadBytes(unitNumber.rest, 4) IN IF ~unitSequence.ok THEN Fail ELSE
    Ok([ unitNumber   |-> unitNumber.value,
         unitSequence |-> unitSequence.value ], unitSequence.rest)

ZeroUnitSequences4 ==
    [ unitNumber   |-> [i \in 1 .. 1 |-> 0],
      unitSequence |-> [i \in 1 .. 4 |-> 0] ]

(* Unit Sequences at zero, then each field in turn at the values it is checked at *)
CheckedUnitSequences4 ==
    { ZeroUnitSequences4 }
        \cup { [ZeroUnitSequences4 EXCEPT !.unitNumber = one] : one \in Sample(1) }
        \cup { [ZeroUnitSequences4 EXCEPT !.unitSequence = one] : one \in Sample(4) }

(* A run of Unit Sequences, written one after another *)
RECURSIVE EncodeUnitSequences4List(_)
EncodeUnitSequences4List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeUnitSequences4(Head(messages)) \o EncodeUnitSequences4List(Tail(messages))

(* As many Unit Sequences as the field that counts them says *)
RECURSIVE ReadUnitSequences4List(_, _)
ReadUnitSequences4List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeUnitSequences4(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadUnitSequences4List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Unit Sequences of each kind, for the lists that carry them *)
OneUnitSequences4 == { ZeroUnitSequences4 }

(***************************************************************************)
(* Logout Message                                                          *)
(***************************************************************************)

LogoutMessage ==
    [ logoutReason               : Sample(1),
      logoutReasonText           : Sample(60),
      lastReceivedSequenceNumber : Sample(4),
      unitSequences              : SampleLists(OneUnitSequences4) ]

EncodeLogoutMessage(message) ==
    message.logoutReason
        \o message.logoutReasonText
        \o message.lastReceivedSequenceNumber
        \o EncodeUIntBE(Len(message.unitSequences), 1)
        \o EncodeUnitSequences4List(message.unitSequences)

DecodeLogoutMessage(bytes) ==
    LET logoutReason == ReadBytes(bytes, 1) IN IF ~logoutReason.ok THEN Fail ELSE
    LET logoutReasonText == ReadBytes(logoutReason.rest, 60) IN IF ~logoutReasonText.ok THEN Fail ELSE
    LET lastReceivedSequenceNumber == ReadBytes(logoutReasonText.rest, 4) IN IF ~lastReceivedSequenceNumber.ok THEN Fail ELSE
    LET numberOfUnits == ReadUIntBE(lastReceivedSequenceNumber.rest, 1) IN IF ~numberOfUnits.ok THEN Fail ELSE
    LET unitSequences == ReadUnitSequences4List(numberOfUnits.rest, numberOfUnits.value) IN IF ~unitSequences.ok THEN Fail ELSE
    Ok([ logoutReason               |-> logoutReason.value,
         logoutReasonText           |-> logoutReasonText.value,
         lastReceivedSequenceNumber |-> lastReceivedSequenceNumber.value,
         unitSequences              |-> unitSequences.value ], unitSequences.rest)

ZeroLogoutMessage ==
    [ logoutReason               |-> [i \in 1 .. 1 |-> 0],
      logoutReasonText           |-> [i \in 1 .. 60 |-> 0],
      lastReceivedSequenceNumber |-> [i \in 1 .. 4 |-> 0],
      unitSequences              |-> << >> ]

(* Logout Message at zero, then each field in turn at the values it is checked at *)
CheckedLogoutMessage ==
    { ZeroLogoutMessage }
        \cup { [ZeroLogoutMessage EXCEPT !.logoutReason = one] : one \in Sample(1) }
        \cup { [ZeroLogoutMessage EXCEPT !.logoutReasonText = one] : one \in Sample(60) }
        \cup { [ZeroLogoutMessage EXCEPT !.lastReceivedSequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroLogoutMessage EXCEPT !.unitSequences = one] : one \in SampleLists(OneUnitSequences4) }

(***************************************************************************)
(* New Order Message                                                       *)
(***************************************************************************)

NewOrderMessage ==
    [ clOrdId                   : Sample(20),
      side                      : Sample(1),
      orderQty                  : Sample(4),
      numberOfNewOrderBitfields : 0 .. 255,
      newOrderBitfield1         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      newOrderBitfield2         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      newOrderBitfield3         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      newOrderBitfield4         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      newOrderBitfield5         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      newOrderBitfield6         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      newOrderBitfield7         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      clearingFirm              : { << >> } \cup { <<held>> : held \in Sample(4) },
      clearingAccount           : { << >> } \cup { <<held>> : held \in Sample(4) },
      price                     : { << >> } \cup { <<held>> : held \in Sample(8) },
      execInst                  : { << >> } \cup { <<held>> : held \in Sample(1) },
      ordType                   : { << >> } \cup { <<held>> : held \in Sample(1) },
      timeInForce               : { << >> } \cup { <<held>> : held \in Sample(1) },
      minQty                    : { << >> } \cup { <<held>> : held \in Sample(4) },
      maxFloor                  : { << >> } \cup { <<held>> : held \in Sample(4) },
      symbol                    : { << >> } \cup { <<held>> : held \in Sample(8) },
      symbolSfx                 : { << >> } \cup { <<held>> : held \in Sample(8) },
      capacity                  : { << >> } \cup { <<held>> : held \in Sample(1) },
      routingInst               : { << >> } \cup { <<held>> : held \in Sample(4) },
      account                   : { << >> } \cup { <<held>> : held \in Sample(16) },
      displayIndicator          : { << >> } \cup { <<held>> : held \in Sample(1) },
      maxRemovePct              : { << >> } \cup { <<held>> : held \in Sample(1) },
      discretionAmount          : { << >> } \cup { <<held>> : held \in Sample(2) },
      pegDifference             : { << >> } \cup { <<held>> : held \in Sample(8) },
      preventMatch              : { << >> } \cup { <<held>> : held \in Sample(3) },
      locateReqd                : { << >> } \cup { <<held>> : held \in Sample(1) },
      expireTime                : { << >> } \cup { <<held>> : held \in Sample(8) },
      riskReset                 : { << >> } \cup { <<held>> : held \in Sample(8) },
      attributedQuote           : { << >> } \cup { <<held>> : held \in Sample(1) },
      extExecInst               : { << >> } \cup { <<held>> : held \in Sample(1) },
      displayRange              : { << >> } \cup { <<held>> : held \in Sample(4) },
      stopPx                    : { << >> } \cup { <<held>> : held \in Sample(8) },
      routStrategy              : { << >> } \cup { <<held>> : held \in Sample(6) },
      routeDeliveryMethod       : { << >> } \cup { <<held>> : held \in Sample(3) },
      exDestination             : { << >> } \cup { <<held>> : held \in Sample(1) },
      echoText                  : { << >> } \cup { <<held>> : held \in Sample(64) },
      customGroupId             : { << >> } \cup { <<held>> : held \in Sample(2) } ]

EncodeNewOrderMessage(message) ==
    message.clOrdId
        \o message.side
        \o message.orderQty
        \o EncodeUIntBE(message.numberOfNewOrderBitfields, 1)
        \o (IF message.newOrderBitfield1 = << >> THEN << >> ELSE EncodeUIntLE(message.newOrderBitfield1[1], 1))
        \o (IF message.newOrderBitfield2 = << >> THEN << >> ELSE EncodeUIntLE(message.newOrderBitfield2[1], 1))
        \o (IF message.newOrderBitfield3 = << >> THEN << >> ELSE EncodeUIntLE(message.newOrderBitfield3[1], 1))
        \o (IF message.newOrderBitfield4 = << >> THEN << >> ELSE EncodeUIntLE(message.newOrderBitfield4[1], 1))
        \o (IF message.newOrderBitfield5 = << >> THEN << >> ELSE EncodeUIntLE(message.newOrderBitfield5[1], 1))
        \o (IF message.newOrderBitfield6 = << >> THEN << >> ELSE EncodeUIntLE(message.newOrderBitfield6[1], 1))
        \o (IF message.newOrderBitfield7 = << >> THEN << >> ELSE EncodeUIntLE(message.newOrderBitfield7[1], 1))
        \o (IF message.clearingFirm = << >> THEN << >> ELSE message.clearingFirm[1])
        \o (IF message.clearingAccount = << >> THEN << >> ELSE message.clearingAccount[1])
        \o (IF message.price = << >> THEN << >> ELSE message.price[1])
        \o (IF message.execInst = << >> THEN << >> ELSE message.execInst[1])
        \o (IF message.ordType = << >> THEN << >> ELSE message.ordType[1])
        \o (IF message.timeInForce = << >> THEN << >> ELSE message.timeInForce[1])
        \o (IF message.minQty = << >> THEN << >> ELSE message.minQty[1])
        \o (IF message.maxFloor = << >> THEN << >> ELSE message.maxFloor[1])
        \o (IF message.symbol = << >> THEN << >> ELSE message.symbol[1])
        \o (IF message.symbolSfx = << >> THEN << >> ELSE message.symbolSfx[1])
        \o (IF message.capacity = << >> THEN << >> ELSE message.capacity[1])
        \o (IF message.routingInst = << >> THEN << >> ELSE message.routingInst[1])
        \o (IF message.account = << >> THEN << >> ELSE message.account[1])
        \o (IF message.displayIndicator = << >> THEN << >> ELSE message.displayIndicator[1])
        \o (IF message.maxRemovePct = << >> THEN << >> ELSE message.maxRemovePct[1])
        \o (IF message.discretionAmount = << >> THEN << >> ELSE message.discretionAmount[1])
        \o (IF message.pegDifference = << >> THEN << >> ELSE message.pegDifference[1])
        \o (IF message.preventMatch = << >> THEN << >> ELSE message.preventMatch[1])
        \o (IF message.locateReqd = << >> THEN << >> ELSE message.locateReqd[1])
        \o (IF message.expireTime = << >> THEN << >> ELSE message.expireTime[1])
        \o (IF message.riskReset = << >> THEN << >> ELSE message.riskReset[1])
        \o (IF message.attributedQuote = << >> THEN << >> ELSE message.attributedQuote[1])
        \o (IF message.extExecInst = << >> THEN << >> ELSE message.extExecInst[1])
        \o (IF message.displayRange = << >> THEN << >> ELSE message.displayRange[1])
        \o (IF message.stopPx = << >> THEN << >> ELSE message.stopPx[1])
        \o (IF message.routStrategy = << >> THEN << >> ELSE message.routStrategy[1])
        \o (IF message.routeDeliveryMethod = << >> THEN << >> ELSE message.routeDeliveryMethod[1])
        \o (IF message.exDestination = << >> THEN << >> ELSE message.exDestination[1])
        \o (IF message.echoText = << >> THEN << >> ELSE message.echoText[1])
        \o (IF message.customGroupId = << >> THEN << >> ELSE message.customGroupId[1])

DecodeNewOrderMessage(bytes) ==
    LET clOrdId == ReadBytes(bytes, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET side == ReadBytes(clOrdId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderQty == ReadBytes(side.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET numberOfNewOrderBitfields == ReadUIntBE(orderQty.rest, 1) IN IF ~numberOfNewOrderBitfields.ok THEN Fail ELSE
    LET newOrderBitfield1 == ReadWhen(numberOfNewOrderBitfields.value >= 1, ReadUIntLE(numberOfNewOrderBitfields.rest, 1), numberOfNewOrderBitfields.rest) IN IF ~newOrderBitfield1.ok THEN Fail ELSE
    LET newOrderBitfield2 == ReadWhen(numberOfNewOrderBitfields.value >= 2, ReadUIntLE(newOrderBitfield1.rest, 1), newOrderBitfield1.rest) IN IF ~newOrderBitfield2.ok THEN Fail ELSE
    LET newOrderBitfield3 == ReadWhen(numberOfNewOrderBitfields.value >= 3, ReadUIntLE(newOrderBitfield2.rest, 1), newOrderBitfield2.rest) IN IF ~newOrderBitfield3.ok THEN Fail ELSE
    LET newOrderBitfield4 == ReadWhen(numberOfNewOrderBitfields.value >= 4, ReadUIntLE(newOrderBitfield3.rest, 1), newOrderBitfield3.rest) IN IF ~newOrderBitfield4.ok THEN Fail ELSE
    LET newOrderBitfield5 == ReadWhen(numberOfNewOrderBitfields.value >= 5, ReadUIntLE(newOrderBitfield4.rest, 1), newOrderBitfield4.rest) IN IF ~newOrderBitfield5.ok THEN Fail ELSE
    LET newOrderBitfield6 == ReadWhen(numberOfNewOrderBitfields.value >= 6, ReadUIntLE(newOrderBitfield5.rest, 1), newOrderBitfield5.rest) IN IF ~newOrderBitfield6.ok THEN Fail ELSE
    LET newOrderBitfield7 == ReadWhen(numberOfNewOrderBitfields.value >= 7, ReadUIntLE(newOrderBitfield6.rest, 1), newOrderBitfield6.rest) IN IF ~newOrderBitfield7.ok THEN Fail ELSE
    LET clearingFirm == ReadWhen(numberOfNewOrderBitfields.value >= 1 /\ (newOrderBitfield1.value # << >> /\ newOrderBitfield1.value[1] % 2 > 0), ReadBytes(newOrderBitfield7.rest, 4), newOrderBitfield7.rest) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET clearingAccount == ReadWhen(numberOfNewOrderBitfields.value >= 1 /\ (newOrderBitfield1.value # << >> /\ (newOrderBitfield1.value[1] \div 2) % 2 > 0), ReadBytes(clearingFirm.rest, 4), clearingFirm.rest) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET price == ReadWhen(numberOfNewOrderBitfields.value >= 1 /\ (newOrderBitfield1.value # << >> /\ (newOrderBitfield1.value[1] \div 4) % 2 > 0), ReadBytes(clearingAccount.rest, 8), clearingAccount.rest) IN IF ~price.ok THEN Fail ELSE
    LET execInst == ReadWhen(numberOfNewOrderBitfields.value >= 1 /\ (newOrderBitfield1.value # << >> /\ (newOrderBitfield1.value[1] \div 8) % 2 > 0), ReadBytes(price.rest, 1), price.rest) IN IF ~execInst.ok THEN Fail ELSE
    LET ordType == ReadWhen(numberOfNewOrderBitfields.value >= 1 /\ (newOrderBitfield1.value # << >> /\ (newOrderBitfield1.value[1] \div 16) % 2 > 0), ReadBytes(execInst.rest, 1), execInst.rest) IN IF ~ordType.ok THEN Fail ELSE
    LET timeInForce == ReadWhen(numberOfNewOrderBitfields.value >= 1 /\ (newOrderBitfield1.value # << >> /\ (newOrderBitfield1.value[1] \div 32) % 2 > 0), ReadBytes(ordType.rest, 1), ordType.rest) IN IF ~timeInForce.ok THEN Fail ELSE
    LET minQty == ReadWhen(numberOfNewOrderBitfields.value >= 1 /\ (newOrderBitfield1.value # << >> /\ (newOrderBitfield1.value[1] \div 64) % 2 > 0), ReadBytes(timeInForce.rest, 4), timeInForce.rest) IN IF ~minQty.ok THEN Fail ELSE
    LET maxFloor == ReadWhen(numberOfNewOrderBitfields.value >= 1 /\ (newOrderBitfield1.value # << >> /\ (newOrderBitfield1.value[1] \div 128) % 2 > 0), ReadBytes(minQty.rest, 4), minQty.rest) IN IF ~maxFloor.ok THEN Fail ELSE
    LET symbol == ReadWhen(numberOfNewOrderBitfields.value >= 2 /\ (newOrderBitfield2.value # << >> /\ newOrderBitfield2.value[1] % 2 > 0), ReadBytes(maxFloor.rest, 8), maxFloor.rest) IN IF ~symbol.ok THEN Fail ELSE
    LET symbolSfx == ReadWhen(numberOfNewOrderBitfields.value >= 2 /\ (newOrderBitfield2.value # << >> /\ (newOrderBitfield2.value[1] \div 2) % 2 > 0), ReadBytes(symbol.rest, 8), symbol.rest) IN IF ~symbolSfx.ok THEN Fail ELSE
    LET capacity == ReadWhen(numberOfNewOrderBitfields.value >= 2 /\ (newOrderBitfield2.value # << >> /\ (newOrderBitfield2.value[1] \div 64) % 2 > 0), ReadBytes(symbolSfx.rest, 1), symbolSfx.rest) IN IF ~capacity.ok THEN Fail ELSE
    LET routingInst == ReadWhen(numberOfNewOrderBitfields.value >= 2 /\ (newOrderBitfield2.value # << >> /\ (newOrderBitfield2.value[1] \div 128) % 2 > 0), ReadBytes(capacity.rest, 4), capacity.rest) IN IF ~routingInst.ok THEN Fail ELSE
    LET account == ReadWhen(numberOfNewOrderBitfields.value >= 3 /\ (newOrderBitfield3.value # << >> /\ newOrderBitfield3.value[1] % 2 > 0), ReadBytes(routingInst.rest, 16), routingInst.rest) IN IF ~account.ok THEN Fail ELSE
    LET displayIndicator == ReadWhen(numberOfNewOrderBitfields.value >= 3 /\ (newOrderBitfield3.value # << >> /\ (newOrderBitfield3.value[1] \div 2) % 2 > 0), ReadBytes(account.rest, 1), account.rest) IN IF ~displayIndicator.ok THEN Fail ELSE
    LET maxRemovePct == ReadWhen(numberOfNewOrderBitfields.value >= 3 /\ (newOrderBitfield3.value # << >> /\ (newOrderBitfield3.value[1] \div 4) % 2 > 0), ReadBytes(displayIndicator.rest, 1), displayIndicator.rest) IN IF ~maxRemovePct.ok THEN Fail ELSE
    LET discretionAmount == ReadWhen(numberOfNewOrderBitfields.value >= 3 /\ (newOrderBitfield3.value # << >> /\ (newOrderBitfield3.value[1] \div 8) % 2 > 0), ReadBytes(maxRemovePct.rest, 2), maxRemovePct.rest) IN IF ~discretionAmount.ok THEN Fail ELSE
    LET pegDifference == ReadWhen(numberOfNewOrderBitfields.value >= 3 /\ (newOrderBitfield3.value # << >> /\ (newOrderBitfield3.value[1] \div 16) % 2 > 0), ReadBytes(discretionAmount.rest, 8), discretionAmount.rest) IN IF ~pegDifference.ok THEN Fail ELSE
    LET preventMatch == ReadWhen(numberOfNewOrderBitfields.value >= 3 /\ (newOrderBitfield3.value # << >> /\ (newOrderBitfield3.value[1] \div 32) % 2 > 0), ReadBytes(pegDifference.rest, 3), pegDifference.rest) IN IF ~preventMatch.ok THEN Fail ELSE
    LET locateReqd == ReadWhen(numberOfNewOrderBitfields.value >= 3 /\ (newOrderBitfield3.value # << >> /\ (newOrderBitfield3.value[1] \div 64) % 2 > 0), ReadBytes(preventMatch.rest, 1), preventMatch.rest) IN IF ~locateReqd.ok THEN Fail ELSE
    LET expireTime == ReadWhen(numberOfNewOrderBitfields.value >= 3 /\ (newOrderBitfield3.value # << >> /\ (newOrderBitfield3.value[1] \div 128) % 2 > 0), ReadBytes(locateReqd.rest, 8), locateReqd.rest) IN IF ~expireTime.ok THEN Fail ELSE
    LET riskReset == ReadWhen(numberOfNewOrderBitfields.value >= 4 /\ (newOrderBitfield4.value # << >> /\ (newOrderBitfield4.value[1] \div 8) % 2 > 0), ReadBytes(expireTime.rest, 8), expireTime.rest) IN IF ~riskReset.ok THEN Fail ELSE
    LET attributedQuote == ReadWhen(numberOfNewOrderBitfields.value >= 5 /\ (newOrderBitfield5.value # << >> /\ (newOrderBitfield5.value[1] \div 2) % 2 > 0), ReadBytes(riskReset.rest, 1), riskReset.rest) IN IF ~attributedQuote.ok THEN Fail ELSE
    LET extExecInst == ReadWhen(numberOfNewOrderBitfields.value >= 5 /\ (newOrderBitfield5.value # << >> /\ (newOrderBitfield5.value[1] \div 8) % 2 > 0), ReadBytes(attributedQuote.rest, 1), attributedQuote.rest) IN IF ~extExecInst.ok THEN Fail ELSE
    LET displayRange == ReadWhen(numberOfNewOrderBitfields.value >= 6 /\ (newOrderBitfield6.value # << >> /\ newOrderBitfield6.value[1] % 2 > 0), ReadBytes(extExecInst.rest, 4), extExecInst.rest) IN IF ~displayRange.ok THEN Fail ELSE
    LET stopPx == ReadWhen(numberOfNewOrderBitfields.value >= 6 /\ (newOrderBitfield6.value # << >> /\ (newOrderBitfield6.value[1] \div 2) % 2 > 0), ReadBytes(displayRange.rest, 8), displayRange.rest) IN IF ~stopPx.ok THEN Fail ELSE
    LET routStrategy == ReadWhen(numberOfNewOrderBitfields.value >= 6 /\ (newOrderBitfield6.value # << >> /\ (newOrderBitfield6.value[1] \div 4) % 2 > 0), ReadBytes(stopPx.rest, 6), stopPx.rest) IN IF ~routStrategy.ok THEN Fail ELSE
    LET routeDeliveryMethod == ReadWhen(numberOfNewOrderBitfields.value >= 6 /\ (newOrderBitfield6.value # << >> /\ (newOrderBitfield6.value[1] \div 8) % 2 > 0), ReadBytes(routStrategy.rest, 3), routStrategy.rest) IN IF ~routeDeliveryMethod.ok THEN Fail ELSE
    LET exDestination == ReadWhen(numberOfNewOrderBitfields.value >= 6 /\ (newOrderBitfield6.value # << >> /\ (newOrderBitfield6.value[1] \div 16) % 2 > 0), ReadBytes(routeDeliveryMethod.rest, 1), routeDeliveryMethod.rest) IN IF ~exDestination.ok THEN Fail ELSE
    LET echoText == ReadWhen(numberOfNewOrderBitfields.value >= 6 /\ (newOrderBitfield6.value # << >> /\ (newOrderBitfield6.value[1] \div 32) % 2 > 0), ReadBytes(exDestination.rest, 64), exDestination.rest) IN IF ~echoText.ok THEN Fail ELSE
    LET customGroupId == ReadWhen(numberOfNewOrderBitfields.value >= 7 /\ (newOrderBitfield7.value # << >> /\ (newOrderBitfield7.value[1] \div 2) % 2 > 0), ReadBytes(echoText.rest, 2), echoText.rest) IN IF ~customGroupId.ok THEN Fail ELSE
    Ok([ clOrdId                   |-> clOrdId.value,
         side                      |-> side.value,
         orderQty                  |-> orderQty.value,
         numberOfNewOrderBitfields |-> numberOfNewOrderBitfields.value,
         newOrderBitfield1         |-> newOrderBitfield1.value,
         newOrderBitfield2         |-> newOrderBitfield2.value,
         newOrderBitfield3         |-> newOrderBitfield3.value,
         newOrderBitfield4         |-> newOrderBitfield4.value,
         newOrderBitfield5         |-> newOrderBitfield5.value,
         newOrderBitfield6         |-> newOrderBitfield6.value,
         newOrderBitfield7         |-> newOrderBitfield7.value,
         clearingFirm              |-> clearingFirm.value,
         clearingAccount           |-> clearingAccount.value,
         price                     |-> price.value,
         execInst                  |-> execInst.value,
         ordType                   |-> ordType.value,
         timeInForce               |-> timeInForce.value,
         minQty                    |-> minQty.value,
         maxFloor                  |-> maxFloor.value,
         symbol                    |-> symbol.value,
         symbolSfx                 |-> symbolSfx.value,
         capacity                  |-> capacity.value,
         routingInst               |-> routingInst.value,
         account                   |-> account.value,
         displayIndicator          |-> displayIndicator.value,
         maxRemovePct              |-> maxRemovePct.value,
         discretionAmount          |-> discretionAmount.value,
         pegDifference             |-> pegDifference.value,
         preventMatch              |-> preventMatch.value,
         locateReqd                |-> locateReqd.value,
         expireTime                |-> expireTime.value,
         riskReset                 |-> riskReset.value,
         attributedQuote           |-> attributedQuote.value,
         extExecInst               |-> extExecInst.value,
         displayRange              |-> displayRange.value,
         stopPx                    |-> stopPx.value,
         routStrategy              |-> routStrategy.value,
         routeDeliveryMethod       |-> routeDeliveryMethod.value,
         exDestination             |-> exDestination.value,
         echoText                  |-> echoText.value,
         customGroupId             |-> customGroupId.value ], customGroupId.rest)

(* New Order Message with each field marked present by fields before it there exactly where they say *)
SettleNewOrderMessage(message) ==
    LET settled1 == [message EXCEPT !.newOrderBitfield1 = IF message.numberOfNewOrderBitfields >= 1 THEN (IF message.newOrderBitfield1 = << >> THEN <<0>> ELSE message.newOrderBitfield1) ELSE << >>]
        settled2 == [settled1 EXCEPT !.newOrderBitfield2 = IF settled1.numberOfNewOrderBitfields >= 2 THEN (IF settled1.newOrderBitfield2 = << >> THEN <<0>> ELSE settled1.newOrderBitfield2) ELSE << >>]
        settled3 == [settled2 EXCEPT !.newOrderBitfield3 = IF settled2.numberOfNewOrderBitfields >= 3 THEN (IF settled2.newOrderBitfield3 = << >> THEN <<0>> ELSE settled2.newOrderBitfield3) ELSE << >>]
        settled4 == [settled3 EXCEPT !.newOrderBitfield4 = IF settled3.numberOfNewOrderBitfields >= 4 THEN (IF settled3.newOrderBitfield4 = << >> THEN <<0>> ELSE settled3.newOrderBitfield4) ELSE << >>]
        settled5 == [settled4 EXCEPT !.newOrderBitfield5 = IF settled4.numberOfNewOrderBitfields >= 5 THEN (IF settled4.newOrderBitfield5 = << >> THEN <<0>> ELSE settled4.newOrderBitfield5) ELSE << >>]
        settled6 == [settled5 EXCEPT !.newOrderBitfield6 = IF settled5.numberOfNewOrderBitfields >= 6 THEN (IF settled5.newOrderBitfield6 = << >> THEN <<0>> ELSE settled5.newOrderBitfield6) ELSE << >>]
        settled7 == [settled6 EXCEPT !.newOrderBitfield7 = IF settled6.numberOfNewOrderBitfields >= 7 THEN (IF settled6.newOrderBitfield7 = << >> THEN <<0>> ELSE settled6.newOrderBitfield7) ELSE << >>]
        settled8 == [settled7 EXCEPT !.clearingFirm = IF settled7.numberOfNewOrderBitfields >= 1 /\ (settled7.newOrderBitfield1 # << >> /\ settled7.newOrderBitfield1[1] % 2 > 0) THEN (IF settled7.clearingFirm = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled7.clearingFirm) ELSE << >>]
        settled9 == [settled8 EXCEPT !.clearingAccount = IF settled8.numberOfNewOrderBitfields >= 1 /\ (settled8.newOrderBitfield1 # << >> /\ (settled8.newOrderBitfield1[1] \div 2) % 2 > 0) THEN (IF settled8.clearingAccount = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled8.clearingAccount) ELSE << >>]
        settled10 == [settled9 EXCEPT !.price = IF settled9.numberOfNewOrderBitfields >= 1 /\ (settled9.newOrderBitfield1 # << >> /\ (settled9.newOrderBitfield1[1] \div 4) % 2 > 0) THEN (IF settled9.price = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled9.price) ELSE << >>]
        settled11 == [settled10 EXCEPT !.execInst = IF settled10.numberOfNewOrderBitfields >= 1 /\ (settled10.newOrderBitfield1 # << >> /\ (settled10.newOrderBitfield1[1] \div 8) % 2 > 0) THEN (IF settled10.execInst = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled10.execInst) ELSE << >>]
        settled12 == [settled11 EXCEPT !.ordType = IF settled11.numberOfNewOrderBitfields >= 1 /\ (settled11.newOrderBitfield1 # << >> /\ (settled11.newOrderBitfield1[1] \div 16) % 2 > 0) THEN (IF settled11.ordType = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled11.ordType) ELSE << >>]
        settled13 == [settled12 EXCEPT !.timeInForce = IF settled12.numberOfNewOrderBitfields >= 1 /\ (settled12.newOrderBitfield1 # << >> /\ (settled12.newOrderBitfield1[1] \div 32) % 2 > 0) THEN (IF settled12.timeInForce = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled12.timeInForce) ELSE << >>]
        settled14 == [settled13 EXCEPT !.minQty = IF settled13.numberOfNewOrderBitfields >= 1 /\ (settled13.newOrderBitfield1 # << >> /\ (settled13.newOrderBitfield1[1] \div 64) % 2 > 0) THEN (IF settled13.minQty = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled13.minQty) ELSE << >>]
        settled15 == [settled14 EXCEPT !.maxFloor = IF settled14.numberOfNewOrderBitfields >= 1 /\ (settled14.newOrderBitfield1 # << >> /\ (settled14.newOrderBitfield1[1] \div 128) % 2 > 0) THEN (IF settled14.maxFloor = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled14.maxFloor) ELSE << >>]
        settled16 == [settled15 EXCEPT !.symbol = IF settled15.numberOfNewOrderBitfields >= 2 /\ (settled15.newOrderBitfield2 # << >> /\ settled15.newOrderBitfield2[1] % 2 > 0) THEN (IF settled15.symbol = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled15.symbol) ELSE << >>]
        settled17 == [settled16 EXCEPT !.symbolSfx = IF settled16.numberOfNewOrderBitfields >= 2 /\ (settled16.newOrderBitfield2 # << >> /\ (settled16.newOrderBitfield2[1] \div 2) % 2 > 0) THEN (IF settled16.symbolSfx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled16.symbolSfx) ELSE << >>]
        settled18 == [settled17 EXCEPT !.capacity = IF settled17.numberOfNewOrderBitfields >= 2 /\ (settled17.newOrderBitfield2 # << >> /\ (settled17.newOrderBitfield2[1] \div 64) % 2 > 0) THEN (IF settled17.capacity = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled17.capacity) ELSE << >>]
        settled19 == [settled18 EXCEPT !.routingInst = IF settled18.numberOfNewOrderBitfields >= 2 /\ (settled18.newOrderBitfield2 # << >> /\ (settled18.newOrderBitfield2[1] \div 128) % 2 > 0) THEN (IF settled18.routingInst = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled18.routingInst) ELSE << >>]
        settled20 == [settled19 EXCEPT !.account = IF settled19.numberOfNewOrderBitfields >= 3 /\ (settled19.newOrderBitfield3 # << >> /\ settled19.newOrderBitfield3[1] % 2 > 0) THEN (IF settled19.account = << >> THEN <<[i \in 1 .. 16 |-> 0]>> ELSE settled19.account) ELSE << >>]
        settled21 == [settled20 EXCEPT !.displayIndicator = IF settled20.numberOfNewOrderBitfields >= 3 /\ (settled20.newOrderBitfield3 # << >> /\ (settled20.newOrderBitfield3[1] \div 2) % 2 > 0) THEN (IF settled20.displayIndicator = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled20.displayIndicator) ELSE << >>]
        settled22 == [settled21 EXCEPT !.maxRemovePct = IF settled21.numberOfNewOrderBitfields >= 3 /\ (settled21.newOrderBitfield3 # << >> /\ (settled21.newOrderBitfield3[1] \div 4) % 2 > 0) THEN (IF settled21.maxRemovePct = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled21.maxRemovePct) ELSE << >>]
        settled23 == [settled22 EXCEPT !.discretionAmount = IF settled22.numberOfNewOrderBitfields >= 3 /\ (settled22.newOrderBitfield3 # << >> /\ (settled22.newOrderBitfield3[1] \div 8) % 2 > 0) THEN (IF settled22.discretionAmount = << >> THEN <<[i \in 1 .. 2 |-> 0]>> ELSE settled22.discretionAmount) ELSE << >>]
        settled24 == [settled23 EXCEPT !.pegDifference = IF settled23.numberOfNewOrderBitfields >= 3 /\ (settled23.newOrderBitfield3 # << >> /\ (settled23.newOrderBitfield3[1] \div 16) % 2 > 0) THEN (IF settled23.pegDifference = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled23.pegDifference) ELSE << >>]
        settled25 == [settled24 EXCEPT !.preventMatch = IF settled24.numberOfNewOrderBitfields >= 3 /\ (settled24.newOrderBitfield3 # << >> /\ (settled24.newOrderBitfield3[1] \div 32) % 2 > 0) THEN (IF settled24.preventMatch = << >> THEN <<[i \in 1 .. 3 |-> 0]>> ELSE settled24.preventMatch) ELSE << >>]
        settled26 == [settled25 EXCEPT !.locateReqd = IF settled25.numberOfNewOrderBitfields >= 3 /\ (settled25.newOrderBitfield3 # << >> /\ (settled25.newOrderBitfield3[1] \div 64) % 2 > 0) THEN (IF settled25.locateReqd = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled25.locateReqd) ELSE << >>]
        settled27 == [settled26 EXCEPT !.expireTime = IF settled26.numberOfNewOrderBitfields >= 3 /\ (settled26.newOrderBitfield3 # << >> /\ (settled26.newOrderBitfield3[1] \div 128) % 2 > 0) THEN (IF settled26.expireTime = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled26.expireTime) ELSE << >>]
        settled28 == [settled27 EXCEPT !.riskReset = IF settled27.numberOfNewOrderBitfields >= 4 /\ (settled27.newOrderBitfield4 # << >> /\ (settled27.newOrderBitfield4[1] \div 8) % 2 > 0) THEN (IF settled27.riskReset = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled27.riskReset) ELSE << >>]
        settled29 == [settled28 EXCEPT !.attributedQuote = IF settled28.numberOfNewOrderBitfields >= 5 /\ (settled28.newOrderBitfield5 # << >> /\ (settled28.newOrderBitfield5[1] \div 2) % 2 > 0) THEN (IF settled28.attributedQuote = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled28.attributedQuote) ELSE << >>]
        settled30 == [settled29 EXCEPT !.extExecInst = IF settled29.numberOfNewOrderBitfields >= 5 /\ (settled29.newOrderBitfield5 # << >> /\ (settled29.newOrderBitfield5[1] \div 8) % 2 > 0) THEN (IF settled29.extExecInst = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled29.extExecInst) ELSE << >>]
        settled31 == [settled30 EXCEPT !.displayRange = IF settled30.numberOfNewOrderBitfields >= 6 /\ (settled30.newOrderBitfield6 # << >> /\ settled30.newOrderBitfield6[1] % 2 > 0) THEN (IF settled30.displayRange = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled30.displayRange) ELSE << >>]
        settled32 == [settled31 EXCEPT !.stopPx = IF settled31.numberOfNewOrderBitfields >= 6 /\ (settled31.newOrderBitfield6 # << >> /\ (settled31.newOrderBitfield6[1] \div 2) % 2 > 0) THEN (IF settled31.stopPx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled31.stopPx) ELSE << >>]
        settled33 == [settled32 EXCEPT !.routStrategy = IF settled32.numberOfNewOrderBitfields >= 6 /\ (settled32.newOrderBitfield6 # << >> /\ (settled32.newOrderBitfield6[1] \div 4) % 2 > 0) THEN (IF settled32.routStrategy = << >> THEN <<[i \in 1 .. 6 |-> 0]>> ELSE settled32.routStrategy) ELSE << >>]
        settled34 == [settled33 EXCEPT !.routeDeliveryMethod = IF settled33.numberOfNewOrderBitfields >= 6 /\ (settled33.newOrderBitfield6 # << >> /\ (settled33.newOrderBitfield6[1] \div 8) % 2 > 0) THEN (IF settled33.routeDeliveryMethod = << >> THEN <<[i \in 1 .. 3 |-> 0]>> ELSE settled33.routeDeliveryMethod) ELSE << >>]
        settled35 == [settled34 EXCEPT !.exDestination = IF settled34.numberOfNewOrderBitfields >= 6 /\ (settled34.newOrderBitfield6 # << >> /\ (settled34.newOrderBitfield6[1] \div 16) % 2 > 0) THEN (IF settled34.exDestination = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled34.exDestination) ELSE << >>]
        settled36 == [settled35 EXCEPT !.echoText = IF settled35.numberOfNewOrderBitfields >= 6 /\ (settled35.newOrderBitfield6 # << >> /\ (settled35.newOrderBitfield6[1] \div 32) % 2 > 0) THEN (IF settled35.echoText = << >> THEN <<[i \in 1 .. 64 |-> 0]>> ELSE settled35.echoText) ELSE << >>]
        settled37 == [settled36 EXCEPT !.customGroupId = IF settled36.numberOfNewOrderBitfields >= 7 /\ (settled36.newOrderBitfield7 # << >> /\ (settled36.newOrderBitfield7[1] \div 2) % 2 > 0) THEN (IF settled36.customGroupId = << >> THEN <<[i \in 1 .. 2 |-> 0]>> ELSE settled36.customGroupId) ELSE << >>]
    IN  settled37

ZeroNewOrderMessage ==
    SettleNewOrderMessage([ clOrdId                   |-> [i \in 1 .. 20 |-> 0],
                            side                      |-> [i \in 1 .. 1 |-> 0],
                            orderQty                  |-> [i \in 1 .. 4 |-> 0],
                            numberOfNewOrderBitfields |-> 0,
                            newOrderBitfield1         |-> << >>,
                            newOrderBitfield2         |-> << >>,
                            newOrderBitfield3         |-> << >>,
                            newOrderBitfield4         |-> << >>,
                            newOrderBitfield5         |-> << >>,
                            newOrderBitfield6         |-> << >>,
                            newOrderBitfield7         |-> << >>,
                            clearingFirm              |-> << >>,
                            clearingAccount           |-> << >>,
                            price                     |-> << >>,
                            execInst                  |-> << >>,
                            ordType                   |-> << >>,
                            timeInForce               |-> << >>,
                            minQty                    |-> << >>,
                            maxFloor                  |-> << >>,
                            symbol                    |-> << >>,
                            symbolSfx                 |-> << >>,
                            capacity                  |-> << >>,
                            routingInst               |-> << >>,
                            account                   |-> << >>,
                            displayIndicator          |-> << >>,
                            maxRemovePct              |-> << >>,
                            discretionAmount          |-> << >>,
                            pegDifference             |-> << >>,
                            preventMatch              |-> << >>,
                            locateReqd                |-> << >>,
                            expireTime                |-> << >>,
                            riskReset                 |-> << >>,
                            attributedQuote           |-> << >>,
                            extExecInst               |-> << >>,
                            displayRange              |-> << >>,
                            stopPx                    |-> << >>,
                            routStrategy              |-> << >>,
                            routeDeliveryMethod       |-> << >>,
                            exDestination             |-> << >>,
                            echoText                  |-> << >>,
                            customGroupId             |-> << >> ])

(* New Order Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderMessage ==
    { ZeroNewOrderMessage }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.clOrdId = one]) : one \in Sample(20) }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.side = one]) : one \in Sample(1) }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.orderQty = one]) : one \in Sample(4) }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = one]) : one \in {0, 1, 255} }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 1, !.newOrderBitfield1 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 2, !.newOrderBitfield2 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 3, !.newOrderBitfield3 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 4, !.newOrderBitfield4 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 5, !.newOrderBitfield5 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 6, !.newOrderBitfield6 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 7, !.newOrderBitfield7 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 1, !.newOrderBitfield1 = <<1>>, !.clearingFirm = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 1, !.newOrderBitfield1 = <<2>>, !.clearingAccount = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 1, !.newOrderBitfield1 = <<4>>, !.price = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 1, !.newOrderBitfield1 = <<8>>, !.execInst = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 1, !.newOrderBitfield1 = <<16>>, !.ordType = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 1, !.newOrderBitfield1 = <<32>>, !.timeInForce = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 1, !.newOrderBitfield1 = <<64>>, !.minQty = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 1, !.newOrderBitfield1 = <<128>>, !.maxFloor = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 2, !.newOrderBitfield2 = <<1>>, !.symbol = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 2, !.newOrderBitfield2 = <<2>>, !.symbolSfx = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 2, !.newOrderBitfield2 = <<64>>, !.capacity = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 2, !.newOrderBitfield2 = <<128>>, !.routingInst = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 3, !.newOrderBitfield3 = <<1>>, !.account = one]) : one \in { <<held>> : held \in Sample(16) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 3, !.newOrderBitfield3 = <<2>>, !.displayIndicator = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 3, !.newOrderBitfield3 = <<4>>, !.maxRemovePct = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 3, !.newOrderBitfield3 = <<8>>, !.discretionAmount = one]) : one \in { <<held>> : held \in Sample(2) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 3, !.newOrderBitfield3 = <<16>>, !.pegDifference = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 3, !.newOrderBitfield3 = <<32>>, !.preventMatch = one]) : one \in { <<held>> : held \in Sample(3) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 3, !.newOrderBitfield3 = <<64>>, !.locateReqd = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 3, !.newOrderBitfield3 = <<128>>, !.expireTime = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 4, !.newOrderBitfield4 = <<8>>, !.riskReset = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 5, !.newOrderBitfield5 = <<2>>, !.attributedQuote = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 5, !.newOrderBitfield5 = <<8>>, !.extExecInst = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 6, !.newOrderBitfield6 = <<1>>, !.displayRange = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 6, !.newOrderBitfield6 = <<2>>, !.stopPx = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 6, !.newOrderBitfield6 = <<4>>, !.routStrategy = one]) : one \in { <<held>> : held \in Sample(6) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 6, !.newOrderBitfield6 = <<8>>, !.routeDeliveryMethod = one]) : one \in { <<held>> : held \in Sample(3) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 6, !.newOrderBitfield6 = <<16>>, !.exDestination = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 6, !.newOrderBitfield6 = <<32>>, !.echoText = one]) : one \in { <<held>> : held \in Sample(64) } }
        \cup { SettleNewOrderMessage([ZeroNewOrderMessage EXCEPT !.numberOfNewOrderBitfields = 7, !.newOrderBitfield7 = <<2>>, !.customGroupId = one]) : one \in { <<held>> : held \in Sample(2) } }

(***************************************************************************)
(* Cancel Order Message                                                    *)
(***************************************************************************)

CancelOrderMessage ==
    [ origClOrdId                  : Sample(20),
      numberOfCancelOrderBitfields : 0 .. 255,
      cancelOrderBitfield1         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      cancelOrderBitfield2         : { << >> } \cup { <<held>> : held \in Sample(1) },
      clearingFirm                 : { << >> } \cup { <<held>> : held \in Sample(4) } ]

EncodeCancelOrderMessage(message) ==
    message.origClOrdId
        \o EncodeUIntBE(message.numberOfCancelOrderBitfields, 1)
        \o (IF message.cancelOrderBitfield1 = << >> THEN << >> ELSE EncodeUIntLE(message.cancelOrderBitfield1[1], 1))
        \o (IF message.cancelOrderBitfield2 = << >> THEN << >> ELSE message.cancelOrderBitfield2[1])
        \o (IF message.clearingFirm = << >> THEN << >> ELSE message.clearingFirm[1])

DecodeCancelOrderMessage(bytes) ==
    LET origClOrdId == ReadBytes(bytes, 20) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET numberOfCancelOrderBitfields == ReadUIntBE(origClOrdId.rest, 1) IN IF ~numberOfCancelOrderBitfields.ok THEN Fail ELSE
    LET cancelOrderBitfield1 == ReadWhen(numberOfCancelOrderBitfields.value >= 1, ReadUIntLE(numberOfCancelOrderBitfields.rest, 1), numberOfCancelOrderBitfields.rest) IN IF ~cancelOrderBitfield1.ok THEN Fail ELSE
    LET cancelOrderBitfield2 == ReadWhen(numberOfCancelOrderBitfields.value >= 2, ReadBytes(cancelOrderBitfield1.rest, 1), cancelOrderBitfield1.rest) IN IF ~cancelOrderBitfield2.ok THEN Fail ELSE
    LET clearingFirm == ReadWhen(numberOfCancelOrderBitfields.value >= 1 /\ (cancelOrderBitfield1.value # << >> /\ cancelOrderBitfield1.value[1] % 2 > 0), ReadBytes(cancelOrderBitfield2.rest, 4), cancelOrderBitfield2.rest) IN IF ~clearingFirm.ok THEN Fail ELSE
    Ok([ origClOrdId                  |-> origClOrdId.value,
         numberOfCancelOrderBitfields |-> numberOfCancelOrderBitfields.value,
         cancelOrderBitfield1         |-> cancelOrderBitfield1.value,
         cancelOrderBitfield2         |-> cancelOrderBitfield2.value,
         clearingFirm                 |-> clearingFirm.value ], clearingFirm.rest)

(* Cancel Order Message with each field marked present by fields before it there exactly where they say *)
SettleCancelOrderMessage(message) ==
    LET settled1 == [message EXCEPT !.cancelOrderBitfield1 = IF message.numberOfCancelOrderBitfields >= 1 THEN (IF message.cancelOrderBitfield1 = << >> THEN <<0>> ELSE message.cancelOrderBitfield1) ELSE << >>]
        settled2 == [settled1 EXCEPT !.cancelOrderBitfield2 = IF settled1.numberOfCancelOrderBitfields >= 2 THEN (IF settled1.cancelOrderBitfield2 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled1.cancelOrderBitfield2) ELSE << >>]
        settled3 == [settled2 EXCEPT !.clearingFirm = IF settled2.numberOfCancelOrderBitfields >= 1 /\ (settled2.cancelOrderBitfield1 # << >> /\ settled2.cancelOrderBitfield1[1] % 2 > 0) THEN (IF settled2.clearingFirm = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled2.clearingFirm) ELSE << >>]
    IN  settled3

ZeroCancelOrderMessage ==
    SettleCancelOrderMessage([ origClOrdId                  |-> [i \in 1 .. 20 |-> 0],
                               numberOfCancelOrderBitfields |-> 0,
                               cancelOrderBitfield1         |-> << >>,
                               cancelOrderBitfield2         |-> << >>,
                               clearingFirm                 |-> << >> ])

(* Cancel Order Message at zero, then each field in turn at the values it is checked at *)
CheckedCancelOrderMessage ==
    { ZeroCancelOrderMessage }
        \cup { SettleCancelOrderMessage([ZeroCancelOrderMessage EXCEPT !.origClOrdId = one]) : one \in Sample(20) }
        \cup { SettleCancelOrderMessage([ZeroCancelOrderMessage EXCEPT !.numberOfCancelOrderBitfields = one]) : one \in {0, 1, 255} }
        \cup { SettleCancelOrderMessage([ZeroCancelOrderMessage EXCEPT !.numberOfCancelOrderBitfields = 1, !.cancelOrderBitfield1 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleCancelOrderMessage([ZeroCancelOrderMessage EXCEPT !.numberOfCancelOrderBitfields = 2, !.cancelOrderBitfield2 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleCancelOrderMessage([ZeroCancelOrderMessage EXCEPT !.numberOfCancelOrderBitfields = 1, !.cancelOrderBitfield1 = <<1>>, !.clearingFirm = one]) : one \in { <<held>> : held \in Sample(4) } }

(***************************************************************************)
(* Modify Order Message                                                    *)
(***************************************************************************)

ModifyOrderMessage ==
    [ clOrdId                      : Sample(20),
      origClOrdId                  : Sample(20),
      numberOfModifyOrderBitfields : 0 .. 255,
      modifyOrderBitfield1         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      modifyOrderBitfield2         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      clearingFirm                 : { << >> } \cup { <<held>> : held \in Sample(4) },
      orderQty                     : { << >> } \cup { <<held>> : held \in Sample(4) },
      price                        : { << >> } \cup { <<held>> : held \in Sample(8) },
      ordType                      : { << >> } \cup { <<held>> : held \in Sample(1) },
      cancelOrigOnReject           : { << >> } \cup { <<held>> : held \in Sample(1) },
      execInst                     : { << >> } \cup { <<held>> : held \in Sample(1) },
      side                         : { << >> } \cup { <<held>> : held \in Sample(1) },
      maxFloor                     : { << >> } \cup { <<held>> : held \in Sample(4) },
      stopPx                       : { << >> } \cup { <<held>> : held \in Sample(8) } ]

EncodeModifyOrderMessage(message) ==
    message.clOrdId
        \o message.origClOrdId
        \o EncodeUIntBE(message.numberOfModifyOrderBitfields, 1)
        \o (IF message.modifyOrderBitfield1 = << >> THEN << >> ELSE EncodeUIntLE(message.modifyOrderBitfield1[1], 1))
        \o (IF message.modifyOrderBitfield2 = << >> THEN << >> ELSE EncodeUIntLE(message.modifyOrderBitfield2[1], 1))
        \o (IF message.clearingFirm = << >> THEN << >> ELSE message.clearingFirm[1])
        \o (IF message.orderQty = << >> THEN << >> ELSE message.orderQty[1])
        \o (IF message.price = << >> THEN << >> ELSE message.price[1])
        \o (IF message.ordType = << >> THEN << >> ELSE message.ordType[1])
        \o (IF message.cancelOrigOnReject = << >> THEN << >> ELSE message.cancelOrigOnReject[1])
        \o (IF message.execInst = << >> THEN << >> ELSE message.execInst[1])
        \o (IF message.side = << >> THEN << >> ELSE message.side[1])
        \o (IF message.maxFloor = << >> THEN << >> ELSE message.maxFloor[1])
        \o (IF message.stopPx = << >> THEN << >> ELSE message.stopPx[1])

DecodeModifyOrderMessage(bytes) ==
    LET clOrdId == ReadBytes(bytes, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 20) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET numberOfModifyOrderBitfields == ReadUIntBE(origClOrdId.rest, 1) IN IF ~numberOfModifyOrderBitfields.ok THEN Fail ELSE
    LET modifyOrderBitfield1 == ReadWhen(numberOfModifyOrderBitfields.value >= 1, ReadUIntLE(numberOfModifyOrderBitfields.rest, 1), numberOfModifyOrderBitfields.rest) IN IF ~modifyOrderBitfield1.ok THEN Fail ELSE
    LET modifyOrderBitfield2 == ReadWhen(numberOfModifyOrderBitfields.value >= 2, ReadUIntLE(modifyOrderBitfield1.rest, 1), modifyOrderBitfield1.rest) IN IF ~modifyOrderBitfield2.ok THEN Fail ELSE
    LET clearingFirm == ReadWhen(numberOfModifyOrderBitfields.value >= 1 /\ (modifyOrderBitfield1.value # << >> /\ modifyOrderBitfield1.value[1] % 2 > 0), ReadBytes(modifyOrderBitfield2.rest, 4), modifyOrderBitfield2.rest) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET orderQty == ReadWhen(numberOfModifyOrderBitfields.value >= 1 /\ (modifyOrderBitfield1.value # << >> /\ (modifyOrderBitfield1.value[1] \div 4) % 2 > 0), ReadBytes(clearingFirm.rest, 4), clearingFirm.rest) IN IF ~orderQty.ok THEN Fail ELSE
    LET price == ReadWhen(numberOfModifyOrderBitfields.value >= 1 /\ (modifyOrderBitfield1.value # << >> /\ (modifyOrderBitfield1.value[1] \div 8) % 2 > 0), ReadBytes(orderQty.rest, 8), orderQty.rest) IN IF ~price.ok THEN Fail ELSE
    LET ordType == ReadWhen(numberOfModifyOrderBitfields.value >= 1 /\ (modifyOrderBitfield1.value # << >> /\ (modifyOrderBitfield1.value[1] \div 16) % 2 > 0), ReadBytes(price.rest, 1), price.rest) IN IF ~ordType.ok THEN Fail ELSE
    LET cancelOrigOnReject == ReadWhen(numberOfModifyOrderBitfields.value >= 1 /\ (modifyOrderBitfield1.value # << >> /\ (modifyOrderBitfield1.value[1] \div 32) % 2 > 0), ReadBytes(ordType.rest, 1), ordType.rest) IN IF ~cancelOrigOnReject.ok THEN Fail ELSE
    LET execInst == ReadWhen(numberOfModifyOrderBitfields.value >= 1 /\ (modifyOrderBitfield1.value # << >> /\ (modifyOrderBitfield1.value[1] \div 64) % 2 > 0), ReadBytes(cancelOrigOnReject.rest, 1), cancelOrigOnReject.rest) IN IF ~execInst.ok THEN Fail ELSE
    LET side == ReadWhen(numberOfModifyOrderBitfields.value >= 1 /\ (modifyOrderBitfield1.value # << >> /\ (modifyOrderBitfield1.value[1] \div 128) % 2 > 0), ReadBytes(execInst.rest, 1), execInst.rest) IN IF ~side.ok THEN Fail ELSE
    LET maxFloor == ReadWhen(numberOfModifyOrderBitfields.value >= 2 /\ (modifyOrderBitfield2.value # << >> /\ modifyOrderBitfield2.value[1] % 2 > 0), ReadBytes(side.rest, 4), side.rest) IN IF ~maxFloor.ok THEN Fail ELSE
    LET stopPx == ReadWhen(numberOfModifyOrderBitfields.value >= 2 /\ (modifyOrderBitfield2.value # << >> /\ (modifyOrderBitfield2.value[1] \div 2) % 2 > 0), ReadBytes(maxFloor.rest, 8), maxFloor.rest) IN IF ~stopPx.ok THEN Fail ELSE
    Ok([ clOrdId                      |-> clOrdId.value,
         origClOrdId                  |-> origClOrdId.value,
         numberOfModifyOrderBitfields |-> numberOfModifyOrderBitfields.value,
         modifyOrderBitfield1         |-> modifyOrderBitfield1.value,
         modifyOrderBitfield2         |-> modifyOrderBitfield2.value,
         clearingFirm                 |-> clearingFirm.value,
         orderQty                     |-> orderQty.value,
         price                        |-> price.value,
         ordType                      |-> ordType.value,
         cancelOrigOnReject           |-> cancelOrigOnReject.value,
         execInst                     |-> execInst.value,
         side                         |-> side.value,
         maxFloor                     |-> maxFloor.value,
         stopPx                       |-> stopPx.value ], stopPx.rest)

(* Modify Order Message with each field marked present by fields before it there exactly where they say *)
SettleModifyOrderMessage(message) ==
    LET settled1 == [message EXCEPT !.modifyOrderBitfield1 = IF message.numberOfModifyOrderBitfields >= 1 THEN (IF message.modifyOrderBitfield1 = << >> THEN <<0>> ELSE message.modifyOrderBitfield1) ELSE << >>]
        settled2 == [settled1 EXCEPT !.modifyOrderBitfield2 = IF settled1.numberOfModifyOrderBitfields >= 2 THEN (IF settled1.modifyOrderBitfield2 = << >> THEN <<0>> ELSE settled1.modifyOrderBitfield2) ELSE << >>]
        settled3 == [settled2 EXCEPT !.clearingFirm = IF settled2.numberOfModifyOrderBitfields >= 1 /\ (settled2.modifyOrderBitfield1 # << >> /\ settled2.modifyOrderBitfield1[1] % 2 > 0) THEN (IF settled2.clearingFirm = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled2.clearingFirm) ELSE << >>]
        settled4 == [settled3 EXCEPT !.orderQty = IF settled3.numberOfModifyOrderBitfields >= 1 /\ (settled3.modifyOrderBitfield1 # << >> /\ (settled3.modifyOrderBitfield1[1] \div 4) % 2 > 0) THEN (IF settled3.orderQty = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled3.orderQty) ELSE << >>]
        settled5 == [settled4 EXCEPT !.price = IF settled4.numberOfModifyOrderBitfields >= 1 /\ (settled4.modifyOrderBitfield1 # << >> /\ (settled4.modifyOrderBitfield1[1] \div 8) % 2 > 0) THEN (IF settled4.price = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled4.price) ELSE << >>]
        settled6 == [settled5 EXCEPT !.ordType = IF settled5.numberOfModifyOrderBitfields >= 1 /\ (settled5.modifyOrderBitfield1 # << >> /\ (settled5.modifyOrderBitfield1[1] \div 16) % 2 > 0) THEN (IF settled5.ordType = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled5.ordType) ELSE << >>]
        settled7 == [settled6 EXCEPT !.cancelOrigOnReject = IF settled6.numberOfModifyOrderBitfields >= 1 /\ (settled6.modifyOrderBitfield1 # << >> /\ (settled6.modifyOrderBitfield1[1] \div 32) % 2 > 0) THEN (IF settled6.cancelOrigOnReject = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled6.cancelOrigOnReject) ELSE << >>]
        settled8 == [settled7 EXCEPT !.execInst = IF settled7.numberOfModifyOrderBitfields >= 1 /\ (settled7.modifyOrderBitfield1 # << >> /\ (settled7.modifyOrderBitfield1[1] \div 64) % 2 > 0) THEN (IF settled7.execInst = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled7.execInst) ELSE << >>]
        settled9 == [settled8 EXCEPT !.side = IF settled8.numberOfModifyOrderBitfields >= 1 /\ (settled8.modifyOrderBitfield1 # << >> /\ (settled8.modifyOrderBitfield1[1] \div 128) % 2 > 0) THEN (IF settled8.side = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled8.side) ELSE << >>]
        settled10 == [settled9 EXCEPT !.maxFloor = IF settled9.numberOfModifyOrderBitfields >= 2 /\ (settled9.modifyOrderBitfield2 # << >> /\ settled9.modifyOrderBitfield2[1] % 2 > 0) THEN (IF settled9.maxFloor = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled9.maxFloor) ELSE << >>]
        settled11 == [settled10 EXCEPT !.stopPx = IF settled10.numberOfModifyOrderBitfields >= 2 /\ (settled10.modifyOrderBitfield2 # << >> /\ (settled10.modifyOrderBitfield2[1] \div 2) % 2 > 0) THEN (IF settled10.stopPx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled10.stopPx) ELSE << >>]
    IN  settled11

ZeroModifyOrderMessage ==
    SettleModifyOrderMessage([ clOrdId                      |-> [i \in 1 .. 20 |-> 0],
                               origClOrdId                  |-> [i \in 1 .. 20 |-> 0],
                               numberOfModifyOrderBitfields |-> 0,
                               modifyOrderBitfield1         |-> << >>,
                               modifyOrderBitfield2         |-> << >>,
                               clearingFirm                 |-> << >>,
                               orderQty                     |-> << >>,
                               price                        |-> << >>,
                               ordType                      |-> << >>,
                               cancelOrigOnReject           |-> << >>,
                               execInst                     |-> << >>,
                               side                         |-> << >>,
                               maxFloor                     |-> << >>,
                               stopPx                       |-> << >> ])

(* Modify Order Message at zero, then each field in turn at the values it is checked at *)
CheckedModifyOrderMessage ==
    { ZeroModifyOrderMessage }
        \cup { SettleModifyOrderMessage([ZeroModifyOrderMessage EXCEPT !.clOrdId = one]) : one \in Sample(20) }
        \cup { SettleModifyOrderMessage([ZeroModifyOrderMessage EXCEPT !.origClOrdId = one]) : one \in Sample(20) }
        \cup { SettleModifyOrderMessage([ZeroModifyOrderMessage EXCEPT !.numberOfModifyOrderBitfields = one]) : one \in {0, 1, 255} }
        \cup { SettleModifyOrderMessage([ZeroModifyOrderMessage EXCEPT !.numberOfModifyOrderBitfields = 1, !.modifyOrderBitfield1 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleModifyOrderMessage([ZeroModifyOrderMessage EXCEPT !.numberOfModifyOrderBitfields = 2, !.modifyOrderBitfield2 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleModifyOrderMessage([ZeroModifyOrderMessage EXCEPT !.numberOfModifyOrderBitfields = 1, !.modifyOrderBitfield1 = <<1>>, !.clearingFirm = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleModifyOrderMessage([ZeroModifyOrderMessage EXCEPT !.numberOfModifyOrderBitfields = 1, !.modifyOrderBitfield1 = <<4>>, !.orderQty = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleModifyOrderMessage([ZeroModifyOrderMessage EXCEPT !.numberOfModifyOrderBitfields = 1, !.modifyOrderBitfield1 = <<8>>, !.price = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleModifyOrderMessage([ZeroModifyOrderMessage EXCEPT !.numberOfModifyOrderBitfields = 1, !.modifyOrderBitfield1 = <<16>>, !.ordType = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleModifyOrderMessage([ZeroModifyOrderMessage EXCEPT !.numberOfModifyOrderBitfields = 1, !.modifyOrderBitfield1 = <<32>>, !.cancelOrigOnReject = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleModifyOrderMessage([ZeroModifyOrderMessage EXCEPT !.numberOfModifyOrderBitfields = 1, !.modifyOrderBitfield1 = <<64>>, !.execInst = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleModifyOrderMessage([ZeroModifyOrderMessage EXCEPT !.numberOfModifyOrderBitfields = 1, !.modifyOrderBitfield1 = <<128>>, !.side = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleModifyOrderMessage([ZeroModifyOrderMessage EXCEPT !.numberOfModifyOrderBitfields = 2, !.modifyOrderBitfield2 = <<1>>, !.maxFloor = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleModifyOrderMessage([ZeroModifyOrderMessage EXCEPT !.numberOfModifyOrderBitfields = 2, !.modifyOrderBitfield2 = <<2>>, !.stopPx = one]) : one \in { <<held>> : held \in Sample(8) } }

(***************************************************************************)
(* Custom Group I Ds: 2 bytes                                              *)
(***************************************************************************)

CustomGroupIDs ==
    [ customGroupId : Sample(2) ]

EncodeCustomGroupIDs(message) ==
    message.customGroupId

DecodeCustomGroupIDs(bytes) ==
    LET customGroupId == ReadBytes(bytes, 2) IN IF ~customGroupId.ok THEN Fail ELSE
    Ok([ customGroupId |-> customGroupId.value ], customGroupId.rest)

ZeroCustomGroupIDs ==
    [ customGroupId |-> [i \in 1 .. 2 |-> 0] ]

(* Custom Group I Ds at zero, then each field in turn at the values it is checked at *)
CheckedCustomGroupIDs ==
    { ZeroCustomGroupIDs }
        \cup { [ZeroCustomGroupIDs EXCEPT !.customGroupId = one] : one \in Sample(2) }

(* A run of Custom Group I Ds, written one after another *)
RECURSIVE EncodeCustomGroupIDsList(_)
EncodeCustomGroupIDsList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeCustomGroupIDs(Head(messages)) \o EncodeCustomGroupIDsList(Tail(messages))

(* As many Custom Group I Ds as the field that counts them says *)
RECURSIVE ReadCustomGroupIDsList(_, _)
ReadCustomGroupIDsList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeCustomGroupIDs(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadCustomGroupIDsList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Custom Group I Ds of each kind, for the lists that carry them *)
OneCustomGroupIDs == { ZeroCustomGroupIDs }

(***************************************************************************)
(* Purge Order Message                                                     *)
(***************************************************************************)

PurgeOrderMessage ==
    [ reserved1                   : Sample(1),
      numberOfPurgeOrderBitfields : 0 .. 255,
      purgeOrderBitfield1         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      purgeOrderBitfield2         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      customGroupIDs              : SampleLists(OneCustomGroupIDs),
      clearingFirm                : { << >> } \cup { <<held>> : held \in Sample(4) },
      massCancelInst              : { << >> } \cup { <<held>> : held \in Sample(16) },
      massCancelId                : { << >> } \cup { <<held>> : held \in Sample(20) },
      symbol                      : { << >> } \cup { <<held>> : held \in Sample(8) },
      symbolSfx                   : { << >> } \cup { <<held>> : held \in Sample(8) } ]

EncodePurgeOrderMessage(message) ==
    message.reserved1
        \o EncodeUIntBE(message.numberOfPurgeOrderBitfields, 1)
        \o (IF message.purgeOrderBitfield1 = << >> THEN << >> ELSE EncodeUIntLE(message.purgeOrderBitfield1[1], 1))
        \o (IF message.purgeOrderBitfield2 = << >> THEN << >> ELSE EncodeUIntLE(message.purgeOrderBitfield2[1], 1))
        \o EncodeUIntBE(Len(message.customGroupIDs), 1)
        \o EncodeCustomGroupIDsList(message.customGroupIDs)
        \o (IF message.clearingFirm = << >> THEN << >> ELSE message.clearingFirm[1])
        \o (IF message.massCancelInst = << >> THEN << >> ELSE message.massCancelInst[1])
        \o (IF message.massCancelId = << >> THEN << >> ELSE message.massCancelId[1])
        \o (IF message.symbol = << >> THEN << >> ELSE message.symbol[1])
        \o (IF message.symbolSfx = << >> THEN << >> ELSE message.symbolSfx[1])

DecodePurgeOrderMessage(bytes) ==
    LET reserved1 == ReadBytes(bytes, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET numberOfPurgeOrderBitfields == ReadUIntBE(reserved1.rest, 1) IN IF ~numberOfPurgeOrderBitfields.ok THEN Fail ELSE
    LET purgeOrderBitfield1 == ReadWhen(numberOfPurgeOrderBitfields.value >= 1, ReadUIntLE(numberOfPurgeOrderBitfields.rest, 1), numberOfPurgeOrderBitfields.rest) IN IF ~purgeOrderBitfield1.ok THEN Fail ELSE
    LET purgeOrderBitfield2 == ReadWhen(numberOfPurgeOrderBitfields.value >= 2, ReadUIntLE(purgeOrderBitfield1.rest, 1), purgeOrderBitfield1.rest) IN IF ~purgeOrderBitfield2.ok THEN Fail ELSE
    LET customGroupIdCnt == ReadUIntBE(purgeOrderBitfield2.rest, 1) IN IF ~customGroupIdCnt.ok THEN Fail ELSE
    LET customGroupIDs == ReadCustomGroupIDsList(customGroupIdCnt.rest, customGroupIdCnt.value) IN IF ~customGroupIDs.ok THEN Fail ELSE
    LET clearingFirm == ReadWhen(numberOfPurgeOrderBitfields.value >= 1 /\ (purgeOrderBitfield1.value # << >> /\ purgeOrderBitfield1.value[1] % 2 > 0), ReadBytes(customGroupIDs.rest, 4), customGroupIDs.rest) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET massCancelInst == ReadWhen(numberOfPurgeOrderBitfields.value >= 1 /\ (purgeOrderBitfield1.value # << >> /\ (purgeOrderBitfield1.value[1] \div 4) % 2 > 0), ReadBytes(clearingFirm.rest, 16), clearingFirm.rest) IN IF ~massCancelInst.ok THEN Fail ELSE
    LET massCancelId == ReadWhen(numberOfPurgeOrderBitfields.value >= 1 /\ (purgeOrderBitfield1.value # << >> /\ (purgeOrderBitfield1.value[1] \div 16) % 2 > 0), ReadBytes(massCancelInst.rest, 20), massCancelInst.rest) IN IF ~massCancelId.ok THEN Fail ELSE
    LET symbol == ReadWhen(numberOfPurgeOrderBitfields.value >= 2 /\ (purgeOrderBitfield2.value # << >> /\ purgeOrderBitfield2.value[1] % 2 > 0), ReadBytes(massCancelId.rest, 8), massCancelId.rest) IN IF ~symbol.ok THEN Fail ELSE
    LET symbolSfx == ReadWhen(numberOfPurgeOrderBitfields.value >= 2 /\ (purgeOrderBitfield2.value # << >> /\ (purgeOrderBitfield2.value[1] \div 2) % 2 > 0), ReadBytes(symbol.rest, 8), symbol.rest) IN IF ~symbolSfx.ok THEN Fail ELSE
    Ok([ reserved1                   |-> reserved1.value,
         numberOfPurgeOrderBitfields |-> numberOfPurgeOrderBitfields.value,
         purgeOrderBitfield1         |-> purgeOrderBitfield1.value,
         purgeOrderBitfield2         |-> purgeOrderBitfield2.value,
         customGroupIDs              |-> customGroupIDs.value,
         clearingFirm                |-> clearingFirm.value,
         massCancelInst              |-> massCancelInst.value,
         massCancelId                |-> massCancelId.value,
         symbol                      |-> symbol.value,
         symbolSfx                   |-> symbolSfx.value ], symbolSfx.rest)

(* Purge Order Message with each field marked present by fields before it there exactly where they say *)
SettlePurgeOrderMessage(message) ==
    LET settled1 == [message EXCEPT !.purgeOrderBitfield1 = IF message.numberOfPurgeOrderBitfields >= 1 THEN (IF message.purgeOrderBitfield1 = << >> THEN <<0>> ELSE message.purgeOrderBitfield1) ELSE << >>]
        settled2 == [settled1 EXCEPT !.purgeOrderBitfield2 = IF settled1.numberOfPurgeOrderBitfields >= 2 THEN (IF settled1.purgeOrderBitfield2 = << >> THEN <<0>> ELSE settled1.purgeOrderBitfield2) ELSE << >>]
        settled3 == [settled2 EXCEPT !.clearingFirm = IF settled2.numberOfPurgeOrderBitfields >= 1 /\ (settled2.purgeOrderBitfield1 # << >> /\ settled2.purgeOrderBitfield1[1] % 2 > 0) THEN (IF settled2.clearingFirm = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled2.clearingFirm) ELSE << >>]
        settled4 == [settled3 EXCEPT !.massCancelInst = IF settled3.numberOfPurgeOrderBitfields >= 1 /\ (settled3.purgeOrderBitfield1 # << >> /\ (settled3.purgeOrderBitfield1[1] \div 4) % 2 > 0) THEN (IF settled3.massCancelInst = << >> THEN <<[i \in 1 .. 16 |-> 0]>> ELSE settled3.massCancelInst) ELSE << >>]
        settled5 == [settled4 EXCEPT !.massCancelId = IF settled4.numberOfPurgeOrderBitfields >= 1 /\ (settled4.purgeOrderBitfield1 # << >> /\ (settled4.purgeOrderBitfield1[1] \div 16) % 2 > 0) THEN (IF settled4.massCancelId = << >> THEN <<[i \in 1 .. 20 |-> 0]>> ELSE settled4.massCancelId) ELSE << >>]
        settled6 == [settled5 EXCEPT !.symbol = IF settled5.numberOfPurgeOrderBitfields >= 2 /\ (settled5.purgeOrderBitfield2 # << >> /\ settled5.purgeOrderBitfield2[1] % 2 > 0) THEN (IF settled5.symbol = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled5.symbol) ELSE << >>]
        settled7 == [settled6 EXCEPT !.symbolSfx = IF settled6.numberOfPurgeOrderBitfields >= 2 /\ (settled6.purgeOrderBitfield2 # << >> /\ (settled6.purgeOrderBitfield2[1] \div 2) % 2 > 0) THEN (IF settled6.symbolSfx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled6.symbolSfx) ELSE << >>]
    IN  settled7

ZeroPurgeOrderMessage ==
    SettlePurgeOrderMessage([ reserved1                   |-> [i \in 1 .. 1 |-> 0],
                              numberOfPurgeOrderBitfields |-> 0,
                              purgeOrderBitfield1         |-> << >>,
                              purgeOrderBitfield2         |-> << >>,
                              customGroupIDs              |-> << >>,
                              clearingFirm                |-> << >>,
                              massCancelInst              |-> << >>,
                              massCancelId                |-> << >>,
                              symbol                      |-> << >>,
                              symbolSfx                   |-> << >> ])

(* Purge Order Message at zero, then each field in turn at the values it is checked at *)
CheckedPurgeOrderMessage ==
    { ZeroPurgeOrderMessage }
        \cup { SettlePurgeOrderMessage([ZeroPurgeOrderMessage EXCEPT !.reserved1 = one]) : one \in Sample(1) }
        \cup { SettlePurgeOrderMessage([ZeroPurgeOrderMessage EXCEPT !.numberOfPurgeOrderBitfields = one]) : one \in {0, 1, 255} }
        \cup { SettlePurgeOrderMessage([ZeroPurgeOrderMessage EXCEPT !.numberOfPurgeOrderBitfields = 1, !.purgeOrderBitfield1 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettlePurgeOrderMessage([ZeroPurgeOrderMessage EXCEPT !.numberOfPurgeOrderBitfields = 2, !.purgeOrderBitfield2 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettlePurgeOrderMessage([ZeroPurgeOrderMessage EXCEPT !.customGroupIDs = one]) : one \in SampleLists(OneCustomGroupIDs) }
        \cup { SettlePurgeOrderMessage([ZeroPurgeOrderMessage EXCEPT !.numberOfPurgeOrderBitfields = 1, !.purgeOrderBitfield1 = <<1>>, !.clearingFirm = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettlePurgeOrderMessage([ZeroPurgeOrderMessage EXCEPT !.numberOfPurgeOrderBitfields = 1, !.purgeOrderBitfield1 = <<4>>, !.massCancelInst = one]) : one \in { <<held>> : held \in Sample(16) } }
        \cup { SettlePurgeOrderMessage([ZeroPurgeOrderMessage EXCEPT !.numberOfPurgeOrderBitfields = 1, !.purgeOrderBitfield1 = <<16>>, !.massCancelId = one]) : one \in { <<held>> : held \in Sample(20) } }
        \cup { SettlePurgeOrderMessage([ZeroPurgeOrderMessage EXCEPT !.numberOfPurgeOrderBitfields = 2, !.purgeOrderBitfield2 = <<1>>, !.symbol = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettlePurgeOrderMessage([ZeroPurgeOrderMessage EXCEPT !.numberOfPurgeOrderBitfields = 2, !.purgeOrderBitfield2 = <<2>>, !.symbolSfx = one]) : one \in { <<held>> : held \in Sample(8) } }

(***************************************************************************)
(* Order Acknowledgment Message                                            *)
(***************************************************************************)

OrderAcknowledgmentMessage ==
    [ transactTime            : Sample(8),
      clOrdId                 : Sample(20),
      orderId                 : Sample(8),
      reserved1               : Sample(1),
      numberOfReturnBitfields : 0 .. 255,
      returnBitfield1         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield2         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield3         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield4         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield5         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield6         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield7         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield8         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield9         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield10        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield11        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield12        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield13        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield14        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield15        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield16        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield17        : { << >> } \cup { <<held>> : held \in Sample(1) },
      side                    : { << >> } \cup { <<held>> : held \in Sample(1) },
      pegDifference           : { << >> } \cup { <<held>> : held \in Sample(8) },
      price                   : { << >> } \cup { <<held>> : held \in Sample(8) },
      execInst                : { << >> } \cup { <<held>> : held \in Sample(1) },
      ordType                 : { << >> } \cup { <<held>> : held \in Sample(1) },
      timeInForce             : { << >> } \cup { <<held>> : held \in Sample(1) },
      minQty                  : { << >> } \cup { <<held>> : held \in Sample(4) },
      maxRemovePct            : { << >> } \cup { <<held>> : held \in Sample(1) },
      symbol                  : { << >> } \cup { <<held>> : held \in Sample(8) },
      symbolSfx               : { << >> } \cup { <<held>> : held \in Sample(8) },
      capacity                : { << >> } \cup { <<held>> : held \in Sample(1) },
      account                 : { << >> } \cup { <<held>> : held \in Sample(16) },
      clearingFirm            : { << >> } \cup { <<held>> : held \in Sample(4) },
      clearingAccount         : { << >> } \cup { <<held>> : held \in Sample(4) },
      displayIndicator        : { << >> } \cup { <<held>> : held \in Sample(1) },
      maxFloor                : { << >> } \cup { <<held>> : held \in Sample(4) },
      discretionAmount        : { << >> } \cup { <<held>> : held \in Sample(2) },
      orderQty                : { << >> } \cup { <<held>> : held \in Sample(4) },
      preventMatch            : { << >> } \cup { <<held>> : held \in Sample(3) },
      origClOrdId             : { << >> } \cup { <<held>> : held \in Sample(20) },
      leavesQty               : { << >> } \cup { <<held>> : held \in Sample(4) },
      lastShares              : { << >> } \cup { <<held>> : held \in Sample(4) },
      lastPx                  : { << >> } \cup { <<held>> : held \in Sample(8) },
      displayPrice            : { << >> } \cup { <<held>> : held \in Sample(8) },
      workingPrice            : { << >> } \cup { <<held>> : held \in Sample(8) },
      baseLiquidityIndicator  : { << >> } \cup { <<held>> : held \in Sample(1) },
      expireTime              : { << >> } \cup { <<held>> : held \in Sample(8) },
      secondaryOrderId        : { << >> } \cup { <<held>> : held \in Sample(8) },
      attributedQuote         : { << >> } \cup { <<held>> : held \in Sample(1) },
      extExecInst             : { << >> } \cup { <<held>> : held \in Sample(1) },
      subLiquidityIndicator   : { << >> } \cup { <<held>> : held \in Sample(1) },
      echoText                : { << >> } \cup { <<held>> : held \in Sample(64) },
      stopPx                  : { << >> } \cup { <<held>> : held \in Sample(8) },
      routingInst             : { << >> } \cup { <<held>> : held \in Sample(4) },
      routStrategy            : { << >> } \cup { <<held>> : held \in Sample(6) },
      routeDeliveryMethod     : { << >> } \cup { <<held>> : held \in Sample(3) },
      exDestination           : { << >> } \cup { <<held>> : held \in Sample(1) } ]

EncodeOrderAcknowledgmentMessage(message) ==
    message.transactTime
        \o message.clOrdId
        \o message.orderId
        \o message.reserved1
        \o EncodeUIntBE(message.numberOfReturnBitfields, 1)
        \o (IF message.returnBitfield1 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield1[1], 1))
        \o (IF message.returnBitfield2 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield2[1], 1))
        \o (IF message.returnBitfield3 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield3[1], 1))
        \o (IF message.returnBitfield4 = << >> THEN << >> ELSE message.returnBitfield4[1])
        \o (IF message.returnBitfield5 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield5[1], 1))
        \o (IF message.returnBitfield6 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield6[1], 1))
        \o (IF message.returnBitfield7 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield7[1], 1))
        \o (IF message.returnBitfield8 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield8[1], 1))
        \o (IF message.returnBitfield9 = << >> THEN << >> ELSE message.returnBitfield9[1])
        \o (IF message.returnBitfield10 = << >> THEN << >> ELSE message.returnBitfield10[1])
        \o (IF message.returnBitfield11 = << >> THEN << >> ELSE message.returnBitfield11[1])
        \o (IF message.returnBitfield12 = << >> THEN << >> ELSE message.returnBitfield12[1])
        \o (IF message.returnBitfield13 = << >> THEN << >> ELSE message.returnBitfield13[1])
        \o (IF message.returnBitfield14 = << >> THEN << >> ELSE message.returnBitfield14[1])
        \o (IF message.returnBitfield15 = << >> THEN << >> ELSE message.returnBitfield15[1])
        \o (IF message.returnBitfield16 = << >> THEN << >> ELSE message.returnBitfield16[1])
        \o (IF message.returnBitfield17 = << >> THEN << >> ELSE message.returnBitfield17[1])
        \o (IF message.side = << >> THEN << >> ELSE message.side[1])
        \o (IF message.pegDifference = << >> THEN << >> ELSE message.pegDifference[1])
        \o (IF message.price = << >> THEN << >> ELSE message.price[1])
        \o (IF message.execInst = << >> THEN << >> ELSE message.execInst[1])
        \o (IF message.ordType = << >> THEN << >> ELSE message.ordType[1])
        \o (IF message.timeInForce = << >> THEN << >> ELSE message.timeInForce[1])
        \o (IF message.minQty = << >> THEN << >> ELSE message.minQty[1])
        \o (IF message.maxRemovePct = << >> THEN << >> ELSE message.maxRemovePct[1])
        \o (IF message.symbol = << >> THEN << >> ELSE message.symbol[1])
        \o (IF message.symbolSfx = << >> THEN << >> ELSE message.symbolSfx[1])
        \o (IF message.capacity = << >> THEN << >> ELSE message.capacity[1])
        \o (IF message.account = << >> THEN << >> ELSE message.account[1])
        \o (IF message.clearingFirm = << >> THEN << >> ELSE message.clearingFirm[1])
        \o (IF message.clearingAccount = << >> THEN << >> ELSE message.clearingAccount[1])
        \o (IF message.displayIndicator = << >> THEN << >> ELSE message.displayIndicator[1])
        \o (IF message.maxFloor = << >> THEN << >> ELSE message.maxFloor[1])
        \o (IF message.discretionAmount = << >> THEN << >> ELSE message.discretionAmount[1])
        \o (IF message.orderQty = << >> THEN << >> ELSE message.orderQty[1])
        \o (IF message.preventMatch = << >> THEN << >> ELSE message.preventMatch[1])
        \o (IF message.origClOrdId = << >> THEN << >> ELSE message.origClOrdId[1])
        \o (IF message.leavesQty = << >> THEN << >> ELSE message.leavesQty[1])
        \o (IF message.lastShares = << >> THEN << >> ELSE message.lastShares[1])
        \o (IF message.lastPx = << >> THEN << >> ELSE message.lastPx[1])
        \o (IF message.displayPrice = << >> THEN << >> ELSE message.displayPrice[1])
        \o (IF message.workingPrice = << >> THEN << >> ELSE message.workingPrice[1])
        \o (IF message.baseLiquidityIndicator = << >> THEN << >> ELSE message.baseLiquidityIndicator[1])
        \o (IF message.expireTime = << >> THEN << >> ELSE message.expireTime[1])
        \o (IF message.secondaryOrderId = << >> THEN << >> ELSE message.secondaryOrderId[1])
        \o (IF message.attributedQuote = << >> THEN << >> ELSE message.attributedQuote[1])
        \o (IF message.extExecInst = << >> THEN << >> ELSE message.extExecInst[1])
        \o (IF message.subLiquidityIndicator = << >> THEN << >> ELSE message.subLiquidityIndicator[1])
        \o (IF message.echoText = << >> THEN << >> ELSE message.echoText[1])
        \o (IF message.stopPx = << >> THEN << >> ELSE message.stopPx[1])
        \o (IF message.routingInst = << >> THEN << >> ELSE message.routingInst[1])
        \o (IF message.routStrategy = << >> THEN << >> ELSE message.routStrategy[1])
        \o (IF message.routeDeliveryMethod = << >> THEN << >> ELSE message.routeDeliveryMethod[1])
        \o (IF message.exDestination = << >> THEN << >> ELSE message.exDestination[1])

DecodeOrderAcknowledgmentMessage(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(transactTime.rest, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET orderId == ReadBytes(clOrdId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(orderId.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET numberOfReturnBitfields == ReadUIntBE(reserved1.rest, 1) IN IF ~numberOfReturnBitfields.ok THEN Fail ELSE
    LET returnBitfield1 == ReadWhen(numberOfReturnBitfields.value >= 1, ReadUIntLE(numberOfReturnBitfields.rest, 1), numberOfReturnBitfields.rest) IN IF ~returnBitfield1.ok THEN Fail ELSE
    LET returnBitfield2 == ReadWhen(numberOfReturnBitfields.value >= 2, ReadUIntLE(returnBitfield1.rest, 1), returnBitfield1.rest) IN IF ~returnBitfield2.ok THEN Fail ELSE
    LET returnBitfield3 == ReadWhen(numberOfReturnBitfields.value >= 3, ReadUIntLE(returnBitfield2.rest, 1), returnBitfield2.rest) IN IF ~returnBitfield3.ok THEN Fail ELSE
    LET returnBitfield4 == ReadWhen(numberOfReturnBitfields.value >= 4, ReadBytes(returnBitfield3.rest, 1), returnBitfield3.rest) IN IF ~returnBitfield4.ok THEN Fail ELSE
    LET returnBitfield5 == ReadWhen(numberOfReturnBitfields.value >= 5, ReadUIntLE(returnBitfield4.rest, 1), returnBitfield4.rest) IN IF ~returnBitfield5.ok THEN Fail ELSE
    LET returnBitfield6 == ReadWhen(numberOfReturnBitfields.value >= 6, ReadUIntLE(returnBitfield5.rest, 1), returnBitfield5.rest) IN IF ~returnBitfield6.ok THEN Fail ELSE
    LET returnBitfield7 == ReadWhen(numberOfReturnBitfields.value >= 7, ReadUIntLE(returnBitfield6.rest, 1), returnBitfield6.rest) IN IF ~returnBitfield7.ok THEN Fail ELSE
    LET returnBitfield8 == ReadWhen(numberOfReturnBitfields.value >= 8, ReadUIntLE(returnBitfield7.rest, 1), returnBitfield7.rest) IN IF ~returnBitfield8.ok THEN Fail ELSE
    LET returnBitfield9 == ReadWhen(numberOfReturnBitfields.value >= 9, ReadBytes(returnBitfield8.rest, 1), returnBitfield8.rest) IN IF ~returnBitfield9.ok THEN Fail ELSE
    LET returnBitfield10 == ReadWhen(numberOfReturnBitfields.value >= 10, ReadBytes(returnBitfield9.rest, 1), returnBitfield9.rest) IN IF ~returnBitfield10.ok THEN Fail ELSE
    LET returnBitfield11 == ReadWhen(numberOfReturnBitfields.value >= 11, ReadBytes(returnBitfield10.rest, 1), returnBitfield10.rest) IN IF ~returnBitfield11.ok THEN Fail ELSE
    LET returnBitfield12 == ReadWhen(numberOfReturnBitfields.value >= 12, ReadBytes(returnBitfield11.rest, 1), returnBitfield11.rest) IN IF ~returnBitfield12.ok THEN Fail ELSE
    LET returnBitfield13 == ReadWhen(numberOfReturnBitfields.value >= 13, ReadBytes(returnBitfield12.rest, 1), returnBitfield12.rest) IN IF ~returnBitfield13.ok THEN Fail ELSE
    LET returnBitfield14 == ReadWhen(numberOfReturnBitfields.value >= 14, ReadBytes(returnBitfield13.rest, 1), returnBitfield13.rest) IN IF ~returnBitfield14.ok THEN Fail ELSE
    LET returnBitfield15 == ReadWhen(numberOfReturnBitfields.value >= 15, ReadBytes(returnBitfield14.rest, 1), returnBitfield14.rest) IN IF ~returnBitfield15.ok THEN Fail ELSE
    LET returnBitfield16 == ReadWhen(numberOfReturnBitfields.value >= 16, ReadBytes(returnBitfield15.rest, 1), returnBitfield15.rest) IN IF ~returnBitfield16.ok THEN Fail ELSE
    LET returnBitfield17 == ReadWhen(numberOfReturnBitfields.value >= 17, ReadBytes(returnBitfield16.rest, 1), returnBitfield16.rest) IN IF ~returnBitfield17.ok THEN Fail ELSE
    LET side == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ returnBitfield1.value[1] % 2 > 0), ReadBytes(returnBitfield17.rest, 1), returnBitfield17.rest) IN IF ~side.ok THEN Fail ELSE
    LET pegDifference == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 2) % 2 > 0), ReadBytes(side.rest, 8), side.rest) IN IF ~pegDifference.ok THEN Fail ELSE
    LET price == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 4) % 2 > 0), ReadBytes(pegDifference.rest, 8), pegDifference.rest) IN IF ~price.ok THEN Fail ELSE
    LET execInst == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 8) % 2 > 0), ReadBytes(price.rest, 1), price.rest) IN IF ~execInst.ok THEN Fail ELSE
    LET ordType == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 16) % 2 > 0), ReadBytes(execInst.rest, 1), execInst.rest) IN IF ~ordType.ok THEN Fail ELSE
    LET timeInForce == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 32) % 2 > 0), ReadBytes(ordType.rest, 1), ordType.rest) IN IF ~timeInForce.ok THEN Fail ELSE
    LET minQty == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 64) % 2 > 0), ReadBytes(timeInForce.rest, 4), timeInForce.rest) IN IF ~minQty.ok THEN Fail ELSE
    LET maxRemovePct == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 128) % 2 > 0), ReadBytes(minQty.rest, 1), minQty.rest) IN IF ~maxRemovePct.ok THEN Fail ELSE
    LET symbol == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ returnBitfield2.value[1] % 2 > 0), ReadBytes(maxRemovePct.rest, 8), maxRemovePct.rest) IN IF ~symbol.ok THEN Fail ELSE
    LET symbolSfx == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ (returnBitfield2.value[1] \div 2) % 2 > 0), ReadBytes(symbol.rest, 8), symbol.rest) IN IF ~symbolSfx.ok THEN Fail ELSE
    LET capacity == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ (returnBitfield2.value[1] \div 64) % 2 > 0), ReadBytes(symbolSfx.rest, 1), symbolSfx.rest) IN IF ~capacity.ok THEN Fail ELSE
    LET account == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ returnBitfield3.value[1] % 2 > 0), ReadBytes(capacity.rest, 16), capacity.rest) IN IF ~account.ok THEN Fail ELSE
    LET clearingFirm == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 2) % 2 > 0), ReadBytes(account.rest, 4), account.rest) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET clearingAccount == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 4) % 2 > 0), ReadBytes(clearingFirm.rest, 4), clearingFirm.rest) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET displayIndicator == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 8) % 2 > 0), ReadBytes(clearingAccount.rest, 1), clearingAccount.rest) IN IF ~displayIndicator.ok THEN Fail ELSE
    LET maxFloor == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 16) % 2 > 0), ReadBytes(displayIndicator.rest, 4), displayIndicator.rest) IN IF ~maxFloor.ok THEN Fail ELSE
    LET discretionAmount == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 32) % 2 > 0), ReadBytes(maxFloor.rest, 2), maxFloor.rest) IN IF ~discretionAmount.ok THEN Fail ELSE
    LET orderQty == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 64) % 2 > 0), ReadBytes(discretionAmount.rest, 4), discretionAmount.rest) IN IF ~orderQty.ok THEN Fail ELSE
    LET preventMatch == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 128) % 2 > 0), ReadBytes(orderQty.rest, 3), orderQty.rest) IN IF ~preventMatch.ok THEN Fail ELSE
    LET origClOrdId == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ returnBitfield5.value[1] % 2 > 0), ReadBytes(preventMatch.rest, 20), preventMatch.rest) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET leavesQty == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 2) % 2 > 0), ReadBytes(origClOrdId.rest, 4), origClOrdId.rest) IN IF ~leavesQty.ok THEN Fail ELSE
    LET lastShares == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 4) % 2 > 0), ReadBytes(leavesQty.rest, 4), leavesQty.rest) IN IF ~lastShares.ok THEN Fail ELSE
    LET lastPx == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 8) % 2 > 0), ReadBytes(lastShares.rest, 8), lastShares.rest) IN IF ~lastPx.ok THEN Fail ELSE
    LET displayPrice == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 16) % 2 > 0), ReadBytes(lastPx.rest, 8), lastPx.rest) IN IF ~displayPrice.ok THEN Fail ELSE
    LET workingPrice == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 32) % 2 > 0), ReadBytes(displayPrice.rest, 8), displayPrice.rest) IN IF ~workingPrice.ok THEN Fail ELSE
    LET baseLiquidityIndicator == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 64) % 2 > 0), ReadBytes(workingPrice.rest, 1), workingPrice.rest) IN IF ~baseLiquidityIndicator.ok THEN Fail ELSE
    LET expireTime == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 128) % 2 > 0), ReadBytes(baseLiquidityIndicator.rest, 8), baseLiquidityIndicator.rest) IN IF ~expireTime.ok THEN Fail ELSE
    LET secondaryOrderId == ReadWhen(numberOfReturnBitfields.value >= 6 /\ (returnBitfield6.value # << >> /\ returnBitfield6.value[1] % 2 > 0), ReadBytes(expireTime.rest, 8), expireTime.rest) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET attributedQuote == ReadWhen(numberOfReturnBitfields.value >= 6 /\ (returnBitfield6.value # << >> /\ (returnBitfield6.value[1] \div 8) % 2 > 0), ReadBytes(secondaryOrderId.rest, 1), secondaryOrderId.rest) IN IF ~attributedQuote.ok THEN Fail ELSE
    LET extExecInst == ReadWhen(numberOfReturnBitfields.value >= 6 /\ (returnBitfield6.value # << >> /\ (returnBitfield6.value[1] \div 16) % 2 > 0), ReadBytes(attributedQuote.rest, 1), attributedQuote.rest) IN IF ~extExecInst.ok THEN Fail ELSE
    LET subLiquidityIndicator == ReadWhen(numberOfReturnBitfields.value >= 7 /\ (returnBitfield7.value # << >> /\ returnBitfield7.value[1] % 2 > 0), ReadBytes(extExecInst.rest, 1), extExecInst.rest) IN IF ~subLiquidityIndicator.ok THEN Fail ELSE
    LET echoText == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 2) % 2 > 0), ReadBytes(subLiquidityIndicator.rest, 64), subLiquidityIndicator.rest) IN IF ~echoText.ok THEN Fail ELSE
    LET stopPx == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 4) % 2 > 0), ReadBytes(echoText.rest, 8), echoText.rest) IN IF ~stopPx.ok THEN Fail ELSE
    LET routingInst == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 8) % 2 > 0), ReadBytes(stopPx.rest, 4), stopPx.rest) IN IF ~routingInst.ok THEN Fail ELSE
    LET routStrategy == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 16) % 2 > 0), ReadBytes(routingInst.rest, 6), routingInst.rest) IN IF ~routStrategy.ok THEN Fail ELSE
    LET routeDeliveryMethod == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 32) % 2 > 0), ReadBytes(routStrategy.rest, 3), routStrategy.rest) IN IF ~routeDeliveryMethod.ok THEN Fail ELSE
    LET exDestination == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 64) % 2 > 0), ReadBytes(routeDeliveryMethod.rest, 1), routeDeliveryMethod.rest) IN IF ~exDestination.ok THEN Fail ELSE
    Ok([ transactTime            |-> transactTime.value,
         clOrdId                 |-> clOrdId.value,
         orderId                 |-> orderId.value,
         reserved1               |-> reserved1.value,
         numberOfReturnBitfields |-> numberOfReturnBitfields.value,
         returnBitfield1         |-> returnBitfield1.value,
         returnBitfield2         |-> returnBitfield2.value,
         returnBitfield3         |-> returnBitfield3.value,
         returnBitfield4         |-> returnBitfield4.value,
         returnBitfield5         |-> returnBitfield5.value,
         returnBitfield6         |-> returnBitfield6.value,
         returnBitfield7         |-> returnBitfield7.value,
         returnBitfield8         |-> returnBitfield8.value,
         returnBitfield9         |-> returnBitfield9.value,
         returnBitfield10        |-> returnBitfield10.value,
         returnBitfield11        |-> returnBitfield11.value,
         returnBitfield12        |-> returnBitfield12.value,
         returnBitfield13        |-> returnBitfield13.value,
         returnBitfield14        |-> returnBitfield14.value,
         returnBitfield15        |-> returnBitfield15.value,
         returnBitfield16        |-> returnBitfield16.value,
         returnBitfield17        |-> returnBitfield17.value,
         side                    |-> side.value,
         pegDifference           |-> pegDifference.value,
         price                   |-> price.value,
         execInst                |-> execInst.value,
         ordType                 |-> ordType.value,
         timeInForce             |-> timeInForce.value,
         minQty                  |-> minQty.value,
         maxRemovePct            |-> maxRemovePct.value,
         symbol                  |-> symbol.value,
         symbolSfx               |-> symbolSfx.value,
         capacity                |-> capacity.value,
         account                 |-> account.value,
         clearingFirm            |-> clearingFirm.value,
         clearingAccount         |-> clearingAccount.value,
         displayIndicator        |-> displayIndicator.value,
         maxFloor                |-> maxFloor.value,
         discretionAmount        |-> discretionAmount.value,
         orderQty                |-> orderQty.value,
         preventMatch            |-> preventMatch.value,
         origClOrdId             |-> origClOrdId.value,
         leavesQty               |-> leavesQty.value,
         lastShares              |-> lastShares.value,
         lastPx                  |-> lastPx.value,
         displayPrice            |-> displayPrice.value,
         workingPrice            |-> workingPrice.value,
         baseLiquidityIndicator  |-> baseLiquidityIndicator.value,
         expireTime              |-> expireTime.value,
         secondaryOrderId        |-> secondaryOrderId.value,
         attributedQuote         |-> attributedQuote.value,
         extExecInst             |-> extExecInst.value,
         subLiquidityIndicator   |-> subLiquidityIndicator.value,
         echoText                |-> echoText.value,
         stopPx                  |-> stopPx.value,
         routingInst             |-> routingInst.value,
         routStrategy            |-> routStrategy.value,
         routeDeliveryMethod     |-> routeDeliveryMethod.value,
         exDestination           |-> exDestination.value ], exDestination.rest)

(* Order Acknowledgment Message with each field marked present by fields before it there exactly where they say *)
SettleOrderAcknowledgmentMessage(message) ==
    LET settled1 == [message EXCEPT !.returnBitfield1 = IF message.numberOfReturnBitfields >= 1 THEN (IF message.returnBitfield1 = << >> THEN <<0>> ELSE message.returnBitfield1) ELSE << >>]
        settled2 == [settled1 EXCEPT !.returnBitfield2 = IF settled1.numberOfReturnBitfields >= 2 THEN (IF settled1.returnBitfield2 = << >> THEN <<0>> ELSE settled1.returnBitfield2) ELSE << >>]
        settled3 == [settled2 EXCEPT !.returnBitfield3 = IF settled2.numberOfReturnBitfields >= 3 THEN (IF settled2.returnBitfield3 = << >> THEN <<0>> ELSE settled2.returnBitfield3) ELSE << >>]
        settled4 == [settled3 EXCEPT !.returnBitfield4 = IF settled3.numberOfReturnBitfields >= 4 THEN (IF settled3.returnBitfield4 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled3.returnBitfield4) ELSE << >>]
        settled5 == [settled4 EXCEPT !.returnBitfield5 = IF settled4.numberOfReturnBitfields >= 5 THEN (IF settled4.returnBitfield5 = << >> THEN <<0>> ELSE settled4.returnBitfield5) ELSE << >>]
        settled6 == [settled5 EXCEPT !.returnBitfield6 = IF settled5.numberOfReturnBitfields >= 6 THEN (IF settled5.returnBitfield6 = << >> THEN <<0>> ELSE settled5.returnBitfield6) ELSE << >>]
        settled7 == [settled6 EXCEPT !.returnBitfield7 = IF settled6.numberOfReturnBitfields >= 7 THEN (IF settled6.returnBitfield7 = << >> THEN <<0>> ELSE settled6.returnBitfield7) ELSE << >>]
        settled8 == [settled7 EXCEPT !.returnBitfield8 = IF settled7.numberOfReturnBitfields >= 8 THEN (IF settled7.returnBitfield8 = << >> THEN <<0>> ELSE settled7.returnBitfield8) ELSE << >>]
        settled9 == [settled8 EXCEPT !.returnBitfield9 = IF settled8.numberOfReturnBitfields >= 9 THEN (IF settled8.returnBitfield9 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled8.returnBitfield9) ELSE << >>]
        settled10 == [settled9 EXCEPT !.returnBitfield10 = IF settled9.numberOfReturnBitfields >= 10 THEN (IF settled9.returnBitfield10 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled9.returnBitfield10) ELSE << >>]
        settled11 == [settled10 EXCEPT !.returnBitfield11 = IF settled10.numberOfReturnBitfields >= 11 THEN (IF settled10.returnBitfield11 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled10.returnBitfield11) ELSE << >>]
        settled12 == [settled11 EXCEPT !.returnBitfield12 = IF settled11.numberOfReturnBitfields >= 12 THEN (IF settled11.returnBitfield12 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled11.returnBitfield12) ELSE << >>]
        settled13 == [settled12 EXCEPT !.returnBitfield13 = IF settled12.numberOfReturnBitfields >= 13 THEN (IF settled12.returnBitfield13 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled12.returnBitfield13) ELSE << >>]
        settled14 == [settled13 EXCEPT !.returnBitfield14 = IF settled13.numberOfReturnBitfields >= 14 THEN (IF settled13.returnBitfield14 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled13.returnBitfield14) ELSE << >>]
        settled15 == [settled14 EXCEPT !.returnBitfield15 = IF settled14.numberOfReturnBitfields >= 15 THEN (IF settled14.returnBitfield15 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled14.returnBitfield15) ELSE << >>]
        settled16 == [settled15 EXCEPT !.returnBitfield16 = IF settled15.numberOfReturnBitfields >= 16 THEN (IF settled15.returnBitfield16 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled15.returnBitfield16) ELSE << >>]
        settled17 == [settled16 EXCEPT !.returnBitfield17 = IF settled16.numberOfReturnBitfields >= 17 THEN (IF settled16.returnBitfield17 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled16.returnBitfield17) ELSE << >>]
        settled18 == [settled17 EXCEPT !.side = IF settled17.numberOfReturnBitfields >= 1 /\ (settled17.returnBitfield1 # << >> /\ settled17.returnBitfield1[1] % 2 > 0) THEN (IF settled17.side = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled17.side) ELSE << >>]
        settled19 == [settled18 EXCEPT !.pegDifference = IF settled18.numberOfReturnBitfields >= 1 /\ (settled18.returnBitfield1 # << >> /\ (settled18.returnBitfield1[1] \div 2) % 2 > 0) THEN (IF settled18.pegDifference = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled18.pegDifference) ELSE << >>]
        settled20 == [settled19 EXCEPT !.price = IF settled19.numberOfReturnBitfields >= 1 /\ (settled19.returnBitfield1 # << >> /\ (settled19.returnBitfield1[1] \div 4) % 2 > 0) THEN (IF settled19.price = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled19.price) ELSE << >>]
        settled21 == [settled20 EXCEPT !.execInst = IF settled20.numberOfReturnBitfields >= 1 /\ (settled20.returnBitfield1 # << >> /\ (settled20.returnBitfield1[1] \div 8) % 2 > 0) THEN (IF settled20.execInst = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled20.execInst) ELSE << >>]
        settled22 == [settled21 EXCEPT !.ordType = IF settled21.numberOfReturnBitfields >= 1 /\ (settled21.returnBitfield1 # << >> /\ (settled21.returnBitfield1[1] \div 16) % 2 > 0) THEN (IF settled21.ordType = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled21.ordType) ELSE << >>]
        settled23 == [settled22 EXCEPT !.timeInForce = IF settled22.numberOfReturnBitfields >= 1 /\ (settled22.returnBitfield1 # << >> /\ (settled22.returnBitfield1[1] \div 32) % 2 > 0) THEN (IF settled22.timeInForce = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled22.timeInForce) ELSE << >>]
        settled24 == [settled23 EXCEPT !.minQty = IF settled23.numberOfReturnBitfields >= 1 /\ (settled23.returnBitfield1 # << >> /\ (settled23.returnBitfield1[1] \div 64) % 2 > 0) THEN (IF settled23.minQty = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled23.minQty) ELSE << >>]
        settled25 == [settled24 EXCEPT !.maxRemovePct = IF settled24.numberOfReturnBitfields >= 1 /\ (settled24.returnBitfield1 # << >> /\ (settled24.returnBitfield1[1] \div 128) % 2 > 0) THEN (IF settled24.maxRemovePct = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled24.maxRemovePct) ELSE << >>]
        settled26 == [settled25 EXCEPT !.symbol = IF settled25.numberOfReturnBitfields >= 2 /\ (settled25.returnBitfield2 # << >> /\ settled25.returnBitfield2[1] % 2 > 0) THEN (IF settled25.symbol = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled25.symbol) ELSE << >>]
        settled27 == [settled26 EXCEPT !.symbolSfx = IF settled26.numberOfReturnBitfields >= 2 /\ (settled26.returnBitfield2 # << >> /\ (settled26.returnBitfield2[1] \div 2) % 2 > 0) THEN (IF settled26.symbolSfx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled26.symbolSfx) ELSE << >>]
        settled28 == [settled27 EXCEPT !.capacity = IF settled27.numberOfReturnBitfields >= 2 /\ (settled27.returnBitfield2 # << >> /\ (settled27.returnBitfield2[1] \div 64) % 2 > 0) THEN (IF settled27.capacity = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled27.capacity) ELSE << >>]
        settled29 == [settled28 EXCEPT !.account = IF settled28.numberOfReturnBitfields >= 3 /\ (settled28.returnBitfield3 # << >> /\ settled28.returnBitfield3[1] % 2 > 0) THEN (IF settled28.account = << >> THEN <<[i \in 1 .. 16 |-> 0]>> ELSE settled28.account) ELSE << >>]
        settled30 == [settled29 EXCEPT !.clearingFirm = IF settled29.numberOfReturnBitfields >= 3 /\ (settled29.returnBitfield3 # << >> /\ (settled29.returnBitfield3[1] \div 2) % 2 > 0) THEN (IF settled29.clearingFirm = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled29.clearingFirm) ELSE << >>]
        settled31 == [settled30 EXCEPT !.clearingAccount = IF settled30.numberOfReturnBitfields >= 3 /\ (settled30.returnBitfield3 # << >> /\ (settled30.returnBitfield3[1] \div 4) % 2 > 0) THEN (IF settled30.clearingAccount = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled30.clearingAccount) ELSE << >>]
        settled32 == [settled31 EXCEPT !.displayIndicator = IF settled31.numberOfReturnBitfields >= 3 /\ (settled31.returnBitfield3 # << >> /\ (settled31.returnBitfield3[1] \div 8) % 2 > 0) THEN (IF settled31.displayIndicator = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled31.displayIndicator) ELSE << >>]
        settled33 == [settled32 EXCEPT !.maxFloor = IF settled32.numberOfReturnBitfields >= 3 /\ (settled32.returnBitfield3 # << >> /\ (settled32.returnBitfield3[1] \div 16) % 2 > 0) THEN (IF settled32.maxFloor = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled32.maxFloor) ELSE << >>]
        settled34 == [settled33 EXCEPT !.discretionAmount = IF settled33.numberOfReturnBitfields >= 3 /\ (settled33.returnBitfield3 # << >> /\ (settled33.returnBitfield3[1] \div 32) % 2 > 0) THEN (IF settled33.discretionAmount = << >> THEN <<[i \in 1 .. 2 |-> 0]>> ELSE settled33.discretionAmount) ELSE << >>]
        settled35 == [settled34 EXCEPT !.orderQty = IF settled34.numberOfReturnBitfields >= 3 /\ (settled34.returnBitfield3 # << >> /\ (settled34.returnBitfield3[1] \div 64) % 2 > 0) THEN (IF settled34.orderQty = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled34.orderQty) ELSE << >>]
        settled36 == [settled35 EXCEPT !.preventMatch = IF settled35.numberOfReturnBitfields >= 3 /\ (settled35.returnBitfield3 # << >> /\ (settled35.returnBitfield3[1] \div 128) % 2 > 0) THEN (IF settled35.preventMatch = << >> THEN <<[i \in 1 .. 3 |-> 0]>> ELSE settled35.preventMatch) ELSE << >>]
        settled37 == [settled36 EXCEPT !.origClOrdId = IF settled36.numberOfReturnBitfields >= 5 /\ (settled36.returnBitfield5 # << >> /\ settled36.returnBitfield5[1] % 2 > 0) THEN (IF settled36.origClOrdId = << >> THEN <<[i \in 1 .. 20 |-> 0]>> ELSE settled36.origClOrdId) ELSE << >>]
        settled38 == [settled37 EXCEPT !.leavesQty = IF settled37.numberOfReturnBitfields >= 5 /\ (settled37.returnBitfield5 # << >> /\ (settled37.returnBitfield5[1] \div 2) % 2 > 0) THEN (IF settled37.leavesQty = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled37.leavesQty) ELSE << >>]
        settled39 == [settled38 EXCEPT !.lastShares = IF settled38.numberOfReturnBitfields >= 5 /\ (settled38.returnBitfield5 # << >> /\ (settled38.returnBitfield5[1] \div 4) % 2 > 0) THEN (IF settled38.lastShares = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled38.lastShares) ELSE << >>]
        settled40 == [settled39 EXCEPT !.lastPx = IF settled39.numberOfReturnBitfields >= 5 /\ (settled39.returnBitfield5 # << >> /\ (settled39.returnBitfield5[1] \div 8) % 2 > 0) THEN (IF settled39.lastPx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled39.lastPx) ELSE << >>]
        settled41 == [settled40 EXCEPT !.displayPrice = IF settled40.numberOfReturnBitfields >= 5 /\ (settled40.returnBitfield5 # << >> /\ (settled40.returnBitfield5[1] \div 16) % 2 > 0) THEN (IF settled40.displayPrice = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled40.displayPrice) ELSE << >>]
        settled42 == [settled41 EXCEPT !.workingPrice = IF settled41.numberOfReturnBitfields >= 5 /\ (settled41.returnBitfield5 # << >> /\ (settled41.returnBitfield5[1] \div 32) % 2 > 0) THEN (IF settled41.workingPrice = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled41.workingPrice) ELSE << >>]
        settled43 == [settled42 EXCEPT !.baseLiquidityIndicator = IF settled42.numberOfReturnBitfields >= 5 /\ (settled42.returnBitfield5 # << >> /\ (settled42.returnBitfield5[1] \div 64) % 2 > 0) THEN (IF settled42.baseLiquidityIndicator = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled42.baseLiquidityIndicator) ELSE << >>]
        settled44 == [settled43 EXCEPT !.expireTime = IF settled43.numberOfReturnBitfields >= 5 /\ (settled43.returnBitfield5 # << >> /\ (settled43.returnBitfield5[1] \div 128) % 2 > 0) THEN (IF settled43.expireTime = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled43.expireTime) ELSE << >>]
        settled45 == [settled44 EXCEPT !.secondaryOrderId = IF settled44.numberOfReturnBitfields >= 6 /\ (settled44.returnBitfield6 # << >> /\ settled44.returnBitfield6[1] % 2 > 0) THEN (IF settled44.secondaryOrderId = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled44.secondaryOrderId) ELSE << >>]
        settled46 == [settled45 EXCEPT !.attributedQuote = IF settled45.numberOfReturnBitfields >= 6 /\ (settled45.returnBitfield6 # << >> /\ (settled45.returnBitfield6[1] \div 8) % 2 > 0) THEN (IF settled45.attributedQuote = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled45.attributedQuote) ELSE << >>]
        settled47 == [settled46 EXCEPT !.extExecInst = IF settled46.numberOfReturnBitfields >= 6 /\ (settled46.returnBitfield6 # << >> /\ (settled46.returnBitfield6[1] \div 16) % 2 > 0) THEN (IF settled46.extExecInst = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled46.extExecInst) ELSE << >>]
        settled48 == [settled47 EXCEPT !.subLiquidityIndicator = IF settled47.numberOfReturnBitfields >= 7 /\ (settled47.returnBitfield7 # << >> /\ settled47.returnBitfield7[1] % 2 > 0) THEN (IF settled47.subLiquidityIndicator = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled47.subLiquidityIndicator) ELSE << >>]
        settled49 == [settled48 EXCEPT !.echoText = IF settled48.numberOfReturnBitfields >= 8 /\ (settled48.returnBitfield8 # << >> /\ (settled48.returnBitfield8[1] \div 2) % 2 > 0) THEN (IF settled48.echoText = << >> THEN <<[i \in 1 .. 64 |-> 0]>> ELSE settled48.echoText) ELSE << >>]
        settled50 == [settled49 EXCEPT !.stopPx = IF settled49.numberOfReturnBitfields >= 8 /\ (settled49.returnBitfield8 # << >> /\ (settled49.returnBitfield8[1] \div 4) % 2 > 0) THEN (IF settled49.stopPx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled49.stopPx) ELSE << >>]
        settled51 == [settled50 EXCEPT !.routingInst = IF settled50.numberOfReturnBitfields >= 8 /\ (settled50.returnBitfield8 # << >> /\ (settled50.returnBitfield8[1] \div 8) % 2 > 0) THEN (IF settled50.routingInst = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled50.routingInst) ELSE << >>]
        settled52 == [settled51 EXCEPT !.routStrategy = IF settled51.numberOfReturnBitfields >= 8 /\ (settled51.returnBitfield8 # << >> /\ (settled51.returnBitfield8[1] \div 16) % 2 > 0) THEN (IF settled51.routStrategy = << >> THEN <<[i \in 1 .. 6 |-> 0]>> ELSE settled51.routStrategy) ELSE << >>]
        settled53 == [settled52 EXCEPT !.routeDeliveryMethod = IF settled52.numberOfReturnBitfields >= 8 /\ (settled52.returnBitfield8 # << >> /\ (settled52.returnBitfield8[1] \div 32) % 2 > 0) THEN (IF settled52.routeDeliveryMethod = << >> THEN <<[i \in 1 .. 3 |-> 0]>> ELSE settled52.routeDeliveryMethod) ELSE << >>]
        settled54 == [settled53 EXCEPT !.exDestination = IF settled53.numberOfReturnBitfields >= 8 /\ (settled53.returnBitfield8 # << >> /\ (settled53.returnBitfield8[1] \div 64) % 2 > 0) THEN (IF settled53.exDestination = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled53.exDestination) ELSE << >>]
    IN  settled54

ZeroOrderAcknowledgmentMessage ==
    SettleOrderAcknowledgmentMessage([ transactTime            |-> [i \in 1 .. 8 |-> 0],
                                       clOrdId                 |-> [i \in 1 .. 20 |-> 0],
                                       orderId                 |-> [i \in 1 .. 8 |-> 0],
                                       reserved1               |-> [i \in 1 .. 1 |-> 0],
                                       numberOfReturnBitfields |-> 0,
                                       returnBitfield1         |-> << >>,
                                       returnBitfield2         |-> << >>,
                                       returnBitfield3         |-> << >>,
                                       returnBitfield4         |-> << >>,
                                       returnBitfield5         |-> << >>,
                                       returnBitfield6         |-> << >>,
                                       returnBitfield7         |-> << >>,
                                       returnBitfield8         |-> << >>,
                                       returnBitfield9         |-> << >>,
                                       returnBitfield10        |-> << >>,
                                       returnBitfield11        |-> << >>,
                                       returnBitfield12        |-> << >>,
                                       returnBitfield13        |-> << >>,
                                       returnBitfield14        |-> << >>,
                                       returnBitfield15        |-> << >>,
                                       returnBitfield16        |-> << >>,
                                       returnBitfield17        |-> << >>,
                                       side                    |-> << >>,
                                       pegDifference           |-> << >>,
                                       price                   |-> << >>,
                                       execInst                |-> << >>,
                                       ordType                 |-> << >>,
                                       timeInForce             |-> << >>,
                                       minQty                  |-> << >>,
                                       maxRemovePct            |-> << >>,
                                       symbol                  |-> << >>,
                                       symbolSfx               |-> << >>,
                                       capacity                |-> << >>,
                                       account                 |-> << >>,
                                       clearingFirm            |-> << >>,
                                       clearingAccount         |-> << >>,
                                       displayIndicator        |-> << >>,
                                       maxFloor                |-> << >>,
                                       discretionAmount        |-> << >>,
                                       orderQty                |-> << >>,
                                       preventMatch            |-> << >>,
                                       origClOrdId             |-> << >>,
                                       leavesQty               |-> << >>,
                                       lastShares              |-> << >>,
                                       lastPx                  |-> << >>,
                                       displayPrice            |-> << >>,
                                       workingPrice            |-> << >>,
                                       baseLiquidityIndicator  |-> << >>,
                                       expireTime              |-> << >>,
                                       secondaryOrderId        |-> << >>,
                                       attributedQuote         |-> << >>,
                                       extExecInst             |-> << >>,
                                       subLiquidityIndicator   |-> << >>,
                                       echoText                |-> << >>,
                                       stopPx                  |-> << >>,
                                       routingInst             |-> << >>,
                                       routStrategy            |-> << >>,
                                       routeDeliveryMethod     |-> << >>,
                                       exDestination           |-> << >> ])

(* Order Acknowledgment Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderAcknowledgmentMessage ==
    { ZeroOrderAcknowledgmentMessage }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.transactTime = one]) : one \in Sample(8) }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.clOrdId = one]) : one \in Sample(20) }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.orderId = one]) : one \in Sample(8) }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.reserved1 = one]) : one \in Sample(1) }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = one]) : one \in {0, 1, 255} }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 4, !.returnBitfield4 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 7, !.returnBitfield7 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 9, !.returnBitfield9 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 10, !.returnBitfield10 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 11, !.returnBitfield11 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 12, !.returnBitfield12 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 13, !.returnBitfield13 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 14, !.returnBitfield14 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield15 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 16, !.returnBitfield16 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 17, !.returnBitfield17 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<1>>, !.side = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<2>>, !.pegDifference = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<4>>, !.price = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<8>>, !.execInst = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<16>>, !.ordType = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<32>>, !.timeInForce = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<64>>, !.minQty = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<128>>, !.maxRemovePct = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<1>>, !.symbol = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<2>>, !.symbolSfx = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<64>>, !.capacity = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<1>>, !.account = one]) : one \in { <<held>> : held \in Sample(16) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<2>>, !.clearingFirm = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<4>>, !.clearingAccount = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<8>>, !.displayIndicator = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<16>>, !.maxFloor = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<32>>, !.discretionAmount = one]) : one \in { <<held>> : held \in Sample(2) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<64>>, !.orderQty = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<128>>, !.preventMatch = one]) : one \in { <<held>> : held \in Sample(3) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<1>>, !.origClOrdId = one]) : one \in { <<held>> : held \in Sample(20) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<2>>, !.leavesQty = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<4>>, !.lastShares = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<8>>, !.lastPx = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<16>>, !.displayPrice = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<32>>, !.workingPrice = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<64>>, !.baseLiquidityIndicator = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<128>>, !.expireTime = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = <<1>>, !.secondaryOrderId = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = <<8>>, !.attributedQuote = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = <<16>>, !.extExecInst = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 7, !.returnBitfield7 = <<1>>, !.subLiquidityIndicator = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<2>>, !.echoText = one]) : one \in { <<held>> : held \in Sample(64) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<4>>, !.stopPx = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<8>>, !.routingInst = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<16>>, !.routStrategy = one]) : one \in { <<held>> : held \in Sample(6) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<32>>, !.routeDeliveryMethod = one]) : one \in { <<held>> : held \in Sample(3) } }
        \cup { SettleOrderAcknowledgmentMessage([ZeroOrderAcknowledgmentMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<64>>, !.exDestination = one]) : one \in { <<held>> : held \in Sample(1) } }

(***************************************************************************)
(* Order Rejected Message                                                  *)
(***************************************************************************)

OrderRejectedMessage ==
    [ transactionTime         : Sample(8),
      clOrdId                 : Sample(20),
      orderRejectReason       : Sample(1),
      text                    : Sample(60),
      reserved1               : Sample(1),
      numberOfReturnBitfields : 0 .. 255,
      returnBitfield1         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield2         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield3         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield4         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield5         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield6         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield7         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield8         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield9         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield10        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield11        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield12        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield13        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield14        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield15        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield16        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield17        : { << >> } \cup { <<held>> : held \in Sample(1) },
      side                    : { << >> } \cup { <<held>> : held \in Sample(1) },
      pegDifference           : { << >> } \cup { <<held>> : held \in Sample(8) },
      price                   : { << >> } \cup { <<held>> : held \in Sample(8) },
      execInst                : { << >> } \cup { <<held>> : held \in Sample(1) },
      ordType                 : { << >> } \cup { <<held>> : held \in Sample(1) },
      timeInForce             : { << >> } \cup { <<held>> : held \in Sample(1) },
      minQty                  : { << >> } \cup { <<held>> : held \in Sample(4) },
      maxRemovePct            : { << >> } \cup { <<held>> : held \in Sample(1) },
      symbol                  : { << >> } \cup { <<held>> : held \in Sample(8) },
      symbolSfx               : { << >> } \cup { <<held>> : held \in Sample(8) },
      capacity                : { << >> } \cup { <<held>> : held \in Sample(1) },
      account                 : { << >> } \cup { <<held>> : held \in Sample(16) },
      clearingFirm            : { << >> } \cup { <<held>> : held \in Sample(4) },
      clearingAccount         : { << >> } \cup { <<held>> : held \in Sample(4) },
      displayIndicator        : { << >> } \cup { <<held>> : held \in Sample(1) },
      maxFloor                : { << >> } \cup { <<held>> : held \in Sample(4) },
      discretionAmount        : { << >> } \cup { <<held>> : held \in Sample(2) },
      orderQty                : { << >> } \cup { <<held>> : held \in Sample(4) },
      preventMatch            : { << >> } \cup { <<held>> : held \in Sample(3) },
      secondaryOrderId        : { << >> } \cup { <<held>> : held \in Sample(8) },
      attributedQuote         : { << >> } \cup { <<held>> : held \in Sample(1) },
      extExecInst             : { << >> } \cup { <<held>> : held \in Sample(1) },
      echoText                : { << >> } \cup { <<held>> : held \in Sample(64) },
      stopPx                  : { << >> } \cup { <<held>> : held \in Sample(8) },
      routingInst             : { << >> } \cup { <<held>> : held \in Sample(4) },
      routStrategy            : { << >> } \cup { <<held>> : held \in Sample(6) },
      routeDeliveryMethod     : { << >> } \cup { <<held>> : held \in Sample(3) },
      exDestination           : { << >> } \cup { <<held>> : held \in Sample(1) } ]

EncodeOrderRejectedMessage(message) ==
    message.transactionTime
        \o message.clOrdId
        \o message.orderRejectReason
        \o message.text
        \o message.reserved1
        \o EncodeUIntBE(message.numberOfReturnBitfields, 1)
        \o (IF message.returnBitfield1 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield1[1], 1))
        \o (IF message.returnBitfield2 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield2[1], 1))
        \o (IF message.returnBitfield3 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield3[1], 1))
        \o (IF message.returnBitfield4 = << >> THEN << >> ELSE message.returnBitfield4[1])
        \o (IF message.returnBitfield5 = << >> THEN << >> ELSE message.returnBitfield5[1])
        \o (IF message.returnBitfield6 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield6[1], 1))
        \o (IF message.returnBitfield7 = << >> THEN << >> ELSE message.returnBitfield7[1])
        \o (IF message.returnBitfield8 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield8[1], 1))
        \o (IF message.returnBitfield9 = << >> THEN << >> ELSE message.returnBitfield9[1])
        \o (IF message.returnBitfield10 = << >> THEN << >> ELSE message.returnBitfield10[1])
        \o (IF message.returnBitfield11 = << >> THEN << >> ELSE message.returnBitfield11[1])
        \o (IF message.returnBitfield12 = << >> THEN << >> ELSE message.returnBitfield12[1])
        \o (IF message.returnBitfield13 = << >> THEN << >> ELSE message.returnBitfield13[1])
        \o (IF message.returnBitfield14 = << >> THEN << >> ELSE message.returnBitfield14[1])
        \o (IF message.returnBitfield15 = << >> THEN << >> ELSE message.returnBitfield15[1])
        \o (IF message.returnBitfield16 = << >> THEN << >> ELSE message.returnBitfield16[1])
        \o (IF message.returnBitfield17 = << >> THEN << >> ELSE message.returnBitfield17[1])
        \o (IF message.side = << >> THEN << >> ELSE message.side[1])
        \o (IF message.pegDifference = << >> THEN << >> ELSE message.pegDifference[1])
        \o (IF message.price = << >> THEN << >> ELSE message.price[1])
        \o (IF message.execInst = << >> THEN << >> ELSE message.execInst[1])
        \o (IF message.ordType = << >> THEN << >> ELSE message.ordType[1])
        \o (IF message.timeInForce = << >> THEN << >> ELSE message.timeInForce[1])
        \o (IF message.minQty = << >> THEN << >> ELSE message.minQty[1])
        \o (IF message.maxRemovePct = << >> THEN << >> ELSE message.maxRemovePct[1])
        \o (IF message.symbol = << >> THEN << >> ELSE message.symbol[1])
        \o (IF message.symbolSfx = << >> THEN << >> ELSE message.symbolSfx[1])
        \o (IF message.capacity = << >> THEN << >> ELSE message.capacity[1])
        \o (IF message.account = << >> THEN << >> ELSE message.account[1])
        \o (IF message.clearingFirm = << >> THEN << >> ELSE message.clearingFirm[1])
        \o (IF message.clearingAccount = << >> THEN << >> ELSE message.clearingAccount[1])
        \o (IF message.displayIndicator = << >> THEN << >> ELSE message.displayIndicator[1])
        \o (IF message.maxFloor = << >> THEN << >> ELSE message.maxFloor[1])
        \o (IF message.discretionAmount = << >> THEN << >> ELSE message.discretionAmount[1])
        \o (IF message.orderQty = << >> THEN << >> ELSE message.orderQty[1])
        \o (IF message.preventMatch = << >> THEN << >> ELSE message.preventMatch[1])
        \o (IF message.secondaryOrderId = << >> THEN << >> ELSE message.secondaryOrderId[1])
        \o (IF message.attributedQuote = << >> THEN << >> ELSE message.attributedQuote[1])
        \o (IF message.extExecInst = << >> THEN << >> ELSE message.extExecInst[1])
        \o (IF message.echoText = << >> THEN << >> ELSE message.echoText[1])
        \o (IF message.stopPx = << >> THEN << >> ELSE message.stopPx[1])
        \o (IF message.routingInst = << >> THEN << >> ELSE message.routingInst[1])
        \o (IF message.routStrategy = << >> THEN << >> ELSE message.routStrategy[1])
        \o (IF message.routeDeliveryMethod = << >> THEN << >> ELSE message.routeDeliveryMethod[1])
        \o (IF message.exDestination = << >> THEN << >> ELSE message.exDestination[1])

DecodeOrderRejectedMessage(bytes) ==
    LET transactionTime == ReadBytes(bytes, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(transactionTime.rest, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET orderRejectReason == ReadBytes(clOrdId.rest, 1) IN IF ~orderRejectReason.ok THEN Fail ELSE
    LET text == ReadBytes(orderRejectReason.rest, 60) IN IF ~text.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(text.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET numberOfReturnBitfields == ReadUIntBE(reserved1.rest, 1) IN IF ~numberOfReturnBitfields.ok THEN Fail ELSE
    LET returnBitfield1 == ReadWhen(numberOfReturnBitfields.value >= 1, ReadUIntLE(numberOfReturnBitfields.rest, 1), numberOfReturnBitfields.rest) IN IF ~returnBitfield1.ok THEN Fail ELSE
    LET returnBitfield2 == ReadWhen(numberOfReturnBitfields.value >= 2, ReadUIntLE(returnBitfield1.rest, 1), returnBitfield1.rest) IN IF ~returnBitfield2.ok THEN Fail ELSE
    LET returnBitfield3 == ReadWhen(numberOfReturnBitfields.value >= 3, ReadUIntLE(returnBitfield2.rest, 1), returnBitfield2.rest) IN IF ~returnBitfield3.ok THEN Fail ELSE
    LET returnBitfield4 == ReadWhen(numberOfReturnBitfields.value >= 4, ReadBytes(returnBitfield3.rest, 1), returnBitfield3.rest) IN IF ~returnBitfield4.ok THEN Fail ELSE
    LET returnBitfield5 == ReadWhen(numberOfReturnBitfields.value >= 5, ReadBytes(returnBitfield4.rest, 1), returnBitfield4.rest) IN IF ~returnBitfield5.ok THEN Fail ELSE
    LET returnBitfield6 == ReadWhen(numberOfReturnBitfields.value >= 6, ReadUIntLE(returnBitfield5.rest, 1), returnBitfield5.rest) IN IF ~returnBitfield6.ok THEN Fail ELSE
    LET returnBitfield7 == ReadWhen(numberOfReturnBitfields.value >= 7, ReadBytes(returnBitfield6.rest, 1), returnBitfield6.rest) IN IF ~returnBitfield7.ok THEN Fail ELSE
    LET returnBitfield8 == ReadWhen(numberOfReturnBitfields.value >= 8, ReadUIntLE(returnBitfield7.rest, 1), returnBitfield7.rest) IN IF ~returnBitfield8.ok THEN Fail ELSE
    LET returnBitfield9 == ReadWhen(numberOfReturnBitfields.value >= 9, ReadBytes(returnBitfield8.rest, 1), returnBitfield8.rest) IN IF ~returnBitfield9.ok THEN Fail ELSE
    LET returnBitfield10 == ReadWhen(numberOfReturnBitfields.value >= 10, ReadBytes(returnBitfield9.rest, 1), returnBitfield9.rest) IN IF ~returnBitfield10.ok THEN Fail ELSE
    LET returnBitfield11 == ReadWhen(numberOfReturnBitfields.value >= 11, ReadBytes(returnBitfield10.rest, 1), returnBitfield10.rest) IN IF ~returnBitfield11.ok THEN Fail ELSE
    LET returnBitfield12 == ReadWhen(numberOfReturnBitfields.value >= 12, ReadBytes(returnBitfield11.rest, 1), returnBitfield11.rest) IN IF ~returnBitfield12.ok THEN Fail ELSE
    LET returnBitfield13 == ReadWhen(numberOfReturnBitfields.value >= 13, ReadBytes(returnBitfield12.rest, 1), returnBitfield12.rest) IN IF ~returnBitfield13.ok THEN Fail ELSE
    LET returnBitfield14 == ReadWhen(numberOfReturnBitfields.value >= 14, ReadBytes(returnBitfield13.rest, 1), returnBitfield13.rest) IN IF ~returnBitfield14.ok THEN Fail ELSE
    LET returnBitfield15 == ReadWhen(numberOfReturnBitfields.value >= 15, ReadBytes(returnBitfield14.rest, 1), returnBitfield14.rest) IN IF ~returnBitfield15.ok THEN Fail ELSE
    LET returnBitfield16 == ReadWhen(numberOfReturnBitfields.value >= 16, ReadBytes(returnBitfield15.rest, 1), returnBitfield15.rest) IN IF ~returnBitfield16.ok THEN Fail ELSE
    LET returnBitfield17 == ReadWhen(numberOfReturnBitfields.value >= 17, ReadBytes(returnBitfield16.rest, 1), returnBitfield16.rest) IN IF ~returnBitfield17.ok THEN Fail ELSE
    LET side == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ returnBitfield1.value[1] % 2 > 0), ReadBytes(returnBitfield17.rest, 1), returnBitfield17.rest) IN IF ~side.ok THEN Fail ELSE
    LET pegDifference == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 2) % 2 > 0), ReadBytes(side.rest, 8), side.rest) IN IF ~pegDifference.ok THEN Fail ELSE
    LET price == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 4) % 2 > 0), ReadBytes(pegDifference.rest, 8), pegDifference.rest) IN IF ~price.ok THEN Fail ELSE
    LET execInst == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 8) % 2 > 0), ReadBytes(price.rest, 1), price.rest) IN IF ~execInst.ok THEN Fail ELSE
    LET ordType == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 16) % 2 > 0), ReadBytes(execInst.rest, 1), execInst.rest) IN IF ~ordType.ok THEN Fail ELSE
    LET timeInForce == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 32) % 2 > 0), ReadBytes(ordType.rest, 1), ordType.rest) IN IF ~timeInForce.ok THEN Fail ELSE
    LET minQty == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 64) % 2 > 0), ReadBytes(timeInForce.rest, 4), timeInForce.rest) IN IF ~minQty.ok THEN Fail ELSE
    LET maxRemovePct == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 128) % 2 > 0), ReadBytes(minQty.rest, 1), minQty.rest) IN IF ~maxRemovePct.ok THEN Fail ELSE
    LET symbol == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ returnBitfield2.value[1] % 2 > 0), ReadBytes(maxRemovePct.rest, 8), maxRemovePct.rest) IN IF ~symbol.ok THEN Fail ELSE
    LET symbolSfx == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ (returnBitfield2.value[1] \div 2) % 2 > 0), ReadBytes(symbol.rest, 8), symbol.rest) IN IF ~symbolSfx.ok THEN Fail ELSE
    LET capacity == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ (returnBitfield2.value[1] \div 64) % 2 > 0), ReadBytes(symbolSfx.rest, 1), symbolSfx.rest) IN IF ~capacity.ok THEN Fail ELSE
    LET account == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ returnBitfield3.value[1] % 2 > 0), ReadBytes(capacity.rest, 16), capacity.rest) IN IF ~account.ok THEN Fail ELSE
    LET clearingFirm == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 2) % 2 > 0), ReadBytes(account.rest, 4), account.rest) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET clearingAccount == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 4) % 2 > 0), ReadBytes(clearingFirm.rest, 4), clearingFirm.rest) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET displayIndicator == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 8) % 2 > 0), ReadBytes(clearingAccount.rest, 1), clearingAccount.rest) IN IF ~displayIndicator.ok THEN Fail ELSE
    LET maxFloor == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 16) % 2 > 0), ReadBytes(displayIndicator.rest, 4), displayIndicator.rest) IN IF ~maxFloor.ok THEN Fail ELSE
    LET discretionAmount == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 32) % 2 > 0), ReadBytes(maxFloor.rest, 2), maxFloor.rest) IN IF ~discretionAmount.ok THEN Fail ELSE
    LET orderQty == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 64) % 2 > 0), ReadBytes(discretionAmount.rest, 4), discretionAmount.rest) IN IF ~orderQty.ok THEN Fail ELSE
    LET preventMatch == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 128) % 2 > 0), ReadBytes(orderQty.rest, 3), orderQty.rest) IN IF ~preventMatch.ok THEN Fail ELSE
    LET secondaryOrderId == ReadWhen(numberOfReturnBitfields.value >= 6 /\ (returnBitfield6.value # << >> /\ returnBitfield6.value[1] % 2 > 0), ReadBytes(preventMatch.rest, 8), preventMatch.rest) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET attributedQuote == ReadWhen(numberOfReturnBitfields.value >= 6 /\ (returnBitfield6.value # << >> /\ (returnBitfield6.value[1] \div 8) % 2 > 0), ReadBytes(secondaryOrderId.rest, 1), secondaryOrderId.rest) IN IF ~attributedQuote.ok THEN Fail ELSE
    LET extExecInst == ReadWhen(numberOfReturnBitfields.value >= 6 /\ (returnBitfield6.value # << >> /\ (returnBitfield6.value[1] \div 16) % 2 > 0), ReadBytes(attributedQuote.rest, 1), attributedQuote.rest) IN IF ~extExecInst.ok THEN Fail ELSE
    LET echoText == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 2) % 2 > 0), ReadBytes(extExecInst.rest, 64), extExecInst.rest) IN IF ~echoText.ok THEN Fail ELSE
    LET stopPx == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 4) % 2 > 0), ReadBytes(echoText.rest, 8), echoText.rest) IN IF ~stopPx.ok THEN Fail ELSE
    LET routingInst == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 8) % 2 > 0), ReadBytes(stopPx.rest, 4), stopPx.rest) IN IF ~routingInst.ok THEN Fail ELSE
    LET routStrategy == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 16) % 2 > 0), ReadBytes(routingInst.rest, 6), routingInst.rest) IN IF ~routStrategy.ok THEN Fail ELSE
    LET routeDeliveryMethod == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 32) % 2 > 0), ReadBytes(routStrategy.rest, 3), routStrategy.rest) IN IF ~routeDeliveryMethod.ok THEN Fail ELSE
    LET exDestination == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 64) % 2 > 0), ReadBytes(routeDeliveryMethod.rest, 1), routeDeliveryMethod.rest) IN IF ~exDestination.ok THEN Fail ELSE
    Ok([ transactionTime         |-> transactionTime.value,
         clOrdId                 |-> clOrdId.value,
         orderRejectReason       |-> orderRejectReason.value,
         text                    |-> text.value,
         reserved1               |-> reserved1.value,
         numberOfReturnBitfields |-> numberOfReturnBitfields.value,
         returnBitfield1         |-> returnBitfield1.value,
         returnBitfield2         |-> returnBitfield2.value,
         returnBitfield3         |-> returnBitfield3.value,
         returnBitfield4         |-> returnBitfield4.value,
         returnBitfield5         |-> returnBitfield5.value,
         returnBitfield6         |-> returnBitfield6.value,
         returnBitfield7         |-> returnBitfield7.value,
         returnBitfield8         |-> returnBitfield8.value,
         returnBitfield9         |-> returnBitfield9.value,
         returnBitfield10        |-> returnBitfield10.value,
         returnBitfield11        |-> returnBitfield11.value,
         returnBitfield12        |-> returnBitfield12.value,
         returnBitfield13        |-> returnBitfield13.value,
         returnBitfield14        |-> returnBitfield14.value,
         returnBitfield15        |-> returnBitfield15.value,
         returnBitfield16        |-> returnBitfield16.value,
         returnBitfield17        |-> returnBitfield17.value,
         side                    |-> side.value,
         pegDifference           |-> pegDifference.value,
         price                   |-> price.value,
         execInst                |-> execInst.value,
         ordType                 |-> ordType.value,
         timeInForce             |-> timeInForce.value,
         minQty                  |-> minQty.value,
         maxRemovePct            |-> maxRemovePct.value,
         symbol                  |-> symbol.value,
         symbolSfx               |-> symbolSfx.value,
         capacity                |-> capacity.value,
         account                 |-> account.value,
         clearingFirm            |-> clearingFirm.value,
         clearingAccount         |-> clearingAccount.value,
         displayIndicator        |-> displayIndicator.value,
         maxFloor                |-> maxFloor.value,
         discretionAmount        |-> discretionAmount.value,
         orderQty                |-> orderQty.value,
         preventMatch            |-> preventMatch.value,
         secondaryOrderId        |-> secondaryOrderId.value,
         attributedQuote         |-> attributedQuote.value,
         extExecInst             |-> extExecInst.value,
         echoText                |-> echoText.value,
         stopPx                  |-> stopPx.value,
         routingInst             |-> routingInst.value,
         routStrategy            |-> routStrategy.value,
         routeDeliveryMethod     |-> routeDeliveryMethod.value,
         exDestination           |-> exDestination.value ], exDestination.rest)

(* Order Rejected Message with each field marked present by fields before it there exactly where they say *)
SettleOrderRejectedMessage(message) ==
    LET settled1 == [message EXCEPT !.returnBitfield1 = IF message.numberOfReturnBitfields >= 1 THEN (IF message.returnBitfield1 = << >> THEN <<0>> ELSE message.returnBitfield1) ELSE << >>]
        settled2 == [settled1 EXCEPT !.returnBitfield2 = IF settled1.numberOfReturnBitfields >= 2 THEN (IF settled1.returnBitfield2 = << >> THEN <<0>> ELSE settled1.returnBitfield2) ELSE << >>]
        settled3 == [settled2 EXCEPT !.returnBitfield3 = IF settled2.numberOfReturnBitfields >= 3 THEN (IF settled2.returnBitfield3 = << >> THEN <<0>> ELSE settled2.returnBitfield3) ELSE << >>]
        settled4 == [settled3 EXCEPT !.returnBitfield4 = IF settled3.numberOfReturnBitfields >= 4 THEN (IF settled3.returnBitfield4 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled3.returnBitfield4) ELSE << >>]
        settled5 == [settled4 EXCEPT !.returnBitfield5 = IF settled4.numberOfReturnBitfields >= 5 THEN (IF settled4.returnBitfield5 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled4.returnBitfield5) ELSE << >>]
        settled6 == [settled5 EXCEPT !.returnBitfield6 = IF settled5.numberOfReturnBitfields >= 6 THEN (IF settled5.returnBitfield6 = << >> THEN <<0>> ELSE settled5.returnBitfield6) ELSE << >>]
        settled7 == [settled6 EXCEPT !.returnBitfield7 = IF settled6.numberOfReturnBitfields >= 7 THEN (IF settled6.returnBitfield7 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled6.returnBitfield7) ELSE << >>]
        settled8 == [settled7 EXCEPT !.returnBitfield8 = IF settled7.numberOfReturnBitfields >= 8 THEN (IF settled7.returnBitfield8 = << >> THEN <<0>> ELSE settled7.returnBitfield8) ELSE << >>]
        settled9 == [settled8 EXCEPT !.returnBitfield9 = IF settled8.numberOfReturnBitfields >= 9 THEN (IF settled8.returnBitfield9 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled8.returnBitfield9) ELSE << >>]
        settled10 == [settled9 EXCEPT !.returnBitfield10 = IF settled9.numberOfReturnBitfields >= 10 THEN (IF settled9.returnBitfield10 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled9.returnBitfield10) ELSE << >>]
        settled11 == [settled10 EXCEPT !.returnBitfield11 = IF settled10.numberOfReturnBitfields >= 11 THEN (IF settled10.returnBitfield11 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled10.returnBitfield11) ELSE << >>]
        settled12 == [settled11 EXCEPT !.returnBitfield12 = IF settled11.numberOfReturnBitfields >= 12 THEN (IF settled11.returnBitfield12 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled11.returnBitfield12) ELSE << >>]
        settled13 == [settled12 EXCEPT !.returnBitfield13 = IF settled12.numberOfReturnBitfields >= 13 THEN (IF settled12.returnBitfield13 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled12.returnBitfield13) ELSE << >>]
        settled14 == [settled13 EXCEPT !.returnBitfield14 = IF settled13.numberOfReturnBitfields >= 14 THEN (IF settled13.returnBitfield14 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled13.returnBitfield14) ELSE << >>]
        settled15 == [settled14 EXCEPT !.returnBitfield15 = IF settled14.numberOfReturnBitfields >= 15 THEN (IF settled14.returnBitfield15 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled14.returnBitfield15) ELSE << >>]
        settled16 == [settled15 EXCEPT !.returnBitfield16 = IF settled15.numberOfReturnBitfields >= 16 THEN (IF settled15.returnBitfield16 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled15.returnBitfield16) ELSE << >>]
        settled17 == [settled16 EXCEPT !.returnBitfield17 = IF settled16.numberOfReturnBitfields >= 17 THEN (IF settled16.returnBitfield17 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled16.returnBitfield17) ELSE << >>]
        settled18 == [settled17 EXCEPT !.side = IF settled17.numberOfReturnBitfields >= 1 /\ (settled17.returnBitfield1 # << >> /\ settled17.returnBitfield1[1] % 2 > 0) THEN (IF settled17.side = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled17.side) ELSE << >>]
        settled19 == [settled18 EXCEPT !.pegDifference = IF settled18.numberOfReturnBitfields >= 1 /\ (settled18.returnBitfield1 # << >> /\ (settled18.returnBitfield1[1] \div 2) % 2 > 0) THEN (IF settled18.pegDifference = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled18.pegDifference) ELSE << >>]
        settled20 == [settled19 EXCEPT !.price = IF settled19.numberOfReturnBitfields >= 1 /\ (settled19.returnBitfield1 # << >> /\ (settled19.returnBitfield1[1] \div 4) % 2 > 0) THEN (IF settled19.price = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled19.price) ELSE << >>]
        settled21 == [settled20 EXCEPT !.execInst = IF settled20.numberOfReturnBitfields >= 1 /\ (settled20.returnBitfield1 # << >> /\ (settled20.returnBitfield1[1] \div 8) % 2 > 0) THEN (IF settled20.execInst = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled20.execInst) ELSE << >>]
        settled22 == [settled21 EXCEPT !.ordType = IF settled21.numberOfReturnBitfields >= 1 /\ (settled21.returnBitfield1 # << >> /\ (settled21.returnBitfield1[1] \div 16) % 2 > 0) THEN (IF settled21.ordType = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled21.ordType) ELSE << >>]
        settled23 == [settled22 EXCEPT !.timeInForce = IF settled22.numberOfReturnBitfields >= 1 /\ (settled22.returnBitfield1 # << >> /\ (settled22.returnBitfield1[1] \div 32) % 2 > 0) THEN (IF settled22.timeInForce = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled22.timeInForce) ELSE << >>]
        settled24 == [settled23 EXCEPT !.minQty = IF settled23.numberOfReturnBitfields >= 1 /\ (settled23.returnBitfield1 # << >> /\ (settled23.returnBitfield1[1] \div 64) % 2 > 0) THEN (IF settled23.minQty = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled23.minQty) ELSE << >>]
        settled25 == [settled24 EXCEPT !.maxRemovePct = IF settled24.numberOfReturnBitfields >= 1 /\ (settled24.returnBitfield1 # << >> /\ (settled24.returnBitfield1[1] \div 128) % 2 > 0) THEN (IF settled24.maxRemovePct = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled24.maxRemovePct) ELSE << >>]
        settled26 == [settled25 EXCEPT !.symbol = IF settled25.numberOfReturnBitfields >= 2 /\ (settled25.returnBitfield2 # << >> /\ settled25.returnBitfield2[1] % 2 > 0) THEN (IF settled25.symbol = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled25.symbol) ELSE << >>]
        settled27 == [settled26 EXCEPT !.symbolSfx = IF settled26.numberOfReturnBitfields >= 2 /\ (settled26.returnBitfield2 # << >> /\ (settled26.returnBitfield2[1] \div 2) % 2 > 0) THEN (IF settled26.symbolSfx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled26.symbolSfx) ELSE << >>]
        settled28 == [settled27 EXCEPT !.capacity = IF settled27.numberOfReturnBitfields >= 2 /\ (settled27.returnBitfield2 # << >> /\ (settled27.returnBitfield2[1] \div 64) % 2 > 0) THEN (IF settled27.capacity = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled27.capacity) ELSE << >>]
        settled29 == [settled28 EXCEPT !.account = IF settled28.numberOfReturnBitfields >= 3 /\ (settled28.returnBitfield3 # << >> /\ settled28.returnBitfield3[1] % 2 > 0) THEN (IF settled28.account = << >> THEN <<[i \in 1 .. 16 |-> 0]>> ELSE settled28.account) ELSE << >>]
        settled30 == [settled29 EXCEPT !.clearingFirm = IF settled29.numberOfReturnBitfields >= 3 /\ (settled29.returnBitfield3 # << >> /\ (settled29.returnBitfield3[1] \div 2) % 2 > 0) THEN (IF settled29.clearingFirm = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled29.clearingFirm) ELSE << >>]
        settled31 == [settled30 EXCEPT !.clearingAccount = IF settled30.numberOfReturnBitfields >= 3 /\ (settled30.returnBitfield3 # << >> /\ (settled30.returnBitfield3[1] \div 4) % 2 > 0) THEN (IF settled30.clearingAccount = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled30.clearingAccount) ELSE << >>]
        settled32 == [settled31 EXCEPT !.displayIndicator = IF settled31.numberOfReturnBitfields >= 3 /\ (settled31.returnBitfield3 # << >> /\ (settled31.returnBitfield3[1] \div 8) % 2 > 0) THEN (IF settled31.displayIndicator = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled31.displayIndicator) ELSE << >>]
        settled33 == [settled32 EXCEPT !.maxFloor = IF settled32.numberOfReturnBitfields >= 3 /\ (settled32.returnBitfield3 # << >> /\ (settled32.returnBitfield3[1] \div 16) % 2 > 0) THEN (IF settled32.maxFloor = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled32.maxFloor) ELSE << >>]
        settled34 == [settled33 EXCEPT !.discretionAmount = IF settled33.numberOfReturnBitfields >= 3 /\ (settled33.returnBitfield3 # << >> /\ (settled33.returnBitfield3[1] \div 32) % 2 > 0) THEN (IF settled33.discretionAmount = << >> THEN <<[i \in 1 .. 2 |-> 0]>> ELSE settled33.discretionAmount) ELSE << >>]
        settled35 == [settled34 EXCEPT !.orderQty = IF settled34.numberOfReturnBitfields >= 3 /\ (settled34.returnBitfield3 # << >> /\ (settled34.returnBitfield3[1] \div 64) % 2 > 0) THEN (IF settled34.orderQty = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled34.orderQty) ELSE << >>]
        settled36 == [settled35 EXCEPT !.preventMatch = IF settled35.numberOfReturnBitfields >= 3 /\ (settled35.returnBitfield3 # << >> /\ (settled35.returnBitfield3[1] \div 128) % 2 > 0) THEN (IF settled35.preventMatch = << >> THEN <<[i \in 1 .. 3 |-> 0]>> ELSE settled35.preventMatch) ELSE << >>]
        settled37 == [settled36 EXCEPT !.secondaryOrderId = IF settled36.numberOfReturnBitfields >= 6 /\ (settled36.returnBitfield6 # << >> /\ settled36.returnBitfield6[1] % 2 > 0) THEN (IF settled36.secondaryOrderId = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled36.secondaryOrderId) ELSE << >>]
        settled38 == [settled37 EXCEPT !.attributedQuote = IF settled37.numberOfReturnBitfields >= 6 /\ (settled37.returnBitfield6 # << >> /\ (settled37.returnBitfield6[1] \div 8) % 2 > 0) THEN (IF settled37.attributedQuote = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled37.attributedQuote) ELSE << >>]
        settled39 == [settled38 EXCEPT !.extExecInst = IF settled38.numberOfReturnBitfields >= 6 /\ (settled38.returnBitfield6 # << >> /\ (settled38.returnBitfield6[1] \div 16) % 2 > 0) THEN (IF settled38.extExecInst = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled38.extExecInst) ELSE << >>]
        settled40 == [settled39 EXCEPT !.echoText = IF settled39.numberOfReturnBitfields >= 8 /\ (settled39.returnBitfield8 # << >> /\ (settled39.returnBitfield8[1] \div 2) % 2 > 0) THEN (IF settled39.echoText = << >> THEN <<[i \in 1 .. 64 |-> 0]>> ELSE settled39.echoText) ELSE << >>]
        settled41 == [settled40 EXCEPT !.stopPx = IF settled40.numberOfReturnBitfields >= 8 /\ (settled40.returnBitfield8 # << >> /\ (settled40.returnBitfield8[1] \div 4) % 2 > 0) THEN (IF settled40.stopPx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled40.stopPx) ELSE << >>]
        settled42 == [settled41 EXCEPT !.routingInst = IF settled41.numberOfReturnBitfields >= 8 /\ (settled41.returnBitfield8 # << >> /\ (settled41.returnBitfield8[1] \div 8) % 2 > 0) THEN (IF settled41.routingInst = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled41.routingInst) ELSE << >>]
        settled43 == [settled42 EXCEPT !.routStrategy = IF settled42.numberOfReturnBitfields >= 8 /\ (settled42.returnBitfield8 # << >> /\ (settled42.returnBitfield8[1] \div 16) % 2 > 0) THEN (IF settled42.routStrategy = << >> THEN <<[i \in 1 .. 6 |-> 0]>> ELSE settled42.routStrategy) ELSE << >>]
        settled44 == [settled43 EXCEPT !.routeDeliveryMethod = IF settled43.numberOfReturnBitfields >= 8 /\ (settled43.returnBitfield8 # << >> /\ (settled43.returnBitfield8[1] \div 32) % 2 > 0) THEN (IF settled43.routeDeliveryMethod = << >> THEN <<[i \in 1 .. 3 |-> 0]>> ELSE settled43.routeDeliveryMethod) ELSE << >>]
        settled45 == [settled44 EXCEPT !.exDestination = IF settled44.numberOfReturnBitfields >= 8 /\ (settled44.returnBitfield8 # << >> /\ (settled44.returnBitfield8[1] \div 64) % 2 > 0) THEN (IF settled44.exDestination = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled44.exDestination) ELSE << >>]
    IN  settled45

ZeroOrderRejectedMessage ==
    SettleOrderRejectedMessage([ transactionTime         |-> [i \in 1 .. 8 |-> 0],
                                 clOrdId                 |-> [i \in 1 .. 20 |-> 0],
                                 orderRejectReason       |-> [i \in 1 .. 1 |-> 0],
                                 text                    |-> [i \in 1 .. 60 |-> 0],
                                 reserved1               |-> [i \in 1 .. 1 |-> 0],
                                 numberOfReturnBitfields |-> 0,
                                 returnBitfield1         |-> << >>,
                                 returnBitfield2         |-> << >>,
                                 returnBitfield3         |-> << >>,
                                 returnBitfield4         |-> << >>,
                                 returnBitfield5         |-> << >>,
                                 returnBitfield6         |-> << >>,
                                 returnBitfield7         |-> << >>,
                                 returnBitfield8         |-> << >>,
                                 returnBitfield9         |-> << >>,
                                 returnBitfield10        |-> << >>,
                                 returnBitfield11        |-> << >>,
                                 returnBitfield12        |-> << >>,
                                 returnBitfield13        |-> << >>,
                                 returnBitfield14        |-> << >>,
                                 returnBitfield15        |-> << >>,
                                 returnBitfield16        |-> << >>,
                                 returnBitfield17        |-> << >>,
                                 side                    |-> << >>,
                                 pegDifference           |-> << >>,
                                 price                   |-> << >>,
                                 execInst                |-> << >>,
                                 ordType                 |-> << >>,
                                 timeInForce             |-> << >>,
                                 minQty                  |-> << >>,
                                 maxRemovePct            |-> << >>,
                                 symbol                  |-> << >>,
                                 symbolSfx               |-> << >>,
                                 capacity                |-> << >>,
                                 account                 |-> << >>,
                                 clearingFirm            |-> << >>,
                                 clearingAccount         |-> << >>,
                                 displayIndicator        |-> << >>,
                                 maxFloor                |-> << >>,
                                 discretionAmount        |-> << >>,
                                 orderQty                |-> << >>,
                                 preventMatch            |-> << >>,
                                 secondaryOrderId        |-> << >>,
                                 attributedQuote         |-> << >>,
                                 extExecInst             |-> << >>,
                                 echoText                |-> << >>,
                                 stopPx                  |-> << >>,
                                 routingInst             |-> << >>,
                                 routStrategy            |-> << >>,
                                 routeDeliveryMethod     |-> << >>,
                                 exDestination           |-> << >> ])

(* Order Rejected Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderRejectedMessage ==
    { ZeroOrderRejectedMessage }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.transactionTime = one]) : one \in Sample(8) }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.clOrdId = one]) : one \in Sample(20) }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.orderRejectReason = one]) : one \in Sample(1) }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.text = one]) : one \in Sample(60) }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.reserved1 = one]) : one \in Sample(1) }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = one]) : one \in {0, 1, 255} }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 4, !.returnBitfield4 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 7, !.returnBitfield7 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 9, !.returnBitfield9 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 10, !.returnBitfield10 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 11, !.returnBitfield11 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 12, !.returnBitfield12 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 13, !.returnBitfield13 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 14, !.returnBitfield14 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield15 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 16, !.returnBitfield16 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 17, !.returnBitfield17 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<1>>, !.side = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<2>>, !.pegDifference = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<4>>, !.price = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<8>>, !.execInst = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<16>>, !.ordType = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<32>>, !.timeInForce = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<64>>, !.minQty = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<128>>, !.maxRemovePct = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<1>>, !.symbol = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<2>>, !.symbolSfx = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<64>>, !.capacity = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<1>>, !.account = one]) : one \in { <<held>> : held \in Sample(16) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<2>>, !.clearingFirm = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<4>>, !.clearingAccount = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<8>>, !.displayIndicator = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<16>>, !.maxFloor = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<32>>, !.discretionAmount = one]) : one \in { <<held>> : held \in Sample(2) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<64>>, !.orderQty = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<128>>, !.preventMatch = one]) : one \in { <<held>> : held \in Sample(3) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = <<1>>, !.secondaryOrderId = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = <<8>>, !.attributedQuote = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = <<16>>, !.extExecInst = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<2>>, !.echoText = one]) : one \in { <<held>> : held \in Sample(64) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<4>>, !.stopPx = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<8>>, !.routingInst = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<16>>, !.routStrategy = one]) : one \in { <<held>> : held \in Sample(6) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<32>>, !.routeDeliveryMethod = one]) : one \in { <<held>> : held \in Sample(3) } }
        \cup { SettleOrderRejectedMessage([ZeroOrderRejectedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<64>>, !.exDestination = one]) : one \in { <<held>> : held \in Sample(1) } }

(***************************************************************************)
(* Order Modified Message                                                  *)
(***************************************************************************)

OrderModifiedMessage ==
    [ transactionTime         : Sample(8),
      clOrdId                 : Sample(20),
      orderId                 : Sample(8),
      reserved1               : Sample(1),
      numberOfReturnBitfields : 0 .. 255,
      returnBitfield1         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield2         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield3         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield4         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield5         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield6         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield7         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield8         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield9         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield10        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield11        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield12        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield13        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield14        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield15        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield16        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield17        : { << >> } \cup { <<held>> : held \in Sample(1) },
      side                    : { << >> } \cup { <<held>> : held \in Sample(1) },
      pegDifference           : { << >> } \cup { <<held>> : held \in Sample(8) },
      price                   : { << >> } \cup { <<held>> : held \in Sample(8) },
      execInst                : { << >> } \cup { <<held>> : held \in Sample(1) },
      ordType                 : { << >> } \cup { <<held>> : held \in Sample(1) },
      timeInForce             : { << >> } \cup { <<held>> : held \in Sample(1) },
      minQty                  : { << >> } \cup { <<held>> : held \in Sample(4) },
      maxRemovePct            : { << >> } \cup { <<held>> : held \in Sample(1) },
      symbol                  : { << >> } \cup { <<held>> : held \in Sample(8) },
      account                 : { << >> } \cup { <<held>> : held \in Sample(16) },
      clearingFirm            : { << >> } \cup { <<held>> : held \in Sample(4) },
      clearingAccount         : { << >> } \cup { <<held>> : held \in Sample(4) },
      displayIndicator        : { << >> } \cup { <<held>> : held \in Sample(1) },
      maxFloor                : { << >> } \cup { <<held>> : held \in Sample(4) },
      discretionAmount        : { << >> } \cup { <<held>> : held \in Sample(2) },
      orderQty                : { << >> } \cup { <<held>> : held \in Sample(4) },
      preventMatch            : { << >> } \cup { <<held>> : held \in Sample(3) },
      origClOrdId             : { << >> } \cup { <<held>> : held \in Sample(20) },
      leavesQty               : { << >> } \cup { <<held>> : held \in Sample(4) },
      lastShares              : { << >> } \cup { <<held>> : held \in Sample(4) },
      lastPx                  : { << >> } \cup { <<held>> : held \in Sample(8) },
      displayPrice            : { << >> } \cup { <<held>> : held \in Sample(8) },
      workingPrice            : { << >> } \cup { <<held>> : held \in Sample(8) },
      baseLiquidityIndicator  : { << >> } \cup { <<held>> : held \in Sample(1) },
      expireTime              : { << >> } \cup { <<held>> : held \in Sample(8) },
      secondaryOrderId        : { << >> } \cup { <<held>> : held \in Sample(8) },
      attributedQuote         : { << >> } \cup { <<held>> : held \in Sample(1) },
      extExecInst             : { << >> } \cup { <<held>> : held \in Sample(1) },
      echoText                : { << >> } \cup { <<held>> : held \in Sample(64) },
      stopPx                  : { << >> } \cup { <<held>> : held \in Sample(8) },
      routingInst             : { << >> } \cup { <<held>> : held \in Sample(4) },
      routStrategy            : { << >> } \cup { <<held>> : held \in Sample(6) },
      routeDeliveryMethod     : { << >> } \cup { <<held>> : held \in Sample(3) },
      exDestination           : { << >> } \cup { <<held>> : held \in Sample(1) } ]

EncodeOrderModifiedMessage(message) ==
    message.transactionTime
        \o message.clOrdId
        \o message.orderId
        \o message.reserved1
        \o EncodeUIntBE(message.numberOfReturnBitfields, 1)
        \o (IF message.returnBitfield1 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield1[1], 1))
        \o (IF message.returnBitfield2 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield2[1], 1))
        \o (IF message.returnBitfield3 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield3[1], 1))
        \o (IF message.returnBitfield4 = << >> THEN << >> ELSE message.returnBitfield4[1])
        \o (IF message.returnBitfield5 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield5[1], 1))
        \o (IF message.returnBitfield6 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield6[1], 1))
        \o (IF message.returnBitfield7 = << >> THEN << >> ELSE message.returnBitfield7[1])
        \o (IF message.returnBitfield8 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield8[1], 1))
        \o (IF message.returnBitfield9 = << >> THEN << >> ELSE message.returnBitfield9[1])
        \o (IF message.returnBitfield10 = << >> THEN << >> ELSE message.returnBitfield10[1])
        \o (IF message.returnBitfield11 = << >> THEN << >> ELSE message.returnBitfield11[1])
        \o (IF message.returnBitfield12 = << >> THEN << >> ELSE message.returnBitfield12[1])
        \o (IF message.returnBitfield13 = << >> THEN << >> ELSE message.returnBitfield13[1])
        \o (IF message.returnBitfield14 = << >> THEN << >> ELSE message.returnBitfield14[1])
        \o (IF message.returnBitfield15 = << >> THEN << >> ELSE message.returnBitfield15[1])
        \o (IF message.returnBitfield16 = << >> THEN << >> ELSE message.returnBitfield16[1])
        \o (IF message.returnBitfield17 = << >> THEN << >> ELSE message.returnBitfield17[1])
        \o (IF message.side = << >> THEN << >> ELSE message.side[1])
        \o (IF message.pegDifference = << >> THEN << >> ELSE message.pegDifference[1])
        \o (IF message.price = << >> THEN << >> ELSE message.price[1])
        \o (IF message.execInst = << >> THEN << >> ELSE message.execInst[1])
        \o (IF message.ordType = << >> THEN << >> ELSE message.ordType[1])
        \o (IF message.timeInForce = << >> THEN << >> ELSE message.timeInForce[1])
        \o (IF message.minQty = << >> THEN << >> ELSE message.minQty[1])
        \o (IF message.maxRemovePct = << >> THEN << >> ELSE message.maxRemovePct[1])
        \o (IF message.symbol = << >> THEN << >> ELSE message.symbol[1])
        \o (IF message.account = << >> THEN << >> ELSE message.account[1])
        \o (IF message.clearingFirm = << >> THEN << >> ELSE message.clearingFirm[1])
        \o (IF message.clearingAccount = << >> THEN << >> ELSE message.clearingAccount[1])
        \o (IF message.displayIndicator = << >> THEN << >> ELSE message.displayIndicator[1])
        \o (IF message.maxFloor = << >> THEN << >> ELSE message.maxFloor[1])
        \o (IF message.discretionAmount = << >> THEN << >> ELSE message.discretionAmount[1])
        \o (IF message.orderQty = << >> THEN << >> ELSE message.orderQty[1])
        \o (IF message.preventMatch = << >> THEN << >> ELSE message.preventMatch[1])
        \o (IF message.origClOrdId = << >> THEN << >> ELSE message.origClOrdId[1])
        \o (IF message.leavesQty = << >> THEN << >> ELSE message.leavesQty[1])
        \o (IF message.lastShares = << >> THEN << >> ELSE message.lastShares[1])
        \o (IF message.lastPx = << >> THEN << >> ELSE message.lastPx[1])
        \o (IF message.displayPrice = << >> THEN << >> ELSE message.displayPrice[1])
        \o (IF message.workingPrice = << >> THEN << >> ELSE message.workingPrice[1])
        \o (IF message.baseLiquidityIndicator = << >> THEN << >> ELSE message.baseLiquidityIndicator[1])
        \o (IF message.expireTime = << >> THEN << >> ELSE message.expireTime[1])
        \o (IF message.secondaryOrderId = << >> THEN << >> ELSE message.secondaryOrderId[1])
        \o (IF message.attributedQuote = << >> THEN << >> ELSE message.attributedQuote[1])
        \o (IF message.extExecInst = << >> THEN << >> ELSE message.extExecInst[1])
        \o (IF message.echoText = << >> THEN << >> ELSE message.echoText[1])
        \o (IF message.stopPx = << >> THEN << >> ELSE message.stopPx[1])
        \o (IF message.routingInst = << >> THEN << >> ELSE message.routingInst[1])
        \o (IF message.routStrategy = << >> THEN << >> ELSE message.routStrategy[1])
        \o (IF message.routeDeliveryMethod = << >> THEN << >> ELSE message.routeDeliveryMethod[1])
        \o (IF message.exDestination = << >> THEN << >> ELSE message.exDestination[1])

DecodeOrderModifiedMessage(bytes) ==
    LET transactionTime == ReadBytes(bytes, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(transactionTime.rest, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET orderId == ReadBytes(clOrdId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(orderId.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET numberOfReturnBitfields == ReadUIntBE(reserved1.rest, 1) IN IF ~numberOfReturnBitfields.ok THEN Fail ELSE
    LET returnBitfield1 == ReadWhen(numberOfReturnBitfields.value >= 1, ReadUIntLE(numberOfReturnBitfields.rest, 1), numberOfReturnBitfields.rest) IN IF ~returnBitfield1.ok THEN Fail ELSE
    LET returnBitfield2 == ReadWhen(numberOfReturnBitfields.value >= 2, ReadUIntLE(returnBitfield1.rest, 1), returnBitfield1.rest) IN IF ~returnBitfield2.ok THEN Fail ELSE
    LET returnBitfield3 == ReadWhen(numberOfReturnBitfields.value >= 3, ReadUIntLE(returnBitfield2.rest, 1), returnBitfield2.rest) IN IF ~returnBitfield3.ok THEN Fail ELSE
    LET returnBitfield4 == ReadWhen(numberOfReturnBitfields.value >= 4, ReadBytes(returnBitfield3.rest, 1), returnBitfield3.rest) IN IF ~returnBitfield4.ok THEN Fail ELSE
    LET returnBitfield5 == ReadWhen(numberOfReturnBitfields.value >= 5, ReadUIntLE(returnBitfield4.rest, 1), returnBitfield4.rest) IN IF ~returnBitfield5.ok THEN Fail ELSE
    LET returnBitfield6 == ReadWhen(numberOfReturnBitfields.value >= 6, ReadUIntLE(returnBitfield5.rest, 1), returnBitfield5.rest) IN IF ~returnBitfield6.ok THEN Fail ELSE
    LET returnBitfield7 == ReadWhen(numberOfReturnBitfields.value >= 7, ReadBytes(returnBitfield6.rest, 1), returnBitfield6.rest) IN IF ~returnBitfield7.ok THEN Fail ELSE
    LET returnBitfield8 == ReadWhen(numberOfReturnBitfields.value >= 8, ReadUIntLE(returnBitfield7.rest, 1), returnBitfield7.rest) IN IF ~returnBitfield8.ok THEN Fail ELSE
    LET returnBitfield9 == ReadWhen(numberOfReturnBitfields.value >= 9, ReadBytes(returnBitfield8.rest, 1), returnBitfield8.rest) IN IF ~returnBitfield9.ok THEN Fail ELSE
    LET returnBitfield10 == ReadWhen(numberOfReturnBitfields.value >= 10, ReadBytes(returnBitfield9.rest, 1), returnBitfield9.rest) IN IF ~returnBitfield10.ok THEN Fail ELSE
    LET returnBitfield11 == ReadWhen(numberOfReturnBitfields.value >= 11, ReadBytes(returnBitfield10.rest, 1), returnBitfield10.rest) IN IF ~returnBitfield11.ok THEN Fail ELSE
    LET returnBitfield12 == ReadWhen(numberOfReturnBitfields.value >= 12, ReadBytes(returnBitfield11.rest, 1), returnBitfield11.rest) IN IF ~returnBitfield12.ok THEN Fail ELSE
    LET returnBitfield13 == ReadWhen(numberOfReturnBitfields.value >= 13, ReadBytes(returnBitfield12.rest, 1), returnBitfield12.rest) IN IF ~returnBitfield13.ok THEN Fail ELSE
    LET returnBitfield14 == ReadWhen(numberOfReturnBitfields.value >= 14, ReadBytes(returnBitfield13.rest, 1), returnBitfield13.rest) IN IF ~returnBitfield14.ok THEN Fail ELSE
    LET returnBitfield15 == ReadWhen(numberOfReturnBitfields.value >= 15, ReadBytes(returnBitfield14.rest, 1), returnBitfield14.rest) IN IF ~returnBitfield15.ok THEN Fail ELSE
    LET returnBitfield16 == ReadWhen(numberOfReturnBitfields.value >= 16, ReadBytes(returnBitfield15.rest, 1), returnBitfield15.rest) IN IF ~returnBitfield16.ok THEN Fail ELSE
    LET returnBitfield17 == ReadWhen(numberOfReturnBitfields.value >= 17, ReadBytes(returnBitfield16.rest, 1), returnBitfield16.rest) IN IF ~returnBitfield17.ok THEN Fail ELSE
    LET side == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ returnBitfield1.value[1] % 2 > 0), ReadBytes(returnBitfield17.rest, 1), returnBitfield17.rest) IN IF ~side.ok THEN Fail ELSE
    LET pegDifference == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 2) % 2 > 0), ReadBytes(side.rest, 8), side.rest) IN IF ~pegDifference.ok THEN Fail ELSE
    LET price == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 4) % 2 > 0), ReadBytes(pegDifference.rest, 8), pegDifference.rest) IN IF ~price.ok THEN Fail ELSE
    LET execInst == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 8) % 2 > 0), ReadBytes(price.rest, 1), price.rest) IN IF ~execInst.ok THEN Fail ELSE
    LET ordType == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 16) % 2 > 0), ReadBytes(execInst.rest, 1), execInst.rest) IN IF ~ordType.ok THEN Fail ELSE
    LET timeInForce == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 32) % 2 > 0), ReadBytes(ordType.rest, 1), ordType.rest) IN IF ~timeInForce.ok THEN Fail ELSE
    LET minQty == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 64) % 2 > 0), ReadBytes(timeInForce.rest, 4), timeInForce.rest) IN IF ~minQty.ok THEN Fail ELSE
    LET maxRemovePct == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 128) % 2 > 0), ReadBytes(minQty.rest, 1), minQty.rest) IN IF ~maxRemovePct.ok THEN Fail ELSE
    LET symbol == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ returnBitfield2.value[1] % 2 > 0), ReadBytes(maxRemovePct.rest, 8), maxRemovePct.rest) IN IF ~symbol.ok THEN Fail ELSE
    LET account == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ returnBitfield3.value[1] % 2 > 0), ReadBytes(symbol.rest, 16), symbol.rest) IN IF ~account.ok THEN Fail ELSE
    LET clearingFirm == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 2) % 2 > 0), ReadBytes(account.rest, 4), account.rest) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET clearingAccount == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 4) % 2 > 0), ReadBytes(clearingFirm.rest, 4), clearingFirm.rest) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET displayIndicator == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 8) % 2 > 0), ReadBytes(clearingAccount.rest, 1), clearingAccount.rest) IN IF ~displayIndicator.ok THEN Fail ELSE
    LET maxFloor == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 16) % 2 > 0), ReadBytes(displayIndicator.rest, 4), displayIndicator.rest) IN IF ~maxFloor.ok THEN Fail ELSE
    LET discretionAmount == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 32) % 2 > 0), ReadBytes(maxFloor.rest, 2), maxFloor.rest) IN IF ~discretionAmount.ok THEN Fail ELSE
    LET orderQty == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 64) % 2 > 0), ReadBytes(discretionAmount.rest, 4), discretionAmount.rest) IN IF ~orderQty.ok THEN Fail ELSE
    LET preventMatch == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 128) % 2 > 0), ReadBytes(orderQty.rest, 3), orderQty.rest) IN IF ~preventMatch.ok THEN Fail ELSE
    LET origClOrdId == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ returnBitfield5.value[1] % 2 > 0), ReadBytes(preventMatch.rest, 20), preventMatch.rest) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET leavesQty == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 2) % 2 > 0), ReadBytes(origClOrdId.rest, 4), origClOrdId.rest) IN IF ~leavesQty.ok THEN Fail ELSE
    LET lastShares == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 4) % 2 > 0), ReadBytes(leavesQty.rest, 4), leavesQty.rest) IN IF ~lastShares.ok THEN Fail ELSE
    LET lastPx == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 8) % 2 > 0), ReadBytes(lastShares.rest, 8), lastShares.rest) IN IF ~lastPx.ok THEN Fail ELSE
    LET displayPrice == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 16) % 2 > 0), ReadBytes(lastPx.rest, 8), lastPx.rest) IN IF ~displayPrice.ok THEN Fail ELSE
    LET workingPrice == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 32) % 2 > 0), ReadBytes(displayPrice.rest, 8), displayPrice.rest) IN IF ~workingPrice.ok THEN Fail ELSE
    LET baseLiquidityIndicator == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 64) % 2 > 0), ReadBytes(workingPrice.rest, 1), workingPrice.rest) IN IF ~baseLiquidityIndicator.ok THEN Fail ELSE
    LET expireTime == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 128) % 2 > 0), ReadBytes(baseLiquidityIndicator.rest, 8), baseLiquidityIndicator.rest) IN IF ~expireTime.ok THEN Fail ELSE
    LET secondaryOrderId == ReadWhen(numberOfReturnBitfields.value >= 6 /\ (returnBitfield6.value # << >> /\ returnBitfield6.value[1] % 2 > 0), ReadBytes(expireTime.rest, 8), expireTime.rest) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET attributedQuote == ReadWhen(numberOfReturnBitfields.value >= 6 /\ (returnBitfield6.value # << >> /\ (returnBitfield6.value[1] \div 8) % 2 > 0), ReadBytes(secondaryOrderId.rest, 1), secondaryOrderId.rest) IN IF ~attributedQuote.ok THEN Fail ELSE
    LET extExecInst == ReadWhen(numberOfReturnBitfields.value >= 6 /\ (returnBitfield6.value # << >> /\ (returnBitfield6.value[1] \div 16) % 2 > 0), ReadBytes(attributedQuote.rest, 1), attributedQuote.rest) IN IF ~extExecInst.ok THEN Fail ELSE
    LET echoText == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 2) % 2 > 0), ReadBytes(extExecInst.rest, 64), extExecInst.rest) IN IF ~echoText.ok THEN Fail ELSE
    LET stopPx == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 4) % 2 > 0), ReadBytes(echoText.rest, 8), echoText.rest) IN IF ~stopPx.ok THEN Fail ELSE
    LET routingInst == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 8) % 2 > 0), ReadBytes(stopPx.rest, 4), stopPx.rest) IN IF ~routingInst.ok THEN Fail ELSE
    LET routStrategy == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 16) % 2 > 0), ReadBytes(routingInst.rest, 6), routingInst.rest) IN IF ~routStrategy.ok THEN Fail ELSE
    LET routeDeliveryMethod == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 32) % 2 > 0), ReadBytes(routStrategy.rest, 3), routStrategy.rest) IN IF ~routeDeliveryMethod.ok THEN Fail ELSE
    LET exDestination == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 64) % 2 > 0), ReadBytes(routeDeliveryMethod.rest, 1), routeDeliveryMethod.rest) IN IF ~exDestination.ok THEN Fail ELSE
    Ok([ transactionTime         |-> transactionTime.value,
         clOrdId                 |-> clOrdId.value,
         orderId                 |-> orderId.value,
         reserved1               |-> reserved1.value,
         numberOfReturnBitfields |-> numberOfReturnBitfields.value,
         returnBitfield1         |-> returnBitfield1.value,
         returnBitfield2         |-> returnBitfield2.value,
         returnBitfield3         |-> returnBitfield3.value,
         returnBitfield4         |-> returnBitfield4.value,
         returnBitfield5         |-> returnBitfield5.value,
         returnBitfield6         |-> returnBitfield6.value,
         returnBitfield7         |-> returnBitfield7.value,
         returnBitfield8         |-> returnBitfield8.value,
         returnBitfield9         |-> returnBitfield9.value,
         returnBitfield10        |-> returnBitfield10.value,
         returnBitfield11        |-> returnBitfield11.value,
         returnBitfield12        |-> returnBitfield12.value,
         returnBitfield13        |-> returnBitfield13.value,
         returnBitfield14        |-> returnBitfield14.value,
         returnBitfield15        |-> returnBitfield15.value,
         returnBitfield16        |-> returnBitfield16.value,
         returnBitfield17        |-> returnBitfield17.value,
         side                    |-> side.value,
         pegDifference           |-> pegDifference.value,
         price                   |-> price.value,
         execInst                |-> execInst.value,
         ordType                 |-> ordType.value,
         timeInForce             |-> timeInForce.value,
         minQty                  |-> minQty.value,
         maxRemovePct            |-> maxRemovePct.value,
         symbol                  |-> symbol.value,
         account                 |-> account.value,
         clearingFirm            |-> clearingFirm.value,
         clearingAccount         |-> clearingAccount.value,
         displayIndicator        |-> displayIndicator.value,
         maxFloor                |-> maxFloor.value,
         discretionAmount        |-> discretionAmount.value,
         orderQty                |-> orderQty.value,
         preventMatch            |-> preventMatch.value,
         origClOrdId             |-> origClOrdId.value,
         leavesQty               |-> leavesQty.value,
         lastShares              |-> lastShares.value,
         lastPx                  |-> lastPx.value,
         displayPrice            |-> displayPrice.value,
         workingPrice            |-> workingPrice.value,
         baseLiquidityIndicator  |-> baseLiquidityIndicator.value,
         expireTime              |-> expireTime.value,
         secondaryOrderId        |-> secondaryOrderId.value,
         attributedQuote         |-> attributedQuote.value,
         extExecInst             |-> extExecInst.value,
         echoText                |-> echoText.value,
         stopPx                  |-> stopPx.value,
         routingInst             |-> routingInst.value,
         routStrategy            |-> routStrategy.value,
         routeDeliveryMethod     |-> routeDeliveryMethod.value,
         exDestination           |-> exDestination.value ], exDestination.rest)

(* Order Modified Message with each field marked present by fields before it there exactly where they say *)
SettleOrderModifiedMessage(message) ==
    LET settled1 == [message EXCEPT !.returnBitfield1 = IF message.numberOfReturnBitfields >= 1 THEN (IF message.returnBitfield1 = << >> THEN <<0>> ELSE message.returnBitfield1) ELSE << >>]
        settled2 == [settled1 EXCEPT !.returnBitfield2 = IF settled1.numberOfReturnBitfields >= 2 THEN (IF settled1.returnBitfield2 = << >> THEN <<0>> ELSE settled1.returnBitfield2) ELSE << >>]
        settled3 == [settled2 EXCEPT !.returnBitfield3 = IF settled2.numberOfReturnBitfields >= 3 THEN (IF settled2.returnBitfield3 = << >> THEN <<0>> ELSE settled2.returnBitfield3) ELSE << >>]
        settled4 == [settled3 EXCEPT !.returnBitfield4 = IF settled3.numberOfReturnBitfields >= 4 THEN (IF settled3.returnBitfield4 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled3.returnBitfield4) ELSE << >>]
        settled5 == [settled4 EXCEPT !.returnBitfield5 = IF settled4.numberOfReturnBitfields >= 5 THEN (IF settled4.returnBitfield5 = << >> THEN <<0>> ELSE settled4.returnBitfield5) ELSE << >>]
        settled6 == [settled5 EXCEPT !.returnBitfield6 = IF settled5.numberOfReturnBitfields >= 6 THEN (IF settled5.returnBitfield6 = << >> THEN <<0>> ELSE settled5.returnBitfield6) ELSE << >>]
        settled7 == [settled6 EXCEPT !.returnBitfield7 = IF settled6.numberOfReturnBitfields >= 7 THEN (IF settled6.returnBitfield7 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled6.returnBitfield7) ELSE << >>]
        settled8 == [settled7 EXCEPT !.returnBitfield8 = IF settled7.numberOfReturnBitfields >= 8 THEN (IF settled7.returnBitfield8 = << >> THEN <<0>> ELSE settled7.returnBitfield8) ELSE << >>]
        settled9 == [settled8 EXCEPT !.returnBitfield9 = IF settled8.numberOfReturnBitfields >= 9 THEN (IF settled8.returnBitfield9 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled8.returnBitfield9) ELSE << >>]
        settled10 == [settled9 EXCEPT !.returnBitfield10 = IF settled9.numberOfReturnBitfields >= 10 THEN (IF settled9.returnBitfield10 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled9.returnBitfield10) ELSE << >>]
        settled11 == [settled10 EXCEPT !.returnBitfield11 = IF settled10.numberOfReturnBitfields >= 11 THEN (IF settled10.returnBitfield11 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled10.returnBitfield11) ELSE << >>]
        settled12 == [settled11 EXCEPT !.returnBitfield12 = IF settled11.numberOfReturnBitfields >= 12 THEN (IF settled11.returnBitfield12 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled11.returnBitfield12) ELSE << >>]
        settled13 == [settled12 EXCEPT !.returnBitfield13 = IF settled12.numberOfReturnBitfields >= 13 THEN (IF settled12.returnBitfield13 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled12.returnBitfield13) ELSE << >>]
        settled14 == [settled13 EXCEPT !.returnBitfield14 = IF settled13.numberOfReturnBitfields >= 14 THEN (IF settled13.returnBitfield14 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled13.returnBitfield14) ELSE << >>]
        settled15 == [settled14 EXCEPT !.returnBitfield15 = IF settled14.numberOfReturnBitfields >= 15 THEN (IF settled14.returnBitfield15 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled14.returnBitfield15) ELSE << >>]
        settled16 == [settled15 EXCEPT !.returnBitfield16 = IF settled15.numberOfReturnBitfields >= 16 THEN (IF settled15.returnBitfield16 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled15.returnBitfield16) ELSE << >>]
        settled17 == [settled16 EXCEPT !.returnBitfield17 = IF settled16.numberOfReturnBitfields >= 17 THEN (IF settled16.returnBitfield17 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled16.returnBitfield17) ELSE << >>]
        settled18 == [settled17 EXCEPT !.side = IF settled17.numberOfReturnBitfields >= 1 /\ (settled17.returnBitfield1 # << >> /\ settled17.returnBitfield1[1] % 2 > 0) THEN (IF settled17.side = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled17.side) ELSE << >>]
        settled19 == [settled18 EXCEPT !.pegDifference = IF settled18.numberOfReturnBitfields >= 1 /\ (settled18.returnBitfield1 # << >> /\ (settled18.returnBitfield1[1] \div 2) % 2 > 0) THEN (IF settled18.pegDifference = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled18.pegDifference) ELSE << >>]
        settled20 == [settled19 EXCEPT !.price = IF settled19.numberOfReturnBitfields >= 1 /\ (settled19.returnBitfield1 # << >> /\ (settled19.returnBitfield1[1] \div 4) % 2 > 0) THEN (IF settled19.price = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled19.price) ELSE << >>]
        settled21 == [settled20 EXCEPT !.execInst = IF settled20.numberOfReturnBitfields >= 1 /\ (settled20.returnBitfield1 # << >> /\ (settled20.returnBitfield1[1] \div 8) % 2 > 0) THEN (IF settled20.execInst = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled20.execInst) ELSE << >>]
        settled22 == [settled21 EXCEPT !.ordType = IF settled21.numberOfReturnBitfields >= 1 /\ (settled21.returnBitfield1 # << >> /\ (settled21.returnBitfield1[1] \div 16) % 2 > 0) THEN (IF settled21.ordType = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled21.ordType) ELSE << >>]
        settled23 == [settled22 EXCEPT !.timeInForce = IF settled22.numberOfReturnBitfields >= 1 /\ (settled22.returnBitfield1 # << >> /\ (settled22.returnBitfield1[1] \div 32) % 2 > 0) THEN (IF settled22.timeInForce = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled22.timeInForce) ELSE << >>]
        settled24 == [settled23 EXCEPT !.minQty = IF settled23.numberOfReturnBitfields >= 1 /\ (settled23.returnBitfield1 # << >> /\ (settled23.returnBitfield1[1] \div 64) % 2 > 0) THEN (IF settled23.minQty = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled23.minQty) ELSE << >>]
        settled25 == [settled24 EXCEPT !.maxRemovePct = IF settled24.numberOfReturnBitfields >= 1 /\ (settled24.returnBitfield1 # << >> /\ (settled24.returnBitfield1[1] \div 128) % 2 > 0) THEN (IF settled24.maxRemovePct = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled24.maxRemovePct) ELSE << >>]
        settled26 == [settled25 EXCEPT !.symbol = IF settled25.numberOfReturnBitfields >= 2 /\ (settled25.returnBitfield2 # << >> /\ settled25.returnBitfield2[1] % 2 > 0) THEN (IF settled25.symbol = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled25.symbol) ELSE << >>]
        settled27 == [settled26 EXCEPT !.account = IF settled26.numberOfReturnBitfields >= 3 /\ (settled26.returnBitfield3 # << >> /\ settled26.returnBitfield3[1] % 2 > 0) THEN (IF settled26.account = << >> THEN <<[i \in 1 .. 16 |-> 0]>> ELSE settled26.account) ELSE << >>]
        settled28 == [settled27 EXCEPT !.clearingFirm = IF settled27.numberOfReturnBitfields >= 3 /\ (settled27.returnBitfield3 # << >> /\ (settled27.returnBitfield3[1] \div 2) % 2 > 0) THEN (IF settled27.clearingFirm = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled27.clearingFirm) ELSE << >>]
        settled29 == [settled28 EXCEPT !.clearingAccount = IF settled28.numberOfReturnBitfields >= 3 /\ (settled28.returnBitfield3 # << >> /\ (settled28.returnBitfield3[1] \div 4) % 2 > 0) THEN (IF settled28.clearingAccount = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled28.clearingAccount) ELSE << >>]
        settled30 == [settled29 EXCEPT !.displayIndicator = IF settled29.numberOfReturnBitfields >= 3 /\ (settled29.returnBitfield3 # << >> /\ (settled29.returnBitfield3[1] \div 8) % 2 > 0) THEN (IF settled29.displayIndicator = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled29.displayIndicator) ELSE << >>]
        settled31 == [settled30 EXCEPT !.maxFloor = IF settled30.numberOfReturnBitfields >= 3 /\ (settled30.returnBitfield3 # << >> /\ (settled30.returnBitfield3[1] \div 16) % 2 > 0) THEN (IF settled30.maxFloor = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled30.maxFloor) ELSE << >>]
        settled32 == [settled31 EXCEPT !.discretionAmount = IF settled31.numberOfReturnBitfields >= 3 /\ (settled31.returnBitfield3 # << >> /\ (settled31.returnBitfield3[1] \div 32) % 2 > 0) THEN (IF settled31.discretionAmount = << >> THEN <<[i \in 1 .. 2 |-> 0]>> ELSE settled31.discretionAmount) ELSE << >>]
        settled33 == [settled32 EXCEPT !.orderQty = IF settled32.numberOfReturnBitfields >= 3 /\ (settled32.returnBitfield3 # << >> /\ (settled32.returnBitfield3[1] \div 64) % 2 > 0) THEN (IF settled32.orderQty = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled32.orderQty) ELSE << >>]
        settled34 == [settled33 EXCEPT !.preventMatch = IF settled33.numberOfReturnBitfields >= 3 /\ (settled33.returnBitfield3 # << >> /\ (settled33.returnBitfield3[1] \div 128) % 2 > 0) THEN (IF settled33.preventMatch = << >> THEN <<[i \in 1 .. 3 |-> 0]>> ELSE settled33.preventMatch) ELSE << >>]
        settled35 == [settled34 EXCEPT !.origClOrdId = IF settled34.numberOfReturnBitfields >= 5 /\ (settled34.returnBitfield5 # << >> /\ settled34.returnBitfield5[1] % 2 > 0) THEN (IF settled34.origClOrdId = << >> THEN <<[i \in 1 .. 20 |-> 0]>> ELSE settled34.origClOrdId) ELSE << >>]
        settled36 == [settled35 EXCEPT !.leavesQty = IF settled35.numberOfReturnBitfields >= 5 /\ (settled35.returnBitfield5 # << >> /\ (settled35.returnBitfield5[1] \div 2) % 2 > 0) THEN (IF settled35.leavesQty = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled35.leavesQty) ELSE << >>]
        settled37 == [settled36 EXCEPT !.lastShares = IF settled36.numberOfReturnBitfields >= 5 /\ (settled36.returnBitfield5 # << >> /\ (settled36.returnBitfield5[1] \div 4) % 2 > 0) THEN (IF settled36.lastShares = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled36.lastShares) ELSE << >>]
        settled38 == [settled37 EXCEPT !.lastPx = IF settled37.numberOfReturnBitfields >= 5 /\ (settled37.returnBitfield5 # << >> /\ (settled37.returnBitfield5[1] \div 8) % 2 > 0) THEN (IF settled37.lastPx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled37.lastPx) ELSE << >>]
        settled39 == [settled38 EXCEPT !.displayPrice = IF settled38.numberOfReturnBitfields >= 5 /\ (settled38.returnBitfield5 # << >> /\ (settled38.returnBitfield5[1] \div 16) % 2 > 0) THEN (IF settled38.displayPrice = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled38.displayPrice) ELSE << >>]
        settled40 == [settled39 EXCEPT !.workingPrice = IF settled39.numberOfReturnBitfields >= 5 /\ (settled39.returnBitfield5 # << >> /\ (settled39.returnBitfield5[1] \div 32) % 2 > 0) THEN (IF settled39.workingPrice = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled39.workingPrice) ELSE << >>]
        settled41 == [settled40 EXCEPT !.baseLiquidityIndicator = IF settled40.numberOfReturnBitfields >= 5 /\ (settled40.returnBitfield5 # << >> /\ (settled40.returnBitfield5[1] \div 64) % 2 > 0) THEN (IF settled40.baseLiquidityIndicator = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled40.baseLiquidityIndicator) ELSE << >>]
        settled42 == [settled41 EXCEPT !.expireTime = IF settled41.numberOfReturnBitfields >= 5 /\ (settled41.returnBitfield5 # << >> /\ (settled41.returnBitfield5[1] \div 128) % 2 > 0) THEN (IF settled41.expireTime = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled41.expireTime) ELSE << >>]
        settled43 == [settled42 EXCEPT !.secondaryOrderId = IF settled42.numberOfReturnBitfields >= 6 /\ (settled42.returnBitfield6 # << >> /\ settled42.returnBitfield6[1] % 2 > 0) THEN (IF settled42.secondaryOrderId = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled42.secondaryOrderId) ELSE << >>]
        settled44 == [settled43 EXCEPT !.attributedQuote = IF settled43.numberOfReturnBitfields >= 6 /\ (settled43.returnBitfield6 # << >> /\ (settled43.returnBitfield6[1] \div 8) % 2 > 0) THEN (IF settled43.attributedQuote = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled43.attributedQuote) ELSE << >>]
        settled45 == [settled44 EXCEPT !.extExecInst = IF settled44.numberOfReturnBitfields >= 6 /\ (settled44.returnBitfield6 # << >> /\ (settled44.returnBitfield6[1] \div 16) % 2 > 0) THEN (IF settled44.extExecInst = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled44.extExecInst) ELSE << >>]
        settled46 == [settled45 EXCEPT !.echoText = IF settled45.numberOfReturnBitfields >= 8 /\ (settled45.returnBitfield8 # << >> /\ (settled45.returnBitfield8[1] \div 2) % 2 > 0) THEN (IF settled45.echoText = << >> THEN <<[i \in 1 .. 64 |-> 0]>> ELSE settled45.echoText) ELSE << >>]
        settled47 == [settled46 EXCEPT !.stopPx = IF settled46.numberOfReturnBitfields >= 8 /\ (settled46.returnBitfield8 # << >> /\ (settled46.returnBitfield8[1] \div 4) % 2 > 0) THEN (IF settled46.stopPx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled46.stopPx) ELSE << >>]
        settled48 == [settled47 EXCEPT !.routingInst = IF settled47.numberOfReturnBitfields >= 8 /\ (settled47.returnBitfield8 # << >> /\ (settled47.returnBitfield8[1] \div 8) % 2 > 0) THEN (IF settled47.routingInst = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled47.routingInst) ELSE << >>]
        settled49 == [settled48 EXCEPT !.routStrategy = IF settled48.numberOfReturnBitfields >= 8 /\ (settled48.returnBitfield8 # << >> /\ (settled48.returnBitfield8[1] \div 16) % 2 > 0) THEN (IF settled48.routStrategy = << >> THEN <<[i \in 1 .. 6 |-> 0]>> ELSE settled48.routStrategy) ELSE << >>]
        settled50 == [settled49 EXCEPT !.routeDeliveryMethod = IF settled49.numberOfReturnBitfields >= 8 /\ (settled49.returnBitfield8 # << >> /\ (settled49.returnBitfield8[1] \div 32) % 2 > 0) THEN (IF settled49.routeDeliveryMethod = << >> THEN <<[i \in 1 .. 3 |-> 0]>> ELSE settled49.routeDeliveryMethod) ELSE << >>]
        settled51 == [settled50 EXCEPT !.exDestination = IF settled50.numberOfReturnBitfields >= 8 /\ (settled50.returnBitfield8 # << >> /\ (settled50.returnBitfield8[1] \div 64) % 2 > 0) THEN (IF settled50.exDestination = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled50.exDestination) ELSE << >>]
    IN  settled51

ZeroOrderModifiedMessage ==
    SettleOrderModifiedMessage([ transactionTime         |-> [i \in 1 .. 8 |-> 0],
                                 clOrdId                 |-> [i \in 1 .. 20 |-> 0],
                                 orderId                 |-> [i \in 1 .. 8 |-> 0],
                                 reserved1               |-> [i \in 1 .. 1 |-> 0],
                                 numberOfReturnBitfields |-> 0,
                                 returnBitfield1         |-> << >>,
                                 returnBitfield2         |-> << >>,
                                 returnBitfield3         |-> << >>,
                                 returnBitfield4         |-> << >>,
                                 returnBitfield5         |-> << >>,
                                 returnBitfield6         |-> << >>,
                                 returnBitfield7         |-> << >>,
                                 returnBitfield8         |-> << >>,
                                 returnBitfield9         |-> << >>,
                                 returnBitfield10        |-> << >>,
                                 returnBitfield11        |-> << >>,
                                 returnBitfield12        |-> << >>,
                                 returnBitfield13        |-> << >>,
                                 returnBitfield14        |-> << >>,
                                 returnBitfield15        |-> << >>,
                                 returnBitfield16        |-> << >>,
                                 returnBitfield17        |-> << >>,
                                 side                    |-> << >>,
                                 pegDifference           |-> << >>,
                                 price                   |-> << >>,
                                 execInst                |-> << >>,
                                 ordType                 |-> << >>,
                                 timeInForce             |-> << >>,
                                 minQty                  |-> << >>,
                                 maxRemovePct            |-> << >>,
                                 symbol                  |-> << >>,
                                 account                 |-> << >>,
                                 clearingFirm            |-> << >>,
                                 clearingAccount         |-> << >>,
                                 displayIndicator        |-> << >>,
                                 maxFloor                |-> << >>,
                                 discretionAmount        |-> << >>,
                                 orderQty                |-> << >>,
                                 preventMatch            |-> << >>,
                                 origClOrdId             |-> << >>,
                                 leavesQty               |-> << >>,
                                 lastShares              |-> << >>,
                                 lastPx                  |-> << >>,
                                 displayPrice            |-> << >>,
                                 workingPrice            |-> << >>,
                                 baseLiquidityIndicator  |-> << >>,
                                 expireTime              |-> << >>,
                                 secondaryOrderId        |-> << >>,
                                 attributedQuote         |-> << >>,
                                 extExecInst             |-> << >>,
                                 echoText                |-> << >>,
                                 stopPx                  |-> << >>,
                                 routingInst             |-> << >>,
                                 routStrategy            |-> << >>,
                                 routeDeliveryMethod     |-> << >>,
                                 exDestination           |-> << >> ])

(* Order Modified Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderModifiedMessage ==
    { ZeroOrderModifiedMessage }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.transactionTime = one]) : one \in Sample(8) }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.clOrdId = one]) : one \in Sample(20) }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.orderId = one]) : one \in Sample(8) }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.reserved1 = one]) : one \in Sample(1) }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = one]) : one \in {0, 1, 255} }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 4, !.returnBitfield4 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 7, !.returnBitfield7 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 9, !.returnBitfield9 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 10, !.returnBitfield10 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 11, !.returnBitfield11 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 12, !.returnBitfield12 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 13, !.returnBitfield13 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 14, !.returnBitfield14 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield15 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 16, !.returnBitfield16 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 17, !.returnBitfield17 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<1>>, !.side = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<2>>, !.pegDifference = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<4>>, !.price = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<8>>, !.execInst = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<16>>, !.ordType = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<32>>, !.timeInForce = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<64>>, !.minQty = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<128>>, !.maxRemovePct = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<1>>, !.symbol = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<1>>, !.account = one]) : one \in { <<held>> : held \in Sample(16) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<2>>, !.clearingFirm = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<4>>, !.clearingAccount = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<8>>, !.displayIndicator = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<16>>, !.maxFloor = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<32>>, !.discretionAmount = one]) : one \in { <<held>> : held \in Sample(2) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<64>>, !.orderQty = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<128>>, !.preventMatch = one]) : one \in { <<held>> : held \in Sample(3) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<1>>, !.origClOrdId = one]) : one \in { <<held>> : held \in Sample(20) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<2>>, !.leavesQty = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<4>>, !.lastShares = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<8>>, !.lastPx = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<16>>, !.displayPrice = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<32>>, !.workingPrice = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<64>>, !.baseLiquidityIndicator = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<128>>, !.expireTime = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = <<1>>, !.secondaryOrderId = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = <<8>>, !.attributedQuote = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = <<16>>, !.extExecInst = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<2>>, !.echoText = one]) : one \in { <<held>> : held \in Sample(64) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<4>>, !.stopPx = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<8>>, !.routingInst = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<16>>, !.routStrategy = one]) : one \in { <<held>> : held \in Sample(6) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<32>>, !.routeDeliveryMethod = one]) : one \in { <<held>> : held \in Sample(3) } }
        \cup { SettleOrderModifiedMessage([ZeroOrderModifiedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<64>>, !.exDestination = one]) : one \in { <<held>> : held \in Sample(1) } }

(***************************************************************************)
(* Order Restated Message                                                  *)
(***************************************************************************)

OrderRestatedMessage ==
    [ transactionTime         : Sample(8),
      clOrdId                 : Sample(20),
      orderId                 : Sample(8),
      restatementReason       : Sample(1),
      reserved1               : Sample(1),
      numberOfReturnBitfields : 0 .. 255,
      returnBitfield1         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield2         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield3         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield4         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield5         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield6         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield7         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield8         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield9         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield10        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield11        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield12        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield13        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield14        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield15        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield16        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield17        : { << >> } \cup { <<held>> : held \in Sample(1) },
      side                    : { << >> } \cup { <<held>> : held \in Sample(1) },
      pegDifference           : { << >> } \cup { <<held>> : held \in Sample(8) },
      price                   : { << >> } \cup { <<held>> : held \in Sample(8) },
      execInst                : { << >> } \cup { <<held>> : held \in Sample(1) },
      ordType                 : { << >> } \cup { <<held>> : held \in Sample(1) },
      timeInForce             : { << >> } \cup { <<held>> : held \in Sample(1) },
      minQty                  : { << >> } \cup { <<held>> : held \in Sample(4) },
      maxRemovePct            : { << >> } \cup { <<held>> : held \in Sample(1) },
      symbol                  : { << >> } \cup { <<held>> : held \in Sample(8) },
      symbolSfx               : { << >> } \cup { <<held>> : held \in Sample(8) },
      capacity                : { << >> } \cup { <<held>> : held \in Sample(1) },
      account                 : { << >> } \cup { <<held>> : held \in Sample(16) },
      clearingFirm            : { << >> } \cup { <<held>> : held \in Sample(4) },
      clearingAccount         : { << >> } \cup { <<held>> : held \in Sample(4) },
      displayIndicator        : { << >> } \cup { <<held>> : held \in Sample(1) },
      maxFloor                : { << >> } \cup { <<held>> : held \in Sample(4) },
      discretionAmount        : { << >> } \cup { <<held>> : held \in Sample(2) },
      orderQty                : { << >> } \cup { <<held>> : held \in Sample(4) },
      preventMatch            : { << >> } \cup { <<held>> : held \in Sample(3) },
      origClOrdId             : { << >> } \cup { <<held>> : held \in Sample(20) },
      leavesQty               : { << >> } \cup { <<held>> : held \in Sample(4) },
      lastShares              : { << >> } \cup { <<held>> : held \in Sample(4) },
      lastPx                  : { << >> } \cup { <<held>> : held \in Sample(8) },
      displayPrice            : { << >> } \cup { <<held>> : held \in Sample(8) },
      workingPrice            : { << >> } \cup { <<held>> : held \in Sample(8) },
      baseLiquidityIndicator  : { << >> } \cup { <<held>> : held \in Sample(1) },
      expireTime              : { << >> } \cup { <<held>> : held \in Sample(8) },
      secondaryOrderId        : { << >> } \cup { <<held>> : held \in Sample(8) },
      attributedQuote         : { << >> } \cup { <<held>> : held \in Sample(1) },
      extExecInst             : { << >> } \cup { <<held>> : held \in Sample(1) },
      echoText                : { << >> } \cup { <<held>> : held \in Sample(64) },
      stopPx                  : { << >> } \cup { <<held>> : held \in Sample(8) },
      routingInst             : { << >> } \cup { <<held>> : held \in Sample(4) },
      routStrategy            : { << >> } \cup { <<held>> : held \in Sample(6) },
      routeDeliveryMethod     : { << >> } \cup { <<held>> : held \in Sample(3) },
      exDestination           : { << >> } \cup { <<held>> : held \in Sample(1) } ]

EncodeOrderRestatedMessage(message) ==
    message.transactionTime
        \o message.clOrdId
        \o message.orderId
        \o message.restatementReason
        \o message.reserved1
        \o EncodeUIntBE(message.numberOfReturnBitfields, 1)
        \o (IF message.returnBitfield1 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield1[1], 1))
        \o (IF message.returnBitfield2 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield2[1], 1))
        \o (IF message.returnBitfield3 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield3[1], 1))
        \o (IF message.returnBitfield4 = << >> THEN << >> ELSE message.returnBitfield4[1])
        \o (IF message.returnBitfield5 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield5[1], 1))
        \o (IF message.returnBitfield6 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield6[1], 1))
        \o (IF message.returnBitfield7 = << >> THEN << >> ELSE message.returnBitfield7[1])
        \o (IF message.returnBitfield8 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield8[1], 1))
        \o (IF message.returnBitfield9 = << >> THEN << >> ELSE message.returnBitfield9[1])
        \o (IF message.returnBitfield10 = << >> THEN << >> ELSE message.returnBitfield10[1])
        \o (IF message.returnBitfield11 = << >> THEN << >> ELSE message.returnBitfield11[1])
        \o (IF message.returnBitfield12 = << >> THEN << >> ELSE message.returnBitfield12[1])
        \o (IF message.returnBitfield13 = << >> THEN << >> ELSE message.returnBitfield13[1])
        \o (IF message.returnBitfield14 = << >> THEN << >> ELSE message.returnBitfield14[1])
        \o (IF message.returnBitfield15 = << >> THEN << >> ELSE message.returnBitfield15[1])
        \o (IF message.returnBitfield16 = << >> THEN << >> ELSE message.returnBitfield16[1])
        \o (IF message.returnBitfield17 = << >> THEN << >> ELSE message.returnBitfield17[1])
        \o (IF message.side = << >> THEN << >> ELSE message.side[1])
        \o (IF message.pegDifference = << >> THEN << >> ELSE message.pegDifference[1])
        \o (IF message.price = << >> THEN << >> ELSE message.price[1])
        \o (IF message.execInst = << >> THEN << >> ELSE message.execInst[1])
        \o (IF message.ordType = << >> THEN << >> ELSE message.ordType[1])
        \o (IF message.timeInForce = << >> THEN << >> ELSE message.timeInForce[1])
        \o (IF message.minQty = << >> THEN << >> ELSE message.minQty[1])
        \o (IF message.maxRemovePct = << >> THEN << >> ELSE message.maxRemovePct[1])
        \o (IF message.symbol = << >> THEN << >> ELSE message.symbol[1])
        \o (IF message.symbolSfx = << >> THEN << >> ELSE message.symbolSfx[1])
        \o (IF message.capacity = << >> THEN << >> ELSE message.capacity[1])
        \o (IF message.account = << >> THEN << >> ELSE message.account[1])
        \o (IF message.clearingFirm = << >> THEN << >> ELSE message.clearingFirm[1])
        \o (IF message.clearingAccount = << >> THEN << >> ELSE message.clearingAccount[1])
        \o (IF message.displayIndicator = << >> THEN << >> ELSE message.displayIndicator[1])
        \o (IF message.maxFloor = << >> THEN << >> ELSE message.maxFloor[1])
        \o (IF message.discretionAmount = << >> THEN << >> ELSE message.discretionAmount[1])
        \o (IF message.orderQty = << >> THEN << >> ELSE message.orderQty[1])
        \o (IF message.preventMatch = << >> THEN << >> ELSE message.preventMatch[1])
        \o (IF message.origClOrdId = << >> THEN << >> ELSE message.origClOrdId[1])
        \o (IF message.leavesQty = << >> THEN << >> ELSE message.leavesQty[1])
        \o (IF message.lastShares = << >> THEN << >> ELSE message.lastShares[1])
        \o (IF message.lastPx = << >> THEN << >> ELSE message.lastPx[1])
        \o (IF message.displayPrice = << >> THEN << >> ELSE message.displayPrice[1])
        \o (IF message.workingPrice = << >> THEN << >> ELSE message.workingPrice[1])
        \o (IF message.baseLiquidityIndicator = << >> THEN << >> ELSE message.baseLiquidityIndicator[1])
        \o (IF message.expireTime = << >> THEN << >> ELSE message.expireTime[1])
        \o (IF message.secondaryOrderId = << >> THEN << >> ELSE message.secondaryOrderId[1])
        \o (IF message.attributedQuote = << >> THEN << >> ELSE message.attributedQuote[1])
        \o (IF message.extExecInst = << >> THEN << >> ELSE message.extExecInst[1])
        \o (IF message.echoText = << >> THEN << >> ELSE message.echoText[1])
        \o (IF message.stopPx = << >> THEN << >> ELSE message.stopPx[1])
        \o (IF message.routingInst = << >> THEN << >> ELSE message.routingInst[1])
        \o (IF message.routStrategy = << >> THEN << >> ELSE message.routStrategy[1])
        \o (IF message.routeDeliveryMethod = << >> THEN << >> ELSE message.routeDeliveryMethod[1])
        \o (IF message.exDestination = << >> THEN << >> ELSE message.exDestination[1])

DecodeOrderRestatedMessage(bytes) ==
    LET transactionTime == ReadBytes(bytes, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(transactionTime.rest, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET orderId == ReadBytes(clOrdId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET restatementReason == ReadBytes(orderId.rest, 1) IN IF ~restatementReason.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(restatementReason.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET numberOfReturnBitfields == ReadUIntBE(reserved1.rest, 1) IN IF ~numberOfReturnBitfields.ok THEN Fail ELSE
    LET returnBitfield1 == ReadWhen(numberOfReturnBitfields.value >= 1, ReadUIntLE(numberOfReturnBitfields.rest, 1), numberOfReturnBitfields.rest) IN IF ~returnBitfield1.ok THEN Fail ELSE
    LET returnBitfield2 == ReadWhen(numberOfReturnBitfields.value >= 2, ReadUIntLE(returnBitfield1.rest, 1), returnBitfield1.rest) IN IF ~returnBitfield2.ok THEN Fail ELSE
    LET returnBitfield3 == ReadWhen(numberOfReturnBitfields.value >= 3, ReadUIntLE(returnBitfield2.rest, 1), returnBitfield2.rest) IN IF ~returnBitfield3.ok THEN Fail ELSE
    LET returnBitfield4 == ReadWhen(numberOfReturnBitfields.value >= 4, ReadBytes(returnBitfield3.rest, 1), returnBitfield3.rest) IN IF ~returnBitfield4.ok THEN Fail ELSE
    LET returnBitfield5 == ReadWhen(numberOfReturnBitfields.value >= 5, ReadUIntLE(returnBitfield4.rest, 1), returnBitfield4.rest) IN IF ~returnBitfield5.ok THEN Fail ELSE
    LET returnBitfield6 == ReadWhen(numberOfReturnBitfields.value >= 6, ReadUIntLE(returnBitfield5.rest, 1), returnBitfield5.rest) IN IF ~returnBitfield6.ok THEN Fail ELSE
    LET returnBitfield7 == ReadWhen(numberOfReturnBitfields.value >= 7, ReadBytes(returnBitfield6.rest, 1), returnBitfield6.rest) IN IF ~returnBitfield7.ok THEN Fail ELSE
    LET returnBitfield8 == ReadWhen(numberOfReturnBitfields.value >= 8, ReadUIntLE(returnBitfield7.rest, 1), returnBitfield7.rest) IN IF ~returnBitfield8.ok THEN Fail ELSE
    LET returnBitfield9 == ReadWhen(numberOfReturnBitfields.value >= 9, ReadBytes(returnBitfield8.rest, 1), returnBitfield8.rest) IN IF ~returnBitfield9.ok THEN Fail ELSE
    LET returnBitfield10 == ReadWhen(numberOfReturnBitfields.value >= 10, ReadBytes(returnBitfield9.rest, 1), returnBitfield9.rest) IN IF ~returnBitfield10.ok THEN Fail ELSE
    LET returnBitfield11 == ReadWhen(numberOfReturnBitfields.value >= 11, ReadBytes(returnBitfield10.rest, 1), returnBitfield10.rest) IN IF ~returnBitfield11.ok THEN Fail ELSE
    LET returnBitfield12 == ReadWhen(numberOfReturnBitfields.value >= 12, ReadBytes(returnBitfield11.rest, 1), returnBitfield11.rest) IN IF ~returnBitfield12.ok THEN Fail ELSE
    LET returnBitfield13 == ReadWhen(numberOfReturnBitfields.value >= 13, ReadBytes(returnBitfield12.rest, 1), returnBitfield12.rest) IN IF ~returnBitfield13.ok THEN Fail ELSE
    LET returnBitfield14 == ReadWhen(numberOfReturnBitfields.value >= 14, ReadBytes(returnBitfield13.rest, 1), returnBitfield13.rest) IN IF ~returnBitfield14.ok THEN Fail ELSE
    LET returnBitfield15 == ReadWhen(numberOfReturnBitfields.value >= 15, ReadBytes(returnBitfield14.rest, 1), returnBitfield14.rest) IN IF ~returnBitfield15.ok THEN Fail ELSE
    LET returnBitfield16 == ReadWhen(numberOfReturnBitfields.value >= 16, ReadBytes(returnBitfield15.rest, 1), returnBitfield15.rest) IN IF ~returnBitfield16.ok THEN Fail ELSE
    LET returnBitfield17 == ReadWhen(numberOfReturnBitfields.value >= 17, ReadBytes(returnBitfield16.rest, 1), returnBitfield16.rest) IN IF ~returnBitfield17.ok THEN Fail ELSE
    LET side == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ returnBitfield1.value[1] % 2 > 0), ReadBytes(returnBitfield17.rest, 1), returnBitfield17.rest) IN IF ~side.ok THEN Fail ELSE
    LET pegDifference == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 2) % 2 > 0), ReadBytes(side.rest, 8), side.rest) IN IF ~pegDifference.ok THEN Fail ELSE
    LET price == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 4) % 2 > 0), ReadBytes(pegDifference.rest, 8), pegDifference.rest) IN IF ~price.ok THEN Fail ELSE
    LET execInst == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 8) % 2 > 0), ReadBytes(price.rest, 1), price.rest) IN IF ~execInst.ok THEN Fail ELSE
    LET ordType == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 16) % 2 > 0), ReadBytes(execInst.rest, 1), execInst.rest) IN IF ~ordType.ok THEN Fail ELSE
    LET timeInForce == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 32) % 2 > 0), ReadBytes(ordType.rest, 1), ordType.rest) IN IF ~timeInForce.ok THEN Fail ELSE
    LET minQty == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 64) % 2 > 0), ReadBytes(timeInForce.rest, 4), timeInForce.rest) IN IF ~minQty.ok THEN Fail ELSE
    LET maxRemovePct == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 128) % 2 > 0), ReadBytes(minQty.rest, 1), minQty.rest) IN IF ~maxRemovePct.ok THEN Fail ELSE
    LET symbol == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ returnBitfield2.value[1] % 2 > 0), ReadBytes(maxRemovePct.rest, 8), maxRemovePct.rest) IN IF ~symbol.ok THEN Fail ELSE
    LET symbolSfx == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ (returnBitfield2.value[1] \div 2) % 2 > 0), ReadBytes(symbol.rest, 8), symbol.rest) IN IF ~symbolSfx.ok THEN Fail ELSE
    LET capacity == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ (returnBitfield2.value[1] \div 64) % 2 > 0), ReadBytes(symbolSfx.rest, 1), symbolSfx.rest) IN IF ~capacity.ok THEN Fail ELSE
    LET account == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ returnBitfield3.value[1] % 2 > 0), ReadBytes(capacity.rest, 16), capacity.rest) IN IF ~account.ok THEN Fail ELSE
    LET clearingFirm == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 2) % 2 > 0), ReadBytes(account.rest, 4), account.rest) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET clearingAccount == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 4) % 2 > 0), ReadBytes(clearingFirm.rest, 4), clearingFirm.rest) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET displayIndicator == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 8) % 2 > 0), ReadBytes(clearingAccount.rest, 1), clearingAccount.rest) IN IF ~displayIndicator.ok THEN Fail ELSE
    LET maxFloor == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 16) % 2 > 0), ReadBytes(displayIndicator.rest, 4), displayIndicator.rest) IN IF ~maxFloor.ok THEN Fail ELSE
    LET discretionAmount == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 32) % 2 > 0), ReadBytes(maxFloor.rest, 2), maxFloor.rest) IN IF ~discretionAmount.ok THEN Fail ELSE
    LET orderQty == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 64) % 2 > 0), ReadBytes(discretionAmount.rest, 4), discretionAmount.rest) IN IF ~orderQty.ok THEN Fail ELSE
    LET preventMatch == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 128) % 2 > 0), ReadBytes(orderQty.rest, 3), orderQty.rest) IN IF ~preventMatch.ok THEN Fail ELSE
    LET origClOrdId == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ returnBitfield5.value[1] % 2 > 0), ReadBytes(preventMatch.rest, 20), preventMatch.rest) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET leavesQty == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 2) % 2 > 0), ReadBytes(origClOrdId.rest, 4), origClOrdId.rest) IN IF ~leavesQty.ok THEN Fail ELSE
    LET lastShares == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 4) % 2 > 0), ReadBytes(leavesQty.rest, 4), leavesQty.rest) IN IF ~lastShares.ok THEN Fail ELSE
    LET lastPx == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 8) % 2 > 0), ReadBytes(lastShares.rest, 8), lastShares.rest) IN IF ~lastPx.ok THEN Fail ELSE
    LET displayPrice == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 16) % 2 > 0), ReadBytes(lastPx.rest, 8), lastPx.rest) IN IF ~displayPrice.ok THEN Fail ELSE
    LET workingPrice == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 32) % 2 > 0), ReadBytes(displayPrice.rest, 8), displayPrice.rest) IN IF ~workingPrice.ok THEN Fail ELSE
    LET baseLiquidityIndicator == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 64) % 2 > 0), ReadBytes(workingPrice.rest, 1), workingPrice.rest) IN IF ~baseLiquidityIndicator.ok THEN Fail ELSE
    LET expireTime == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 128) % 2 > 0), ReadBytes(baseLiquidityIndicator.rest, 8), baseLiquidityIndicator.rest) IN IF ~expireTime.ok THEN Fail ELSE
    LET secondaryOrderId == ReadWhen(numberOfReturnBitfields.value >= 6 /\ (returnBitfield6.value # << >> /\ returnBitfield6.value[1] % 2 > 0), ReadBytes(expireTime.rest, 8), expireTime.rest) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET attributedQuote == ReadWhen(numberOfReturnBitfields.value >= 6 /\ (returnBitfield6.value # << >> /\ (returnBitfield6.value[1] \div 8) % 2 > 0), ReadBytes(secondaryOrderId.rest, 1), secondaryOrderId.rest) IN IF ~attributedQuote.ok THEN Fail ELSE
    LET extExecInst == ReadWhen(numberOfReturnBitfields.value >= 6 /\ (returnBitfield6.value # << >> /\ (returnBitfield6.value[1] \div 16) % 2 > 0), ReadBytes(attributedQuote.rest, 1), attributedQuote.rest) IN IF ~extExecInst.ok THEN Fail ELSE
    LET echoText == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 2) % 2 > 0), ReadBytes(extExecInst.rest, 64), extExecInst.rest) IN IF ~echoText.ok THEN Fail ELSE
    LET stopPx == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 4) % 2 > 0), ReadBytes(echoText.rest, 8), echoText.rest) IN IF ~stopPx.ok THEN Fail ELSE
    LET routingInst == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 8) % 2 > 0), ReadBytes(stopPx.rest, 4), stopPx.rest) IN IF ~routingInst.ok THEN Fail ELSE
    LET routStrategy == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 16) % 2 > 0), ReadBytes(routingInst.rest, 6), routingInst.rest) IN IF ~routStrategy.ok THEN Fail ELSE
    LET routeDeliveryMethod == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 32) % 2 > 0), ReadBytes(routStrategy.rest, 3), routStrategy.rest) IN IF ~routeDeliveryMethod.ok THEN Fail ELSE
    LET exDestination == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 64) % 2 > 0), ReadBytes(routeDeliveryMethod.rest, 1), routeDeliveryMethod.rest) IN IF ~exDestination.ok THEN Fail ELSE
    Ok([ transactionTime         |-> transactionTime.value,
         clOrdId                 |-> clOrdId.value,
         orderId                 |-> orderId.value,
         restatementReason       |-> restatementReason.value,
         reserved1               |-> reserved1.value,
         numberOfReturnBitfields |-> numberOfReturnBitfields.value,
         returnBitfield1         |-> returnBitfield1.value,
         returnBitfield2         |-> returnBitfield2.value,
         returnBitfield3         |-> returnBitfield3.value,
         returnBitfield4         |-> returnBitfield4.value,
         returnBitfield5         |-> returnBitfield5.value,
         returnBitfield6         |-> returnBitfield6.value,
         returnBitfield7         |-> returnBitfield7.value,
         returnBitfield8         |-> returnBitfield8.value,
         returnBitfield9         |-> returnBitfield9.value,
         returnBitfield10        |-> returnBitfield10.value,
         returnBitfield11        |-> returnBitfield11.value,
         returnBitfield12        |-> returnBitfield12.value,
         returnBitfield13        |-> returnBitfield13.value,
         returnBitfield14        |-> returnBitfield14.value,
         returnBitfield15        |-> returnBitfield15.value,
         returnBitfield16        |-> returnBitfield16.value,
         returnBitfield17        |-> returnBitfield17.value,
         side                    |-> side.value,
         pegDifference           |-> pegDifference.value,
         price                   |-> price.value,
         execInst                |-> execInst.value,
         ordType                 |-> ordType.value,
         timeInForce             |-> timeInForce.value,
         minQty                  |-> minQty.value,
         maxRemovePct            |-> maxRemovePct.value,
         symbol                  |-> symbol.value,
         symbolSfx               |-> symbolSfx.value,
         capacity                |-> capacity.value,
         account                 |-> account.value,
         clearingFirm            |-> clearingFirm.value,
         clearingAccount         |-> clearingAccount.value,
         displayIndicator        |-> displayIndicator.value,
         maxFloor                |-> maxFloor.value,
         discretionAmount        |-> discretionAmount.value,
         orderQty                |-> orderQty.value,
         preventMatch            |-> preventMatch.value,
         origClOrdId             |-> origClOrdId.value,
         leavesQty               |-> leavesQty.value,
         lastShares              |-> lastShares.value,
         lastPx                  |-> lastPx.value,
         displayPrice            |-> displayPrice.value,
         workingPrice            |-> workingPrice.value,
         baseLiquidityIndicator  |-> baseLiquidityIndicator.value,
         expireTime              |-> expireTime.value,
         secondaryOrderId        |-> secondaryOrderId.value,
         attributedQuote         |-> attributedQuote.value,
         extExecInst             |-> extExecInst.value,
         echoText                |-> echoText.value,
         stopPx                  |-> stopPx.value,
         routingInst             |-> routingInst.value,
         routStrategy            |-> routStrategy.value,
         routeDeliveryMethod     |-> routeDeliveryMethod.value,
         exDestination           |-> exDestination.value ], exDestination.rest)

(* Order Restated Message with each field marked present by fields before it there exactly where they say *)
SettleOrderRestatedMessage(message) ==
    LET settled1 == [message EXCEPT !.returnBitfield1 = IF message.numberOfReturnBitfields >= 1 THEN (IF message.returnBitfield1 = << >> THEN <<0>> ELSE message.returnBitfield1) ELSE << >>]
        settled2 == [settled1 EXCEPT !.returnBitfield2 = IF settled1.numberOfReturnBitfields >= 2 THEN (IF settled1.returnBitfield2 = << >> THEN <<0>> ELSE settled1.returnBitfield2) ELSE << >>]
        settled3 == [settled2 EXCEPT !.returnBitfield3 = IF settled2.numberOfReturnBitfields >= 3 THEN (IF settled2.returnBitfield3 = << >> THEN <<0>> ELSE settled2.returnBitfield3) ELSE << >>]
        settled4 == [settled3 EXCEPT !.returnBitfield4 = IF settled3.numberOfReturnBitfields >= 4 THEN (IF settled3.returnBitfield4 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled3.returnBitfield4) ELSE << >>]
        settled5 == [settled4 EXCEPT !.returnBitfield5 = IF settled4.numberOfReturnBitfields >= 5 THEN (IF settled4.returnBitfield5 = << >> THEN <<0>> ELSE settled4.returnBitfield5) ELSE << >>]
        settled6 == [settled5 EXCEPT !.returnBitfield6 = IF settled5.numberOfReturnBitfields >= 6 THEN (IF settled5.returnBitfield6 = << >> THEN <<0>> ELSE settled5.returnBitfield6) ELSE << >>]
        settled7 == [settled6 EXCEPT !.returnBitfield7 = IF settled6.numberOfReturnBitfields >= 7 THEN (IF settled6.returnBitfield7 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled6.returnBitfield7) ELSE << >>]
        settled8 == [settled7 EXCEPT !.returnBitfield8 = IF settled7.numberOfReturnBitfields >= 8 THEN (IF settled7.returnBitfield8 = << >> THEN <<0>> ELSE settled7.returnBitfield8) ELSE << >>]
        settled9 == [settled8 EXCEPT !.returnBitfield9 = IF settled8.numberOfReturnBitfields >= 9 THEN (IF settled8.returnBitfield9 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled8.returnBitfield9) ELSE << >>]
        settled10 == [settled9 EXCEPT !.returnBitfield10 = IF settled9.numberOfReturnBitfields >= 10 THEN (IF settled9.returnBitfield10 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled9.returnBitfield10) ELSE << >>]
        settled11 == [settled10 EXCEPT !.returnBitfield11 = IF settled10.numberOfReturnBitfields >= 11 THEN (IF settled10.returnBitfield11 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled10.returnBitfield11) ELSE << >>]
        settled12 == [settled11 EXCEPT !.returnBitfield12 = IF settled11.numberOfReturnBitfields >= 12 THEN (IF settled11.returnBitfield12 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled11.returnBitfield12) ELSE << >>]
        settled13 == [settled12 EXCEPT !.returnBitfield13 = IF settled12.numberOfReturnBitfields >= 13 THEN (IF settled12.returnBitfield13 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled12.returnBitfield13) ELSE << >>]
        settled14 == [settled13 EXCEPT !.returnBitfield14 = IF settled13.numberOfReturnBitfields >= 14 THEN (IF settled13.returnBitfield14 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled13.returnBitfield14) ELSE << >>]
        settled15 == [settled14 EXCEPT !.returnBitfield15 = IF settled14.numberOfReturnBitfields >= 15 THEN (IF settled14.returnBitfield15 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled14.returnBitfield15) ELSE << >>]
        settled16 == [settled15 EXCEPT !.returnBitfield16 = IF settled15.numberOfReturnBitfields >= 16 THEN (IF settled15.returnBitfield16 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled15.returnBitfield16) ELSE << >>]
        settled17 == [settled16 EXCEPT !.returnBitfield17 = IF settled16.numberOfReturnBitfields >= 17 THEN (IF settled16.returnBitfield17 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled16.returnBitfield17) ELSE << >>]
        settled18 == [settled17 EXCEPT !.side = IF settled17.numberOfReturnBitfields >= 1 /\ (settled17.returnBitfield1 # << >> /\ settled17.returnBitfield1[1] % 2 > 0) THEN (IF settled17.side = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled17.side) ELSE << >>]
        settled19 == [settled18 EXCEPT !.pegDifference = IF settled18.numberOfReturnBitfields >= 1 /\ (settled18.returnBitfield1 # << >> /\ (settled18.returnBitfield1[1] \div 2) % 2 > 0) THEN (IF settled18.pegDifference = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled18.pegDifference) ELSE << >>]
        settled20 == [settled19 EXCEPT !.price = IF settled19.numberOfReturnBitfields >= 1 /\ (settled19.returnBitfield1 # << >> /\ (settled19.returnBitfield1[1] \div 4) % 2 > 0) THEN (IF settled19.price = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled19.price) ELSE << >>]
        settled21 == [settled20 EXCEPT !.execInst = IF settled20.numberOfReturnBitfields >= 1 /\ (settled20.returnBitfield1 # << >> /\ (settled20.returnBitfield1[1] \div 8) % 2 > 0) THEN (IF settled20.execInst = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled20.execInst) ELSE << >>]
        settled22 == [settled21 EXCEPT !.ordType = IF settled21.numberOfReturnBitfields >= 1 /\ (settled21.returnBitfield1 # << >> /\ (settled21.returnBitfield1[1] \div 16) % 2 > 0) THEN (IF settled21.ordType = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled21.ordType) ELSE << >>]
        settled23 == [settled22 EXCEPT !.timeInForce = IF settled22.numberOfReturnBitfields >= 1 /\ (settled22.returnBitfield1 # << >> /\ (settled22.returnBitfield1[1] \div 32) % 2 > 0) THEN (IF settled22.timeInForce = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled22.timeInForce) ELSE << >>]
        settled24 == [settled23 EXCEPT !.minQty = IF settled23.numberOfReturnBitfields >= 1 /\ (settled23.returnBitfield1 # << >> /\ (settled23.returnBitfield1[1] \div 64) % 2 > 0) THEN (IF settled23.minQty = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled23.minQty) ELSE << >>]
        settled25 == [settled24 EXCEPT !.maxRemovePct = IF settled24.numberOfReturnBitfields >= 1 /\ (settled24.returnBitfield1 # << >> /\ (settled24.returnBitfield1[1] \div 128) % 2 > 0) THEN (IF settled24.maxRemovePct = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled24.maxRemovePct) ELSE << >>]
        settled26 == [settled25 EXCEPT !.symbol = IF settled25.numberOfReturnBitfields >= 2 /\ (settled25.returnBitfield2 # << >> /\ settled25.returnBitfield2[1] % 2 > 0) THEN (IF settled25.symbol = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled25.symbol) ELSE << >>]
        settled27 == [settled26 EXCEPT !.symbolSfx = IF settled26.numberOfReturnBitfields >= 2 /\ (settled26.returnBitfield2 # << >> /\ (settled26.returnBitfield2[1] \div 2) % 2 > 0) THEN (IF settled26.symbolSfx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled26.symbolSfx) ELSE << >>]
        settled28 == [settled27 EXCEPT !.capacity = IF settled27.numberOfReturnBitfields >= 2 /\ (settled27.returnBitfield2 # << >> /\ (settled27.returnBitfield2[1] \div 64) % 2 > 0) THEN (IF settled27.capacity = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled27.capacity) ELSE << >>]
        settled29 == [settled28 EXCEPT !.account = IF settled28.numberOfReturnBitfields >= 3 /\ (settled28.returnBitfield3 # << >> /\ settled28.returnBitfield3[1] % 2 > 0) THEN (IF settled28.account = << >> THEN <<[i \in 1 .. 16 |-> 0]>> ELSE settled28.account) ELSE << >>]
        settled30 == [settled29 EXCEPT !.clearingFirm = IF settled29.numberOfReturnBitfields >= 3 /\ (settled29.returnBitfield3 # << >> /\ (settled29.returnBitfield3[1] \div 2) % 2 > 0) THEN (IF settled29.clearingFirm = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled29.clearingFirm) ELSE << >>]
        settled31 == [settled30 EXCEPT !.clearingAccount = IF settled30.numberOfReturnBitfields >= 3 /\ (settled30.returnBitfield3 # << >> /\ (settled30.returnBitfield3[1] \div 4) % 2 > 0) THEN (IF settled30.clearingAccount = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled30.clearingAccount) ELSE << >>]
        settled32 == [settled31 EXCEPT !.displayIndicator = IF settled31.numberOfReturnBitfields >= 3 /\ (settled31.returnBitfield3 # << >> /\ (settled31.returnBitfield3[1] \div 8) % 2 > 0) THEN (IF settled31.displayIndicator = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled31.displayIndicator) ELSE << >>]
        settled33 == [settled32 EXCEPT !.maxFloor = IF settled32.numberOfReturnBitfields >= 3 /\ (settled32.returnBitfield3 # << >> /\ (settled32.returnBitfield3[1] \div 16) % 2 > 0) THEN (IF settled32.maxFloor = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled32.maxFloor) ELSE << >>]
        settled34 == [settled33 EXCEPT !.discretionAmount = IF settled33.numberOfReturnBitfields >= 3 /\ (settled33.returnBitfield3 # << >> /\ (settled33.returnBitfield3[1] \div 32) % 2 > 0) THEN (IF settled33.discretionAmount = << >> THEN <<[i \in 1 .. 2 |-> 0]>> ELSE settled33.discretionAmount) ELSE << >>]
        settled35 == [settled34 EXCEPT !.orderQty = IF settled34.numberOfReturnBitfields >= 3 /\ (settled34.returnBitfield3 # << >> /\ (settled34.returnBitfield3[1] \div 64) % 2 > 0) THEN (IF settled34.orderQty = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled34.orderQty) ELSE << >>]
        settled36 == [settled35 EXCEPT !.preventMatch = IF settled35.numberOfReturnBitfields >= 3 /\ (settled35.returnBitfield3 # << >> /\ (settled35.returnBitfield3[1] \div 128) % 2 > 0) THEN (IF settled35.preventMatch = << >> THEN <<[i \in 1 .. 3 |-> 0]>> ELSE settled35.preventMatch) ELSE << >>]
        settled37 == [settled36 EXCEPT !.origClOrdId = IF settled36.numberOfReturnBitfields >= 5 /\ (settled36.returnBitfield5 # << >> /\ settled36.returnBitfield5[1] % 2 > 0) THEN (IF settled36.origClOrdId = << >> THEN <<[i \in 1 .. 20 |-> 0]>> ELSE settled36.origClOrdId) ELSE << >>]
        settled38 == [settled37 EXCEPT !.leavesQty = IF settled37.numberOfReturnBitfields >= 5 /\ (settled37.returnBitfield5 # << >> /\ (settled37.returnBitfield5[1] \div 2) % 2 > 0) THEN (IF settled37.leavesQty = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled37.leavesQty) ELSE << >>]
        settled39 == [settled38 EXCEPT !.lastShares = IF settled38.numberOfReturnBitfields >= 5 /\ (settled38.returnBitfield5 # << >> /\ (settled38.returnBitfield5[1] \div 4) % 2 > 0) THEN (IF settled38.lastShares = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled38.lastShares) ELSE << >>]
        settled40 == [settled39 EXCEPT !.lastPx = IF settled39.numberOfReturnBitfields >= 5 /\ (settled39.returnBitfield5 # << >> /\ (settled39.returnBitfield5[1] \div 8) % 2 > 0) THEN (IF settled39.lastPx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled39.lastPx) ELSE << >>]
        settled41 == [settled40 EXCEPT !.displayPrice = IF settled40.numberOfReturnBitfields >= 5 /\ (settled40.returnBitfield5 # << >> /\ (settled40.returnBitfield5[1] \div 16) % 2 > 0) THEN (IF settled40.displayPrice = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled40.displayPrice) ELSE << >>]
        settled42 == [settled41 EXCEPT !.workingPrice = IF settled41.numberOfReturnBitfields >= 5 /\ (settled41.returnBitfield5 # << >> /\ (settled41.returnBitfield5[1] \div 32) % 2 > 0) THEN (IF settled41.workingPrice = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled41.workingPrice) ELSE << >>]
        settled43 == [settled42 EXCEPT !.baseLiquidityIndicator = IF settled42.numberOfReturnBitfields >= 5 /\ (settled42.returnBitfield5 # << >> /\ (settled42.returnBitfield5[1] \div 64) % 2 > 0) THEN (IF settled42.baseLiquidityIndicator = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled42.baseLiquidityIndicator) ELSE << >>]
        settled44 == [settled43 EXCEPT !.expireTime = IF settled43.numberOfReturnBitfields >= 5 /\ (settled43.returnBitfield5 # << >> /\ (settled43.returnBitfield5[1] \div 128) % 2 > 0) THEN (IF settled43.expireTime = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled43.expireTime) ELSE << >>]
        settled45 == [settled44 EXCEPT !.secondaryOrderId = IF settled44.numberOfReturnBitfields >= 6 /\ (settled44.returnBitfield6 # << >> /\ settled44.returnBitfield6[1] % 2 > 0) THEN (IF settled44.secondaryOrderId = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled44.secondaryOrderId) ELSE << >>]
        settled46 == [settled45 EXCEPT !.attributedQuote = IF settled45.numberOfReturnBitfields >= 6 /\ (settled45.returnBitfield6 # << >> /\ (settled45.returnBitfield6[1] \div 8) % 2 > 0) THEN (IF settled45.attributedQuote = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled45.attributedQuote) ELSE << >>]
        settled47 == [settled46 EXCEPT !.extExecInst = IF settled46.numberOfReturnBitfields >= 6 /\ (settled46.returnBitfield6 # << >> /\ (settled46.returnBitfield6[1] \div 16) % 2 > 0) THEN (IF settled46.extExecInst = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled46.extExecInst) ELSE << >>]
        settled48 == [settled47 EXCEPT !.echoText = IF settled47.numberOfReturnBitfields >= 8 /\ (settled47.returnBitfield8 # << >> /\ (settled47.returnBitfield8[1] \div 2) % 2 > 0) THEN (IF settled47.echoText = << >> THEN <<[i \in 1 .. 64 |-> 0]>> ELSE settled47.echoText) ELSE << >>]
        settled49 == [settled48 EXCEPT !.stopPx = IF settled48.numberOfReturnBitfields >= 8 /\ (settled48.returnBitfield8 # << >> /\ (settled48.returnBitfield8[1] \div 4) % 2 > 0) THEN (IF settled48.stopPx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled48.stopPx) ELSE << >>]
        settled50 == [settled49 EXCEPT !.routingInst = IF settled49.numberOfReturnBitfields >= 8 /\ (settled49.returnBitfield8 # << >> /\ (settled49.returnBitfield8[1] \div 8) % 2 > 0) THEN (IF settled49.routingInst = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled49.routingInst) ELSE << >>]
        settled51 == [settled50 EXCEPT !.routStrategy = IF settled50.numberOfReturnBitfields >= 8 /\ (settled50.returnBitfield8 # << >> /\ (settled50.returnBitfield8[1] \div 16) % 2 > 0) THEN (IF settled50.routStrategy = << >> THEN <<[i \in 1 .. 6 |-> 0]>> ELSE settled50.routStrategy) ELSE << >>]
        settled52 == [settled51 EXCEPT !.routeDeliveryMethod = IF settled51.numberOfReturnBitfields >= 8 /\ (settled51.returnBitfield8 # << >> /\ (settled51.returnBitfield8[1] \div 32) % 2 > 0) THEN (IF settled51.routeDeliveryMethod = << >> THEN <<[i \in 1 .. 3 |-> 0]>> ELSE settled51.routeDeliveryMethod) ELSE << >>]
        settled53 == [settled52 EXCEPT !.exDestination = IF settled52.numberOfReturnBitfields >= 8 /\ (settled52.returnBitfield8 # << >> /\ (settled52.returnBitfield8[1] \div 64) % 2 > 0) THEN (IF settled52.exDestination = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled52.exDestination) ELSE << >>]
    IN  settled53

ZeroOrderRestatedMessage ==
    SettleOrderRestatedMessage([ transactionTime         |-> [i \in 1 .. 8 |-> 0],
                                 clOrdId                 |-> [i \in 1 .. 20 |-> 0],
                                 orderId                 |-> [i \in 1 .. 8 |-> 0],
                                 restatementReason       |-> [i \in 1 .. 1 |-> 0],
                                 reserved1               |-> [i \in 1 .. 1 |-> 0],
                                 numberOfReturnBitfields |-> 0,
                                 returnBitfield1         |-> << >>,
                                 returnBitfield2         |-> << >>,
                                 returnBitfield3         |-> << >>,
                                 returnBitfield4         |-> << >>,
                                 returnBitfield5         |-> << >>,
                                 returnBitfield6         |-> << >>,
                                 returnBitfield7         |-> << >>,
                                 returnBitfield8         |-> << >>,
                                 returnBitfield9         |-> << >>,
                                 returnBitfield10        |-> << >>,
                                 returnBitfield11        |-> << >>,
                                 returnBitfield12        |-> << >>,
                                 returnBitfield13        |-> << >>,
                                 returnBitfield14        |-> << >>,
                                 returnBitfield15        |-> << >>,
                                 returnBitfield16        |-> << >>,
                                 returnBitfield17        |-> << >>,
                                 side                    |-> << >>,
                                 pegDifference           |-> << >>,
                                 price                   |-> << >>,
                                 execInst                |-> << >>,
                                 ordType                 |-> << >>,
                                 timeInForce             |-> << >>,
                                 minQty                  |-> << >>,
                                 maxRemovePct            |-> << >>,
                                 symbol                  |-> << >>,
                                 symbolSfx               |-> << >>,
                                 capacity                |-> << >>,
                                 account                 |-> << >>,
                                 clearingFirm            |-> << >>,
                                 clearingAccount         |-> << >>,
                                 displayIndicator        |-> << >>,
                                 maxFloor                |-> << >>,
                                 discretionAmount        |-> << >>,
                                 orderQty                |-> << >>,
                                 preventMatch            |-> << >>,
                                 origClOrdId             |-> << >>,
                                 leavesQty               |-> << >>,
                                 lastShares              |-> << >>,
                                 lastPx                  |-> << >>,
                                 displayPrice            |-> << >>,
                                 workingPrice            |-> << >>,
                                 baseLiquidityIndicator  |-> << >>,
                                 expireTime              |-> << >>,
                                 secondaryOrderId        |-> << >>,
                                 attributedQuote         |-> << >>,
                                 extExecInst             |-> << >>,
                                 echoText                |-> << >>,
                                 stopPx                  |-> << >>,
                                 routingInst             |-> << >>,
                                 routStrategy            |-> << >>,
                                 routeDeliveryMethod     |-> << >>,
                                 exDestination           |-> << >> ])

(* Order Restated Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderRestatedMessage ==
    { ZeroOrderRestatedMessage }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.transactionTime = one]) : one \in Sample(8) }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.clOrdId = one]) : one \in Sample(20) }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.orderId = one]) : one \in Sample(8) }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.restatementReason = one]) : one \in Sample(1) }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.reserved1 = one]) : one \in Sample(1) }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = one]) : one \in {0, 1, 255} }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 4, !.returnBitfield4 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 7, !.returnBitfield7 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 9, !.returnBitfield9 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 10, !.returnBitfield10 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 11, !.returnBitfield11 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 12, !.returnBitfield12 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 13, !.returnBitfield13 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 14, !.returnBitfield14 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield15 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 16, !.returnBitfield16 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 17, !.returnBitfield17 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<1>>, !.side = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<2>>, !.pegDifference = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<4>>, !.price = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<8>>, !.execInst = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<16>>, !.ordType = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<32>>, !.timeInForce = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<64>>, !.minQty = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<128>>, !.maxRemovePct = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<1>>, !.symbol = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<2>>, !.symbolSfx = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<64>>, !.capacity = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<1>>, !.account = one]) : one \in { <<held>> : held \in Sample(16) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<2>>, !.clearingFirm = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<4>>, !.clearingAccount = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<8>>, !.displayIndicator = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<16>>, !.maxFloor = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<32>>, !.discretionAmount = one]) : one \in { <<held>> : held \in Sample(2) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<64>>, !.orderQty = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<128>>, !.preventMatch = one]) : one \in { <<held>> : held \in Sample(3) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<1>>, !.origClOrdId = one]) : one \in { <<held>> : held \in Sample(20) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<2>>, !.leavesQty = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<4>>, !.lastShares = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<8>>, !.lastPx = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<16>>, !.displayPrice = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<32>>, !.workingPrice = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<64>>, !.baseLiquidityIndicator = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<128>>, !.expireTime = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = <<1>>, !.secondaryOrderId = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = <<8>>, !.attributedQuote = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = <<16>>, !.extExecInst = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<2>>, !.echoText = one]) : one \in { <<held>> : held \in Sample(64) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<4>>, !.stopPx = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<8>>, !.routingInst = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<16>>, !.routStrategy = one]) : one \in { <<held>> : held \in Sample(6) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<32>>, !.routeDeliveryMethod = one]) : one \in { <<held>> : held \in Sample(3) } }
        \cup { SettleOrderRestatedMessage([ZeroOrderRestatedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<64>>, !.exDestination = one]) : one \in { <<held>> : held \in Sample(1) } }

(***************************************************************************)
(* User Modify Rejected Message                                            *)
(***************************************************************************)

UserModifyRejectedMessage ==
    [ transactionTime         : Sample(8),
      clOrdId                 : Sample(20),
      modifyRejectReason      : Sample(1),
      text                    : Sample(60),
      reserved1               : Sample(1),
      numberOfReturnBitfields : 0 .. 255,
      returnBitfield1         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield2         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield3         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield4         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield5         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield6         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield7         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield8         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield9         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield10        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield11        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield12        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield13        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield14        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield15        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield16        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield17        : { << >> } \cup { <<held>> : held \in Sample(1) } ]

EncodeUserModifyRejectedMessage(message) ==
    message.transactionTime
        \o message.clOrdId
        \o message.modifyRejectReason
        \o message.text
        \o message.reserved1
        \o EncodeUIntBE(message.numberOfReturnBitfields, 1)
        \o (IF message.returnBitfield1 = << >> THEN << >> ELSE message.returnBitfield1[1])
        \o (IF message.returnBitfield2 = << >> THEN << >> ELSE message.returnBitfield2[1])
        \o (IF message.returnBitfield3 = << >> THEN << >> ELSE message.returnBitfield3[1])
        \o (IF message.returnBitfield4 = << >> THEN << >> ELSE message.returnBitfield4[1])
        \o (IF message.returnBitfield5 = << >> THEN << >> ELSE message.returnBitfield5[1])
        \o (IF message.returnBitfield6 = << >> THEN << >> ELSE message.returnBitfield6[1])
        \o (IF message.returnBitfield7 = << >> THEN << >> ELSE message.returnBitfield7[1])
        \o (IF message.returnBitfield8 = << >> THEN << >> ELSE message.returnBitfield8[1])
        \o (IF message.returnBitfield9 = << >> THEN << >> ELSE message.returnBitfield9[1])
        \o (IF message.returnBitfield10 = << >> THEN << >> ELSE message.returnBitfield10[1])
        \o (IF message.returnBitfield11 = << >> THEN << >> ELSE message.returnBitfield11[1])
        \o (IF message.returnBitfield12 = << >> THEN << >> ELSE message.returnBitfield12[1])
        \o (IF message.returnBitfield13 = << >> THEN << >> ELSE message.returnBitfield13[1])
        \o (IF message.returnBitfield14 = << >> THEN << >> ELSE message.returnBitfield14[1])
        \o (IF message.returnBitfield15 = << >> THEN << >> ELSE message.returnBitfield15[1])
        \o (IF message.returnBitfield16 = << >> THEN << >> ELSE message.returnBitfield16[1])
        \o (IF message.returnBitfield17 = << >> THEN << >> ELSE message.returnBitfield17[1])

DecodeUserModifyRejectedMessage(bytes) ==
    LET transactionTime == ReadBytes(bytes, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(transactionTime.rest, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET modifyRejectReason == ReadBytes(clOrdId.rest, 1) IN IF ~modifyRejectReason.ok THEN Fail ELSE
    LET text == ReadBytes(modifyRejectReason.rest, 60) IN IF ~text.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(text.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET numberOfReturnBitfields == ReadUIntBE(reserved1.rest, 1) IN IF ~numberOfReturnBitfields.ok THEN Fail ELSE
    LET returnBitfield1 == ReadWhen(numberOfReturnBitfields.value >= 1, ReadBytes(numberOfReturnBitfields.rest, 1), numberOfReturnBitfields.rest) IN IF ~returnBitfield1.ok THEN Fail ELSE
    LET returnBitfield2 == ReadWhen(numberOfReturnBitfields.value >= 2, ReadBytes(returnBitfield1.rest, 1), returnBitfield1.rest) IN IF ~returnBitfield2.ok THEN Fail ELSE
    LET returnBitfield3 == ReadWhen(numberOfReturnBitfields.value >= 3, ReadBytes(returnBitfield2.rest, 1), returnBitfield2.rest) IN IF ~returnBitfield3.ok THEN Fail ELSE
    LET returnBitfield4 == ReadWhen(numberOfReturnBitfields.value >= 4, ReadBytes(returnBitfield3.rest, 1), returnBitfield3.rest) IN IF ~returnBitfield4.ok THEN Fail ELSE
    LET returnBitfield5 == ReadWhen(numberOfReturnBitfields.value >= 5, ReadBytes(returnBitfield4.rest, 1), returnBitfield4.rest) IN IF ~returnBitfield5.ok THEN Fail ELSE
    LET returnBitfield6 == ReadWhen(numberOfReturnBitfields.value >= 6, ReadBytes(returnBitfield5.rest, 1), returnBitfield5.rest) IN IF ~returnBitfield6.ok THEN Fail ELSE
    LET returnBitfield7 == ReadWhen(numberOfReturnBitfields.value >= 7, ReadBytes(returnBitfield6.rest, 1), returnBitfield6.rest) IN IF ~returnBitfield7.ok THEN Fail ELSE
    LET returnBitfield8 == ReadWhen(numberOfReturnBitfields.value >= 8, ReadBytes(returnBitfield7.rest, 1), returnBitfield7.rest) IN IF ~returnBitfield8.ok THEN Fail ELSE
    LET returnBitfield9 == ReadWhen(numberOfReturnBitfields.value >= 9, ReadBytes(returnBitfield8.rest, 1), returnBitfield8.rest) IN IF ~returnBitfield9.ok THEN Fail ELSE
    LET returnBitfield10 == ReadWhen(numberOfReturnBitfields.value >= 10, ReadBytes(returnBitfield9.rest, 1), returnBitfield9.rest) IN IF ~returnBitfield10.ok THEN Fail ELSE
    LET returnBitfield11 == ReadWhen(numberOfReturnBitfields.value >= 11, ReadBytes(returnBitfield10.rest, 1), returnBitfield10.rest) IN IF ~returnBitfield11.ok THEN Fail ELSE
    LET returnBitfield12 == ReadWhen(numberOfReturnBitfields.value >= 12, ReadBytes(returnBitfield11.rest, 1), returnBitfield11.rest) IN IF ~returnBitfield12.ok THEN Fail ELSE
    LET returnBitfield13 == ReadWhen(numberOfReturnBitfields.value >= 13, ReadBytes(returnBitfield12.rest, 1), returnBitfield12.rest) IN IF ~returnBitfield13.ok THEN Fail ELSE
    LET returnBitfield14 == ReadWhen(numberOfReturnBitfields.value >= 14, ReadBytes(returnBitfield13.rest, 1), returnBitfield13.rest) IN IF ~returnBitfield14.ok THEN Fail ELSE
    LET returnBitfield15 == ReadWhen(numberOfReturnBitfields.value >= 15, ReadBytes(returnBitfield14.rest, 1), returnBitfield14.rest) IN IF ~returnBitfield15.ok THEN Fail ELSE
    LET returnBitfield16 == ReadWhen(numberOfReturnBitfields.value >= 16, ReadBytes(returnBitfield15.rest, 1), returnBitfield15.rest) IN IF ~returnBitfield16.ok THEN Fail ELSE
    LET returnBitfield17 == ReadWhen(numberOfReturnBitfields.value >= 17, ReadBytes(returnBitfield16.rest, 1), returnBitfield16.rest) IN IF ~returnBitfield17.ok THEN Fail ELSE
    Ok([ transactionTime         |-> transactionTime.value,
         clOrdId                 |-> clOrdId.value,
         modifyRejectReason      |-> modifyRejectReason.value,
         text                    |-> text.value,
         reserved1               |-> reserved1.value,
         numberOfReturnBitfields |-> numberOfReturnBitfields.value,
         returnBitfield1         |-> returnBitfield1.value,
         returnBitfield2         |-> returnBitfield2.value,
         returnBitfield3         |-> returnBitfield3.value,
         returnBitfield4         |-> returnBitfield4.value,
         returnBitfield5         |-> returnBitfield5.value,
         returnBitfield6         |-> returnBitfield6.value,
         returnBitfield7         |-> returnBitfield7.value,
         returnBitfield8         |-> returnBitfield8.value,
         returnBitfield9         |-> returnBitfield9.value,
         returnBitfield10        |-> returnBitfield10.value,
         returnBitfield11        |-> returnBitfield11.value,
         returnBitfield12        |-> returnBitfield12.value,
         returnBitfield13        |-> returnBitfield13.value,
         returnBitfield14        |-> returnBitfield14.value,
         returnBitfield15        |-> returnBitfield15.value,
         returnBitfield16        |-> returnBitfield16.value,
         returnBitfield17        |-> returnBitfield17.value ], returnBitfield17.rest)

(* User Modify Rejected Message with each field marked present by fields before it there exactly where they say *)
SettleUserModifyRejectedMessage(message) ==
    LET settled1 == [message EXCEPT !.returnBitfield1 = IF message.numberOfReturnBitfields >= 1 THEN (IF message.returnBitfield1 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE message.returnBitfield1) ELSE << >>]
        settled2 == [settled1 EXCEPT !.returnBitfield2 = IF settled1.numberOfReturnBitfields >= 2 THEN (IF settled1.returnBitfield2 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled1.returnBitfield2) ELSE << >>]
        settled3 == [settled2 EXCEPT !.returnBitfield3 = IF settled2.numberOfReturnBitfields >= 3 THEN (IF settled2.returnBitfield3 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled2.returnBitfield3) ELSE << >>]
        settled4 == [settled3 EXCEPT !.returnBitfield4 = IF settled3.numberOfReturnBitfields >= 4 THEN (IF settled3.returnBitfield4 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled3.returnBitfield4) ELSE << >>]
        settled5 == [settled4 EXCEPT !.returnBitfield5 = IF settled4.numberOfReturnBitfields >= 5 THEN (IF settled4.returnBitfield5 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled4.returnBitfield5) ELSE << >>]
        settled6 == [settled5 EXCEPT !.returnBitfield6 = IF settled5.numberOfReturnBitfields >= 6 THEN (IF settled5.returnBitfield6 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled5.returnBitfield6) ELSE << >>]
        settled7 == [settled6 EXCEPT !.returnBitfield7 = IF settled6.numberOfReturnBitfields >= 7 THEN (IF settled6.returnBitfield7 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled6.returnBitfield7) ELSE << >>]
        settled8 == [settled7 EXCEPT !.returnBitfield8 = IF settled7.numberOfReturnBitfields >= 8 THEN (IF settled7.returnBitfield8 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled7.returnBitfield8) ELSE << >>]
        settled9 == [settled8 EXCEPT !.returnBitfield9 = IF settled8.numberOfReturnBitfields >= 9 THEN (IF settled8.returnBitfield9 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled8.returnBitfield9) ELSE << >>]
        settled10 == [settled9 EXCEPT !.returnBitfield10 = IF settled9.numberOfReturnBitfields >= 10 THEN (IF settled9.returnBitfield10 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled9.returnBitfield10) ELSE << >>]
        settled11 == [settled10 EXCEPT !.returnBitfield11 = IF settled10.numberOfReturnBitfields >= 11 THEN (IF settled10.returnBitfield11 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled10.returnBitfield11) ELSE << >>]
        settled12 == [settled11 EXCEPT !.returnBitfield12 = IF settled11.numberOfReturnBitfields >= 12 THEN (IF settled11.returnBitfield12 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled11.returnBitfield12) ELSE << >>]
        settled13 == [settled12 EXCEPT !.returnBitfield13 = IF settled12.numberOfReturnBitfields >= 13 THEN (IF settled12.returnBitfield13 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled12.returnBitfield13) ELSE << >>]
        settled14 == [settled13 EXCEPT !.returnBitfield14 = IF settled13.numberOfReturnBitfields >= 14 THEN (IF settled13.returnBitfield14 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled13.returnBitfield14) ELSE << >>]
        settled15 == [settled14 EXCEPT !.returnBitfield15 = IF settled14.numberOfReturnBitfields >= 15 THEN (IF settled14.returnBitfield15 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled14.returnBitfield15) ELSE << >>]
        settled16 == [settled15 EXCEPT !.returnBitfield16 = IF settled15.numberOfReturnBitfields >= 16 THEN (IF settled15.returnBitfield16 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled15.returnBitfield16) ELSE << >>]
        settled17 == [settled16 EXCEPT !.returnBitfield17 = IF settled16.numberOfReturnBitfields >= 17 THEN (IF settled16.returnBitfield17 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled16.returnBitfield17) ELSE << >>]
    IN  settled17

ZeroUserModifyRejectedMessage ==
    SettleUserModifyRejectedMessage([ transactionTime         |-> [i \in 1 .. 8 |-> 0],
                                      clOrdId                 |-> [i \in 1 .. 20 |-> 0],
                                      modifyRejectReason      |-> [i \in 1 .. 1 |-> 0],
                                      text                    |-> [i \in 1 .. 60 |-> 0],
                                      reserved1               |-> [i \in 1 .. 1 |-> 0],
                                      numberOfReturnBitfields |-> 0,
                                      returnBitfield1         |-> << >>,
                                      returnBitfield2         |-> << >>,
                                      returnBitfield3         |-> << >>,
                                      returnBitfield4         |-> << >>,
                                      returnBitfield5         |-> << >>,
                                      returnBitfield6         |-> << >>,
                                      returnBitfield7         |-> << >>,
                                      returnBitfield8         |-> << >>,
                                      returnBitfield9         |-> << >>,
                                      returnBitfield10        |-> << >>,
                                      returnBitfield11        |-> << >>,
                                      returnBitfield12        |-> << >>,
                                      returnBitfield13        |-> << >>,
                                      returnBitfield14        |-> << >>,
                                      returnBitfield15        |-> << >>,
                                      returnBitfield16        |-> << >>,
                                      returnBitfield17        |-> << >> ])

(* User Modify Rejected Message at zero, then each field in turn at the values it is checked at *)
CheckedUserModifyRejectedMessage ==
    { ZeroUserModifyRejectedMessage }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.transactionTime = one]) : one \in Sample(8) }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.clOrdId = one]) : one \in Sample(20) }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.modifyRejectReason = one]) : one \in Sample(1) }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.text = one]) : one \in Sample(60) }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.reserved1 = one]) : one \in Sample(1) }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.numberOfReturnBitfields = one]) : one \in {0, 1, 255} }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.numberOfReturnBitfields = 4, !.returnBitfield4 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.numberOfReturnBitfields = 7, !.returnBitfield7 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.numberOfReturnBitfields = 9, !.returnBitfield9 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.numberOfReturnBitfields = 10, !.returnBitfield10 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.numberOfReturnBitfields = 11, !.returnBitfield11 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.numberOfReturnBitfields = 12, !.returnBitfield12 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.numberOfReturnBitfields = 13, !.returnBitfield13 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.numberOfReturnBitfields = 14, !.returnBitfield14 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield15 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.numberOfReturnBitfields = 16, !.returnBitfield16 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleUserModifyRejectedMessage([ZeroUserModifyRejectedMessage EXCEPT !.numberOfReturnBitfields = 17, !.returnBitfield17 = one]) : one \in { <<held>> : held \in Sample(1) } }

(***************************************************************************)
(* Order Cancelled Message                                                 *)
(***************************************************************************)

OrderCancelledMessage ==
    [ transactTime            : Sample(8),
      clOrdId                 : Sample(20),
      cancelReason            : Sample(1),
      reserved1               : Sample(1),
      numberOfReturnBitfields : 0 .. 255,
      returnBitfield1         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield2         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield3         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield4         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield5         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield6         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield7         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield8         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield9         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield10        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield11        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield12        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield13        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield14        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield15        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield16        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield17        : { << >> } \cup { <<held>> : held \in Sample(1) },
      side                    : { << >> } \cup { <<held>> : held \in Sample(1) },
      pegDifference           : { << >> } \cup { <<held>> : held \in Sample(8) },
      price                   : { << >> } \cup { <<held>> : held \in Sample(8) },
      execInst                : { << >> } \cup { <<held>> : held \in Sample(1) },
      ordType                 : { << >> } \cup { <<held>> : held \in Sample(1) },
      timeInForce             : { << >> } \cup { <<held>> : held \in Sample(1) },
      minQty                  : { << >> } \cup { <<held>> : held \in Sample(4) },
      maxRemovePct            : { << >> } \cup { <<held>> : held \in Sample(1) },
      symbol                  : { << >> } \cup { <<held>> : held \in Sample(8) },
      symbolSfx               : { << >> } \cup { <<held>> : held \in Sample(8) },
      capacity                : { << >> } \cup { <<held>> : held \in Sample(1) },
      account                 : { << >> } \cup { <<held>> : held \in Sample(16) },
      clearingFirm            : { << >> } \cup { <<held>> : held \in Sample(4) },
      clearingAccount         : { << >> } \cup { <<held>> : held \in Sample(4) },
      displayIndicator        : { << >> } \cup { <<held>> : held \in Sample(1) },
      maxFloor                : { << >> } \cup { <<held>> : held \in Sample(4) },
      discretionAmount        : { << >> } \cup { <<held>> : held \in Sample(2) },
      orderQty                : { << >> } \cup { <<held>> : held \in Sample(4) },
      preventMatch            : { << >> } \cup { <<held>> : held \in Sample(3) },
      origClOrdId             : { << >> } \cup { <<held>> : held \in Sample(20) },
      leavesQty               : { << >> } \cup { <<held>> : held \in Sample(4) },
      lastShares              : { << >> } \cup { <<held>> : held \in Sample(4) },
      lastPx                  : { << >> } \cup { <<held>> : held \in Sample(8) },
      displayPrice            : { << >> } \cup { <<held>> : held \in Sample(8) },
      workingPrice            : { << >> } \cup { <<held>> : held \in Sample(8) },
      baseLiquidityIndicator  : { << >> } \cup { <<held>> : held \in Sample(1) },
      expireTime              : { << >> } \cup { <<held>> : held \in Sample(8) },
      secondaryOrderId        : { << >> } \cup { <<held>> : held \in Sample(8) },
      attributedQuote         : { << >> } \cup { <<held>> : held \in Sample(1) },
      extExecInst             : { << >> } \cup { <<held>> : held \in Sample(1) },
      echoText                : { << >> } \cup { <<held>> : held \in Sample(64) },
      stopPx                  : { << >> } \cup { <<held>> : held \in Sample(8) },
      routingInst             : { << >> } \cup { <<held>> : held \in Sample(4) },
      routStrategy            : { << >> } \cup { <<held>> : held \in Sample(6) },
      routeDeliveryMethod     : { << >> } \cup { <<held>> : held \in Sample(3) },
      exDestination           : { << >> } \cup { <<held>> : held \in Sample(1) } ]

EncodeOrderCancelledMessage(message) ==
    message.transactTime
        \o message.clOrdId
        \o message.cancelReason
        \o message.reserved1
        \o EncodeUIntBE(message.numberOfReturnBitfields, 1)
        \o (IF message.returnBitfield1 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield1[1], 1))
        \o (IF message.returnBitfield2 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield2[1], 1))
        \o (IF message.returnBitfield3 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield3[1], 1))
        \o (IF message.returnBitfield4 = << >> THEN << >> ELSE message.returnBitfield4[1])
        \o (IF message.returnBitfield5 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield5[1], 1))
        \o (IF message.returnBitfield6 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield6[1], 1))
        \o (IF message.returnBitfield7 = << >> THEN << >> ELSE message.returnBitfield7[1])
        \o (IF message.returnBitfield8 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield8[1], 1))
        \o (IF message.returnBitfield9 = << >> THEN << >> ELSE message.returnBitfield9[1])
        \o (IF message.returnBitfield10 = << >> THEN << >> ELSE message.returnBitfield10[1])
        \o (IF message.returnBitfield11 = << >> THEN << >> ELSE message.returnBitfield11[1])
        \o (IF message.returnBitfield12 = << >> THEN << >> ELSE message.returnBitfield12[1])
        \o (IF message.returnBitfield13 = << >> THEN << >> ELSE message.returnBitfield13[1])
        \o (IF message.returnBitfield14 = << >> THEN << >> ELSE message.returnBitfield14[1])
        \o (IF message.returnBitfield15 = << >> THEN << >> ELSE message.returnBitfield15[1])
        \o (IF message.returnBitfield16 = << >> THEN << >> ELSE message.returnBitfield16[1])
        \o (IF message.returnBitfield17 = << >> THEN << >> ELSE message.returnBitfield17[1])
        \o (IF message.side = << >> THEN << >> ELSE message.side[1])
        \o (IF message.pegDifference = << >> THEN << >> ELSE message.pegDifference[1])
        \o (IF message.price = << >> THEN << >> ELSE message.price[1])
        \o (IF message.execInst = << >> THEN << >> ELSE message.execInst[1])
        \o (IF message.ordType = << >> THEN << >> ELSE message.ordType[1])
        \o (IF message.timeInForce = << >> THEN << >> ELSE message.timeInForce[1])
        \o (IF message.minQty = << >> THEN << >> ELSE message.minQty[1])
        \o (IF message.maxRemovePct = << >> THEN << >> ELSE message.maxRemovePct[1])
        \o (IF message.symbol = << >> THEN << >> ELSE message.symbol[1])
        \o (IF message.symbolSfx = << >> THEN << >> ELSE message.symbolSfx[1])
        \o (IF message.capacity = << >> THEN << >> ELSE message.capacity[1])
        \o (IF message.account = << >> THEN << >> ELSE message.account[1])
        \o (IF message.clearingFirm = << >> THEN << >> ELSE message.clearingFirm[1])
        \o (IF message.clearingAccount = << >> THEN << >> ELSE message.clearingAccount[1])
        \o (IF message.displayIndicator = << >> THEN << >> ELSE message.displayIndicator[1])
        \o (IF message.maxFloor = << >> THEN << >> ELSE message.maxFloor[1])
        \o (IF message.discretionAmount = << >> THEN << >> ELSE message.discretionAmount[1])
        \o (IF message.orderQty = << >> THEN << >> ELSE message.orderQty[1])
        \o (IF message.preventMatch = << >> THEN << >> ELSE message.preventMatch[1])
        \o (IF message.origClOrdId = << >> THEN << >> ELSE message.origClOrdId[1])
        \o (IF message.leavesQty = << >> THEN << >> ELSE message.leavesQty[1])
        \o (IF message.lastShares = << >> THEN << >> ELSE message.lastShares[1])
        \o (IF message.lastPx = << >> THEN << >> ELSE message.lastPx[1])
        \o (IF message.displayPrice = << >> THEN << >> ELSE message.displayPrice[1])
        \o (IF message.workingPrice = << >> THEN << >> ELSE message.workingPrice[1])
        \o (IF message.baseLiquidityIndicator = << >> THEN << >> ELSE message.baseLiquidityIndicator[1])
        \o (IF message.expireTime = << >> THEN << >> ELSE message.expireTime[1])
        \o (IF message.secondaryOrderId = << >> THEN << >> ELSE message.secondaryOrderId[1])
        \o (IF message.attributedQuote = << >> THEN << >> ELSE message.attributedQuote[1])
        \o (IF message.extExecInst = << >> THEN << >> ELSE message.extExecInst[1])
        \o (IF message.echoText = << >> THEN << >> ELSE message.echoText[1])
        \o (IF message.stopPx = << >> THEN << >> ELSE message.stopPx[1])
        \o (IF message.routingInst = << >> THEN << >> ELSE message.routingInst[1])
        \o (IF message.routStrategy = << >> THEN << >> ELSE message.routStrategy[1])
        \o (IF message.routeDeliveryMethod = << >> THEN << >> ELSE message.routeDeliveryMethod[1])
        \o (IF message.exDestination = << >> THEN << >> ELSE message.exDestination[1])

DecodeOrderCancelledMessage(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(transactTime.rest, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET cancelReason == ReadBytes(clOrdId.rest, 1) IN IF ~cancelReason.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(cancelReason.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET numberOfReturnBitfields == ReadUIntBE(reserved1.rest, 1) IN IF ~numberOfReturnBitfields.ok THEN Fail ELSE
    LET returnBitfield1 == ReadWhen(numberOfReturnBitfields.value >= 1, ReadUIntLE(numberOfReturnBitfields.rest, 1), numberOfReturnBitfields.rest) IN IF ~returnBitfield1.ok THEN Fail ELSE
    LET returnBitfield2 == ReadWhen(numberOfReturnBitfields.value >= 2, ReadUIntLE(returnBitfield1.rest, 1), returnBitfield1.rest) IN IF ~returnBitfield2.ok THEN Fail ELSE
    LET returnBitfield3 == ReadWhen(numberOfReturnBitfields.value >= 3, ReadUIntLE(returnBitfield2.rest, 1), returnBitfield2.rest) IN IF ~returnBitfield3.ok THEN Fail ELSE
    LET returnBitfield4 == ReadWhen(numberOfReturnBitfields.value >= 4, ReadBytes(returnBitfield3.rest, 1), returnBitfield3.rest) IN IF ~returnBitfield4.ok THEN Fail ELSE
    LET returnBitfield5 == ReadWhen(numberOfReturnBitfields.value >= 5, ReadUIntLE(returnBitfield4.rest, 1), returnBitfield4.rest) IN IF ~returnBitfield5.ok THEN Fail ELSE
    LET returnBitfield6 == ReadWhen(numberOfReturnBitfields.value >= 6, ReadUIntLE(returnBitfield5.rest, 1), returnBitfield5.rest) IN IF ~returnBitfield6.ok THEN Fail ELSE
    LET returnBitfield7 == ReadWhen(numberOfReturnBitfields.value >= 7, ReadBytes(returnBitfield6.rest, 1), returnBitfield6.rest) IN IF ~returnBitfield7.ok THEN Fail ELSE
    LET returnBitfield8 == ReadWhen(numberOfReturnBitfields.value >= 8, ReadUIntLE(returnBitfield7.rest, 1), returnBitfield7.rest) IN IF ~returnBitfield8.ok THEN Fail ELSE
    LET returnBitfield9 == ReadWhen(numberOfReturnBitfields.value >= 9, ReadBytes(returnBitfield8.rest, 1), returnBitfield8.rest) IN IF ~returnBitfield9.ok THEN Fail ELSE
    LET returnBitfield10 == ReadWhen(numberOfReturnBitfields.value >= 10, ReadBytes(returnBitfield9.rest, 1), returnBitfield9.rest) IN IF ~returnBitfield10.ok THEN Fail ELSE
    LET returnBitfield11 == ReadWhen(numberOfReturnBitfields.value >= 11, ReadBytes(returnBitfield10.rest, 1), returnBitfield10.rest) IN IF ~returnBitfield11.ok THEN Fail ELSE
    LET returnBitfield12 == ReadWhen(numberOfReturnBitfields.value >= 12, ReadBytes(returnBitfield11.rest, 1), returnBitfield11.rest) IN IF ~returnBitfield12.ok THEN Fail ELSE
    LET returnBitfield13 == ReadWhen(numberOfReturnBitfields.value >= 13, ReadBytes(returnBitfield12.rest, 1), returnBitfield12.rest) IN IF ~returnBitfield13.ok THEN Fail ELSE
    LET returnBitfield14 == ReadWhen(numberOfReturnBitfields.value >= 14, ReadBytes(returnBitfield13.rest, 1), returnBitfield13.rest) IN IF ~returnBitfield14.ok THEN Fail ELSE
    LET returnBitfield15 == ReadWhen(numberOfReturnBitfields.value >= 15, ReadBytes(returnBitfield14.rest, 1), returnBitfield14.rest) IN IF ~returnBitfield15.ok THEN Fail ELSE
    LET returnBitfield16 == ReadWhen(numberOfReturnBitfields.value >= 16, ReadBytes(returnBitfield15.rest, 1), returnBitfield15.rest) IN IF ~returnBitfield16.ok THEN Fail ELSE
    LET returnBitfield17 == ReadWhen(numberOfReturnBitfields.value >= 17, ReadBytes(returnBitfield16.rest, 1), returnBitfield16.rest) IN IF ~returnBitfield17.ok THEN Fail ELSE
    LET side == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ returnBitfield1.value[1] % 2 > 0), ReadBytes(returnBitfield17.rest, 1), returnBitfield17.rest) IN IF ~side.ok THEN Fail ELSE
    LET pegDifference == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 2) % 2 > 0), ReadBytes(side.rest, 8), side.rest) IN IF ~pegDifference.ok THEN Fail ELSE
    LET price == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 4) % 2 > 0), ReadBytes(pegDifference.rest, 8), pegDifference.rest) IN IF ~price.ok THEN Fail ELSE
    LET execInst == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 8) % 2 > 0), ReadBytes(price.rest, 1), price.rest) IN IF ~execInst.ok THEN Fail ELSE
    LET ordType == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 16) % 2 > 0), ReadBytes(execInst.rest, 1), execInst.rest) IN IF ~ordType.ok THEN Fail ELSE
    LET timeInForce == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 32) % 2 > 0), ReadBytes(ordType.rest, 1), ordType.rest) IN IF ~timeInForce.ok THEN Fail ELSE
    LET minQty == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 64) % 2 > 0), ReadBytes(timeInForce.rest, 4), timeInForce.rest) IN IF ~minQty.ok THEN Fail ELSE
    LET maxRemovePct == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 128) % 2 > 0), ReadBytes(minQty.rest, 1), minQty.rest) IN IF ~maxRemovePct.ok THEN Fail ELSE
    LET symbol == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ returnBitfield2.value[1] % 2 > 0), ReadBytes(maxRemovePct.rest, 8), maxRemovePct.rest) IN IF ~symbol.ok THEN Fail ELSE
    LET symbolSfx == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ (returnBitfield2.value[1] \div 2) % 2 > 0), ReadBytes(symbol.rest, 8), symbol.rest) IN IF ~symbolSfx.ok THEN Fail ELSE
    LET capacity == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ (returnBitfield2.value[1] \div 64) % 2 > 0), ReadBytes(symbolSfx.rest, 1), symbolSfx.rest) IN IF ~capacity.ok THEN Fail ELSE
    LET account == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ returnBitfield3.value[1] % 2 > 0), ReadBytes(capacity.rest, 16), capacity.rest) IN IF ~account.ok THEN Fail ELSE
    LET clearingFirm == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 2) % 2 > 0), ReadBytes(account.rest, 4), account.rest) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET clearingAccount == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 4) % 2 > 0), ReadBytes(clearingFirm.rest, 4), clearingFirm.rest) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET displayIndicator == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 8) % 2 > 0), ReadBytes(clearingAccount.rest, 1), clearingAccount.rest) IN IF ~displayIndicator.ok THEN Fail ELSE
    LET maxFloor == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 16) % 2 > 0), ReadBytes(displayIndicator.rest, 4), displayIndicator.rest) IN IF ~maxFloor.ok THEN Fail ELSE
    LET discretionAmount == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 32) % 2 > 0), ReadBytes(maxFloor.rest, 2), maxFloor.rest) IN IF ~discretionAmount.ok THEN Fail ELSE
    LET orderQty == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 64) % 2 > 0), ReadBytes(discretionAmount.rest, 4), discretionAmount.rest) IN IF ~orderQty.ok THEN Fail ELSE
    LET preventMatch == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 128) % 2 > 0), ReadBytes(orderQty.rest, 3), orderQty.rest) IN IF ~preventMatch.ok THEN Fail ELSE
    LET origClOrdId == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ returnBitfield5.value[1] % 2 > 0), ReadBytes(preventMatch.rest, 20), preventMatch.rest) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET leavesQty == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 2) % 2 > 0), ReadBytes(origClOrdId.rest, 4), origClOrdId.rest) IN IF ~leavesQty.ok THEN Fail ELSE
    LET lastShares == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 4) % 2 > 0), ReadBytes(leavesQty.rest, 4), leavesQty.rest) IN IF ~lastShares.ok THEN Fail ELSE
    LET lastPx == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 8) % 2 > 0), ReadBytes(lastShares.rest, 8), lastShares.rest) IN IF ~lastPx.ok THEN Fail ELSE
    LET displayPrice == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 16) % 2 > 0), ReadBytes(lastPx.rest, 8), lastPx.rest) IN IF ~displayPrice.ok THEN Fail ELSE
    LET workingPrice == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 32) % 2 > 0), ReadBytes(displayPrice.rest, 8), displayPrice.rest) IN IF ~workingPrice.ok THEN Fail ELSE
    LET baseLiquidityIndicator == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 64) % 2 > 0), ReadBytes(workingPrice.rest, 1), workingPrice.rest) IN IF ~baseLiquidityIndicator.ok THEN Fail ELSE
    LET expireTime == ReadWhen(numberOfReturnBitfields.value >= 5 /\ (returnBitfield5.value # << >> /\ (returnBitfield5.value[1] \div 128) % 2 > 0), ReadBytes(baseLiquidityIndicator.rest, 8), baseLiquidityIndicator.rest) IN IF ~expireTime.ok THEN Fail ELSE
    LET secondaryOrderId == ReadWhen(numberOfReturnBitfields.value >= 6 /\ (returnBitfield6.value # << >> /\ returnBitfield6.value[1] % 2 > 0), ReadBytes(expireTime.rest, 8), expireTime.rest) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET attributedQuote == ReadWhen(numberOfReturnBitfields.value >= 6 /\ (returnBitfield6.value # << >> /\ (returnBitfield6.value[1] \div 8) % 2 > 0), ReadBytes(secondaryOrderId.rest, 1), secondaryOrderId.rest) IN IF ~attributedQuote.ok THEN Fail ELSE
    LET extExecInst == ReadWhen(numberOfReturnBitfields.value >= 6 /\ (returnBitfield6.value # << >> /\ (returnBitfield6.value[1] \div 16) % 2 > 0), ReadBytes(attributedQuote.rest, 1), attributedQuote.rest) IN IF ~extExecInst.ok THEN Fail ELSE
    LET echoText == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 2) % 2 > 0), ReadBytes(extExecInst.rest, 64), extExecInst.rest) IN IF ~echoText.ok THEN Fail ELSE
    LET stopPx == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 4) % 2 > 0), ReadBytes(echoText.rest, 8), echoText.rest) IN IF ~stopPx.ok THEN Fail ELSE
    LET routingInst == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 8) % 2 > 0), ReadBytes(stopPx.rest, 4), stopPx.rest) IN IF ~routingInst.ok THEN Fail ELSE
    LET routStrategy == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 16) % 2 > 0), ReadBytes(routingInst.rest, 6), routingInst.rest) IN IF ~routStrategy.ok THEN Fail ELSE
    LET routeDeliveryMethod == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 32) % 2 > 0), ReadBytes(routStrategy.rest, 3), routStrategy.rest) IN IF ~routeDeliveryMethod.ok THEN Fail ELSE
    LET exDestination == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 64) % 2 > 0), ReadBytes(routeDeliveryMethod.rest, 1), routeDeliveryMethod.rest) IN IF ~exDestination.ok THEN Fail ELSE
    Ok([ transactTime            |-> transactTime.value,
         clOrdId                 |-> clOrdId.value,
         cancelReason            |-> cancelReason.value,
         reserved1               |-> reserved1.value,
         numberOfReturnBitfields |-> numberOfReturnBitfields.value,
         returnBitfield1         |-> returnBitfield1.value,
         returnBitfield2         |-> returnBitfield2.value,
         returnBitfield3         |-> returnBitfield3.value,
         returnBitfield4         |-> returnBitfield4.value,
         returnBitfield5         |-> returnBitfield5.value,
         returnBitfield6         |-> returnBitfield6.value,
         returnBitfield7         |-> returnBitfield7.value,
         returnBitfield8         |-> returnBitfield8.value,
         returnBitfield9         |-> returnBitfield9.value,
         returnBitfield10        |-> returnBitfield10.value,
         returnBitfield11        |-> returnBitfield11.value,
         returnBitfield12        |-> returnBitfield12.value,
         returnBitfield13        |-> returnBitfield13.value,
         returnBitfield14        |-> returnBitfield14.value,
         returnBitfield15        |-> returnBitfield15.value,
         returnBitfield16        |-> returnBitfield16.value,
         returnBitfield17        |-> returnBitfield17.value,
         side                    |-> side.value,
         pegDifference           |-> pegDifference.value,
         price                   |-> price.value,
         execInst                |-> execInst.value,
         ordType                 |-> ordType.value,
         timeInForce             |-> timeInForce.value,
         minQty                  |-> minQty.value,
         maxRemovePct            |-> maxRemovePct.value,
         symbol                  |-> symbol.value,
         symbolSfx               |-> symbolSfx.value,
         capacity                |-> capacity.value,
         account                 |-> account.value,
         clearingFirm            |-> clearingFirm.value,
         clearingAccount         |-> clearingAccount.value,
         displayIndicator        |-> displayIndicator.value,
         maxFloor                |-> maxFloor.value,
         discretionAmount        |-> discretionAmount.value,
         orderQty                |-> orderQty.value,
         preventMatch            |-> preventMatch.value,
         origClOrdId             |-> origClOrdId.value,
         leavesQty               |-> leavesQty.value,
         lastShares              |-> lastShares.value,
         lastPx                  |-> lastPx.value,
         displayPrice            |-> displayPrice.value,
         workingPrice            |-> workingPrice.value,
         baseLiquidityIndicator  |-> baseLiquidityIndicator.value,
         expireTime              |-> expireTime.value,
         secondaryOrderId        |-> secondaryOrderId.value,
         attributedQuote         |-> attributedQuote.value,
         extExecInst             |-> extExecInst.value,
         echoText                |-> echoText.value,
         stopPx                  |-> stopPx.value,
         routingInst             |-> routingInst.value,
         routStrategy            |-> routStrategy.value,
         routeDeliveryMethod     |-> routeDeliveryMethod.value,
         exDestination           |-> exDestination.value ], exDestination.rest)

(* Order Cancelled Message with each field marked present by fields before it there exactly where they say *)
SettleOrderCancelledMessage(message) ==
    LET settled1 == [message EXCEPT !.returnBitfield1 = IF message.numberOfReturnBitfields >= 1 THEN (IF message.returnBitfield1 = << >> THEN <<0>> ELSE message.returnBitfield1) ELSE << >>]
        settled2 == [settled1 EXCEPT !.returnBitfield2 = IF settled1.numberOfReturnBitfields >= 2 THEN (IF settled1.returnBitfield2 = << >> THEN <<0>> ELSE settled1.returnBitfield2) ELSE << >>]
        settled3 == [settled2 EXCEPT !.returnBitfield3 = IF settled2.numberOfReturnBitfields >= 3 THEN (IF settled2.returnBitfield3 = << >> THEN <<0>> ELSE settled2.returnBitfield3) ELSE << >>]
        settled4 == [settled3 EXCEPT !.returnBitfield4 = IF settled3.numberOfReturnBitfields >= 4 THEN (IF settled3.returnBitfield4 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled3.returnBitfield4) ELSE << >>]
        settled5 == [settled4 EXCEPT !.returnBitfield5 = IF settled4.numberOfReturnBitfields >= 5 THEN (IF settled4.returnBitfield5 = << >> THEN <<0>> ELSE settled4.returnBitfield5) ELSE << >>]
        settled6 == [settled5 EXCEPT !.returnBitfield6 = IF settled5.numberOfReturnBitfields >= 6 THEN (IF settled5.returnBitfield6 = << >> THEN <<0>> ELSE settled5.returnBitfield6) ELSE << >>]
        settled7 == [settled6 EXCEPT !.returnBitfield7 = IF settled6.numberOfReturnBitfields >= 7 THEN (IF settled6.returnBitfield7 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled6.returnBitfield7) ELSE << >>]
        settled8 == [settled7 EXCEPT !.returnBitfield8 = IF settled7.numberOfReturnBitfields >= 8 THEN (IF settled7.returnBitfield8 = << >> THEN <<0>> ELSE settled7.returnBitfield8) ELSE << >>]
        settled9 == [settled8 EXCEPT !.returnBitfield9 = IF settled8.numberOfReturnBitfields >= 9 THEN (IF settled8.returnBitfield9 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled8.returnBitfield9) ELSE << >>]
        settled10 == [settled9 EXCEPT !.returnBitfield10 = IF settled9.numberOfReturnBitfields >= 10 THEN (IF settled9.returnBitfield10 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled9.returnBitfield10) ELSE << >>]
        settled11 == [settled10 EXCEPT !.returnBitfield11 = IF settled10.numberOfReturnBitfields >= 11 THEN (IF settled10.returnBitfield11 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled10.returnBitfield11) ELSE << >>]
        settled12 == [settled11 EXCEPT !.returnBitfield12 = IF settled11.numberOfReturnBitfields >= 12 THEN (IF settled11.returnBitfield12 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled11.returnBitfield12) ELSE << >>]
        settled13 == [settled12 EXCEPT !.returnBitfield13 = IF settled12.numberOfReturnBitfields >= 13 THEN (IF settled12.returnBitfield13 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled12.returnBitfield13) ELSE << >>]
        settled14 == [settled13 EXCEPT !.returnBitfield14 = IF settled13.numberOfReturnBitfields >= 14 THEN (IF settled13.returnBitfield14 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled13.returnBitfield14) ELSE << >>]
        settled15 == [settled14 EXCEPT !.returnBitfield15 = IF settled14.numberOfReturnBitfields >= 15 THEN (IF settled14.returnBitfield15 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled14.returnBitfield15) ELSE << >>]
        settled16 == [settled15 EXCEPT !.returnBitfield16 = IF settled15.numberOfReturnBitfields >= 16 THEN (IF settled15.returnBitfield16 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled15.returnBitfield16) ELSE << >>]
        settled17 == [settled16 EXCEPT !.returnBitfield17 = IF settled16.numberOfReturnBitfields >= 17 THEN (IF settled16.returnBitfield17 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled16.returnBitfield17) ELSE << >>]
        settled18 == [settled17 EXCEPT !.side = IF settled17.numberOfReturnBitfields >= 1 /\ (settled17.returnBitfield1 # << >> /\ settled17.returnBitfield1[1] % 2 > 0) THEN (IF settled17.side = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled17.side) ELSE << >>]
        settled19 == [settled18 EXCEPT !.pegDifference = IF settled18.numberOfReturnBitfields >= 1 /\ (settled18.returnBitfield1 # << >> /\ (settled18.returnBitfield1[1] \div 2) % 2 > 0) THEN (IF settled18.pegDifference = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled18.pegDifference) ELSE << >>]
        settled20 == [settled19 EXCEPT !.price = IF settled19.numberOfReturnBitfields >= 1 /\ (settled19.returnBitfield1 # << >> /\ (settled19.returnBitfield1[1] \div 4) % 2 > 0) THEN (IF settled19.price = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled19.price) ELSE << >>]
        settled21 == [settled20 EXCEPT !.execInst = IF settled20.numberOfReturnBitfields >= 1 /\ (settled20.returnBitfield1 # << >> /\ (settled20.returnBitfield1[1] \div 8) % 2 > 0) THEN (IF settled20.execInst = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled20.execInst) ELSE << >>]
        settled22 == [settled21 EXCEPT !.ordType = IF settled21.numberOfReturnBitfields >= 1 /\ (settled21.returnBitfield1 # << >> /\ (settled21.returnBitfield1[1] \div 16) % 2 > 0) THEN (IF settled21.ordType = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled21.ordType) ELSE << >>]
        settled23 == [settled22 EXCEPT !.timeInForce = IF settled22.numberOfReturnBitfields >= 1 /\ (settled22.returnBitfield1 # << >> /\ (settled22.returnBitfield1[1] \div 32) % 2 > 0) THEN (IF settled22.timeInForce = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled22.timeInForce) ELSE << >>]
        settled24 == [settled23 EXCEPT !.minQty = IF settled23.numberOfReturnBitfields >= 1 /\ (settled23.returnBitfield1 # << >> /\ (settled23.returnBitfield1[1] \div 64) % 2 > 0) THEN (IF settled23.minQty = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled23.minQty) ELSE << >>]
        settled25 == [settled24 EXCEPT !.maxRemovePct = IF settled24.numberOfReturnBitfields >= 1 /\ (settled24.returnBitfield1 # << >> /\ (settled24.returnBitfield1[1] \div 128) % 2 > 0) THEN (IF settled24.maxRemovePct = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled24.maxRemovePct) ELSE << >>]
        settled26 == [settled25 EXCEPT !.symbol = IF settled25.numberOfReturnBitfields >= 2 /\ (settled25.returnBitfield2 # << >> /\ settled25.returnBitfield2[1] % 2 > 0) THEN (IF settled25.symbol = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled25.symbol) ELSE << >>]
        settled27 == [settled26 EXCEPT !.symbolSfx = IF settled26.numberOfReturnBitfields >= 2 /\ (settled26.returnBitfield2 # << >> /\ (settled26.returnBitfield2[1] \div 2) % 2 > 0) THEN (IF settled26.symbolSfx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled26.symbolSfx) ELSE << >>]
        settled28 == [settled27 EXCEPT !.capacity = IF settled27.numberOfReturnBitfields >= 2 /\ (settled27.returnBitfield2 # << >> /\ (settled27.returnBitfield2[1] \div 64) % 2 > 0) THEN (IF settled27.capacity = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled27.capacity) ELSE << >>]
        settled29 == [settled28 EXCEPT !.account = IF settled28.numberOfReturnBitfields >= 3 /\ (settled28.returnBitfield3 # << >> /\ settled28.returnBitfield3[1] % 2 > 0) THEN (IF settled28.account = << >> THEN <<[i \in 1 .. 16 |-> 0]>> ELSE settled28.account) ELSE << >>]
        settled30 == [settled29 EXCEPT !.clearingFirm = IF settled29.numberOfReturnBitfields >= 3 /\ (settled29.returnBitfield3 # << >> /\ (settled29.returnBitfield3[1] \div 2) % 2 > 0) THEN (IF settled29.clearingFirm = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled29.clearingFirm) ELSE << >>]
        settled31 == [settled30 EXCEPT !.clearingAccount = IF settled30.numberOfReturnBitfields >= 3 /\ (settled30.returnBitfield3 # << >> /\ (settled30.returnBitfield3[1] \div 4) % 2 > 0) THEN (IF settled30.clearingAccount = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled30.clearingAccount) ELSE << >>]
        settled32 == [settled31 EXCEPT !.displayIndicator = IF settled31.numberOfReturnBitfields >= 3 /\ (settled31.returnBitfield3 # << >> /\ (settled31.returnBitfield3[1] \div 8) % 2 > 0) THEN (IF settled31.displayIndicator = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled31.displayIndicator) ELSE << >>]
        settled33 == [settled32 EXCEPT !.maxFloor = IF settled32.numberOfReturnBitfields >= 3 /\ (settled32.returnBitfield3 # << >> /\ (settled32.returnBitfield3[1] \div 16) % 2 > 0) THEN (IF settled32.maxFloor = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled32.maxFloor) ELSE << >>]
        settled34 == [settled33 EXCEPT !.discretionAmount = IF settled33.numberOfReturnBitfields >= 3 /\ (settled33.returnBitfield3 # << >> /\ (settled33.returnBitfield3[1] \div 32) % 2 > 0) THEN (IF settled33.discretionAmount = << >> THEN <<[i \in 1 .. 2 |-> 0]>> ELSE settled33.discretionAmount) ELSE << >>]
        settled35 == [settled34 EXCEPT !.orderQty = IF settled34.numberOfReturnBitfields >= 3 /\ (settled34.returnBitfield3 # << >> /\ (settled34.returnBitfield3[1] \div 64) % 2 > 0) THEN (IF settled34.orderQty = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled34.orderQty) ELSE << >>]
        settled36 == [settled35 EXCEPT !.preventMatch = IF settled35.numberOfReturnBitfields >= 3 /\ (settled35.returnBitfield3 # << >> /\ (settled35.returnBitfield3[1] \div 128) % 2 > 0) THEN (IF settled35.preventMatch = << >> THEN <<[i \in 1 .. 3 |-> 0]>> ELSE settled35.preventMatch) ELSE << >>]
        settled37 == [settled36 EXCEPT !.origClOrdId = IF settled36.numberOfReturnBitfields >= 5 /\ (settled36.returnBitfield5 # << >> /\ settled36.returnBitfield5[1] % 2 > 0) THEN (IF settled36.origClOrdId = << >> THEN <<[i \in 1 .. 20 |-> 0]>> ELSE settled36.origClOrdId) ELSE << >>]
        settled38 == [settled37 EXCEPT !.leavesQty = IF settled37.numberOfReturnBitfields >= 5 /\ (settled37.returnBitfield5 # << >> /\ (settled37.returnBitfield5[1] \div 2) % 2 > 0) THEN (IF settled37.leavesQty = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled37.leavesQty) ELSE << >>]
        settled39 == [settled38 EXCEPT !.lastShares = IF settled38.numberOfReturnBitfields >= 5 /\ (settled38.returnBitfield5 # << >> /\ (settled38.returnBitfield5[1] \div 4) % 2 > 0) THEN (IF settled38.lastShares = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled38.lastShares) ELSE << >>]
        settled40 == [settled39 EXCEPT !.lastPx = IF settled39.numberOfReturnBitfields >= 5 /\ (settled39.returnBitfield5 # << >> /\ (settled39.returnBitfield5[1] \div 8) % 2 > 0) THEN (IF settled39.lastPx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled39.lastPx) ELSE << >>]
        settled41 == [settled40 EXCEPT !.displayPrice = IF settled40.numberOfReturnBitfields >= 5 /\ (settled40.returnBitfield5 # << >> /\ (settled40.returnBitfield5[1] \div 16) % 2 > 0) THEN (IF settled40.displayPrice = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled40.displayPrice) ELSE << >>]
        settled42 == [settled41 EXCEPT !.workingPrice = IF settled41.numberOfReturnBitfields >= 5 /\ (settled41.returnBitfield5 # << >> /\ (settled41.returnBitfield5[1] \div 32) % 2 > 0) THEN (IF settled41.workingPrice = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled41.workingPrice) ELSE << >>]
        settled43 == [settled42 EXCEPT !.baseLiquidityIndicator = IF settled42.numberOfReturnBitfields >= 5 /\ (settled42.returnBitfield5 # << >> /\ (settled42.returnBitfield5[1] \div 64) % 2 > 0) THEN (IF settled42.baseLiquidityIndicator = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled42.baseLiquidityIndicator) ELSE << >>]
        settled44 == [settled43 EXCEPT !.expireTime = IF settled43.numberOfReturnBitfields >= 5 /\ (settled43.returnBitfield5 # << >> /\ (settled43.returnBitfield5[1] \div 128) % 2 > 0) THEN (IF settled43.expireTime = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled43.expireTime) ELSE << >>]
        settled45 == [settled44 EXCEPT !.secondaryOrderId = IF settled44.numberOfReturnBitfields >= 6 /\ (settled44.returnBitfield6 # << >> /\ settled44.returnBitfield6[1] % 2 > 0) THEN (IF settled44.secondaryOrderId = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled44.secondaryOrderId) ELSE << >>]
        settled46 == [settled45 EXCEPT !.attributedQuote = IF settled45.numberOfReturnBitfields >= 6 /\ (settled45.returnBitfield6 # << >> /\ (settled45.returnBitfield6[1] \div 8) % 2 > 0) THEN (IF settled45.attributedQuote = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled45.attributedQuote) ELSE << >>]
        settled47 == [settled46 EXCEPT !.extExecInst = IF settled46.numberOfReturnBitfields >= 6 /\ (settled46.returnBitfield6 # << >> /\ (settled46.returnBitfield6[1] \div 16) % 2 > 0) THEN (IF settled46.extExecInst = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled46.extExecInst) ELSE << >>]
        settled48 == [settled47 EXCEPT !.echoText = IF settled47.numberOfReturnBitfields >= 8 /\ (settled47.returnBitfield8 # << >> /\ (settled47.returnBitfield8[1] \div 2) % 2 > 0) THEN (IF settled47.echoText = << >> THEN <<[i \in 1 .. 64 |-> 0]>> ELSE settled47.echoText) ELSE << >>]
        settled49 == [settled48 EXCEPT !.stopPx = IF settled48.numberOfReturnBitfields >= 8 /\ (settled48.returnBitfield8 # << >> /\ (settled48.returnBitfield8[1] \div 4) % 2 > 0) THEN (IF settled48.stopPx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled48.stopPx) ELSE << >>]
        settled50 == [settled49 EXCEPT !.routingInst = IF settled49.numberOfReturnBitfields >= 8 /\ (settled49.returnBitfield8 # << >> /\ (settled49.returnBitfield8[1] \div 8) % 2 > 0) THEN (IF settled49.routingInst = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled49.routingInst) ELSE << >>]
        settled51 == [settled50 EXCEPT !.routStrategy = IF settled50.numberOfReturnBitfields >= 8 /\ (settled50.returnBitfield8 # << >> /\ (settled50.returnBitfield8[1] \div 16) % 2 > 0) THEN (IF settled50.routStrategy = << >> THEN <<[i \in 1 .. 6 |-> 0]>> ELSE settled50.routStrategy) ELSE << >>]
        settled52 == [settled51 EXCEPT !.routeDeliveryMethod = IF settled51.numberOfReturnBitfields >= 8 /\ (settled51.returnBitfield8 # << >> /\ (settled51.returnBitfield8[1] \div 32) % 2 > 0) THEN (IF settled51.routeDeliveryMethod = << >> THEN <<[i \in 1 .. 3 |-> 0]>> ELSE settled51.routeDeliveryMethod) ELSE << >>]
        settled53 == [settled52 EXCEPT !.exDestination = IF settled52.numberOfReturnBitfields >= 8 /\ (settled52.returnBitfield8 # << >> /\ (settled52.returnBitfield8[1] \div 64) % 2 > 0) THEN (IF settled52.exDestination = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled52.exDestination) ELSE << >>]
    IN  settled53

ZeroOrderCancelledMessage ==
    SettleOrderCancelledMessage([ transactTime            |-> [i \in 1 .. 8 |-> 0],
                                  clOrdId                 |-> [i \in 1 .. 20 |-> 0],
                                  cancelReason            |-> [i \in 1 .. 1 |-> 0],
                                  reserved1               |-> [i \in 1 .. 1 |-> 0],
                                  numberOfReturnBitfields |-> 0,
                                  returnBitfield1         |-> << >>,
                                  returnBitfield2         |-> << >>,
                                  returnBitfield3         |-> << >>,
                                  returnBitfield4         |-> << >>,
                                  returnBitfield5         |-> << >>,
                                  returnBitfield6         |-> << >>,
                                  returnBitfield7         |-> << >>,
                                  returnBitfield8         |-> << >>,
                                  returnBitfield9         |-> << >>,
                                  returnBitfield10        |-> << >>,
                                  returnBitfield11        |-> << >>,
                                  returnBitfield12        |-> << >>,
                                  returnBitfield13        |-> << >>,
                                  returnBitfield14        |-> << >>,
                                  returnBitfield15        |-> << >>,
                                  returnBitfield16        |-> << >>,
                                  returnBitfield17        |-> << >>,
                                  side                    |-> << >>,
                                  pegDifference           |-> << >>,
                                  price                   |-> << >>,
                                  execInst                |-> << >>,
                                  ordType                 |-> << >>,
                                  timeInForce             |-> << >>,
                                  minQty                  |-> << >>,
                                  maxRemovePct            |-> << >>,
                                  symbol                  |-> << >>,
                                  symbolSfx               |-> << >>,
                                  capacity                |-> << >>,
                                  account                 |-> << >>,
                                  clearingFirm            |-> << >>,
                                  clearingAccount         |-> << >>,
                                  displayIndicator        |-> << >>,
                                  maxFloor                |-> << >>,
                                  discretionAmount        |-> << >>,
                                  orderQty                |-> << >>,
                                  preventMatch            |-> << >>,
                                  origClOrdId             |-> << >>,
                                  leavesQty               |-> << >>,
                                  lastShares              |-> << >>,
                                  lastPx                  |-> << >>,
                                  displayPrice            |-> << >>,
                                  workingPrice            |-> << >>,
                                  baseLiquidityIndicator  |-> << >>,
                                  expireTime              |-> << >>,
                                  secondaryOrderId        |-> << >>,
                                  attributedQuote         |-> << >>,
                                  extExecInst             |-> << >>,
                                  echoText                |-> << >>,
                                  stopPx                  |-> << >>,
                                  routingInst             |-> << >>,
                                  routStrategy            |-> << >>,
                                  routeDeliveryMethod     |-> << >>,
                                  exDestination           |-> << >> ])

(* Order Cancelled Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelledMessage ==
    { ZeroOrderCancelledMessage }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.transactTime = one]) : one \in Sample(8) }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.clOrdId = one]) : one \in Sample(20) }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.cancelReason = one]) : one \in Sample(1) }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.reserved1 = one]) : one \in Sample(1) }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = one]) : one \in {0, 1, 255} }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 4, !.returnBitfield4 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 7, !.returnBitfield7 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 9, !.returnBitfield9 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 10, !.returnBitfield10 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 11, !.returnBitfield11 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 12, !.returnBitfield12 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 13, !.returnBitfield13 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 14, !.returnBitfield14 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield15 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 16, !.returnBitfield16 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 17, !.returnBitfield17 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<1>>, !.side = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<2>>, !.pegDifference = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<4>>, !.price = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<8>>, !.execInst = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<16>>, !.ordType = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<32>>, !.timeInForce = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<64>>, !.minQty = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<128>>, !.maxRemovePct = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<1>>, !.symbol = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<2>>, !.symbolSfx = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<64>>, !.capacity = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<1>>, !.account = one]) : one \in { <<held>> : held \in Sample(16) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<2>>, !.clearingFirm = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<4>>, !.clearingAccount = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<8>>, !.displayIndicator = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<16>>, !.maxFloor = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<32>>, !.discretionAmount = one]) : one \in { <<held>> : held \in Sample(2) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<64>>, !.orderQty = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<128>>, !.preventMatch = one]) : one \in { <<held>> : held \in Sample(3) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<1>>, !.origClOrdId = one]) : one \in { <<held>> : held \in Sample(20) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<2>>, !.leavesQty = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<4>>, !.lastShares = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<8>>, !.lastPx = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<16>>, !.displayPrice = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<32>>, !.workingPrice = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<64>>, !.baseLiquidityIndicator = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = <<128>>, !.expireTime = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = <<1>>, !.secondaryOrderId = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = <<8>>, !.attributedQuote = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = <<16>>, !.extExecInst = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<2>>, !.echoText = one]) : one \in { <<held>> : held \in Sample(64) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<4>>, !.stopPx = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<8>>, !.routingInst = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<16>>, !.routStrategy = one]) : one \in { <<held>> : held \in Sample(6) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<32>>, !.routeDeliveryMethod = one]) : one \in { <<held>> : held \in Sample(3) } }
        \cup { SettleOrderCancelledMessage([ZeroOrderCancelledMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<64>>, !.exDestination = one]) : one \in { <<held>> : held \in Sample(1) } }

(***************************************************************************)
(* Cancel Rejected Message                                                 *)
(***************************************************************************)

CancelRejectedMessage ==
    [ transactionTime         : Sample(8),
      clOrdId                 : Sample(20),
      cancelRejectReason      : Sample(1),
      text                    : Sample(60),
      reserved1               : Sample(1),
      numberOfReturnBitfields : 0 .. 255,
      returnBitfield1         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield2         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield3         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield4         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield5         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield6         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield7         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield8         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield9         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield10        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield11        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield12        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield13        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield14        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield15        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield16        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield17        : { << >> } \cup { <<held>> : held \in Sample(1) },
      side                    : { << >> } \cup { <<held>> : held \in Sample(1) },
      pegDifference           : { << >> } \cup { <<held>> : held \in Sample(8) },
      price                   : { << >> } \cup { <<held>> : held \in Sample(8) },
      execInst                : { << >> } \cup { <<held>> : held \in Sample(1) },
      ordType                 : { << >> } \cup { <<held>> : held \in Sample(1) },
      timeInForce             : { << >> } \cup { <<held>> : held \in Sample(1) },
      minQty                  : { << >> } \cup { <<held>> : held \in Sample(4) },
      maxRemovePct            : { << >> } \cup { <<held>> : held \in Sample(1) },
      symbol                  : { << >> } \cup { <<held>> : held \in Sample(8) },
      symbolSfx               : { << >> } \cup { <<held>> : held \in Sample(8) },
      capacity                : { << >> } \cup { <<held>> : held \in Sample(1) },
      echoText                : { << >> } \cup { <<held>> : held \in Sample(64) },
      stopPx                  : { << >> } \cup { <<held>> : held \in Sample(8) } ]

EncodeCancelRejectedMessage(message) ==
    message.transactionTime
        \o message.clOrdId
        \o message.cancelRejectReason
        \o message.text
        \o message.reserved1
        \o EncodeUIntBE(message.numberOfReturnBitfields, 1)
        \o (IF message.returnBitfield1 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield1[1], 1))
        \o (IF message.returnBitfield2 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield2[1], 1))
        \o (IF message.returnBitfield3 = << >> THEN << >> ELSE message.returnBitfield3[1])
        \o (IF message.returnBitfield4 = << >> THEN << >> ELSE message.returnBitfield4[1])
        \o (IF message.returnBitfield5 = << >> THEN << >> ELSE message.returnBitfield5[1])
        \o (IF message.returnBitfield6 = << >> THEN << >> ELSE message.returnBitfield6[1])
        \o (IF message.returnBitfield7 = << >> THEN << >> ELSE message.returnBitfield7[1])
        \o (IF message.returnBitfield8 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield8[1], 1))
        \o (IF message.returnBitfield9 = << >> THEN << >> ELSE message.returnBitfield9[1])
        \o (IF message.returnBitfield10 = << >> THEN << >> ELSE message.returnBitfield10[1])
        \o (IF message.returnBitfield11 = << >> THEN << >> ELSE message.returnBitfield11[1])
        \o (IF message.returnBitfield12 = << >> THEN << >> ELSE message.returnBitfield12[1])
        \o (IF message.returnBitfield13 = << >> THEN << >> ELSE message.returnBitfield13[1])
        \o (IF message.returnBitfield14 = << >> THEN << >> ELSE message.returnBitfield14[1])
        \o (IF message.returnBitfield15 = << >> THEN << >> ELSE message.returnBitfield15[1])
        \o (IF message.returnBitfield16 = << >> THEN << >> ELSE message.returnBitfield16[1])
        \o (IF message.returnBitfield17 = << >> THEN << >> ELSE message.returnBitfield17[1])
        \o (IF message.side = << >> THEN << >> ELSE message.side[1])
        \o (IF message.pegDifference = << >> THEN << >> ELSE message.pegDifference[1])
        \o (IF message.price = << >> THEN << >> ELSE message.price[1])
        \o (IF message.execInst = << >> THEN << >> ELSE message.execInst[1])
        \o (IF message.ordType = << >> THEN << >> ELSE message.ordType[1])
        \o (IF message.timeInForce = << >> THEN << >> ELSE message.timeInForce[1])
        \o (IF message.minQty = << >> THEN << >> ELSE message.minQty[1])
        \o (IF message.maxRemovePct = << >> THEN << >> ELSE message.maxRemovePct[1])
        \o (IF message.symbol = << >> THEN << >> ELSE message.symbol[1])
        \o (IF message.symbolSfx = << >> THEN << >> ELSE message.symbolSfx[1])
        \o (IF message.capacity = << >> THEN << >> ELSE message.capacity[1])
        \o (IF message.echoText = << >> THEN << >> ELSE message.echoText[1])
        \o (IF message.stopPx = << >> THEN << >> ELSE message.stopPx[1])

DecodeCancelRejectedMessage(bytes) ==
    LET transactionTime == ReadBytes(bytes, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(transactionTime.rest, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET cancelRejectReason == ReadBytes(clOrdId.rest, 1) IN IF ~cancelRejectReason.ok THEN Fail ELSE
    LET text == ReadBytes(cancelRejectReason.rest, 60) IN IF ~text.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(text.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET numberOfReturnBitfields == ReadUIntBE(reserved1.rest, 1) IN IF ~numberOfReturnBitfields.ok THEN Fail ELSE
    LET returnBitfield1 == ReadWhen(numberOfReturnBitfields.value >= 1, ReadUIntLE(numberOfReturnBitfields.rest, 1), numberOfReturnBitfields.rest) IN IF ~returnBitfield1.ok THEN Fail ELSE
    LET returnBitfield2 == ReadWhen(numberOfReturnBitfields.value >= 2, ReadUIntLE(returnBitfield1.rest, 1), returnBitfield1.rest) IN IF ~returnBitfield2.ok THEN Fail ELSE
    LET returnBitfield3 == ReadWhen(numberOfReturnBitfields.value >= 3, ReadBytes(returnBitfield2.rest, 1), returnBitfield2.rest) IN IF ~returnBitfield3.ok THEN Fail ELSE
    LET returnBitfield4 == ReadWhen(numberOfReturnBitfields.value >= 4, ReadBytes(returnBitfield3.rest, 1), returnBitfield3.rest) IN IF ~returnBitfield4.ok THEN Fail ELSE
    LET returnBitfield5 == ReadWhen(numberOfReturnBitfields.value >= 5, ReadBytes(returnBitfield4.rest, 1), returnBitfield4.rest) IN IF ~returnBitfield5.ok THEN Fail ELSE
    LET returnBitfield6 == ReadWhen(numberOfReturnBitfields.value >= 6, ReadBytes(returnBitfield5.rest, 1), returnBitfield5.rest) IN IF ~returnBitfield6.ok THEN Fail ELSE
    LET returnBitfield7 == ReadWhen(numberOfReturnBitfields.value >= 7, ReadBytes(returnBitfield6.rest, 1), returnBitfield6.rest) IN IF ~returnBitfield7.ok THEN Fail ELSE
    LET returnBitfield8 == ReadWhen(numberOfReturnBitfields.value >= 8, ReadUIntLE(returnBitfield7.rest, 1), returnBitfield7.rest) IN IF ~returnBitfield8.ok THEN Fail ELSE
    LET returnBitfield9 == ReadWhen(numberOfReturnBitfields.value >= 9, ReadBytes(returnBitfield8.rest, 1), returnBitfield8.rest) IN IF ~returnBitfield9.ok THEN Fail ELSE
    LET returnBitfield10 == ReadWhen(numberOfReturnBitfields.value >= 10, ReadBytes(returnBitfield9.rest, 1), returnBitfield9.rest) IN IF ~returnBitfield10.ok THEN Fail ELSE
    LET returnBitfield11 == ReadWhen(numberOfReturnBitfields.value >= 11, ReadBytes(returnBitfield10.rest, 1), returnBitfield10.rest) IN IF ~returnBitfield11.ok THEN Fail ELSE
    LET returnBitfield12 == ReadWhen(numberOfReturnBitfields.value >= 12, ReadBytes(returnBitfield11.rest, 1), returnBitfield11.rest) IN IF ~returnBitfield12.ok THEN Fail ELSE
    LET returnBitfield13 == ReadWhen(numberOfReturnBitfields.value >= 13, ReadBytes(returnBitfield12.rest, 1), returnBitfield12.rest) IN IF ~returnBitfield13.ok THEN Fail ELSE
    LET returnBitfield14 == ReadWhen(numberOfReturnBitfields.value >= 14, ReadBytes(returnBitfield13.rest, 1), returnBitfield13.rest) IN IF ~returnBitfield14.ok THEN Fail ELSE
    LET returnBitfield15 == ReadWhen(numberOfReturnBitfields.value >= 15, ReadBytes(returnBitfield14.rest, 1), returnBitfield14.rest) IN IF ~returnBitfield15.ok THEN Fail ELSE
    LET returnBitfield16 == ReadWhen(numberOfReturnBitfields.value >= 16, ReadBytes(returnBitfield15.rest, 1), returnBitfield15.rest) IN IF ~returnBitfield16.ok THEN Fail ELSE
    LET returnBitfield17 == ReadWhen(numberOfReturnBitfields.value >= 17, ReadBytes(returnBitfield16.rest, 1), returnBitfield16.rest) IN IF ~returnBitfield17.ok THEN Fail ELSE
    LET side == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ returnBitfield1.value[1] % 2 > 0), ReadBytes(returnBitfield17.rest, 1), returnBitfield17.rest) IN IF ~side.ok THEN Fail ELSE
    LET pegDifference == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 2) % 2 > 0), ReadBytes(side.rest, 8), side.rest) IN IF ~pegDifference.ok THEN Fail ELSE
    LET price == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 4) % 2 > 0), ReadBytes(pegDifference.rest, 8), pegDifference.rest) IN IF ~price.ok THEN Fail ELSE
    LET execInst == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 8) % 2 > 0), ReadBytes(price.rest, 1), price.rest) IN IF ~execInst.ok THEN Fail ELSE
    LET ordType == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 16) % 2 > 0), ReadBytes(execInst.rest, 1), execInst.rest) IN IF ~ordType.ok THEN Fail ELSE
    LET timeInForce == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 32) % 2 > 0), ReadBytes(ordType.rest, 1), ordType.rest) IN IF ~timeInForce.ok THEN Fail ELSE
    LET minQty == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 64) % 2 > 0), ReadBytes(timeInForce.rest, 4), timeInForce.rest) IN IF ~minQty.ok THEN Fail ELSE
    LET maxRemovePct == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 128) % 2 > 0), ReadBytes(minQty.rest, 1), minQty.rest) IN IF ~maxRemovePct.ok THEN Fail ELSE
    LET symbol == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ returnBitfield2.value[1] % 2 > 0), ReadBytes(maxRemovePct.rest, 8), maxRemovePct.rest) IN IF ~symbol.ok THEN Fail ELSE
    LET symbolSfx == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ (returnBitfield2.value[1] \div 2) % 2 > 0), ReadBytes(symbol.rest, 8), symbol.rest) IN IF ~symbolSfx.ok THEN Fail ELSE
    LET capacity == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ (returnBitfield2.value[1] \div 64) % 2 > 0), ReadBytes(symbolSfx.rest, 1), symbolSfx.rest) IN IF ~capacity.ok THEN Fail ELSE
    LET echoText == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 2) % 2 > 0), ReadBytes(capacity.rest, 64), capacity.rest) IN IF ~echoText.ok THEN Fail ELSE
    LET stopPx == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 4) % 2 > 0), ReadBytes(echoText.rest, 8), echoText.rest) IN IF ~stopPx.ok THEN Fail ELSE
    Ok([ transactionTime         |-> transactionTime.value,
         clOrdId                 |-> clOrdId.value,
         cancelRejectReason      |-> cancelRejectReason.value,
         text                    |-> text.value,
         reserved1               |-> reserved1.value,
         numberOfReturnBitfields |-> numberOfReturnBitfields.value,
         returnBitfield1         |-> returnBitfield1.value,
         returnBitfield2         |-> returnBitfield2.value,
         returnBitfield3         |-> returnBitfield3.value,
         returnBitfield4         |-> returnBitfield4.value,
         returnBitfield5         |-> returnBitfield5.value,
         returnBitfield6         |-> returnBitfield6.value,
         returnBitfield7         |-> returnBitfield7.value,
         returnBitfield8         |-> returnBitfield8.value,
         returnBitfield9         |-> returnBitfield9.value,
         returnBitfield10        |-> returnBitfield10.value,
         returnBitfield11        |-> returnBitfield11.value,
         returnBitfield12        |-> returnBitfield12.value,
         returnBitfield13        |-> returnBitfield13.value,
         returnBitfield14        |-> returnBitfield14.value,
         returnBitfield15        |-> returnBitfield15.value,
         returnBitfield16        |-> returnBitfield16.value,
         returnBitfield17        |-> returnBitfield17.value,
         side                    |-> side.value,
         pegDifference           |-> pegDifference.value,
         price                   |-> price.value,
         execInst                |-> execInst.value,
         ordType                 |-> ordType.value,
         timeInForce             |-> timeInForce.value,
         minQty                  |-> minQty.value,
         maxRemovePct            |-> maxRemovePct.value,
         symbol                  |-> symbol.value,
         symbolSfx               |-> symbolSfx.value,
         capacity                |-> capacity.value,
         echoText                |-> echoText.value,
         stopPx                  |-> stopPx.value ], stopPx.rest)

(* Cancel Rejected Message with each field marked present by fields before it there exactly where they say *)
SettleCancelRejectedMessage(message) ==
    LET settled1 == [message EXCEPT !.returnBitfield1 = IF message.numberOfReturnBitfields >= 1 THEN (IF message.returnBitfield1 = << >> THEN <<0>> ELSE message.returnBitfield1) ELSE << >>]
        settled2 == [settled1 EXCEPT !.returnBitfield2 = IF settled1.numberOfReturnBitfields >= 2 THEN (IF settled1.returnBitfield2 = << >> THEN <<0>> ELSE settled1.returnBitfield2) ELSE << >>]
        settled3 == [settled2 EXCEPT !.returnBitfield3 = IF settled2.numberOfReturnBitfields >= 3 THEN (IF settled2.returnBitfield3 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled2.returnBitfield3) ELSE << >>]
        settled4 == [settled3 EXCEPT !.returnBitfield4 = IF settled3.numberOfReturnBitfields >= 4 THEN (IF settled3.returnBitfield4 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled3.returnBitfield4) ELSE << >>]
        settled5 == [settled4 EXCEPT !.returnBitfield5 = IF settled4.numberOfReturnBitfields >= 5 THEN (IF settled4.returnBitfield5 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled4.returnBitfield5) ELSE << >>]
        settled6 == [settled5 EXCEPT !.returnBitfield6 = IF settled5.numberOfReturnBitfields >= 6 THEN (IF settled5.returnBitfield6 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled5.returnBitfield6) ELSE << >>]
        settled7 == [settled6 EXCEPT !.returnBitfield7 = IF settled6.numberOfReturnBitfields >= 7 THEN (IF settled6.returnBitfield7 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled6.returnBitfield7) ELSE << >>]
        settled8 == [settled7 EXCEPT !.returnBitfield8 = IF settled7.numberOfReturnBitfields >= 8 THEN (IF settled7.returnBitfield8 = << >> THEN <<0>> ELSE settled7.returnBitfield8) ELSE << >>]
        settled9 == [settled8 EXCEPT !.returnBitfield9 = IF settled8.numberOfReturnBitfields >= 9 THEN (IF settled8.returnBitfield9 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled8.returnBitfield9) ELSE << >>]
        settled10 == [settled9 EXCEPT !.returnBitfield10 = IF settled9.numberOfReturnBitfields >= 10 THEN (IF settled9.returnBitfield10 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled9.returnBitfield10) ELSE << >>]
        settled11 == [settled10 EXCEPT !.returnBitfield11 = IF settled10.numberOfReturnBitfields >= 11 THEN (IF settled10.returnBitfield11 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled10.returnBitfield11) ELSE << >>]
        settled12 == [settled11 EXCEPT !.returnBitfield12 = IF settled11.numberOfReturnBitfields >= 12 THEN (IF settled11.returnBitfield12 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled11.returnBitfield12) ELSE << >>]
        settled13 == [settled12 EXCEPT !.returnBitfield13 = IF settled12.numberOfReturnBitfields >= 13 THEN (IF settled12.returnBitfield13 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled12.returnBitfield13) ELSE << >>]
        settled14 == [settled13 EXCEPT !.returnBitfield14 = IF settled13.numberOfReturnBitfields >= 14 THEN (IF settled13.returnBitfield14 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled13.returnBitfield14) ELSE << >>]
        settled15 == [settled14 EXCEPT !.returnBitfield15 = IF settled14.numberOfReturnBitfields >= 15 THEN (IF settled14.returnBitfield15 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled14.returnBitfield15) ELSE << >>]
        settled16 == [settled15 EXCEPT !.returnBitfield16 = IF settled15.numberOfReturnBitfields >= 16 THEN (IF settled15.returnBitfield16 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled15.returnBitfield16) ELSE << >>]
        settled17 == [settled16 EXCEPT !.returnBitfield17 = IF settled16.numberOfReturnBitfields >= 17 THEN (IF settled16.returnBitfield17 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled16.returnBitfield17) ELSE << >>]
        settled18 == [settled17 EXCEPT !.side = IF settled17.numberOfReturnBitfields >= 1 /\ (settled17.returnBitfield1 # << >> /\ settled17.returnBitfield1[1] % 2 > 0) THEN (IF settled17.side = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled17.side) ELSE << >>]
        settled19 == [settled18 EXCEPT !.pegDifference = IF settled18.numberOfReturnBitfields >= 1 /\ (settled18.returnBitfield1 # << >> /\ (settled18.returnBitfield1[1] \div 2) % 2 > 0) THEN (IF settled18.pegDifference = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled18.pegDifference) ELSE << >>]
        settled20 == [settled19 EXCEPT !.price = IF settled19.numberOfReturnBitfields >= 1 /\ (settled19.returnBitfield1 # << >> /\ (settled19.returnBitfield1[1] \div 4) % 2 > 0) THEN (IF settled19.price = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled19.price) ELSE << >>]
        settled21 == [settled20 EXCEPT !.execInst = IF settled20.numberOfReturnBitfields >= 1 /\ (settled20.returnBitfield1 # << >> /\ (settled20.returnBitfield1[1] \div 8) % 2 > 0) THEN (IF settled20.execInst = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled20.execInst) ELSE << >>]
        settled22 == [settled21 EXCEPT !.ordType = IF settled21.numberOfReturnBitfields >= 1 /\ (settled21.returnBitfield1 # << >> /\ (settled21.returnBitfield1[1] \div 16) % 2 > 0) THEN (IF settled21.ordType = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled21.ordType) ELSE << >>]
        settled23 == [settled22 EXCEPT !.timeInForce = IF settled22.numberOfReturnBitfields >= 1 /\ (settled22.returnBitfield1 # << >> /\ (settled22.returnBitfield1[1] \div 32) % 2 > 0) THEN (IF settled22.timeInForce = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled22.timeInForce) ELSE << >>]
        settled24 == [settled23 EXCEPT !.minQty = IF settled23.numberOfReturnBitfields >= 1 /\ (settled23.returnBitfield1 # << >> /\ (settled23.returnBitfield1[1] \div 64) % 2 > 0) THEN (IF settled23.minQty = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled23.minQty) ELSE << >>]
        settled25 == [settled24 EXCEPT !.maxRemovePct = IF settled24.numberOfReturnBitfields >= 1 /\ (settled24.returnBitfield1 # << >> /\ (settled24.returnBitfield1[1] \div 128) % 2 > 0) THEN (IF settled24.maxRemovePct = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled24.maxRemovePct) ELSE << >>]
        settled26 == [settled25 EXCEPT !.symbol = IF settled25.numberOfReturnBitfields >= 2 /\ (settled25.returnBitfield2 # << >> /\ settled25.returnBitfield2[1] % 2 > 0) THEN (IF settled25.symbol = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled25.symbol) ELSE << >>]
        settled27 == [settled26 EXCEPT !.symbolSfx = IF settled26.numberOfReturnBitfields >= 2 /\ (settled26.returnBitfield2 # << >> /\ (settled26.returnBitfield2[1] \div 2) % 2 > 0) THEN (IF settled26.symbolSfx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled26.symbolSfx) ELSE << >>]
        settled28 == [settled27 EXCEPT !.capacity = IF settled27.numberOfReturnBitfields >= 2 /\ (settled27.returnBitfield2 # << >> /\ (settled27.returnBitfield2[1] \div 64) % 2 > 0) THEN (IF settled27.capacity = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled27.capacity) ELSE << >>]
        settled29 == [settled28 EXCEPT !.echoText = IF settled28.numberOfReturnBitfields >= 8 /\ (settled28.returnBitfield8 # << >> /\ (settled28.returnBitfield8[1] \div 2) % 2 > 0) THEN (IF settled28.echoText = << >> THEN <<[i \in 1 .. 64 |-> 0]>> ELSE settled28.echoText) ELSE << >>]
        settled30 == [settled29 EXCEPT !.stopPx = IF settled29.numberOfReturnBitfields >= 8 /\ (settled29.returnBitfield8 # << >> /\ (settled29.returnBitfield8[1] \div 4) % 2 > 0) THEN (IF settled29.stopPx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled29.stopPx) ELSE << >>]
    IN  settled30

ZeroCancelRejectedMessage ==
    SettleCancelRejectedMessage([ transactionTime         |-> [i \in 1 .. 8 |-> 0],
                                  clOrdId                 |-> [i \in 1 .. 20 |-> 0],
                                  cancelRejectReason      |-> [i \in 1 .. 1 |-> 0],
                                  text                    |-> [i \in 1 .. 60 |-> 0],
                                  reserved1               |-> [i \in 1 .. 1 |-> 0],
                                  numberOfReturnBitfields |-> 0,
                                  returnBitfield1         |-> << >>,
                                  returnBitfield2         |-> << >>,
                                  returnBitfield3         |-> << >>,
                                  returnBitfield4         |-> << >>,
                                  returnBitfield5         |-> << >>,
                                  returnBitfield6         |-> << >>,
                                  returnBitfield7         |-> << >>,
                                  returnBitfield8         |-> << >>,
                                  returnBitfield9         |-> << >>,
                                  returnBitfield10        |-> << >>,
                                  returnBitfield11        |-> << >>,
                                  returnBitfield12        |-> << >>,
                                  returnBitfield13        |-> << >>,
                                  returnBitfield14        |-> << >>,
                                  returnBitfield15        |-> << >>,
                                  returnBitfield16        |-> << >>,
                                  returnBitfield17        |-> << >>,
                                  side                    |-> << >>,
                                  pegDifference           |-> << >>,
                                  price                   |-> << >>,
                                  execInst                |-> << >>,
                                  ordType                 |-> << >>,
                                  timeInForce             |-> << >>,
                                  minQty                  |-> << >>,
                                  maxRemovePct            |-> << >>,
                                  symbol                  |-> << >>,
                                  symbolSfx               |-> << >>,
                                  capacity                |-> << >>,
                                  echoText                |-> << >>,
                                  stopPx                  |-> << >> ])

(* Cancel Rejected Message at zero, then each field in turn at the values it is checked at *)
CheckedCancelRejectedMessage ==
    { ZeroCancelRejectedMessage }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.transactionTime = one]) : one \in Sample(8) }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.clOrdId = one]) : one \in Sample(20) }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.cancelRejectReason = one]) : one \in Sample(1) }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.text = one]) : one \in Sample(60) }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.reserved1 = one]) : one \in Sample(1) }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = one]) : one \in {0, 1, 255} }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 4, !.returnBitfield4 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 7, !.returnBitfield7 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 9, !.returnBitfield9 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 10, !.returnBitfield10 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 11, !.returnBitfield11 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 12, !.returnBitfield12 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 13, !.returnBitfield13 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 14, !.returnBitfield14 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield15 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 16, !.returnBitfield16 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 17, !.returnBitfield17 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<1>>, !.side = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<2>>, !.pegDifference = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<4>>, !.price = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<8>>, !.execInst = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<16>>, !.ordType = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<32>>, !.timeInForce = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<64>>, !.minQty = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<128>>, !.maxRemovePct = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<1>>, !.symbol = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<2>>, !.symbolSfx = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<64>>, !.capacity = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<2>>, !.echoText = one]) : one \in { <<held>> : held \in Sample(64) } }
        \cup { SettleCancelRejectedMessage([ZeroCancelRejectedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<4>>, !.stopPx = one]) : one \in { <<held>> : held \in Sample(8) } }

(***************************************************************************)
(* Order Execution Message                                                 *)
(***************************************************************************)

OrderExecutionMessage ==
    [ transactionTime         : Sample(8),
      clOrdId                 : Sample(20),
      execId                  : Sample(8),
      lastShares              : Sample(4),
      lastPx                  : Sample(8),
      leavesQty               : Sample(4),
      baseLiquidityIndicator  : Sample(1),
      subLiquidityIndicator   : Sample(1),
      contraBroker            : Sample(4),
      reserved1               : Sample(1),
      numberOfReturnBitfields : 0 .. 255,
      returnBitfield1         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield2         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield3         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield4         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield5         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield6         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield7         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield8         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield9         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield10        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield11        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield12        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield13        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield14        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield15        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield16        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield17        : { << >> } \cup { <<held>> : held \in Sample(1) },
      side                    : { << >> } \cup { <<held>> : held \in Sample(1) },
      pegDifference           : { << >> } \cup { <<held>> : held \in Sample(8) },
      price                   : { << >> } \cup { <<held>> : held \in Sample(8) },
      execInst                : { << >> } \cup { <<held>> : held \in Sample(1) },
      ordType                 : { << >> } \cup { <<held>> : held \in Sample(1) },
      timeInForce             : { << >> } \cup { <<held>> : held \in Sample(1) },
      minQty                  : { << >> } \cup { <<held>> : held \in Sample(4) },
      maxRemovePct            : { << >> } \cup { <<held>> : held \in Sample(1) },
      symbol                  : { << >> } \cup { <<held>> : held \in Sample(8) },
      symbolSfx               : { << >> } \cup { <<held>> : held \in Sample(8) },
      capacity                : { << >> } \cup { <<held>> : held \in Sample(1) },
      account                 : { << >> } \cup { <<held>> : held \in Sample(16) },
      clearingFirm            : { << >> } \cup { <<held>> : held \in Sample(4) },
      clearingAccount         : { << >> } \cup { <<held>> : held \in Sample(4) },
      displayIndicator        : { << >> } \cup { <<held>> : held \in Sample(1) },
      maxFloor                : { << >> } \cup { <<held>> : held \in Sample(4) },
      discretionAmount        : { << >> } \cup { <<held>> : held \in Sample(2) },
      orderQty                : { << >> } \cup { <<held>> : held \in Sample(4) },
      preventMatch            : { << >> } \cup { <<held>> : held \in Sample(3) },
      attributedQuote         : { << >> } \cup { <<held>> : held \in Sample(1) },
      extExecInst             : { << >> } \cup { <<held>> : held \in Sample(1) },
      feeCode                 : { << >> } \cup { <<held>> : held \in Sample(2) },
      echoText                : { << >> } \cup { <<held>> : held \in Sample(64) },
      stopPx                  : { << >> } \cup { <<held>> : held \in Sample(8) },
      routingInst             : { << >> } \cup { <<held>> : held \in Sample(4) },
      routStrategy            : { << >> } \cup { <<held>> : held \in Sample(6) },
      routeDeliveryMethod     : { << >> } \cup { <<held>> : held \in Sample(3) },
      exDestination           : { << >> } \cup { <<held>> : held \in Sample(1) } ]

EncodeOrderExecutionMessage(message) ==
    message.transactionTime
        \o message.clOrdId
        \o message.execId
        \o message.lastShares
        \o message.lastPx
        \o message.leavesQty
        \o message.baseLiquidityIndicator
        \o message.subLiquidityIndicator
        \o message.contraBroker
        \o message.reserved1
        \o EncodeUIntBE(message.numberOfReturnBitfields, 1)
        \o (IF message.returnBitfield1 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield1[1], 1))
        \o (IF message.returnBitfield2 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield2[1], 1))
        \o (IF message.returnBitfield3 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield3[1], 1))
        \o (IF message.returnBitfield4 = << >> THEN << >> ELSE message.returnBitfield4[1])
        \o (IF message.returnBitfield5 = << >> THEN << >> ELSE message.returnBitfield5[1])
        \o (IF message.returnBitfield6 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield6[1], 1))
        \o (IF message.returnBitfield7 = << >> THEN << >> ELSE message.returnBitfield7[1])
        \o (IF message.returnBitfield8 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield8[1], 1))
        \o (IF message.returnBitfield9 = << >> THEN << >> ELSE message.returnBitfield9[1])
        \o (IF message.returnBitfield10 = << >> THEN << >> ELSE message.returnBitfield10[1])
        \o (IF message.returnBitfield11 = << >> THEN << >> ELSE message.returnBitfield11[1])
        \o (IF message.returnBitfield12 = << >> THEN << >> ELSE message.returnBitfield12[1])
        \o (IF message.returnBitfield13 = << >> THEN << >> ELSE message.returnBitfield13[1])
        \o (IF message.returnBitfield14 = << >> THEN << >> ELSE message.returnBitfield14[1])
        \o (IF message.returnBitfield15 = << >> THEN << >> ELSE message.returnBitfield15[1])
        \o (IF message.returnBitfield16 = << >> THEN << >> ELSE message.returnBitfield16[1])
        \o (IF message.returnBitfield17 = << >> THEN << >> ELSE message.returnBitfield17[1])
        \o (IF message.side = << >> THEN << >> ELSE message.side[1])
        \o (IF message.pegDifference = << >> THEN << >> ELSE message.pegDifference[1])
        \o (IF message.price = << >> THEN << >> ELSE message.price[1])
        \o (IF message.execInst = << >> THEN << >> ELSE message.execInst[1])
        \o (IF message.ordType = << >> THEN << >> ELSE message.ordType[1])
        \o (IF message.timeInForce = << >> THEN << >> ELSE message.timeInForce[1])
        \o (IF message.minQty = << >> THEN << >> ELSE message.minQty[1])
        \o (IF message.maxRemovePct = << >> THEN << >> ELSE message.maxRemovePct[1])
        \o (IF message.symbol = << >> THEN << >> ELSE message.symbol[1])
        \o (IF message.symbolSfx = << >> THEN << >> ELSE message.symbolSfx[1])
        \o (IF message.capacity = << >> THEN << >> ELSE message.capacity[1])
        \o (IF message.account = << >> THEN << >> ELSE message.account[1])
        \o (IF message.clearingFirm = << >> THEN << >> ELSE message.clearingFirm[1])
        \o (IF message.clearingAccount = << >> THEN << >> ELSE message.clearingAccount[1])
        \o (IF message.displayIndicator = << >> THEN << >> ELSE message.displayIndicator[1])
        \o (IF message.maxFloor = << >> THEN << >> ELSE message.maxFloor[1])
        \o (IF message.discretionAmount = << >> THEN << >> ELSE message.discretionAmount[1])
        \o (IF message.orderQty = << >> THEN << >> ELSE message.orderQty[1])
        \o (IF message.preventMatch = << >> THEN << >> ELSE message.preventMatch[1])
        \o (IF message.attributedQuote = << >> THEN << >> ELSE message.attributedQuote[1])
        \o (IF message.extExecInst = << >> THEN << >> ELSE message.extExecInst[1])
        \o (IF message.feeCode = << >> THEN << >> ELSE message.feeCode[1])
        \o (IF message.echoText = << >> THEN << >> ELSE message.echoText[1])
        \o (IF message.stopPx = << >> THEN << >> ELSE message.stopPx[1])
        \o (IF message.routingInst = << >> THEN << >> ELSE message.routingInst[1])
        \o (IF message.routStrategy = << >> THEN << >> ELSE message.routStrategy[1])
        \o (IF message.routeDeliveryMethod = << >> THEN << >> ELSE message.routeDeliveryMethod[1])
        \o (IF message.exDestination = << >> THEN << >> ELSE message.exDestination[1])

DecodeOrderExecutionMessage(bytes) ==
    LET transactionTime == ReadBytes(bytes, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(transactionTime.rest, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET execId == ReadBytes(clOrdId.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET lastShares == ReadBytes(execId.rest, 4) IN IF ~lastShares.ok THEN Fail ELSE
    LET lastPx == ReadBytes(lastShares.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(lastPx.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET baseLiquidityIndicator == ReadBytes(leavesQty.rest, 1) IN IF ~baseLiquidityIndicator.ok THEN Fail ELSE
    LET subLiquidityIndicator == ReadBytes(baseLiquidityIndicator.rest, 1) IN IF ~subLiquidityIndicator.ok THEN Fail ELSE
    LET contraBroker == ReadBytes(subLiquidityIndicator.rest, 4) IN IF ~contraBroker.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(contraBroker.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET numberOfReturnBitfields == ReadUIntBE(reserved1.rest, 1) IN IF ~numberOfReturnBitfields.ok THEN Fail ELSE
    LET returnBitfield1 == ReadWhen(numberOfReturnBitfields.value >= 1, ReadUIntLE(numberOfReturnBitfields.rest, 1), numberOfReturnBitfields.rest) IN IF ~returnBitfield1.ok THEN Fail ELSE
    LET returnBitfield2 == ReadWhen(numberOfReturnBitfields.value >= 2, ReadUIntLE(returnBitfield1.rest, 1), returnBitfield1.rest) IN IF ~returnBitfield2.ok THEN Fail ELSE
    LET returnBitfield3 == ReadWhen(numberOfReturnBitfields.value >= 3, ReadUIntLE(returnBitfield2.rest, 1), returnBitfield2.rest) IN IF ~returnBitfield3.ok THEN Fail ELSE
    LET returnBitfield4 == ReadWhen(numberOfReturnBitfields.value >= 4, ReadBytes(returnBitfield3.rest, 1), returnBitfield3.rest) IN IF ~returnBitfield4.ok THEN Fail ELSE
    LET returnBitfield5 == ReadWhen(numberOfReturnBitfields.value >= 5, ReadBytes(returnBitfield4.rest, 1), returnBitfield4.rest) IN IF ~returnBitfield5.ok THEN Fail ELSE
    LET returnBitfield6 == ReadWhen(numberOfReturnBitfields.value >= 6, ReadUIntLE(returnBitfield5.rest, 1), returnBitfield5.rest) IN IF ~returnBitfield6.ok THEN Fail ELSE
    LET returnBitfield7 == ReadWhen(numberOfReturnBitfields.value >= 7, ReadBytes(returnBitfield6.rest, 1), returnBitfield6.rest) IN IF ~returnBitfield7.ok THEN Fail ELSE
    LET returnBitfield8 == ReadWhen(numberOfReturnBitfields.value >= 8, ReadUIntLE(returnBitfield7.rest, 1), returnBitfield7.rest) IN IF ~returnBitfield8.ok THEN Fail ELSE
    LET returnBitfield9 == ReadWhen(numberOfReturnBitfields.value >= 9, ReadBytes(returnBitfield8.rest, 1), returnBitfield8.rest) IN IF ~returnBitfield9.ok THEN Fail ELSE
    LET returnBitfield10 == ReadWhen(numberOfReturnBitfields.value >= 10, ReadBytes(returnBitfield9.rest, 1), returnBitfield9.rest) IN IF ~returnBitfield10.ok THEN Fail ELSE
    LET returnBitfield11 == ReadWhen(numberOfReturnBitfields.value >= 11, ReadBytes(returnBitfield10.rest, 1), returnBitfield10.rest) IN IF ~returnBitfield11.ok THEN Fail ELSE
    LET returnBitfield12 == ReadWhen(numberOfReturnBitfields.value >= 12, ReadBytes(returnBitfield11.rest, 1), returnBitfield11.rest) IN IF ~returnBitfield12.ok THEN Fail ELSE
    LET returnBitfield13 == ReadWhen(numberOfReturnBitfields.value >= 13, ReadBytes(returnBitfield12.rest, 1), returnBitfield12.rest) IN IF ~returnBitfield13.ok THEN Fail ELSE
    LET returnBitfield14 == ReadWhen(numberOfReturnBitfields.value >= 14, ReadBytes(returnBitfield13.rest, 1), returnBitfield13.rest) IN IF ~returnBitfield14.ok THEN Fail ELSE
    LET returnBitfield15 == ReadWhen(numberOfReturnBitfields.value >= 15, ReadBytes(returnBitfield14.rest, 1), returnBitfield14.rest) IN IF ~returnBitfield15.ok THEN Fail ELSE
    LET returnBitfield16 == ReadWhen(numberOfReturnBitfields.value >= 16, ReadBytes(returnBitfield15.rest, 1), returnBitfield15.rest) IN IF ~returnBitfield16.ok THEN Fail ELSE
    LET returnBitfield17 == ReadWhen(numberOfReturnBitfields.value >= 17, ReadBytes(returnBitfield16.rest, 1), returnBitfield16.rest) IN IF ~returnBitfield17.ok THEN Fail ELSE
    LET side == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ returnBitfield1.value[1] % 2 > 0), ReadBytes(returnBitfield17.rest, 1), returnBitfield17.rest) IN IF ~side.ok THEN Fail ELSE
    LET pegDifference == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 2) % 2 > 0), ReadBytes(side.rest, 8), side.rest) IN IF ~pegDifference.ok THEN Fail ELSE
    LET price == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 4) % 2 > 0), ReadBytes(pegDifference.rest, 8), pegDifference.rest) IN IF ~price.ok THEN Fail ELSE
    LET execInst == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 8) % 2 > 0), ReadBytes(price.rest, 1), price.rest) IN IF ~execInst.ok THEN Fail ELSE
    LET ordType == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 16) % 2 > 0), ReadBytes(execInst.rest, 1), execInst.rest) IN IF ~ordType.ok THEN Fail ELSE
    LET timeInForce == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 32) % 2 > 0), ReadBytes(ordType.rest, 1), ordType.rest) IN IF ~timeInForce.ok THEN Fail ELSE
    LET minQty == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 64) % 2 > 0), ReadBytes(timeInForce.rest, 4), timeInForce.rest) IN IF ~minQty.ok THEN Fail ELSE
    LET maxRemovePct == ReadWhen(numberOfReturnBitfields.value >= 1 /\ (returnBitfield1.value # << >> /\ (returnBitfield1.value[1] \div 128) % 2 > 0), ReadBytes(minQty.rest, 1), minQty.rest) IN IF ~maxRemovePct.ok THEN Fail ELSE
    LET symbol == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ returnBitfield2.value[1] % 2 > 0), ReadBytes(maxRemovePct.rest, 8), maxRemovePct.rest) IN IF ~symbol.ok THEN Fail ELSE
    LET symbolSfx == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ (returnBitfield2.value[1] \div 2) % 2 > 0), ReadBytes(symbol.rest, 8), symbol.rest) IN IF ~symbolSfx.ok THEN Fail ELSE
    LET capacity == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ (returnBitfield2.value[1] \div 64) % 2 > 0), ReadBytes(symbolSfx.rest, 1), symbolSfx.rest) IN IF ~capacity.ok THEN Fail ELSE
    LET account == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ returnBitfield3.value[1] % 2 > 0), ReadBytes(capacity.rest, 16), capacity.rest) IN IF ~account.ok THEN Fail ELSE
    LET clearingFirm == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 2) % 2 > 0), ReadBytes(account.rest, 4), account.rest) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET clearingAccount == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 4) % 2 > 0), ReadBytes(clearingFirm.rest, 4), clearingFirm.rest) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET displayIndicator == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 8) % 2 > 0), ReadBytes(clearingAccount.rest, 1), clearingAccount.rest) IN IF ~displayIndicator.ok THEN Fail ELSE
    LET maxFloor == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 16) % 2 > 0), ReadBytes(displayIndicator.rest, 4), displayIndicator.rest) IN IF ~maxFloor.ok THEN Fail ELSE
    LET discretionAmount == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 32) % 2 > 0), ReadBytes(maxFloor.rest, 2), maxFloor.rest) IN IF ~discretionAmount.ok THEN Fail ELSE
    LET orderQty == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 64) % 2 > 0), ReadBytes(discretionAmount.rest, 4), discretionAmount.rest) IN IF ~orderQty.ok THEN Fail ELSE
    LET preventMatch == ReadWhen(numberOfReturnBitfields.value >= 3 /\ (returnBitfield3.value # << >> /\ (returnBitfield3.value[1] \div 128) % 2 > 0), ReadBytes(orderQty.rest, 3), orderQty.rest) IN IF ~preventMatch.ok THEN Fail ELSE
    LET attributedQuote == ReadWhen(numberOfReturnBitfields.value >= 6 /\ (returnBitfield6.value # << >> /\ (returnBitfield6.value[1] \div 8) % 2 > 0), ReadBytes(preventMatch.rest, 1), preventMatch.rest) IN IF ~attributedQuote.ok THEN Fail ELSE
    LET extExecInst == ReadWhen(numberOfReturnBitfields.value >= 6 /\ (returnBitfield6.value # << >> /\ (returnBitfield6.value[1] \div 16) % 2 > 0), ReadBytes(attributedQuote.rest, 1), attributedQuote.rest) IN IF ~extExecInst.ok THEN Fail ELSE
    LET feeCode == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ returnBitfield8.value[1] % 2 > 0), ReadBytes(extExecInst.rest, 2), extExecInst.rest) IN IF ~feeCode.ok THEN Fail ELSE
    LET echoText == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 2) % 2 > 0), ReadBytes(feeCode.rest, 64), feeCode.rest) IN IF ~echoText.ok THEN Fail ELSE
    LET stopPx == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 4) % 2 > 0), ReadBytes(echoText.rest, 8), echoText.rest) IN IF ~stopPx.ok THEN Fail ELSE
    LET routingInst == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 8) % 2 > 0), ReadBytes(stopPx.rest, 4), stopPx.rest) IN IF ~routingInst.ok THEN Fail ELSE
    LET routStrategy == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 16) % 2 > 0), ReadBytes(routingInst.rest, 6), routingInst.rest) IN IF ~routStrategy.ok THEN Fail ELSE
    LET routeDeliveryMethod == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 32) % 2 > 0), ReadBytes(routStrategy.rest, 3), routStrategy.rest) IN IF ~routeDeliveryMethod.ok THEN Fail ELSE
    LET exDestination == ReadWhen(numberOfReturnBitfields.value >= 8 /\ (returnBitfield8.value # << >> /\ (returnBitfield8.value[1] \div 64) % 2 > 0), ReadBytes(routeDeliveryMethod.rest, 1), routeDeliveryMethod.rest) IN IF ~exDestination.ok THEN Fail ELSE
    Ok([ transactionTime         |-> transactionTime.value,
         clOrdId                 |-> clOrdId.value,
         execId                  |-> execId.value,
         lastShares              |-> lastShares.value,
         lastPx                  |-> lastPx.value,
         leavesQty               |-> leavesQty.value,
         baseLiquidityIndicator  |-> baseLiquidityIndicator.value,
         subLiquidityIndicator   |-> subLiquidityIndicator.value,
         contraBroker            |-> contraBroker.value,
         reserved1               |-> reserved1.value,
         numberOfReturnBitfields |-> numberOfReturnBitfields.value,
         returnBitfield1         |-> returnBitfield1.value,
         returnBitfield2         |-> returnBitfield2.value,
         returnBitfield3         |-> returnBitfield3.value,
         returnBitfield4         |-> returnBitfield4.value,
         returnBitfield5         |-> returnBitfield5.value,
         returnBitfield6         |-> returnBitfield6.value,
         returnBitfield7         |-> returnBitfield7.value,
         returnBitfield8         |-> returnBitfield8.value,
         returnBitfield9         |-> returnBitfield9.value,
         returnBitfield10        |-> returnBitfield10.value,
         returnBitfield11        |-> returnBitfield11.value,
         returnBitfield12        |-> returnBitfield12.value,
         returnBitfield13        |-> returnBitfield13.value,
         returnBitfield14        |-> returnBitfield14.value,
         returnBitfield15        |-> returnBitfield15.value,
         returnBitfield16        |-> returnBitfield16.value,
         returnBitfield17        |-> returnBitfield17.value,
         side                    |-> side.value,
         pegDifference           |-> pegDifference.value,
         price                   |-> price.value,
         execInst                |-> execInst.value,
         ordType                 |-> ordType.value,
         timeInForce             |-> timeInForce.value,
         minQty                  |-> minQty.value,
         maxRemovePct            |-> maxRemovePct.value,
         symbol                  |-> symbol.value,
         symbolSfx               |-> symbolSfx.value,
         capacity                |-> capacity.value,
         account                 |-> account.value,
         clearingFirm            |-> clearingFirm.value,
         clearingAccount         |-> clearingAccount.value,
         displayIndicator        |-> displayIndicator.value,
         maxFloor                |-> maxFloor.value,
         discretionAmount        |-> discretionAmount.value,
         orderQty                |-> orderQty.value,
         preventMatch            |-> preventMatch.value,
         attributedQuote         |-> attributedQuote.value,
         extExecInst             |-> extExecInst.value,
         feeCode                 |-> feeCode.value,
         echoText                |-> echoText.value,
         stopPx                  |-> stopPx.value,
         routingInst             |-> routingInst.value,
         routStrategy            |-> routStrategy.value,
         routeDeliveryMethod     |-> routeDeliveryMethod.value,
         exDestination           |-> exDestination.value ], exDestination.rest)

(* Order Execution Message with each field marked present by fields before it there exactly where they say *)
SettleOrderExecutionMessage(message) ==
    LET settled1 == [message EXCEPT !.returnBitfield1 = IF message.numberOfReturnBitfields >= 1 THEN (IF message.returnBitfield1 = << >> THEN <<0>> ELSE message.returnBitfield1) ELSE << >>]
        settled2 == [settled1 EXCEPT !.returnBitfield2 = IF settled1.numberOfReturnBitfields >= 2 THEN (IF settled1.returnBitfield2 = << >> THEN <<0>> ELSE settled1.returnBitfield2) ELSE << >>]
        settled3 == [settled2 EXCEPT !.returnBitfield3 = IF settled2.numberOfReturnBitfields >= 3 THEN (IF settled2.returnBitfield3 = << >> THEN <<0>> ELSE settled2.returnBitfield3) ELSE << >>]
        settled4 == [settled3 EXCEPT !.returnBitfield4 = IF settled3.numberOfReturnBitfields >= 4 THEN (IF settled3.returnBitfield4 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled3.returnBitfield4) ELSE << >>]
        settled5 == [settled4 EXCEPT !.returnBitfield5 = IF settled4.numberOfReturnBitfields >= 5 THEN (IF settled4.returnBitfield5 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled4.returnBitfield5) ELSE << >>]
        settled6 == [settled5 EXCEPT !.returnBitfield6 = IF settled5.numberOfReturnBitfields >= 6 THEN (IF settled5.returnBitfield6 = << >> THEN <<0>> ELSE settled5.returnBitfield6) ELSE << >>]
        settled7 == [settled6 EXCEPT !.returnBitfield7 = IF settled6.numberOfReturnBitfields >= 7 THEN (IF settled6.returnBitfield7 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled6.returnBitfield7) ELSE << >>]
        settled8 == [settled7 EXCEPT !.returnBitfield8 = IF settled7.numberOfReturnBitfields >= 8 THEN (IF settled7.returnBitfield8 = << >> THEN <<0>> ELSE settled7.returnBitfield8) ELSE << >>]
        settled9 == [settled8 EXCEPT !.returnBitfield9 = IF settled8.numberOfReturnBitfields >= 9 THEN (IF settled8.returnBitfield9 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled8.returnBitfield9) ELSE << >>]
        settled10 == [settled9 EXCEPT !.returnBitfield10 = IF settled9.numberOfReturnBitfields >= 10 THEN (IF settled9.returnBitfield10 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled9.returnBitfield10) ELSE << >>]
        settled11 == [settled10 EXCEPT !.returnBitfield11 = IF settled10.numberOfReturnBitfields >= 11 THEN (IF settled10.returnBitfield11 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled10.returnBitfield11) ELSE << >>]
        settled12 == [settled11 EXCEPT !.returnBitfield12 = IF settled11.numberOfReturnBitfields >= 12 THEN (IF settled11.returnBitfield12 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled11.returnBitfield12) ELSE << >>]
        settled13 == [settled12 EXCEPT !.returnBitfield13 = IF settled12.numberOfReturnBitfields >= 13 THEN (IF settled12.returnBitfield13 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled12.returnBitfield13) ELSE << >>]
        settled14 == [settled13 EXCEPT !.returnBitfield14 = IF settled13.numberOfReturnBitfields >= 14 THEN (IF settled13.returnBitfield14 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled13.returnBitfield14) ELSE << >>]
        settled15 == [settled14 EXCEPT !.returnBitfield15 = IF settled14.numberOfReturnBitfields >= 15 THEN (IF settled14.returnBitfield15 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled14.returnBitfield15) ELSE << >>]
        settled16 == [settled15 EXCEPT !.returnBitfield16 = IF settled15.numberOfReturnBitfields >= 16 THEN (IF settled15.returnBitfield16 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled15.returnBitfield16) ELSE << >>]
        settled17 == [settled16 EXCEPT !.returnBitfield17 = IF settled16.numberOfReturnBitfields >= 17 THEN (IF settled16.returnBitfield17 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled16.returnBitfield17) ELSE << >>]
        settled18 == [settled17 EXCEPT !.side = IF settled17.numberOfReturnBitfields >= 1 /\ (settled17.returnBitfield1 # << >> /\ settled17.returnBitfield1[1] % 2 > 0) THEN (IF settled17.side = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled17.side) ELSE << >>]
        settled19 == [settled18 EXCEPT !.pegDifference = IF settled18.numberOfReturnBitfields >= 1 /\ (settled18.returnBitfield1 # << >> /\ (settled18.returnBitfield1[1] \div 2) % 2 > 0) THEN (IF settled18.pegDifference = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled18.pegDifference) ELSE << >>]
        settled20 == [settled19 EXCEPT !.price = IF settled19.numberOfReturnBitfields >= 1 /\ (settled19.returnBitfield1 # << >> /\ (settled19.returnBitfield1[1] \div 4) % 2 > 0) THEN (IF settled19.price = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled19.price) ELSE << >>]
        settled21 == [settled20 EXCEPT !.execInst = IF settled20.numberOfReturnBitfields >= 1 /\ (settled20.returnBitfield1 # << >> /\ (settled20.returnBitfield1[1] \div 8) % 2 > 0) THEN (IF settled20.execInst = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled20.execInst) ELSE << >>]
        settled22 == [settled21 EXCEPT !.ordType = IF settled21.numberOfReturnBitfields >= 1 /\ (settled21.returnBitfield1 # << >> /\ (settled21.returnBitfield1[1] \div 16) % 2 > 0) THEN (IF settled21.ordType = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled21.ordType) ELSE << >>]
        settled23 == [settled22 EXCEPT !.timeInForce = IF settled22.numberOfReturnBitfields >= 1 /\ (settled22.returnBitfield1 # << >> /\ (settled22.returnBitfield1[1] \div 32) % 2 > 0) THEN (IF settled22.timeInForce = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled22.timeInForce) ELSE << >>]
        settled24 == [settled23 EXCEPT !.minQty = IF settled23.numberOfReturnBitfields >= 1 /\ (settled23.returnBitfield1 # << >> /\ (settled23.returnBitfield1[1] \div 64) % 2 > 0) THEN (IF settled23.minQty = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled23.minQty) ELSE << >>]
        settled25 == [settled24 EXCEPT !.maxRemovePct = IF settled24.numberOfReturnBitfields >= 1 /\ (settled24.returnBitfield1 # << >> /\ (settled24.returnBitfield1[1] \div 128) % 2 > 0) THEN (IF settled24.maxRemovePct = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled24.maxRemovePct) ELSE << >>]
        settled26 == [settled25 EXCEPT !.symbol = IF settled25.numberOfReturnBitfields >= 2 /\ (settled25.returnBitfield2 # << >> /\ settled25.returnBitfield2[1] % 2 > 0) THEN (IF settled25.symbol = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled25.symbol) ELSE << >>]
        settled27 == [settled26 EXCEPT !.symbolSfx = IF settled26.numberOfReturnBitfields >= 2 /\ (settled26.returnBitfield2 # << >> /\ (settled26.returnBitfield2[1] \div 2) % 2 > 0) THEN (IF settled26.symbolSfx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled26.symbolSfx) ELSE << >>]
        settled28 == [settled27 EXCEPT !.capacity = IF settled27.numberOfReturnBitfields >= 2 /\ (settled27.returnBitfield2 # << >> /\ (settled27.returnBitfield2[1] \div 64) % 2 > 0) THEN (IF settled27.capacity = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled27.capacity) ELSE << >>]
        settled29 == [settled28 EXCEPT !.account = IF settled28.numberOfReturnBitfields >= 3 /\ (settled28.returnBitfield3 # << >> /\ settled28.returnBitfield3[1] % 2 > 0) THEN (IF settled28.account = << >> THEN <<[i \in 1 .. 16 |-> 0]>> ELSE settled28.account) ELSE << >>]
        settled30 == [settled29 EXCEPT !.clearingFirm = IF settled29.numberOfReturnBitfields >= 3 /\ (settled29.returnBitfield3 # << >> /\ (settled29.returnBitfield3[1] \div 2) % 2 > 0) THEN (IF settled29.clearingFirm = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled29.clearingFirm) ELSE << >>]
        settled31 == [settled30 EXCEPT !.clearingAccount = IF settled30.numberOfReturnBitfields >= 3 /\ (settled30.returnBitfield3 # << >> /\ (settled30.returnBitfield3[1] \div 4) % 2 > 0) THEN (IF settled30.clearingAccount = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled30.clearingAccount) ELSE << >>]
        settled32 == [settled31 EXCEPT !.displayIndicator = IF settled31.numberOfReturnBitfields >= 3 /\ (settled31.returnBitfield3 # << >> /\ (settled31.returnBitfield3[1] \div 8) % 2 > 0) THEN (IF settled31.displayIndicator = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled31.displayIndicator) ELSE << >>]
        settled33 == [settled32 EXCEPT !.maxFloor = IF settled32.numberOfReturnBitfields >= 3 /\ (settled32.returnBitfield3 # << >> /\ (settled32.returnBitfield3[1] \div 16) % 2 > 0) THEN (IF settled32.maxFloor = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled32.maxFloor) ELSE << >>]
        settled34 == [settled33 EXCEPT !.discretionAmount = IF settled33.numberOfReturnBitfields >= 3 /\ (settled33.returnBitfield3 # << >> /\ (settled33.returnBitfield3[1] \div 32) % 2 > 0) THEN (IF settled33.discretionAmount = << >> THEN <<[i \in 1 .. 2 |-> 0]>> ELSE settled33.discretionAmount) ELSE << >>]
        settled35 == [settled34 EXCEPT !.orderQty = IF settled34.numberOfReturnBitfields >= 3 /\ (settled34.returnBitfield3 # << >> /\ (settled34.returnBitfield3[1] \div 64) % 2 > 0) THEN (IF settled34.orderQty = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled34.orderQty) ELSE << >>]
        settled36 == [settled35 EXCEPT !.preventMatch = IF settled35.numberOfReturnBitfields >= 3 /\ (settled35.returnBitfield3 # << >> /\ (settled35.returnBitfield3[1] \div 128) % 2 > 0) THEN (IF settled35.preventMatch = << >> THEN <<[i \in 1 .. 3 |-> 0]>> ELSE settled35.preventMatch) ELSE << >>]
        settled37 == [settled36 EXCEPT !.attributedQuote = IF settled36.numberOfReturnBitfields >= 6 /\ (settled36.returnBitfield6 # << >> /\ (settled36.returnBitfield6[1] \div 8) % 2 > 0) THEN (IF settled36.attributedQuote = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled36.attributedQuote) ELSE << >>]
        settled38 == [settled37 EXCEPT !.extExecInst = IF settled37.numberOfReturnBitfields >= 6 /\ (settled37.returnBitfield6 # << >> /\ (settled37.returnBitfield6[1] \div 16) % 2 > 0) THEN (IF settled37.extExecInst = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled37.extExecInst) ELSE << >>]
        settled39 == [settled38 EXCEPT !.feeCode = IF settled38.numberOfReturnBitfields >= 8 /\ (settled38.returnBitfield8 # << >> /\ settled38.returnBitfield8[1] % 2 > 0) THEN (IF settled38.feeCode = << >> THEN <<[i \in 1 .. 2 |-> 0]>> ELSE settled38.feeCode) ELSE << >>]
        settled40 == [settled39 EXCEPT !.echoText = IF settled39.numberOfReturnBitfields >= 8 /\ (settled39.returnBitfield8 # << >> /\ (settled39.returnBitfield8[1] \div 2) % 2 > 0) THEN (IF settled39.echoText = << >> THEN <<[i \in 1 .. 64 |-> 0]>> ELSE settled39.echoText) ELSE << >>]
        settled41 == [settled40 EXCEPT !.stopPx = IF settled40.numberOfReturnBitfields >= 8 /\ (settled40.returnBitfield8 # << >> /\ (settled40.returnBitfield8[1] \div 4) % 2 > 0) THEN (IF settled40.stopPx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled40.stopPx) ELSE << >>]
        settled42 == [settled41 EXCEPT !.routingInst = IF settled41.numberOfReturnBitfields >= 8 /\ (settled41.returnBitfield8 # << >> /\ (settled41.returnBitfield8[1] \div 8) % 2 > 0) THEN (IF settled41.routingInst = << >> THEN <<[i \in 1 .. 4 |-> 0]>> ELSE settled41.routingInst) ELSE << >>]
        settled43 == [settled42 EXCEPT !.routStrategy = IF settled42.numberOfReturnBitfields >= 8 /\ (settled42.returnBitfield8 # << >> /\ (settled42.returnBitfield8[1] \div 16) % 2 > 0) THEN (IF settled42.routStrategy = << >> THEN <<[i \in 1 .. 6 |-> 0]>> ELSE settled42.routStrategy) ELSE << >>]
        settled44 == [settled43 EXCEPT !.routeDeliveryMethod = IF settled43.numberOfReturnBitfields >= 8 /\ (settled43.returnBitfield8 # << >> /\ (settled43.returnBitfield8[1] \div 32) % 2 > 0) THEN (IF settled43.routeDeliveryMethod = << >> THEN <<[i \in 1 .. 3 |-> 0]>> ELSE settled43.routeDeliveryMethod) ELSE << >>]
        settled45 == [settled44 EXCEPT !.exDestination = IF settled44.numberOfReturnBitfields >= 8 /\ (settled44.returnBitfield8 # << >> /\ (settled44.returnBitfield8[1] \div 64) % 2 > 0) THEN (IF settled44.exDestination = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled44.exDestination) ELSE << >>]
    IN  settled45

ZeroOrderExecutionMessage ==
    SettleOrderExecutionMessage([ transactionTime         |-> [i \in 1 .. 8 |-> 0],
                                  clOrdId                 |-> [i \in 1 .. 20 |-> 0],
                                  execId                  |-> [i \in 1 .. 8 |-> 0],
                                  lastShares              |-> [i \in 1 .. 4 |-> 0],
                                  lastPx                  |-> [i \in 1 .. 8 |-> 0],
                                  leavesQty               |-> [i \in 1 .. 4 |-> 0],
                                  baseLiquidityIndicator  |-> [i \in 1 .. 1 |-> 0],
                                  subLiquidityIndicator   |-> [i \in 1 .. 1 |-> 0],
                                  contraBroker            |-> [i \in 1 .. 4 |-> 0],
                                  reserved1               |-> [i \in 1 .. 1 |-> 0],
                                  numberOfReturnBitfields |-> 0,
                                  returnBitfield1         |-> << >>,
                                  returnBitfield2         |-> << >>,
                                  returnBitfield3         |-> << >>,
                                  returnBitfield4         |-> << >>,
                                  returnBitfield5         |-> << >>,
                                  returnBitfield6         |-> << >>,
                                  returnBitfield7         |-> << >>,
                                  returnBitfield8         |-> << >>,
                                  returnBitfield9         |-> << >>,
                                  returnBitfield10        |-> << >>,
                                  returnBitfield11        |-> << >>,
                                  returnBitfield12        |-> << >>,
                                  returnBitfield13        |-> << >>,
                                  returnBitfield14        |-> << >>,
                                  returnBitfield15        |-> << >>,
                                  returnBitfield16        |-> << >>,
                                  returnBitfield17        |-> << >>,
                                  side                    |-> << >>,
                                  pegDifference           |-> << >>,
                                  price                   |-> << >>,
                                  execInst                |-> << >>,
                                  ordType                 |-> << >>,
                                  timeInForce             |-> << >>,
                                  minQty                  |-> << >>,
                                  maxRemovePct            |-> << >>,
                                  symbol                  |-> << >>,
                                  symbolSfx               |-> << >>,
                                  capacity                |-> << >>,
                                  account                 |-> << >>,
                                  clearingFirm            |-> << >>,
                                  clearingAccount         |-> << >>,
                                  displayIndicator        |-> << >>,
                                  maxFloor                |-> << >>,
                                  discretionAmount        |-> << >>,
                                  orderQty                |-> << >>,
                                  preventMatch            |-> << >>,
                                  attributedQuote         |-> << >>,
                                  extExecInst             |-> << >>,
                                  feeCode                 |-> << >>,
                                  echoText                |-> << >>,
                                  stopPx                  |-> << >>,
                                  routingInst             |-> << >>,
                                  routStrategy            |-> << >>,
                                  routeDeliveryMethod     |-> << >>,
                                  exDestination           |-> << >> ])

(* Order Execution Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecutionMessage ==
    { ZeroOrderExecutionMessage }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.transactionTime = one]) : one \in Sample(8) }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.clOrdId = one]) : one \in Sample(20) }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.execId = one]) : one \in Sample(8) }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.lastShares = one]) : one \in Sample(4) }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.lastPx = one]) : one \in Sample(8) }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.leavesQty = one]) : one \in Sample(4) }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.baseLiquidityIndicator = one]) : one \in Sample(1) }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.subLiquidityIndicator = one]) : one \in Sample(1) }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.contraBroker = one]) : one \in Sample(4) }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.reserved1 = one]) : one \in Sample(1) }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = one]) : one \in {0, 1, 255} }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 4, !.returnBitfield4 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 7, !.returnBitfield7 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 9, !.returnBitfield9 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 10, !.returnBitfield10 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 11, !.returnBitfield11 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 12, !.returnBitfield12 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 13, !.returnBitfield13 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 14, !.returnBitfield14 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield15 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 16, !.returnBitfield16 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 17, !.returnBitfield17 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<1>>, !.side = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<2>>, !.pegDifference = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<4>>, !.price = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<8>>, !.execInst = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<16>>, !.ordType = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<32>>, !.timeInForce = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<64>>, !.minQty = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = <<128>>, !.maxRemovePct = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<1>>, !.symbol = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<2>>, !.symbolSfx = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<64>>, !.capacity = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<1>>, !.account = one]) : one \in { <<held>> : held \in Sample(16) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<2>>, !.clearingFirm = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<4>>, !.clearingAccount = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<8>>, !.displayIndicator = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<16>>, !.maxFloor = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<32>>, !.discretionAmount = one]) : one \in { <<held>> : held \in Sample(2) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<64>>, !.orderQty = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = <<128>>, !.preventMatch = one]) : one \in { <<held>> : held \in Sample(3) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = <<8>>, !.attributedQuote = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = <<16>>, !.extExecInst = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<1>>, !.feeCode = one]) : one \in { <<held>> : held \in Sample(2) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<2>>, !.echoText = one]) : one \in { <<held>> : held \in Sample(64) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<4>>, !.stopPx = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<8>>, !.routingInst = one]) : one \in { <<held>> : held \in Sample(4) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<16>>, !.routStrategy = one]) : one \in { <<held>> : held \in Sample(6) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<32>>, !.routeDeliveryMethod = one]) : one \in { <<held>> : held \in Sample(3) } }
        \cup { SettleOrderExecutionMessage([ZeroOrderExecutionMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = <<64>>, !.exDestination = one]) : one \in { <<held>> : held \in Sample(1) } }

(***************************************************************************)
(* Trade Cancel Or Correct Message                                         *)
(***************************************************************************)

TradeCancelOrCorrectMessage ==
    [ transactionTime         : Sample(8),
      clOrdId                 : Sample(20),
      orderId                 : Sample(8),
      execRefId               : Sample(8),
      side                    : Sample(1),
      baseLiquidityIndicator  : Sample(1),
      clearingFirm            : Sample(4),
      clearingAccount         : Sample(4),
      lastShares              : Sample(4),
      lastPx                  : Sample(8),
      correctedPrice          : Sample(8),
      origTime                : Sample(8),
      reserved1               : Sample(1),
      numberOfReturnBitfields : 0 .. 255,
      returnBitfield1         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield2         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield3         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield4         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield5         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield6         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield7         : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield8         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield9         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield10        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield11        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield12        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield13        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield14        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield15        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield16        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield17        : { << >> } \cup { <<held>> : held \in Sample(1) },
      symbol                  : { << >> } \cup { <<held>> : held \in Sample(8) },
      symbolSfx               : { << >> } \cup { <<held>> : held \in Sample(8) },
      capacity                : { << >> } \cup { <<held>> : held \in Sample(1) },
      subLiquidityIndicator   : { << >> } \cup { <<held>> : held \in Sample(1) } ]

EncodeTradeCancelOrCorrectMessage(message) ==
    message.transactionTime
        \o message.clOrdId
        \o message.orderId
        \o message.execRefId
        \o message.side
        \o message.baseLiquidityIndicator
        \o message.clearingFirm
        \o message.clearingAccount
        \o message.lastShares
        \o message.lastPx
        \o message.correctedPrice
        \o message.origTime
        \o message.reserved1
        \o EncodeUIntBE(message.numberOfReturnBitfields, 1)
        \o (IF message.returnBitfield1 = << >> THEN << >> ELSE message.returnBitfield1[1])
        \o (IF message.returnBitfield2 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield2[1], 1))
        \o (IF message.returnBitfield3 = << >> THEN << >> ELSE message.returnBitfield3[1])
        \o (IF message.returnBitfield4 = << >> THEN << >> ELSE message.returnBitfield4[1])
        \o (IF message.returnBitfield5 = << >> THEN << >> ELSE message.returnBitfield5[1])
        \o (IF message.returnBitfield6 = << >> THEN << >> ELSE message.returnBitfield6[1])
        \o (IF message.returnBitfield7 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield7[1], 1))
        \o (IF message.returnBitfield8 = << >> THEN << >> ELSE message.returnBitfield8[1])
        \o (IF message.returnBitfield9 = << >> THEN << >> ELSE message.returnBitfield9[1])
        \o (IF message.returnBitfield10 = << >> THEN << >> ELSE message.returnBitfield10[1])
        \o (IF message.returnBitfield11 = << >> THEN << >> ELSE message.returnBitfield11[1])
        \o (IF message.returnBitfield12 = << >> THEN << >> ELSE message.returnBitfield12[1])
        \o (IF message.returnBitfield13 = << >> THEN << >> ELSE message.returnBitfield13[1])
        \o (IF message.returnBitfield14 = << >> THEN << >> ELSE message.returnBitfield14[1])
        \o (IF message.returnBitfield15 = << >> THEN << >> ELSE message.returnBitfield15[1])
        \o (IF message.returnBitfield16 = << >> THEN << >> ELSE message.returnBitfield16[1])
        \o (IF message.returnBitfield17 = << >> THEN << >> ELSE message.returnBitfield17[1])
        \o (IF message.symbol = << >> THEN << >> ELSE message.symbol[1])
        \o (IF message.symbolSfx = << >> THEN << >> ELSE message.symbolSfx[1])
        \o (IF message.capacity = << >> THEN << >> ELSE message.capacity[1])
        \o (IF message.subLiquidityIndicator = << >> THEN << >> ELSE message.subLiquidityIndicator[1])

DecodeTradeCancelOrCorrectMessage(bytes) ==
    LET transactionTime == ReadBytes(bytes, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(transactionTime.rest, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET orderId == ReadBytes(clOrdId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET execRefId == ReadBytes(orderId.rest, 8) IN IF ~execRefId.ok THEN Fail ELSE
    LET side == ReadBytes(execRefId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET baseLiquidityIndicator == ReadBytes(side.rest, 1) IN IF ~baseLiquidityIndicator.ok THEN Fail ELSE
    LET clearingFirm == ReadBytes(baseLiquidityIndicator.rest, 4) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET clearingAccount == ReadBytes(clearingFirm.rest, 4) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET lastShares == ReadBytes(clearingAccount.rest, 4) IN IF ~lastShares.ok THEN Fail ELSE
    LET lastPx == ReadBytes(lastShares.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET correctedPrice == ReadBytes(lastPx.rest, 8) IN IF ~correctedPrice.ok THEN Fail ELSE
    LET origTime == ReadBytes(correctedPrice.rest, 8) IN IF ~origTime.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(origTime.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET numberOfReturnBitfields == ReadUIntBE(reserved1.rest, 1) IN IF ~numberOfReturnBitfields.ok THEN Fail ELSE
    LET returnBitfield1 == ReadWhen(numberOfReturnBitfields.value >= 1, ReadBytes(numberOfReturnBitfields.rest, 1), numberOfReturnBitfields.rest) IN IF ~returnBitfield1.ok THEN Fail ELSE
    LET returnBitfield2 == ReadWhen(numberOfReturnBitfields.value >= 2, ReadUIntLE(returnBitfield1.rest, 1), returnBitfield1.rest) IN IF ~returnBitfield2.ok THEN Fail ELSE
    LET returnBitfield3 == ReadWhen(numberOfReturnBitfields.value >= 3, ReadBytes(returnBitfield2.rest, 1), returnBitfield2.rest) IN IF ~returnBitfield3.ok THEN Fail ELSE
    LET returnBitfield4 == ReadWhen(numberOfReturnBitfields.value >= 4, ReadBytes(returnBitfield3.rest, 1), returnBitfield3.rest) IN IF ~returnBitfield4.ok THEN Fail ELSE
    LET returnBitfield5 == ReadWhen(numberOfReturnBitfields.value >= 5, ReadBytes(returnBitfield4.rest, 1), returnBitfield4.rest) IN IF ~returnBitfield5.ok THEN Fail ELSE
    LET returnBitfield6 == ReadWhen(numberOfReturnBitfields.value >= 6, ReadBytes(returnBitfield5.rest, 1), returnBitfield5.rest) IN IF ~returnBitfield6.ok THEN Fail ELSE
    LET returnBitfield7 == ReadWhen(numberOfReturnBitfields.value >= 7, ReadUIntLE(returnBitfield6.rest, 1), returnBitfield6.rest) IN IF ~returnBitfield7.ok THEN Fail ELSE
    LET returnBitfield8 == ReadWhen(numberOfReturnBitfields.value >= 8, ReadBytes(returnBitfield7.rest, 1), returnBitfield7.rest) IN IF ~returnBitfield8.ok THEN Fail ELSE
    LET returnBitfield9 == ReadWhen(numberOfReturnBitfields.value >= 9, ReadBytes(returnBitfield8.rest, 1), returnBitfield8.rest) IN IF ~returnBitfield9.ok THEN Fail ELSE
    LET returnBitfield10 == ReadWhen(numberOfReturnBitfields.value >= 10, ReadBytes(returnBitfield9.rest, 1), returnBitfield9.rest) IN IF ~returnBitfield10.ok THEN Fail ELSE
    LET returnBitfield11 == ReadWhen(numberOfReturnBitfields.value >= 11, ReadBytes(returnBitfield10.rest, 1), returnBitfield10.rest) IN IF ~returnBitfield11.ok THEN Fail ELSE
    LET returnBitfield12 == ReadWhen(numberOfReturnBitfields.value >= 12, ReadBytes(returnBitfield11.rest, 1), returnBitfield11.rest) IN IF ~returnBitfield12.ok THEN Fail ELSE
    LET returnBitfield13 == ReadWhen(numberOfReturnBitfields.value >= 13, ReadBytes(returnBitfield12.rest, 1), returnBitfield12.rest) IN IF ~returnBitfield13.ok THEN Fail ELSE
    LET returnBitfield14 == ReadWhen(numberOfReturnBitfields.value >= 14, ReadBytes(returnBitfield13.rest, 1), returnBitfield13.rest) IN IF ~returnBitfield14.ok THEN Fail ELSE
    LET returnBitfield15 == ReadWhen(numberOfReturnBitfields.value >= 15, ReadBytes(returnBitfield14.rest, 1), returnBitfield14.rest) IN IF ~returnBitfield15.ok THEN Fail ELSE
    LET returnBitfield16 == ReadWhen(numberOfReturnBitfields.value >= 16, ReadBytes(returnBitfield15.rest, 1), returnBitfield15.rest) IN IF ~returnBitfield16.ok THEN Fail ELSE
    LET returnBitfield17 == ReadWhen(numberOfReturnBitfields.value >= 17, ReadBytes(returnBitfield16.rest, 1), returnBitfield16.rest) IN IF ~returnBitfield17.ok THEN Fail ELSE
    LET symbol == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ returnBitfield2.value[1] % 2 > 0), ReadBytes(returnBitfield17.rest, 8), returnBitfield17.rest) IN IF ~symbol.ok THEN Fail ELSE
    LET symbolSfx == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ (returnBitfield2.value[1] \div 2) % 2 > 0), ReadBytes(symbol.rest, 8), symbol.rest) IN IF ~symbolSfx.ok THEN Fail ELSE
    LET capacity == ReadWhen(numberOfReturnBitfields.value >= 2 /\ (returnBitfield2.value # << >> /\ (returnBitfield2.value[1] \div 64) % 2 > 0), ReadBytes(symbolSfx.rest, 1), symbolSfx.rest) IN IF ~capacity.ok THEN Fail ELSE
    LET subLiquidityIndicator == ReadWhen(numberOfReturnBitfields.value >= 7 /\ (returnBitfield7.value # << >> /\ returnBitfield7.value[1] % 2 > 0), ReadBytes(capacity.rest, 1), capacity.rest) IN IF ~subLiquidityIndicator.ok THEN Fail ELSE
    Ok([ transactionTime         |-> transactionTime.value,
         clOrdId                 |-> clOrdId.value,
         orderId                 |-> orderId.value,
         execRefId               |-> execRefId.value,
         side                    |-> side.value,
         baseLiquidityIndicator  |-> baseLiquidityIndicator.value,
         clearingFirm            |-> clearingFirm.value,
         clearingAccount         |-> clearingAccount.value,
         lastShares              |-> lastShares.value,
         lastPx                  |-> lastPx.value,
         correctedPrice          |-> correctedPrice.value,
         origTime                |-> origTime.value,
         reserved1               |-> reserved1.value,
         numberOfReturnBitfields |-> numberOfReturnBitfields.value,
         returnBitfield1         |-> returnBitfield1.value,
         returnBitfield2         |-> returnBitfield2.value,
         returnBitfield3         |-> returnBitfield3.value,
         returnBitfield4         |-> returnBitfield4.value,
         returnBitfield5         |-> returnBitfield5.value,
         returnBitfield6         |-> returnBitfield6.value,
         returnBitfield7         |-> returnBitfield7.value,
         returnBitfield8         |-> returnBitfield8.value,
         returnBitfield9         |-> returnBitfield9.value,
         returnBitfield10        |-> returnBitfield10.value,
         returnBitfield11        |-> returnBitfield11.value,
         returnBitfield12        |-> returnBitfield12.value,
         returnBitfield13        |-> returnBitfield13.value,
         returnBitfield14        |-> returnBitfield14.value,
         returnBitfield15        |-> returnBitfield15.value,
         returnBitfield16        |-> returnBitfield16.value,
         returnBitfield17        |-> returnBitfield17.value,
         symbol                  |-> symbol.value,
         symbolSfx               |-> symbolSfx.value,
         capacity                |-> capacity.value,
         subLiquidityIndicator   |-> subLiquidityIndicator.value ], subLiquidityIndicator.rest)

(* Trade Cancel Or Correct Message with each field marked present by fields before it there exactly where they say *)
SettleTradeCancelOrCorrectMessage(message) ==
    LET settled1 == [message EXCEPT !.returnBitfield1 = IF message.numberOfReturnBitfields >= 1 THEN (IF message.returnBitfield1 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE message.returnBitfield1) ELSE << >>]
        settled2 == [settled1 EXCEPT !.returnBitfield2 = IF settled1.numberOfReturnBitfields >= 2 THEN (IF settled1.returnBitfield2 = << >> THEN <<0>> ELSE settled1.returnBitfield2) ELSE << >>]
        settled3 == [settled2 EXCEPT !.returnBitfield3 = IF settled2.numberOfReturnBitfields >= 3 THEN (IF settled2.returnBitfield3 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled2.returnBitfield3) ELSE << >>]
        settled4 == [settled3 EXCEPT !.returnBitfield4 = IF settled3.numberOfReturnBitfields >= 4 THEN (IF settled3.returnBitfield4 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled3.returnBitfield4) ELSE << >>]
        settled5 == [settled4 EXCEPT !.returnBitfield5 = IF settled4.numberOfReturnBitfields >= 5 THEN (IF settled4.returnBitfield5 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled4.returnBitfield5) ELSE << >>]
        settled6 == [settled5 EXCEPT !.returnBitfield6 = IF settled5.numberOfReturnBitfields >= 6 THEN (IF settled5.returnBitfield6 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled5.returnBitfield6) ELSE << >>]
        settled7 == [settled6 EXCEPT !.returnBitfield7 = IF settled6.numberOfReturnBitfields >= 7 THEN (IF settled6.returnBitfield7 = << >> THEN <<0>> ELSE settled6.returnBitfield7) ELSE << >>]
        settled8 == [settled7 EXCEPT !.returnBitfield8 = IF settled7.numberOfReturnBitfields >= 8 THEN (IF settled7.returnBitfield8 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled7.returnBitfield8) ELSE << >>]
        settled9 == [settled8 EXCEPT !.returnBitfield9 = IF settled8.numberOfReturnBitfields >= 9 THEN (IF settled8.returnBitfield9 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled8.returnBitfield9) ELSE << >>]
        settled10 == [settled9 EXCEPT !.returnBitfield10 = IF settled9.numberOfReturnBitfields >= 10 THEN (IF settled9.returnBitfield10 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled9.returnBitfield10) ELSE << >>]
        settled11 == [settled10 EXCEPT !.returnBitfield11 = IF settled10.numberOfReturnBitfields >= 11 THEN (IF settled10.returnBitfield11 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled10.returnBitfield11) ELSE << >>]
        settled12 == [settled11 EXCEPT !.returnBitfield12 = IF settled11.numberOfReturnBitfields >= 12 THEN (IF settled11.returnBitfield12 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled11.returnBitfield12) ELSE << >>]
        settled13 == [settled12 EXCEPT !.returnBitfield13 = IF settled12.numberOfReturnBitfields >= 13 THEN (IF settled12.returnBitfield13 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled12.returnBitfield13) ELSE << >>]
        settled14 == [settled13 EXCEPT !.returnBitfield14 = IF settled13.numberOfReturnBitfields >= 14 THEN (IF settled13.returnBitfield14 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled13.returnBitfield14) ELSE << >>]
        settled15 == [settled14 EXCEPT !.returnBitfield15 = IF settled14.numberOfReturnBitfields >= 15 THEN (IF settled14.returnBitfield15 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled14.returnBitfield15) ELSE << >>]
        settled16 == [settled15 EXCEPT !.returnBitfield16 = IF settled15.numberOfReturnBitfields >= 16 THEN (IF settled15.returnBitfield16 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled15.returnBitfield16) ELSE << >>]
        settled17 == [settled16 EXCEPT !.returnBitfield17 = IF settled16.numberOfReturnBitfields >= 17 THEN (IF settled16.returnBitfield17 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled16.returnBitfield17) ELSE << >>]
        settled18 == [settled17 EXCEPT !.symbol = IF settled17.numberOfReturnBitfields >= 2 /\ (settled17.returnBitfield2 # << >> /\ settled17.returnBitfield2[1] % 2 > 0) THEN (IF settled17.symbol = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled17.symbol) ELSE << >>]
        settled19 == [settled18 EXCEPT !.symbolSfx = IF settled18.numberOfReturnBitfields >= 2 /\ (settled18.returnBitfield2 # << >> /\ (settled18.returnBitfield2[1] \div 2) % 2 > 0) THEN (IF settled18.symbolSfx = << >> THEN <<[i \in 1 .. 8 |-> 0]>> ELSE settled18.symbolSfx) ELSE << >>]
        settled20 == [settled19 EXCEPT !.capacity = IF settled19.numberOfReturnBitfields >= 2 /\ (settled19.returnBitfield2 # << >> /\ (settled19.returnBitfield2[1] \div 64) % 2 > 0) THEN (IF settled19.capacity = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled19.capacity) ELSE << >>]
        settled21 == [settled20 EXCEPT !.subLiquidityIndicator = IF settled20.numberOfReturnBitfields >= 7 /\ (settled20.returnBitfield7 # << >> /\ settled20.returnBitfield7[1] % 2 > 0) THEN (IF settled20.subLiquidityIndicator = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled20.subLiquidityIndicator) ELSE << >>]
    IN  settled21

ZeroTradeCancelOrCorrectMessage ==
    SettleTradeCancelOrCorrectMessage([ transactionTime         |-> [i \in 1 .. 8 |-> 0],
                                        clOrdId                 |-> [i \in 1 .. 20 |-> 0],
                                        orderId                 |-> [i \in 1 .. 8 |-> 0],
                                        execRefId               |-> [i \in 1 .. 8 |-> 0],
                                        side                    |-> [i \in 1 .. 1 |-> 0],
                                        baseLiquidityIndicator  |-> [i \in 1 .. 1 |-> 0],
                                        clearingFirm            |-> [i \in 1 .. 4 |-> 0],
                                        clearingAccount         |-> [i \in 1 .. 4 |-> 0],
                                        lastShares              |-> [i \in 1 .. 4 |-> 0],
                                        lastPx                  |-> [i \in 1 .. 8 |-> 0],
                                        correctedPrice          |-> [i \in 1 .. 8 |-> 0],
                                        origTime                |-> [i \in 1 .. 8 |-> 0],
                                        reserved1               |-> [i \in 1 .. 1 |-> 0],
                                        numberOfReturnBitfields |-> 0,
                                        returnBitfield1         |-> << >>,
                                        returnBitfield2         |-> << >>,
                                        returnBitfield3         |-> << >>,
                                        returnBitfield4         |-> << >>,
                                        returnBitfield5         |-> << >>,
                                        returnBitfield6         |-> << >>,
                                        returnBitfield7         |-> << >>,
                                        returnBitfield8         |-> << >>,
                                        returnBitfield9         |-> << >>,
                                        returnBitfield10        |-> << >>,
                                        returnBitfield11        |-> << >>,
                                        returnBitfield12        |-> << >>,
                                        returnBitfield13        |-> << >>,
                                        returnBitfield14        |-> << >>,
                                        returnBitfield15        |-> << >>,
                                        returnBitfield16        |-> << >>,
                                        returnBitfield17        |-> << >>,
                                        symbol                  |-> << >>,
                                        symbolSfx               |-> << >>,
                                        capacity                |-> << >>,
                                        subLiquidityIndicator   |-> << >> ])

(* Trade Cancel Or Correct Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCancelOrCorrectMessage ==
    { ZeroTradeCancelOrCorrectMessage }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.transactionTime = one]) : one \in Sample(8) }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.clOrdId = one]) : one \in Sample(20) }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.orderId = one]) : one \in Sample(8) }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.execRefId = one]) : one \in Sample(8) }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.side = one]) : one \in Sample(1) }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.baseLiquidityIndicator = one]) : one \in Sample(1) }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.clearingFirm = one]) : one \in Sample(4) }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.clearingAccount = one]) : one \in Sample(4) }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.lastShares = one]) : one \in Sample(4) }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.lastPx = one]) : one \in Sample(8) }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.correctedPrice = one]) : one \in Sample(8) }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.origTime = one]) : one \in Sample(8) }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.reserved1 = one]) : one \in Sample(1) }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = one]) : one \in {0, 1, 255} }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = 4, !.returnBitfield4 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = 7, !.returnBitfield7 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = 9, !.returnBitfield9 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = 10, !.returnBitfield10 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = 11, !.returnBitfield11 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = 12, !.returnBitfield12 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = 13, !.returnBitfield13 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = 14, !.returnBitfield14 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield15 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = 16, !.returnBitfield16 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = 17, !.returnBitfield17 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<1>>, !.symbol = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<2>>, !.symbolSfx = one]) : one \in { <<held>> : held \in Sample(8) } }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = <<64>>, !.capacity = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettleTradeCancelOrCorrectMessage([ZeroTradeCancelOrCorrectMessage EXCEPT !.numberOfReturnBitfields = 7, !.returnBitfield7 = <<1>>, !.subLiquidityIndicator = one]) : one \in { <<held>> : held \in Sample(1) } }

(***************************************************************************)
(* Mass Cancel Acknowledgment Message: 33 bytes                            *)
(***************************************************************************)

MassCancelAcknowledgmentMessage ==
    [ transactionTime     : Sample(8),
      massCancelId        : Sample(20),
      cancelledOrderCount : Sample(4),
      reserved1           : Sample(1) ]

EncodeMassCancelAcknowledgmentMessage(message) ==
    message.transactionTime
        \o message.massCancelId
        \o message.cancelledOrderCount
        \o message.reserved1

DecodeMassCancelAcknowledgmentMessage(bytes) ==
    LET transactionTime == ReadBytes(bytes, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET massCancelId == ReadBytes(transactionTime.rest, 20) IN IF ~massCancelId.ok THEN Fail ELSE
    LET cancelledOrderCount == ReadBytes(massCancelId.rest, 4) IN IF ~cancelledOrderCount.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(cancelledOrderCount.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    Ok([ transactionTime     |-> transactionTime.value,
         massCancelId        |-> massCancelId.value,
         cancelledOrderCount |-> cancelledOrderCount.value,
         reserved1           |-> reserved1.value ], reserved1.rest)

ZeroMassCancelAcknowledgmentMessage ==
    [ transactionTime     |-> [i \in 1 .. 8 |-> 0],
      massCancelId        |-> [i \in 1 .. 20 |-> 0],
      cancelledOrderCount |-> [i \in 1 .. 4 |-> 0],
      reserved1           |-> [i \in 1 .. 1 |-> 0] ]

(* Mass Cancel Acknowledgment Message at zero, then each field in turn at the values it is checked at *)
CheckedMassCancelAcknowledgmentMessage ==
    { ZeroMassCancelAcknowledgmentMessage }
        \cup { [ZeroMassCancelAcknowledgmentMessage EXCEPT !.transactionTime = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelAcknowledgmentMessage EXCEPT !.massCancelId = one] : one \in Sample(20) }
        \cup { [ZeroMassCancelAcknowledgmentMessage EXCEPT !.cancelledOrderCount = one] : one \in Sample(4) }
        \cup { [ZeroMassCancelAcknowledgmentMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Purge Rejected Message                                                  *)
(***************************************************************************)

PurgeRejectedMessage ==
    [ transactionTime         : Sample(8),
      purgeRejectReason       : Sample(1),
      text                    : Sample(60),
      reserved1               : Sample(1),
      numberOfReturnBitfields : 0 .. 255,
      returnBitfield1         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield2         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield3         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield4         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield5         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield6         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield7         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield8         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield9         : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield10        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield11        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield12        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield13        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield14        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield15        : { << >> } \cup { <<held>> : held \in 0 .. 255 },
      returnBitfield16        : { << >> } \cup { <<held>> : held \in Sample(1) },
      returnBitfield17        : { << >> } \cup { <<held>> : held \in Sample(1) },
      massCancelId            : { << >> } \cup { <<held>> : held \in Sample(20) } ]

EncodePurgeRejectedMessage(message) ==
    message.transactionTime
        \o message.purgeRejectReason
        \o message.text
        \o message.reserved1
        \o EncodeUIntBE(message.numberOfReturnBitfields, 1)
        \o (IF message.returnBitfield1 = << >> THEN << >> ELSE message.returnBitfield1[1])
        \o (IF message.returnBitfield2 = << >> THEN << >> ELSE message.returnBitfield2[1])
        \o (IF message.returnBitfield3 = << >> THEN << >> ELSE message.returnBitfield3[1])
        \o (IF message.returnBitfield4 = << >> THEN << >> ELSE message.returnBitfield4[1])
        \o (IF message.returnBitfield5 = << >> THEN << >> ELSE message.returnBitfield5[1])
        \o (IF message.returnBitfield6 = << >> THEN << >> ELSE message.returnBitfield6[1])
        \o (IF message.returnBitfield7 = << >> THEN << >> ELSE message.returnBitfield7[1])
        \o (IF message.returnBitfield8 = << >> THEN << >> ELSE message.returnBitfield8[1])
        \o (IF message.returnBitfield9 = << >> THEN << >> ELSE message.returnBitfield9[1])
        \o (IF message.returnBitfield10 = << >> THEN << >> ELSE message.returnBitfield10[1])
        \o (IF message.returnBitfield11 = << >> THEN << >> ELSE message.returnBitfield11[1])
        \o (IF message.returnBitfield12 = << >> THEN << >> ELSE message.returnBitfield12[1])
        \o (IF message.returnBitfield13 = << >> THEN << >> ELSE message.returnBitfield13[1])
        \o (IF message.returnBitfield14 = << >> THEN << >> ELSE message.returnBitfield14[1])
        \o (IF message.returnBitfield15 = << >> THEN << >> ELSE EncodeUIntLE(message.returnBitfield15[1], 1))
        \o (IF message.returnBitfield16 = << >> THEN << >> ELSE message.returnBitfield16[1])
        \o (IF message.returnBitfield17 = << >> THEN << >> ELSE message.returnBitfield17[1])
        \o (IF message.massCancelId = << >> THEN << >> ELSE message.massCancelId[1])

DecodePurgeRejectedMessage(bytes) ==
    LET transactionTime == ReadBytes(bytes, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET purgeRejectReason == ReadBytes(transactionTime.rest, 1) IN IF ~purgeRejectReason.ok THEN Fail ELSE
    LET text == ReadBytes(purgeRejectReason.rest, 60) IN IF ~text.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(text.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET numberOfReturnBitfields == ReadUIntBE(reserved1.rest, 1) IN IF ~numberOfReturnBitfields.ok THEN Fail ELSE
    LET returnBitfield1 == ReadWhen(numberOfReturnBitfields.value >= 1, ReadBytes(numberOfReturnBitfields.rest, 1), numberOfReturnBitfields.rest) IN IF ~returnBitfield1.ok THEN Fail ELSE
    LET returnBitfield2 == ReadWhen(numberOfReturnBitfields.value >= 2, ReadBytes(returnBitfield1.rest, 1), returnBitfield1.rest) IN IF ~returnBitfield2.ok THEN Fail ELSE
    LET returnBitfield3 == ReadWhen(numberOfReturnBitfields.value >= 3, ReadBytes(returnBitfield2.rest, 1), returnBitfield2.rest) IN IF ~returnBitfield3.ok THEN Fail ELSE
    LET returnBitfield4 == ReadWhen(numberOfReturnBitfields.value >= 4, ReadBytes(returnBitfield3.rest, 1), returnBitfield3.rest) IN IF ~returnBitfield4.ok THEN Fail ELSE
    LET returnBitfield5 == ReadWhen(numberOfReturnBitfields.value >= 5, ReadBytes(returnBitfield4.rest, 1), returnBitfield4.rest) IN IF ~returnBitfield5.ok THEN Fail ELSE
    LET returnBitfield6 == ReadWhen(numberOfReturnBitfields.value >= 6, ReadBytes(returnBitfield5.rest, 1), returnBitfield5.rest) IN IF ~returnBitfield6.ok THEN Fail ELSE
    LET returnBitfield7 == ReadWhen(numberOfReturnBitfields.value >= 7, ReadBytes(returnBitfield6.rest, 1), returnBitfield6.rest) IN IF ~returnBitfield7.ok THEN Fail ELSE
    LET returnBitfield8 == ReadWhen(numberOfReturnBitfields.value >= 8, ReadBytes(returnBitfield7.rest, 1), returnBitfield7.rest) IN IF ~returnBitfield8.ok THEN Fail ELSE
    LET returnBitfield9 == ReadWhen(numberOfReturnBitfields.value >= 9, ReadBytes(returnBitfield8.rest, 1), returnBitfield8.rest) IN IF ~returnBitfield9.ok THEN Fail ELSE
    LET returnBitfield10 == ReadWhen(numberOfReturnBitfields.value >= 10, ReadBytes(returnBitfield9.rest, 1), returnBitfield9.rest) IN IF ~returnBitfield10.ok THEN Fail ELSE
    LET returnBitfield11 == ReadWhen(numberOfReturnBitfields.value >= 11, ReadBytes(returnBitfield10.rest, 1), returnBitfield10.rest) IN IF ~returnBitfield11.ok THEN Fail ELSE
    LET returnBitfield12 == ReadWhen(numberOfReturnBitfields.value >= 12, ReadBytes(returnBitfield11.rest, 1), returnBitfield11.rest) IN IF ~returnBitfield12.ok THEN Fail ELSE
    LET returnBitfield13 == ReadWhen(numberOfReturnBitfields.value >= 13, ReadBytes(returnBitfield12.rest, 1), returnBitfield12.rest) IN IF ~returnBitfield13.ok THEN Fail ELSE
    LET returnBitfield14 == ReadWhen(numberOfReturnBitfields.value >= 14, ReadBytes(returnBitfield13.rest, 1), returnBitfield13.rest) IN IF ~returnBitfield14.ok THEN Fail ELSE
    LET returnBitfield15 == ReadWhen(numberOfReturnBitfields.value >= 15, ReadUIntLE(returnBitfield14.rest, 1), returnBitfield14.rest) IN IF ~returnBitfield15.ok THEN Fail ELSE
    LET returnBitfield16 == ReadWhen(numberOfReturnBitfields.value >= 16, ReadBytes(returnBitfield15.rest, 1), returnBitfield15.rest) IN IF ~returnBitfield16.ok THEN Fail ELSE
    LET returnBitfield17 == ReadWhen(numberOfReturnBitfields.value >= 17, ReadBytes(returnBitfield16.rest, 1), returnBitfield16.rest) IN IF ~returnBitfield17.ok THEN Fail ELSE
    LET massCancelId == ReadWhen(numberOfReturnBitfields.value >= 15 /\ (returnBitfield15.value # << >> /\ (returnBitfield15.value[1] \div 8) % 2 > 0), ReadBytes(returnBitfield17.rest, 20), returnBitfield17.rest) IN IF ~massCancelId.ok THEN Fail ELSE
    Ok([ transactionTime         |-> transactionTime.value,
         purgeRejectReason       |-> purgeRejectReason.value,
         text                    |-> text.value,
         reserved1               |-> reserved1.value,
         numberOfReturnBitfields |-> numberOfReturnBitfields.value,
         returnBitfield1         |-> returnBitfield1.value,
         returnBitfield2         |-> returnBitfield2.value,
         returnBitfield3         |-> returnBitfield3.value,
         returnBitfield4         |-> returnBitfield4.value,
         returnBitfield5         |-> returnBitfield5.value,
         returnBitfield6         |-> returnBitfield6.value,
         returnBitfield7         |-> returnBitfield7.value,
         returnBitfield8         |-> returnBitfield8.value,
         returnBitfield9         |-> returnBitfield9.value,
         returnBitfield10        |-> returnBitfield10.value,
         returnBitfield11        |-> returnBitfield11.value,
         returnBitfield12        |-> returnBitfield12.value,
         returnBitfield13        |-> returnBitfield13.value,
         returnBitfield14        |-> returnBitfield14.value,
         returnBitfield15        |-> returnBitfield15.value,
         returnBitfield16        |-> returnBitfield16.value,
         returnBitfield17        |-> returnBitfield17.value,
         massCancelId            |-> massCancelId.value ], massCancelId.rest)

(* Purge Rejected Message with each field marked present by fields before it there exactly where they say *)
SettlePurgeRejectedMessage(message) ==
    LET settled1 == [message EXCEPT !.returnBitfield1 = IF message.numberOfReturnBitfields >= 1 THEN (IF message.returnBitfield1 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE message.returnBitfield1) ELSE << >>]
        settled2 == [settled1 EXCEPT !.returnBitfield2 = IF settled1.numberOfReturnBitfields >= 2 THEN (IF settled1.returnBitfield2 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled1.returnBitfield2) ELSE << >>]
        settled3 == [settled2 EXCEPT !.returnBitfield3 = IF settled2.numberOfReturnBitfields >= 3 THEN (IF settled2.returnBitfield3 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled2.returnBitfield3) ELSE << >>]
        settled4 == [settled3 EXCEPT !.returnBitfield4 = IF settled3.numberOfReturnBitfields >= 4 THEN (IF settled3.returnBitfield4 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled3.returnBitfield4) ELSE << >>]
        settled5 == [settled4 EXCEPT !.returnBitfield5 = IF settled4.numberOfReturnBitfields >= 5 THEN (IF settled4.returnBitfield5 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled4.returnBitfield5) ELSE << >>]
        settled6 == [settled5 EXCEPT !.returnBitfield6 = IF settled5.numberOfReturnBitfields >= 6 THEN (IF settled5.returnBitfield6 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled5.returnBitfield6) ELSE << >>]
        settled7 == [settled6 EXCEPT !.returnBitfield7 = IF settled6.numberOfReturnBitfields >= 7 THEN (IF settled6.returnBitfield7 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled6.returnBitfield7) ELSE << >>]
        settled8 == [settled7 EXCEPT !.returnBitfield8 = IF settled7.numberOfReturnBitfields >= 8 THEN (IF settled7.returnBitfield8 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled7.returnBitfield8) ELSE << >>]
        settled9 == [settled8 EXCEPT !.returnBitfield9 = IF settled8.numberOfReturnBitfields >= 9 THEN (IF settled8.returnBitfield9 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled8.returnBitfield9) ELSE << >>]
        settled10 == [settled9 EXCEPT !.returnBitfield10 = IF settled9.numberOfReturnBitfields >= 10 THEN (IF settled9.returnBitfield10 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled9.returnBitfield10) ELSE << >>]
        settled11 == [settled10 EXCEPT !.returnBitfield11 = IF settled10.numberOfReturnBitfields >= 11 THEN (IF settled10.returnBitfield11 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled10.returnBitfield11) ELSE << >>]
        settled12 == [settled11 EXCEPT !.returnBitfield12 = IF settled11.numberOfReturnBitfields >= 12 THEN (IF settled11.returnBitfield12 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled11.returnBitfield12) ELSE << >>]
        settled13 == [settled12 EXCEPT !.returnBitfield13 = IF settled12.numberOfReturnBitfields >= 13 THEN (IF settled12.returnBitfield13 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled12.returnBitfield13) ELSE << >>]
        settled14 == [settled13 EXCEPT !.returnBitfield14 = IF settled13.numberOfReturnBitfields >= 14 THEN (IF settled13.returnBitfield14 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled13.returnBitfield14) ELSE << >>]
        settled15 == [settled14 EXCEPT !.returnBitfield15 = IF settled14.numberOfReturnBitfields >= 15 THEN (IF settled14.returnBitfield15 = << >> THEN <<0>> ELSE settled14.returnBitfield15) ELSE << >>]
        settled16 == [settled15 EXCEPT !.returnBitfield16 = IF settled15.numberOfReturnBitfields >= 16 THEN (IF settled15.returnBitfield16 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled15.returnBitfield16) ELSE << >>]
        settled17 == [settled16 EXCEPT !.returnBitfield17 = IF settled16.numberOfReturnBitfields >= 17 THEN (IF settled16.returnBitfield17 = << >> THEN <<[i \in 1 .. 1 |-> 0]>> ELSE settled16.returnBitfield17) ELSE << >>]
        settled18 == [settled17 EXCEPT !.massCancelId = IF settled17.numberOfReturnBitfields >= 15 /\ (settled17.returnBitfield15 # << >> /\ (settled17.returnBitfield15[1] \div 8) % 2 > 0) THEN (IF settled17.massCancelId = << >> THEN <<[i \in 1 .. 20 |-> 0]>> ELSE settled17.massCancelId) ELSE << >>]
    IN  settled18

ZeroPurgeRejectedMessage ==
    SettlePurgeRejectedMessage([ transactionTime         |-> [i \in 1 .. 8 |-> 0],
                                 purgeRejectReason       |-> [i \in 1 .. 1 |-> 0],
                                 text                    |-> [i \in 1 .. 60 |-> 0],
                                 reserved1               |-> [i \in 1 .. 1 |-> 0],
                                 numberOfReturnBitfields |-> 0,
                                 returnBitfield1         |-> << >>,
                                 returnBitfield2         |-> << >>,
                                 returnBitfield3         |-> << >>,
                                 returnBitfield4         |-> << >>,
                                 returnBitfield5         |-> << >>,
                                 returnBitfield6         |-> << >>,
                                 returnBitfield7         |-> << >>,
                                 returnBitfield8         |-> << >>,
                                 returnBitfield9         |-> << >>,
                                 returnBitfield10        |-> << >>,
                                 returnBitfield11        |-> << >>,
                                 returnBitfield12        |-> << >>,
                                 returnBitfield13        |-> << >>,
                                 returnBitfield14        |-> << >>,
                                 returnBitfield15        |-> << >>,
                                 returnBitfield16        |-> << >>,
                                 returnBitfield17        |-> << >>,
                                 massCancelId            |-> << >> ])

(* Purge Rejected Message at zero, then each field in turn at the values it is checked at *)
CheckedPurgeRejectedMessage ==
    { ZeroPurgeRejectedMessage }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.transactionTime = one]) : one \in Sample(8) }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.purgeRejectReason = one]) : one \in Sample(1) }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.text = one]) : one \in Sample(60) }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.reserved1 = one]) : one \in Sample(1) }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.numberOfReturnBitfields = one]) : one \in {0, 1, 255} }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.numberOfReturnBitfields = 1, !.returnBitfield1 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.numberOfReturnBitfields = 2, !.returnBitfield2 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.numberOfReturnBitfields = 3, !.returnBitfield3 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.numberOfReturnBitfields = 4, !.returnBitfield4 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.numberOfReturnBitfields = 5, !.returnBitfield5 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.numberOfReturnBitfields = 6, !.returnBitfield6 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.numberOfReturnBitfields = 7, !.returnBitfield7 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield8 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.numberOfReturnBitfields = 9, !.returnBitfield9 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.numberOfReturnBitfields = 10, !.returnBitfield10 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.numberOfReturnBitfields = 11, !.returnBitfield11 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.numberOfReturnBitfields = 12, !.returnBitfield12 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.numberOfReturnBitfields = 13, !.returnBitfield13 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.numberOfReturnBitfields = 14, !.returnBitfield14 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield15 = one]) : one \in { <<held>> : held \in {0, 1, 255} } }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.numberOfReturnBitfields = 16, !.returnBitfield16 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.numberOfReturnBitfields = 17, !.returnBitfield17 = one]) : one \in { <<held>> : held \in Sample(1) } }
        \cup { SettlePurgeRejectedMessage([ZeroPurgeRejectedMessage EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield15 = <<8>>, !.massCancelId = one]) : one \in { <<held>> : held \in Sample(20) } }

(***************************************************************************)
(* Message, selected by Message Type                                       *)
(***************************************************************************)

LoginRequestMessageCode == 55  \* 0x37
LogoutRequestMessageCode == 2  \* 0x02
ClientHeartbeatMessageCode == 3  \* 0x03
LoginResponseMessageCode == 36  \* 0x24
LogoutMessageCode == 8  \* 0x08
ServerHeartbeatMessageCode == 9  \* 0x09
ReplayCompleteMessageCode == 19  \* 0x13
NewOrderMessageCode == 56  \* 0x38
CancelOrderMessageCode == 57  \* 0x39
ModifyOrderMessageCode == 58  \* 0x3a
PurgeOrderMessageCode == 71  \* 0x47
OrderAcknowledgmentMessageCode == 37  \* 0x25
OrderRejectedMessageCode == 38  \* 0x26
OrderModifiedMessageCode == 39  \* 0x27
OrderRestatedMessageCode == 40  \* 0x28
UserModifyRejectedMessageCode == 41  \* 0x29
OrderCancelledMessageCode == 42  \* 0x2a
CancelRejectedMessageCode == 43  \* 0x2b
OrderExecutionMessageCode == 44  \* 0x2c
TradeCancelOrCorrectMessageCode == 45  \* 0x2d
MassCancelAcknowledgmentMessageCode == 54  \* 0x36
PurgeRejectedMessageCode == 72  \* 0x48

Message ==
    [ tag : {LoginRequestMessageCode}, body : LoginRequestMessage ]
        \cup [ tag : {LogoutRequestMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {ClientHeartbeatMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {LoginResponseMessageCode}, body : LoginResponseMessage ]
        \cup [ tag : {LogoutMessageCode}, body : LogoutMessage ]
        \cup [ tag : {ServerHeartbeatMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {ReplayCompleteMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {NewOrderMessageCode}, body : NewOrderMessage ]
        \cup [ tag : {CancelOrderMessageCode}, body : CancelOrderMessage ]
        \cup [ tag : {ModifyOrderMessageCode}, body : ModifyOrderMessage ]
        \cup [ tag : {PurgeOrderMessageCode}, body : PurgeOrderMessage ]
        \cup [ tag : {OrderAcknowledgmentMessageCode}, body : OrderAcknowledgmentMessage ]
        \cup [ tag : {OrderRejectedMessageCode}, body : OrderRejectedMessage ]
        \cup [ tag : {OrderModifiedMessageCode}, body : OrderModifiedMessage ]
        \cup [ tag : {OrderRestatedMessageCode}, body : OrderRestatedMessage ]
        \cup [ tag : {UserModifyRejectedMessageCode}, body : UserModifyRejectedMessage ]
        \cup [ tag : {OrderCancelledMessageCode}, body : OrderCancelledMessage ]
        \cup [ tag : {CancelRejectedMessageCode}, body : CancelRejectedMessage ]
        \cup [ tag : {OrderExecutionMessageCode}, body : OrderExecutionMessage ]
        \cup [ tag : {TradeCancelOrCorrectMessageCode}, body : TradeCancelOrCorrectMessage ]
        \cup [ tag : {MassCancelAcknowledgmentMessageCode}, body : MassCancelAcknowledgmentMessage ]
        \cup [ tag : {PurgeRejectedMessageCode}, body : PurgeRejectedMessage ]

EncodeMessage(message) ==
    CASE message.tag = LoginRequestMessageCode -> EncodeLoginRequestMessage(message.body)
      [] message.tag = LogoutRequestMessageCode -> << >>
      [] message.tag = ClientHeartbeatMessageCode -> << >>
      [] message.tag = LoginResponseMessageCode -> EncodeLoginResponseMessage(message.body)
      [] message.tag = LogoutMessageCode -> EncodeLogoutMessage(message.body)
      [] message.tag = ServerHeartbeatMessageCode -> << >>
      [] message.tag = ReplayCompleteMessageCode -> << >>
      [] message.tag = NewOrderMessageCode -> EncodeNewOrderMessage(message.body)
      [] message.tag = CancelOrderMessageCode -> EncodeCancelOrderMessage(message.body)
      [] message.tag = ModifyOrderMessageCode -> EncodeModifyOrderMessage(message.body)
      [] message.tag = PurgeOrderMessageCode -> EncodePurgeOrderMessage(message.body)
      [] message.tag = OrderAcknowledgmentMessageCode -> EncodeOrderAcknowledgmentMessage(message.body)
      [] message.tag = OrderRejectedMessageCode -> EncodeOrderRejectedMessage(message.body)
      [] message.tag = OrderModifiedMessageCode -> EncodeOrderModifiedMessage(message.body)
      [] message.tag = OrderRestatedMessageCode -> EncodeOrderRestatedMessage(message.body)
      [] message.tag = UserModifyRejectedMessageCode -> EncodeUserModifyRejectedMessage(message.body)
      [] message.tag = OrderCancelledMessageCode -> EncodeOrderCancelledMessage(message.body)
      [] message.tag = CancelRejectedMessageCode -> EncodeCancelRejectedMessage(message.body)
      [] message.tag = OrderExecutionMessageCode -> EncodeOrderExecutionMessage(message.body)
      [] message.tag = TradeCancelOrCorrectMessageCode -> EncodeTradeCancelOrCorrectMessage(message.body)
      [] message.tag = MassCancelAcknowledgmentMessageCode -> EncodeMassCancelAcknowledgmentMessage(message.body)
      [] message.tag = PurgeRejectedMessageCode -> EncodePurgeRejectedMessage(message.body)

DecodeMessage(tag, bytes) ==
    LET read ==
            CASE tag = LoginRequestMessageCode -> DecodeLoginRequestMessage(bytes)
              [] tag = LogoutRequestMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = ClientHeartbeatMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = LoginResponseMessageCode -> DecodeLoginResponseMessage(bytes)
              [] tag = LogoutMessageCode -> DecodeLogoutMessage(bytes)
              [] tag = ServerHeartbeatMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = ReplayCompleteMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = NewOrderMessageCode -> DecodeNewOrderMessage(bytes)
              [] tag = CancelOrderMessageCode -> DecodeCancelOrderMessage(bytes)
              [] tag = ModifyOrderMessageCode -> DecodeModifyOrderMessage(bytes)
              [] tag = PurgeOrderMessageCode -> DecodePurgeOrderMessage(bytes)
              [] tag = OrderAcknowledgmentMessageCode -> DecodeOrderAcknowledgmentMessage(bytes)
              [] tag = OrderRejectedMessageCode -> DecodeOrderRejectedMessage(bytes)
              [] tag = OrderModifiedMessageCode -> DecodeOrderModifiedMessage(bytes)
              [] tag = OrderRestatedMessageCode -> DecodeOrderRestatedMessage(bytes)
              [] tag = UserModifyRejectedMessageCode -> DecodeUserModifyRejectedMessage(bytes)
              [] tag = OrderCancelledMessageCode -> DecodeOrderCancelledMessage(bytes)
              [] tag = CancelRejectedMessageCode -> DecodeCancelRejectedMessage(bytes)
              [] tag = OrderExecutionMessageCode -> DecodeOrderExecutionMessage(bytes)
              [] tag = TradeCancelOrCorrectMessageCode -> DecodeTradeCancelOrCorrectMessage(bytes)
              [] tag = MassCancelAcknowledgmentMessageCode -> DecodeMassCancelAcknowledgmentMessage(bytes)
              [] tag = PurgeRejectedMessageCode -> DecodePurgeRejectedMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroMessage == [tag |-> LoginRequestMessageCode, body |-> ZeroLoginRequestMessage]

(* Each Message in turn, at the values the message it names is checked at *)
CheckedMessage ==
    { [tag |-> LoginRequestMessageCode, body |-> one] : one \in CheckedLoginRequestMessage }
        \cup { [tag |-> LogoutRequestMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> ClientHeartbeatMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> LoginResponseMessageCode, body |-> one] : one \in CheckedLoginResponseMessage }
        \cup { [tag |-> LogoutMessageCode, body |-> one] : one \in CheckedLogoutMessage }
        \cup { [tag |-> ServerHeartbeatMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> ReplayCompleteMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> NewOrderMessageCode, body |-> one] : one \in CheckedNewOrderMessage }
        \cup { [tag |-> CancelOrderMessageCode, body |-> one] : one \in CheckedCancelOrderMessage }
        \cup { [tag |-> ModifyOrderMessageCode, body |-> one] : one \in CheckedModifyOrderMessage }
        \cup { [tag |-> PurgeOrderMessageCode, body |-> one] : one \in CheckedPurgeOrderMessage }
        \cup { [tag |-> OrderAcknowledgmentMessageCode, body |-> one] : one \in CheckedOrderAcknowledgmentMessage }
        \cup { [tag |-> OrderRejectedMessageCode, body |-> one] : one \in CheckedOrderRejectedMessage }
        \cup { [tag |-> OrderModifiedMessageCode, body |-> one] : one \in CheckedOrderModifiedMessage }
        \cup { [tag |-> OrderRestatedMessageCode, body |-> one] : one \in CheckedOrderRestatedMessage }
        \cup { [tag |-> UserModifyRejectedMessageCode, body |-> one] : one \in CheckedUserModifyRejectedMessage }
        \cup { [tag |-> OrderCancelledMessageCode, body |-> one] : one \in CheckedOrderCancelledMessage }
        \cup { [tag |-> CancelRejectedMessageCode, body |-> one] : one \in CheckedCancelRejectedMessage }
        \cup { [tag |-> OrderExecutionMessageCode, body |-> one] : one \in CheckedOrderExecutionMessage }
        \cup { [tag |-> TradeCancelOrCorrectMessageCode, body |-> one] : one \in CheckedTradeCancelOrCorrectMessage }
        \cup { [tag |-> MassCancelAcknowledgmentMessageCode, body |-> one] : one \in CheckedMassCancelAcknowledgmentMessage }
        \cup { [tag |-> PurgeRejectedMessageCode, body |-> one] : one \in CheckedPurgeRejectedMessage }

(***************************************************************************)
(* Packet, framed by Message Length                                        *)
(***************************************************************************)

Packet ==
    [ startOfMessage : Sample(2),
      matchingUnit   : Sample(1),
      sequenceNumber : Sample(4),
      message        : Message ]

EncodePacketBody(message) ==
    EncodeUIntBE(message.message.tag, 1)
        \o message.matchingUnit
        \o message.sequenceNumber
        \o EncodeMessage(message.message)

(* Message Length counts the bytes it frames, so it is written from them *)
EncodePacket(message) ==
    LET body == EncodePacketBody(message)
    IN  message.startOfMessage \o EncodeUIntLE(Len(body) + 2, 2) \o body

DecodePacket(bytes) ==
    LET startOfMessage == ReadBytes(bytes, 2) IN IF ~startOfMessage.ok THEN Fail ELSE
    LET length == ReadUIntLE(startOfMessage.rest, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
    IN
    LET messageType == ReadUIntBE(framed, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET matchingUnit == ReadBytes(messageType.rest, 1) IN IF ~matchingUnit.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(matchingUnit.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET message == DecodeMessage(messageType.value, sequenceNumber.rest) IN IF ~message.ok THEN Fail ELSE
    IF message.rest # << >> THEN Fail ELSE
    Ok([ startOfMessage |-> startOfMessage.value,
         matchingUnit   |-> matchingUnit.value,
         sequenceNumber |-> sequenceNumber.value,
         message        |-> message.value ], beyond)

ZeroPacket ==
    [ startOfMessage |-> [i \in 1 .. 2 |-> 0],
      matchingUnit   |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber |-> [i \in 1 .. 4 |-> 0],
      message        |-> ZeroMessage ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.startOfMessage = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.matchingUnit = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroPacket EXCEPT !.message = one] : one \in CheckedMessage }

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

(* Every Unit Sequences decodes back to what was encoded, and leaves nothing over *)
RoundTripUnitSequences ==
    \A message \in CheckedUnitSequences :
        LET read == DecodeUnitSequences(EncodeUnitSequences(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Unit Sequences Param Group decodes back to what was encoded, and leaves nothing over *)
RoundTripUnitSequencesParamGroup ==
    \A message \in CheckedUnitSequencesParamGroup :
        LET read == DecodeUnitSequencesParamGroup(EncodeUnitSequencesParamGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Return Bitfields Param Group decodes back to what was encoded, and leaves nothing over *)
RoundTripReturnBitfieldsParamGroup ==
    \A message \in CheckedReturnBitfieldsParamGroup :
        LET read == DecodeReturnBitfieldsParamGroup(EncodeReturnBitfieldsParamGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Param Group decodes back to what was encoded, and leaves nothing over *)
RoundTripParamGroup ==
    \A message \in CheckedParamGroup :
        LET read == DecodeParamGroup(EncodeParamGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Login Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginRequestMessage ==
    \A message \in CheckedLoginRequestMessage :
        LET read == DecodeLoginRequestMessage(EncodeLoginRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Unit Sequences decodes back to what was encoded, and leaves nothing over *)
RoundTripUnitSequences2 ==
    \A message \in CheckedUnitSequences2 :
        LET read == DecodeUnitSequences2(EncodeUnitSequences2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Unit Sequences decodes back to what was encoded, and leaves nothing over *)
RoundTripUnitSequences3 ==
    \A message \in CheckedUnitSequences3 :
        LET read == DecodeUnitSequences3(EncodeUnitSequences3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Unit Sequences Param Group decodes back to what was encoded, and leaves nothing over *)
RoundTripUnitSequencesParamGroup2 ==
    \A message \in CheckedUnitSequencesParamGroup2 :
        LET read == DecodeUnitSequencesParamGroup2(EncodeUnitSequencesParamGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Return Bitfields Param Group decodes back to what was encoded, and leaves nothing over *)
RoundTripReturnBitfieldsParamGroup2 ==
    \A message \in CheckedReturnBitfieldsParamGroup2 :
        LET read == DecodeReturnBitfieldsParamGroup2(EncodeReturnBitfieldsParamGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Param Group decodes back to what was encoded, and leaves nothing over *)
RoundTripParamGroup2 ==
    \A message \in CheckedParamGroup2 :
        LET read == DecodeParamGroup2(EncodeParamGroup2(message))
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

(* Every Unit Sequences decodes back to what was encoded, and leaves nothing over *)
RoundTripUnitSequences4 ==
    \A message \in CheckedUnitSequences4 :
        LET read == DecodeUnitSequences4(EncodeUnitSequences4(message))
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

(* Every New Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderMessage ==
    \A message \in CheckedNewOrderMessage :
        LET read == DecodeNewOrderMessage(EncodeNewOrderMessage(message))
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

(* Every Modify Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripModifyOrderMessage ==
    \A message \in CheckedModifyOrderMessage :
        LET read == DecodeModifyOrderMessage(EncodeModifyOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Custom Group I Ds decodes back to what was encoded, and leaves nothing over *)
RoundTripCustomGroupIDs ==
    \A message \in CheckedCustomGroupIDs :
        LET read == DecodeCustomGroupIDs(EncodeCustomGroupIDs(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Purge Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPurgeOrderMessage ==
    \A message \in CheckedPurgeOrderMessage :
        LET read == DecodePurgeOrderMessage(EncodePurgeOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Acknowledgment Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderAcknowledgmentMessage ==
    \A message \in CheckedOrderAcknowledgmentMessage :
        LET read == DecodeOrderAcknowledgmentMessage(EncodeOrderAcknowledgmentMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Rejected Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderRejectedMessage ==
    \A message \in CheckedOrderRejectedMessage :
        LET read == DecodeOrderRejectedMessage(EncodeOrderRejectedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Modified Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderModifiedMessage ==
    \A message \in CheckedOrderModifiedMessage :
        LET read == DecodeOrderModifiedMessage(EncodeOrderModifiedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Restated Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderRestatedMessage ==
    \A message \in CheckedOrderRestatedMessage :
        LET read == DecodeOrderRestatedMessage(EncodeOrderRestatedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Modify Rejected Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUserModifyRejectedMessage ==
    \A message \in CheckedUserModifyRejectedMessage :
        LET read == DecodeUserModifyRejectedMessage(EncodeUserModifyRejectedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancelled Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancelledMessage ==
    \A message \in CheckedOrderCancelledMessage :
        LET read == DecodeOrderCancelledMessage(EncodeOrderCancelledMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Rejected Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelRejectedMessage ==
    \A message \in CheckedCancelRejectedMessage :
        LET read == DecodeCancelRejectedMessage(EncodeCancelRejectedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Execution Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderExecutionMessage ==
    \A message \in CheckedOrderExecutionMessage :
        LET read == DecodeOrderExecutionMessage(EncodeOrderExecutionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Cancel Or Correct Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeCancelOrCorrectMessage ==
    \A message \in CheckedTradeCancelOrCorrectMessage :
        LET read == DecodeTradeCancelOrCorrectMessage(EncodeTradeCancelOrCorrectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Cancel Acknowledgment Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassCancelAcknowledgmentMessage ==
    \A message \in CheckedMassCancelAcknowledgmentMessage :
        LET read == DecodeMassCancelAcknowledgmentMessage(EncodeMassCancelAcknowledgmentMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Purge Rejected Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPurgeRejectedMessage ==
    \A message \in CheckedPurgeRejectedMessage :
        LET read == DecodePurgeRejectedMessage(EncodePurgeRejectedMessage(message))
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

(* A ParamGroupPayload is selected by the Param Group Type it is written under *)
SelectsParamgrouppayload ==
    \A message \in CheckedParamgrouppayload :
        LET sent == EncodeParamgrouppayload(message)
            read == DecodeParamgrouppayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A ParamGroupPayload is selected by the Param Group Type it is written under *)
SelectsParamgrouppayload2 ==
    \A message \in CheckedParamgrouppayload2 :
        LET sent == EncodeParamgrouppayload2(message)
            read == DecodeParamgrouppayload2(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Message is selected by the Message Type it is written under *)
SelectsMessage ==
    \A message \in CheckedMessage :
        LET sent == EncodeMessage(message)
            read == DecodeMessage(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Message Length is written from the bytes it frames *)
FramesPacket ==
    \A message \in CheckedPacket :
        LET bytes == EncodePacket(message)
        IN  DecodeUIntLE(SubSeq(bytes, 3, 4)) = Len(bytes) - 2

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

(* The same bytes, each holding which 256 its position is in *)
Paged(first, width) == [index \in 1 .. width |-> (first + index - 2) \div 256]

(* Unit Sequences laid out: what each field holds, and the bytes the model sends it as *)
LaidUnitSequences ==
    << [ value |-> [ unitNumber   |-> Placed(1, 1),
                     unitSequence |-> Placed(2, 4) ],
         sent  |-> Placed(1, 5) ] >>

(* Unit Sequences writes every byte where the model places it, and reads it from there *)
LayoutUnitSequences ==
    \A at \in DOMAIN LaidUnitSequences :
        LET laid == LaidUnitSequences[at]
            read == DecodeUnitSequences(laid.sent)
        IN  /\ EncodeUnitSequences(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Unit Sequences Param Group laid out: what each field holds, and the bytes the model sends it as *)
LaidUnitSequencesParamGroup ==
    << [ value |-> [ noUnspecifiedUnitReplay |-> Placed(1, 1),
                     unitSequences           |-> <<LaidUnitSequences[1].value, LaidUnitSequences[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidUnitSequences[1].sent \o LaidUnitSequences[1].sent ] >>

(* Unit Sequences Param Group writes every byte where the model places it, and reads it from there *)
LayoutUnitSequencesParamGroup ==
    \A at \in DOMAIN LaidUnitSequencesParamGroup :
        LET laid == LaidUnitSequencesParamGroup[at]
            read == DecodeUnitSequencesParamGroup(laid.sent)
        IN  /\ EncodeUnitSequencesParamGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Return Bitfields Param Group laid out: what each field holds, and the bytes the model sends it as *)
LaidReturnBitfieldsParamGroup ==
    LET first ==
            [ messageType             |-> Placed(1, 1),
              numberOfReturnBitfields |-> 17,
              returnBitfield1         |-> <<Placed(3, 1)>>,
              returnBitfield2         |-> <<Placed(4, 1)>>,
              returnBitfield3         |-> <<Placed(5, 1)>>,
              returnBitfield4         |-> <<Placed(6, 1)>>,
              returnBitfield5         |-> <<Placed(7, 1)>>,
              returnBitfield6         |-> <<Placed(8, 1)>>,
              returnBitfield7         |-> <<Placed(9, 1)>>,
              returnBitfield8         |-> <<Placed(10, 1)>>,
              returnBitfield9         |-> <<Placed(11, 1)>>,
              returnBitfield10        |-> <<Placed(12, 1)>>,
              returnBitfield11        |-> <<Placed(13, 1)>>,
              returnBitfield12        |-> <<Placed(14, 1)>>,
              returnBitfield13        |-> <<Placed(15, 1)>>,
              returnBitfield14        |-> <<Placed(16, 1)>>,
              returnBitfield15        |-> <<Placed(17, 1)>>,
              returnBitfield16        |-> <<Placed(18, 1)>>,
              returnBitfield17        |-> <<Placed(19, 1)>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 1) \o <<17>> \o Placed(3, 17) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 0, !.returnBitfield1 = << >>, !.returnBitfield2 = << >>, !.returnBitfield3 = << >>, !.returnBitfield4 = << >>, !.returnBitfield5 = << >>, !.returnBitfield6 = << >>, !.returnBitfield7 = << >>, !.returnBitfield8 = << >>, !.returnBitfield9 = << >>, !.returnBitfield10 = << >>, !.returnBitfield11 = << >>, !.returnBitfield12 = << >>, !.returnBitfield13 = << >>, !.returnBitfield14 = << >>, !.returnBitfield15 = << >>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>],
         sent  |-> Placed(1, 1) \o <<0>> ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>],
         sent  |-> Placed(1, 1) \o <<15>> \o Placed(3, 15) ] >>

(* Return Bitfields Param Group writes every byte where the model places it, and reads it from there *)
LayoutReturnBitfieldsParamGroup ==
    \A at \in DOMAIN LaidReturnBitfieldsParamGroup :
        LET laid == LaidReturnBitfieldsParamGroup[at]
            read == DecodeReturnBitfieldsParamGroup(laid.sent)
        IN  /\ EncodeReturnBitfieldsParamGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Param Group laid out: what each field holds, and the bytes the model sends it as *)
LaidParamGroup ==
    LET first ==
            [ paramGroupLength  |-> Placed(1, 2),
              paramgrouppayload |-> [tag |-> UnitSequencesParamGroupCode, body |-> LaidUnitSequencesParamGroup[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 2) \o <<128>> \o LaidUnitSequencesParamGroup[1].sent ],
       [ value |-> [first EXCEPT !.paramgrouppayload = [tag |-> ReturnBitfieldsParamGroupCode, body |-> LaidReturnBitfieldsParamGroup[1].value]],
         sent  |-> Placed(1, 2) \o <<129>> \o LaidReturnBitfieldsParamGroup[1].sent ] >>

(* Param Group writes every byte where the model places it, and reads it from there *)
LayoutParamGroup ==
    \A at \in DOMAIN LaidParamGroup :
        LET laid == LaidParamGroup[at]
            read == DecodeParamGroup(laid.sent)
        IN  /\ EncodeParamGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginRequestMessage ==
    << [ value |-> [ sessionSubId |-> Placed(1, 4),
                     username     |-> Placed(5, 4),
                     password     |-> Placed(9, 10),
                     paramGroup   |-> <<LaidParamGroup[1].value, LaidParamGroup[2].value>> ],
         sent  |-> Placed(1, 18) \o <<2>> \o LaidParamGroup[1].sent \o LaidParamGroup[2].sent ] >>

(* Login Request Message writes every byte where the model places it, and reads it from there *)
LayoutLoginRequestMessage ==
    \A at \in DOMAIN LaidLoginRequestMessage :
        LET laid == LaidLoginRequestMessage[at]
            read == DecodeLoginRequestMessage(laid.sent)
        IN  /\ EncodeLoginRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Unit Sequences laid out: what each field holds, and the bytes the model sends it as *)
LaidUnitSequences2 ==
    << [ value |-> [ unitNumber   |-> Placed(1, 1),
                     unitSequence |-> Placed(2, 4) ],
         sent  |-> Placed(1, 5) ] >>

(* Unit Sequences writes every byte where the model places it, and reads it from there *)
LayoutUnitSequences2 ==
    \A at \in DOMAIN LaidUnitSequences2 :
        LET laid == LaidUnitSequences2[at]
            read == DecodeUnitSequences2(laid.sent)
        IN  /\ EncodeUnitSequences2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Unit Sequences laid out: what each field holds, and the bytes the model sends it as *)
LaidUnitSequences3 ==
    << [ value |-> [ unitNumber   |-> Placed(1, 1),
                     unitSequence |-> Placed(2, 4) ],
         sent  |-> Placed(1, 5) ] >>

(* Unit Sequences writes every byte where the model places it, and reads it from there *)
LayoutUnitSequences3 ==
    \A at \in DOMAIN LaidUnitSequences3 :
        LET laid == LaidUnitSequences3[at]
            read == DecodeUnitSequences3(laid.sent)
        IN  /\ EncodeUnitSequences3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Unit Sequences Param Group laid out: what each field holds, and the bytes the model sends it as *)
LaidUnitSequencesParamGroup2 ==
    << [ value |-> [ noUnspecifiedUnitReplay |-> Placed(1, 1),
                     unitSequences           |-> <<LaidUnitSequences3[1].value, LaidUnitSequences3[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidUnitSequences3[1].sent \o LaidUnitSequences3[1].sent ] >>

(* Unit Sequences Param Group writes every byte where the model places it, and reads it from there *)
LayoutUnitSequencesParamGroup2 ==
    \A at \in DOMAIN LaidUnitSequencesParamGroup2 :
        LET laid == LaidUnitSequencesParamGroup2[at]
            read == DecodeUnitSequencesParamGroup2(laid.sent)
        IN  /\ EncodeUnitSequencesParamGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Return Bitfields Param Group laid out: what each field holds, and the bytes the model sends it as *)
LaidReturnBitfieldsParamGroup2 ==
    LET first ==
            [ messageType             |-> Placed(1, 1),
              numberOfReturnBitfields |-> 17,
              returnBitfield1         |-> <<Placed(3, 1)>>,
              returnBitfield2         |-> <<Placed(4, 1)>>,
              returnBitfield3         |-> <<Placed(5, 1)>>,
              returnBitfield4         |-> <<Placed(6, 1)>>,
              returnBitfield5         |-> <<Placed(7, 1)>>,
              returnBitfield6         |-> <<Placed(8, 1)>>,
              returnBitfield7         |-> <<Placed(9, 1)>>,
              returnBitfield8         |-> <<Placed(10, 1)>>,
              returnBitfield9         |-> <<Placed(11, 1)>>,
              returnBitfield10        |-> <<Placed(12, 1)>>,
              returnBitfield11        |-> <<Placed(13, 1)>>,
              returnBitfield12        |-> <<Placed(14, 1)>>,
              returnBitfield13        |-> <<Placed(15, 1)>>,
              returnBitfield14        |-> <<Placed(16, 1)>>,
              returnBitfield15        |-> <<Placed(17, 1)>>,
              returnBitfield16        |-> <<Placed(18, 1)>>,
              returnBitfield17        |-> <<Placed(19, 1)>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 1) \o <<17>> \o Placed(3, 17) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 0, !.returnBitfield1 = << >>, !.returnBitfield2 = << >>, !.returnBitfield3 = << >>, !.returnBitfield4 = << >>, !.returnBitfield5 = << >>, !.returnBitfield6 = << >>, !.returnBitfield7 = << >>, !.returnBitfield8 = << >>, !.returnBitfield9 = << >>, !.returnBitfield10 = << >>, !.returnBitfield11 = << >>, !.returnBitfield12 = << >>, !.returnBitfield13 = << >>, !.returnBitfield14 = << >>, !.returnBitfield15 = << >>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>],
         sent  |-> Placed(1, 1) \o <<0>> ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>],
         sent  |-> Placed(1, 1) \o <<15>> \o Placed(3, 15) ] >>

(* Return Bitfields Param Group writes every byte where the model places it, and reads it from there *)
LayoutReturnBitfieldsParamGroup2 ==
    \A at \in DOMAIN LaidReturnBitfieldsParamGroup2 :
        LET laid == LaidReturnBitfieldsParamGroup2[at]
            read == DecodeReturnBitfieldsParamGroup2(laid.sent)
        IN  /\ EncodeReturnBitfieldsParamGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Param Group laid out: what each field holds, and the bytes the model sends it as *)
LaidParamGroup2 ==
    LET first ==
            [ paramGroupLength  |-> Placed(1, 2),
              paramgrouppayload |-> [tag |-> UnitSequencesParamGroupCode2, body |-> LaidUnitSequencesParamGroup2[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 2) \o <<128>> \o LaidUnitSequencesParamGroup2[1].sent ],
       [ value |-> [first EXCEPT !.paramgrouppayload = [tag |-> ReturnBitfieldsParamGroupCode2, body |-> LaidReturnBitfieldsParamGroup2[1].value]],
         sent  |-> Placed(1, 2) \o <<129>> \o LaidReturnBitfieldsParamGroup2[1].sent ] >>

(* Param Group writes every byte where the model places it, and reads it from there *)
LayoutParamGroup2 ==
    \A at \in DOMAIN LaidParamGroup2 :
        LET laid == LaidParamGroup2[at]
            read == DecodeParamGroup2(laid.sent)
        IN  /\ EncodeParamGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginResponseMessage ==
    << [ value |-> [ loginResponseStatus        |-> Placed(1, 1),
                     loginResponseText          |-> Placed(2, 60),
                     noUnspecifiedUnitReplay    |-> Placed(62, 1),
                     lastReceivedSequenceNumber |-> Placed(63, 4),
                     unitSequences              |-> <<LaidUnitSequences2[1].value, LaidUnitSequences2[1].value>>,
                     paramGroup                 |-> <<LaidParamGroup2[1].value, LaidParamGroup2[2].value>> ],
         sent  |-> Placed(1, 66) \o <<2>> \o LaidUnitSequences2[1].sent \o LaidUnitSequences2[1].sent \o <<2>> \o LaidParamGroup2[1].sent \o LaidParamGroup2[2].sent ] >>

(* Login Response Message writes every byte where the model places it, and reads it from there *)
LayoutLoginResponseMessage ==
    \A at \in DOMAIN LaidLoginResponseMessage :
        LET laid == LaidLoginResponseMessage[at]
            read == DecodeLoginResponseMessage(laid.sent)
        IN  /\ EncodeLoginResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Unit Sequences laid out: what each field holds, and the bytes the model sends it as *)
LaidUnitSequences4 ==
    << [ value |-> [ unitNumber   |-> Placed(1, 1),
                     unitSequence |-> Placed(2, 4) ],
         sent  |-> Placed(1, 5) ] >>

(* Unit Sequences writes every byte where the model places it, and reads it from there *)
LayoutUnitSequences4 ==
    \A at \in DOMAIN LaidUnitSequences4 :
        LET laid == LaidUnitSequences4[at]
            read == DecodeUnitSequences4(laid.sent)
        IN  /\ EncodeUnitSequences4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logout Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogoutMessage ==
    << [ value |-> [ logoutReason               |-> Placed(1, 1),
                     logoutReasonText           |-> Placed(2, 60),
                     lastReceivedSequenceNumber |-> Placed(62, 4),
                     unitSequences              |-> <<LaidUnitSequences4[1].value, LaidUnitSequences4[1].value>> ],
         sent  |-> Placed(1, 65) \o <<2>> \o LaidUnitSequences4[1].sent \o LaidUnitSequences4[1].sent ] >>

(* Logout Message writes every byte where the model places it, and reads it from there *)
LayoutLogoutMessage ==
    \A at \in DOMAIN LaidLogoutMessage :
        LET laid == LaidLogoutMessage[at]
            read == DecodeLogoutMessage(laid.sent)
        IN  /\ EncodeLogoutMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderMessage ==
    LET first ==
            [ clOrdId                   |-> Placed(1, 20),
              side                      |-> Placed(21, 1),
              orderQty                  |-> Placed(22, 4),
              numberOfNewOrderBitfields |-> 7,
              newOrderBitfield1         |-> <<255>>,
              newOrderBitfield2         |-> <<195>>,
              newOrderBitfield3         |-> <<255>>,
              newOrderBitfield4         |-> <<8>>,
              newOrderBitfield5         |-> <<10>>,
              newOrderBitfield6         |-> <<63>>,
              newOrderBitfield7         |-> <<2>>,
              clearingFirm              |-> <<Placed(34, 4)>>,
              clearingAccount           |-> <<Placed(38, 4)>>,
              price                     |-> <<Placed(42, 8)>>,
              execInst                  |-> <<Placed(50, 1)>>,
              ordType                   |-> <<Placed(51, 1)>>,
              timeInForce               |-> <<Placed(52, 1)>>,
              minQty                    |-> <<Placed(53, 4)>>,
              maxFloor                  |-> <<Placed(57, 4)>>,
              symbol                    |-> <<Placed(61, 8)>>,
              symbolSfx                 |-> <<Placed(69, 8)>>,
              capacity                  |-> <<Placed(77, 1)>>,
              routingInst               |-> <<Placed(78, 4)>>,
              account                   |-> <<Placed(82, 16)>>,
              displayIndicator          |-> <<Placed(98, 1)>>,
              maxRemovePct              |-> <<Placed(99, 1)>>,
              discretionAmount          |-> <<Placed(100, 2)>>,
              pegDifference             |-> <<Placed(102, 8)>>,
              preventMatch              |-> <<Placed(110, 3)>>,
              locateReqd                |-> <<Placed(113, 1)>>,
              expireTime                |-> <<Placed(114, 8)>>,
              riskReset                 |-> <<Placed(122, 8)>>,
              attributedQuote           |-> <<Placed(130, 1)>>,
              extExecInst               |-> <<Placed(131, 1)>>,
              displayRange              |-> <<Placed(132, 4)>>,
              stopPx                    |-> <<Placed(136, 8)>>,
              routStrategy              |-> <<Placed(144, 6)>>,
              routeDeliveryMethod       |-> <<Placed(150, 3)>>,
              exDestination             |-> <<Placed(153, 1)>>,
              echoText                  |-> <<Placed(154, 64)>>,
              customGroupId             |-> <<Placed(218, 2)>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 25) \o <<7, 255, 195, 255, 8, 10, 63, 2>> \o Placed(34, 186) ],
       [ value |-> [first EXCEPT !.numberOfNewOrderBitfields = 0, !.newOrderBitfield1 = << >>, !.newOrderBitfield2 = << >>, !.newOrderBitfield3 = << >>, !.newOrderBitfield4 = << >>, !.newOrderBitfield5 = << >>, !.newOrderBitfield6 = << >>, !.newOrderBitfield7 = << >>, !.clearingFirm = << >>, !.clearingAccount = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = << >>, !.maxFloor = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = << >>, !.routingInst = << >>, !.account = << >>, !.displayIndicator = << >>, !.maxRemovePct = << >>, !.discretionAmount = << >>, !.pegDifference = << >>, !.preventMatch = << >>, !.locateReqd = << >>, !.expireTime = << >>, !.riskReset = << >>, !.attributedQuote = << >>, !.extExecInst = << >>, !.displayRange = << >>, !.stopPx = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = << >>, !.exDestination = << >>, !.echoText = << >>, !.customGroupId = << >>],
         sent  |-> Placed(1, 25) \o <<0>> ],
       [ value |-> [first EXCEPT !.newOrderBitfield1 = <<170>>, !.newOrderBitfield2 = <<130>>, !.newOrderBitfield3 = <<170>>, !.newOrderBitfield4 = <<0>>, !.newOrderBitfield5 = <<2>>, !.newOrderBitfield6 = <<21>>, !.clearingFirm = << >>, !.clearingAccount = <<Placed(34, 4)>>, !.price = << >>, !.execInst = <<Placed(38, 1)>>, !.ordType = << >>, !.timeInForce = <<Placed(39, 1)>>, !.minQty = << >>, !.maxFloor = <<Placed(40, 4)>>, !.symbol = << >>, !.symbolSfx = <<Placed(44, 8)>>, !.capacity = << >>, !.routingInst = <<Placed(52, 4)>>, !.account = << >>, !.displayIndicator = <<Placed(56, 1)>>, !.maxRemovePct = << >>, !.discretionAmount = <<Placed(57, 2)>>, !.pegDifference = << >>, !.preventMatch = <<Placed(59, 3)>>, !.locateReqd = << >>, !.expireTime = <<Placed(62, 8)>>, !.riskReset = << >>, !.attributedQuote = <<Placed(70, 1)>>, !.extExecInst = << >>, !.displayRange = <<Placed(71, 4)>>, !.stopPx = << >>, !.routStrategy = <<Placed(75, 6)>>, !.routeDeliveryMethod = << >>, !.exDestination = <<Placed(81, 1)>>, !.echoText = << >>, !.customGroupId = <<Placed(82, 2)>>],
         sent  |-> Placed(1, 25) \o <<7, 170, 130, 170, 0, 2, 21, 2>> \o Placed(34, 50) ],
       [ value |-> [first EXCEPT !.newOrderBitfield1 = <<204>>, !.newOrderBitfield2 = <<192>>, !.newOrderBitfield3 = <<204>>, !.newOrderBitfield4 = <<0>>, !.newOrderBitfield5 = <<8>>, !.newOrderBitfield6 = <<25>>, !.newOrderBitfield7 = <<0>>, !.clearingFirm = << >>, !.clearingAccount = << >>, !.price = <<Placed(34, 8)>>, !.execInst = <<Placed(42, 1)>>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = <<Placed(43, 4)>>, !.maxFloor = <<Placed(47, 4)>>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = <<Placed(51, 1)>>, !.routingInst = <<Placed(52, 4)>>, !.account = << >>, !.displayIndicator = << >>, !.maxRemovePct = <<Placed(56, 1)>>, !.discretionAmount = <<Placed(57, 2)>>, !.pegDifference = << >>, !.preventMatch = << >>, !.locateReqd = <<Placed(59, 1)>>, !.expireTime = <<Placed(60, 8)>>, !.riskReset = << >>, !.attributedQuote = << >>, !.extExecInst = <<Placed(68, 1)>>, !.displayRange = <<Placed(69, 4)>>, !.stopPx = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = <<Placed(73, 3)>>, !.exDestination = <<Placed(76, 1)>>, !.echoText = << >>, !.customGroupId = << >>],
         sent  |-> Placed(1, 25) \o <<7, 204, 192, 204, 0, 8, 25, 0>> \o Placed(34, 43) ],
       [ value |-> [first EXCEPT !.newOrderBitfield1 = <<240>>, !.newOrderBitfield2 = <<0>>, !.newOrderBitfield3 = <<15>>, !.newOrderBitfield6 = <<33>>, !.clearingFirm = << >>, !.clearingAccount = << >>, !.price = << >>, !.execInst = << >>, !.ordType = <<Placed(34, 1)>>, !.timeInForce = <<Placed(35, 1)>>, !.minQty = <<Placed(36, 4)>>, !.maxFloor = <<Placed(40, 4)>>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = << >>, !.routingInst = << >>, !.account = <<Placed(44, 16)>>, !.displayIndicator = <<Placed(60, 1)>>, !.maxRemovePct = <<Placed(61, 1)>>, !.discretionAmount = <<Placed(62, 2)>>, !.pegDifference = << >>, !.preventMatch = << >>, !.locateReqd = << >>, !.expireTime = << >>, !.riskReset = <<Placed(64, 8)>>, !.attributedQuote = <<Placed(72, 1)>>, !.extExecInst = <<Placed(73, 1)>>, !.displayRange = <<Placed(74, 4)>>, !.stopPx = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = << >>, !.exDestination = << >>, !.echoText = <<Placed(78, 64)>>, !.customGroupId = <<Placed(142, 2)>>],
         sent  |-> Placed(1, 25) \o <<7, 240, 0, 15, 8, 10, 33, 2>> \o Placed(34, 110) ],
       [ value |-> [first EXCEPT !.numberOfNewOrderBitfields = 6, !.newOrderBitfield2 = <<0>>, !.newOrderBitfield3 = <<240>>, !.newOrderBitfield6 = <<1>>, !.newOrderBitfield7 = << >>, !.clearingFirm = <<Placed(33, 4)>>, !.clearingAccount = <<Placed(37, 4)>>, !.price = <<Placed(41, 8)>>, !.execInst = <<Placed(49, 1)>>, !.ordType = <<Placed(50, 1)>>, !.timeInForce = <<Placed(51, 1)>>, !.minQty = <<Placed(52, 4)>>, !.maxFloor = <<Placed(56, 4)>>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = << >>, !.routingInst = << >>, !.account = << >>, !.displayIndicator = << >>, !.maxRemovePct = << >>, !.discretionAmount = << >>, !.pegDifference = <<Placed(60, 8)>>, !.preventMatch = <<Placed(68, 3)>>, !.locateReqd = <<Placed(71, 1)>>, !.expireTime = <<Placed(72, 8)>>, !.riskReset = <<Placed(80, 8)>>, !.attributedQuote = <<Placed(88, 1)>>, !.extExecInst = <<Placed(89, 1)>>, !.displayRange = <<Placed(90, 4)>>, !.stopPx = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = << >>, !.exDestination = << >>, !.echoText = << >>, !.customGroupId = << >>],
         sent  |-> Placed(1, 25) \o <<6, 255, 0, 240, 8, 10, 1>> \o Placed(33, 61) ],
       [ value |-> [first EXCEPT !.numberOfNewOrderBitfields = 6, !.newOrderBitfield1 = <<0>>, !.newOrderBitfield6 = <<1>>, !.newOrderBitfield7 = << >>, !.clearingFirm = << >>, !.clearingAccount = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = << >>, !.maxFloor = << >>, !.symbol = <<Placed(33, 8)>>, !.symbolSfx = <<Placed(41, 8)>>, !.capacity = <<Placed(49, 1)>>, !.routingInst = <<Placed(50, 4)>>, !.account = <<Placed(54, 16)>>, !.displayIndicator = <<Placed(70, 1)>>, !.maxRemovePct = <<Placed(71, 1)>>, !.discretionAmount = <<Placed(72, 2)>>, !.pegDifference = <<Placed(74, 8)>>, !.preventMatch = <<Placed(82, 3)>>, !.locateReqd = <<Placed(85, 1)>>, !.expireTime = <<Placed(86, 8)>>, !.riskReset = <<Placed(94, 8)>>, !.attributedQuote = <<Placed(102, 1)>>, !.extExecInst = <<Placed(103, 1)>>, !.displayRange = <<Placed(104, 4)>>, !.stopPx = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = << >>, !.exDestination = << >>, !.echoText = << >>, !.customGroupId = << >>],
         sent  |-> Placed(1, 25) \o <<6, 0, 195, 255, 8, 10, 1>> \o Placed(33, 75) ],
       [ value |-> [first EXCEPT !.newOrderBitfield1 = <<0>>, !.newOrderBitfield2 = <<0>>, !.newOrderBitfield3 = <<0>>, !.newOrderBitfield4 = <<0>>, !.newOrderBitfield5 = <<0>>, !.newOrderBitfield6 = <<62>>, !.clearingFirm = << >>, !.clearingAccount = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = << >>, !.maxFloor = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = << >>, !.routingInst = << >>, !.account = << >>, !.displayIndicator = << >>, !.maxRemovePct = << >>, !.discretionAmount = << >>, !.pegDifference = << >>, !.preventMatch = << >>, !.locateReqd = << >>, !.expireTime = << >>, !.riskReset = << >>, !.attributedQuote = << >>, !.extExecInst = << >>, !.displayRange = << >>, !.stopPx = <<Placed(34, 8)>>, !.routStrategy = <<Placed(42, 6)>>, !.routeDeliveryMethod = <<Placed(48, 3)>>, !.exDestination = <<Placed(51, 1)>>, !.echoText = <<Placed(52, 64)>>, !.customGroupId = <<Placed(116, 2)>>],
         sent  |-> Placed(1, 25) \o <<7, 0, 0, 0, 0, 0, 62, 2>> \o Placed(34, 84) ] >>

(* New Order Message writes every byte where the model places it, and reads it from there *)
LayoutNewOrderMessage ==
    \A at \in DOMAIN LaidNewOrderMessage :
        LET laid == LaidNewOrderMessage[at]
            read == DecodeNewOrderMessage(laid.sent)
        IN  /\ EncodeNewOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelOrderMessage ==
    LET first ==
            [ origClOrdId                  |-> Placed(1, 20),
              numberOfCancelOrderBitfields |-> 2,
              cancelOrderBitfield1         |-> <<1>>,
              cancelOrderBitfield2         |-> <<Placed(23, 1)>>,
              clearingFirm                 |-> <<Placed(24, 4)>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 20) \o <<2, 1>> \o Placed(23, 5) ],
       [ value |-> [first EXCEPT !.numberOfCancelOrderBitfields = 0, !.cancelOrderBitfield1 = << >>, !.cancelOrderBitfield2 = << >>, !.clearingFirm = << >>],
         sent  |-> Placed(1, 20) \o <<0>> ],
       [ value |-> [first EXCEPT !.numberOfCancelOrderBitfields = 1, !.cancelOrderBitfield2 = << >>, !.clearingFirm = <<Placed(23, 4)>>],
         sent  |-> Placed(1, 20) \o <<1, 1>> \o Placed(23, 4) ] >>

(* Cancel Order Message writes every byte where the model places it, and reads it from there *)
LayoutCancelOrderMessage ==
    \A at \in DOMAIN LaidCancelOrderMessage :
        LET laid == LaidCancelOrderMessage[at]
            read == DecodeCancelOrderMessage(laid.sent)
        IN  /\ EncodeCancelOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyOrderMessage ==
    LET first ==
            [ clOrdId                      |-> Placed(1, 20),
              origClOrdId                  |-> Placed(21, 20),
              numberOfModifyOrderBitfields |-> 2,
              modifyOrderBitfield1         |-> <<253>>,
              modifyOrderBitfield2         |-> <<3>>,
              clearingFirm                 |-> <<Placed(44, 4)>>,
              orderQty                     |-> <<Placed(48, 4)>>,
              price                        |-> <<Placed(52, 8)>>,
              ordType                      |-> <<Placed(60, 1)>>,
              cancelOrigOnReject           |-> <<Placed(61, 1)>>,
              execInst                     |-> <<Placed(62, 1)>>,
              side                         |-> <<Placed(63, 1)>>,
              maxFloor                     |-> <<Placed(64, 4)>>,
              stopPx                       |-> <<Placed(68, 8)>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 40) \o <<2, 253, 3>> \o Placed(44, 32) ],
       [ value |-> [first EXCEPT !.numberOfModifyOrderBitfields = 0, !.modifyOrderBitfield1 = << >>, !.modifyOrderBitfield2 = << >>, !.clearingFirm = << >>, !.orderQty = << >>, !.price = << >>, !.ordType = << >>, !.cancelOrigOnReject = << >>, !.execInst = << >>, !.side = << >>, !.maxFloor = << >>, !.stopPx = << >>],
         sent  |-> Placed(1, 40) \o <<0>> ],
       [ value |-> [first EXCEPT !.modifyOrderBitfield1 = <<169>>, !.modifyOrderBitfield2 = <<2>>, !.orderQty = << >>, !.price = <<Placed(48, 8)>>, !.ordType = << >>, !.cancelOrigOnReject = <<Placed(56, 1)>>, !.execInst = << >>, !.side = <<Placed(57, 1)>>, !.maxFloor = << >>, !.stopPx = <<Placed(58, 8)>>],
         sent  |-> Placed(1, 40) \o <<2, 169, 2>> \o Placed(44, 22) ],
       [ value |-> [first EXCEPT !.modifyOrderBitfield1 = <<49>>, !.orderQty = << >>, !.price = << >>, !.ordType = <<Placed(48, 1)>>, !.cancelOrigOnReject = <<Placed(49, 1)>>, !.execInst = << >>, !.side = << >>, !.maxFloor = <<Placed(50, 4)>>, !.stopPx = <<Placed(54, 8)>>],
         sent  |-> Placed(1, 40) \o <<2, 49, 3>> \o Placed(44, 18) ],
       [ value |-> [first EXCEPT !.numberOfModifyOrderBitfields = 1, !.modifyOrderBitfield1 = <<60>>, !.modifyOrderBitfield2 = << >>, !.clearingFirm = << >>, !.orderQty = <<Placed(43, 4)>>, !.price = <<Placed(47, 8)>>, !.ordType = <<Placed(55, 1)>>, !.cancelOrigOnReject = <<Placed(56, 1)>>, !.execInst = << >>, !.side = << >>, !.maxFloor = << >>, !.stopPx = << >>],
         sent  |-> Placed(1, 40) \o <<1, 60>> \o Placed(43, 14) ],
       [ value |-> [first EXCEPT !.modifyOrderBitfield1 = <<192>>, !.clearingFirm = << >>, !.orderQty = << >>, !.price = << >>, !.ordType = << >>, !.cancelOrigOnReject = << >>, !.execInst = <<Placed(44, 1)>>, !.side = <<Placed(45, 1)>>, !.maxFloor = <<Placed(46, 4)>>, !.stopPx = <<Placed(50, 8)>>],
         sent  |-> Placed(1, 40) \o <<2, 192, 3>> \o Placed(44, 14) ] >>

(* Modify Order Message writes every byte where the model places it, and reads it from there *)
LayoutModifyOrderMessage ==
    \A at \in DOMAIN LaidModifyOrderMessage :
        LET laid == LaidModifyOrderMessage[at]
            read == DecodeModifyOrderMessage(laid.sent)
        IN  /\ EncodeModifyOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Custom Group I Ds laid out: what each field holds, and the bytes the model sends it as *)
LaidCustomGroupIDs ==
    << [ value |-> [ customGroupId |-> Placed(1, 2) ],
         sent  |-> Placed(1, 2) ] >>

(* Custom Group I Ds writes every byte where the model places it, and reads it from there *)
LayoutCustomGroupIDs ==
    \A at \in DOMAIN LaidCustomGroupIDs :
        LET laid == LaidCustomGroupIDs[at]
            read == DecodeCustomGroupIDs(laid.sent)
        IN  /\ EncodeCustomGroupIDs(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Purge Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPurgeOrderMessage ==
    LET first ==
            [ reserved1                   |-> Placed(1, 1),
              numberOfPurgeOrderBitfields |-> 2,
              purgeOrderBitfield1         |-> <<21>>,
              purgeOrderBitfield2         |-> <<3>>,
              customGroupIDs              |-> <<LaidCustomGroupIDs[1].value, LaidCustomGroupIDs[1].value>>,
              clearingFirm                |-> <<Placed(10, 4)>>,
              massCancelInst              |-> <<Placed(14, 16)>>,
              massCancelId                |-> <<Placed(30, 20)>>,
              symbol                      |-> <<Placed(50, 8)>>,
              symbolSfx                   |-> <<Placed(58, 8)>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 1) \o <<2, 21, 3, 2>> \o LaidCustomGroupIDs[1].sent \o LaidCustomGroupIDs[1].sent \o Placed(10, 56) ],
       [ value |-> [first EXCEPT !.numberOfPurgeOrderBitfields = 0, !.purgeOrderBitfield1 = << >>, !.purgeOrderBitfield2 = << >>, !.clearingFirm = << >>, !.massCancelInst = << >>, !.massCancelId = << >>, !.symbol = << >>, !.symbolSfx = << >>],
         sent  |-> Placed(1, 1) \o <<0, 2>> \o LaidCustomGroupIDs[1].sent \o LaidCustomGroupIDs[1].sent ],
       [ value |-> [first EXCEPT !.purgeOrderBitfield1 = <<17>>, !.purgeOrderBitfield2 = <<2>>, !.massCancelInst = << >>, !.massCancelId = <<Placed(14, 20)>>, !.symbol = << >>, !.symbolSfx = <<Placed(34, 8)>>],
         sent  |-> Placed(1, 1) \o <<2, 17, 2, 2>> \o LaidCustomGroupIDs[1].sent \o LaidCustomGroupIDs[1].sent \o Placed(10, 32) ],
       [ value |-> [first EXCEPT !.purgeOrderBitfield1 = <<1>>, !.massCancelInst = << >>, !.massCancelId = << >>, !.symbol = <<Placed(14, 8)>>, !.symbolSfx = <<Placed(22, 8)>>],
         sent  |-> Placed(1, 1) \o <<2, 1, 3, 2>> \o LaidCustomGroupIDs[1].sent \o LaidCustomGroupIDs[1].sent \o Placed(10, 20) ],
       [ value |-> [first EXCEPT !.purgeOrderBitfield1 = <<20>>, !.clearingFirm = << >>, !.massCancelInst = <<Placed(10, 16)>>, !.massCancelId = <<Placed(26, 20)>>, !.symbol = <<Placed(46, 8)>>, !.symbolSfx = <<Placed(54, 8)>>],
         sent  |-> Placed(1, 1) \o <<2, 20, 3, 2>> \o LaidCustomGroupIDs[1].sent \o LaidCustomGroupIDs[1].sent \o Placed(10, 52) ] >>

(* Purge Order Message writes every byte where the model places it, and reads it from there *)
LayoutPurgeOrderMessage ==
    \A at \in DOMAIN LaidPurgeOrderMessage :
        LET laid == LaidPurgeOrderMessage[at]
            read == DecodePurgeOrderMessage(laid.sent)
        IN  /\ EncodePurgeOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Acknowledgment Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderAcknowledgmentMessage ==
    LET first ==
            [ transactTime            |-> Placed(1, 8),
              clOrdId                 |-> Placed(9, 20),
              orderId                 |-> Placed(29, 8),
              reserved1               |-> Placed(37, 1),
              numberOfReturnBitfields |-> 17,
              returnBitfield1         |-> <<255>>,
              returnBitfield2         |-> <<67>>,
              returnBitfield3         |-> <<255>>,
              returnBitfield4         |-> <<Placed(42, 1)>>,
              returnBitfield5         |-> <<255>>,
              returnBitfield6         |-> <<25>>,
              returnBitfield7         |-> <<1>>,
              returnBitfield8         |-> <<126>>,
              returnBitfield9         |-> <<Placed(47, 1)>>,
              returnBitfield10        |-> <<Placed(48, 1)>>,
              returnBitfield11        |-> <<Placed(49, 1)>>,
              returnBitfield12        |-> <<Placed(50, 1)>>,
              returnBitfield13        |-> <<Placed(51, 1)>>,
              returnBitfield14        |-> <<Placed(52, 1)>>,
              returnBitfield15        |-> <<Placed(53, 1)>>,
              returnBitfield16        |-> <<Placed(54, 1)>>,
              returnBitfield17        |-> <<Placed(55, 1)>>,
              side                    |-> <<Placed(56, 1)>>,
              pegDifference           |-> <<Placed(57, 8)>>,
              price                   |-> <<Placed(65, 8)>>,
              execInst                |-> <<Placed(73, 1)>>,
              ordType                 |-> <<Placed(74, 1)>>,
              timeInForce             |-> <<Placed(75, 1)>>,
              minQty                  |-> <<Placed(76, 4)>>,
              maxRemovePct            |-> <<Placed(80, 1)>>,
              symbol                  |-> <<Placed(81, 8)>>,
              symbolSfx               |-> <<Placed(89, 8)>>,
              capacity                |-> <<Placed(97, 1)>>,
              account                 |-> <<Placed(98, 16)>>,
              clearingFirm            |-> <<Placed(114, 4)>>,
              clearingAccount         |-> <<Placed(118, 4)>>,
              displayIndicator        |-> <<Placed(122, 1)>>,
              maxFloor                |-> <<Placed(123, 4)>>,
              discretionAmount        |-> <<Placed(127, 2)>>,
              orderQty                |-> <<Placed(129, 4)>>,
              preventMatch            |-> <<Placed(133, 3)>>,
              origClOrdId             |-> <<Placed(136, 20)>>,
              leavesQty               |-> <<Placed(156, 4)>>,
              lastShares              |-> <<Placed(160, 4)>>,
              lastPx                  |-> <<Placed(164, 8)>>,
              displayPrice            |-> <<Placed(172, 8)>>,
              workingPrice            |-> <<Placed(180, 8)>>,
              baseLiquidityIndicator  |-> <<Placed(188, 1)>>,
              expireTime              |-> <<Placed(189, 8)>>,
              secondaryOrderId        |-> <<Placed(197, 8)>>,
              attributedQuote         |-> <<Placed(205, 1)>>,
              extExecInst             |-> <<Placed(206, 1)>>,
              subLiquidityIndicator   |-> <<Placed(207, 1)>>,
              echoText                |-> <<Placed(208, 64)>>,
              stopPx                  |-> <<Placed(272, 8)>>,
              routingInst             |-> <<Placed(280, 4)>>,
              routStrategy            |-> <<Placed(284, 6)>>,
              routeDeliveryMethod     |-> <<Placed(290, 3)>>,
              exDestination           |-> <<Placed(293, 1)>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 37) \o <<17, 255, 67, 255>> \o Placed(42, 1) \o <<255, 25, 1, 126>> \o Placed(47, 247) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 0, !.returnBitfield1 = << >>, !.returnBitfield2 = << >>, !.returnBitfield3 = << >>, !.returnBitfield4 = << >>, !.returnBitfield5 = << >>, !.returnBitfield6 = << >>, !.returnBitfield7 = << >>, !.returnBitfield8 = << >>, !.returnBitfield9 = << >>, !.returnBitfield10 = << >>, !.returnBitfield11 = << >>, !.returnBitfield12 = << >>, !.returnBitfield13 = << >>, !.returnBitfield14 = << >>, !.returnBitfield15 = << >>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = << >>, !.account = << >>, !.clearingFirm = << >>, !.clearingAccount = << >>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = << >>, !.origClOrdId = << >>, !.leavesQty = << >>, !.lastShares = << >>, !.lastPx = << >>, !.displayPrice = << >>, !.workingPrice = << >>, !.baseLiquidityIndicator = << >>, !.expireTime = << >>, !.secondaryOrderId = << >>, !.attributedQuote = << >>, !.extExecInst = << >>, !.subLiquidityIndicator = << >>, !.echoText = << >>, !.stopPx = << >>, !.routingInst = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = << >>, !.exDestination = << >>],
         sent  |-> Placed(1, 37) \o <<0>> ],
       [ value |-> [first EXCEPT !.returnBitfield1 = <<170>>, !.returnBitfield2 = <<2>>, !.returnBitfield3 = <<85>>, !.returnBitfield5 = <<85>>, !.returnBitfield6 = <<17>>, !.returnBitfield7 = <<0>>, !.returnBitfield8 = <<42>>, !.side = << >>, !.pegDifference = <<Placed(56, 8)>>, !.price = << >>, !.execInst = <<Placed(64, 1)>>, !.ordType = << >>, !.timeInForce = <<Placed(65, 1)>>, !.minQty = << >>, !.maxRemovePct = <<Placed(66, 1)>>, !.symbol = << >>, !.symbolSfx = <<Placed(67, 8)>>, !.capacity = << >>, !.account = <<Placed(75, 16)>>, !.clearingFirm = << >>, !.clearingAccount = <<Placed(91, 4)>>, !.displayIndicator = << >>, !.maxFloor = <<Placed(95, 4)>>, !.discretionAmount = << >>, !.orderQty = <<Placed(99, 4)>>, !.preventMatch = << >>, !.origClOrdId = <<Placed(103, 20)>>, !.leavesQty = << >>, !.lastShares = <<Placed(123, 4)>>, !.lastPx = << >>, !.displayPrice = <<Placed(127, 8)>>, !.workingPrice = << >>, !.baseLiquidityIndicator = <<Placed(135, 1)>>, !.expireTime = << >>, !.secondaryOrderId = <<Placed(136, 8)>>, !.attributedQuote = << >>, !.extExecInst = <<Placed(144, 1)>>, !.subLiquidityIndicator = << >>, !.echoText = <<Placed(145, 64)>>, !.stopPx = << >>, !.routingInst = <<Placed(209, 4)>>, !.routStrategy = << >>, !.routeDeliveryMethod = <<Placed(213, 3)>>, !.exDestination = << >>],
         sent  |-> Placed(1, 37) \o <<17, 170, 2, 85>> \o Placed(42, 1) \o <<85, 17, 0, 42>> \o Placed(47, 169) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield1 = <<51>>, !.returnBitfield2 = <<3>>, !.returnBitfield3 = <<102>>, !.returnBitfield5 = <<102>>, !.returnBitfield6 = <<24>>, !.returnBitfield7 = <<0>>, !.returnBitfield8 = <<76>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = <<Placed(54, 1)>>, !.pegDifference = <<Placed(55, 8)>>, !.price = << >>, !.execInst = << >>, !.ordType = <<Placed(63, 1)>>, !.timeInForce = <<Placed(64, 1)>>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = <<Placed(65, 8)>>, !.symbolSfx = <<Placed(73, 8)>>, !.capacity = << >>, !.account = << >>, !.clearingFirm = <<Placed(81, 4)>>, !.clearingAccount = <<Placed(85, 4)>>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = <<Placed(89, 2)>>, !.orderQty = <<Placed(91, 4)>>, !.preventMatch = << >>, !.origClOrdId = << >>, !.leavesQty = <<Placed(95, 4)>>, !.lastShares = <<Placed(99, 4)>>, !.lastPx = << >>, !.displayPrice = << >>, !.workingPrice = <<Placed(103, 8)>>, !.baseLiquidityIndicator = <<Placed(111, 1)>>, !.expireTime = << >>, !.secondaryOrderId = << >>, !.attributedQuote = <<Placed(112, 1)>>, !.extExecInst = <<Placed(113, 1)>>, !.subLiquidityIndicator = << >>, !.echoText = << >>, !.stopPx = <<Placed(114, 8)>>, !.routingInst = <<Placed(122, 4)>>, !.routStrategy = << >>, !.routeDeliveryMethod = << >>, !.exDestination = <<Placed(126, 1)>>],
         sent  |-> Placed(1, 37) \o <<15, 51, 3, 102>> \o Placed(42, 1) \o <<102, 24, 0, 76>> \o Placed(47, 80) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield1 = <<60>>, !.returnBitfield2 = <<64>>, !.returnBitfield3 = <<135>>, !.returnBitfield5 = <<135>>, !.returnBitfield7 = <<0>>, !.returnBitfield8 = <<112>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = <<Placed(54, 8)>>, !.execInst = <<Placed(62, 1)>>, !.ordType = <<Placed(63, 1)>>, !.timeInForce = <<Placed(64, 1)>>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = <<Placed(65, 1)>>, !.account = <<Placed(66, 16)>>, !.clearingFirm = <<Placed(82, 4)>>, !.clearingAccount = <<Placed(86, 4)>>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = <<Placed(90, 3)>>, !.origClOrdId = <<Placed(93, 20)>>, !.leavesQty = <<Placed(113, 4)>>, !.lastShares = <<Placed(117, 4)>>, !.lastPx = << >>, !.displayPrice = << >>, !.workingPrice = << >>, !.baseLiquidityIndicator = << >>, !.expireTime = <<Placed(121, 8)>>, !.secondaryOrderId = <<Placed(129, 8)>>, !.attributedQuote = <<Placed(137, 1)>>, !.extExecInst = <<Placed(138, 1)>>, !.subLiquidityIndicator = << >>, !.echoText = << >>, !.stopPx = << >>, !.routingInst = << >>, !.routStrategy = <<Placed(139, 6)>>, !.routeDeliveryMethod = <<Placed(145, 3)>>, !.exDestination = <<Placed(148, 1)>>],
         sent  |-> Placed(1, 37) \o <<15, 60, 64, 135>> \o Placed(42, 1) \o <<135, 25, 0, 112>> \o Placed(47, 102) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield1 = <<192>>, !.returnBitfield3 = <<7>>, !.returnBitfield5 = <<248>>, !.returnBitfield7 = <<0>>, !.returnBitfield8 = <<0>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = <<Placed(54, 4)>>, !.maxRemovePct = <<Placed(58, 1)>>, !.symbol = <<Placed(59, 8)>>, !.symbolSfx = <<Placed(67, 8)>>, !.capacity = <<Placed(75, 1)>>, !.account = <<Placed(76, 16)>>, !.clearingFirm = <<Placed(92, 4)>>, !.clearingAccount = <<Placed(96, 4)>>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = << >>, !.origClOrdId = << >>, !.leavesQty = << >>, !.lastShares = << >>, !.lastPx = <<Placed(100, 8)>>, !.displayPrice = <<Placed(108, 8)>>, !.workingPrice = <<Placed(116, 8)>>, !.baseLiquidityIndicator = <<Placed(124, 1)>>, !.expireTime = <<Placed(125, 8)>>, !.secondaryOrderId = <<Placed(133, 8)>>, !.attributedQuote = <<Placed(141, 1)>>, !.extExecInst = <<Placed(142, 1)>>, !.subLiquidityIndicator = << >>, !.echoText = << >>, !.stopPx = << >>, !.routingInst = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = << >>, !.exDestination = << >>],
         sent  |-> Placed(1, 37) \o <<15, 192, 67, 7>> \o Placed(42, 1) \o <<248, 25, 0, 0>> \o Placed(47, 96) ],
       [ value |-> [first EXCEPT !.returnBitfield3 = <<7>>, !.returnBitfield5 = <<0>>, !.returnBitfield6 = <<0>>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = << >>, !.origClOrdId = << >>, !.leavesQty = << >>, !.lastShares = << >>, !.lastPx = << >>, !.displayPrice = << >>, !.workingPrice = << >>, !.baseLiquidityIndicator = << >>, !.expireTime = << >>, !.secondaryOrderId = << >>, !.attributedQuote = << >>, !.extExecInst = << >>, !.subLiquidityIndicator = <<Placed(122, 1)>>, !.echoText = <<Placed(123, 64)>>, !.stopPx = <<Placed(187, 8)>>, !.routingInst = <<Placed(195, 4)>>, !.routStrategy = <<Placed(199, 6)>>, !.routeDeliveryMethod = <<Placed(205, 3)>>, !.exDestination = <<Placed(208, 1)>>],
         sent  |-> Placed(1, 37) \o <<17, 255, 67, 7>> \o Placed(42, 1) \o <<0, 0, 1, 126>> \o Placed(47, 162) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield1 = <<0>>, !.returnBitfield2 = <<0>>, !.returnBitfield3 = <<248>>, !.returnBitfield9 = << >>, !.returnBitfield10 = << >>, !.returnBitfield11 = << >>, !.returnBitfield12 = << >>, !.returnBitfield13 = << >>, !.returnBitfield14 = << >>, !.returnBitfield15 = << >>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = << >>, !.account = << >>, !.clearingFirm = << >>, !.clearingAccount = << >>, !.displayIndicator = <<Placed(47, 1)>>, !.maxFloor = <<Placed(48, 4)>>, !.discretionAmount = <<Placed(52, 2)>>, !.orderQty = <<Placed(54, 4)>>, !.preventMatch = <<Placed(58, 3)>>, !.origClOrdId = <<Placed(61, 20)>>, !.leavesQty = <<Placed(81, 4)>>, !.lastShares = <<Placed(85, 4)>>, !.lastPx = <<Placed(89, 8)>>, !.displayPrice = <<Placed(97, 8)>>, !.workingPrice = <<Placed(105, 8)>>, !.baseLiquidityIndicator = <<Placed(113, 1)>>, !.expireTime = <<Placed(114, 8)>>, !.secondaryOrderId = <<Placed(122, 8)>>, !.attributedQuote = <<Placed(130, 1)>>, !.extExecInst = <<Placed(131, 1)>>, !.subLiquidityIndicator = <<Placed(132, 1)>>, !.echoText = <<Placed(133, 64)>>, !.stopPx = <<Placed(197, 8)>>, !.routingInst = <<Placed(205, 4)>>, !.routStrategy = <<Placed(209, 6)>>, !.routeDeliveryMethod = <<Placed(215, 3)>>, !.exDestination = <<Placed(218, 1)>>],
         sent  |-> Placed(1, 37) \o <<8, 0, 0, 248>> \o Placed(42, 1) \o <<255, 25, 1, 126>> \o Placed(47, 172) ],
       [ value |-> [first EXCEPT !.transactTime = Paged(1, 8), !.clOrdId = Paged(9, 20), !.orderId = Paged(29, 8), !.reserved1 = Paged(37, 1), !.returnBitfield4 = <<Paged(42, 1)>>, !.returnBitfield9 = <<Paged(47, 1)>>, !.returnBitfield10 = <<Paged(48, 1)>>, !.returnBitfield11 = <<Paged(49, 1)>>, !.returnBitfield12 = <<Paged(50, 1)>>, !.returnBitfield13 = <<Paged(51, 1)>>, !.returnBitfield14 = <<Paged(52, 1)>>, !.returnBitfield15 = <<Paged(53, 1)>>, !.returnBitfield16 = <<Paged(54, 1)>>, !.returnBitfield17 = <<Paged(55, 1)>>, !.side = <<Paged(56, 1)>>, !.pegDifference = <<Paged(57, 8)>>, !.price = <<Paged(65, 8)>>, !.execInst = <<Paged(73, 1)>>, !.ordType = <<Paged(74, 1)>>, !.timeInForce = <<Paged(75, 1)>>, !.minQty = <<Paged(76, 4)>>, !.maxRemovePct = <<Paged(80, 1)>>, !.symbol = <<Paged(81, 8)>>, !.symbolSfx = <<Paged(89, 8)>>, !.capacity = <<Paged(97, 1)>>, !.account = <<Paged(98, 16)>>, !.clearingFirm = <<Paged(114, 4)>>, !.clearingAccount = <<Paged(118, 4)>>, !.displayIndicator = <<Paged(122, 1)>>, !.maxFloor = <<Paged(123, 4)>>, !.discretionAmount = <<Paged(127, 2)>>, !.orderQty = <<Paged(129, 4)>>, !.preventMatch = <<Paged(133, 3)>>, !.origClOrdId = <<Paged(136, 20)>>, !.leavesQty = <<Paged(156, 4)>>, !.lastShares = <<Paged(160, 4)>>, !.lastPx = <<Paged(164, 8)>>, !.displayPrice = <<Paged(172, 8)>>, !.workingPrice = <<Paged(180, 8)>>, !.baseLiquidityIndicator = <<Paged(188, 1)>>, !.expireTime = <<Paged(189, 8)>>, !.secondaryOrderId = <<Paged(197, 8)>>, !.attributedQuote = <<Paged(205, 1)>>, !.extExecInst = <<Paged(206, 1)>>, !.subLiquidityIndicator = <<Paged(207, 1)>>, !.echoText = <<Paged(208, 64)>>, !.stopPx = <<Paged(272, 8)>>, !.routingInst = <<Paged(280, 4)>>, !.routStrategy = <<Paged(284, 6)>>, !.routeDeliveryMethod = <<Paged(290, 3)>>, !.exDestination = <<Paged(293, 1)>>],
         sent  |-> Paged(1, 37) \o <<17, 255, 67, 255>> \o Paged(42, 1) \o <<255, 25, 1, 126>> \o Paged(47, 247) ] >>

(* Order Acknowledgment Message writes every byte where the model places it, and reads it from there *)
LayoutOrderAcknowledgmentMessage ==
    \A at \in DOMAIN LaidOrderAcknowledgmentMessage :
        LET laid == LaidOrderAcknowledgmentMessage[at]
            read == DecodeOrderAcknowledgmentMessage(laid.sent)
        IN  /\ EncodeOrderAcknowledgmentMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Rejected Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderRejectedMessage ==
    LET first ==
            [ transactionTime         |-> Placed(1, 8),
              clOrdId                 |-> Placed(9, 20),
              orderRejectReason       |-> Placed(29, 1),
              text                    |-> Placed(30, 60),
              reserved1               |-> Placed(90, 1),
              numberOfReturnBitfields |-> 17,
              returnBitfield1         |-> <<255>>,
              returnBitfield2         |-> <<67>>,
              returnBitfield3         |-> <<255>>,
              returnBitfield4         |-> <<Placed(95, 1)>>,
              returnBitfield5         |-> <<Placed(96, 1)>>,
              returnBitfield6         |-> <<25>>,
              returnBitfield7         |-> <<Placed(98, 1)>>,
              returnBitfield8         |-> <<126>>,
              returnBitfield9         |-> <<Placed(100, 1)>>,
              returnBitfield10        |-> <<Placed(101, 1)>>,
              returnBitfield11        |-> <<Placed(102, 1)>>,
              returnBitfield12        |-> <<Placed(103, 1)>>,
              returnBitfield13        |-> <<Placed(104, 1)>>,
              returnBitfield14        |-> <<Placed(105, 1)>>,
              returnBitfield15        |-> <<Placed(106, 1)>>,
              returnBitfield16        |-> <<Placed(107, 1)>>,
              returnBitfield17        |-> <<Placed(108, 1)>>,
              side                    |-> <<Placed(109, 1)>>,
              pegDifference           |-> <<Placed(110, 8)>>,
              price                   |-> <<Placed(118, 8)>>,
              execInst                |-> <<Placed(126, 1)>>,
              ordType                 |-> <<Placed(127, 1)>>,
              timeInForce             |-> <<Placed(128, 1)>>,
              minQty                  |-> <<Placed(129, 4)>>,
              maxRemovePct            |-> <<Placed(133, 1)>>,
              symbol                  |-> <<Placed(134, 8)>>,
              symbolSfx               |-> <<Placed(142, 8)>>,
              capacity                |-> <<Placed(150, 1)>>,
              account                 |-> <<Placed(151, 16)>>,
              clearingFirm            |-> <<Placed(167, 4)>>,
              clearingAccount         |-> <<Placed(171, 4)>>,
              displayIndicator        |-> <<Placed(175, 1)>>,
              maxFloor                |-> <<Placed(176, 4)>>,
              discretionAmount        |-> <<Placed(180, 2)>>,
              orderQty                |-> <<Placed(182, 4)>>,
              preventMatch            |-> <<Placed(186, 3)>>,
              secondaryOrderId        |-> <<Placed(189, 8)>>,
              attributedQuote         |-> <<Placed(197, 1)>>,
              extExecInst             |-> <<Placed(198, 1)>>,
              echoText                |-> <<Placed(199, 64)>>,
              stopPx                  |-> <<Placed(263, 8)>>,
              routingInst             |-> <<Placed(271, 4)>>,
              routStrategy            |-> <<Placed(275, 6)>>,
              routeDeliveryMethod     |-> <<Placed(281, 3)>>,
              exDestination           |-> <<Placed(284, 1)>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 90) \o <<17, 255, 67, 255>> \o Placed(95, 2) \o <<25>> \o Placed(98, 1) \o <<126>> \o Placed(100, 185) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 0, !.returnBitfield1 = << >>, !.returnBitfield2 = << >>, !.returnBitfield3 = << >>, !.returnBitfield4 = << >>, !.returnBitfield5 = << >>, !.returnBitfield6 = << >>, !.returnBitfield7 = << >>, !.returnBitfield8 = << >>, !.returnBitfield9 = << >>, !.returnBitfield10 = << >>, !.returnBitfield11 = << >>, !.returnBitfield12 = << >>, !.returnBitfield13 = << >>, !.returnBitfield14 = << >>, !.returnBitfield15 = << >>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = << >>, !.account = << >>, !.clearingFirm = << >>, !.clearingAccount = << >>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = << >>, !.secondaryOrderId = << >>, !.attributedQuote = << >>, !.extExecInst = << >>, !.echoText = << >>, !.stopPx = << >>, !.routingInst = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = << >>, !.exDestination = << >>],
         sent  |-> Placed(1, 90) \o <<0>> ],
       [ value |-> [first EXCEPT !.returnBitfield1 = <<170>>, !.returnBitfield2 = <<2>>, !.returnBitfield3 = <<85>>, !.returnBitfield6 = <<17>>, !.returnBitfield8 = <<84>>, !.side = << >>, !.pegDifference = <<Placed(109, 8)>>, !.price = << >>, !.execInst = <<Placed(117, 1)>>, !.ordType = << >>, !.timeInForce = <<Placed(118, 1)>>, !.minQty = << >>, !.maxRemovePct = <<Placed(119, 1)>>, !.symbol = << >>, !.symbolSfx = <<Placed(120, 8)>>, !.capacity = << >>, !.account = <<Placed(128, 16)>>, !.clearingFirm = << >>, !.clearingAccount = <<Placed(144, 4)>>, !.displayIndicator = << >>, !.maxFloor = <<Placed(148, 4)>>, !.discretionAmount = << >>, !.orderQty = <<Placed(152, 4)>>, !.preventMatch = << >>, !.secondaryOrderId = <<Placed(156, 8)>>, !.attributedQuote = << >>, !.extExecInst = <<Placed(164, 1)>>, !.echoText = << >>, !.stopPx = <<Placed(165, 8)>>, !.routingInst = << >>, !.routStrategy = <<Placed(173, 6)>>, !.routeDeliveryMethod = << >>, !.exDestination = <<Placed(179, 1)>>],
         sent  |-> Placed(1, 90) \o <<17, 170, 2, 85>> \o Placed(95, 2) \o <<17>> \o Placed(98, 1) \o <<84>> \o Placed(100, 80) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield1 = <<51>>, !.returnBitfield2 = <<3>>, !.returnBitfield3 = <<102>>, !.returnBitfield6 = <<24>>, !.returnBitfield8 = <<24>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = <<Placed(107, 1)>>, !.pegDifference = <<Placed(108, 8)>>, !.price = << >>, !.execInst = << >>, !.ordType = <<Placed(116, 1)>>, !.timeInForce = <<Placed(117, 1)>>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = <<Placed(118, 8)>>, !.symbolSfx = <<Placed(126, 8)>>, !.capacity = << >>, !.account = << >>, !.clearingFirm = <<Placed(134, 4)>>, !.clearingAccount = <<Placed(138, 4)>>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = <<Placed(142, 2)>>, !.orderQty = <<Placed(144, 4)>>, !.preventMatch = << >>, !.secondaryOrderId = << >>, !.attributedQuote = <<Placed(148, 1)>>, !.extExecInst = <<Placed(149, 1)>>, !.echoText = << >>, !.stopPx = << >>, !.routingInst = <<Placed(150, 4)>>, !.routStrategy = <<Placed(154, 6)>>, !.routeDeliveryMethod = << >>, !.exDestination = << >>],
         sent  |-> Placed(1, 90) \o <<15, 51, 3, 102>> \o Placed(95, 2) \o <<24>> \o Placed(98, 1) \o <<24>> \o Placed(100, 60) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield1 = <<60>>, !.returnBitfield2 = <<64>>, !.returnBitfield3 = <<135>>, !.returnBitfield8 = <<96>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = <<Placed(107, 8)>>, !.execInst = <<Placed(115, 1)>>, !.ordType = <<Placed(116, 1)>>, !.timeInForce = <<Placed(117, 1)>>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = <<Placed(118, 1)>>, !.account = <<Placed(119, 16)>>, !.clearingFirm = <<Placed(135, 4)>>, !.clearingAccount = <<Placed(139, 4)>>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = <<Placed(143, 3)>>, !.secondaryOrderId = <<Placed(146, 8)>>, !.attributedQuote = <<Placed(154, 1)>>, !.extExecInst = <<Placed(155, 1)>>, !.echoText = << >>, !.stopPx = << >>, !.routingInst = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = <<Placed(156, 3)>>, !.exDestination = <<Placed(159, 1)>>],
         sent  |-> Placed(1, 90) \o <<15, 60, 64, 135>> \o Placed(95, 2) \o <<25>> \o Placed(98, 1) \o <<96>> \o Placed(100, 60) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield1 = <<192>>, !.returnBitfield3 = <<7>>, !.returnBitfield6 = <<0>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = <<Placed(107, 4)>>, !.maxRemovePct = <<Placed(111, 1)>>, !.symbol = <<Placed(112, 8)>>, !.symbolSfx = <<Placed(120, 8)>>, !.capacity = <<Placed(128, 1)>>, !.account = <<Placed(129, 16)>>, !.clearingFirm = <<Placed(145, 4)>>, !.clearingAccount = <<Placed(149, 4)>>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = << >>, !.secondaryOrderId = << >>, !.attributedQuote = << >>, !.extExecInst = << >>, !.echoText = <<Placed(153, 64)>>, !.stopPx = <<Placed(217, 8)>>, !.routingInst = <<Placed(225, 4)>>, !.routStrategy = <<Placed(229, 6)>>, !.routeDeliveryMethod = <<Placed(235, 3)>>, !.exDestination = <<Placed(238, 1)>>],
         sent  |-> Placed(1, 90) \o <<15, 192, 67, 7>> \o Placed(95, 2) \o <<0>> \o Placed(98, 1) \o <<126>> \o Placed(100, 139) ],
       [ value |-> [first EXCEPT !.returnBitfield3 = <<7>>, !.returnBitfield6 = <<0>>, !.returnBitfield8 = <<0>>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = << >>, !.secondaryOrderId = << >>, !.attributedQuote = << >>, !.extExecInst = << >>, !.echoText = << >>, !.stopPx = << >>, !.routingInst = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = << >>, !.exDestination = << >>],
         sent  |-> Placed(1, 90) \o <<17, 255, 67, 7>> \o Placed(95, 2) \o <<0>> \o Placed(98, 1) \o <<0>> \o Placed(100, 75) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield1 = <<0>>, !.returnBitfield2 = <<0>>, !.returnBitfield3 = <<248>>, !.returnBitfield9 = << >>, !.returnBitfield10 = << >>, !.returnBitfield11 = << >>, !.returnBitfield12 = << >>, !.returnBitfield13 = << >>, !.returnBitfield14 = << >>, !.returnBitfield15 = << >>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = << >>, !.account = << >>, !.clearingFirm = << >>, !.clearingAccount = << >>, !.displayIndicator = <<Placed(100, 1)>>, !.maxFloor = <<Placed(101, 4)>>, !.discretionAmount = <<Placed(105, 2)>>, !.orderQty = <<Placed(107, 4)>>, !.preventMatch = <<Placed(111, 3)>>, !.secondaryOrderId = <<Placed(114, 8)>>, !.attributedQuote = <<Placed(122, 1)>>, !.extExecInst = <<Placed(123, 1)>>, !.echoText = <<Placed(124, 64)>>, !.stopPx = <<Placed(188, 8)>>, !.routingInst = <<Placed(196, 4)>>, !.routStrategy = <<Placed(200, 6)>>, !.routeDeliveryMethod = <<Placed(206, 3)>>, !.exDestination = <<Placed(209, 1)>>],
         sent  |-> Placed(1, 90) \o <<8, 0, 0, 248>> \o Placed(95, 2) \o <<25>> \o Placed(98, 1) \o <<126>> \o Placed(100, 110) ],
       [ value |-> [first EXCEPT !.transactionTime = Paged(1, 8), !.clOrdId = Paged(9, 20), !.orderRejectReason = Paged(29, 1), !.text = Paged(30, 60), !.reserved1 = Paged(90, 1), !.returnBitfield4 = <<Paged(95, 1)>>, !.returnBitfield5 = <<Paged(96, 1)>>, !.returnBitfield7 = <<Paged(98, 1)>>, !.returnBitfield9 = <<Paged(100, 1)>>, !.returnBitfield10 = <<Paged(101, 1)>>, !.returnBitfield11 = <<Paged(102, 1)>>, !.returnBitfield12 = <<Paged(103, 1)>>, !.returnBitfield13 = <<Paged(104, 1)>>, !.returnBitfield14 = <<Paged(105, 1)>>, !.returnBitfield15 = <<Paged(106, 1)>>, !.returnBitfield16 = <<Paged(107, 1)>>, !.returnBitfield17 = <<Paged(108, 1)>>, !.side = <<Paged(109, 1)>>, !.pegDifference = <<Paged(110, 8)>>, !.price = <<Paged(118, 8)>>, !.execInst = <<Paged(126, 1)>>, !.ordType = <<Paged(127, 1)>>, !.timeInForce = <<Paged(128, 1)>>, !.minQty = <<Paged(129, 4)>>, !.maxRemovePct = <<Paged(133, 1)>>, !.symbol = <<Paged(134, 8)>>, !.symbolSfx = <<Paged(142, 8)>>, !.capacity = <<Paged(150, 1)>>, !.account = <<Paged(151, 16)>>, !.clearingFirm = <<Paged(167, 4)>>, !.clearingAccount = <<Paged(171, 4)>>, !.displayIndicator = <<Paged(175, 1)>>, !.maxFloor = <<Paged(176, 4)>>, !.discretionAmount = <<Paged(180, 2)>>, !.orderQty = <<Paged(182, 4)>>, !.preventMatch = <<Paged(186, 3)>>, !.secondaryOrderId = <<Paged(189, 8)>>, !.attributedQuote = <<Paged(197, 1)>>, !.extExecInst = <<Paged(198, 1)>>, !.echoText = <<Paged(199, 64)>>, !.stopPx = <<Paged(263, 8)>>, !.routingInst = <<Paged(271, 4)>>, !.routStrategy = <<Paged(275, 6)>>, !.routeDeliveryMethod = <<Paged(281, 3)>>, !.exDestination = <<Paged(284, 1)>>],
         sent  |-> Paged(1, 90) \o <<17, 255, 67, 255>> \o Paged(95, 2) \o <<25>> \o Paged(98, 1) \o <<126>> \o Paged(100, 185) ] >>

(* Order Rejected Message writes every byte where the model places it, and reads it from there *)
LayoutOrderRejectedMessage ==
    \A at \in DOMAIN LaidOrderRejectedMessage :
        LET laid == LaidOrderRejectedMessage[at]
            read == DecodeOrderRejectedMessage(laid.sent)
        IN  /\ EncodeOrderRejectedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Modified Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderModifiedMessage ==
    LET first ==
            [ transactionTime         |-> Placed(1, 8),
              clOrdId                 |-> Placed(9, 20),
              orderId                 |-> Placed(29, 8),
              reserved1               |-> Placed(37, 1),
              numberOfReturnBitfields |-> 17,
              returnBitfield1         |-> <<255>>,
              returnBitfield2         |-> <<1>>,
              returnBitfield3         |-> <<255>>,
              returnBitfield4         |-> <<Placed(42, 1)>>,
              returnBitfield5         |-> <<255>>,
              returnBitfield6         |-> <<25>>,
              returnBitfield7         |-> <<Placed(45, 1)>>,
              returnBitfield8         |-> <<126>>,
              returnBitfield9         |-> <<Placed(47, 1)>>,
              returnBitfield10        |-> <<Placed(48, 1)>>,
              returnBitfield11        |-> <<Placed(49, 1)>>,
              returnBitfield12        |-> <<Placed(50, 1)>>,
              returnBitfield13        |-> <<Placed(51, 1)>>,
              returnBitfield14        |-> <<Placed(52, 1)>>,
              returnBitfield15        |-> <<Placed(53, 1)>>,
              returnBitfield16        |-> <<Placed(54, 1)>>,
              returnBitfield17        |-> <<Placed(55, 1)>>,
              side                    |-> <<Placed(56, 1)>>,
              pegDifference           |-> <<Placed(57, 8)>>,
              price                   |-> <<Placed(65, 8)>>,
              execInst                |-> <<Placed(73, 1)>>,
              ordType                 |-> <<Placed(74, 1)>>,
              timeInForce             |-> <<Placed(75, 1)>>,
              minQty                  |-> <<Placed(76, 4)>>,
              maxRemovePct            |-> <<Placed(80, 1)>>,
              symbol                  |-> <<Placed(81, 8)>>,
              account                 |-> <<Placed(89, 16)>>,
              clearingFirm            |-> <<Placed(105, 4)>>,
              clearingAccount         |-> <<Placed(109, 4)>>,
              displayIndicator        |-> <<Placed(113, 1)>>,
              maxFloor                |-> <<Placed(114, 4)>>,
              discretionAmount        |-> <<Placed(118, 2)>>,
              orderQty                |-> <<Placed(120, 4)>>,
              preventMatch            |-> <<Placed(124, 3)>>,
              origClOrdId             |-> <<Placed(127, 20)>>,
              leavesQty               |-> <<Placed(147, 4)>>,
              lastShares              |-> <<Placed(151, 4)>>,
              lastPx                  |-> <<Placed(155, 8)>>,
              displayPrice            |-> <<Placed(163, 8)>>,
              workingPrice            |-> <<Placed(171, 8)>>,
              baseLiquidityIndicator  |-> <<Placed(179, 1)>>,
              expireTime              |-> <<Placed(180, 8)>>,
              secondaryOrderId        |-> <<Placed(188, 8)>>,
              attributedQuote         |-> <<Placed(196, 1)>>,
              extExecInst             |-> <<Placed(197, 1)>>,
              echoText                |-> <<Placed(198, 64)>>,
              stopPx                  |-> <<Placed(262, 8)>>,
              routingInst             |-> <<Placed(270, 4)>>,
              routStrategy            |-> <<Placed(274, 6)>>,
              routeDeliveryMethod     |-> <<Placed(280, 3)>>,
              exDestination           |-> <<Placed(283, 1)>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 37) \o <<17, 255, 1, 255>> \o Placed(42, 1) \o <<255, 25>> \o Placed(45, 1) \o <<126>> \o Placed(47, 237) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 0, !.returnBitfield1 = << >>, !.returnBitfield2 = << >>, !.returnBitfield3 = << >>, !.returnBitfield4 = << >>, !.returnBitfield5 = << >>, !.returnBitfield6 = << >>, !.returnBitfield7 = << >>, !.returnBitfield8 = << >>, !.returnBitfield9 = << >>, !.returnBitfield10 = << >>, !.returnBitfield11 = << >>, !.returnBitfield12 = << >>, !.returnBitfield13 = << >>, !.returnBitfield14 = << >>, !.returnBitfield15 = << >>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = << >>, !.account = << >>, !.clearingFirm = << >>, !.clearingAccount = << >>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = << >>, !.origClOrdId = << >>, !.leavesQty = << >>, !.lastShares = << >>, !.lastPx = << >>, !.displayPrice = << >>, !.workingPrice = << >>, !.baseLiquidityIndicator = << >>, !.expireTime = << >>, !.secondaryOrderId = << >>, !.attributedQuote = << >>, !.extExecInst = << >>, !.echoText = << >>, !.stopPx = << >>, !.routingInst = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = << >>, !.exDestination = << >>],
         sent  |-> Placed(1, 37) \o <<0>> ],
       [ value |-> [first EXCEPT !.returnBitfield1 = <<170>>, !.returnBitfield2 = <<0>>, !.returnBitfield3 = <<85>>, !.returnBitfield5 = <<85>>, !.returnBitfield6 = <<17>>, !.returnBitfield8 = <<84>>, !.side = << >>, !.pegDifference = <<Placed(56, 8)>>, !.price = << >>, !.execInst = <<Placed(64, 1)>>, !.ordType = << >>, !.timeInForce = <<Placed(65, 1)>>, !.minQty = << >>, !.maxRemovePct = <<Placed(66, 1)>>, !.symbol = << >>, !.account = <<Placed(67, 16)>>, !.clearingFirm = << >>, !.clearingAccount = <<Placed(83, 4)>>, !.displayIndicator = << >>, !.maxFloor = <<Placed(87, 4)>>, !.discretionAmount = << >>, !.orderQty = <<Placed(91, 4)>>, !.preventMatch = << >>, !.origClOrdId = <<Placed(95, 20)>>, !.leavesQty = << >>, !.lastShares = <<Placed(115, 4)>>, !.lastPx = << >>, !.displayPrice = <<Placed(119, 8)>>, !.workingPrice = << >>, !.baseLiquidityIndicator = <<Placed(127, 1)>>, !.expireTime = << >>, !.secondaryOrderId = <<Placed(128, 8)>>, !.attributedQuote = << >>, !.extExecInst = <<Placed(136, 1)>>, !.echoText = << >>, !.stopPx = <<Placed(137, 8)>>, !.routingInst = << >>, !.routStrategy = <<Placed(145, 6)>>, !.routeDeliveryMethod = << >>, !.exDestination = <<Placed(151, 1)>>],
         sent  |-> Placed(1, 37) \o <<17, 170, 0, 85>> \o Placed(42, 1) \o <<85, 17>> \o Placed(45, 1) \o <<84>> \o Placed(47, 105) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield1 = <<51>>, !.returnBitfield3 = <<153>>, !.returnBitfield5 = <<153>>, !.returnBitfield6 = <<1>>, !.returnBitfield8 = <<102>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = <<Placed(54, 1)>>, !.pegDifference = <<Placed(55, 8)>>, !.price = << >>, !.execInst = << >>, !.ordType = <<Placed(63, 1)>>, !.timeInForce = <<Placed(64, 1)>>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = <<Placed(65, 8)>>, !.account = <<Placed(73, 16)>>, !.clearingFirm = << >>, !.clearingAccount = << >>, !.displayIndicator = <<Placed(89, 1)>>, !.maxFloor = <<Placed(90, 4)>>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = <<Placed(94, 3)>>, !.origClOrdId = <<Placed(97, 20)>>, !.leavesQty = << >>, !.lastShares = << >>, !.lastPx = <<Placed(117, 8)>>, !.displayPrice = <<Placed(125, 8)>>, !.workingPrice = << >>, !.baseLiquidityIndicator = << >>, !.expireTime = <<Placed(133, 8)>>, !.secondaryOrderId = <<Placed(141, 8)>>, !.attributedQuote = << >>, !.extExecInst = << >>, !.echoText = <<Placed(149, 64)>>, !.stopPx = <<Placed(213, 8)>>, !.routingInst = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = <<Placed(221, 3)>>, !.exDestination = <<Placed(224, 1)>>],
         sent  |-> Placed(1, 37) \o <<15, 51, 1, 153>> \o Placed(42, 1) \o <<153, 1>> \o Placed(45, 1) \o <<102>> \o Placed(47, 178) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield1 = <<60>>, !.returnBitfield2 = <<0>>, !.returnBitfield3 = <<30>>, !.returnBitfield5 = <<30>>, !.returnBitfield6 = <<24>>, !.returnBitfield8 = <<6>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = <<Placed(54, 8)>>, !.execInst = <<Placed(62, 1)>>, !.ordType = <<Placed(63, 1)>>, !.timeInForce = <<Placed(64, 1)>>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = << >>, !.account = << >>, !.clearingFirm = <<Placed(65, 4)>>, !.clearingAccount = <<Placed(69, 4)>>, !.displayIndicator = <<Placed(73, 1)>>, !.maxFloor = <<Placed(74, 4)>>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = << >>, !.origClOrdId = << >>, !.leavesQty = <<Placed(78, 4)>>, !.lastShares = <<Placed(82, 4)>>, !.lastPx = <<Placed(86, 8)>>, !.displayPrice = <<Placed(94, 8)>>, !.workingPrice = << >>, !.baseLiquidityIndicator = << >>, !.expireTime = << >>, !.secondaryOrderId = << >>, !.attributedQuote = <<Placed(102, 1)>>, !.extExecInst = <<Placed(103, 1)>>, !.echoText = <<Placed(104, 64)>>, !.stopPx = <<Placed(168, 8)>>, !.routingInst = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = << >>, !.exDestination = << >>],
         sent  |-> Placed(1, 37) \o <<15, 60, 0, 30>> \o Placed(42, 1) \o <<30, 24>> \o Placed(45, 1) \o <<6>> \o Placed(47, 129) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield1 = <<192>>, !.returnBitfield3 = <<31>>, !.returnBitfield5 = <<224>>, !.returnBitfield8 = <<6>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = <<Placed(54, 4)>>, !.maxRemovePct = <<Placed(58, 1)>>, !.symbol = <<Placed(59, 8)>>, !.account = <<Placed(67, 16)>>, !.clearingFirm = <<Placed(83, 4)>>, !.clearingAccount = <<Placed(87, 4)>>, !.displayIndicator = <<Placed(91, 1)>>, !.maxFloor = <<Placed(92, 4)>>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = << >>, !.origClOrdId = << >>, !.leavesQty = << >>, !.lastShares = << >>, !.lastPx = << >>, !.displayPrice = << >>, !.workingPrice = <<Placed(96, 8)>>, !.baseLiquidityIndicator = <<Placed(104, 1)>>, !.expireTime = <<Placed(105, 8)>>, !.secondaryOrderId = <<Placed(113, 8)>>, !.attributedQuote = <<Placed(121, 1)>>, !.extExecInst = <<Placed(122, 1)>>, !.echoText = <<Placed(123, 64)>>, !.stopPx = <<Placed(187, 8)>>, !.routingInst = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = << >>, !.exDestination = << >>],
         sent  |-> Placed(1, 37) \o <<15, 192, 1, 31>> \o Placed(42, 1) \o <<224, 25>> \o Placed(45, 1) \o <<6>> \o Placed(47, 148) ],
       [ value |-> [first EXCEPT !.returnBitfield3 = <<31>>, !.returnBitfield5 = <<0>>, !.returnBitfield6 = <<0>>, !.returnBitfield8 = <<120>>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = << >>, !.origClOrdId = << >>, !.leavesQty = << >>, !.lastShares = << >>, !.lastPx = << >>, !.displayPrice = << >>, !.workingPrice = << >>, !.baseLiquidityIndicator = << >>, !.expireTime = << >>, !.secondaryOrderId = << >>, !.attributedQuote = << >>, !.extExecInst = << >>, !.echoText = << >>, !.stopPx = << >>, !.routingInst = <<Placed(118, 4)>>, !.routStrategy = <<Placed(122, 6)>>, !.routeDeliveryMethod = <<Placed(128, 3)>>, !.exDestination = <<Placed(131, 1)>>],
         sent  |-> Placed(1, 37) \o <<17, 255, 1, 31>> \o Placed(42, 1) \o <<0, 0>> \o Placed(45, 1) \o <<120>> \o Placed(47, 85) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield1 = <<0>>, !.returnBitfield2 = <<0>>, !.returnBitfield3 = <<224>>, !.returnBitfield9 = << >>, !.returnBitfield10 = << >>, !.returnBitfield11 = << >>, !.returnBitfield12 = << >>, !.returnBitfield13 = << >>, !.returnBitfield14 = << >>, !.returnBitfield15 = << >>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = << >>, !.account = << >>, !.clearingFirm = << >>, !.clearingAccount = << >>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = <<Placed(47, 2)>>, !.orderQty = <<Placed(49, 4)>>, !.preventMatch = <<Placed(53, 3)>>, !.origClOrdId = <<Placed(56, 20)>>, !.leavesQty = <<Placed(76, 4)>>, !.lastShares = <<Placed(80, 4)>>, !.lastPx = <<Placed(84, 8)>>, !.displayPrice = <<Placed(92, 8)>>, !.workingPrice = <<Placed(100, 8)>>, !.baseLiquidityIndicator = <<Placed(108, 1)>>, !.expireTime = <<Placed(109, 8)>>, !.secondaryOrderId = <<Placed(117, 8)>>, !.attributedQuote = <<Placed(125, 1)>>, !.extExecInst = <<Placed(126, 1)>>, !.echoText = <<Placed(127, 64)>>, !.stopPx = <<Placed(191, 8)>>, !.routingInst = <<Placed(199, 4)>>, !.routStrategy = <<Placed(203, 6)>>, !.routeDeliveryMethod = <<Placed(209, 3)>>, !.exDestination = <<Placed(212, 1)>>],
         sent  |-> Placed(1, 37) \o <<8, 0, 0, 224>> \o Placed(42, 1) \o <<255, 25>> \o Placed(45, 1) \o <<126>> \o Placed(47, 166) ],
       [ value |-> [first EXCEPT !.transactionTime = Paged(1, 8), !.clOrdId = Paged(9, 20), !.orderId = Paged(29, 8), !.reserved1 = Paged(37, 1), !.returnBitfield4 = <<Paged(42, 1)>>, !.returnBitfield7 = <<Paged(45, 1)>>, !.returnBitfield9 = <<Paged(47, 1)>>, !.returnBitfield10 = <<Paged(48, 1)>>, !.returnBitfield11 = <<Paged(49, 1)>>, !.returnBitfield12 = <<Paged(50, 1)>>, !.returnBitfield13 = <<Paged(51, 1)>>, !.returnBitfield14 = <<Paged(52, 1)>>, !.returnBitfield15 = <<Paged(53, 1)>>, !.returnBitfield16 = <<Paged(54, 1)>>, !.returnBitfield17 = <<Paged(55, 1)>>, !.side = <<Paged(56, 1)>>, !.pegDifference = <<Paged(57, 8)>>, !.price = <<Paged(65, 8)>>, !.execInst = <<Paged(73, 1)>>, !.ordType = <<Paged(74, 1)>>, !.timeInForce = <<Paged(75, 1)>>, !.minQty = <<Paged(76, 4)>>, !.maxRemovePct = <<Paged(80, 1)>>, !.symbol = <<Paged(81, 8)>>, !.account = <<Paged(89, 16)>>, !.clearingFirm = <<Paged(105, 4)>>, !.clearingAccount = <<Paged(109, 4)>>, !.displayIndicator = <<Paged(113, 1)>>, !.maxFloor = <<Paged(114, 4)>>, !.discretionAmount = <<Paged(118, 2)>>, !.orderQty = <<Paged(120, 4)>>, !.preventMatch = <<Paged(124, 3)>>, !.origClOrdId = <<Paged(127, 20)>>, !.leavesQty = <<Paged(147, 4)>>, !.lastShares = <<Paged(151, 4)>>, !.lastPx = <<Paged(155, 8)>>, !.displayPrice = <<Paged(163, 8)>>, !.workingPrice = <<Paged(171, 8)>>, !.baseLiquidityIndicator = <<Paged(179, 1)>>, !.expireTime = <<Paged(180, 8)>>, !.secondaryOrderId = <<Paged(188, 8)>>, !.attributedQuote = <<Paged(196, 1)>>, !.extExecInst = <<Paged(197, 1)>>, !.echoText = <<Paged(198, 64)>>, !.stopPx = <<Paged(262, 8)>>, !.routingInst = <<Paged(270, 4)>>, !.routStrategy = <<Paged(274, 6)>>, !.routeDeliveryMethod = <<Paged(280, 3)>>, !.exDestination = <<Paged(283, 1)>>],
         sent  |-> Paged(1, 37) \o <<17, 255, 1, 255>> \o Paged(42, 1) \o <<255, 25>> \o Paged(45, 1) \o <<126>> \o Paged(47, 237) ] >>

(* Order Modified Message writes every byte where the model places it, and reads it from there *)
LayoutOrderModifiedMessage ==
    \A at \in DOMAIN LaidOrderModifiedMessage :
        LET laid == LaidOrderModifiedMessage[at]
            read == DecodeOrderModifiedMessage(laid.sent)
        IN  /\ EncodeOrderModifiedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Restated Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderRestatedMessage ==
    LET first ==
            [ transactionTime         |-> Placed(1, 8),
              clOrdId                 |-> Placed(9, 20),
              orderId                 |-> Placed(29, 8),
              restatementReason       |-> Placed(37, 1),
              reserved1               |-> Placed(38, 1),
              numberOfReturnBitfields |-> 17,
              returnBitfield1         |-> <<255>>,
              returnBitfield2         |-> <<67>>,
              returnBitfield3         |-> <<255>>,
              returnBitfield4         |-> <<Placed(43, 1)>>,
              returnBitfield5         |-> <<255>>,
              returnBitfield6         |-> <<25>>,
              returnBitfield7         |-> <<Placed(46, 1)>>,
              returnBitfield8         |-> <<126>>,
              returnBitfield9         |-> <<Placed(48, 1)>>,
              returnBitfield10        |-> <<Placed(49, 1)>>,
              returnBitfield11        |-> <<Placed(50, 1)>>,
              returnBitfield12        |-> <<Placed(51, 1)>>,
              returnBitfield13        |-> <<Placed(52, 1)>>,
              returnBitfield14        |-> <<Placed(53, 1)>>,
              returnBitfield15        |-> <<Placed(54, 1)>>,
              returnBitfield16        |-> <<Placed(55, 1)>>,
              returnBitfield17        |-> <<Placed(56, 1)>>,
              side                    |-> <<Placed(57, 1)>>,
              pegDifference           |-> <<Placed(58, 8)>>,
              price                   |-> <<Placed(66, 8)>>,
              execInst                |-> <<Placed(74, 1)>>,
              ordType                 |-> <<Placed(75, 1)>>,
              timeInForce             |-> <<Placed(76, 1)>>,
              minQty                  |-> <<Placed(77, 4)>>,
              maxRemovePct            |-> <<Placed(81, 1)>>,
              symbol                  |-> <<Placed(82, 8)>>,
              symbolSfx               |-> <<Placed(90, 8)>>,
              capacity                |-> <<Placed(98, 1)>>,
              account                 |-> <<Placed(99, 16)>>,
              clearingFirm            |-> <<Placed(115, 4)>>,
              clearingAccount         |-> <<Placed(119, 4)>>,
              displayIndicator        |-> <<Placed(123, 1)>>,
              maxFloor                |-> <<Placed(124, 4)>>,
              discretionAmount        |-> <<Placed(128, 2)>>,
              orderQty                |-> <<Placed(130, 4)>>,
              preventMatch            |-> <<Placed(134, 3)>>,
              origClOrdId             |-> <<Placed(137, 20)>>,
              leavesQty               |-> <<Placed(157, 4)>>,
              lastShares              |-> <<Placed(161, 4)>>,
              lastPx                  |-> <<Placed(165, 8)>>,
              displayPrice            |-> <<Placed(173, 8)>>,
              workingPrice            |-> <<Placed(181, 8)>>,
              baseLiquidityIndicator  |-> <<Placed(189, 1)>>,
              expireTime              |-> <<Placed(190, 8)>>,
              secondaryOrderId        |-> <<Placed(198, 8)>>,
              attributedQuote         |-> <<Placed(206, 1)>>,
              extExecInst             |-> <<Placed(207, 1)>>,
              echoText                |-> <<Placed(208, 64)>>,
              stopPx                  |-> <<Placed(272, 8)>>,
              routingInst             |-> <<Placed(280, 4)>>,
              routStrategy            |-> <<Placed(284, 6)>>,
              routeDeliveryMethod     |-> <<Placed(290, 3)>>,
              exDestination           |-> <<Placed(293, 1)>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 38) \o <<17, 255, 67, 255>> \o Placed(43, 1) \o <<255, 25>> \o Placed(46, 1) \o <<126>> \o Placed(48, 246) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 0, !.returnBitfield1 = << >>, !.returnBitfield2 = << >>, !.returnBitfield3 = << >>, !.returnBitfield4 = << >>, !.returnBitfield5 = << >>, !.returnBitfield6 = << >>, !.returnBitfield7 = << >>, !.returnBitfield8 = << >>, !.returnBitfield9 = << >>, !.returnBitfield10 = << >>, !.returnBitfield11 = << >>, !.returnBitfield12 = << >>, !.returnBitfield13 = << >>, !.returnBitfield14 = << >>, !.returnBitfield15 = << >>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = << >>, !.account = << >>, !.clearingFirm = << >>, !.clearingAccount = << >>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = << >>, !.origClOrdId = << >>, !.leavesQty = << >>, !.lastShares = << >>, !.lastPx = << >>, !.displayPrice = << >>, !.workingPrice = << >>, !.baseLiquidityIndicator = << >>, !.expireTime = << >>, !.secondaryOrderId = << >>, !.attributedQuote = << >>, !.extExecInst = << >>, !.echoText = << >>, !.stopPx = << >>, !.routingInst = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = << >>, !.exDestination = << >>],
         sent  |-> Placed(1, 38) \o <<0>> ],
       [ value |-> [first EXCEPT !.returnBitfield1 = <<170>>, !.returnBitfield2 = <<2>>, !.returnBitfield3 = <<85>>, !.returnBitfield5 = <<85>>, !.returnBitfield6 = <<17>>, !.returnBitfield8 = <<84>>, !.side = << >>, !.pegDifference = <<Placed(57, 8)>>, !.price = << >>, !.execInst = <<Placed(65, 1)>>, !.ordType = << >>, !.timeInForce = <<Placed(66, 1)>>, !.minQty = << >>, !.maxRemovePct = <<Placed(67, 1)>>, !.symbol = << >>, !.symbolSfx = <<Placed(68, 8)>>, !.capacity = << >>, !.account = <<Placed(76, 16)>>, !.clearingFirm = << >>, !.clearingAccount = <<Placed(92, 4)>>, !.displayIndicator = << >>, !.maxFloor = <<Placed(96, 4)>>, !.discretionAmount = << >>, !.orderQty = <<Placed(100, 4)>>, !.preventMatch = << >>, !.origClOrdId = <<Placed(104, 20)>>, !.leavesQty = << >>, !.lastShares = <<Placed(124, 4)>>, !.lastPx = << >>, !.displayPrice = <<Placed(128, 8)>>, !.workingPrice = << >>, !.baseLiquidityIndicator = <<Placed(136, 1)>>, !.expireTime = << >>, !.secondaryOrderId = <<Placed(137, 8)>>, !.attributedQuote = << >>, !.extExecInst = <<Placed(145, 1)>>, !.echoText = << >>, !.stopPx = <<Placed(146, 8)>>, !.routingInst = << >>, !.routStrategy = <<Placed(154, 6)>>, !.routeDeliveryMethod = << >>, !.exDestination = <<Placed(160, 1)>>],
         sent  |-> Placed(1, 38) \o <<17, 170, 2, 85>> \o Placed(43, 1) \o <<85, 17>> \o Placed(46, 1) \o <<84>> \o Placed(48, 113) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield1 = <<51>>, !.returnBitfield2 = <<3>>, !.returnBitfield3 = <<102>>, !.returnBitfield5 = <<102>>, !.returnBitfield6 = <<24>>, !.returnBitfield8 = <<24>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = <<Placed(55, 1)>>, !.pegDifference = <<Placed(56, 8)>>, !.price = << >>, !.execInst = << >>, !.ordType = <<Placed(64, 1)>>, !.timeInForce = <<Placed(65, 1)>>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = <<Placed(66, 8)>>, !.symbolSfx = <<Placed(74, 8)>>, !.capacity = << >>, !.account = << >>, !.clearingFirm = <<Placed(82, 4)>>, !.clearingAccount = <<Placed(86, 4)>>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = <<Placed(90, 2)>>, !.orderQty = <<Placed(92, 4)>>, !.preventMatch = << >>, !.origClOrdId = << >>, !.leavesQty = <<Placed(96, 4)>>, !.lastShares = <<Placed(100, 4)>>, !.lastPx = << >>, !.displayPrice = << >>, !.workingPrice = <<Placed(104, 8)>>, !.baseLiquidityIndicator = <<Placed(112, 1)>>, !.expireTime = << >>, !.secondaryOrderId = << >>, !.attributedQuote = <<Placed(113, 1)>>, !.extExecInst = <<Placed(114, 1)>>, !.echoText = << >>, !.stopPx = << >>, !.routingInst = <<Placed(115, 4)>>, !.routStrategy = <<Placed(119, 6)>>, !.routeDeliveryMethod = << >>, !.exDestination = << >>],
         sent  |-> Placed(1, 38) \o <<15, 51, 3, 102>> \o Placed(43, 1) \o <<102, 24>> \o Placed(46, 1) \o <<24>> \o Placed(48, 77) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield1 = <<60>>, !.returnBitfield2 = <<64>>, !.returnBitfield3 = <<135>>, !.returnBitfield5 = <<135>>, !.returnBitfield8 = <<96>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = <<Placed(55, 8)>>, !.execInst = <<Placed(63, 1)>>, !.ordType = <<Placed(64, 1)>>, !.timeInForce = <<Placed(65, 1)>>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = <<Placed(66, 1)>>, !.account = <<Placed(67, 16)>>, !.clearingFirm = <<Placed(83, 4)>>, !.clearingAccount = <<Placed(87, 4)>>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = <<Placed(91, 3)>>, !.origClOrdId = <<Placed(94, 20)>>, !.leavesQty = <<Placed(114, 4)>>, !.lastShares = <<Placed(118, 4)>>, !.lastPx = << >>, !.displayPrice = << >>, !.workingPrice = << >>, !.baseLiquidityIndicator = << >>, !.expireTime = <<Placed(122, 8)>>, !.secondaryOrderId = <<Placed(130, 8)>>, !.attributedQuote = <<Placed(138, 1)>>, !.extExecInst = <<Placed(139, 1)>>, !.echoText = << >>, !.stopPx = << >>, !.routingInst = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = <<Placed(140, 3)>>, !.exDestination = <<Placed(143, 1)>>],
         sent  |-> Placed(1, 38) \o <<15, 60, 64, 135>> \o Placed(43, 1) \o <<135, 25>> \o Placed(46, 1) \o <<96>> \o Placed(48, 96) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield1 = <<192>>, !.returnBitfield3 = <<7>>, !.returnBitfield5 = <<248>>, !.returnBitfield8 = <<0>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = <<Placed(55, 4)>>, !.maxRemovePct = <<Placed(59, 1)>>, !.symbol = <<Placed(60, 8)>>, !.symbolSfx = <<Placed(68, 8)>>, !.capacity = <<Placed(76, 1)>>, !.account = <<Placed(77, 16)>>, !.clearingFirm = <<Placed(93, 4)>>, !.clearingAccount = <<Placed(97, 4)>>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = << >>, !.origClOrdId = << >>, !.leavesQty = << >>, !.lastShares = << >>, !.lastPx = <<Placed(101, 8)>>, !.displayPrice = <<Placed(109, 8)>>, !.workingPrice = <<Placed(117, 8)>>, !.baseLiquidityIndicator = <<Placed(125, 1)>>, !.expireTime = <<Placed(126, 8)>>, !.secondaryOrderId = <<Placed(134, 8)>>, !.attributedQuote = <<Placed(142, 1)>>, !.extExecInst = <<Placed(143, 1)>>, !.echoText = << >>, !.stopPx = << >>, !.routingInst = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = << >>, !.exDestination = << >>],
         sent  |-> Placed(1, 38) \o <<15, 192, 67, 7>> \o Placed(43, 1) \o <<248, 25>> \o Placed(46, 1) \o <<0>> \o Placed(48, 96) ],
       [ value |-> [first EXCEPT !.returnBitfield3 = <<7>>, !.returnBitfield5 = <<0>>, !.returnBitfield6 = <<0>>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = << >>, !.origClOrdId = << >>, !.leavesQty = << >>, !.lastShares = << >>, !.lastPx = << >>, !.displayPrice = << >>, !.workingPrice = << >>, !.baseLiquidityIndicator = << >>, !.expireTime = << >>, !.secondaryOrderId = << >>, !.attributedQuote = << >>, !.extExecInst = << >>, !.echoText = <<Placed(123, 64)>>, !.stopPx = <<Placed(187, 8)>>, !.routingInst = <<Placed(195, 4)>>, !.routStrategy = <<Placed(199, 6)>>, !.routeDeliveryMethod = <<Placed(205, 3)>>, !.exDestination = <<Placed(208, 1)>>],
         sent  |-> Placed(1, 38) \o <<17, 255, 67, 7>> \o Placed(43, 1) \o <<0, 0>> \o Placed(46, 1) \o <<126>> \o Placed(48, 161) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield1 = <<0>>, !.returnBitfield2 = <<0>>, !.returnBitfield3 = <<248>>, !.returnBitfield9 = << >>, !.returnBitfield10 = << >>, !.returnBitfield11 = << >>, !.returnBitfield12 = << >>, !.returnBitfield13 = << >>, !.returnBitfield14 = << >>, !.returnBitfield15 = << >>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = << >>, !.account = << >>, !.clearingFirm = << >>, !.clearingAccount = << >>, !.displayIndicator = <<Placed(48, 1)>>, !.maxFloor = <<Placed(49, 4)>>, !.discretionAmount = <<Placed(53, 2)>>, !.orderQty = <<Placed(55, 4)>>, !.preventMatch = <<Placed(59, 3)>>, !.origClOrdId = <<Placed(62, 20)>>, !.leavesQty = <<Placed(82, 4)>>, !.lastShares = <<Placed(86, 4)>>, !.lastPx = <<Placed(90, 8)>>, !.displayPrice = <<Placed(98, 8)>>, !.workingPrice = <<Placed(106, 8)>>, !.baseLiquidityIndicator = <<Placed(114, 1)>>, !.expireTime = <<Placed(115, 8)>>, !.secondaryOrderId = <<Placed(123, 8)>>, !.attributedQuote = <<Placed(131, 1)>>, !.extExecInst = <<Placed(132, 1)>>, !.echoText = <<Placed(133, 64)>>, !.stopPx = <<Placed(197, 8)>>, !.routingInst = <<Placed(205, 4)>>, !.routStrategy = <<Placed(209, 6)>>, !.routeDeliveryMethod = <<Placed(215, 3)>>, !.exDestination = <<Placed(218, 1)>>],
         sent  |-> Placed(1, 38) \o <<8, 0, 0, 248>> \o Placed(43, 1) \o <<255, 25>> \o Placed(46, 1) \o <<126>> \o Placed(48, 171) ],
       [ value |-> [first EXCEPT !.transactionTime = Paged(1, 8), !.clOrdId = Paged(9, 20), !.orderId = Paged(29, 8), !.restatementReason = Paged(37, 1), !.reserved1 = Paged(38, 1), !.returnBitfield4 = <<Paged(43, 1)>>, !.returnBitfield7 = <<Paged(46, 1)>>, !.returnBitfield9 = <<Paged(48, 1)>>, !.returnBitfield10 = <<Paged(49, 1)>>, !.returnBitfield11 = <<Paged(50, 1)>>, !.returnBitfield12 = <<Paged(51, 1)>>, !.returnBitfield13 = <<Paged(52, 1)>>, !.returnBitfield14 = <<Paged(53, 1)>>, !.returnBitfield15 = <<Paged(54, 1)>>, !.returnBitfield16 = <<Paged(55, 1)>>, !.returnBitfield17 = <<Paged(56, 1)>>, !.side = <<Paged(57, 1)>>, !.pegDifference = <<Paged(58, 8)>>, !.price = <<Paged(66, 8)>>, !.execInst = <<Paged(74, 1)>>, !.ordType = <<Paged(75, 1)>>, !.timeInForce = <<Paged(76, 1)>>, !.minQty = <<Paged(77, 4)>>, !.maxRemovePct = <<Paged(81, 1)>>, !.symbol = <<Paged(82, 8)>>, !.symbolSfx = <<Paged(90, 8)>>, !.capacity = <<Paged(98, 1)>>, !.account = <<Paged(99, 16)>>, !.clearingFirm = <<Paged(115, 4)>>, !.clearingAccount = <<Paged(119, 4)>>, !.displayIndicator = <<Paged(123, 1)>>, !.maxFloor = <<Paged(124, 4)>>, !.discretionAmount = <<Paged(128, 2)>>, !.orderQty = <<Paged(130, 4)>>, !.preventMatch = <<Paged(134, 3)>>, !.origClOrdId = <<Paged(137, 20)>>, !.leavesQty = <<Paged(157, 4)>>, !.lastShares = <<Paged(161, 4)>>, !.lastPx = <<Paged(165, 8)>>, !.displayPrice = <<Paged(173, 8)>>, !.workingPrice = <<Paged(181, 8)>>, !.baseLiquidityIndicator = <<Paged(189, 1)>>, !.expireTime = <<Paged(190, 8)>>, !.secondaryOrderId = <<Paged(198, 8)>>, !.attributedQuote = <<Paged(206, 1)>>, !.extExecInst = <<Paged(207, 1)>>, !.echoText = <<Paged(208, 64)>>, !.stopPx = <<Paged(272, 8)>>, !.routingInst = <<Paged(280, 4)>>, !.routStrategy = <<Paged(284, 6)>>, !.routeDeliveryMethod = <<Paged(290, 3)>>, !.exDestination = <<Paged(293, 1)>>],
         sent  |-> Paged(1, 38) \o <<17, 255, 67, 255>> \o Paged(43, 1) \o <<255, 25>> \o Paged(46, 1) \o <<126>> \o Paged(48, 246) ] >>

(* Order Restated Message writes every byte where the model places it, and reads it from there *)
LayoutOrderRestatedMessage ==
    \A at \in DOMAIN LaidOrderRestatedMessage :
        LET laid == LaidOrderRestatedMessage[at]
            read == DecodeOrderRestatedMessage(laid.sent)
        IN  /\ EncodeOrderRestatedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Modify Rejected Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUserModifyRejectedMessage ==
    LET first ==
            [ transactionTime         |-> Placed(1, 8),
              clOrdId                 |-> Placed(9, 20),
              modifyRejectReason      |-> Placed(29, 1),
              text                    |-> Placed(30, 60),
              reserved1               |-> Placed(90, 1),
              numberOfReturnBitfields |-> 17,
              returnBitfield1         |-> <<Placed(92, 1)>>,
              returnBitfield2         |-> <<Placed(93, 1)>>,
              returnBitfield3         |-> <<Placed(94, 1)>>,
              returnBitfield4         |-> <<Placed(95, 1)>>,
              returnBitfield5         |-> <<Placed(96, 1)>>,
              returnBitfield6         |-> <<Placed(97, 1)>>,
              returnBitfield7         |-> <<Placed(98, 1)>>,
              returnBitfield8         |-> <<Placed(99, 1)>>,
              returnBitfield9         |-> <<Placed(100, 1)>>,
              returnBitfield10        |-> <<Placed(101, 1)>>,
              returnBitfield11        |-> <<Placed(102, 1)>>,
              returnBitfield12        |-> <<Placed(103, 1)>>,
              returnBitfield13        |-> <<Placed(104, 1)>>,
              returnBitfield14        |-> <<Placed(105, 1)>>,
              returnBitfield15        |-> <<Placed(106, 1)>>,
              returnBitfield16        |-> <<Placed(107, 1)>>,
              returnBitfield17        |-> <<Placed(108, 1)>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 90) \o <<17>> \o Placed(92, 17) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 0, !.returnBitfield1 = << >>, !.returnBitfield2 = << >>, !.returnBitfield3 = << >>, !.returnBitfield4 = << >>, !.returnBitfield5 = << >>, !.returnBitfield6 = << >>, !.returnBitfield7 = << >>, !.returnBitfield8 = << >>, !.returnBitfield9 = << >>, !.returnBitfield10 = << >>, !.returnBitfield11 = << >>, !.returnBitfield12 = << >>, !.returnBitfield13 = << >>, !.returnBitfield14 = << >>, !.returnBitfield15 = << >>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>],
         sent  |-> Placed(1, 90) \o <<0>> ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>],
         sent  |-> Placed(1, 90) \o <<15>> \o Placed(92, 15) ] >>

(* User Modify Rejected Message writes every byte where the model places it, and reads it from there *)
LayoutUserModifyRejectedMessage ==
    \A at \in DOMAIN LaidUserModifyRejectedMessage :
        LET laid == LaidUserModifyRejectedMessage[at]
            read == DecodeUserModifyRejectedMessage(laid.sent)
        IN  /\ EncodeUserModifyRejectedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancelled Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelledMessage ==
    LET first ==
            [ transactTime            |-> Placed(1, 8),
              clOrdId                 |-> Placed(9, 20),
              cancelReason            |-> Placed(29, 1),
              reserved1               |-> Placed(30, 1),
              numberOfReturnBitfields |-> 17,
              returnBitfield1         |-> <<255>>,
              returnBitfield2         |-> <<67>>,
              returnBitfield3         |-> <<255>>,
              returnBitfield4         |-> <<Placed(35, 1)>>,
              returnBitfield5         |-> <<255>>,
              returnBitfield6         |-> <<25>>,
              returnBitfield7         |-> <<Placed(38, 1)>>,
              returnBitfield8         |-> <<126>>,
              returnBitfield9         |-> <<Placed(40, 1)>>,
              returnBitfield10        |-> <<Placed(41, 1)>>,
              returnBitfield11        |-> <<Placed(42, 1)>>,
              returnBitfield12        |-> <<Placed(43, 1)>>,
              returnBitfield13        |-> <<Placed(44, 1)>>,
              returnBitfield14        |-> <<Placed(45, 1)>>,
              returnBitfield15        |-> <<Placed(46, 1)>>,
              returnBitfield16        |-> <<Placed(47, 1)>>,
              returnBitfield17        |-> <<Placed(48, 1)>>,
              side                    |-> <<Placed(49, 1)>>,
              pegDifference           |-> <<Placed(50, 8)>>,
              price                   |-> <<Placed(58, 8)>>,
              execInst                |-> <<Placed(66, 1)>>,
              ordType                 |-> <<Placed(67, 1)>>,
              timeInForce             |-> <<Placed(68, 1)>>,
              minQty                  |-> <<Placed(69, 4)>>,
              maxRemovePct            |-> <<Placed(73, 1)>>,
              symbol                  |-> <<Placed(74, 8)>>,
              symbolSfx               |-> <<Placed(82, 8)>>,
              capacity                |-> <<Placed(90, 1)>>,
              account                 |-> <<Placed(91, 16)>>,
              clearingFirm            |-> <<Placed(107, 4)>>,
              clearingAccount         |-> <<Placed(111, 4)>>,
              displayIndicator        |-> <<Placed(115, 1)>>,
              maxFloor                |-> <<Placed(116, 4)>>,
              discretionAmount        |-> <<Placed(120, 2)>>,
              orderQty                |-> <<Placed(122, 4)>>,
              preventMatch            |-> <<Placed(126, 3)>>,
              origClOrdId             |-> <<Placed(129, 20)>>,
              leavesQty               |-> <<Placed(149, 4)>>,
              lastShares              |-> <<Placed(153, 4)>>,
              lastPx                  |-> <<Placed(157, 8)>>,
              displayPrice            |-> <<Placed(165, 8)>>,
              workingPrice            |-> <<Placed(173, 8)>>,
              baseLiquidityIndicator  |-> <<Placed(181, 1)>>,
              expireTime              |-> <<Placed(182, 8)>>,
              secondaryOrderId        |-> <<Placed(190, 8)>>,
              attributedQuote         |-> <<Placed(198, 1)>>,
              extExecInst             |-> <<Placed(199, 1)>>,
              echoText                |-> <<Placed(200, 64)>>,
              stopPx                  |-> <<Placed(264, 8)>>,
              routingInst             |-> <<Placed(272, 4)>>,
              routStrategy            |-> <<Placed(276, 6)>>,
              routeDeliveryMethod     |-> <<Placed(282, 3)>>,
              exDestination           |-> <<Placed(285, 1)>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 30) \o <<17, 255, 67, 255>> \o Placed(35, 1) \o <<255, 25>> \o Placed(38, 1) \o <<126>> \o Placed(40, 246) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 0, !.returnBitfield1 = << >>, !.returnBitfield2 = << >>, !.returnBitfield3 = << >>, !.returnBitfield4 = << >>, !.returnBitfield5 = << >>, !.returnBitfield6 = << >>, !.returnBitfield7 = << >>, !.returnBitfield8 = << >>, !.returnBitfield9 = << >>, !.returnBitfield10 = << >>, !.returnBitfield11 = << >>, !.returnBitfield12 = << >>, !.returnBitfield13 = << >>, !.returnBitfield14 = << >>, !.returnBitfield15 = << >>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = << >>, !.account = << >>, !.clearingFirm = << >>, !.clearingAccount = << >>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = << >>, !.origClOrdId = << >>, !.leavesQty = << >>, !.lastShares = << >>, !.lastPx = << >>, !.displayPrice = << >>, !.workingPrice = << >>, !.baseLiquidityIndicator = << >>, !.expireTime = << >>, !.secondaryOrderId = << >>, !.attributedQuote = << >>, !.extExecInst = << >>, !.echoText = << >>, !.stopPx = << >>, !.routingInst = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = << >>, !.exDestination = << >>],
         sent  |-> Placed(1, 30) \o <<0>> ],
       [ value |-> [first EXCEPT !.returnBitfield1 = <<170>>, !.returnBitfield2 = <<2>>, !.returnBitfield3 = <<85>>, !.returnBitfield5 = <<85>>, !.returnBitfield6 = <<17>>, !.returnBitfield8 = <<84>>, !.side = << >>, !.pegDifference = <<Placed(49, 8)>>, !.price = << >>, !.execInst = <<Placed(57, 1)>>, !.ordType = << >>, !.timeInForce = <<Placed(58, 1)>>, !.minQty = << >>, !.maxRemovePct = <<Placed(59, 1)>>, !.symbol = << >>, !.symbolSfx = <<Placed(60, 8)>>, !.capacity = << >>, !.account = <<Placed(68, 16)>>, !.clearingFirm = << >>, !.clearingAccount = <<Placed(84, 4)>>, !.displayIndicator = << >>, !.maxFloor = <<Placed(88, 4)>>, !.discretionAmount = << >>, !.orderQty = <<Placed(92, 4)>>, !.preventMatch = << >>, !.origClOrdId = <<Placed(96, 20)>>, !.leavesQty = << >>, !.lastShares = <<Placed(116, 4)>>, !.lastPx = << >>, !.displayPrice = <<Placed(120, 8)>>, !.workingPrice = << >>, !.baseLiquidityIndicator = <<Placed(128, 1)>>, !.expireTime = << >>, !.secondaryOrderId = <<Placed(129, 8)>>, !.attributedQuote = << >>, !.extExecInst = <<Placed(137, 1)>>, !.echoText = << >>, !.stopPx = <<Placed(138, 8)>>, !.routingInst = << >>, !.routStrategy = <<Placed(146, 6)>>, !.routeDeliveryMethod = << >>, !.exDestination = <<Placed(152, 1)>>],
         sent  |-> Placed(1, 30) \o <<17, 170, 2, 85>> \o Placed(35, 1) \o <<85, 17>> \o Placed(38, 1) \o <<84>> \o Placed(40, 113) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield1 = <<51>>, !.returnBitfield2 = <<3>>, !.returnBitfield3 = <<102>>, !.returnBitfield5 = <<102>>, !.returnBitfield6 = <<24>>, !.returnBitfield8 = <<24>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = <<Placed(47, 1)>>, !.pegDifference = <<Placed(48, 8)>>, !.price = << >>, !.execInst = << >>, !.ordType = <<Placed(56, 1)>>, !.timeInForce = <<Placed(57, 1)>>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = <<Placed(58, 8)>>, !.symbolSfx = <<Placed(66, 8)>>, !.capacity = << >>, !.account = << >>, !.clearingFirm = <<Placed(74, 4)>>, !.clearingAccount = <<Placed(78, 4)>>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = <<Placed(82, 2)>>, !.orderQty = <<Placed(84, 4)>>, !.preventMatch = << >>, !.origClOrdId = << >>, !.leavesQty = <<Placed(88, 4)>>, !.lastShares = <<Placed(92, 4)>>, !.lastPx = << >>, !.displayPrice = << >>, !.workingPrice = <<Placed(96, 8)>>, !.baseLiquidityIndicator = <<Placed(104, 1)>>, !.expireTime = << >>, !.secondaryOrderId = << >>, !.attributedQuote = <<Placed(105, 1)>>, !.extExecInst = <<Placed(106, 1)>>, !.echoText = << >>, !.stopPx = << >>, !.routingInst = <<Placed(107, 4)>>, !.routStrategy = <<Placed(111, 6)>>, !.routeDeliveryMethod = << >>, !.exDestination = << >>],
         sent  |-> Placed(1, 30) \o <<15, 51, 3, 102>> \o Placed(35, 1) \o <<102, 24>> \o Placed(38, 1) \o <<24>> \o Placed(40, 77) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield1 = <<60>>, !.returnBitfield2 = <<64>>, !.returnBitfield3 = <<135>>, !.returnBitfield5 = <<135>>, !.returnBitfield8 = <<96>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = <<Placed(47, 8)>>, !.execInst = <<Placed(55, 1)>>, !.ordType = <<Placed(56, 1)>>, !.timeInForce = <<Placed(57, 1)>>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = <<Placed(58, 1)>>, !.account = <<Placed(59, 16)>>, !.clearingFirm = <<Placed(75, 4)>>, !.clearingAccount = <<Placed(79, 4)>>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = <<Placed(83, 3)>>, !.origClOrdId = <<Placed(86, 20)>>, !.leavesQty = <<Placed(106, 4)>>, !.lastShares = <<Placed(110, 4)>>, !.lastPx = << >>, !.displayPrice = << >>, !.workingPrice = << >>, !.baseLiquidityIndicator = << >>, !.expireTime = <<Placed(114, 8)>>, !.secondaryOrderId = <<Placed(122, 8)>>, !.attributedQuote = <<Placed(130, 1)>>, !.extExecInst = <<Placed(131, 1)>>, !.echoText = << >>, !.stopPx = << >>, !.routingInst = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = <<Placed(132, 3)>>, !.exDestination = <<Placed(135, 1)>>],
         sent  |-> Placed(1, 30) \o <<15, 60, 64, 135>> \o Placed(35, 1) \o <<135, 25>> \o Placed(38, 1) \o <<96>> \o Placed(40, 96) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield1 = <<192>>, !.returnBitfield3 = <<7>>, !.returnBitfield5 = <<248>>, !.returnBitfield8 = <<0>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = <<Placed(47, 4)>>, !.maxRemovePct = <<Placed(51, 1)>>, !.symbol = <<Placed(52, 8)>>, !.symbolSfx = <<Placed(60, 8)>>, !.capacity = <<Placed(68, 1)>>, !.account = <<Placed(69, 16)>>, !.clearingFirm = <<Placed(85, 4)>>, !.clearingAccount = <<Placed(89, 4)>>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = << >>, !.origClOrdId = << >>, !.leavesQty = << >>, !.lastShares = << >>, !.lastPx = <<Placed(93, 8)>>, !.displayPrice = <<Placed(101, 8)>>, !.workingPrice = <<Placed(109, 8)>>, !.baseLiquidityIndicator = <<Placed(117, 1)>>, !.expireTime = <<Placed(118, 8)>>, !.secondaryOrderId = <<Placed(126, 8)>>, !.attributedQuote = <<Placed(134, 1)>>, !.extExecInst = <<Placed(135, 1)>>, !.echoText = << >>, !.stopPx = << >>, !.routingInst = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = << >>, !.exDestination = << >>],
         sent  |-> Placed(1, 30) \o <<15, 192, 67, 7>> \o Placed(35, 1) \o <<248, 25>> \o Placed(38, 1) \o <<0>> \o Placed(40, 96) ],
       [ value |-> [first EXCEPT !.returnBitfield3 = <<7>>, !.returnBitfield5 = <<0>>, !.returnBitfield6 = <<0>>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = << >>, !.origClOrdId = << >>, !.leavesQty = << >>, !.lastShares = << >>, !.lastPx = << >>, !.displayPrice = << >>, !.workingPrice = << >>, !.baseLiquidityIndicator = << >>, !.expireTime = << >>, !.secondaryOrderId = << >>, !.attributedQuote = << >>, !.extExecInst = << >>, !.echoText = <<Placed(115, 64)>>, !.stopPx = <<Placed(179, 8)>>, !.routingInst = <<Placed(187, 4)>>, !.routStrategy = <<Placed(191, 6)>>, !.routeDeliveryMethod = <<Placed(197, 3)>>, !.exDestination = <<Placed(200, 1)>>],
         sent  |-> Placed(1, 30) \o <<17, 255, 67, 7>> \o Placed(35, 1) \o <<0, 0>> \o Placed(38, 1) \o <<126>> \o Placed(40, 161) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield1 = <<0>>, !.returnBitfield2 = <<0>>, !.returnBitfield3 = <<248>>, !.returnBitfield9 = << >>, !.returnBitfield10 = << >>, !.returnBitfield11 = << >>, !.returnBitfield12 = << >>, !.returnBitfield13 = << >>, !.returnBitfield14 = << >>, !.returnBitfield15 = << >>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = << >>, !.account = << >>, !.clearingFirm = << >>, !.clearingAccount = << >>, !.displayIndicator = <<Placed(40, 1)>>, !.maxFloor = <<Placed(41, 4)>>, !.discretionAmount = <<Placed(45, 2)>>, !.orderQty = <<Placed(47, 4)>>, !.preventMatch = <<Placed(51, 3)>>, !.origClOrdId = <<Placed(54, 20)>>, !.leavesQty = <<Placed(74, 4)>>, !.lastShares = <<Placed(78, 4)>>, !.lastPx = <<Placed(82, 8)>>, !.displayPrice = <<Placed(90, 8)>>, !.workingPrice = <<Placed(98, 8)>>, !.baseLiquidityIndicator = <<Placed(106, 1)>>, !.expireTime = <<Placed(107, 8)>>, !.secondaryOrderId = <<Placed(115, 8)>>, !.attributedQuote = <<Placed(123, 1)>>, !.extExecInst = <<Placed(124, 1)>>, !.echoText = <<Placed(125, 64)>>, !.stopPx = <<Placed(189, 8)>>, !.routingInst = <<Placed(197, 4)>>, !.routStrategy = <<Placed(201, 6)>>, !.routeDeliveryMethod = <<Placed(207, 3)>>, !.exDestination = <<Placed(210, 1)>>],
         sent  |-> Placed(1, 30) \o <<8, 0, 0, 248>> \o Placed(35, 1) \o <<255, 25>> \o Placed(38, 1) \o <<126>> \o Placed(40, 171) ],
       [ value |-> [first EXCEPT !.transactTime = Paged(1, 8), !.clOrdId = Paged(9, 20), !.cancelReason = Paged(29, 1), !.reserved1 = Paged(30, 1), !.returnBitfield4 = <<Paged(35, 1)>>, !.returnBitfield7 = <<Paged(38, 1)>>, !.returnBitfield9 = <<Paged(40, 1)>>, !.returnBitfield10 = <<Paged(41, 1)>>, !.returnBitfield11 = <<Paged(42, 1)>>, !.returnBitfield12 = <<Paged(43, 1)>>, !.returnBitfield13 = <<Paged(44, 1)>>, !.returnBitfield14 = <<Paged(45, 1)>>, !.returnBitfield15 = <<Paged(46, 1)>>, !.returnBitfield16 = <<Paged(47, 1)>>, !.returnBitfield17 = <<Paged(48, 1)>>, !.side = <<Paged(49, 1)>>, !.pegDifference = <<Paged(50, 8)>>, !.price = <<Paged(58, 8)>>, !.execInst = <<Paged(66, 1)>>, !.ordType = <<Paged(67, 1)>>, !.timeInForce = <<Paged(68, 1)>>, !.minQty = <<Paged(69, 4)>>, !.maxRemovePct = <<Paged(73, 1)>>, !.symbol = <<Paged(74, 8)>>, !.symbolSfx = <<Paged(82, 8)>>, !.capacity = <<Paged(90, 1)>>, !.account = <<Paged(91, 16)>>, !.clearingFirm = <<Paged(107, 4)>>, !.clearingAccount = <<Paged(111, 4)>>, !.displayIndicator = <<Paged(115, 1)>>, !.maxFloor = <<Paged(116, 4)>>, !.discretionAmount = <<Paged(120, 2)>>, !.orderQty = <<Paged(122, 4)>>, !.preventMatch = <<Paged(126, 3)>>, !.origClOrdId = <<Paged(129, 20)>>, !.leavesQty = <<Paged(149, 4)>>, !.lastShares = <<Paged(153, 4)>>, !.lastPx = <<Paged(157, 8)>>, !.displayPrice = <<Paged(165, 8)>>, !.workingPrice = <<Paged(173, 8)>>, !.baseLiquidityIndicator = <<Paged(181, 1)>>, !.expireTime = <<Paged(182, 8)>>, !.secondaryOrderId = <<Paged(190, 8)>>, !.attributedQuote = <<Paged(198, 1)>>, !.extExecInst = <<Paged(199, 1)>>, !.echoText = <<Paged(200, 64)>>, !.stopPx = <<Paged(264, 8)>>, !.routingInst = <<Paged(272, 4)>>, !.routStrategy = <<Paged(276, 6)>>, !.routeDeliveryMethod = <<Paged(282, 3)>>, !.exDestination = <<Paged(285, 1)>>],
         sent  |-> Paged(1, 30) \o <<17, 255, 67, 255>> \o Paged(35, 1) \o <<255, 25>> \o Paged(38, 1) \o <<126>> \o Paged(40, 246) ] >>

(* Order Cancelled Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelledMessage ==
    \A at \in DOMAIN LaidOrderCancelledMessage :
        LET laid == LaidOrderCancelledMessage[at]
            read == DecodeOrderCancelledMessage(laid.sent)
        IN  /\ EncodeOrderCancelledMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Rejected Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelRejectedMessage ==
    LET first ==
            [ transactionTime         |-> Placed(1, 8),
              clOrdId                 |-> Placed(9, 20),
              cancelRejectReason      |-> Placed(29, 1),
              text                    |-> Placed(30, 60),
              reserved1               |-> Placed(90, 1),
              numberOfReturnBitfields |-> 17,
              returnBitfield1         |-> <<255>>,
              returnBitfield2         |-> <<67>>,
              returnBitfield3         |-> <<Placed(94, 1)>>,
              returnBitfield4         |-> <<Placed(95, 1)>>,
              returnBitfield5         |-> <<Placed(96, 1)>>,
              returnBitfield6         |-> <<Placed(97, 1)>>,
              returnBitfield7         |-> <<Placed(98, 1)>>,
              returnBitfield8         |-> <<6>>,
              returnBitfield9         |-> <<Placed(100, 1)>>,
              returnBitfield10        |-> <<Placed(101, 1)>>,
              returnBitfield11        |-> <<Placed(102, 1)>>,
              returnBitfield12        |-> <<Placed(103, 1)>>,
              returnBitfield13        |-> <<Placed(104, 1)>>,
              returnBitfield14        |-> <<Placed(105, 1)>>,
              returnBitfield15        |-> <<Placed(106, 1)>>,
              returnBitfield16        |-> <<Placed(107, 1)>>,
              returnBitfield17        |-> <<Placed(108, 1)>>,
              side                    |-> <<Placed(109, 1)>>,
              pegDifference           |-> <<Placed(110, 8)>>,
              price                   |-> <<Placed(118, 8)>>,
              execInst                |-> <<Placed(126, 1)>>,
              ordType                 |-> <<Placed(127, 1)>>,
              timeInForce             |-> <<Placed(128, 1)>>,
              minQty                  |-> <<Placed(129, 4)>>,
              maxRemovePct            |-> <<Placed(133, 1)>>,
              symbol                  |-> <<Placed(134, 8)>>,
              symbolSfx               |-> <<Placed(142, 8)>>,
              capacity                |-> <<Placed(150, 1)>>,
              echoText                |-> <<Placed(151, 64)>>,
              stopPx                  |-> <<Placed(215, 8)>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 90) \o <<17, 255, 67>> \o Placed(94, 5) \o <<6>> \o Placed(100, 123) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 0, !.returnBitfield1 = << >>, !.returnBitfield2 = << >>, !.returnBitfield3 = << >>, !.returnBitfield4 = << >>, !.returnBitfield5 = << >>, !.returnBitfield6 = << >>, !.returnBitfield7 = << >>, !.returnBitfield8 = << >>, !.returnBitfield9 = << >>, !.returnBitfield10 = << >>, !.returnBitfield11 = << >>, !.returnBitfield12 = << >>, !.returnBitfield13 = << >>, !.returnBitfield14 = << >>, !.returnBitfield15 = << >>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = << >>, !.echoText = << >>, !.stopPx = << >>],
         sent  |-> Placed(1, 90) \o <<0>> ],
       [ value |-> [first EXCEPT !.returnBitfield1 = <<170>>, !.returnBitfield2 = <<2>>, !.returnBitfield8 = <<2>>, !.side = << >>, !.pegDifference = <<Placed(109, 8)>>, !.price = << >>, !.execInst = <<Placed(117, 1)>>, !.ordType = << >>, !.timeInForce = <<Placed(118, 1)>>, !.minQty = << >>, !.maxRemovePct = <<Placed(119, 1)>>, !.symbol = << >>, !.symbolSfx = <<Placed(120, 8)>>, !.capacity = << >>, !.echoText = <<Placed(128, 64)>>, !.stopPx = << >>],
         sent  |-> Placed(1, 90) \o <<17, 170, 2>> \o Placed(94, 5) \o <<2>> \o Placed(100, 92) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield1 = <<51>>, !.returnBitfield2 = <<3>>, !.returnBitfield8 = <<4>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = <<Placed(107, 1)>>, !.pegDifference = <<Placed(108, 8)>>, !.price = << >>, !.execInst = << >>, !.ordType = <<Placed(116, 1)>>, !.timeInForce = <<Placed(117, 1)>>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = <<Placed(118, 8)>>, !.symbolSfx = <<Placed(126, 8)>>, !.capacity = << >>, !.echoText = << >>, !.stopPx = <<Placed(134, 8)>>],
         sent  |-> Placed(1, 90) \o <<15, 51, 3>> \o Placed(94, 5) \o <<4>> \o Placed(100, 42) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield1 = <<60>>, !.returnBitfield2 = <<64>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = <<Placed(107, 8)>>, !.execInst = <<Placed(115, 1)>>, !.ordType = <<Placed(116, 1)>>, !.timeInForce = <<Placed(117, 1)>>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = <<Placed(118, 1)>>, !.echoText = <<Placed(119, 64)>>, !.stopPx = <<Placed(183, 8)>>],
         sent  |-> Placed(1, 90) \o <<15, 60, 64>> \o Placed(94, 5) \o <<6>> \o Placed(100, 91) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield1 = <<192>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = <<Placed(107, 4)>>, !.maxRemovePct = <<Placed(111, 1)>>, !.symbol = <<Placed(112, 8)>>, !.symbolSfx = <<Placed(120, 8)>>, !.capacity = <<Placed(128, 1)>>, !.echoText = <<Placed(129, 64)>>, !.stopPx = <<Placed(193, 8)>>],
         sent  |-> Placed(1, 90) \o <<15, 192, 67>> \o Placed(94, 5) \o <<6>> \o Placed(100, 101) ] >>

(* Cancel Rejected Message writes every byte where the model places it, and reads it from there *)
LayoutCancelRejectedMessage ==
    \A at \in DOMAIN LaidCancelRejectedMessage :
        LET laid == LaidCancelRejectedMessage[at]
            read == DecodeCancelRejectedMessage(laid.sent)
        IN  /\ EncodeCancelRejectedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Execution Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecutionMessage ==
    LET first ==
            [ transactionTime         |-> Placed(1, 8),
              clOrdId                 |-> Placed(9, 20),
              execId                  |-> Placed(29, 8),
              lastShares              |-> Placed(37, 4),
              lastPx                  |-> Placed(41, 8),
              leavesQty               |-> Placed(49, 4),
              baseLiquidityIndicator  |-> Placed(53, 1),
              subLiquidityIndicator   |-> Placed(54, 1),
              contraBroker            |-> Placed(55, 4),
              reserved1               |-> Placed(59, 1),
              numberOfReturnBitfields |-> 17,
              returnBitfield1         |-> <<255>>,
              returnBitfield2         |-> <<67>>,
              returnBitfield3         |-> <<255>>,
              returnBitfield4         |-> <<Placed(64, 1)>>,
              returnBitfield5         |-> <<Placed(65, 1)>>,
              returnBitfield6         |-> <<24>>,
              returnBitfield7         |-> <<Placed(67, 1)>>,
              returnBitfield8         |-> <<127>>,
              returnBitfield9         |-> <<Placed(69, 1)>>,
              returnBitfield10        |-> <<Placed(70, 1)>>,
              returnBitfield11        |-> <<Placed(71, 1)>>,
              returnBitfield12        |-> <<Placed(72, 1)>>,
              returnBitfield13        |-> <<Placed(73, 1)>>,
              returnBitfield14        |-> <<Placed(74, 1)>>,
              returnBitfield15        |-> <<Placed(75, 1)>>,
              returnBitfield16        |-> <<Placed(76, 1)>>,
              returnBitfield17        |-> <<Placed(77, 1)>>,
              side                    |-> <<Placed(78, 1)>>,
              pegDifference           |-> <<Placed(79, 8)>>,
              price                   |-> <<Placed(87, 8)>>,
              execInst                |-> <<Placed(95, 1)>>,
              ordType                 |-> <<Placed(96, 1)>>,
              timeInForce             |-> <<Placed(97, 1)>>,
              minQty                  |-> <<Placed(98, 4)>>,
              maxRemovePct            |-> <<Placed(102, 1)>>,
              symbol                  |-> <<Placed(103, 8)>>,
              symbolSfx               |-> <<Placed(111, 8)>>,
              capacity                |-> <<Placed(119, 1)>>,
              account                 |-> <<Placed(120, 16)>>,
              clearingFirm            |-> <<Placed(136, 4)>>,
              clearingAccount         |-> <<Placed(140, 4)>>,
              displayIndicator        |-> <<Placed(144, 1)>>,
              maxFloor                |-> <<Placed(145, 4)>>,
              discretionAmount        |-> <<Placed(149, 2)>>,
              orderQty                |-> <<Placed(151, 4)>>,
              preventMatch            |-> <<Placed(155, 3)>>,
              attributedQuote         |-> <<Placed(158, 1)>>,
              extExecInst             |-> <<Placed(159, 1)>>,
              feeCode                 |-> <<Placed(160, 2)>>,
              echoText                |-> <<Placed(162, 64)>>,
              stopPx                  |-> <<Placed(226, 8)>>,
              routingInst             |-> <<Placed(234, 4)>>,
              routStrategy            |-> <<Placed(238, 6)>>,
              routeDeliveryMethod     |-> <<Placed(244, 3)>>,
              exDestination           |-> <<Placed(247, 1)>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 59) \o <<17, 255, 67, 255>> \o Placed(64, 2) \o <<24>> \o Placed(67, 1) \o <<127>> \o Placed(69, 179) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 0, !.returnBitfield1 = << >>, !.returnBitfield2 = << >>, !.returnBitfield3 = << >>, !.returnBitfield4 = << >>, !.returnBitfield5 = << >>, !.returnBitfield6 = << >>, !.returnBitfield7 = << >>, !.returnBitfield8 = << >>, !.returnBitfield9 = << >>, !.returnBitfield10 = << >>, !.returnBitfield11 = << >>, !.returnBitfield12 = << >>, !.returnBitfield13 = << >>, !.returnBitfield14 = << >>, !.returnBitfield15 = << >>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = << >>, !.account = << >>, !.clearingFirm = << >>, !.clearingAccount = << >>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = << >>, !.attributedQuote = << >>, !.extExecInst = << >>, !.feeCode = << >>, !.echoText = << >>, !.stopPx = << >>, !.routingInst = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = << >>, !.exDestination = << >>],
         sent  |-> Placed(1, 59) \o <<0>> ],
       [ value |-> [first EXCEPT !.returnBitfield1 = <<170>>, !.returnBitfield2 = <<2>>, !.returnBitfield3 = <<85>>, !.returnBitfield6 = <<8>>, !.returnBitfield8 = <<85>>, !.side = << >>, !.pegDifference = <<Placed(78, 8)>>, !.price = << >>, !.execInst = <<Placed(86, 1)>>, !.ordType = << >>, !.timeInForce = <<Placed(87, 1)>>, !.minQty = << >>, !.maxRemovePct = <<Placed(88, 1)>>, !.symbol = << >>, !.symbolSfx = <<Placed(89, 8)>>, !.capacity = << >>, !.account = <<Placed(97, 16)>>, !.clearingFirm = << >>, !.clearingAccount = <<Placed(113, 4)>>, !.displayIndicator = << >>, !.maxFloor = <<Placed(117, 4)>>, !.discretionAmount = << >>, !.orderQty = <<Placed(121, 4)>>, !.preventMatch = << >>, !.attributedQuote = <<Placed(125, 1)>>, !.extExecInst = << >>, !.feeCode = <<Placed(126, 2)>>, !.echoText = << >>, !.stopPx = <<Placed(128, 8)>>, !.routingInst = << >>, !.routStrategy = <<Placed(136, 6)>>, !.routeDeliveryMethod = << >>, !.exDestination = <<Placed(142, 1)>>],
         sent  |-> Placed(1, 59) \o <<17, 170, 2, 85>> \o Placed(64, 2) \o <<8>> \o Placed(67, 1) \o <<85>> \o Placed(69, 74) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield1 = <<51>>, !.returnBitfield2 = <<3>>, !.returnBitfield3 = <<102>>, !.returnBitfield6 = <<16>>, !.returnBitfield8 = <<25>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = <<Placed(76, 1)>>, !.pegDifference = <<Placed(77, 8)>>, !.price = << >>, !.execInst = << >>, !.ordType = <<Placed(85, 1)>>, !.timeInForce = <<Placed(86, 1)>>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = <<Placed(87, 8)>>, !.symbolSfx = <<Placed(95, 8)>>, !.capacity = << >>, !.account = << >>, !.clearingFirm = <<Placed(103, 4)>>, !.clearingAccount = <<Placed(107, 4)>>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = <<Placed(111, 2)>>, !.orderQty = <<Placed(113, 4)>>, !.preventMatch = << >>, !.attributedQuote = << >>, !.extExecInst = <<Placed(117, 1)>>, !.feeCode = <<Placed(118, 2)>>, !.echoText = << >>, !.stopPx = << >>, !.routingInst = <<Placed(120, 4)>>, !.routStrategy = <<Placed(124, 6)>>, !.routeDeliveryMethod = << >>, !.exDestination = << >>],
         sent  |-> Placed(1, 59) \o <<15, 51, 3, 102>> \o Placed(64, 2) \o <<16>> \o Placed(67, 1) \o <<25>> \o Placed(69, 61) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield1 = <<60>>, !.returnBitfield2 = <<64>>, !.returnBitfield3 = <<135>>, !.returnBitfield8 = <<97>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = <<Placed(76, 8)>>, !.execInst = <<Placed(84, 1)>>, !.ordType = <<Placed(85, 1)>>, !.timeInForce = <<Placed(86, 1)>>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = <<Placed(87, 1)>>, !.account = <<Placed(88, 16)>>, !.clearingFirm = <<Placed(104, 4)>>, !.clearingAccount = <<Placed(108, 4)>>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = <<Placed(112, 3)>>, !.attributedQuote = <<Placed(115, 1)>>, !.extExecInst = <<Placed(116, 1)>>, !.feeCode = <<Placed(117, 2)>>, !.echoText = << >>, !.stopPx = << >>, !.routingInst = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = <<Placed(119, 3)>>, !.exDestination = <<Placed(122, 1)>>],
         sent  |-> Placed(1, 59) \o <<15, 60, 64, 135>> \o Placed(64, 2) \o <<24>> \o Placed(67, 1) \o <<97>> \o Placed(69, 54) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield1 = <<192>>, !.returnBitfield3 = <<7>>, !.returnBitfield6 = <<0>>, !.returnBitfield8 = <<126>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = <<Placed(76, 4)>>, !.maxRemovePct = <<Placed(80, 1)>>, !.symbol = <<Placed(81, 8)>>, !.symbolSfx = <<Placed(89, 8)>>, !.capacity = <<Placed(97, 1)>>, !.account = <<Placed(98, 16)>>, !.clearingFirm = <<Placed(114, 4)>>, !.clearingAccount = <<Placed(118, 4)>>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = << >>, !.attributedQuote = << >>, !.extExecInst = << >>, !.feeCode = << >>, !.echoText = <<Placed(122, 64)>>, !.stopPx = <<Placed(186, 8)>>, !.routingInst = <<Placed(194, 4)>>, !.routStrategy = <<Placed(198, 6)>>, !.routeDeliveryMethod = <<Placed(204, 3)>>, !.exDestination = <<Placed(207, 1)>>],
         sent  |-> Placed(1, 59) \o <<15, 192, 67, 7>> \o Placed(64, 2) \o <<0>> \o Placed(67, 1) \o <<126>> \o Placed(69, 139) ],
       [ value |-> [first EXCEPT !.returnBitfield3 = <<7>>, !.returnBitfield6 = <<0>>, !.returnBitfield8 = <<0>>, !.displayIndicator = << >>, !.maxFloor = << >>, !.discretionAmount = << >>, !.orderQty = << >>, !.preventMatch = << >>, !.attributedQuote = << >>, !.extExecInst = << >>, !.feeCode = << >>, !.echoText = << >>, !.stopPx = << >>, !.routingInst = << >>, !.routStrategy = << >>, !.routeDeliveryMethod = << >>, !.exDestination = << >>],
         sent  |-> Placed(1, 59) \o <<17, 255, 67, 7>> \o Placed(64, 2) \o <<0>> \o Placed(67, 1) \o <<0>> \o Placed(69, 75) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 8, !.returnBitfield1 = <<0>>, !.returnBitfield2 = <<0>>, !.returnBitfield3 = <<248>>, !.returnBitfield9 = << >>, !.returnBitfield10 = << >>, !.returnBitfield11 = << >>, !.returnBitfield12 = << >>, !.returnBitfield13 = << >>, !.returnBitfield14 = << >>, !.returnBitfield15 = << >>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.side = << >>, !.pegDifference = << >>, !.price = << >>, !.execInst = << >>, !.ordType = << >>, !.timeInForce = << >>, !.minQty = << >>, !.maxRemovePct = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = << >>, !.account = << >>, !.clearingFirm = << >>, !.clearingAccount = << >>, !.displayIndicator = <<Placed(69, 1)>>, !.maxFloor = <<Placed(70, 4)>>, !.discretionAmount = <<Placed(74, 2)>>, !.orderQty = <<Placed(76, 4)>>, !.preventMatch = <<Placed(80, 3)>>, !.attributedQuote = <<Placed(83, 1)>>, !.extExecInst = <<Placed(84, 1)>>, !.feeCode = <<Placed(85, 2)>>, !.echoText = <<Placed(87, 64)>>, !.stopPx = <<Placed(151, 8)>>, !.routingInst = <<Placed(159, 4)>>, !.routStrategy = <<Placed(163, 6)>>, !.routeDeliveryMethod = <<Placed(169, 3)>>, !.exDestination = <<Placed(172, 1)>>],
         sent  |-> Placed(1, 59) \o <<8, 0, 0, 248>> \o Placed(64, 2) \o <<24>> \o Placed(67, 1) \o <<127>> \o Placed(69, 104) ] >>

(* Order Execution Message writes every byte where the model places it, and reads it from there *)
LayoutOrderExecutionMessage ==
    \A at \in DOMAIN LaidOrderExecutionMessage :
        LET laid == LaidOrderExecutionMessage[at]
            read == DecodeOrderExecutionMessage(laid.sent)
        IN  /\ EncodeOrderExecutionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Cancel Or Correct Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCancelOrCorrectMessage ==
    LET first ==
            [ transactionTime         |-> Placed(1, 8),
              clOrdId                 |-> Placed(9, 20),
              orderId                 |-> Placed(29, 8),
              execRefId               |-> Placed(37, 8),
              side                    |-> Placed(45, 1),
              baseLiquidityIndicator  |-> Placed(46, 1),
              clearingFirm            |-> Placed(47, 4),
              clearingAccount         |-> Placed(51, 4),
              lastShares              |-> Placed(55, 4),
              lastPx                  |-> Placed(59, 8),
              correctedPrice          |-> Placed(67, 8),
              origTime                |-> Placed(75, 8),
              reserved1               |-> Placed(83, 1),
              numberOfReturnBitfields |-> 17,
              returnBitfield1         |-> <<Placed(85, 1)>>,
              returnBitfield2         |-> <<67>>,
              returnBitfield3         |-> <<Placed(87, 1)>>,
              returnBitfield4         |-> <<Placed(88, 1)>>,
              returnBitfield5         |-> <<Placed(89, 1)>>,
              returnBitfield6         |-> <<Placed(90, 1)>>,
              returnBitfield7         |-> <<1>>,
              returnBitfield8         |-> <<Placed(92, 1)>>,
              returnBitfield9         |-> <<Placed(93, 1)>>,
              returnBitfield10        |-> <<Placed(94, 1)>>,
              returnBitfield11        |-> <<Placed(95, 1)>>,
              returnBitfield12        |-> <<Placed(96, 1)>>,
              returnBitfield13        |-> <<Placed(97, 1)>>,
              returnBitfield14        |-> <<Placed(98, 1)>>,
              returnBitfield15        |-> <<Placed(99, 1)>>,
              returnBitfield16        |-> <<Placed(100, 1)>>,
              returnBitfield17        |-> <<Placed(101, 1)>>,
              symbol                  |-> <<Placed(102, 8)>>,
              symbolSfx               |-> <<Placed(110, 8)>>,
              capacity                |-> <<Placed(118, 1)>>,
              subLiquidityIndicator   |-> <<Placed(119, 1)>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 83) \o <<17>> \o Placed(85, 1) \o <<67>> \o Placed(87, 4) \o <<1>> \o Placed(92, 28) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 0, !.returnBitfield1 = << >>, !.returnBitfield2 = << >>, !.returnBitfield3 = << >>, !.returnBitfield4 = << >>, !.returnBitfield5 = << >>, !.returnBitfield6 = << >>, !.returnBitfield7 = << >>, !.returnBitfield8 = << >>, !.returnBitfield9 = << >>, !.returnBitfield10 = << >>, !.returnBitfield11 = << >>, !.returnBitfield12 = << >>, !.returnBitfield13 = << >>, !.returnBitfield14 = << >>, !.returnBitfield15 = << >>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = << >>, !.subLiquidityIndicator = << >>],
         sent  |-> Placed(1, 83) \o <<0>> ],
       [ value |-> [first EXCEPT !.returnBitfield2 = <<2>>, !.symbol = << >>, !.symbolSfx = <<Placed(102, 8)>>, !.capacity = << >>, !.subLiquidityIndicator = <<Placed(110, 1)>>],
         sent  |-> Placed(1, 83) \o <<17>> \o Placed(85, 1) \o <<2>> \o Placed(87, 4) \o <<1>> \o Placed(92, 19) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield2 = <<3>>, !.returnBitfield7 = <<0>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.symbol = <<Placed(100, 8)>>, !.symbolSfx = <<Placed(108, 8)>>, !.capacity = << >>, !.subLiquidityIndicator = << >>],
         sent  |-> Placed(1, 83) \o <<15>> \o Placed(85, 1) \o <<3>> \o Placed(87, 4) \o <<0>> \o Placed(92, 24) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield2 = <<64>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = <<Placed(100, 1)>>, !.subLiquidityIndicator = <<Placed(101, 1)>>],
         sent  |-> Placed(1, 83) \o <<15>> \o Placed(85, 1) \o <<64>> \o Placed(87, 4) \o <<1>> \o Placed(92, 10) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield2 = <<0>>, !.returnBitfield7 = <<0>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.symbol = << >>, !.symbolSfx = << >>, !.capacity = << >>, !.subLiquidityIndicator = << >>],
         sent  |-> Placed(1, 83) \o <<15>> \o Placed(85, 1) \o <<0>> \o Placed(87, 4) \o <<0>> \o Placed(92, 8) ] >>

(* Trade Cancel Or Correct Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCancelOrCorrectMessage ==
    \A at \in DOMAIN LaidTradeCancelOrCorrectMessage :
        LET laid == LaidTradeCancelOrCorrectMessage[at]
            read == DecodeTradeCancelOrCorrectMessage(laid.sent)
        IN  /\ EncodeTradeCancelOrCorrectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Cancel Acknowledgment Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassCancelAcknowledgmentMessage ==
    << [ value |-> [ transactionTime     |-> Placed(1, 8),
                     massCancelId        |-> Placed(9, 20),
                     cancelledOrderCount |-> Placed(29, 4),
                     reserved1           |-> Placed(33, 1) ],
         sent  |-> Placed(1, 33) ] >>

(* Mass Cancel Acknowledgment Message writes every byte where the model places it, and reads it from there *)
LayoutMassCancelAcknowledgmentMessage ==
    \A at \in DOMAIN LaidMassCancelAcknowledgmentMessage :
        LET laid == LaidMassCancelAcknowledgmentMessage[at]
            read == DecodeMassCancelAcknowledgmentMessage(laid.sent)
        IN  /\ EncodeMassCancelAcknowledgmentMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Purge Rejected Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPurgeRejectedMessage ==
    LET first ==
            [ transactionTime         |-> Placed(1, 8),
              purgeRejectReason       |-> Placed(9, 1),
              text                    |-> Placed(10, 60),
              reserved1               |-> Placed(70, 1),
              numberOfReturnBitfields |-> 17,
              returnBitfield1         |-> <<Placed(72, 1)>>,
              returnBitfield2         |-> <<Placed(73, 1)>>,
              returnBitfield3         |-> <<Placed(74, 1)>>,
              returnBitfield4         |-> <<Placed(75, 1)>>,
              returnBitfield5         |-> <<Placed(76, 1)>>,
              returnBitfield6         |-> <<Placed(77, 1)>>,
              returnBitfield7         |-> <<Placed(78, 1)>>,
              returnBitfield8         |-> <<Placed(79, 1)>>,
              returnBitfield9         |-> <<Placed(80, 1)>>,
              returnBitfield10        |-> <<Placed(81, 1)>>,
              returnBitfield11        |-> <<Placed(82, 1)>>,
              returnBitfield12        |-> <<Placed(83, 1)>>,
              returnBitfield13        |-> <<Placed(84, 1)>>,
              returnBitfield14        |-> <<Placed(85, 1)>>,
              returnBitfield15        |-> <<8>>,
              returnBitfield16        |-> <<Placed(87, 1)>>,
              returnBitfield17        |-> <<Placed(88, 1)>>,
              massCancelId            |-> <<Placed(89, 20)>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 70) \o <<17>> \o Placed(72, 14) \o <<8>> \o Placed(87, 22) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 0, !.returnBitfield1 = << >>, !.returnBitfield2 = << >>, !.returnBitfield3 = << >>, !.returnBitfield4 = << >>, !.returnBitfield5 = << >>, !.returnBitfield6 = << >>, !.returnBitfield7 = << >>, !.returnBitfield8 = << >>, !.returnBitfield9 = << >>, !.returnBitfield10 = << >>, !.returnBitfield11 = << >>, !.returnBitfield12 = << >>, !.returnBitfield13 = << >>, !.returnBitfield14 = << >>, !.returnBitfield15 = << >>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.massCancelId = << >>],
         sent  |-> Placed(1, 70) \o <<0>> ],
       [ value |-> [first EXCEPT !.returnBitfield15 = <<0>>, !.massCancelId = << >>],
         sent  |-> Placed(1, 70) \o <<17>> \o Placed(72, 14) \o <<0>> \o Placed(87, 2) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.massCancelId = <<Placed(87, 20)>>],
         sent  |-> Placed(1, 70) \o <<15>> \o Placed(72, 14) \o <<8>> \o Placed(87, 20) ],
       [ value |-> [first EXCEPT !.numberOfReturnBitfields = 15, !.returnBitfield15 = <<0>>, !.returnBitfield16 = << >>, !.returnBitfield17 = << >>, !.massCancelId = << >>],
         sent  |-> Placed(1, 70) \o <<15>> \o Placed(72, 14) \o <<0>> ] >>

(* Purge Rejected Message writes every byte where the model places it, and reads it from there *)
LayoutPurgeRejectedMessage ==
    \A at \in DOMAIN LaidPurgeRejectedMessage :
        LET laid == LaidPurgeRejectedMessage[at]
            read == DecodePurgeRejectedMessage(laid.sent)
        IN  /\ EncodePurgeRejectedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacket ==
    LET first ==
            [ startOfMessage |-> Placed(1, 2),
              matchingUnit   |-> Placed(6, 1),
              sequenceNumber |-> Placed(7, 4),
              message        |-> [tag |-> LoginRequestMessageCode, body |-> LaidLoginRequestMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 2) \o <<64, 0, 55>> \o Placed(6, 5) \o LaidLoginRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.message = [tag |-> LogoutRequestMessageCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 2) \o <<8, 0, 2>> \o Placed(6, 5) ],
       [ value |-> [first EXCEPT !.message = [tag |-> ClientHeartbeatMessageCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 2) \o <<8, 0, 3>> \o Placed(6, 5) ],
       [ value |-> [first EXCEPT !.message = [tag |-> LoginResponseMessageCode, body |-> LaidLoginResponseMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<123, 0, 36>> \o Placed(6, 5) \o LaidLoginResponseMessage[1].sent ],
       [ value |-> [first EXCEPT !.message = [tag |-> LogoutMessageCode, body |-> LaidLogoutMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<84, 0, 8>> \o Placed(6, 5) \o LaidLogoutMessage[1].sent ],
       [ value |-> [first EXCEPT !.message = [tag |-> ServerHeartbeatMessageCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 2) \o <<8, 0, 9>> \o Placed(6, 5) ],
       [ value |-> [first EXCEPT !.message = [tag |-> ReplayCompleteMessageCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 2) \o <<8, 0, 19>> \o Placed(6, 5) ],
       [ value |-> [first EXCEPT !.message = [tag |-> NewOrderMessageCode, body |-> LaidNewOrderMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<227, 0, 56>> \o Placed(6, 5) \o LaidNewOrderMessage[1].sent ],
       [ value |-> [first EXCEPT !.message = [tag |-> CancelOrderMessageCode, body |-> LaidCancelOrderMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<35, 0, 57>> \o Placed(6, 5) \o LaidCancelOrderMessage[1].sent ],
       [ value |-> [first EXCEPT !.message = [tag |-> ModifyOrderMessageCode, body |-> LaidModifyOrderMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<83, 0, 58>> \o Placed(6, 5) \o LaidModifyOrderMessage[1].sent ],
       [ value |-> [first EXCEPT !.message = [tag |-> PurgeOrderMessageCode, body |-> LaidPurgeOrderMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<73, 0, 71>> \o Placed(6, 5) \o LaidPurgeOrderMessage[1].sent ],
       [ value |-> [first EXCEPT !.message = [tag |-> OrderAcknowledgmentMessageCode, body |-> LaidOrderAcknowledgmentMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<45, 1, 37>> \o Placed(6, 5) \o LaidOrderAcknowledgmentMessage[1].sent ],
       [ value |-> [first EXCEPT !.message = [tag |-> OrderRejectedMessageCode, body |-> LaidOrderRejectedMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<36, 1, 38>> \o Placed(6, 5) \o LaidOrderRejectedMessage[1].sent ],
       [ value |-> [first EXCEPT !.message = [tag |-> OrderModifiedMessageCode, body |-> LaidOrderModifiedMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<35, 1, 39>> \o Placed(6, 5) \o LaidOrderModifiedMessage[1].sent ],
       [ value |-> [first EXCEPT !.message = [tag |-> OrderRestatedMessageCode, body |-> LaidOrderRestatedMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<45, 1, 40>> \o Placed(6, 5) \o LaidOrderRestatedMessage[1].sent ],
       [ value |-> [first EXCEPT !.message = [tag |-> UserModifyRejectedMessageCode, body |-> LaidUserModifyRejectedMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<116, 0, 41>> \o Placed(6, 5) \o LaidUserModifyRejectedMessage[1].sent ],
       [ value |-> [first EXCEPT !.message = [tag |-> OrderCancelledMessageCode, body |-> LaidOrderCancelledMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<37, 1, 42>> \o Placed(6, 5) \o LaidOrderCancelledMessage[1].sent ],
       [ value |-> [first EXCEPT !.message = [tag |-> CancelRejectedMessageCode, body |-> LaidCancelRejectedMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<230, 0, 43>> \o Placed(6, 5) \o LaidCancelRejectedMessage[1].sent ],
       [ value |-> [first EXCEPT !.message = [tag |-> OrderExecutionMessageCode, body |-> LaidOrderExecutionMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<255, 0, 44>> \o Placed(6, 5) \o LaidOrderExecutionMessage[1].sent ],
       [ value |-> [first EXCEPT !.message = [tag |-> TradeCancelOrCorrectMessageCode, body |-> LaidTradeCancelOrCorrectMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<127, 0, 45>> \o Placed(6, 5) \o LaidTradeCancelOrCorrectMessage[1].sent ],
       [ value |-> [first EXCEPT !.message = [tag |-> MassCancelAcknowledgmentMessageCode, body |-> LaidMassCancelAcknowledgmentMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<41, 0, 54>> \o Placed(6, 5) \o LaidMassCancelAcknowledgmentMessage[1].sent ],
       [ value |-> [first EXCEPT !.message = [tag |-> PurgeRejectedMessageCode, body |-> LaidPurgeRejectedMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<116, 0, 72>> \o Placed(6, 5) \o LaidPurgeRejectedMessage[1].sent ] >>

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

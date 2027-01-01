--------------------- MODULE Eurex_T7_Eti_v5_0_Server ----------------------
(***************************************************************************)
(* Eurex Exchange Enhanced Trading Interface v5.0                          *)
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
(* Note: Add Complex Instrument Response fills what is left of the frame   *)
(* Body Len states, which is what it is read from.                         *)
(*                                                                         *)
(* Note: Add Flexible Instrument Response fills what is left of the frame  *)
(* Body Len states, which is what it is read from.                         *)
(*                                                                         *)
(* Note: Alignment Padding pads to a 8 byte boundary: it is read as the    *)
(* bytes left to the end of the frame, and the frame's length is trusted   *)
(* to keep that boundary.                                                  *)
(*                                                                         *)
(* Note: Broadcast Error Notification fills what is left of the frame Body *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Cross Request Response fills what is left of the frame Body Len   *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Delete All Order Broadcast fills what is left of the frame Body   *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Delete All Order Nr Response fills what is left of the frame Body *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Delete All Order Quote Event Broadcast fills what is left of the  *)
(* frame Body Len states, which is what it is read from.                   *)
(*                                                                         *)
(* Note: Delete All Order Response fills what is left of the frame Body    *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Delete All Quote Broadcast fills what is left of the frame Body   *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Delete All Quote Response fills what is left of the frame Body    *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Delete Order Broadcast fills what is left of the frame Body Len   *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Delete Order Nr Response fills what is left of the frame Body Len *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Delete Order Response fills what is left of the frame Body Len    *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Forced Logout Notification fills what is left of the frame Body   *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Forced User Logout Notification fills what is left of the frame   *)
(* Body Len states, which is what it is read from.                         *)
(*                                                                         *)
(* Note: Gateway Response fills what is left of the frame Body Len states, *)
(* which is what it is read from.                                          *)
(*                                                                         *)
(* Note: Heartbeat Notification fills what is left of the frame Body Len   *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Inquire Enrichment Rule Id List Response fills what is left of    *)
(* the frame Body Len states, which is what it is read from.               *)
(*                                                                         *)
(* Note: Inquire Mm Parameter Response fills what is left of the frame     *)
(* Body Len states, which is what it is read from.                         *)
(*                                                                         *)
(* Note: Inquire Session List Response fills what is left of the frame     *)
(* Body Len states, which is what it is read from.                         *)
(*                                                                         *)
(* Note: Inquire User Response fills what is left of the frame Body Len    *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Legal Notification Broadcast fills what is left of the frame Body *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Logon Response fills what is left of the frame Body Len states,   *)
(* which is what it is read from.                                          *)
(*                                                                         *)
(* Note: Logout Response fills what is left of the frame Body Len states,  *)
(* which is what it is read from.                                          *)
(*                                                                         *)
(* Note: Mm Parameter Definition Response fills what is left of the frame  *)
(* Body Len states, which is what it is read from.                         *)
(*                                                                         *)
(* Note: Mass Quote Response fills what is left of the frame Body Len      *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Modify Order Nr Response fills what is left of the frame Body Len *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Modify Order Response fills what is left of the frame Body Len    *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: New Order Nr Response fills what is left of the frame Body Len    *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: New Order Response fills what is left of the frame Body Len       *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: News Broadcast fills what is left of the frame Body Len states,   *)
(* which is what it is read from.                                          *)
(*                                                                         *)
(* Note: Order Exec Notification fills what is left of the frame Body Len  *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Order Exec Report Broadcast fills what is left of the frame Body  *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Order Exec Response fills what is left of the frame Body Len      *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Party Action Report fills what is left of the frame Body Len      *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Party Entitlements Update Report fills what is left of the frame  *)
(* Body Len states, which is what it is read from.                         *)
(*                                                                         *)
(* Note: Quote Activation Notification fills what is left of the frame     *)
(* Body Len states, which is what it is read from.                         *)
(*                                                                         *)
(* Note: Quote Activation Response fills what is left of the frame Body    *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Quote Execution Report fills what is left of the frame Body Len   *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Rfq Response fills what is left of the frame Body Len states,     *)
(* which is what it is read from.                                          *)
(*                                                                         *)
(* Note: Reject fills what is left of the frame Body Len states, which is  *)
(* what it is read from.                                                   *)
(*                                                                         *)
(* Note: Retransmit Me Message Response fills what is left of the frame    *)
(* Body Len states, which is what it is read from.                         *)
(*                                                                         *)
(* Note: Retransmit Response fills what is left of the frame Body Len      *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Risk Notification Broadcast fills what is left of the frame Body  *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Service Availability Broadcast fills what is left of the frame    *)
(* Body Len states, which is what it is read from.                         *)
(*                                                                         *)
(* Note: Subscribe Response fills what is left of the frame Body Len       *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Tes Approve Broadcast fills what is left of the frame Body Len    *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Tes Broadcast fills what is left of the frame Body Len states,    *)
(* which is what it is read from.                                          *)
(*                                                                         *)
(* Note: Tes Delete Broadcast fills what is left of the frame Body Len     *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Tes Execution Broadcast fills what is left of the frame Body Len  *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Tes Response fills what is left of the frame Body Len states,     *)
(* which is what it is read from.                                          *)
(*                                                                         *)
(* Note: Tes Trade Broadcast fills what is left of the frame Body Len      *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Tes Trading Session Status Broadcast fills what is left of the    *)
(* frame Body Len states, which is what it is read from.                   *)
(*                                                                         *)
(* Note: Tes Upload Broadcast fills what is left of the frame Body Len     *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Tm Trading Session Status Broadcast fills what is left of the     *)
(* frame Body Len states, which is what it is read from.                   *)
(*                                                                         *)
(* Note: Throttle Update Notification fills what is left of the frame Body *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Trade Broadcast fills what is left of the frame Body Len states,  *)
(* which is what it is read from.                                          *)
(*                                                                         *)
(* Note: Trading Session Status Broadcast fills what is left of the frame  *)
(* Body Len states, which is what it is read from.                         *)
(*                                                                         *)
(* Note: Unsubscribe Response fills what is left of the frame Body Len     *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: User Login Response fills what is left of the frame Body Len      *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: User Logout Response fills what is left of the frame Body Len     *)
(* states, which is what it is read from.                                  *)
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
(* Nr Response Header Me Comp: 56 bytes                                    *)
(***************************************************************************)

NrResponseHeaderMeComp ==
    [ requestTime     : Sample(8),
      requestOut      : Sample(8),
      trdRegTsTimeIn  : Sample(8),
      trdRegTsTimeOut : Sample(8),
      responseIn      : Sample(8),
      sendingTime     : Sample(8),
      msgSeqNum       : Sample(4),
      lastFragment    : Sample(1),
      pad3            : Sample(3) ]

EncodeNrResponseHeaderMeComp(message) ==
    message.requestTime
        \o message.requestOut
        \o message.trdRegTsTimeIn
        \o message.trdRegTsTimeOut
        \o message.responseIn
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.lastFragment
        \o message.pad3

DecodeNrResponseHeaderMeComp(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET requestOut == ReadBytes(requestTime.rest, 8) IN IF ~requestOut.ok THEN Fail ELSE
    LET trdRegTsTimeIn == ReadBytes(requestOut.rest, 8) IN IF ~trdRegTsTimeIn.ok THEN Fail ELSE
    LET trdRegTsTimeOut == ReadBytes(trdRegTsTimeIn.rest, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET responseIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~responseIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(responseIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(msgSeqNum.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ requestTime     |-> requestTime.value,
         requestOut      |-> requestOut.value,
         trdRegTsTimeIn  |-> trdRegTsTimeIn.value,
         trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         responseIn      |-> responseIn.value,
         sendingTime     |-> sendingTime.value,
         msgSeqNum       |-> msgSeqNum.value,
         lastFragment    |-> lastFragment.value,
         pad3            |-> pad3.value ], pad3.rest)

ZeroNrResponseHeaderMeComp ==
    [ requestTime     |-> [i \in 1 .. 8 |-> 0],
      requestOut      |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeIn  |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      responseIn      |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum       |-> [i \in 1 .. 4 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad3            |-> [i \in 1 .. 3 |-> 0] ]

(* Nr Response Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedNrResponseHeaderMeComp ==
    { ZeroNrResponseHeaderMeComp }
        \cup { [ZeroNrResponseHeaderMeComp EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp EXCEPT !.requestOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp EXCEPT !.trdRegTsTimeIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp EXCEPT !.responseIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroNrResponseHeaderMeComp EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroNrResponseHeaderMeComp EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Instrmt Leg Grp Comp: 32 bytes                                          *)
(***************************************************************************)

InstrmtLegGrpComp ==
    [ legSecurityId   : Sample(8),
      legPrice        : Sample(8),
      legSymbol       : Sample(4),
      legRatioQty     : Sample(4),
      legSide         : Sample(1),
      legSecurityType : Sample(1),
      pad6            : Sample(6) ]

EncodeInstrmtLegGrpComp(message) ==
    message.legSecurityId
        \o message.legPrice
        \o message.legSymbol
        \o message.legRatioQty
        \o message.legSide
        \o message.legSecurityType
        \o message.pad6

DecodeInstrmtLegGrpComp(bytes) ==
    LET legSecurityId == ReadBytes(bytes, 8) IN IF ~legSecurityId.ok THEN Fail ELSE
    LET legPrice == ReadBytes(legSecurityId.rest, 8) IN IF ~legPrice.ok THEN Fail ELSE
    LET legSymbol == ReadBytes(legPrice.rest, 4) IN IF ~legSymbol.ok THEN Fail ELSE
    LET legRatioQty == ReadBytes(legSymbol.rest, 4) IN IF ~legRatioQty.ok THEN Fail ELSE
    LET legSide == ReadBytes(legRatioQty.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET legSecurityType == ReadBytes(legSide.rest, 1) IN IF ~legSecurityType.ok THEN Fail ELSE
    LET pad6 == ReadBytes(legSecurityType.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ legSecurityId   |-> legSecurityId.value,
         legPrice        |-> legPrice.value,
         legSymbol       |-> legSymbol.value,
         legRatioQty     |-> legRatioQty.value,
         legSide         |-> legSide.value,
         legSecurityType |-> legSecurityType.value,
         pad6            |-> pad6.value ], pad6.rest)

ZeroInstrmtLegGrpComp ==
    [ legSecurityId   |-> [i \in 1 .. 8 |-> 0],
      legPrice        |-> [i \in 1 .. 8 |-> 0],
      legSymbol       |-> [i \in 1 .. 4 |-> 0],
      legRatioQty     |-> [i \in 1 .. 4 |-> 0],
      legSide         |-> [i \in 1 .. 1 |-> 0],
      legSecurityType |-> [i \in 1 .. 1 |-> 0],
      pad6            |-> [i \in 1 .. 6 |-> 0] ]

(* Instrmt Leg Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedInstrmtLegGrpComp ==
    { ZeroInstrmtLegGrpComp }
        \cup { [ZeroInstrmtLegGrpComp EXCEPT !.legSecurityId = one] : one \in Sample(8) }
        \cup { [ZeroInstrmtLegGrpComp EXCEPT !.legPrice = one] : one \in Sample(8) }
        \cup { [ZeroInstrmtLegGrpComp EXCEPT !.legSymbol = one] : one \in Sample(4) }
        \cup { [ZeroInstrmtLegGrpComp EXCEPT !.legRatioQty = one] : one \in Sample(4) }
        \cup { [ZeroInstrmtLegGrpComp EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroInstrmtLegGrpComp EXCEPT !.legSecurityType = one] : one \in Sample(1) }
        \cup { [ZeroInstrmtLegGrpComp EXCEPT !.pad6 = one] : one \in Sample(6) }

(* A run of Instrmt Leg Grp Comp, written one after another *)
RECURSIVE EncodeInstrmtLegGrpCompList(_)
EncodeInstrmtLegGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstrmtLegGrpComp(Head(messages)) \o EncodeInstrmtLegGrpCompList(Tail(messages))

(* As many Instrmt Leg Grp Comp as the field that counts them says *)
RECURSIVE ReadInstrmtLegGrpCompList(_, _)
ReadInstrmtLegGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstrmtLegGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstrmtLegGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Instrmt Leg Grp Comp of each kind, for the lists that carry them *)
OneInstrmtLegGrpComp == { ZeroInstrmtLegGrpComp }

(***************************************************************************)
(* Add Complex Instrument Response                                         *)
(***************************************************************************)

AddComplexInstrumentResponse ==
    [ pad2                   : Sample(2),
      nrResponseHeaderMeComp : NrResponseHeaderMeComp,
      lowLimitPrice          : Sample(8),
      highLimitPrice         : Sample(8),
      securityId             : Sample(8),
      lastUpdateTime         : Sample(8),
      securityResponseId     : Sample(8),
      marketSegmentId        : Sample(4),
      numberOfSecurities     : Sample(4),
      securitySubType        : Sample(4),
      multilegModel          : Sample(1),
      impliedMarketIndicator : Sample(1),
      productComplex         : Sample(1),
      instrmtLegGrpComp      : SampleLists(OneInstrmtLegGrpComp) ]

EncodeAddComplexInstrumentResponse(message) ==
    message.pad2
        \o EncodeNrResponseHeaderMeComp(message.nrResponseHeaderMeComp)
        \o message.lowLimitPrice
        \o message.highLimitPrice
        \o message.securityId
        \o message.lastUpdateTime
        \o message.securityResponseId
        \o message.marketSegmentId
        \o message.numberOfSecurities
        \o message.securitySubType
        \o message.multilegModel
        \o message.impliedMarketIndicator
        \o message.productComplex
        \o EncodeUIntBE(Len(message.instrmtLegGrpComp), 1)
        \o EncodeInstrmtLegGrpCompList(message.instrmtLegGrpComp)

DecodeAddComplexInstrumentResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET nrResponseHeaderMeComp == DecodeNrResponseHeaderMeComp(pad2.rest) IN IF ~nrResponseHeaderMeComp.ok THEN Fail ELSE
    LET lowLimitPrice == ReadBytes(nrResponseHeaderMeComp.rest, 8) IN IF ~lowLimitPrice.ok THEN Fail ELSE
    LET highLimitPrice == ReadBytes(lowLimitPrice.rest, 8) IN IF ~highLimitPrice.ok THEN Fail ELSE
    LET securityId == ReadBytes(highLimitPrice.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET lastUpdateTime == ReadBytes(securityId.rest, 8) IN IF ~lastUpdateTime.ok THEN Fail ELSE
    LET securityResponseId == ReadBytes(lastUpdateTime.rest, 8) IN IF ~securityResponseId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(securityResponseId.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET numberOfSecurities == ReadBytes(marketSegmentId.rest, 4) IN IF ~numberOfSecurities.ok THEN Fail ELSE
    LET securitySubType == ReadBytes(numberOfSecurities.rest, 4) IN IF ~securitySubType.ok THEN Fail ELSE
    LET multilegModel == ReadBytes(securitySubType.rest, 1) IN IF ~multilegModel.ok THEN Fail ELSE
    LET impliedMarketIndicator == ReadBytes(multilegModel.rest, 1) IN IF ~impliedMarketIndicator.ok THEN Fail ELSE
    LET productComplex == ReadBytes(impliedMarketIndicator.rest, 1) IN IF ~productComplex.ok THEN Fail ELSE
    LET noLegs == ReadUIntBE(productComplex.rest, 1) IN IF ~noLegs.ok THEN Fail ELSE
    LET instrmtLegGrpComp == ReadInstrmtLegGrpCompList(noLegs.rest, noLegs.value) IN IF ~instrmtLegGrpComp.ok THEN Fail ELSE
    Ok([ pad2                   |-> pad2.value,
         nrResponseHeaderMeComp |-> nrResponseHeaderMeComp.value,
         lowLimitPrice          |-> lowLimitPrice.value,
         highLimitPrice         |-> highLimitPrice.value,
         securityId             |-> securityId.value,
         lastUpdateTime         |-> lastUpdateTime.value,
         securityResponseId     |-> securityResponseId.value,
         marketSegmentId        |-> marketSegmentId.value,
         numberOfSecurities     |-> numberOfSecurities.value,
         securitySubType        |-> securitySubType.value,
         multilegModel          |-> multilegModel.value,
         impliedMarketIndicator |-> impliedMarketIndicator.value,
         productComplex         |-> productComplex.value,
         instrmtLegGrpComp      |-> instrmtLegGrpComp.value ], instrmtLegGrpComp.rest)

ZeroAddComplexInstrumentResponse ==
    [ pad2                   |-> [i \in 1 .. 2 |-> 0],
      nrResponseHeaderMeComp |-> ZeroNrResponseHeaderMeComp,
      lowLimitPrice          |-> [i \in 1 .. 8 |-> 0],
      highLimitPrice         |-> [i \in 1 .. 8 |-> 0],
      securityId             |-> [i \in 1 .. 8 |-> 0],
      lastUpdateTime         |-> [i \in 1 .. 8 |-> 0],
      securityResponseId     |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId        |-> [i \in 1 .. 4 |-> 0],
      numberOfSecurities     |-> [i \in 1 .. 4 |-> 0],
      securitySubType        |-> [i \in 1 .. 4 |-> 0],
      multilegModel          |-> [i \in 1 .. 1 |-> 0],
      impliedMarketIndicator |-> [i \in 1 .. 1 |-> 0],
      productComplex         |-> [i \in 1 .. 1 |-> 0],
      instrmtLegGrpComp      |-> << >> ]

(* Add Complex Instrument Response at zero, then each field in turn at the values it is checked at *)
CheckedAddComplexInstrumentResponse ==
    { ZeroAddComplexInstrumentResponse }
        \cup { [ZeroAddComplexInstrumentResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroAddComplexInstrumentResponse EXCEPT !.nrResponseHeaderMeComp = one] : one \in CheckedNrResponseHeaderMeComp }
        \cup { [ZeroAddComplexInstrumentResponse EXCEPT !.lowLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroAddComplexInstrumentResponse EXCEPT !.highLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroAddComplexInstrumentResponse EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroAddComplexInstrumentResponse EXCEPT !.lastUpdateTime = one] : one \in Sample(8) }
        \cup { [ZeroAddComplexInstrumentResponse EXCEPT !.securityResponseId = one] : one \in Sample(8) }
        \cup { [ZeroAddComplexInstrumentResponse EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroAddComplexInstrumentResponse EXCEPT !.numberOfSecurities = one] : one \in Sample(4) }
        \cup { [ZeroAddComplexInstrumentResponse EXCEPT !.securitySubType = one] : one \in Sample(4) }
        \cup { [ZeroAddComplexInstrumentResponse EXCEPT !.multilegModel = one] : one \in Sample(1) }
        \cup { [ZeroAddComplexInstrumentResponse EXCEPT !.impliedMarketIndicator = one] : one \in Sample(1) }
        \cup { [ZeroAddComplexInstrumentResponse EXCEPT !.productComplex = one] : one \in Sample(1) }
        \cup { [ZeroAddComplexInstrumentResponse EXCEPT !.instrmtLegGrpComp = one] : one \in SampleLists(OneInstrmtLegGrpComp) }

(***************************************************************************)
(* Nr Response Header Me Comp: 56 bytes                                    *)
(***************************************************************************)

NrResponseHeaderMeComp2 ==
    [ requestTime     : Sample(8),
      requestOut      : Sample(8),
      trdRegTsTimeIn  : Sample(8),
      trdRegTsTimeOut : Sample(8),
      responseIn      : Sample(8),
      sendingTime     : Sample(8),
      msgSeqNum       : Sample(4),
      lastFragment    : Sample(1),
      pad3            : Sample(3) ]

EncodeNrResponseHeaderMeComp2(message) ==
    message.requestTime
        \o message.requestOut
        \o message.trdRegTsTimeIn
        \o message.trdRegTsTimeOut
        \o message.responseIn
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.lastFragment
        \o message.pad3

DecodeNrResponseHeaderMeComp2(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET requestOut == ReadBytes(requestTime.rest, 8) IN IF ~requestOut.ok THEN Fail ELSE
    LET trdRegTsTimeIn == ReadBytes(requestOut.rest, 8) IN IF ~trdRegTsTimeIn.ok THEN Fail ELSE
    LET trdRegTsTimeOut == ReadBytes(trdRegTsTimeIn.rest, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET responseIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~responseIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(responseIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(msgSeqNum.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ requestTime     |-> requestTime.value,
         requestOut      |-> requestOut.value,
         trdRegTsTimeIn  |-> trdRegTsTimeIn.value,
         trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         responseIn      |-> responseIn.value,
         sendingTime     |-> sendingTime.value,
         msgSeqNum       |-> msgSeqNum.value,
         lastFragment    |-> lastFragment.value,
         pad3            |-> pad3.value ], pad3.rest)

ZeroNrResponseHeaderMeComp2 ==
    [ requestTime     |-> [i \in 1 .. 8 |-> 0],
      requestOut      |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeIn  |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      responseIn      |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum       |-> [i \in 1 .. 4 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad3            |-> [i \in 1 .. 3 |-> 0] ]

(* Nr Response Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedNrResponseHeaderMeComp2 ==
    { ZeroNrResponseHeaderMeComp2 }
        \cup { [ZeroNrResponseHeaderMeComp2 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp2 EXCEPT !.requestOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp2 EXCEPT !.trdRegTsTimeIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp2 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp2 EXCEPT !.responseIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp2 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp2 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroNrResponseHeaderMeComp2 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroNrResponseHeaderMeComp2 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Add Flexible Instrument Response: 106 bytes                             *)
(***************************************************************************)

AddFlexibleInstrumentResponse ==
    [ pad2                   : Sample(2),
      nrResponseHeaderMeComp : NrResponseHeaderMeComp2,
      securityResponseId     : Sample(8),
      securityId             : Sample(8),
      strikePrice            : Sample(8),
      marketSegmentId        : Sample(4),
      maturityDate           : Sample(4),
      productComplex         : Sample(1),
      settlMethod            : Sample(1),
      optAttribute           : Sample(1),
      putOrCall              : Sample(1),
      exerciseStyle          : Sample(1),
      symbol                 : Sample(4),
      pad7                   : Sample(7) ]

EncodeAddFlexibleInstrumentResponse(message) ==
    message.pad2
        \o EncodeNrResponseHeaderMeComp2(message.nrResponseHeaderMeComp)
        \o message.securityResponseId
        \o message.securityId
        \o message.strikePrice
        \o message.marketSegmentId
        \o message.maturityDate
        \o message.productComplex
        \o message.settlMethod
        \o message.optAttribute
        \o message.putOrCall
        \o message.exerciseStyle
        \o message.symbol
        \o message.pad7

DecodeAddFlexibleInstrumentResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET nrResponseHeaderMeComp == DecodeNrResponseHeaderMeComp2(pad2.rest) IN IF ~nrResponseHeaderMeComp.ok THEN Fail ELSE
    LET securityResponseId == ReadBytes(nrResponseHeaderMeComp.rest, 8) IN IF ~securityResponseId.ok THEN Fail ELSE
    LET securityId == ReadBytes(securityResponseId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(securityId.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(strikePrice.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(marketSegmentId.rest, 4) IN IF ~maturityDate.ok THEN Fail ELSE
    LET productComplex == ReadBytes(maturityDate.rest, 1) IN IF ~productComplex.ok THEN Fail ELSE
    LET settlMethod == ReadBytes(productComplex.rest, 1) IN IF ~settlMethod.ok THEN Fail ELSE
    LET optAttribute == ReadBytes(settlMethod.rest, 1) IN IF ~optAttribute.ok THEN Fail ELSE
    LET putOrCall == ReadBytes(optAttribute.rest, 1) IN IF ~putOrCall.ok THEN Fail ELSE
    LET exerciseStyle == ReadBytes(putOrCall.rest, 1) IN IF ~exerciseStyle.ok THEN Fail ELSE
    LET symbol == ReadBytes(exerciseStyle.rest, 4) IN IF ~symbol.ok THEN Fail ELSE
    LET pad7 == ReadBytes(symbol.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ pad2                   |-> pad2.value,
         nrResponseHeaderMeComp |-> nrResponseHeaderMeComp.value,
         securityResponseId     |-> securityResponseId.value,
         securityId             |-> securityId.value,
         strikePrice            |-> strikePrice.value,
         marketSegmentId        |-> marketSegmentId.value,
         maturityDate           |-> maturityDate.value,
         productComplex         |-> productComplex.value,
         settlMethod            |-> settlMethod.value,
         optAttribute           |-> optAttribute.value,
         putOrCall              |-> putOrCall.value,
         exerciseStyle          |-> exerciseStyle.value,
         symbol                 |-> symbol.value,
         pad7                   |-> pad7.value ], pad7.rest)

ZeroAddFlexibleInstrumentResponse ==
    [ pad2                   |-> [i \in 1 .. 2 |-> 0],
      nrResponseHeaderMeComp |-> ZeroNrResponseHeaderMeComp2,
      securityResponseId     |-> [i \in 1 .. 8 |-> 0],
      securityId             |-> [i \in 1 .. 8 |-> 0],
      strikePrice            |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId        |-> [i \in 1 .. 4 |-> 0],
      maturityDate           |-> [i \in 1 .. 4 |-> 0],
      productComplex         |-> [i \in 1 .. 1 |-> 0],
      settlMethod            |-> [i \in 1 .. 1 |-> 0],
      optAttribute           |-> [i \in 1 .. 1 |-> 0],
      putOrCall              |-> [i \in 1 .. 1 |-> 0],
      exerciseStyle          |-> [i \in 1 .. 1 |-> 0],
      symbol                 |-> [i \in 1 .. 4 |-> 0],
      pad7                   |-> [i \in 1 .. 7 |-> 0] ]

(* Add Flexible Instrument Response at zero, then each field in turn at the values it is checked at *)
CheckedAddFlexibleInstrumentResponse ==
    { ZeroAddFlexibleInstrumentResponse }
        \cup { [ZeroAddFlexibleInstrumentResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroAddFlexibleInstrumentResponse EXCEPT !.nrResponseHeaderMeComp = one] : one \in CheckedNrResponseHeaderMeComp2 }
        \cup { [ZeroAddFlexibleInstrumentResponse EXCEPT !.securityResponseId = one] : one \in Sample(8) }
        \cup { [ZeroAddFlexibleInstrumentResponse EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroAddFlexibleInstrumentResponse EXCEPT !.strikePrice = one] : one \in Sample(8) }
        \cup { [ZeroAddFlexibleInstrumentResponse EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroAddFlexibleInstrumentResponse EXCEPT !.maturityDate = one] : one \in Sample(4) }
        \cup { [ZeroAddFlexibleInstrumentResponse EXCEPT !.productComplex = one] : one \in Sample(1) }
        \cup { [ZeroAddFlexibleInstrumentResponse EXCEPT !.settlMethod = one] : one \in Sample(1) }
        \cup { [ZeroAddFlexibleInstrumentResponse EXCEPT !.optAttribute = one] : one \in Sample(1) }
        \cup { [ZeroAddFlexibleInstrumentResponse EXCEPT !.putOrCall = one] : one \in Sample(1) }
        \cup { [ZeroAddFlexibleInstrumentResponse EXCEPT !.exerciseStyle = one] : one \in Sample(1) }
        \cup { [ZeroAddFlexibleInstrumentResponse EXCEPT !.symbol = one] : one \in Sample(4) }
        \cup { [ZeroAddFlexibleInstrumentResponse EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Notif Header Comp: 8 bytes                                              *)
(***************************************************************************)

NotifHeaderComp ==
    [ sendingTime : Sample(8) ]

EncodeNotifHeaderComp(message) ==
    message.sendingTime

DecodeNotifHeaderComp(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ sendingTime |-> sendingTime.value ], sendingTime.rest)

ZeroNotifHeaderComp ==
    [ sendingTime |-> [i \in 1 .. 8 |-> 0] ]

(* Notif Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedNotifHeaderComp ==
    { ZeroNotifHeaderComp }
        \cup { [ZeroNotifHeaderComp EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Broadcast Error Notification                                            *)
(***************************************************************************)

BroadcastErrorNotification ==
    [ pad2             : Sample(2),
      notifHeaderComp  : NotifHeaderComp,
      applIdStatus     : Sample(4),
      refApplSubId     : Sample(4),
      refApplId        : Sample(1),
      sessionStatus    : Sample(1),
      pad4             : Sample(4),
      varText          : SampleBytes,
      alignmentPadding : SampleBytes ]

EncodeBroadcastErrorNotification(message) ==
    message.pad2
        \o EncodeNotifHeaderComp(message.notifHeaderComp)
        \o message.applIdStatus
        \o message.refApplSubId
        \o EncodeUIntLE(Len(message.varText), 2)
        \o message.refApplId
        \o message.sessionStatus
        \o message.pad4
        \o message.varText
        \o message.alignmentPadding

DecodeBroadcastErrorNotification(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET notifHeaderComp == DecodeNotifHeaderComp(pad2.rest) IN IF ~notifHeaderComp.ok THEN Fail ELSE
    LET applIdStatus == ReadBytes(notifHeaderComp.rest, 4) IN IF ~applIdStatus.ok THEN Fail ELSE
    LET refApplSubId == ReadBytes(applIdStatus.rest, 4) IN IF ~refApplSubId.ok THEN Fail ELSE
    LET varTextLen == ReadUIntLE(refApplSubId.rest, 2) IN IF ~varTextLen.ok THEN Fail ELSE
    LET refApplId == ReadBytes(varTextLen.rest, 1) IN IF ~refApplId.ok THEN Fail ELSE
    LET sessionStatus == ReadBytes(refApplId.rest, 1) IN IF ~sessionStatus.ok THEN Fail ELSE
    LET pad4 == ReadBytes(sessionStatus.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    LET varText == ReadBytes(pad4.rest, varTextLen.value) IN IF ~varText.ok THEN Fail ELSE
    LET alignmentPadding == Ok(varText.rest, << >>) IN IF ~alignmentPadding.ok THEN Fail ELSE
    Ok([ pad2             |-> pad2.value,
         notifHeaderComp  |-> notifHeaderComp.value,
         applIdStatus     |-> applIdStatus.value,
         refApplSubId     |-> refApplSubId.value,
         refApplId        |-> refApplId.value,
         sessionStatus    |-> sessionStatus.value,
         pad4             |-> pad4.value,
         varText          |-> varText.value,
         alignmentPadding |-> alignmentPadding.value ], alignmentPadding.rest)

ZeroBroadcastErrorNotification ==
    [ pad2             |-> [i \in 1 .. 2 |-> 0],
      notifHeaderComp  |-> ZeroNotifHeaderComp,
      applIdStatus     |-> [i \in 1 .. 4 |-> 0],
      refApplSubId     |-> [i \in 1 .. 4 |-> 0],
      refApplId        |-> [i \in 1 .. 1 |-> 0],
      sessionStatus    |-> [i \in 1 .. 1 |-> 0],
      pad4             |-> [i \in 1 .. 4 |-> 0],
      varText          |-> << >>,
      alignmentPadding |-> << >> ]

(* Broadcast Error Notification at zero, then each field in turn at the values it is checked at *)
CheckedBroadcastErrorNotification ==
    { ZeroBroadcastErrorNotification }
        \cup { [ZeroBroadcastErrorNotification EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroBroadcastErrorNotification EXCEPT !.notifHeaderComp = one] : one \in CheckedNotifHeaderComp }
        \cup { [ZeroBroadcastErrorNotification EXCEPT !.applIdStatus = one] : one \in Sample(4) }
        \cup { [ZeroBroadcastErrorNotification EXCEPT !.refApplSubId = one] : one \in Sample(4) }
        \cup { [ZeroBroadcastErrorNotification EXCEPT !.refApplId = one] : one \in Sample(1) }
        \cup { [ZeroBroadcastErrorNotification EXCEPT !.sessionStatus = one] : one \in Sample(1) }
        \cup { [ZeroBroadcastErrorNotification EXCEPT !.pad4 = one] : one \in Sample(4) }
        \cup { [ZeroBroadcastErrorNotification EXCEPT !.varText = one] : one \in SampleBytes }
        \cup { [ZeroBroadcastErrorNotification EXCEPT !.alignmentPadding = one] : one \in SampleBytes }

(***************************************************************************)
(* Nr Response Header Me Comp: 56 bytes                                    *)
(***************************************************************************)

NrResponseHeaderMeComp3 ==
    [ requestTime     : Sample(8),
      requestOut      : Sample(8),
      trdRegTsTimeIn  : Sample(8),
      trdRegTsTimeOut : Sample(8),
      responseIn      : Sample(8),
      sendingTime     : Sample(8),
      msgSeqNum       : Sample(4),
      lastFragment    : Sample(1),
      pad3            : Sample(3) ]

EncodeNrResponseHeaderMeComp3(message) ==
    message.requestTime
        \o message.requestOut
        \o message.trdRegTsTimeIn
        \o message.trdRegTsTimeOut
        \o message.responseIn
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.lastFragment
        \o message.pad3

DecodeNrResponseHeaderMeComp3(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET requestOut == ReadBytes(requestTime.rest, 8) IN IF ~requestOut.ok THEN Fail ELSE
    LET trdRegTsTimeIn == ReadBytes(requestOut.rest, 8) IN IF ~trdRegTsTimeIn.ok THEN Fail ELSE
    LET trdRegTsTimeOut == ReadBytes(trdRegTsTimeIn.rest, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET responseIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~responseIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(responseIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(msgSeqNum.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ requestTime     |-> requestTime.value,
         requestOut      |-> requestOut.value,
         trdRegTsTimeIn  |-> trdRegTsTimeIn.value,
         trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         responseIn      |-> responseIn.value,
         sendingTime     |-> sendingTime.value,
         msgSeqNum       |-> msgSeqNum.value,
         lastFragment    |-> lastFragment.value,
         pad3            |-> pad3.value ], pad3.rest)

ZeroNrResponseHeaderMeComp3 ==
    [ requestTime     |-> [i \in 1 .. 8 |-> 0],
      requestOut      |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeIn  |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      responseIn      |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum       |-> [i \in 1 .. 4 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad3            |-> [i \in 1 .. 3 |-> 0] ]

(* Nr Response Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedNrResponseHeaderMeComp3 ==
    { ZeroNrResponseHeaderMeComp3 }
        \cup { [ZeroNrResponseHeaderMeComp3 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp3 EXCEPT !.requestOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp3 EXCEPT !.trdRegTsTimeIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp3 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp3 EXCEPT !.responseIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp3 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp3 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroNrResponseHeaderMeComp3 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroNrResponseHeaderMeComp3 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Cross Request Response: 66 bytes                                        *)
(***************************************************************************)

CrossRequestResponse ==
    [ pad2                   : Sample(2),
      nrResponseHeaderMeComp : NrResponseHeaderMeComp3,
      execId                 : Sample(8) ]

EncodeCrossRequestResponse(message) ==
    message.pad2
        \o EncodeNrResponseHeaderMeComp3(message.nrResponseHeaderMeComp)
        \o message.execId

DecodeCrossRequestResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET nrResponseHeaderMeComp == DecodeNrResponseHeaderMeComp3(pad2.rest) IN IF ~nrResponseHeaderMeComp.ok THEN Fail ELSE
    LET execId == ReadBytes(nrResponseHeaderMeComp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    Ok([ pad2                   |-> pad2.value,
         nrResponseHeaderMeComp |-> nrResponseHeaderMeComp.value,
         execId                 |-> execId.value ], execId.rest)

ZeroCrossRequestResponse ==
    [ pad2                   |-> [i \in 1 .. 2 |-> 0],
      nrResponseHeaderMeComp |-> ZeroNrResponseHeaderMeComp3,
      execId                 |-> [i \in 1 .. 8 |-> 0] ]

(* Cross Request Response at zero, then each field in turn at the values it is checked at *)
CheckedCrossRequestResponse ==
    { ZeroCrossRequestResponse }
        \cup { [ZeroCrossRequestResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroCrossRequestResponse EXCEPT !.nrResponseHeaderMeComp = one] : one \in CheckedNrResponseHeaderMeComp3 }
        \cup { [ZeroCrossRequestResponse EXCEPT !.execId = one] : one \in Sample(8) }

(***************************************************************************)
(* Rbc Header Me Comp: 56 bytes                                            *)
(***************************************************************************)

RbcHeaderMeComp ==
    [ trdRegTsTimeOut : Sample(8),
      notificationIn  : Sample(8),
      sendingTime     : Sample(8),
      applSubId       : Sample(4),
      partitionId     : Sample(2),
      applMsgId       : Sample(16),
      applId          : Sample(1),
      applResendFlag  : Sample(1),
      lastFragment    : Sample(1),
      pad7            : Sample(7) ]

EncodeRbcHeaderMeComp(message) ==
    message.trdRegTsTimeOut
        \o message.notificationIn
        \o message.sendingTime
        \o message.applSubId
        \o message.partitionId
        \o message.applMsgId
        \o message.applId
        \o message.applResendFlag
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderMeComp(bytes) ==
    LET trdRegTsTimeOut == ReadBytes(bytes, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET notificationIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~notificationIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(notificationIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSubId == ReadBytes(sendingTime.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applMsgId == ReadBytes(partitionId.rest, 16) IN IF ~applMsgId.ok THEN Fail ELSE
    LET applId == ReadBytes(applMsgId.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(applId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applResendFlag.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         notificationIn  |-> notificationIn.value,
         sendingTime     |-> sendingTime.value,
         applSubId       |-> applSubId.value,
         partitionId     |-> partitionId.value,
         applMsgId       |-> applMsgId.value,
         applId          |-> applId.value,
         applResendFlag  |-> applResendFlag.value,
         lastFragment    |-> lastFragment.value,
         pad7            |-> pad7.value ], pad7.rest)

ZeroRbcHeaderMeComp ==
    [ trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      notificationIn  |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      applSubId       |-> [i \in 1 .. 4 |-> 0],
      partitionId     |-> [i \in 1 .. 2 |-> 0],
      applMsgId       |-> [i \in 1 .. 16 |-> 0],
      applId          |-> [i \in 1 .. 1 |-> 0],
      applResendFlag  |-> [i \in 1 .. 1 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad7            |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderMeComp ==
    { ZeroRbcHeaderMeComp }
        \cup { [ZeroRbcHeaderMeComp EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp EXCEPT !.notificationIn = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderMeComp EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderMeComp EXCEPT !.applMsgId = one] : one \in Sample(16) }
        \cup { [ZeroRbcHeaderMeComp EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Not Affected Orders Grp Comp: 16 bytes                                  *)
(***************************************************************************)

NotAffectedOrdersGrpComp ==
    [ notAffectedOrderId : Sample(8),
      notAffOrigClOrdId  : Sample(8) ]

EncodeNotAffectedOrdersGrpComp(message) ==
    message.notAffectedOrderId
        \o message.notAffOrigClOrdId

DecodeNotAffectedOrdersGrpComp(bytes) ==
    LET notAffectedOrderId == ReadBytes(bytes, 8) IN IF ~notAffectedOrderId.ok THEN Fail ELSE
    LET notAffOrigClOrdId == ReadBytes(notAffectedOrderId.rest, 8) IN IF ~notAffOrigClOrdId.ok THEN Fail ELSE
    Ok([ notAffectedOrderId |-> notAffectedOrderId.value,
         notAffOrigClOrdId  |-> notAffOrigClOrdId.value ], notAffOrigClOrdId.rest)

ZeroNotAffectedOrdersGrpComp ==
    [ notAffectedOrderId |-> [i \in 1 .. 8 |-> 0],
      notAffOrigClOrdId  |-> [i \in 1 .. 8 |-> 0] ]

(* Not Affected Orders Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedNotAffectedOrdersGrpComp ==
    { ZeroNotAffectedOrdersGrpComp }
        \cup { [ZeroNotAffectedOrdersGrpComp EXCEPT !.notAffectedOrderId = one] : one \in Sample(8) }
        \cup { [ZeroNotAffectedOrdersGrpComp EXCEPT !.notAffOrigClOrdId = one] : one \in Sample(8) }

(* A run of Not Affected Orders Grp Comp, written one after another *)
RECURSIVE EncodeNotAffectedOrdersGrpCompList(_)
EncodeNotAffectedOrdersGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeNotAffectedOrdersGrpComp(Head(messages)) \o EncodeNotAffectedOrdersGrpCompList(Tail(messages))

(* As many Not Affected Orders Grp Comp as the field that counts them says *)
RECURSIVE ReadNotAffectedOrdersGrpCompList(_, _)
ReadNotAffectedOrdersGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeNotAffectedOrdersGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadNotAffectedOrdersGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Not Affected Orders Grp Comp of each kind, for the lists that carry them *)
OneNotAffectedOrdersGrpComp == { ZeroNotAffectedOrdersGrpComp }

(***************************************************************************)
(* Delete All Order Broadcast                                              *)
(***************************************************************************)

DeleteAllOrderBroadcast ==
    [ pad2                         : Sample(2),
      rbcHeaderMeComp              : RbcHeaderMeComp,
      massActionReportId           : Sample(8),
      securityId                   : Sample(8),
      price                        : Sample(8),
      marketSegmentId              : Sample(4),
      targetPartyIdSessionId       : Sample(4),
      targetPartyIdExecutingTrader : Sample(4),
      partyIdEnteringTrader        : Sample(4),
      partyIdEnteringFirm          : Sample(1),
      massActionReason             : Sample(1),
      execInst                     : Sample(1),
      side                         : Sample(1),
      pad2v2                       : Sample(2),
      notAffectedOrdersGrpComp     : SampleLists(OneNotAffectedOrdersGrpComp) ]

EncodeDeleteAllOrderBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderMeComp(message.rbcHeaderMeComp)
        \o message.massActionReportId
        \o message.securityId
        \o message.price
        \o message.marketSegmentId
        \o message.targetPartyIdSessionId
        \o message.targetPartyIdExecutingTrader
        \o message.partyIdEnteringTrader
        \o EncodeUIntLE(Len(message.notAffectedOrdersGrpComp), 2)
        \o message.partyIdEnteringFirm
        \o message.massActionReason
        \o message.execInst
        \o message.side
        \o message.pad2v2
        \o EncodeNotAffectedOrdersGrpCompList(message.notAffectedOrdersGrpComp)

DecodeDeleteAllOrderBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderMeComp == DecodeRbcHeaderMeComp(pad2.rest) IN IF ~rbcHeaderMeComp.ok THEN Fail ELSE
    LET massActionReportId == ReadBytes(rbcHeaderMeComp.rest, 8) IN IF ~massActionReportId.ok THEN Fail ELSE
    LET securityId == ReadBytes(massActionReportId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET price == ReadBytes(securityId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(price.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET targetPartyIdSessionId == ReadBytes(marketSegmentId.rest, 4) IN IF ~targetPartyIdSessionId.ok THEN Fail ELSE
    LET targetPartyIdExecutingTrader == ReadBytes(targetPartyIdSessionId.rest, 4) IN IF ~targetPartyIdExecutingTrader.ok THEN Fail ELSE
    LET partyIdEnteringTrader == ReadBytes(targetPartyIdExecutingTrader.rest, 4) IN IF ~partyIdEnteringTrader.ok THEN Fail ELSE
    LET noNotAffectedOrders == ReadUIntLE(partyIdEnteringTrader.rest, 2) IN IF ~noNotAffectedOrders.ok THEN Fail ELSE
    LET partyIdEnteringFirm == ReadBytes(noNotAffectedOrders.rest, 1) IN IF ~partyIdEnteringFirm.ok THEN Fail ELSE
    LET massActionReason == ReadBytes(partyIdEnteringFirm.rest, 1) IN IF ~massActionReason.ok THEN Fail ELSE
    LET execInst == ReadBytes(massActionReason.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET side == ReadBytes(execInst.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET pad2v2 == ReadBytes(side.rest, 2) IN IF ~pad2v2.ok THEN Fail ELSE
    LET notAffectedOrdersGrpComp == ReadNotAffectedOrdersGrpCompList(pad2v2.rest, noNotAffectedOrders.value) IN IF ~notAffectedOrdersGrpComp.ok THEN Fail ELSE
    Ok([ pad2                         |-> pad2.value,
         rbcHeaderMeComp              |-> rbcHeaderMeComp.value,
         massActionReportId           |-> massActionReportId.value,
         securityId                   |-> securityId.value,
         price                        |-> price.value,
         marketSegmentId              |-> marketSegmentId.value,
         targetPartyIdSessionId       |-> targetPartyIdSessionId.value,
         targetPartyIdExecutingTrader |-> targetPartyIdExecutingTrader.value,
         partyIdEnteringTrader        |-> partyIdEnteringTrader.value,
         partyIdEnteringFirm          |-> partyIdEnteringFirm.value,
         massActionReason             |-> massActionReason.value,
         execInst                     |-> execInst.value,
         side                         |-> side.value,
         pad2v2                       |-> pad2v2.value,
         notAffectedOrdersGrpComp     |-> notAffectedOrdersGrpComp.value ], notAffectedOrdersGrpComp.rest)

ZeroDeleteAllOrderBroadcast ==
    [ pad2                         |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderMeComp              |-> ZeroRbcHeaderMeComp,
      massActionReportId           |-> [i \in 1 .. 8 |-> 0],
      securityId                   |-> [i \in 1 .. 8 |-> 0],
      price                        |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId              |-> [i \in 1 .. 4 |-> 0],
      targetPartyIdSessionId       |-> [i \in 1 .. 4 |-> 0],
      targetPartyIdExecutingTrader |-> [i \in 1 .. 4 |-> 0],
      partyIdEnteringTrader        |-> [i \in 1 .. 4 |-> 0],
      partyIdEnteringFirm          |-> [i \in 1 .. 1 |-> 0],
      massActionReason             |-> [i \in 1 .. 1 |-> 0],
      execInst                     |-> [i \in 1 .. 1 |-> 0],
      side                         |-> [i \in 1 .. 1 |-> 0],
      pad2v2                       |-> [i \in 1 .. 2 |-> 0],
      notAffectedOrdersGrpComp     |-> << >> ]

(* Delete All Order Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedDeleteAllOrderBroadcast ==
    { ZeroDeleteAllOrderBroadcast }
        \cup { [ZeroDeleteAllOrderBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroDeleteAllOrderBroadcast EXCEPT !.rbcHeaderMeComp = one] : one \in CheckedRbcHeaderMeComp }
        \cup { [ZeroDeleteAllOrderBroadcast EXCEPT !.massActionReportId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteAllOrderBroadcast EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteAllOrderBroadcast EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroDeleteAllOrderBroadcast EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroDeleteAllOrderBroadcast EXCEPT !.targetPartyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroDeleteAllOrderBroadcast EXCEPT !.targetPartyIdExecutingTrader = one] : one \in Sample(4) }
        \cup { [ZeroDeleteAllOrderBroadcast EXCEPT !.partyIdEnteringTrader = one] : one \in Sample(4) }
        \cup { [ZeroDeleteAllOrderBroadcast EXCEPT !.partyIdEnteringFirm = one] : one \in Sample(1) }
        \cup { [ZeroDeleteAllOrderBroadcast EXCEPT !.massActionReason = one] : one \in Sample(1) }
        \cup { [ZeroDeleteAllOrderBroadcast EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroDeleteAllOrderBroadcast EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroDeleteAllOrderBroadcast EXCEPT !.pad2v2 = one] : one \in Sample(2) }
        \cup { [ZeroDeleteAllOrderBroadcast EXCEPT !.notAffectedOrdersGrpComp = one] : one \in SampleLists(OneNotAffectedOrdersGrpComp) }

(***************************************************************************)
(* Nr Response Header Me Comp: 56 bytes                                    *)
(***************************************************************************)

NrResponseHeaderMeComp4 ==
    [ requestTime     : Sample(8),
      requestOut      : Sample(8),
      trdRegTsTimeIn  : Sample(8),
      trdRegTsTimeOut : Sample(8),
      responseIn      : Sample(8),
      sendingTime     : Sample(8),
      msgSeqNum       : Sample(4),
      lastFragment    : Sample(1),
      pad3            : Sample(3) ]

EncodeNrResponseHeaderMeComp4(message) ==
    message.requestTime
        \o message.requestOut
        \o message.trdRegTsTimeIn
        \o message.trdRegTsTimeOut
        \o message.responseIn
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.lastFragment
        \o message.pad3

DecodeNrResponseHeaderMeComp4(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET requestOut == ReadBytes(requestTime.rest, 8) IN IF ~requestOut.ok THEN Fail ELSE
    LET trdRegTsTimeIn == ReadBytes(requestOut.rest, 8) IN IF ~trdRegTsTimeIn.ok THEN Fail ELSE
    LET trdRegTsTimeOut == ReadBytes(trdRegTsTimeIn.rest, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET responseIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~responseIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(responseIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(msgSeqNum.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ requestTime     |-> requestTime.value,
         requestOut      |-> requestOut.value,
         trdRegTsTimeIn  |-> trdRegTsTimeIn.value,
         trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         responseIn      |-> responseIn.value,
         sendingTime     |-> sendingTime.value,
         msgSeqNum       |-> msgSeqNum.value,
         lastFragment    |-> lastFragment.value,
         pad3            |-> pad3.value ], pad3.rest)

ZeroNrResponseHeaderMeComp4 ==
    [ requestTime     |-> [i \in 1 .. 8 |-> 0],
      requestOut      |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeIn  |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      responseIn      |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum       |-> [i \in 1 .. 4 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad3            |-> [i \in 1 .. 3 |-> 0] ]

(* Nr Response Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedNrResponseHeaderMeComp4 ==
    { ZeroNrResponseHeaderMeComp4 }
        \cup { [ZeroNrResponseHeaderMeComp4 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp4 EXCEPT !.requestOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp4 EXCEPT !.trdRegTsTimeIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp4 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp4 EXCEPT !.responseIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp4 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp4 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroNrResponseHeaderMeComp4 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroNrResponseHeaderMeComp4 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Delete All Order Nr Response: 66 bytes                                  *)
(***************************************************************************)

DeleteAllOrderNrResponse ==
    [ pad2                   : Sample(2),
      nrResponseHeaderMeComp : NrResponseHeaderMeComp4,
      massActionReportId     : Sample(8) ]

EncodeDeleteAllOrderNrResponse(message) ==
    message.pad2
        \o EncodeNrResponseHeaderMeComp4(message.nrResponseHeaderMeComp)
        \o message.massActionReportId

DecodeDeleteAllOrderNrResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET nrResponseHeaderMeComp == DecodeNrResponseHeaderMeComp4(pad2.rest) IN IF ~nrResponseHeaderMeComp.ok THEN Fail ELSE
    LET massActionReportId == ReadBytes(nrResponseHeaderMeComp.rest, 8) IN IF ~massActionReportId.ok THEN Fail ELSE
    Ok([ pad2                   |-> pad2.value,
         nrResponseHeaderMeComp |-> nrResponseHeaderMeComp.value,
         massActionReportId     |-> massActionReportId.value ], massActionReportId.rest)

ZeroDeleteAllOrderNrResponse ==
    [ pad2                   |-> [i \in 1 .. 2 |-> 0],
      nrResponseHeaderMeComp |-> ZeroNrResponseHeaderMeComp4,
      massActionReportId     |-> [i \in 1 .. 8 |-> 0] ]

(* Delete All Order Nr Response at zero, then each field in turn at the values it is checked at *)
CheckedDeleteAllOrderNrResponse ==
    { ZeroDeleteAllOrderNrResponse }
        \cup { [ZeroDeleteAllOrderNrResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroDeleteAllOrderNrResponse EXCEPT !.nrResponseHeaderMeComp = one] : one \in CheckedNrResponseHeaderMeComp4 }
        \cup { [ZeroDeleteAllOrderNrResponse EXCEPT !.massActionReportId = one] : one \in Sample(8) }

(***************************************************************************)
(* Rbc Header Me Comp: 56 bytes                                            *)
(***************************************************************************)

RbcHeaderMeComp2 ==
    [ trdRegTsTimeOut : Sample(8),
      notificationIn  : Sample(8),
      sendingTime     : Sample(8),
      applSubId       : Sample(4),
      partitionId     : Sample(2),
      applMsgId       : Sample(16),
      applId          : Sample(1),
      applResendFlag  : Sample(1),
      lastFragment    : Sample(1),
      pad7            : Sample(7) ]

EncodeRbcHeaderMeComp2(message) ==
    message.trdRegTsTimeOut
        \o message.notificationIn
        \o message.sendingTime
        \o message.applSubId
        \o message.partitionId
        \o message.applMsgId
        \o message.applId
        \o message.applResendFlag
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderMeComp2(bytes) ==
    LET trdRegTsTimeOut == ReadBytes(bytes, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET notificationIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~notificationIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(notificationIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSubId == ReadBytes(sendingTime.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applMsgId == ReadBytes(partitionId.rest, 16) IN IF ~applMsgId.ok THEN Fail ELSE
    LET applId == ReadBytes(applMsgId.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(applId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applResendFlag.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         notificationIn  |-> notificationIn.value,
         sendingTime     |-> sendingTime.value,
         applSubId       |-> applSubId.value,
         partitionId     |-> partitionId.value,
         applMsgId       |-> applMsgId.value,
         applId          |-> applId.value,
         applResendFlag  |-> applResendFlag.value,
         lastFragment    |-> lastFragment.value,
         pad7            |-> pad7.value ], pad7.rest)

ZeroRbcHeaderMeComp2 ==
    [ trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      notificationIn  |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      applSubId       |-> [i \in 1 .. 4 |-> 0],
      partitionId     |-> [i \in 1 .. 2 |-> 0],
      applMsgId       |-> [i \in 1 .. 16 |-> 0],
      applId          |-> [i \in 1 .. 1 |-> 0],
      applResendFlag  |-> [i \in 1 .. 1 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad7            |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderMeComp2 ==
    { ZeroRbcHeaderMeComp2 }
        \cup { [ZeroRbcHeaderMeComp2 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp2 EXCEPT !.notificationIn = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp2 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp2 EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderMeComp2 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderMeComp2 EXCEPT !.applMsgId = one] : one \in Sample(16) }
        \cup { [ZeroRbcHeaderMeComp2 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp2 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp2 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp2 EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Delete All Order Quote Event Broadcast: 82 bytes                        *)
(***************************************************************************)

DeleteAllOrderQuoteEventBroadcast ==
    [ pad2               : Sample(2),
      rbcHeaderMeComp    : RbcHeaderMeComp2,
      massActionReportId : Sample(8),
      securityId         : Sample(8),
      marketSegmentId    : Sample(4),
      massActionReason   : Sample(1),
      execInst           : Sample(1),
      pad2v2             : Sample(2) ]

EncodeDeleteAllOrderQuoteEventBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderMeComp2(message.rbcHeaderMeComp)
        \o message.massActionReportId
        \o message.securityId
        \o message.marketSegmentId
        \o message.massActionReason
        \o message.execInst
        \o message.pad2v2

DecodeDeleteAllOrderQuoteEventBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderMeComp == DecodeRbcHeaderMeComp2(pad2.rest) IN IF ~rbcHeaderMeComp.ok THEN Fail ELSE
    LET massActionReportId == ReadBytes(rbcHeaderMeComp.rest, 8) IN IF ~massActionReportId.ok THEN Fail ELSE
    LET securityId == ReadBytes(massActionReportId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(securityId.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET massActionReason == ReadBytes(marketSegmentId.rest, 1) IN IF ~massActionReason.ok THEN Fail ELSE
    LET execInst == ReadBytes(massActionReason.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET pad2v2 == ReadBytes(execInst.rest, 2) IN IF ~pad2v2.ok THEN Fail ELSE
    Ok([ pad2               |-> pad2.value,
         rbcHeaderMeComp    |-> rbcHeaderMeComp.value,
         massActionReportId |-> massActionReportId.value,
         securityId         |-> securityId.value,
         marketSegmentId    |-> marketSegmentId.value,
         massActionReason   |-> massActionReason.value,
         execInst           |-> execInst.value,
         pad2v2             |-> pad2v2.value ], pad2v2.rest)

ZeroDeleteAllOrderQuoteEventBroadcast ==
    [ pad2               |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderMeComp    |-> ZeroRbcHeaderMeComp2,
      massActionReportId |-> [i \in 1 .. 8 |-> 0],
      securityId         |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId    |-> [i \in 1 .. 4 |-> 0],
      massActionReason   |-> [i \in 1 .. 1 |-> 0],
      execInst           |-> [i \in 1 .. 1 |-> 0],
      pad2v2             |-> [i \in 1 .. 2 |-> 0] ]

(* Delete All Order Quote Event Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedDeleteAllOrderQuoteEventBroadcast ==
    { ZeroDeleteAllOrderQuoteEventBroadcast }
        \cup { [ZeroDeleteAllOrderQuoteEventBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroDeleteAllOrderQuoteEventBroadcast EXCEPT !.rbcHeaderMeComp = one] : one \in CheckedRbcHeaderMeComp2 }
        \cup { [ZeroDeleteAllOrderQuoteEventBroadcast EXCEPT !.massActionReportId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteAllOrderQuoteEventBroadcast EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteAllOrderQuoteEventBroadcast EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroDeleteAllOrderQuoteEventBroadcast EXCEPT !.massActionReason = one] : one \in Sample(1) }
        \cup { [ZeroDeleteAllOrderQuoteEventBroadcast EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroDeleteAllOrderQuoteEventBroadcast EXCEPT !.pad2v2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Response Header Me Comp: 72 bytes                                       *)
(***************************************************************************)

ResponseHeaderMeComp ==
    [ requestTime     : Sample(8),
      requestOut      : Sample(8),
      trdRegTsTimeIn  : Sample(8),
      trdRegTsTimeOut : Sample(8),
      responseIn      : Sample(8),
      sendingTime     : Sample(8),
      msgSeqNum       : Sample(4),
      partitionId     : Sample(2),
      applId          : Sample(1),
      applMsgId       : Sample(16),
      lastFragment    : Sample(1) ]

EncodeResponseHeaderMeComp(message) ==
    message.requestTime
        \o message.requestOut
        \o message.trdRegTsTimeIn
        \o message.trdRegTsTimeOut
        \o message.responseIn
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.partitionId
        \o message.applId
        \o message.applMsgId
        \o message.lastFragment

DecodeResponseHeaderMeComp(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET requestOut == ReadBytes(requestTime.rest, 8) IN IF ~requestOut.ok THEN Fail ELSE
    LET trdRegTsTimeIn == ReadBytes(requestOut.rest, 8) IN IF ~trdRegTsTimeIn.ok THEN Fail ELSE
    LET trdRegTsTimeOut == ReadBytes(trdRegTsTimeIn.rest, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET responseIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~responseIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(responseIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET partitionId == ReadBytes(msgSeqNum.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applId == ReadBytes(partitionId.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET applMsgId == ReadBytes(applId.rest, 16) IN IF ~applMsgId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applMsgId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    Ok([ requestTime     |-> requestTime.value,
         requestOut      |-> requestOut.value,
         trdRegTsTimeIn  |-> trdRegTsTimeIn.value,
         trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         responseIn      |-> responseIn.value,
         sendingTime     |-> sendingTime.value,
         msgSeqNum       |-> msgSeqNum.value,
         partitionId     |-> partitionId.value,
         applId          |-> applId.value,
         applMsgId       |-> applMsgId.value,
         lastFragment    |-> lastFragment.value ], lastFragment.rest)

ZeroResponseHeaderMeComp ==
    [ requestTime     |-> [i \in 1 .. 8 |-> 0],
      requestOut      |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeIn  |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      responseIn      |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum       |-> [i \in 1 .. 4 |-> 0],
      partitionId     |-> [i \in 1 .. 2 |-> 0],
      applId          |-> [i \in 1 .. 1 |-> 0],
      applMsgId       |-> [i \in 1 .. 16 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0] ]

(* Response Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderMeComp ==
    { ZeroResponseHeaderMeComp }
        \cup { [ZeroResponseHeaderMeComp EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp EXCEPT !.requestOut = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp EXCEPT !.trdRegTsTimeIn = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp EXCEPT !.responseIn = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderMeComp EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroResponseHeaderMeComp EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroResponseHeaderMeComp EXCEPT !.applMsgId = one] : one \in Sample(16) }
        \cup { [ZeroResponseHeaderMeComp EXCEPT !.lastFragment = one] : one \in Sample(1) }

(***************************************************************************)
(* Not Affected Orders Grp Comp: 16 bytes                                  *)
(***************************************************************************)

NotAffectedOrdersGrpComp2 ==
    [ notAffectedOrderId : Sample(8),
      notAffOrigClOrdId  : Sample(8) ]

EncodeNotAffectedOrdersGrpComp2(message) ==
    message.notAffectedOrderId
        \o message.notAffOrigClOrdId

DecodeNotAffectedOrdersGrpComp2(bytes) ==
    LET notAffectedOrderId == ReadBytes(bytes, 8) IN IF ~notAffectedOrderId.ok THEN Fail ELSE
    LET notAffOrigClOrdId == ReadBytes(notAffectedOrderId.rest, 8) IN IF ~notAffOrigClOrdId.ok THEN Fail ELSE
    Ok([ notAffectedOrderId |-> notAffectedOrderId.value,
         notAffOrigClOrdId  |-> notAffOrigClOrdId.value ], notAffOrigClOrdId.rest)

ZeroNotAffectedOrdersGrpComp2 ==
    [ notAffectedOrderId |-> [i \in 1 .. 8 |-> 0],
      notAffOrigClOrdId  |-> [i \in 1 .. 8 |-> 0] ]

(* Not Affected Orders Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedNotAffectedOrdersGrpComp2 ==
    { ZeroNotAffectedOrdersGrpComp2 }
        \cup { [ZeroNotAffectedOrdersGrpComp2 EXCEPT !.notAffectedOrderId = one] : one \in Sample(8) }
        \cup { [ZeroNotAffectedOrdersGrpComp2 EXCEPT !.notAffOrigClOrdId = one] : one \in Sample(8) }

(* A run of Not Affected Orders Grp Comp, written one after another *)
RECURSIVE EncodeNotAffectedOrdersGrpComp2List(_)
EncodeNotAffectedOrdersGrpComp2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeNotAffectedOrdersGrpComp2(Head(messages)) \o EncodeNotAffectedOrdersGrpComp2List(Tail(messages))

(* As many Not Affected Orders Grp Comp as the field that counts them says *)
RECURSIVE ReadNotAffectedOrdersGrpComp2List(_, _)
ReadNotAffectedOrdersGrpComp2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeNotAffectedOrdersGrpComp2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadNotAffectedOrdersGrpComp2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Not Affected Orders Grp Comp of each kind, for the lists that carry them *)
OneNotAffectedOrdersGrpComp2 == { ZeroNotAffectedOrdersGrpComp2 }

(***************************************************************************)
(* Delete All Order Response                                               *)
(***************************************************************************)

DeleteAllOrderResponse ==
    [ pad2                     : Sample(2),
      responseHeaderMeComp     : ResponseHeaderMeComp,
      massActionReportId       : Sample(8),
      pad6                     : Sample(6),
      notAffectedOrdersGrpComp : SampleLists(OneNotAffectedOrdersGrpComp2) ]

EncodeDeleteAllOrderResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderMeComp(message.responseHeaderMeComp)
        \o message.massActionReportId
        \o EncodeUIntLE(Len(message.notAffectedOrdersGrpComp), 2)
        \o message.pad6
        \o EncodeNotAffectedOrdersGrpComp2List(message.notAffectedOrdersGrpComp)

DecodeDeleteAllOrderResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderMeComp == DecodeResponseHeaderMeComp(pad2.rest) IN IF ~responseHeaderMeComp.ok THEN Fail ELSE
    LET massActionReportId == ReadBytes(responseHeaderMeComp.rest, 8) IN IF ~massActionReportId.ok THEN Fail ELSE
    LET noNotAffectedOrders == ReadUIntLE(massActionReportId.rest, 2) IN IF ~noNotAffectedOrders.ok THEN Fail ELSE
    LET pad6 == ReadBytes(noNotAffectedOrders.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    LET notAffectedOrdersGrpComp == ReadNotAffectedOrdersGrpComp2List(pad6.rest, noNotAffectedOrders.value) IN IF ~notAffectedOrdersGrpComp.ok THEN Fail ELSE
    Ok([ pad2                     |-> pad2.value,
         responseHeaderMeComp     |-> responseHeaderMeComp.value,
         massActionReportId       |-> massActionReportId.value,
         pad6                     |-> pad6.value,
         notAffectedOrdersGrpComp |-> notAffectedOrdersGrpComp.value ], notAffectedOrdersGrpComp.rest)

ZeroDeleteAllOrderResponse ==
    [ pad2                     |-> [i \in 1 .. 2 |-> 0],
      responseHeaderMeComp     |-> ZeroResponseHeaderMeComp,
      massActionReportId       |-> [i \in 1 .. 8 |-> 0],
      pad6                     |-> [i \in 1 .. 6 |-> 0],
      notAffectedOrdersGrpComp |-> << >> ]

(* Delete All Order Response at zero, then each field in turn at the values it is checked at *)
CheckedDeleteAllOrderResponse ==
    { ZeroDeleteAllOrderResponse }
        \cup { [ZeroDeleteAllOrderResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroDeleteAllOrderResponse EXCEPT !.responseHeaderMeComp = one] : one \in CheckedResponseHeaderMeComp }
        \cup { [ZeroDeleteAllOrderResponse EXCEPT !.massActionReportId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteAllOrderResponse EXCEPT !.pad6 = one] : one \in Sample(6) }
        \cup { [ZeroDeleteAllOrderResponse EXCEPT !.notAffectedOrdersGrpComp = one] : one \in SampleLists(OneNotAffectedOrdersGrpComp2) }

(***************************************************************************)
(* Rbc Header Me Comp: 56 bytes                                            *)
(***************************************************************************)

RbcHeaderMeComp3 ==
    [ trdRegTsTimeOut : Sample(8),
      notificationIn  : Sample(8),
      sendingTime     : Sample(8),
      applSubId       : Sample(4),
      partitionId     : Sample(2),
      applMsgId       : Sample(16),
      applId          : Sample(1),
      applResendFlag  : Sample(1),
      lastFragment    : Sample(1),
      pad7            : Sample(7) ]

EncodeRbcHeaderMeComp3(message) ==
    message.trdRegTsTimeOut
        \o message.notificationIn
        \o message.sendingTime
        \o message.applSubId
        \o message.partitionId
        \o message.applMsgId
        \o message.applId
        \o message.applResendFlag
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderMeComp3(bytes) ==
    LET trdRegTsTimeOut == ReadBytes(bytes, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET notificationIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~notificationIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(notificationIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSubId == ReadBytes(sendingTime.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applMsgId == ReadBytes(partitionId.rest, 16) IN IF ~applMsgId.ok THEN Fail ELSE
    LET applId == ReadBytes(applMsgId.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(applId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applResendFlag.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         notificationIn  |-> notificationIn.value,
         sendingTime     |-> sendingTime.value,
         applSubId       |-> applSubId.value,
         partitionId     |-> partitionId.value,
         applMsgId       |-> applMsgId.value,
         applId          |-> applId.value,
         applResendFlag  |-> applResendFlag.value,
         lastFragment    |-> lastFragment.value,
         pad7            |-> pad7.value ], pad7.rest)

ZeroRbcHeaderMeComp3 ==
    [ trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      notificationIn  |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      applSubId       |-> [i \in 1 .. 4 |-> 0],
      partitionId     |-> [i \in 1 .. 2 |-> 0],
      applMsgId       |-> [i \in 1 .. 16 |-> 0],
      applId          |-> [i \in 1 .. 1 |-> 0],
      applResendFlag  |-> [i \in 1 .. 1 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad7            |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderMeComp3 ==
    { ZeroRbcHeaderMeComp3 }
        \cup { [ZeroRbcHeaderMeComp3 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp3 EXCEPT !.notificationIn = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp3 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp3 EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderMeComp3 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderMeComp3 EXCEPT !.applMsgId = one] : one \in Sample(16) }
        \cup { [ZeroRbcHeaderMeComp3 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp3 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp3 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp3 EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Not Affected Securities Grp Comp: 8 bytes                               *)
(***************************************************************************)

NotAffectedSecuritiesGrpComp ==
    [ notAffectedSecurityId : Sample(8) ]

EncodeNotAffectedSecuritiesGrpComp(message) ==
    message.notAffectedSecurityId

DecodeNotAffectedSecuritiesGrpComp(bytes) ==
    LET notAffectedSecurityId == ReadBytes(bytes, 8) IN IF ~notAffectedSecurityId.ok THEN Fail ELSE
    Ok([ notAffectedSecurityId |-> notAffectedSecurityId.value ], notAffectedSecurityId.rest)

ZeroNotAffectedSecuritiesGrpComp ==
    [ notAffectedSecurityId |-> [i \in 1 .. 8 |-> 0] ]

(* Not Affected Securities Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedNotAffectedSecuritiesGrpComp ==
    { ZeroNotAffectedSecuritiesGrpComp }
        \cup { [ZeroNotAffectedSecuritiesGrpComp EXCEPT !.notAffectedSecurityId = one] : one \in Sample(8) }

(* A run of Not Affected Securities Grp Comp, written one after another *)
RECURSIVE EncodeNotAffectedSecuritiesGrpCompList(_)
EncodeNotAffectedSecuritiesGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeNotAffectedSecuritiesGrpComp(Head(messages)) \o EncodeNotAffectedSecuritiesGrpCompList(Tail(messages))

(* As many Not Affected Securities Grp Comp as the field that counts them says *)
RECURSIVE ReadNotAffectedSecuritiesGrpCompList(_, _)
ReadNotAffectedSecuritiesGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeNotAffectedSecuritiesGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadNotAffectedSecuritiesGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Not Affected Securities Grp Comp of each kind, for the lists that carry them *)
OneNotAffectedSecuritiesGrpComp == { ZeroNotAffectedSecuritiesGrpComp }

(***************************************************************************)
(* Delete All Quote Broadcast                                              *)
(***************************************************************************)

DeleteAllQuoteBroadcast ==
    [ pad2                         : Sample(2),
      rbcHeaderMeComp              : RbcHeaderMeComp3,
      massActionReportId           : Sample(8),
      securityId                   : Sample(8),
      marketSegmentId              : Sample(4),
      targetPartyIdSessionId       : Sample(4),
      partyIdEnteringTrader        : Sample(4),
      targetPartyIdExecutingTrader : Sample(4),
      massActionReason             : Sample(1),
      partyIdEnteringFirm          : Sample(1),
      targetPartyIdDeskId          : Sample(3),
      pad1                         : Sample(1),
      notAffectedSecuritiesGrpComp : SampleLists(OneNotAffectedSecuritiesGrpComp) ]

EncodeDeleteAllQuoteBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderMeComp3(message.rbcHeaderMeComp)
        \o message.massActionReportId
        \o message.securityId
        \o message.marketSegmentId
        \o message.targetPartyIdSessionId
        \o message.partyIdEnteringTrader
        \o message.targetPartyIdExecutingTrader
        \o EncodeUIntLE(Len(message.notAffectedSecuritiesGrpComp), 2)
        \o message.massActionReason
        \o message.partyIdEnteringFirm
        \o message.targetPartyIdDeskId
        \o message.pad1
        \o EncodeNotAffectedSecuritiesGrpCompList(message.notAffectedSecuritiesGrpComp)

DecodeDeleteAllQuoteBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderMeComp == DecodeRbcHeaderMeComp3(pad2.rest) IN IF ~rbcHeaderMeComp.ok THEN Fail ELSE
    LET massActionReportId == ReadBytes(rbcHeaderMeComp.rest, 8) IN IF ~massActionReportId.ok THEN Fail ELSE
    LET securityId == ReadBytes(massActionReportId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(securityId.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET targetPartyIdSessionId == ReadBytes(marketSegmentId.rest, 4) IN IF ~targetPartyIdSessionId.ok THEN Fail ELSE
    LET partyIdEnteringTrader == ReadBytes(targetPartyIdSessionId.rest, 4) IN IF ~partyIdEnteringTrader.ok THEN Fail ELSE
    LET targetPartyIdExecutingTrader == ReadBytes(partyIdEnteringTrader.rest, 4) IN IF ~targetPartyIdExecutingTrader.ok THEN Fail ELSE
    LET noNotAffectedSecurities == ReadUIntLE(targetPartyIdExecutingTrader.rest, 2) IN IF ~noNotAffectedSecurities.ok THEN Fail ELSE
    LET massActionReason == ReadBytes(noNotAffectedSecurities.rest, 1) IN IF ~massActionReason.ok THEN Fail ELSE
    LET partyIdEnteringFirm == ReadBytes(massActionReason.rest, 1) IN IF ~partyIdEnteringFirm.ok THEN Fail ELSE
    LET targetPartyIdDeskId == ReadBytes(partyIdEnteringFirm.rest, 3) IN IF ~targetPartyIdDeskId.ok THEN Fail ELSE
    LET pad1 == ReadBytes(targetPartyIdDeskId.rest, 1) IN IF ~pad1.ok THEN Fail ELSE
    LET notAffectedSecuritiesGrpComp == ReadNotAffectedSecuritiesGrpCompList(pad1.rest, noNotAffectedSecurities.value) IN IF ~notAffectedSecuritiesGrpComp.ok THEN Fail ELSE
    Ok([ pad2                         |-> pad2.value,
         rbcHeaderMeComp              |-> rbcHeaderMeComp.value,
         massActionReportId           |-> massActionReportId.value,
         securityId                   |-> securityId.value,
         marketSegmentId              |-> marketSegmentId.value,
         targetPartyIdSessionId       |-> targetPartyIdSessionId.value,
         partyIdEnteringTrader        |-> partyIdEnteringTrader.value,
         targetPartyIdExecutingTrader |-> targetPartyIdExecutingTrader.value,
         massActionReason             |-> massActionReason.value,
         partyIdEnteringFirm          |-> partyIdEnteringFirm.value,
         targetPartyIdDeskId          |-> targetPartyIdDeskId.value,
         pad1                         |-> pad1.value,
         notAffectedSecuritiesGrpComp |-> notAffectedSecuritiesGrpComp.value ], notAffectedSecuritiesGrpComp.rest)

ZeroDeleteAllQuoteBroadcast ==
    [ pad2                         |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderMeComp              |-> ZeroRbcHeaderMeComp3,
      massActionReportId           |-> [i \in 1 .. 8 |-> 0],
      securityId                   |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId              |-> [i \in 1 .. 4 |-> 0],
      targetPartyIdSessionId       |-> [i \in 1 .. 4 |-> 0],
      partyIdEnteringTrader        |-> [i \in 1 .. 4 |-> 0],
      targetPartyIdExecutingTrader |-> [i \in 1 .. 4 |-> 0],
      massActionReason             |-> [i \in 1 .. 1 |-> 0],
      partyIdEnteringFirm          |-> [i \in 1 .. 1 |-> 0],
      targetPartyIdDeskId          |-> [i \in 1 .. 3 |-> 0],
      pad1                         |-> [i \in 1 .. 1 |-> 0],
      notAffectedSecuritiesGrpComp |-> << >> ]

(* Delete All Quote Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedDeleteAllQuoteBroadcast ==
    { ZeroDeleteAllQuoteBroadcast }
        \cup { [ZeroDeleteAllQuoteBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroDeleteAllQuoteBroadcast EXCEPT !.rbcHeaderMeComp = one] : one \in CheckedRbcHeaderMeComp3 }
        \cup { [ZeroDeleteAllQuoteBroadcast EXCEPT !.massActionReportId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteAllQuoteBroadcast EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteAllQuoteBroadcast EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroDeleteAllQuoteBroadcast EXCEPT !.targetPartyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroDeleteAllQuoteBroadcast EXCEPT !.partyIdEnteringTrader = one] : one \in Sample(4) }
        \cup { [ZeroDeleteAllQuoteBroadcast EXCEPT !.targetPartyIdExecutingTrader = one] : one \in Sample(4) }
        \cup { [ZeroDeleteAllQuoteBroadcast EXCEPT !.massActionReason = one] : one \in Sample(1) }
        \cup { [ZeroDeleteAllQuoteBroadcast EXCEPT !.partyIdEnteringFirm = one] : one \in Sample(1) }
        \cup { [ZeroDeleteAllQuoteBroadcast EXCEPT !.targetPartyIdDeskId = one] : one \in Sample(3) }
        \cup { [ZeroDeleteAllQuoteBroadcast EXCEPT !.pad1 = one] : one \in Sample(1) }
        \cup { [ZeroDeleteAllQuoteBroadcast EXCEPT !.notAffectedSecuritiesGrpComp = one] : one \in SampleLists(OneNotAffectedSecuritiesGrpComp) }

(***************************************************************************)
(* Nr Response Header Me Comp: 56 bytes                                    *)
(***************************************************************************)

NrResponseHeaderMeComp5 ==
    [ requestTime     : Sample(8),
      requestOut      : Sample(8),
      trdRegTsTimeIn  : Sample(8),
      trdRegTsTimeOut : Sample(8),
      responseIn      : Sample(8),
      sendingTime     : Sample(8),
      msgSeqNum       : Sample(4),
      lastFragment    : Sample(1),
      pad3            : Sample(3) ]

EncodeNrResponseHeaderMeComp5(message) ==
    message.requestTime
        \o message.requestOut
        \o message.trdRegTsTimeIn
        \o message.trdRegTsTimeOut
        \o message.responseIn
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.lastFragment
        \o message.pad3

DecodeNrResponseHeaderMeComp5(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET requestOut == ReadBytes(requestTime.rest, 8) IN IF ~requestOut.ok THEN Fail ELSE
    LET trdRegTsTimeIn == ReadBytes(requestOut.rest, 8) IN IF ~trdRegTsTimeIn.ok THEN Fail ELSE
    LET trdRegTsTimeOut == ReadBytes(trdRegTsTimeIn.rest, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET responseIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~responseIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(responseIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(msgSeqNum.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ requestTime     |-> requestTime.value,
         requestOut      |-> requestOut.value,
         trdRegTsTimeIn  |-> trdRegTsTimeIn.value,
         trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         responseIn      |-> responseIn.value,
         sendingTime     |-> sendingTime.value,
         msgSeqNum       |-> msgSeqNum.value,
         lastFragment    |-> lastFragment.value,
         pad3            |-> pad3.value ], pad3.rest)

ZeroNrResponseHeaderMeComp5 ==
    [ requestTime     |-> [i \in 1 .. 8 |-> 0],
      requestOut      |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeIn  |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      responseIn      |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum       |-> [i \in 1 .. 4 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad3            |-> [i \in 1 .. 3 |-> 0] ]

(* Nr Response Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedNrResponseHeaderMeComp5 ==
    { ZeroNrResponseHeaderMeComp5 }
        \cup { [ZeroNrResponseHeaderMeComp5 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp5 EXCEPT !.requestOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp5 EXCEPT !.trdRegTsTimeIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp5 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp5 EXCEPT !.responseIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp5 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp5 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroNrResponseHeaderMeComp5 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroNrResponseHeaderMeComp5 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Not Affected Securities Grp Comp: 8 bytes                               *)
(***************************************************************************)

NotAffectedSecuritiesGrpComp2 ==
    [ notAffectedSecurityId : Sample(8) ]

EncodeNotAffectedSecuritiesGrpComp2(message) ==
    message.notAffectedSecurityId

DecodeNotAffectedSecuritiesGrpComp2(bytes) ==
    LET notAffectedSecurityId == ReadBytes(bytes, 8) IN IF ~notAffectedSecurityId.ok THEN Fail ELSE
    Ok([ notAffectedSecurityId |-> notAffectedSecurityId.value ], notAffectedSecurityId.rest)

ZeroNotAffectedSecuritiesGrpComp2 ==
    [ notAffectedSecurityId |-> [i \in 1 .. 8 |-> 0] ]

(* Not Affected Securities Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedNotAffectedSecuritiesGrpComp2 ==
    { ZeroNotAffectedSecuritiesGrpComp2 }
        \cup { [ZeroNotAffectedSecuritiesGrpComp2 EXCEPT !.notAffectedSecurityId = one] : one \in Sample(8) }

(* A run of Not Affected Securities Grp Comp, written one after another *)
RECURSIVE EncodeNotAffectedSecuritiesGrpComp2List(_)
EncodeNotAffectedSecuritiesGrpComp2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeNotAffectedSecuritiesGrpComp2(Head(messages)) \o EncodeNotAffectedSecuritiesGrpComp2List(Tail(messages))

(* As many Not Affected Securities Grp Comp as the field that counts them says *)
RECURSIVE ReadNotAffectedSecuritiesGrpComp2List(_, _)
ReadNotAffectedSecuritiesGrpComp2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeNotAffectedSecuritiesGrpComp2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadNotAffectedSecuritiesGrpComp2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Not Affected Securities Grp Comp of each kind, for the lists that carry them *)
OneNotAffectedSecuritiesGrpComp2 == { ZeroNotAffectedSecuritiesGrpComp2 }

(***************************************************************************)
(* Delete All Quote Response                                               *)
(***************************************************************************)

DeleteAllQuoteResponse ==
    [ pad2                         : Sample(2),
      nrResponseHeaderMeComp       : NrResponseHeaderMeComp5,
      massActionReportId           : Sample(8),
      pad6                         : Sample(6),
      notAffectedSecuritiesGrpComp : SampleLists(OneNotAffectedSecuritiesGrpComp2) ]

EncodeDeleteAllQuoteResponse(message) ==
    message.pad2
        \o EncodeNrResponseHeaderMeComp5(message.nrResponseHeaderMeComp)
        \o message.massActionReportId
        \o EncodeUIntLE(Len(message.notAffectedSecuritiesGrpComp), 2)
        \o message.pad6
        \o EncodeNotAffectedSecuritiesGrpComp2List(message.notAffectedSecuritiesGrpComp)

DecodeDeleteAllQuoteResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET nrResponseHeaderMeComp == DecodeNrResponseHeaderMeComp5(pad2.rest) IN IF ~nrResponseHeaderMeComp.ok THEN Fail ELSE
    LET massActionReportId == ReadBytes(nrResponseHeaderMeComp.rest, 8) IN IF ~massActionReportId.ok THEN Fail ELSE
    LET noNotAffectedSecurities == ReadUIntLE(massActionReportId.rest, 2) IN IF ~noNotAffectedSecurities.ok THEN Fail ELSE
    LET pad6 == ReadBytes(noNotAffectedSecurities.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    LET notAffectedSecuritiesGrpComp == ReadNotAffectedSecuritiesGrpComp2List(pad6.rest, noNotAffectedSecurities.value) IN IF ~notAffectedSecuritiesGrpComp.ok THEN Fail ELSE
    Ok([ pad2                         |-> pad2.value,
         nrResponseHeaderMeComp       |-> nrResponseHeaderMeComp.value,
         massActionReportId           |-> massActionReportId.value,
         pad6                         |-> pad6.value,
         notAffectedSecuritiesGrpComp |-> notAffectedSecuritiesGrpComp.value ], notAffectedSecuritiesGrpComp.rest)

ZeroDeleteAllQuoteResponse ==
    [ pad2                         |-> [i \in 1 .. 2 |-> 0],
      nrResponseHeaderMeComp       |-> ZeroNrResponseHeaderMeComp5,
      massActionReportId           |-> [i \in 1 .. 8 |-> 0],
      pad6                         |-> [i \in 1 .. 6 |-> 0],
      notAffectedSecuritiesGrpComp |-> << >> ]

(* Delete All Quote Response at zero, then each field in turn at the values it is checked at *)
CheckedDeleteAllQuoteResponse ==
    { ZeroDeleteAllQuoteResponse }
        \cup { [ZeroDeleteAllQuoteResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroDeleteAllQuoteResponse EXCEPT !.nrResponseHeaderMeComp = one] : one \in CheckedNrResponseHeaderMeComp5 }
        \cup { [ZeroDeleteAllQuoteResponse EXCEPT !.massActionReportId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteAllQuoteResponse EXCEPT !.pad6 = one] : one \in Sample(6) }
        \cup { [ZeroDeleteAllQuoteResponse EXCEPT !.notAffectedSecuritiesGrpComp = one] : one \in SampleLists(OneNotAffectedSecuritiesGrpComp2) }

(***************************************************************************)
(* Rbc Header Me Comp: 56 bytes                                            *)
(***************************************************************************)

RbcHeaderMeComp4 ==
    [ trdRegTsTimeOut : Sample(8),
      notificationIn  : Sample(8),
      sendingTime     : Sample(8),
      applSubId       : Sample(4),
      partitionId     : Sample(2),
      applMsgId       : Sample(16),
      applId          : Sample(1),
      applResendFlag  : Sample(1),
      lastFragment    : Sample(1),
      pad7            : Sample(7) ]

EncodeRbcHeaderMeComp4(message) ==
    message.trdRegTsTimeOut
        \o message.notificationIn
        \o message.sendingTime
        \o message.applSubId
        \o message.partitionId
        \o message.applMsgId
        \o message.applId
        \o message.applResendFlag
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderMeComp4(bytes) ==
    LET trdRegTsTimeOut == ReadBytes(bytes, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET notificationIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~notificationIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(notificationIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSubId == ReadBytes(sendingTime.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applMsgId == ReadBytes(partitionId.rest, 16) IN IF ~applMsgId.ok THEN Fail ELSE
    LET applId == ReadBytes(applMsgId.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(applId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applResendFlag.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         notificationIn  |-> notificationIn.value,
         sendingTime     |-> sendingTime.value,
         applSubId       |-> applSubId.value,
         partitionId     |-> partitionId.value,
         applMsgId       |-> applMsgId.value,
         applId          |-> applId.value,
         applResendFlag  |-> applResendFlag.value,
         lastFragment    |-> lastFragment.value,
         pad7            |-> pad7.value ], pad7.rest)

ZeroRbcHeaderMeComp4 ==
    [ trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      notificationIn  |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      applSubId       |-> [i \in 1 .. 4 |-> 0],
      partitionId     |-> [i \in 1 .. 2 |-> 0],
      applMsgId       |-> [i \in 1 .. 16 |-> 0],
      applId          |-> [i \in 1 .. 1 |-> 0],
      applResendFlag  |-> [i \in 1 .. 1 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad7            |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderMeComp4 ==
    { ZeroRbcHeaderMeComp4 }
        \cup { [ZeroRbcHeaderMeComp4 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp4 EXCEPT !.notificationIn = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp4 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp4 EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderMeComp4 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderMeComp4 EXCEPT !.applMsgId = one] : one \in Sample(16) }
        \cup { [ZeroRbcHeaderMeComp4 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp4 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp4 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp4 EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Delete Order Broadcast: 122 bytes                                       *)
(***************************************************************************)

DeleteOrderBroadcast ==
    [ pad2                  : Sample(2),
      rbcHeaderMeComp       : RbcHeaderMeComp4,
      orderId               : Sample(8),
      clOrdId               : Sample(8),
      origClOrdId           : Sample(8),
      securityId            : Sample(8),
      execId                : Sample(8),
      cumQty                : Sample(4),
      cxlQty                : Sample(4),
      marketSegmentId       : Sample(4),
      partyIdEnteringTrader : Sample(4),
      execRestatementReason : Sample(2),
      partyIdEnteringFirm   : Sample(1),
      ordStatus             : Sample(1),
      execType              : Sample(1),
      productComplex        : Sample(1),
      side                  : Sample(1),
      pad1                  : Sample(1) ]

EncodeDeleteOrderBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderMeComp4(message.rbcHeaderMeComp)
        \o message.orderId
        \o message.clOrdId
        \o message.origClOrdId
        \o message.securityId
        \o message.execId
        \o message.cumQty
        \o message.cxlQty
        \o message.marketSegmentId
        \o message.partyIdEnteringTrader
        \o message.execRestatementReason
        \o message.partyIdEnteringFirm
        \o message.ordStatus
        \o message.execType
        \o message.productComplex
        \o message.side
        \o message.pad1

DecodeDeleteOrderBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderMeComp == DecodeRbcHeaderMeComp4(pad2.rest) IN IF ~rbcHeaderMeComp.ok THEN Fail ELSE
    LET orderId == ReadBytes(rbcHeaderMeComp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(orderId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET securityId == ReadBytes(origClOrdId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET execId == ReadBytes(securityId.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET cumQty == ReadBytes(execId.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET cxlQty == ReadBytes(cumQty.rest, 4) IN IF ~cxlQty.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(cxlQty.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET partyIdEnteringTrader == ReadBytes(marketSegmentId.rest, 4) IN IF ~partyIdEnteringTrader.ok THEN Fail ELSE
    LET execRestatementReason == ReadBytes(partyIdEnteringTrader.rest, 2) IN IF ~execRestatementReason.ok THEN Fail ELSE
    LET partyIdEnteringFirm == ReadBytes(execRestatementReason.rest, 1) IN IF ~partyIdEnteringFirm.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(partyIdEnteringFirm.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET execType == ReadBytes(ordStatus.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET productComplex == ReadBytes(execType.rest, 1) IN IF ~productComplex.ok THEN Fail ELSE
    LET side == ReadBytes(productComplex.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET pad1 == ReadBytes(side.rest, 1) IN IF ~pad1.ok THEN Fail ELSE
    Ok([ pad2                  |-> pad2.value,
         rbcHeaderMeComp       |-> rbcHeaderMeComp.value,
         orderId               |-> orderId.value,
         clOrdId               |-> clOrdId.value,
         origClOrdId           |-> origClOrdId.value,
         securityId            |-> securityId.value,
         execId                |-> execId.value,
         cumQty                |-> cumQty.value,
         cxlQty                |-> cxlQty.value,
         marketSegmentId       |-> marketSegmentId.value,
         partyIdEnteringTrader |-> partyIdEnteringTrader.value,
         execRestatementReason |-> execRestatementReason.value,
         partyIdEnteringFirm   |-> partyIdEnteringFirm.value,
         ordStatus             |-> ordStatus.value,
         execType              |-> execType.value,
         productComplex        |-> productComplex.value,
         side                  |-> side.value,
         pad1                  |-> pad1.value ], pad1.rest)

ZeroDeleteOrderBroadcast ==
    [ pad2                  |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderMeComp       |-> ZeroRbcHeaderMeComp4,
      orderId               |-> [i \in 1 .. 8 |-> 0],
      clOrdId               |-> [i \in 1 .. 8 |-> 0],
      origClOrdId           |-> [i \in 1 .. 8 |-> 0],
      securityId            |-> [i \in 1 .. 8 |-> 0],
      execId                |-> [i \in 1 .. 8 |-> 0],
      cumQty                |-> [i \in 1 .. 4 |-> 0],
      cxlQty                |-> [i \in 1 .. 4 |-> 0],
      marketSegmentId       |-> [i \in 1 .. 4 |-> 0],
      partyIdEnteringTrader |-> [i \in 1 .. 4 |-> 0],
      execRestatementReason |-> [i \in 1 .. 2 |-> 0],
      partyIdEnteringFirm   |-> [i \in 1 .. 1 |-> 0],
      ordStatus             |-> [i \in 1 .. 1 |-> 0],
      execType              |-> [i \in 1 .. 1 |-> 0],
      productComplex        |-> [i \in 1 .. 1 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      pad1                  |-> [i \in 1 .. 1 |-> 0] ]

(* Delete Order Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedDeleteOrderBroadcast ==
    { ZeroDeleteOrderBroadcast }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.rbcHeaderMeComp = one] : one \in CheckedRbcHeaderMeComp4 }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.cxlQty = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.partyIdEnteringTrader = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.execRestatementReason = one] : one \in Sample(2) }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.partyIdEnteringFirm = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.productComplex = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.pad1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Nr Response Header Me Comp: 56 bytes                                    *)
(***************************************************************************)

NrResponseHeaderMeComp6 ==
    [ requestTime     : Sample(8),
      requestOut      : Sample(8),
      trdRegTsTimeIn  : Sample(8),
      trdRegTsTimeOut : Sample(8),
      responseIn      : Sample(8),
      sendingTime     : Sample(8),
      msgSeqNum       : Sample(4),
      lastFragment    : Sample(1),
      pad3            : Sample(3) ]

EncodeNrResponseHeaderMeComp6(message) ==
    message.requestTime
        \o message.requestOut
        \o message.trdRegTsTimeIn
        \o message.trdRegTsTimeOut
        \o message.responseIn
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.lastFragment
        \o message.pad3

DecodeNrResponseHeaderMeComp6(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET requestOut == ReadBytes(requestTime.rest, 8) IN IF ~requestOut.ok THEN Fail ELSE
    LET trdRegTsTimeIn == ReadBytes(requestOut.rest, 8) IN IF ~trdRegTsTimeIn.ok THEN Fail ELSE
    LET trdRegTsTimeOut == ReadBytes(trdRegTsTimeIn.rest, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET responseIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~responseIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(responseIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(msgSeqNum.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ requestTime     |-> requestTime.value,
         requestOut      |-> requestOut.value,
         trdRegTsTimeIn  |-> trdRegTsTimeIn.value,
         trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         responseIn      |-> responseIn.value,
         sendingTime     |-> sendingTime.value,
         msgSeqNum       |-> msgSeqNum.value,
         lastFragment    |-> lastFragment.value,
         pad3            |-> pad3.value ], pad3.rest)

ZeroNrResponseHeaderMeComp6 ==
    [ requestTime     |-> [i \in 1 .. 8 |-> 0],
      requestOut      |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeIn  |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      responseIn      |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum       |-> [i \in 1 .. 4 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad3            |-> [i \in 1 .. 3 |-> 0] ]

(* Nr Response Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedNrResponseHeaderMeComp6 ==
    { ZeroNrResponseHeaderMeComp6 }
        \cup { [ZeroNrResponseHeaderMeComp6 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp6 EXCEPT !.requestOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp6 EXCEPT !.trdRegTsTimeIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp6 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp6 EXCEPT !.responseIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp6 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp6 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroNrResponseHeaderMeComp6 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroNrResponseHeaderMeComp6 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Delete Order Nr Response: 114 bytes                                     *)
(***************************************************************************)

DeleteOrderNrResponse ==
    [ pad2                   : Sample(2),
      nrResponseHeaderMeComp : NrResponseHeaderMeComp6,
      orderId                : Sample(8),
      clOrdId                : Sample(8),
      origClOrdId            : Sample(8),
      securityId             : Sample(8),
      execId                 : Sample(8),
      cumQty                 : Sample(4),
      cxlQty                 : Sample(4),
      ordStatus              : Sample(1),
      execType               : Sample(1),
      execRestatementReason  : Sample(2),
      productComplex         : Sample(1),
      pad3                   : Sample(3) ]

EncodeDeleteOrderNrResponse(message) ==
    message.pad2
        \o EncodeNrResponseHeaderMeComp6(message.nrResponseHeaderMeComp)
        \o message.orderId
        \o message.clOrdId
        \o message.origClOrdId
        \o message.securityId
        \o message.execId
        \o message.cumQty
        \o message.cxlQty
        \o message.ordStatus
        \o message.execType
        \o message.execRestatementReason
        \o message.productComplex
        \o message.pad3

DecodeDeleteOrderNrResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET nrResponseHeaderMeComp == DecodeNrResponseHeaderMeComp6(pad2.rest) IN IF ~nrResponseHeaderMeComp.ok THEN Fail ELSE
    LET orderId == ReadBytes(nrResponseHeaderMeComp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(orderId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET securityId == ReadBytes(origClOrdId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET execId == ReadBytes(securityId.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET cumQty == ReadBytes(execId.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET cxlQty == ReadBytes(cumQty.rest, 4) IN IF ~cxlQty.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(cxlQty.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET execType == ReadBytes(ordStatus.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET execRestatementReason == ReadBytes(execType.rest, 2) IN IF ~execRestatementReason.ok THEN Fail ELSE
    LET productComplex == ReadBytes(execRestatementReason.rest, 1) IN IF ~productComplex.ok THEN Fail ELSE
    LET pad3 == ReadBytes(productComplex.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ pad2                   |-> pad2.value,
         nrResponseHeaderMeComp |-> nrResponseHeaderMeComp.value,
         orderId                |-> orderId.value,
         clOrdId                |-> clOrdId.value,
         origClOrdId            |-> origClOrdId.value,
         securityId             |-> securityId.value,
         execId                 |-> execId.value,
         cumQty                 |-> cumQty.value,
         cxlQty                 |-> cxlQty.value,
         ordStatus              |-> ordStatus.value,
         execType               |-> execType.value,
         execRestatementReason  |-> execRestatementReason.value,
         productComplex         |-> productComplex.value,
         pad3                   |-> pad3.value ], pad3.rest)

ZeroDeleteOrderNrResponse ==
    [ pad2                   |-> [i \in 1 .. 2 |-> 0],
      nrResponseHeaderMeComp |-> ZeroNrResponseHeaderMeComp6,
      orderId                |-> [i \in 1 .. 8 |-> 0],
      clOrdId                |-> [i \in 1 .. 8 |-> 0],
      origClOrdId            |-> [i \in 1 .. 8 |-> 0],
      securityId             |-> [i \in 1 .. 8 |-> 0],
      execId                 |-> [i \in 1 .. 8 |-> 0],
      cumQty                 |-> [i \in 1 .. 4 |-> 0],
      cxlQty                 |-> [i \in 1 .. 4 |-> 0],
      ordStatus              |-> [i \in 1 .. 1 |-> 0],
      execType               |-> [i \in 1 .. 1 |-> 0],
      execRestatementReason  |-> [i \in 1 .. 2 |-> 0],
      productComplex         |-> [i \in 1 .. 1 |-> 0],
      pad3                   |-> [i \in 1 .. 3 |-> 0] ]

(* Delete Order Nr Response at zero, then each field in turn at the values it is checked at *)
CheckedDeleteOrderNrResponse ==
    { ZeroDeleteOrderNrResponse }
        \cup { [ZeroDeleteOrderNrResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroDeleteOrderNrResponse EXCEPT !.nrResponseHeaderMeComp = one] : one \in CheckedNrResponseHeaderMeComp6 }
        \cup { [ZeroDeleteOrderNrResponse EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderNrResponse EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderNrResponse EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderNrResponse EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderNrResponse EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderNrResponse EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderNrResponse EXCEPT !.cxlQty = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderNrResponse EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderNrResponse EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderNrResponse EXCEPT !.execRestatementReason = one] : one \in Sample(2) }
        \cup { [ZeroDeleteOrderNrResponse EXCEPT !.productComplex = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderNrResponse EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Response Header Me Comp: 72 bytes                                       *)
(***************************************************************************)

ResponseHeaderMeComp2 ==
    [ requestTime     : Sample(8),
      requestOut      : Sample(8),
      trdRegTsTimeIn  : Sample(8),
      trdRegTsTimeOut : Sample(8),
      responseIn      : Sample(8),
      sendingTime     : Sample(8),
      msgSeqNum       : Sample(4),
      partitionId     : Sample(2),
      applId          : Sample(1),
      applMsgId       : Sample(16),
      lastFragment    : Sample(1) ]

EncodeResponseHeaderMeComp2(message) ==
    message.requestTime
        \o message.requestOut
        \o message.trdRegTsTimeIn
        \o message.trdRegTsTimeOut
        \o message.responseIn
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.partitionId
        \o message.applId
        \o message.applMsgId
        \o message.lastFragment

DecodeResponseHeaderMeComp2(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET requestOut == ReadBytes(requestTime.rest, 8) IN IF ~requestOut.ok THEN Fail ELSE
    LET trdRegTsTimeIn == ReadBytes(requestOut.rest, 8) IN IF ~trdRegTsTimeIn.ok THEN Fail ELSE
    LET trdRegTsTimeOut == ReadBytes(trdRegTsTimeIn.rest, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET responseIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~responseIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(responseIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET partitionId == ReadBytes(msgSeqNum.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applId == ReadBytes(partitionId.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET applMsgId == ReadBytes(applId.rest, 16) IN IF ~applMsgId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applMsgId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    Ok([ requestTime     |-> requestTime.value,
         requestOut      |-> requestOut.value,
         trdRegTsTimeIn  |-> trdRegTsTimeIn.value,
         trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         responseIn      |-> responseIn.value,
         sendingTime     |-> sendingTime.value,
         msgSeqNum       |-> msgSeqNum.value,
         partitionId     |-> partitionId.value,
         applId          |-> applId.value,
         applMsgId       |-> applMsgId.value,
         lastFragment    |-> lastFragment.value ], lastFragment.rest)

ZeroResponseHeaderMeComp2 ==
    [ requestTime     |-> [i \in 1 .. 8 |-> 0],
      requestOut      |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeIn  |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      responseIn      |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum       |-> [i \in 1 .. 4 |-> 0],
      partitionId     |-> [i \in 1 .. 2 |-> 0],
      applId          |-> [i \in 1 .. 1 |-> 0],
      applMsgId       |-> [i \in 1 .. 16 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0] ]

(* Response Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderMeComp2 ==
    { ZeroResponseHeaderMeComp2 }
        \cup { [ZeroResponseHeaderMeComp2 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp2 EXCEPT !.requestOut = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp2 EXCEPT !.trdRegTsTimeIn = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp2 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp2 EXCEPT !.responseIn = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp2 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp2 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderMeComp2 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroResponseHeaderMeComp2 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroResponseHeaderMeComp2 EXCEPT !.applMsgId = one] : one \in Sample(16) }
        \cup { [ZeroResponseHeaderMeComp2 EXCEPT !.lastFragment = one] : one \in Sample(1) }

(***************************************************************************)
(* Delete Order Response: 130 bytes                                        *)
(***************************************************************************)

DeleteOrderResponse ==
    [ pad2                  : Sample(2),
      responseHeaderMeComp  : ResponseHeaderMeComp2,
      orderId               : Sample(8),
      clOrdId               : Sample(8),
      origClOrdId           : Sample(8),
      securityId            : Sample(8),
      execId                : Sample(8),
      cumQty                : Sample(4),
      cxlQty                : Sample(4),
      ordStatus             : Sample(1),
      execType              : Sample(1),
      execRestatementReason : Sample(2),
      productComplex        : Sample(1),
      pad3                  : Sample(3) ]

EncodeDeleteOrderResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderMeComp2(message.responseHeaderMeComp)
        \o message.orderId
        \o message.clOrdId
        \o message.origClOrdId
        \o message.securityId
        \o message.execId
        \o message.cumQty
        \o message.cxlQty
        \o message.ordStatus
        \o message.execType
        \o message.execRestatementReason
        \o message.productComplex
        \o message.pad3

DecodeDeleteOrderResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderMeComp == DecodeResponseHeaderMeComp2(pad2.rest) IN IF ~responseHeaderMeComp.ok THEN Fail ELSE
    LET orderId == ReadBytes(responseHeaderMeComp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(orderId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET securityId == ReadBytes(origClOrdId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET execId == ReadBytes(securityId.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET cumQty == ReadBytes(execId.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET cxlQty == ReadBytes(cumQty.rest, 4) IN IF ~cxlQty.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(cxlQty.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET execType == ReadBytes(ordStatus.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET execRestatementReason == ReadBytes(execType.rest, 2) IN IF ~execRestatementReason.ok THEN Fail ELSE
    LET productComplex == ReadBytes(execRestatementReason.rest, 1) IN IF ~productComplex.ok THEN Fail ELSE
    LET pad3 == ReadBytes(productComplex.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ pad2                  |-> pad2.value,
         responseHeaderMeComp  |-> responseHeaderMeComp.value,
         orderId               |-> orderId.value,
         clOrdId               |-> clOrdId.value,
         origClOrdId           |-> origClOrdId.value,
         securityId            |-> securityId.value,
         execId                |-> execId.value,
         cumQty                |-> cumQty.value,
         cxlQty                |-> cxlQty.value,
         ordStatus             |-> ordStatus.value,
         execType              |-> execType.value,
         execRestatementReason |-> execRestatementReason.value,
         productComplex        |-> productComplex.value,
         pad3                  |-> pad3.value ], pad3.rest)

ZeroDeleteOrderResponse ==
    [ pad2                  |-> [i \in 1 .. 2 |-> 0],
      responseHeaderMeComp  |-> ZeroResponseHeaderMeComp2,
      orderId               |-> [i \in 1 .. 8 |-> 0],
      clOrdId               |-> [i \in 1 .. 8 |-> 0],
      origClOrdId           |-> [i \in 1 .. 8 |-> 0],
      securityId            |-> [i \in 1 .. 8 |-> 0],
      execId                |-> [i \in 1 .. 8 |-> 0],
      cumQty                |-> [i \in 1 .. 4 |-> 0],
      cxlQty                |-> [i \in 1 .. 4 |-> 0],
      ordStatus             |-> [i \in 1 .. 1 |-> 0],
      execType              |-> [i \in 1 .. 1 |-> 0],
      execRestatementReason |-> [i \in 1 .. 2 |-> 0],
      productComplex        |-> [i \in 1 .. 1 |-> 0],
      pad3                  |-> [i \in 1 .. 3 |-> 0] ]

(* Delete Order Response at zero, then each field in turn at the values it is checked at *)
CheckedDeleteOrderResponse ==
    { ZeroDeleteOrderResponse }
        \cup { [ZeroDeleteOrderResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroDeleteOrderResponse EXCEPT !.responseHeaderMeComp = one] : one \in CheckedResponseHeaderMeComp2 }
        \cup { [ZeroDeleteOrderResponse EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderResponse EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderResponse EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderResponse EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderResponse EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderResponse EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderResponse EXCEPT !.cxlQty = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderResponse EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderResponse EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderResponse EXCEPT !.execRestatementReason = one] : one \in Sample(2) }
        \cup { [ZeroDeleteOrderResponse EXCEPT !.productComplex = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderResponse EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Notif Header Comp: 8 bytes                                              *)
(***************************************************************************)

NotifHeaderComp2 ==
    [ sendingTime : Sample(8) ]

EncodeNotifHeaderComp2(message) ==
    message.sendingTime

DecodeNotifHeaderComp2(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ sendingTime |-> sendingTime.value ], sendingTime.rest)

ZeroNotifHeaderComp2 ==
    [ sendingTime |-> [i \in 1 .. 8 |-> 0] ]

(* Notif Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedNotifHeaderComp2 ==
    { ZeroNotifHeaderComp2 }
        \cup { [ZeroNotifHeaderComp2 EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Forced Logout Notification                                              *)
(***************************************************************************)

ForcedLogoutNotification ==
    [ pad2             : Sample(2),
      notifHeaderComp  : NotifHeaderComp2,
      pad6             : Sample(6),
      varText          : SampleBytes,
      alignmentPadding : SampleBytes ]

EncodeForcedLogoutNotification(message) ==
    message.pad2
        \o EncodeNotifHeaderComp2(message.notifHeaderComp)
        \o EncodeUIntLE(Len(message.varText), 2)
        \o message.pad6
        \o message.varText
        \o message.alignmentPadding

DecodeForcedLogoutNotification(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET notifHeaderComp == DecodeNotifHeaderComp2(pad2.rest) IN IF ~notifHeaderComp.ok THEN Fail ELSE
    LET varTextLen == ReadUIntLE(notifHeaderComp.rest, 2) IN IF ~varTextLen.ok THEN Fail ELSE
    LET pad6 == ReadBytes(varTextLen.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    LET varText == ReadBytes(pad6.rest, varTextLen.value) IN IF ~varText.ok THEN Fail ELSE
    LET alignmentPadding == Ok(varText.rest, << >>) IN IF ~alignmentPadding.ok THEN Fail ELSE
    Ok([ pad2             |-> pad2.value,
         notifHeaderComp  |-> notifHeaderComp.value,
         pad6             |-> pad6.value,
         varText          |-> varText.value,
         alignmentPadding |-> alignmentPadding.value ], alignmentPadding.rest)

ZeroForcedLogoutNotification ==
    [ pad2             |-> [i \in 1 .. 2 |-> 0],
      notifHeaderComp  |-> ZeroNotifHeaderComp2,
      pad6             |-> [i \in 1 .. 6 |-> 0],
      varText          |-> << >>,
      alignmentPadding |-> << >> ]

(* Forced Logout Notification at zero, then each field in turn at the values it is checked at *)
CheckedForcedLogoutNotification ==
    { ZeroForcedLogoutNotification }
        \cup { [ZeroForcedLogoutNotification EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroForcedLogoutNotification EXCEPT !.notifHeaderComp = one] : one \in CheckedNotifHeaderComp2 }
        \cup { [ZeroForcedLogoutNotification EXCEPT !.pad6 = one] : one \in Sample(6) }
        \cup { [ZeroForcedLogoutNotification EXCEPT !.varText = one] : one \in SampleBytes }
        \cup { [ZeroForcedLogoutNotification EXCEPT !.alignmentPadding = one] : one \in SampleBytes }

(***************************************************************************)
(* Notif Header Comp: 8 bytes                                              *)
(***************************************************************************)

NotifHeaderComp3 ==
    [ sendingTime : Sample(8) ]

EncodeNotifHeaderComp3(message) ==
    message.sendingTime

DecodeNotifHeaderComp3(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ sendingTime |-> sendingTime.value ], sendingTime.rest)

ZeroNotifHeaderComp3 ==
    [ sendingTime |-> [i \in 1 .. 8 |-> 0] ]

(* Notif Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedNotifHeaderComp3 ==
    { ZeroNotifHeaderComp3 }
        \cup { [ZeroNotifHeaderComp3 EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Forced User Logout Notification                                         *)
(***************************************************************************)

ForcedUserLogoutNotification ==
    [ pad2             : Sample(2),
      notifHeaderComp  : NotifHeaderComp3,
      userStatus       : Sample(1),
      pad3             : Sample(3),
      username         : Sample(4),
      pad6             : Sample(6),
      varText          : SampleBytes,
      alignmentPadding : SampleBytes ]

EncodeForcedUserLogoutNotification(message) ==
    message.pad2
        \o EncodeNotifHeaderComp3(message.notifHeaderComp)
        \o message.userStatus
        \o message.pad3
        \o message.username
        \o EncodeUIntLE(Len(message.varText), 2)
        \o message.pad6
        \o message.varText
        \o message.alignmentPadding

DecodeForcedUserLogoutNotification(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET notifHeaderComp == DecodeNotifHeaderComp3(pad2.rest) IN IF ~notifHeaderComp.ok THEN Fail ELSE
    LET userStatus == ReadBytes(notifHeaderComp.rest, 1) IN IF ~userStatus.ok THEN Fail ELSE
    LET pad3 == ReadBytes(userStatus.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    LET username == ReadBytes(pad3.rest, 4) IN IF ~username.ok THEN Fail ELSE
    LET varTextLen == ReadUIntLE(username.rest, 2) IN IF ~varTextLen.ok THEN Fail ELSE
    LET pad6 == ReadBytes(varTextLen.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    LET varText == ReadBytes(pad6.rest, varTextLen.value) IN IF ~varText.ok THEN Fail ELSE
    LET alignmentPadding == Ok(varText.rest, << >>) IN IF ~alignmentPadding.ok THEN Fail ELSE
    Ok([ pad2             |-> pad2.value,
         notifHeaderComp  |-> notifHeaderComp.value,
         userStatus       |-> userStatus.value,
         pad3             |-> pad3.value,
         username         |-> username.value,
         pad6             |-> pad6.value,
         varText          |-> varText.value,
         alignmentPadding |-> alignmentPadding.value ], alignmentPadding.rest)

ZeroForcedUserLogoutNotification ==
    [ pad2             |-> [i \in 1 .. 2 |-> 0],
      notifHeaderComp  |-> ZeroNotifHeaderComp3,
      userStatus       |-> [i \in 1 .. 1 |-> 0],
      pad3             |-> [i \in 1 .. 3 |-> 0],
      username         |-> [i \in 1 .. 4 |-> 0],
      pad6             |-> [i \in 1 .. 6 |-> 0],
      varText          |-> << >>,
      alignmentPadding |-> << >> ]

(* Forced User Logout Notification at zero, then each field in turn at the values it is checked at *)
CheckedForcedUserLogoutNotification ==
    { ZeroForcedUserLogoutNotification }
        \cup { [ZeroForcedUserLogoutNotification EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroForcedUserLogoutNotification EXCEPT !.notifHeaderComp = one] : one \in CheckedNotifHeaderComp3 }
        \cup { [ZeroForcedUserLogoutNotification EXCEPT !.userStatus = one] : one \in Sample(1) }
        \cup { [ZeroForcedUserLogoutNotification EXCEPT !.pad3 = one] : one \in Sample(3) }
        \cup { [ZeroForcedUserLogoutNotification EXCEPT !.username = one] : one \in Sample(4) }
        \cup { [ZeroForcedUserLogoutNotification EXCEPT !.pad6 = one] : one \in Sample(6) }
        \cup { [ZeroForcedUserLogoutNotification EXCEPT !.varText = one] : one \in SampleBytes }
        \cup { [ZeroForcedUserLogoutNotification EXCEPT !.alignmentPadding = one] : one \in SampleBytes }

(***************************************************************************)
(* Response Header Comp: 24 bytes                                          *)
(***************************************************************************)

ResponseHeaderComp ==
    [ requestTime : Sample(8),
      sendingTime : Sample(8),
      msgSeqNum   : Sample(4),
      pad4        : Sample(4) ]

EncodeResponseHeaderComp(message) ==
    message.requestTime
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.pad4

DecodeResponseHeaderComp(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(requestTime.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET pad4 == ReadBytes(msgSeqNum.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ requestTime |-> requestTime.value,
         sendingTime |-> sendingTime.value,
         msgSeqNum   |-> msgSeqNum.value,
         pad4        |-> pad4.value ], pad4.rest)

ZeroResponseHeaderComp ==
    [ requestTime |-> [i \in 1 .. 8 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      pad4        |-> [i \in 1 .. 4 |-> 0] ]

(* Response Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderComp ==
    { ZeroResponseHeaderComp }
        \cup { [ZeroResponseHeaderComp EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderComp EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Gateway Response: 50 bytes                                              *)
(***************************************************************************)

GatewayResponse ==
    [ pad2                  : Sample(2),
      responseHeaderComp    : ResponseHeaderComp,
      gatewayId             : Sample(4),
      gatewaySubId          : Sample(4),
      secondaryGatewayId    : Sample(4),
      secondaryGatewaySubId : Sample(4),
      sessionMode           : Sample(1),
      tradSesMode           : Sample(1),
      pad6                  : Sample(6) ]

EncodeGatewayResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderComp(message.responseHeaderComp)
        \o message.gatewayId
        \o message.gatewaySubId
        \o message.secondaryGatewayId
        \o message.secondaryGatewaySubId
        \o message.sessionMode
        \o message.tradSesMode
        \o message.pad6

DecodeGatewayResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderComp == DecodeResponseHeaderComp(pad2.rest) IN IF ~responseHeaderComp.ok THEN Fail ELSE
    LET gatewayId == ReadBytes(responseHeaderComp.rest, 4) IN IF ~gatewayId.ok THEN Fail ELSE
    LET gatewaySubId == ReadBytes(gatewayId.rest, 4) IN IF ~gatewaySubId.ok THEN Fail ELSE
    LET secondaryGatewayId == ReadBytes(gatewaySubId.rest, 4) IN IF ~secondaryGatewayId.ok THEN Fail ELSE
    LET secondaryGatewaySubId == ReadBytes(secondaryGatewayId.rest, 4) IN IF ~secondaryGatewaySubId.ok THEN Fail ELSE
    LET sessionMode == ReadBytes(secondaryGatewaySubId.rest, 1) IN IF ~sessionMode.ok THEN Fail ELSE
    LET tradSesMode == ReadBytes(sessionMode.rest, 1) IN IF ~tradSesMode.ok THEN Fail ELSE
    LET pad6 == ReadBytes(tradSesMode.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ pad2                  |-> pad2.value,
         responseHeaderComp    |-> responseHeaderComp.value,
         gatewayId             |-> gatewayId.value,
         gatewaySubId          |-> gatewaySubId.value,
         secondaryGatewayId    |-> secondaryGatewayId.value,
         secondaryGatewaySubId |-> secondaryGatewaySubId.value,
         sessionMode           |-> sessionMode.value,
         tradSesMode           |-> tradSesMode.value,
         pad6                  |-> pad6.value ], pad6.rest)

ZeroGatewayResponse ==
    [ pad2                  |-> [i \in 1 .. 2 |-> 0],
      responseHeaderComp    |-> ZeroResponseHeaderComp,
      gatewayId             |-> [i \in 1 .. 4 |-> 0],
      gatewaySubId          |-> [i \in 1 .. 4 |-> 0],
      secondaryGatewayId    |-> [i \in 1 .. 4 |-> 0],
      secondaryGatewaySubId |-> [i \in 1 .. 4 |-> 0],
      sessionMode           |-> [i \in 1 .. 1 |-> 0],
      tradSesMode           |-> [i \in 1 .. 1 |-> 0],
      pad6                  |-> [i \in 1 .. 6 |-> 0] ]

(* Gateway Response at zero, then each field in turn at the values it is checked at *)
CheckedGatewayResponse ==
    { ZeroGatewayResponse }
        \cup { [ZeroGatewayResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroGatewayResponse EXCEPT !.responseHeaderComp = one] : one \in CheckedResponseHeaderComp }
        \cup { [ZeroGatewayResponse EXCEPT !.gatewayId = one] : one \in Sample(4) }
        \cup { [ZeroGatewayResponse EXCEPT !.gatewaySubId = one] : one \in Sample(4) }
        \cup { [ZeroGatewayResponse EXCEPT !.secondaryGatewayId = one] : one \in Sample(4) }
        \cup { [ZeroGatewayResponse EXCEPT !.secondaryGatewaySubId = one] : one \in Sample(4) }
        \cup { [ZeroGatewayResponse EXCEPT !.sessionMode = one] : one \in Sample(1) }
        \cup { [ZeroGatewayResponse EXCEPT !.tradSesMode = one] : one \in Sample(1) }
        \cup { [ZeroGatewayResponse EXCEPT !.pad6 = one] : one \in Sample(6) }

(***************************************************************************)
(* Notif Header Comp: 8 bytes                                              *)
(***************************************************************************)

NotifHeaderComp4 ==
    [ sendingTime : Sample(8) ]

EncodeNotifHeaderComp4(message) ==
    message.sendingTime

DecodeNotifHeaderComp4(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ sendingTime |-> sendingTime.value ], sendingTime.rest)

ZeroNotifHeaderComp4 ==
    [ sendingTime |-> [i \in 1 .. 8 |-> 0] ]

(* Notif Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedNotifHeaderComp4 ==
    { ZeroNotifHeaderComp4 }
        \cup { [ZeroNotifHeaderComp4 EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Heartbeat Notification: 10 bytes                                        *)
(***************************************************************************)

HeartbeatNotification ==
    [ pad2            : Sample(2),
      notifHeaderComp : NotifHeaderComp4 ]

EncodeHeartbeatNotification(message) ==
    message.pad2
        \o EncodeNotifHeaderComp4(message.notifHeaderComp)

DecodeHeartbeatNotification(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET notifHeaderComp == DecodeNotifHeaderComp4(pad2.rest) IN IF ~notifHeaderComp.ok THEN Fail ELSE
    Ok([ pad2            |-> pad2.value,
         notifHeaderComp |-> notifHeaderComp.value ], notifHeaderComp.rest)

ZeroHeartbeatNotification ==
    [ pad2            |-> [i \in 1 .. 2 |-> 0],
      notifHeaderComp |-> ZeroNotifHeaderComp4 ]

(* Heartbeat Notification at zero, then each field in turn at the values it is checked at *)
CheckedHeartbeatNotification ==
    { ZeroHeartbeatNotification }
        \cup { [ZeroHeartbeatNotification EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroHeartbeatNotification EXCEPT !.notifHeaderComp = one] : one \in CheckedNotifHeaderComp4 }

(***************************************************************************)
(* Response Header Comp: 24 bytes                                          *)
(***************************************************************************)

ResponseHeaderComp2 ==
    [ requestTime : Sample(8),
      sendingTime : Sample(8),
      msgSeqNum   : Sample(4),
      pad4        : Sample(4) ]

EncodeResponseHeaderComp2(message) ==
    message.requestTime
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.pad4

DecodeResponseHeaderComp2(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(requestTime.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET pad4 == ReadBytes(msgSeqNum.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ requestTime |-> requestTime.value,
         sendingTime |-> sendingTime.value,
         msgSeqNum   |-> msgSeqNum.value,
         pad4        |-> pad4.value ], pad4.rest)

ZeroResponseHeaderComp2 ==
    [ requestTime |-> [i \in 1 .. 8 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      pad4        |-> [i \in 1 .. 4 |-> 0] ]

(* Response Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderComp2 ==
    { ZeroResponseHeaderComp2 }
        \cup { [ZeroResponseHeaderComp2 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp2 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp2 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderComp2 EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Enrichment Rules Grp Comp: 64 bytes                                     *)
(***************************************************************************)

EnrichmentRulesGrpComp ==
    [ enrichmentRuleId            : Sample(2),
      partyIdOriginationMarket    : Sample(1),
      account                     : Sample(2),
      positionEffect              : Sample(1),
      partyIdTakeUpTradingFirm    : Sample(5),
      partyIdOrderOriginationFirm : Sample(7),
      partyIdBeneficiary          : Sample(9),
      freeText1                   : Sample(12),
      freeText2                   : Sample(12),
      freeText3                   : Sample(12),
      pad1                        : Sample(1) ]

EncodeEnrichmentRulesGrpComp(message) ==
    message.enrichmentRuleId
        \o message.partyIdOriginationMarket
        \o message.account
        \o message.positionEffect
        \o message.partyIdTakeUpTradingFirm
        \o message.partyIdOrderOriginationFirm
        \o message.partyIdBeneficiary
        \o message.freeText1
        \o message.freeText2
        \o message.freeText3
        \o message.pad1

DecodeEnrichmentRulesGrpComp(bytes) ==
    LET enrichmentRuleId == ReadBytes(bytes, 2) IN IF ~enrichmentRuleId.ok THEN Fail ELSE
    LET partyIdOriginationMarket == ReadBytes(enrichmentRuleId.rest, 1) IN IF ~partyIdOriginationMarket.ok THEN Fail ELSE
    LET account == ReadBytes(partyIdOriginationMarket.rest, 2) IN IF ~account.ok THEN Fail ELSE
    LET positionEffect == ReadBytes(account.rest, 1) IN IF ~positionEffect.ok THEN Fail ELSE
    LET partyIdTakeUpTradingFirm == ReadBytes(positionEffect.rest, 5) IN IF ~partyIdTakeUpTradingFirm.ok THEN Fail ELSE
    LET partyIdOrderOriginationFirm == ReadBytes(partyIdTakeUpTradingFirm.rest, 7) IN IF ~partyIdOrderOriginationFirm.ok THEN Fail ELSE
    LET partyIdBeneficiary == ReadBytes(partyIdOrderOriginationFirm.rest, 9) IN IF ~partyIdBeneficiary.ok THEN Fail ELSE
    LET freeText1 == ReadBytes(partyIdBeneficiary.rest, 12) IN IF ~freeText1.ok THEN Fail ELSE
    LET freeText2 == ReadBytes(freeText1.rest, 12) IN IF ~freeText2.ok THEN Fail ELSE
    LET freeText3 == ReadBytes(freeText2.rest, 12) IN IF ~freeText3.ok THEN Fail ELSE
    LET pad1 == ReadBytes(freeText3.rest, 1) IN IF ~pad1.ok THEN Fail ELSE
    Ok([ enrichmentRuleId            |-> enrichmentRuleId.value,
         partyIdOriginationMarket    |-> partyIdOriginationMarket.value,
         account                     |-> account.value,
         positionEffect              |-> positionEffect.value,
         partyIdTakeUpTradingFirm    |-> partyIdTakeUpTradingFirm.value,
         partyIdOrderOriginationFirm |-> partyIdOrderOriginationFirm.value,
         partyIdBeneficiary          |-> partyIdBeneficiary.value,
         freeText1                   |-> freeText1.value,
         freeText2                   |-> freeText2.value,
         freeText3                   |-> freeText3.value,
         pad1                        |-> pad1.value ], pad1.rest)

ZeroEnrichmentRulesGrpComp ==
    [ enrichmentRuleId            |-> [i \in 1 .. 2 |-> 0],
      partyIdOriginationMarket    |-> [i \in 1 .. 1 |-> 0],
      account                     |-> [i \in 1 .. 2 |-> 0],
      positionEffect              |-> [i \in 1 .. 1 |-> 0],
      partyIdTakeUpTradingFirm    |-> [i \in 1 .. 5 |-> 0],
      partyIdOrderOriginationFirm |-> [i \in 1 .. 7 |-> 0],
      partyIdBeneficiary          |-> [i \in 1 .. 9 |-> 0],
      freeText1                   |-> [i \in 1 .. 12 |-> 0],
      freeText2                   |-> [i \in 1 .. 12 |-> 0],
      freeText3                   |-> [i \in 1 .. 12 |-> 0],
      pad1                        |-> [i \in 1 .. 1 |-> 0] ]

(* Enrichment Rules Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedEnrichmentRulesGrpComp ==
    { ZeroEnrichmentRulesGrpComp }
        \cup { [ZeroEnrichmentRulesGrpComp EXCEPT !.enrichmentRuleId = one] : one \in Sample(2) }
        \cup { [ZeroEnrichmentRulesGrpComp EXCEPT !.partyIdOriginationMarket = one] : one \in Sample(1) }
        \cup { [ZeroEnrichmentRulesGrpComp EXCEPT !.account = one] : one \in Sample(2) }
        \cup { [ZeroEnrichmentRulesGrpComp EXCEPT !.positionEffect = one] : one \in Sample(1) }
        \cup { [ZeroEnrichmentRulesGrpComp EXCEPT !.partyIdTakeUpTradingFirm = one] : one \in Sample(5) }
        \cup { [ZeroEnrichmentRulesGrpComp EXCEPT !.partyIdOrderOriginationFirm = one] : one \in Sample(7) }
        \cup { [ZeroEnrichmentRulesGrpComp EXCEPT !.partyIdBeneficiary = one] : one \in Sample(9) }
        \cup { [ZeroEnrichmentRulesGrpComp EXCEPT !.freeText1 = one] : one \in Sample(12) }
        \cup { [ZeroEnrichmentRulesGrpComp EXCEPT !.freeText2 = one] : one \in Sample(12) }
        \cup { [ZeroEnrichmentRulesGrpComp EXCEPT !.freeText3 = one] : one \in Sample(12) }
        \cup { [ZeroEnrichmentRulesGrpComp EXCEPT !.pad1 = one] : one \in Sample(1) }

(* A run of Enrichment Rules Grp Comp, written one after another *)
RECURSIVE EncodeEnrichmentRulesGrpCompList(_)
EncodeEnrichmentRulesGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeEnrichmentRulesGrpComp(Head(messages)) \o EncodeEnrichmentRulesGrpCompList(Tail(messages))

(* As many Enrichment Rules Grp Comp as the field that counts them says *)
RECURSIVE ReadEnrichmentRulesGrpCompList(_, _)
ReadEnrichmentRulesGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeEnrichmentRulesGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadEnrichmentRulesGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Enrichment Rules Grp Comp of each kind, for the lists that carry them *)
OneEnrichmentRulesGrpComp == { ZeroEnrichmentRulesGrpComp }

(***************************************************************************)
(* Inquire Enrichment Rule Id List Response                                *)
(***************************************************************************)

InquireEnrichmentRuleIdListResponse ==
    [ pad2                   : Sample(2),
      responseHeaderComp     : ResponseHeaderComp2,
      lastEntityProcessed    : Sample(16),
      pad6                   : Sample(6),
      enrichmentRulesGrpComp : SampleLists(OneEnrichmentRulesGrpComp) ]

EncodeInquireEnrichmentRuleIdListResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderComp2(message.responseHeaderComp)
        \o message.lastEntityProcessed
        \o EncodeUIntLE(Len(message.enrichmentRulesGrpComp), 2)
        \o message.pad6
        \o EncodeEnrichmentRulesGrpCompList(message.enrichmentRulesGrpComp)

DecodeInquireEnrichmentRuleIdListResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderComp == DecodeResponseHeaderComp2(pad2.rest) IN IF ~responseHeaderComp.ok THEN Fail ELSE
    LET lastEntityProcessed == ReadBytes(responseHeaderComp.rest, 16) IN IF ~lastEntityProcessed.ok THEN Fail ELSE
    LET noEnrichmentRules == ReadUIntLE(lastEntityProcessed.rest, 2) IN IF ~noEnrichmentRules.ok THEN Fail ELSE
    LET pad6 == ReadBytes(noEnrichmentRules.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    LET enrichmentRulesGrpComp == ReadEnrichmentRulesGrpCompList(pad6.rest, noEnrichmentRules.value) IN IF ~enrichmentRulesGrpComp.ok THEN Fail ELSE
    Ok([ pad2                   |-> pad2.value,
         responseHeaderComp     |-> responseHeaderComp.value,
         lastEntityProcessed    |-> lastEntityProcessed.value,
         pad6                   |-> pad6.value,
         enrichmentRulesGrpComp |-> enrichmentRulesGrpComp.value ], enrichmentRulesGrpComp.rest)

ZeroInquireEnrichmentRuleIdListResponse ==
    [ pad2                   |-> [i \in 1 .. 2 |-> 0],
      responseHeaderComp     |-> ZeroResponseHeaderComp2,
      lastEntityProcessed    |-> [i \in 1 .. 16 |-> 0],
      pad6                   |-> [i \in 1 .. 6 |-> 0],
      enrichmentRulesGrpComp |-> << >> ]

(* Inquire Enrichment Rule Id List Response at zero, then each field in turn at the values it is checked at *)
CheckedInquireEnrichmentRuleIdListResponse ==
    { ZeroInquireEnrichmentRuleIdListResponse }
        \cup { [ZeroInquireEnrichmentRuleIdListResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroInquireEnrichmentRuleIdListResponse EXCEPT !.responseHeaderComp = one] : one \in CheckedResponseHeaderComp2 }
        \cup { [ZeroInquireEnrichmentRuleIdListResponse EXCEPT !.lastEntityProcessed = one] : one \in Sample(16) }
        \cup { [ZeroInquireEnrichmentRuleIdListResponse EXCEPT !.pad6 = one] : one \in Sample(6) }
        \cup { [ZeroInquireEnrichmentRuleIdListResponse EXCEPT !.enrichmentRulesGrpComp = one] : one \in SampleLists(OneEnrichmentRulesGrpComp) }

(***************************************************************************)
(* Nr Response Header Me Comp: 56 bytes                                    *)
(***************************************************************************)

NrResponseHeaderMeComp7 ==
    [ requestTime     : Sample(8),
      requestOut      : Sample(8),
      trdRegTsTimeIn  : Sample(8),
      trdRegTsTimeOut : Sample(8),
      responseIn      : Sample(8),
      sendingTime     : Sample(8),
      msgSeqNum       : Sample(4),
      lastFragment    : Sample(1),
      pad3            : Sample(3) ]

EncodeNrResponseHeaderMeComp7(message) ==
    message.requestTime
        \o message.requestOut
        \o message.trdRegTsTimeIn
        \o message.trdRegTsTimeOut
        \o message.responseIn
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.lastFragment
        \o message.pad3

DecodeNrResponseHeaderMeComp7(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET requestOut == ReadBytes(requestTime.rest, 8) IN IF ~requestOut.ok THEN Fail ELSE
    LET trdRegTsTimeIn == ReadBytes(requestOut.rest, 8) IN IF ~trdRegTsTimeIn.ok THEN Fail ELSE
    LET trdRegTsTimeOut == ReadBytes(trdRegTsTimeIn.rest, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET responseIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~responseIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(responseIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(msgSeqNum.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ requestTime     |-> requestTime.value,
         requestOut      |-> requestOut.value,
         trdRegTsTimeIn  |-> trdRegTsTimeIn.value,
         trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         responseIn      |-> responseIn.value,
         sendingTime     |-> sendingTime.value,
         msgSeqNum       |-> msgSeqNum.value,
         lastFragment    |-> lastFragment.value,
         pad3            |-> pad3.value ], pad3.rest)

ZeroNrResponseHeaderMeComp7 ==
    [ requestTime     |-> [i \in 1 .. 8 |-> 0],
      requestOut      |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeIn  |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      responseIn      |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum       |-> [i \in 1 .. 4 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad3            |-> [i \in 1 .. 3 |-> 0] ]

(* Nr Response Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedNrResponseHeaderMeComp7 ==
    { ZeroNrResponseHeaderMeComp7 }
        \cup { [ZeroNrResponseHeaderMeComp7 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp7 EXCEPT !.requestOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp7 EXCEPT !.trdRegTsTimeIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp7 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp7 EXCEPT !.responseIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp7 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp7 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroNrResponseHeaderMeComp7 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroNrResponseHeaderMeComp7 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Mm Parameter Grp Comp: 32 bytes                                         *)
(***************************************************************************)

MmParameterGrpComp ==
    [ exposureDuration : Sample(8),
      cumQty           : Sample(4),
      pctCount         : Sample(4),
      delta            : Sample(4),
      vega             : Sample(4),
      productComplex   : Sample(1),
      pad7             : Sample(7) ]

EncodeMmParameterGrpComp(message) ==
    message.exposureDuration
        \o message.cumQty
        \o message.pctCount
        \o message.delta
        \o message.vega
        \o message.productComplex
        \o message.pad7

DecodeMmParameterGrpComp(bytes) ==
    LET exposureDuration == ReadBytes(bytes, 8) IN IF ~exposureDuration.ok THEN Fail ELSE
    LET cumQty == ReadBytes(exposureDuration.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET pctCount == ReadBytes(cumQty.rest, 4) IN IF ~pctCount.ok THEN Fail ELSE
    LET delta == ReadBytes(pctCount.rest, 4) IN IF ~delta.ok THEN Fail ELSE
    LET vega == ReadBytes(delta.rest, 4) IN IF ~vega.ok THEN Fail ELSE
    LET productComplex == ReadBytes(vega.rest, 1) IN IF ~productComplex.ok THEN Fail ELSE
    LET pad7 == ReadBytes(productComplex.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ exposureDuration |-> exposureDuration.value,
         cumQty           |-> cumQty.value,
         pctCount         |-> pctCount.value,
         delta            |-> delta.value,
         vega             |-> vega.value,
         productComplex   |-> productComplex.value,
         pad7             |-> pad7.value ], pad7.rest)

ZeroMmParameterGrpComp ==
    [ exposureDuration |-> [i \in 1 .. 8 |-> 0],
      cumQty           |-> [i \in 1 .. 4 |-> 0],
      pctCount         |-> [i \in 1 .. 4 |-> 0],
      delta            |-> [i \in 1 .. 4 |-> 0],
      vega             |-> [i \in 1 .. 4 |-> 0],
      productComplex   |-> [i \in 1 .. 1 |-> 0],
      pad7             |-> [i \in 1 .. 7 |-> 0] ]

(* Mm Parameter Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedMmParameterGrpComp ==
    { ZeroMmParameterGrpComp }
        \cup { [ZeroMmParameterGrpComp EXCEPT !.exposureDuration = one] : one \in Sample(8) }
        \cup { [ZeroMmParameterGrpComp EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroMmParameterGrpComp EXCEPT !.pctCount = one] : one \in Sample(4) }
        \cup { [ZeroMmParameterGrpComp EXCEPT !.delta = one] : one \in Sample(4) }
        \cup { [ZeroMmParameterGrpComp EXCEPT !.vega = one] : one \in Sample(4) }
        \cup { [ZeroMmParameterGrpComp EXCEPT !.productComplex = one] : one \in Sample(1) }
        \cup { [ZeroMmParameterGrpComp EXCEPT !.pad7 = one] : one \in Sample(7) }

(* A run of Mm Parameter Grp Comp, written one after another *)
RECURSIVE EncodeMmParameterGrpCompList(_)
EncodeMmParameterGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMmParameterGrpComp(Head(messages)) \o EncodeMmParameterGrpCompList(Tail(messages))

(* As many Mm Parameter Grp Comp as the field that counts them says *)
RECURSIVE ReadMmParameterGrpCompList(_, _)
ReadMmParameterGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMmParameterGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMmParameterGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Mm Parameter Grp Comp of each kind, for the lists that carry them *)
OneMmParameterGrpComp == { ZeroMmParameterGrpComp }

(***************************************************************************)
(* Inquire Mm Parameter Response                                           *)
(***************************************************************************)

InquireMmParameterResponse ==
    [ pad2                   : Sample(2),
      nrResponseHeaderMeComp : NrResponseHeaderMeComp7,
      mmParameterReportId    : Sample(8),
      marketSegmentId        : Sample(4),
      pad3                   : Sample(3),
      mmParameterGrpComp     : SampleLists(OneMmParameterGrpComp) ]

EncodeInquireMmParameterResponse(message) ==
    message.pad2
        \o EncodeNrResponseHeaderMeComp7(message.nrResponseHeaderMeComp)
        \o message.mmParameterReportId
        \o message.marketSegmentId
        \o EncodeUIntBE(Len(message.mmParameterGrpComp), 1)
        \o message.pad3
        \o EncodeMmParameterGrpCompList(message.mmParameterGrpComp)

DecodeInquireMmParameterResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET nrResponseHeaderMeComp == DecodeNrResponseHeaderMeComp7(pad2.rest) IN IF ~nrResponseHeaderMeComp.ok THEN Fail ELSE
    LET mmParameterReportId == ReadBytes(nrResponseHeaderMeComp.rest, 8) IN IF ~mmParameterReportId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(mmParameterReportId.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET noMmParameters == ReadUIntBE(marketSegmentId.rest, 1) IN IF ~noMmParameters.ok THEN Fail ELSE
    LET pad3 == ReadBytes(noMmParameters.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    LET mmParameterGrpComp == ReadMmParameterGrpCompList(pad3.rest, noMmParameters.value) IN IF ~mmParameterGrpComp.ok THEN Fail ELSE
    Ok([ pad2                   |-> pad2.value,
         nrResponseHeaderMeComp |-> nrResponseHeaderMeComp.value,
         mmParameterReportId    |-> mmParameterReportId.value,
         marketSegmentId        |-> marketSegmentId.value,
         pad3                   |-> pad3.value,
         mmParameterGrpComp     |-> mmParameterGrpComp.value ], mmParameterGrpComp.rest)

ZeroInquireMmParameterResponse ==
    [ pad2                   |-> [i \in 1 .. 2 |-> 0],
      nrResponseHeaderMeComp |-> ZeroNrResponseHeaderMeComp7,
      mmParameterReportId    |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId        |-> [i \in 1 .. 4 |-> 0],
      pad3                   |-> [i \in 1 .. 3 |-> 0],
      mmParameterGrpComp     |-> << >> ]

(* Inquire Mm Parameter Response at zero, then each field in turn at the values it is checked at *)
CheckedInquireMmParameterResponse ==
    { ZeroInquireMmParameterResponse }
        \cup { [ZeroInquireMmParameterResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroInquireMmParameterResponse EXCEPT !.nrResponseHeaderMeComp = one] : one \in CheckedNrResponseHeaderMeComp7 }
        \cup { [ZeroInquireMmParameterResponse EXCEPT !.mmParameterReportId = one] : one \in Sample(8) }
        \cup { [ZeroInquireMmParameterResponse EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroInquireMmParameterResponse EXCEPT !.pad3 = one] : one \in Sample(3) }
        \cup { [ZeroInquireMmParameterResponse EXCEPT !.mmParameterGrpComp = one] : one \in SampleLists(OneMmParameterGrpComp) }

(***************************************************************************)
(* Response Header Comp: 24 bytes                                          *)
(***************************************************************************)

ResponseHeaderComp3 ==
    [ requestTime : Sample(8),
      sendingTime : Sample(8),
      msgSeqNum   : Sample(4),
      pad4        : Sample(4) ]

EncodeResponseHeaderComp3(message) ==
    message.requestTime
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.pad4

DecodeResponseHeaderComp3(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(requestTime.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET pad4 == ReadBytes(msgSeqNum.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ requestTime |-> requestTime.value,
         sendingTime |-> sendingTime.value,
         msgSeqNum   |-> msgSeqNum.value,
         pad4        |-> pad4.value ], pad4.rest)

ZeroResponseHeaderComp3 ==
    [ requestTime |-> [i \in 1 .. 8 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      pad4        |-> [i \in 1 .. 4 |-> 0] ]

(* Response Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderComp3 ==
    { ZeroResponseHeaderComp3 }
        \cup { [ZeroResponseHeaderComp3 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp3 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp3 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderComp3 EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Sessions Grp Comp: 8 bytes                                              *)
(***************************************************************************)

SessionsGrpComp ==
    [ partyIdSessionId : Sample(4),
      sessionMode      : Sample(1),
      sessionSubMode   : Sample(1),
      pad2             : Sample(2) ]

EncodeSessionsGrpComp(message) ==
    message.partyIdSessionId
        \o message.sessionMode
        \o message.sessionSubMode
        \o message.pad2

DecodeSessionsGrpComp(bytes) ==
    LET partyIdSessionId == ReadBytes(bytes, 4) IN IF ~partyIdSessionId.ok THEN Fail ELSE
    LET sessionMode == ReadBytes(partyIdSessionId.rest, 1) IN IF ~sessionMode.ok THEN Fail ELSE
    LET sessionSubMode == ReadBytes(sessionMode.rest, 1) IN IF ~sessionSubMode.ok THEN Fail ELSE
    LET pad2 == ReadBytes(sessionSubMode.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    Ok([ partyIdSessionId |-> partyIdSessionId.value,
         sessionMode      |-> sessionMode.value,
         sessionSubMode   |-> sessionSubMode.value,
         pad2             |-> pad2.value ], pad2.rest)

ZeroSessionsGrpComp ==
    [ partyIdSessionId |-> [i \in 1 .. 4 |-> 0],
      sessionMode      |-> [i \in 1 .. 1 |-> 0],
      sessionSubMode   |-> [i \in 1 .. 1 |-> 0],
      pad2             |-> [i \in 1 .. 2 |-> 0] ]

(* Sessions Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedSessionsGrpComp ==
    { ZeroSessionsGrpComp }
        \cup { [ZeroSessionsGrpComp EXCEPT !.partyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroSessionsGrpComp EXCEPT !.sessionMode = one] : one \in Sample(1) }
        \cup { [ZeroSessionsGrpComp EXCEPT !.sessionSubMode = one] : one \in Sample(1) }
        \cup { [ZeroSessionsGrpComp EXCEPT !.pad2 = one] : one \in Sample(2) }

(* A run of Sessions Grp Comp, written one after another *)
RECURSIVE EncodeSessionsGrpCompList(_)
EncodeSessionsGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSessionsGrpComp(Head(messages)) \o EncodeSessionsGrpCompList(Tail(messages))

(* As many Sessions Grp Comp as the field that counts them says *)
RECURSIVE ReadSessionsGrpCompList(_, _)
ReadSessionsGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSessionsGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSessionsGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Sessions Grp Comp of each kind, for the lists that carry them *)
OneSessionsGrpComp == { ZeroSessionsGrpComp }

(***************************************************************************)
(* Inquire Session List Response                                           *)
(***************************************************************************)

InquireSessionListResponse ==
    [ pad2               : Sample(2),
      responseHeaderComp : ResponseHeaderComp3,
      pad6               : Sample(6),
      sessionsGrpComp    : SampleLists(OneSessionsGrpComp) ]

EncodeInquireSessionListResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderComp3(message.responseHeaderComp)
        \o EncodeUIntLE(Len(message.sessionsGrpComp), 2)
        \o message.pad6
        \o EncodeSessionsGrpCompList(message.sessionsGrpComp)

DecodeInquireSessionListResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderComp == DecodeResponseHeaderComp3(pad2.rest) IN IF ~responseHeaderComp.ok THEN Fail ELSE
    LET noSessions == ReadUIntLE(responseHeaderComp.rest, 2) IN IF ~noSessions.ok THEN Fail ELSE
    LET pad6 == ReadBytes(noSessions.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    LET sessionsGrpComp == ReadSessionsGrpCompList(pad6.rest, noSessions.value) IN IF ~sessionsGrpComp.ok THEN Fail ELSE
    Ok([ pad2               |-> pad2.value,
         responseHeaderComp |-> responseHeaderComp.value,
         pad6               |-> pad6.value,
         sessionsGrpComp    |-> sessionsGrpComp.value ], sessionsGrpComp.rest)

ZeroInquireSessionListResponse ==
    [ pad2               |-> [i \in 1 .. 2 |-> 0],
      responseHeaderComp |-> ZeroResponseHeaderComp3,
      pad6               |-> [i \in 1 .. 6 |-> 0],
      sessionsGrpComp    |-> << >> ]

(* Inquire Session List Response at zero, then each field in turn at the values it is checked at *)
CheckedInquireSessionListResponse ==
    { ZeroInquireSessionListResponse }
        \cup { [ZeroInquireSessionListResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroInquireSessionListResponse EXCEPT !.responseHeaderComp = one] : one \in CheckedResponseHeaderComp3 }
        \cup { [ZeroInquireSessionListResponse EXCEPT !.pad6 = one] : one \in Sample(6) }
        \cup { [ZeroInquireSessionListResponse EXCEPT !.sessionsGrpComp = one] : one \in SampleLists(OneSessionsGrpComp) }

(***************************************************************************)
(* Response Header Comp: 24 bytes                                          *)
(***************************************************************************)

ResponseHeaderComp4 ==
    [ requestTime : Sample(8),
      sendingTime : Sample(8),
      msgSeqNum   : Sample(4),
      pad4        : Sample(4) ]

EncodeResponseHeaderComp4(message) ==
    message.requestTime
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.pad4

DecodeResponseHeaderComp4(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(requestTime.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET pad4 == ReadBytes(msgSeqNum.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ requestTime |-> requestTime.value,
         sendingTime |-> sendingTime.value,
         msgSeqNum   |-> msgSeqNum.value,
         pad4        |-> pad4.value ], pad4.rest)

ZeroResponseHeaderComp4 ==
    [ requestTime |-> [i \in 1 .. 8 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      pad4        |-> [i \in 1 .. 4 |-> 0] ]

(* Response Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderComp4 ==
    { ZeroResponseHeaderComp4 }
        \cup { [ZeroResponseHeaderComp4 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp4 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp4 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderComp4 EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Party Details Grp Comp: 16 bytes                                        *)
(***************************************************************************)

PartyDetailsGrpComp ==
    [ partyDetailIdExecutingTrader : Sample(4),
      partyDetailExecutingTrader   : Sample(6),
      partyDetailRoleQualifier     : Sample(1),
      partyDetailStatus            : Sample(1),
      partyDetailDeskId            : Sample(3),
      pad1                         : Sample(1) ]

EncodePartyDetailsGrpComp(message) ==
    message.partyDetailIdExecutingTrader
        \o message.partyDetailExecutingTrader
        \o message.partyDetailRoleQualifier
        \o message.partyDetailStatus
        \o message.partyDetailDeskId
        \o message.pad1

DecodePartyDetailsGrpComp(bytes) ==
    LET partyDetailIdExecutingTrader == ReadBytes(bytes, 4) IN IF ~partyDetailIdExecutingTrader.ok THEN Fail ELSE
    LET partyDetailExecutingTrader == ReadBytes(partyDetailIdExecutingTrader.rest, 6) IN IF ~partyDetailExecutingTrader.ok THEN Fail ELSE
    LET partyDetailRoleQualifier == ReadBytes(partyDetailExecutingTrader.rest, 1) IN IF ~partyDetailRoleQualifier.ok THEN Fail ELSE
    LET partyDetailStatus == ReadBytes(partyDetailRoleQualifier.rest, 1) IN IF ~partyDetailStatus.ok THEN Fail ELSE
    LET partyDetailDeskId == ReadBytes(partyDetailStatus.rest, 3) IN IF ~partyDetailDeskId.ok THEN Fail ELSE
    LET pad1 == ReadBytes(partyDetailDeskId.rest, 1) IN IF ~pad1.ok THEN Fail ELSE
    Ok([ partyDetailIdExecutingTrader |-> partyDetailIdExecutingTrader.value,
         partyDetailExecutingTrader   |-> partyDetailExecutingTrader.value,
         partyDetailRoleQualifier     |-> partyDetailRoleQualifier.value,
         partyDetailStatus            |-> partyDetailStatus.value,
         partyDetailDeskId            |-> partyDetailDeskId.value,
         pad1                         |-> pad1.value ], pad1.rest)

ZeroPartyDetailsGrpComp ==
    [ partyDetailIdExecutingTrader |-> [i \in 1 .. 4 |-> 0],
      partyDetailExecutingTrader   |-> [i \in 1 .. 6 |-> 0],
      partyDetailRoleQualifier     |-> [i \in 1 .. 1 |-> 0],
      partyDetailStatus            |-> [i \in 1 .. 1 |-> 0],
      partyDetailDeskId            |-> [i \in 1 .. 3 |-> 0],
      pad1                         |-> [i \in 1 .. 1 |-> 0] ]

(* Party Details Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedPartyDetailsGrpComp ==
    { ZeroPartyDetailsGrpComp }
        \cup { [ZeroPartyDetailsGrpComp EXCEPT !.partyDetailIdExecutingTrader = one] : one \in Sample(4) }
        \cup { [ZeroPartyDetailsGrpComp EXCEPT !.partyDetailExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroPartyDetailsGrpComp EXCEPT !.partyDetailRoleQualifier = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsGrpComp EXCEPT !.partyDetailStatus = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsGrpComp EXCEPT !.partyDetailDeskId = one] : one \in Sample(3) }
        \cup { [ZeroPartyDetailsGrpComp EXCEPT !.pad1 = one] : one \in Sample(1) }

(* A run of Party Details Grp Comp, written one after another *)
RECURSIVE EncodePartyDetailsGrpCompList(_)
EncodePartyDetailsGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodePartyDetailsGrpComp(Head(messages)) \o EncodePartyDetailsGrpCompList(Tail(messages))

(* As many Party Details Grp Comp as the field that counts them says *)
RECURSIVE ReadPartyDetailsGrpCompList(_, _)
ReadPartyDetailsGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodePartyDetailsGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadPartyDetailsGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Party Details Grp Comp of each kind, for the lists that carry them *)
OnePartyDetailsGrpComp == { ZeroPartyDetailsGrpComp }

(***************************************************************************)
(* Inquire User Response                                                   *)
(***************************************************************************)

InquireUserResponse ==
    [ pad2                : Sample(2),
      responseHeaderComp  : ResponseHeaderComp4,
      lastEntityProcessed : Sample(16),
      pad6                : Sample(6),
      partyDetailsGrpComp : SampleLists(OnePartyDetailsGrpComp) ]

EncodeInquireUserResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderComp4(message.responseHeaderComp)
        \o message.lastEntityProcessed
        \o EncodeUIntLE(Len(message.partyDetailsGrpComp), 2)
        \o message.pad6
        \o EncodePartyDetailsGrpCompList(message.partyDetailsGrpComp)

DecodeInquireUserResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderComp == DecodeResponseHeaderComp4(pad2.rest) IN IF ~responseHeaderComp.ok THEN Fail ELSE
    LET lastEntityProcessed == ReadBytes(responseHeaderComp.rest, 16) IN IF ~lastEntityProcessed.ok THEN Fail ELSE
    LET noPartyDetails == ReadUIntLE(lastEntityProcessed.rest, 2) IN IF ~noPartyDetails.ok THEN Fail ELSE
    LET pad6 == ReadBytes(noPartyDetails.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    LET partyDetailsGrpComp == ReadPartyDetailsGrpCompList(pad6.rest, noPartyDetails.value) IN IF ~partyDetailsGrpComp.ok THEN Fail ELSE
    Ok([ pad2                |-> pad2.value,
         responseHeaderComp  |-> responseHeaderComp.value,
         lastEntityProcessed |-> lastEntityProcessed.value,
         pad6                |-> pad6.value,
         partyDetailsGrpComp |-> partyDetailsGrpComp.value ], partyDetailsGrpComp.rest)

ZeroInquireUserResponse ==
    [ pad2                |-> [i \in 1 .. 2 |-> 0],
      responseHeaderComp  |-> ZeroResponseHeaderComp4,
      lastEntityProcessed |-> [i \in 1 .. 16 |-> 0],
      pad6                |-> [i \in 1 .. 6 |-> 0],
      partyDetailsGrpComp |-> << >> ]

(* Inquire User Response at zero, then each field in turn at the values it is checked at *)
CheckedInquireUserResponse ==
    { ZeroInquireUserResponse }
        \cup { [ZeroInquireUserResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroInquireUserResponse EXCEPT !.responseHeaderComp = one] : one \in CheckedResponseHeaderComp4 }
        \cup { [ZeroInquireUserResponse EXCEPT !.lastEntityProcessed = one] : one \in Sample(16) }
        \cup { [ZeroInquireUserResponse EXCEPT !.pad6 = one] : one \in Sample(6) }
        \cup { [ZeroInquireUserResponse EXCEPT !.partyDetailsGrpComp = one] : one \in SampleLists(OnePartyDetailsGrpComp) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp ==
    [ sendingTime    : Sample(8),
      applSeqNum     : Sample(8),
      applSubId      : Sample(4),
      partitionId    : Sample(2),
      applResendFlag : Sample(1),
      applId         : Sample(1),
      lastFragment   : Sample(1),
      pad7           : Sample(7) ]

EncodeRbcHeaderComp(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.applSubId
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderComp(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET applSubId == ReadBytes(applSeqNum.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ sendingTime    |-> sendingTime.value,
         applSeqNum     |-> applSeqNum.value,
         applSubId      |-> applSubId.value,
         partitionId    |-> partitionId.value,
         applResendFlag |-> applResendFlag.value,
         applId         |-> applId.value,
         lastFragment   |-> lastFragment.value,
         pad7           |-> pad7.value ], pad7.rest)

ZeroRbcHeaderComp ==
    [ sendingTime    |-> [i \in 1 .. 8 |-> 0],
      applSeqNum     |-> [i \in 1 .. 8 |-> 0],
      applSubId      |-> [i \in 1 .. 4 |-> 0],
      partitionId    |-> [i \in 1 .. 2 |-> 0],
      applResendFlag |-> [i \in 1 .. 1 |-> 0],
      applId         |-> [i \in 1 .. 1 |-> 0],
      lastFragment   |-> [i \in 1 .. 1 |-> 0],
      pad7           |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp ==
    { ZeroRbcHeaderComp }
        \cup { [ZeroRbcHeaderComp EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Legal Notification Broadcast                                            *)
(***************************************************************************)

LegalNotificationBroadcast ==
    [ pad2             : Sample(2),
      rbcHeaderComp    : RbcHeaderComp,
      transactTime     : Sample(8),
      userStatus       : Sample(1),
      pad5             : Sample(5),
      varText          : SampleBytes,
      alignmentPadding : SampleBytes ]

EncodeLegalNotificationBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderComp(message.rbcHeaderComp)
        \o message.transactTime
        \o EncodeUIntLE(Len(message.varText), 2)
        \o message.userStatus
        \o message.pad5
        \o message.varText
        \o message.alignmentPadding

DecodeLegalNotificationBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET transactTime == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET varTextLen == ReadUIntLE(transactTime.rest, 2) IN IF ~varTextLen.ok THEN Fail ELSE
    LET userStatus == ReadBytes(varTextLen.rest, 1) IN IF ~userStatus.ok THEN Fail ELSE
    LET pad5 == ReadBytes(userStatus.rest, 5) IN IF ~pad5.ok THEN Fail ELSE
    LET varText == ReadBytes(pad5.rest, varTextLen.value) IN IF ~varText.ok THEN Fail ELSE
    LET alignmentPadding == Ok(varText.rest, << >>) IN IF ~alignmentPadding.ok THEN Fail ELSE
    Ok([ pad2             |-> pad2.value,
         rbcHeaderComp    |-> rbcHeaderComp.value,
         transactTime     |-> transactTime.value,
         userStatus       |-> userStatus.value,
         pad5             |-> pad5.value,
         varText          |-> varText.value,
         alignmentPadding |-> alignmentPadding.value ], alignmentPadding.rest)

ZeroLegalNotificationBroadcast ==
    [ pad2             |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp    |-> ZeroRbcHeaderComp,
      transactTime     |-> [i \in 1 .. 8 |-> 0],
      userStatus       |-> [i \in 1 .. 1 |-> 0],
      pad5             |-> [i \in 1 .. 5 |-> 0],
      varText          |-> << >>,
      alignmentPadding |-> << >> ]

(* Legal Notification Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedLegalNotificationBroadcast ==
    { ZeroLegalNotificationBroadcast }
        \cup { [ZeroLegalNotificationBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroLegalNotificationBroadcast EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp }
        \cup { [ZeroLegalNotificationBroadcast EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroLegalNotificationBroadcast EXCEPT !.userStatus = one] : one \in Sample(1) }
        \cup { [ZeroLegalNotificationBroadcast EXCEPT !.pad5 = one] : one \in Sample(5) }
        \cup { [ZeroLegalNotificationBroadcast EXCEPT !.varText = one] : one \in SampleBytes }
        \cup { [ZeroLegalNotificationBroadcast EXCEPT !.alignmentPadding = one] : one \in SampleBytes }

(***************************************************************************)
(* Response Header Comp: 24 bytes                                          *)
(***************************************************************************)

ResponseHeaderComp5 ==
    [ requestTime : Sample(8),
      sendingTime : Sample(8),
      msgSeqNum   : Sample(4),
      pad4        : Sample(4) ]

EncodeResponseHeaderComp5(message) ==
    message.requestTime
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.pad4

DecodeResponseHeaderComp5(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(requestTime.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET pad4 == ReadBytes(msgSeqNum.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ requestTime |-> requestTime.value,
         sendingTime |-> sendingTime.value,
         msgSeqNum   |-> msgSeqNum.value,
         pad4        |-> pad4.value ], pad4.rest)

ZeroResponseHeaderComp5 ==
    [ requestTime |-> [i \in 1 .. 8 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      pad4        |-> [i \in 1 .. 4 |-> 0] ]

(* Response Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderComp5 ==
    { ZeroResponseHeaderComp5 }
        \cup { [ZeroResponseHeaderComp5 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp5 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp5 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderComp5 EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Logon Response: 90 bytes                                                *)
(***************************************************************************)

LogonResponse ==
    [ pad2                    : Sample(2),
      responseHeaderComp      : ResponseHeaderComp5,
      throttleTimeInterval    : Sample(8),
      throttleNoMsgs          : Sample(4),
      throttleDisconnectLimit : Sample(4),
      heartBtInt              : Sample(4),
      sessionInstanceId       : Sample(4),
      marketId                : Sample(2),
      tradSesMode             : Sample(1),
      defaultCstmApplVerId    : Sample(30),
      pad7                    : Sample(7) ]

EncodeLogonResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderComp5(message.responseHeaderComp)
        \o message.throttleTimeInterval
        \o message.throttleNoMsgs
        \o message.throttleDisconnectLimit
        \o message.heartBtInt
        \o message.sessionInstanceId
        \o message.marketId
        \o message.tradSesMode
        \o message.defaultCstmApplVerId
        \o message.pad7

DecodeLogonResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderComp == DecodeResponseHeaderComp5(pad2.rest) IN IF ~responseHeaderComp.ok THEN Fail ELSE
    LET throttleTimeInterval == ReadBytes(responseHeaderComp.rest, 8) IN IF ~throttleTimeInterval.ok THEN Fail ELSE
    LET throttleNoMsgs == ReadBytes(throttleTimeInterval.rest, 4) IN IF ~throttleNoMsgs.ok THEN Fail ELSE
    LET throttleDisconnectLimit == ReadBytes(throttleNoMsgs.rest, 4) IN IF ~throttleDisconnectLimit.ok THEN Fail ELSE
    LET heartBtInt == ReadBytes(throttleDisconnectLimit.rest, 4) IN IF ~heartBtInt.ok THEN Fail ELSE
    LET sessionInstanceId == ReadBytes(heartBtInt.rest, 4) IN IF ~sessionInstanceId.ok THEN Fail ELSE
    LET marketId == ReadBytes(sessionInstanceId.rest, 2) IN IF ~marketId.ok THEN Fail ELSE
    LET tradSesMode == ReadBytes(marketId.rest, 1) IN IF ~tradSesMode.ok THEN Fail ELSE
    LET defaultCstmApplVerId == ReadBytes(tradSesMode.rest, 30) IN IF ~defaultCstmApplVerId.ok THEN Fail ELSE
    LET pad7 == ReadBytes(defaultCstmApplVerId.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ pad2                    |-> pad2.value,
         responseHeaderComp      |-> responseHeaderComp.value,
         throttleTimeInterval    |-> throttleTimeInterval.value,
         throttleNoMsgs          |-> throttleNoMsgs.value,
         throttleDisconnectLimit |-> throttleDisconnectLimit.value,
         heartBtInt              |-> heartBtInt.value,
         sessionInstanceId       |-> sessionInstanceId.value,
         marketId                |-> marketId.value,
         tradSesMode             |-> tradSesMode.value,
         defaultCstmApplVerId    |-> defaultCstmApplVerId.value,
         pad7                    |-> pad7.value ], pad7.rest)

ZeroLogonResponse ==
    [ pad2                    |-> [i \in 1 .. 2 |-> 0],
      responseHeaderComp      |-> ZeroResponseHeaderComp5,
      throttleTimeInterval    |-> [i \in 1 .. 8 |-> 0],
      throttleNoMsgs          |-> [i \in 1 .. 4 |-> 0],
      throttleDisconnectLimit |-> [i \in 1 .. 4 |-> 0],
      heartBtInt              |-> [i \in 1 .. 4 |-> 0],
      sessionInstanceId       |-> [i \in 1 .. 4 |-> 0],
      marketId                |-> [i \in 1 .. 2 |-> 0],
      tradSesMode             |-> [i \in 1 .. 1 |-> 0],
      defaultCstmApplVerId    |-> [i \in 1 .. 30 |-> 0],
      pad7                    |-> [i \in 1 .. 7 |-> 0] ]

(* Logon Response at zero, then each field in turn at the values it is checked at *)
CheckedLogonResponse ==
    { ZeroLogonResponse }
        \cup { [ZeroLogonResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroLogonResponse EXCEPT !.responseHeaderComp = one] : one \in CheckedResponseHeaderComp5 }
        \cup { [ZeroLogonResponse EXCEPT !.throttleTimeInterval = one] : one \in Sample(8) }
        \cup { [ZeroLogonResponse EXCEPT !.throttleNoMsgs = one] : one \in Sample(4) }
        \cup { [ZeroLogonResponse EXCEPT !.throttleDisconnectLimit = one] : one \in Sample(4) }
        \cup { [ZeroLogonResponse EXCEPT !.heartBtInt = one] : one \in Sample(4) }
        \cup { [ZeroLogonResponse EXCEPT !.sessionInstanceId = one] : one \in Sample(4) }
        \cup { [ZeroLogonResponse EXCEPT !.marketId = one] : one \in Sample(2) }
        \cup { [ZeroLogonResponse EXCEPT !.tradSesMode = one] : one \in Sample(1) }
        \cup { [ZeroLogonResponse EXCEPT !.defaultCstmApplVerId = one] : one \in Sample(30) }
        \cup { [ZeroLogonResponse EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Response Header Comp: 24 bytes                                          *)
(***************************************************************************)

ResponseHeaderComp6 ==
    [ requestTime : Sample(8),
      sendingTime : Sample(8),
      msgSeqNum   : Sample(4),
      pad4        : Sample(4) ]

EncodeResponseHeaderComp6(message) ==
    message.requestTime
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.pad4

DecodeResponseHeaderComp6(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(requestTime.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET pad4 == ReadBytes(msgSeqNum.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ requestTime |-> requestTime.value,
         sendingTime |-> sendingTime.value,
         msgSeqNum   |-> msgSeqNum.value,
         pad4        |-> pad4.value ], pad4.rest)

ZeroResponseHeaderComp6 ==
    [ requestTime |-> [i \in 1 .. 8 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      pad4        |-> [i \in 1 .. 4 |-> 0] ]

(* Response Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderComp6 ==
    { ZeroResponseHeaderComp6 }
        \cup { [ZeroResponseHeaderComp6 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp6 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp6 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderComp6 EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Logout Response: 26 bytes                                               *)
(***************************************************************************)

LogoutResponse ==
    [ pad2               : Sample(2),
      responseHeaderComp : ResponseHeaderComp6 ]

EncodeLogoutResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderComp6(message.responseHeaderComp)

DecodeLogoutResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderComp == DecodeResponseHeaderComp6(pad2.rest) IN IF ~responseHeaderComp.ok THEN Fail ELSE
    Ok([ pad2               |-> pad2.value,
         responseHeaderComp |-> responseHeaderComp.value ], responseHeaderComp.rest)

ZeroLogoutResponse ==
    [ pad2               |-> [i \in 1 .. 2 |-> 0],
      responseHeaderComp |-> ZeroResponseHeaderComp6 ]

(* Logout Response at zero, then each field in turn at the values it is checked at *)
CheckedLogoutResponse ==
    { ZeroLogoutResponse }
        \cup { [ZeroLogoutResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroLogoutResponse EXCEPT !.responseHeaderComp = one] : one \in CheckedResponseHeaderComp6 }

(***************************************************************************)
(* Nr Response Header Me Comp: 56 bytes                                    *)
(***************************************************************************)

NrResponseHeaderMeComp8 ==
    [ requestTime     : Sample(8),
      requestOut      : Sample(8),
      trdRegTsTimeIn  : Sample(8),
      trdRegTsTimeOut : Sample(8),
      responseIn      : Sample(8),
      sendingTime     : Sample(8),
      msgSeqNum       : Sample(4),
      lastFragment    : Sample(1),
      pad3            : Sample(3) ]

EncodeNrResponseHeaderMeComp8(message) ==
    message.requestTime
        \o message.requestOut
        \o message.trdRegTsTimeIn
        \o message.trdRegTsTimeOut
        \o message.responseIn
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.lastFragment
        \o message.pad3

DecodeNrResponseHeaderMeComp8(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET requestOut == ReadBytes(requestTime.rest, 8) IN IF ~requestOut.ok THEN Fail ELSE
    LET trdRegTsTimeIn == ReadBytes(requestOut.rest, 8) IN IF ~trdRegTsTimeIn.ok THEN Fail ELSE
    LET trdRegTsTimeOut == ReadBytes(trdRegTsTimeIn.rest, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET responseIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~responseIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(responseIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(msgSeqNum.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ requestTime     |-> requestTime.value,
         requestOut      |-> requestOut.value,
         trdRegTsTimeIn  |-> trdRegTsTimeIn.value,
         trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         responseIn      |-> responseIn.value,
         sendingTime     |-> sendingTime.value,
         msgSeqNum       |-> msgSeqNum.value,
         lastFragment    |-> lastFragment.value,
         pad3            |-> pad3.value ], pad3.rest)

ZeroNrResponseHeaderMeComp8 ==
    [ requestTime     |-> [i \in 1 .. 8 |-> 0],
      requestOut      |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeIn  |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      responseIn      |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum       |-> [i \in 1 .. 4 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad3            |-> [i \in 1 .. 3 |-> 0] ]

(* Nr Response Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedNrResponseHeaderMeComp8 ==
    { ZeroNrResponseHeaderMeComp8 }
        \cup { [ZeroNrResponseHeaderMeComp8 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp8 EXCEPT !.requestOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp8 EXCEPT !.trdRegTsTimeIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp8 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp8 EXCEPT !.responseIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp8 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp8 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroNrResponseHeaderMeComp8 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroNrResponseHeaderMeComp8 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Mm Parameter Definition Response: 66 bytes                              *)
(***************************************************************************)

MmParameterDefinitionResponse ==
    [ pad2                   : Sample(2),
      nrResponseHeaderMeComp : NrResponseHeaderMeComp8,
      execId                 : Sample(8) ]

EncodeMmParameterDefinitionResponse(message) ==
    message.pad2
        \o EncodeNrResponseHeaderMeComp8(message.nrResponseHeaderMeComp)
        \o message.execId

DecodeMmParameterDefinitionResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET nrResponseHeaderMeComp == DecodeNrResponseHeaderMeComp8(pad2.rest) IN IF ~nrResponseHeaderMeComp.ok THEN Fail ELSE
    LET execId == ReadBytes(nrResponseHeaderMeComp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    Ok([ pad2                   |-> pad2.value,
         nrResponseHeaderMeComp |-> nrResponseHeaderMeComp.value,
         execId                 |-> execId.value ], execId.rest)

ZeroMmParameterDefinitionResponse ==
    [ pad2                   |-> [i \in 1 .. 2 |-> 0],
      nrResponseHeaderMeComp |-> ZeroNrResponseHeaderMeComp8,
      execId                 |-> [i \in 1 .. 8 |-> 0] ]

(* Mm Parameter Definition Response at zero, then each field in turn at the values it is checked at *)
CheckedMmParameterDefinitionResponse ==
    { ZeroMmParameterDefinitionResponse }
        \cup { [ZeroMmParameterDefinitionResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroMmParameterDefinitionResponse EXCEPT !.nrResponseHeaderMeComp = one] : one \in CheckedNrResponseHeaderMeComp8 }
        \cup { [ZeroMmParameterDefinitionResponse EXCEPT !.execId = one] : one \in Sample(8) }

(***************************************************************************)
(* Nr Response Header Me Comp: 56 bytes                                    *)
(***************************************************************************)

NrResponseHeaderMeComp9 ==
    [ requestTime     : Sample(8),
      requestOut      : Sample(8),
      trdRegTsTimeIn  : Sample(8),
      trdRegTsTimeOut : Sample(8),
      responseIn      : Sample(8),
      sendingTime     : Sample(8),
      msgSeqNum       : Sample(4),
      lastFragment    : Sample(1),
      pad3            : Sample(3) ]

EncodeNrResponseHeaderMeComp9(message) ==
    message.requestTime
        \o message.requestOut
        \o message.trdRegTsTimeIn
        \o message.trdRegTsTimeOut
        \o message.responseIn
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.lastFragment
        \o message.pad3

DecodeNrResponseHeaderMeComp9(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET requestOut == ReadBytes(requestTime.rest, 8) IN IF ~requestOut.ok THEN Fail ELSE
    LET trdRegTsTimeIn == ReadBytes(requestOut.rest, 8) IN IF ~trdRegTsTimeIn.ok THEN Fail ELSE
    LET trdRegTsTimeOut == ReadBytes(trdRegTsTimeIn.rest, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET responseIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~responseIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(responseIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(msgSeqNum.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ requestTime     |-> requestTime.value,
         requestOut      |-> requestOut.value,
         trdRegTsTimeIn  |-> trdRegTsTimeIn.value,
         trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         responseIn      |-> responseIn.value,
         sendingTime     |-> sendingTime.value,
         msgSeqNum       |-> msgSeqNum.value,
         lastFragment    |-> lastFragment.value,
         pad3            |-> pad3.value ], pad3.rest)

ZeroNrResponseHeaderMeComp9 ==
    [ requestTime     |-> [i \in 1 .. 8 |-> 0],
      requestOut      |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeIn  |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      responseIn      |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum       |-> [i \in 1 .. 4 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad3            |-> [i \in 1 .. 3 |-> 0] ]

(* Nr Response Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedNrResponseHeaderMeComp9 ==
    { ZeroNrResponseHeaderMeComp9 }
        \cup { [ZeroNrResponseHeaderMeComp9 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp9 EXCEPT !.requestOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp9 EXCEPT !.trdRegTsTimeIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp9 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp9 EXCEPT !.responseIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp9 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp9 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroNrResponseHeaderMeComp9 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroNrResponseHeaderMeComp9 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Quote Entry Ack Grp Comp: 24 bytes                                      *)
(***************************************************************************)

QuoteEntryAckGrpComp ==
    [ securityId             : Sample(8),
      bidCxlSize             : Sample(4),
      offerCxlSize           : Sample(4),
      quoteEntryRejectReason : Sample(4),
      quoteEntryStatus       : Sample(1),
      pad3                   : Sample(3) ]

EncodeQuoteEntryAckGrpComp(message) ==
    message.securityId
        \o message.bidCxlSize
        \o message.offerCxlSize
        \o message.quoteEntryRejectReason
        \o message.quoteEntryStatus
        \o message.pad3

DecodeQuoteEntryAckGrpComp(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET bidCxlSize == ReadBytes(securityId.rest, 4) IN IF ~bidCxlSize.ok THEN Fail ELSE
    LET offerCxlSize == ReadBytes(bidCxlSize.rest, 4) IN IF ~offerCxlSize.ok THEN Fail ELSE
    LET quoteEntryRejectReason == ReadBytes(offerCxlSize.rest, 4) IN IF ~quoteEntryRejectReason.ok THEN Fail ELSE
    LET quoteEntryStatus == ReadBytes(quoteEntryRejectReason.rest, 1) IN IF ~quoteEntryStatus.ok THEN Fail ELSE
    LET pad3 == ReadBytes(quoteEntryStatus.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ securityId             |-> securityId.value,
         bidCxlSize             |-> bidCxlSize.value,
         offerCxlSize           |-> offerCxlSize.value,
         quoteEntryRejectReason |-> quoteEntryRejectReason.value,
         quoteEntryStatus       |-> quoteEntryStatus.value,
         pad3                   |-> pad3.value ], pad3.rest)

ZeroQuoteEntryAckGrpComp ==
    [ securityId             |-> [i \in 1 .. 8 |-> 0],
      bidCxlSize             |-> [i \in 1 .. 4 |-> 0],
      offerCxlSize           |-> [i \in 1 .. 4 |-> 0],
      quoteEntryRejectReason |-> [i \in 1 .. 4 |-> 0],
      quoteEntryStatus       |-> [i \in 1 .. 1 |-> 0],
      pad3                   |-> [i \in 1 .. 3 |-> 0] ]

(* Quote Entry Ack Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedQuoteEntryAckGrpComp ==
    { ZeroQuoteEntryAckGrpComp }
        \cup { [ZeroQuoteEntryAckGrpComp EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteEntryAckGrpComp EXCEPT !.bidCxlSize = one] : one \in Sample(4) }
        \cup { [ZeroQuoteEntryAckGrpComp EXCEPT !.offerCxlSize = one] : one \in Sample(4) }
        \cup { [ZeroQuoteEntryAckGrpComp EXCEPT !.quoteEntryRejectReason = one] : one \in Sample(4) }
        \cup { [ZeroQuoteEntryAckGrpComp EXCEPT !.quoteEntryStatus = one] : one \in Sample(1) }
        \cup { [ZeroQuoteEntryAckGrpComp EXCEPT !.pad3 = one] : one \in Sample(3) }

(* A run of Quote Entry Ack Grp Comp, written one after another *)
RECURSIVE EncodeQuoteEntryAckGrpCompList(_)
EncodeQuoteEntryAckGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeQuoteEntryAckGrpComp(Head(messages)) \o EncodeQuoteEntryAckGrpCompList(Tail(messages))

(* As many Quote Entry Ack Grp Comp as the field that counts them says *)
RECURSIVE ReadQuoteEntryAckGrpCompList(_, _)
ReadQuoteEntryAckGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeQuoteEntryAckGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadQuoteEntryAckGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Quote Entry Ack Grp Comp of each kind, for the lists that carry them *)
OneQuoteEntryAckGrpComp == { ZeroQuoteEntryAckGrpComp }

(***************************************************************************)
(* Mass Quote Response                                                     *)
(***************************************************************************)

MassQuoteResponse ==
    [ pad2                   : Sample(2),
      nrResponseHeaderMeComp : NrResponseHeaderMeComp9,
      quoteId                : Sample(8),
      quoteResponseId        : Sample(8),
      marketSegmentId        : Sample(4),
      pad3                   : Sample(3),
      quoteEntryAckGrpComp   : SampleLists(OneQuoteEntryAckGrpComp) ]

EncodeMassQuoteResponse(message) ==
    message.pad2
        \o EncodeNrResponseHeaderMeComp9(message.nrResponseHeaderMeComp)
        \o message.quoteId
        \o message.quoteResponseId
        \o message.marketSegmentId
        \o EncodeUIntBE(Len(message.quoteEntryAckGrpComp), 1)
        \o message.pad3
        \o EncodeQuoteEntryAckGrpCompList(message.quoteEntryAckGrpComp)

DecodeMassQuoteResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET nrResponseHeaderMeComp == DecodeNrResponseHeaderMeComp9(pad2.rest) IN IF ~nrResponseHeaderMeComp.ok THEN Fail ELSE
    LET quoteId == ReadBytes(nrResponseHeaderMeComp.rest, 8) IN IF ~quoteId.ok THEN Fail ELSE
    LET quoteResponseId == ReadBytes(quoteId.rest, 8) IN IF ~quoteResponseId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(quoteResponseId.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET noQuoteEntries == ReadUIntBE(marketSegmentId.rest, 1) IN IF ~noQuoteEntries.ok THEN Fail ELSE
    LET pad3 == ReadBytes(noQuoteEntries.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    LET quoteEntryAckGrpComp == ReadQuoteEntryAckGrpCompList(pad3.rest, noQuoteEntries.value) IN IF ~quoteEntryAckGrpComp.ok THEN Fail ELSE
    Ok([ pad2                   |-> pad2.value,
         nrResponseHeaderMeComp |-> nrResponseHeaderMeComp.value,
         quoteId                |-> quoteId.value,
         quoteResponseId        |-> quoteResponseId.value,
         marketSegmentId        |-> marketSegmentId.value,
         pad3                   |-> pad3.value,
         quoteEntryAckGrpComp   |-> quoteEntryAckGrpComp.value ], quoteEntryAckGrpComp.rest)

ZeroMassQuoteResponse ==
    [ pad2                   |-> [i \in 1 .. 2 |-> 0],
      nrResponseHeaderMeComp |-> ZeroNrResponseHeaderMeComp9,
      quoteId                |-> [i \in 1 .. 8 |-> 0],
      quoteResponseId        |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId        |-> [i \in 1 .. 4 |-> 0],
      pad3                   |-> [i \in 1 .. 3 |-> 0],
      quoteEntryAckGrpComp   |-> << >> ]

(* Mass Quote Response at zero, then each field in turn at the values it is checked at *)
CheckedMassQuoteResponse ==
    { ZeroMassQuoteResponse }
        \cup { [ZeroMassQuoteResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.nrResponseHeaderMeComp = one] : one \in CheckedNrResponseHeaderMeComp9 }
        \cup { [ZeroMassQuoteResponse EXCEPT !.quoteId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.quoteResponseId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.pad3 = one] : one \in Sample(3) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.quoteEntryAckGrpComp = one] : one \in SampleLists(OneQuoteEntryAckGrpComp) }

(***************************************************************************)
(* Nr Response Header Me Comp: 56 bytes                                    *)
(***************************************************************************)

NrResponseHeaderMeComp10 ==
    [ requestTime     : Sample(8),
      requestOut      : Sample(8),
      trdRegTsTimeIn  : Sample(8),
      trdRegTsTimeOut : Sample(8),
      responseIn      : Sample(8),
      sendingTime     : Sample(8),
      msgSeqNum       : Sample(4),
      lastFragment    : Sample(1),
      pad3            : Sample(3) ]

EncodeNrResponseHeaderMeComp10(message) ==
    message.requestTime
        \o message.requestOut
        \o message.trdRegTsTimeIn
        \o message.trdRegTsTimeOut
        \o message.responseIn
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.lastFragment
        \o message.pad3

DecodeNrResponseHeaderMeComp10(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET requestOut == ReadBytes(requestTime.rest, 8) IN IF ~requestOut.ok THEN Fail ELSE
    LET trdRegTsTimeIn == ReadBytes(requestOut.rest, 8) IN IF ~trdRegTsTimeIn.ok THEN Fail ELSE
    LET trdRegTsTimeOut == ReadBytes(trdRegTsTimeIn.rest, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET responseIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~responseIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(responseIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(msgSeqNum.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ requestTime     |-> requestTime.value,
         requestOut      |-> requestOut.value,
         trdRegTsTimeIn  |-> trdRegTsTimeIn.value,
         trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         responseIn      |-> responseIn.value,
         sendingTime     |-> sendingTime.value,
         msgSeqNum       |-> msgSeqNum.value,
         lastFragment    |-> lastFragment.value,
         pad3            |-> pad3.value ], pad3.rest)

ZeroNrResponseHeaderMeComp10 ==
    [ requestTime     |-> [i \in 1 .. 8 |-> 0],
      requestOut      |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeIn  |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      responseIn      |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum       |-> [i \in 1 .. 4 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad3            |-> [i \in 1 .. 3 |-> 0] ]

(* Nr Response Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedNrResponseHeaderMeComp10 ==
    { ZeroNrResponseHeaderMeComp10 }
        \cup { [ZeroNrResponseHeaderMeComp10 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp10 EXCEPT !.requestOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp10 EXCEPT !.trdRegTsTimeIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp10 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp10 EXCEPT !.responseIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp10 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp10 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroNrResponseHeaderMeComp10 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroNrResponseHeaderMeComp10 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Modify Order Nr Response: 122 bytes                                     *)
(***************************************************************************)

ModifyOrderNrResponse ==
    [ pad2                   : Sample(2),
      nrResponseHeaderMeComp : NrResponseHeaderMeComp10,
      orderId                : Sample(8),
      clOrdId                : Sample(8),
      origClOrdId            : Sample(8),
      securityId             : Sample(8),
      execId                 : Sample(8),
      leavesQty              : Sample(4),
      cumQty                 : Sample(4),
      cxlQty                 : Sample(4),
      ordStatus              : Sample(1),
      execType               : Sample(1),
      execRestatementReason  : Sample(2),
      crossed                : Sample(1),
      productComplex         : Sample(1),
      triggered              : Sample(1),
      pad5                   : Sample(5) ]

EncodeModifyOrderNrResponse(message) ==
    message.pad2
        \o EncodeNrResponseHeaderMeComp10(message.nrResponseHeaderMeComp)
        \o message.orderId
        \o message.clOrdId
        \o message.origClOrdId
        \o message.securityId
        \o message.execId
        \o message.leavesQty
        \o message.cumQty
        \o message.cxlQty
        \o message.ordStatus
        \o message.execType
        \o message.execRestatementReason
        \o message.crossed
        \o message.productComplex
        \o message.triggered
        \o message.pad5

DecodeModifyOrderNrResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET nrResponseHeaderMeComp == DecodeNrResponseHeaderMeComp10(pad2.rest) IN IF ~nrResponseHeaderMeComp.ok THEN Fail ELSE
    LET orderId == ReadBytes(nrResponseHeaderMeComp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(orderId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET securityId == ReadBytes(origClOrdId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET execId == ReadBytes(securityId.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(execId.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(leavesQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET cxlQty == ReadBytes(cumQty.rest, 4) IN IF ~cxlQty.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(cxlQty.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET execType == ReadBytes(ordStatus.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET execRestatementReason == ReadBytes(execType.rest, 2) IN IF ~execRestatementReason.ok THEN Fail ELSE
    LET crossed == ReadBytes(execRestatementReason.rest, 1) IN IF ~crossed.ok THEN Fail ELSE
    LET productComplex == ReadBytes(crossed.rest, 1) IN IF ~productComplex.ok THEN Fail ELSE
    LET triggered == ReadBytes(productComplex.rest, 1) IN IF ~triggered.ok THEN Fail ELSE
    LET pad5 == ReadBytes(triggered.rest, 5) IN IF ~pad5.ok THEN Fail ELSE
    Ok([ pad2                   |-> pad2.value,
         nrResponseHeaderMeComp |-> nrResponseHeaderMeComp.value,
         orderId                |-> orderId.value,
         clOrdId                |-> clOrdId.value,
         origClOrdId            |-> origClOrdId.value,
         securityId             |-> securityId.value,
         execId                 |-> execId.value,
         leavesQty              |-> leavesQty.value,
         cumQty                 |-> cumQty.value,
         cxlQty                 |-> cxlQty.value,
         ordStatus              |-> ordStatus.value,
         execType               |-> execType.value,
         execRestatementReason  |-> execRestatementReason.value,
         crossed                |-> crossed.value,
         productComplex         |-> productComplex.value,
         triggered              |-> triggered.value,
         pad5                   |-> pad5.value ], pad5.rest)

ZeroModifyOrderNrResponse ==
    [ pad2                   |-> [i \in 1 .. 2 |-> 0],
      nrResponseHeaderMeComp |-> ZeroNrResponseHeaderMeComp10,
      orderId                |-> [i \in 1 .. 8 |-> 0],
      clOrdId                |-> [i \in 1 .. 8 |-> 0],
      origClOrdId            |-> [i \in 1 .. 8 |-> 0],
      securityId             |-> [i \in 1 .. 8 |-> 0],
      execId                 |-> [i \in 1 .. 8 |-> 0],
      leavesQty              |-> [i \in 1 .. 4 |-> 0],
      cumQty                 |-> [i \in 1 .. 4 |-> 0],
      cxlQty                 |-> [i \in 1 .. 4 |-> 0],
      ordStatus              |-> [i \in 1 .. 1 |-> 0],
      execType               |-> [i \in 1 .. 1 |-> 0],
      execRestatementReason  |-> [i \in 1 .. 2 |-> 0],
      crossed                |-> [i \in 1 .. 1 |-> 0],
      productComplex         |-> [i \in 1 .. 1 |-> 0],
      triggered              |-> [i \in 1 .. 1 |-> 0],
      pad5                   |-> [i \in 1 .. 5 |-> 0] ]

(* Modify Order Nr Response at zero, then each field in turn at the values it is checked at *)
CheckedModifyOrderNrResponse ==
    { ZeroModifyOrderNrResponse }
        \cup { [ZeroModifyOrderNrResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroModifyOrderNrResponse EXCEPT !.nrResponseHeaderMeComp = one] : one \in CheckedNrResponseHeaderMeComp10 }
        \cup { [ZeroModifyOrderNrResponse EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderNrResponse EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderNrResponse EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderNrResponse EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderNrResponse EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderNrResponse EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderNrResponse EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderNrResponse EXCEPT !.cxlQty = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderNrResponse EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderNrResponse EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderNrResponse EXCEPT !.execRestatementReason = one] : one \in Sample(2) }
        \cup { [ZeroModifyOrderNrResponse EXCEPT !.crossed = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderNrResponse EXCEPT !.productComplex = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderNrResponse EXCEPT !.triggered = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderNrResponse EXCEPT !.pad5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Response Header Me Comp: 72 bytes                                       *)
(***************************************************************************)

ResponseHeaderMeComp3 ==
    [ requestTime     : Sample(8),
      requestOut      : Sample(8),
      trdRegTsTimeIn  : Sample(8),
      trdRegTsTimeOut : Sample(8),
      responseIn      : Sample(8),
      sendingTime     : Sample(8),
      msgSeqNum       : Sample(4),
      partitionId     : Sample(2),
      applId          : Sample(1),
      applMsgId       : Sample(16),
      lastFragment    : Sample(1) ]

EncodeResponseHeaderMeComp3(message) ==
    message.requestTime
        \o message.requestOut
        \o message.trdRegTsTimeIn
        \o message.trdRegTsTimeOut
        \o message.responseIn
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.partitionId
        \o message.applId
        \o message.applMsgId
        \o message.lastFragment

DecodeResponseHeaderMeComp3(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET requestOut == ReadBytes(requestTime.rest, 8) IN IF ~requestOut.ok THEN Fail ELSE
    LET trdRegTsTimeIn == ReadBytes(requestOut.rest, 8) IN IF ~trdRegTsTimeIn.ok THEN Fail ELSE
    LET trdRegTsTimeOut == ReadBytes(trdRegTsTimeIn.rest, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET responseIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~responseIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(responseIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET partitionId == ReadBytes(msgSeqNum.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applId == ReadBytes(partitionId.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET applMsgId == ReadBytes(applId.rest, 16) IN IF ~applMsgId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applMsgId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    Ok([ requestTime     |-> requestTime.value,
         requestOut      |-> requestOut.value,
         trdRegTsTimeIn  |-> trdRegTsTimeIn.value,
         trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         responseIn      |-> responseIn.value,
         sendingTime     |-> sendingTime.value,
         msgSeqNum       |-> msgSeqNum.value,
         partitionId     |-> partitionId.value,
         applId          |-> applId.value,
         applMsgId       |-> applMsgId.value,
         lastFragment    |-> lastFragment.value ], lastFragment.rest)

ZeroResponseHeaderMeComp3 ==
    [ requestTime     |-> [i \in 1 .. 8 |-> 0],
      requestOut      |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeIn  |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      responseIn      |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum       |-> [i \in 1 .. 4 |-> 0],
      partitionId     |-> [i \in 1 .. 2 |-> 0],
      applId          |-> [i \in 1 .. 1 |-> 0],
      applMsgId       |-> [i \in 1 .. 16 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0] ]

(* Response Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderMeComp3 ==
    { ZeroResponseHeaderMeComp3 }
        \cup { [ZeroResponseHeaderMeComp3 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp3 EXCEPT !.requestOut = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp3 EXCEPT !.trdRegTsTimeIn = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp3 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp3 EXCEPT !.responseIn = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp3 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp3 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderMeComp3 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroResponseHeaderMeComp3 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroResponseHeaderMeComp3 EXCEPT !.applMsgId = one] : one \in Sample(16) }
        \cup { [ZeroResponseHeaderMeComp3 EXCEPT !.lastFragment = one] : one \in Sample(1) }

(***************************************************************************)
(* Modify Order Response: 146 bytes                                        *)
(***************************************************************************)

ModifyOrderResponse ==
    [ pad2                  : Sample(2),
      responseHeaderMeComp  : ResponseHeaderMeComp3,
      orderId               : Sample(8),
      clOrdId               : Sample(8),
      origClOrdId           : Sample(8),
      securityId            : Sample(8),
      execId                : Sample(8),
      trdRegTsTimePriority  : Sample(8),
      leavesQty             : Sample(4),
      cumQty                : Sample(4),
      cxlQty                : Sample(4),
      ordStatus             : Sample(1),
      execType              : Sample(1),
      execRestatementReason : Sample(2),
      crossed               : Sample(1),
      productComplex        : Sample(1),
      triggered             : Sample(1),
      pad5                  : Sample(5) ]

EncodeModifyOrderResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderMeComp3(message.responseHeaderMeComp)
        \o message.orderId
        \o message.clOrdId
        \o message.origClOrdId
        \o message.securityId
        \o message.execId
        \o message.trdRegTsTimePriority
        \o message.leavesQty
        \o message.cumQty
        \o message.cxlQty
        \o message.ordStatus
        \o message.execType
        \o message.execRestatementReason
        \o message.crossed
        \o message.productComplex
        \o message.triggered
        \o message.pad5

DecodeModifyOrderResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderMeComp == DecodeResponseHeaderMeComp3(pad2.rest) IN IF ~responseHeaderMeComp.ok THEN Fail ELSE
    LET orderId == ReadBytes(responseHeaderMeComp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(orderId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET securityId == ReadBytes(origClOrdId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET execId == ReadBytes(securityId.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET trdRegTsTimePriority == ReadBytes(execId.rest, 8) IN IF ~trdRegTsTimePriority.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(trdRegTsTimePriority.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(leavesQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET cxlQty == ReadBytes(cumQty.rest, 4) IN IF ~cxlQty.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(cxlQty.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET execType == ReadBytes(ordStatus.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET execRestatementReason == ReadBytes(execType.rest, 2) IN IF ~execRestatementReason.ok THEN Fail ELSE
    LET crossed == ReadBytes(execRestatementReason.rest, 1) IN IF ~crossed.ok THEN Fail ELSE
    LET productComplex == ReadBytes(crossed.rest, 1) IN IF ~productComplex.ok THEN Fail ELSE
    LET triggered == ReadBytes(productComplex.rest, 1) IN IF ~triggered.ok THEN Fail ELSE
    LET pad5 == ReadBytes(triggered.rest, 5) IN IF ~pad5.ok THEN Fail ELSE
    Ok([ pad2                  |-> pad2.value,
         responseHeaderMeComp  |-> responseHeaderMeComp.value,
         orderId               |-> orderId.value,
         clOrdId               |-> clOrdId.value,
         origClOrdId           |-> origClOrdId.value,
         securityId            |-> securityId.value,
         execId                |-> execId.value,
         trdRegTsTimePriority  |-> trdRegTsTimePriority.value,
         leavesQty             |-> leavesQty.value,
         cumQty                |-> cumQty.value,
         cxlQty                |-> cxlQty.value,
         ordStatus             |-> ordStatus.value,
         execType              |-> execType.value,
         execRestatementReason |-> execRestatementReason.value,
         crossed               |-> crossed.value,
         productComplex        |-> productComplex.value,
         triggered             |-> triggered.value,
         pad5                  |-> pad5.value ], pad5.rest)

ZeroModifyOrderResponse ==
    [ pad2                  |-> [i \in 1 .. 2 |-> 0],
      responseHeaderMeComp  |-> ZeroResponseHeaderMeComp3,
      orderId               |-> [i \in 1 .. 8 |-> 0],
      clOrdId               |-> [i \in 1 .. 8 |-> 0],
      origClOrdId           |-> [i \in 1 .. 8 |-> 0],
      securityId            |-> [i \in 1 .. 8 |-> 0],
      execId                |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimePriority  |-> [i \in 1 .. 8 |-> 0],
      leavesQty             |-> [i \in 1 .. 4 |-> 0],
      cumQty                |-> [i \in 1 .. 4 |-> 0],
      cxlQty                |-> [i \in 1 .. 4 |-> 0],
      ordStatus             |-> [i \in 1 .. 1 |-> 0],
      execType              |-> [i \in 1 .. 1 |-> 0],
      execRestatementReason |-> [i \in 1 .. 2 |-> 0],
      crossed               |-> [i \in 1 .. 1 |-> 0],
      productComplex        |-> [i \in 1 .. 1 |-> 0],
      triggered             |-> [i \in 1 .. 1 |-> 0],
      pad5                  |-> [i \in 1 .. 5 |-> 0] ]

(* Modify Order Response at zero, then each field in turn at the values it is checked at *)
CheckedModifyOrderResponse ==
    { ZeroModifyOrderResponse }
        \cup { [ZeroModifyOrderResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroModifyOrderResponse EXCEPT !.responseHeaderMeComp = one] : one \in CheckedResponseHeaderMeComp3 }
        \cup { [ZeroModifyOrderResponse EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderResponse EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderResponse EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderResponse EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderResponse EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderResponse EXCEPT !.trdRegTsTimePriority = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderResponse EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderResponse EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderResponse EXCEPT !.cxlQty = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderResponse EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderResponse EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderResponse EXCEPT !.execRestatementReason = one] : one \in Sample(2) }
        \cup { [ZeroModifyOrderResponse EXCEPT !.crossed = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderResponse EXCEPT !.productComplex = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderResponse EXCEPT !.triggered = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderResponse EXCEPT !.pad5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Nr Response Header Me Comp: 56 bytes                                    *)
(***************************************************************************)

NrResponseHeaderMeComp11 ==
    [ requestTime     : Sample(8),
      requestOut      : Sample(8),
      trdRegTsTimeIn  : Sample(8),
      trdRegTsTimeOut : Sample(8),
      responseIn      : Sample(8),
      sendingTime     : Sample(8),
      msgSeqNum       : Sample(4),
      lastFragment    : Sample(1),
      pad3            : Sample(3) ]

EncodeNrResponseHeaderMeComp11(message) ==
    message.requestTime
        \o message.requestOut
        \o message.trdRegTsTimeIn
        \o message.trdRegTsTimeOut
        \o message.responseIn
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.lastFragment
        \o message.pad3

DecodeNrResponseHeaderMeComp11(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET requestOut == ReadBytes(requestTime.rest, 8) IN IF ~requestOut.ok THEN Fail ELSE
    LET trdRegTsTimeIn == ReadBytes(requestOut.rest, 8) IN IF ~trdRegTsTimeIn.ok THEN Fail ELSE
    LET trdRegTsTimeOut == ReadBytes(trdRegTsTimeIn.rest, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET responseIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~responseIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(responseIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(msgSeqNum.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ requestTime     |-> requestTime.value,
         requestOut      |-> requestOut.value,
         trdRegTsTimeIn  |-> trdRegTsTimeIn.value,
         trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         responseIn      |-> responseIn.value,
         sendingTime     |-> sendingTime.value,
         msgSeqNum       |-> msgSeqNum.value,
         lastFragment    |-> lastFragment.value,
         pad3            |-> pad3.value ], pad3.rest)

ZeroNrResponseHeaderMeComp11 ==
    [ requestTime     |-> [i \in 1 .. 8 |-> 0],
      requestOut      |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeIn  |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      responseIn      |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum       |-> [i \in 1 .. 4 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad3            |-> [i \in 1 .. 3 |-> 0] ]

(* Nr Response Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedNrResponseHeaderMeComp11 ==
    { ZeroNrResponseHeaderMeComp11 }
        \cup { [ZeroNrResponseHeaderMeComp11 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp11 EXCEPT !.requestOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp11 EXCEPT !.trdRegTsTimeIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp11 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp11 EXCEPT !.responseIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp11 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp11 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroNrResponseHeaderMeComp11 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroNrResponseHeaderMeComp11 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* New Order Nr Response: 98 bytes                                         *)
(***************************************************************************)

NewOrderNrResponse ==
    [ pad2                   : Sample(2),
      nrResponseHeaderMeComp : NrResponseHeaderMeComp11,
      orderId                : Sample(8),
      clOrdId                : Sample(8),
      securityId             : Sample(8),
      execId                 : Sample(8),
      ordStatus              : Sample(1),
      execType               : Sample(1),
      execRestatementReason  : Sample(2),
      crossed                : Sample(1),
      productComplex         : Sample(1),
      triggered              : Sample(1),
      pad1                   : Sample(1) ]

EncodeNewOrderNrResponse(message) ==
    message.pad2
        \o EncodeNrResponseHeaderMeComp11(message.nrResponseHeaderMeComp)
        \o message.orderId
        \o message.clOrdId
        \o message.securityId
        \o message.execId
        \o message.ordStatus
        \o message.execType
        \o message.execRestatementReason
        \o message.crossed
        \o message.productComplex
        \o message.triggered
        \o message.pad1

DecodeNewOrderNrResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET nrResponseHeaderMeComp == DecodeNrResponseHeaderMeComp11(pad2.rest) IN IF ~nrResponseHeaderMeComp.ok THEN Fail ELSE
    LET orderId == ReadBytes(nrResponseHeaderMeComp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(orderId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET securityId == ReadBytes(clOrdId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET execId == ReadBytes(securityId.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(execId.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET execType == ReadBytes(ordStatus.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET execRestatementReason == ReadBytes(execType.rest, 2) IN IF ~execRestatementReason.ok THEN Fail ELSE
    LET crossed == ReadBytes(execRestatementReason.rest, 1) IN IF ~crossed.ok THEN Fail ELSE
    LET productComplex == ReadBytes(crossed.rest, 1) IN IF ~productComplex.ok THEN Fail ELSE
    LET triggered == ReadBytes(productComplex.rest, 1) IN IF ~triggered.ok THEN Fail ELSE
    LET pad1 == ReadBytes(triggered.rest, 1) IN IF ~pad1.ok THEN Fail ELSE
    Ok([ pad2                   |-> pad2.value,
         nrResponseHeaderMeComp |-> nrResponseHeaderMeComp.value,
         orderId                |-> orderId.value,
         clOrdId                |-> clOrdId.value,
         securityId             |-> securityId.value,
         execId                 |-> execId.value,
         ordStatus              |-> ordStatus.value,
         execType               |-> execType.value,
         execRestatementReason  |-> execRestatementReason.value,
         crossed                |-> crossed.value,
         productComplex         |-> productComplex.value,
         triggered              |-> triggered.value,
         pad1                   |-> pad1.value ], pad1.rest)

ZeroNewOrderNrResponse ==
    [ pad2                   |-> [i \in 1 .. 2 |-> 0],
      nrResponseHeaderMeComp |-> ZeroNrResponseHeaderMeComp11,
      orderId                |-> [i \in 1 .. 8 |-> 0],
      clOrdId                |-> [i \in 1 .. 8 |-> 0],
      securityId             |-> [i \in 1 .. 8 |-> 0],
      execId                 |-> [i \in 1 .. 8 |-> 0],
      ordStatus              |-> [i \in 1 .. 1 |-> 0],
      execType               |-> [i \in 1 .. 1 |-> 0],
      execRestatementReason  |-> [i \in 1 .. 2 |-> 0],
      crossed                |-> [i \in 1 .. 1 |-> 0],
      productComplex         |-> [i \in 1 .. 1 |-> 0],
      triggered              |-> [i \in 1 .. 1 |-> 0],
      pad1                   |-> [i \in 1 .. 1 |-> 0] ]

(* New Order Nr Response at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderNrResponse ==
    { ZeroNewOrderNrResponse }
        \cup { [ZeroNewOrderNrResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderNrResponse EXCEPT !.nrResponseHeaderMeComp = one] : one \in CheckedNrResponseHeaderMeComp11 }
        \cup { [ZeroNewOrderNrResponse EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderNrResponse EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderNrResponse EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderNrResponse EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderNrResponse EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderNrResponse EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderNrResponse EXCEPT !.execRestatementReason = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderNrResponse EXCEPT !.crossed = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderNrResponse EXCEPT !.productComplex = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderNrResponse EXCEPT !.triggered = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderNrResponse EXCEPT !.pad1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Response Header Me Comp: 72 bytes                                       *)
(***************************************************************************)

ResponseHeaderMeComp4 ==
    [ requestTime     : Sample(8),
      requestOut      : Sample(8),
      trdRegTsTimeIn  : Sample(8),
      trdRegTsTimeOut : Sample(8),
      responseIn      : Sample(8),
      sendingTime     : Sample(8),
      msgSeqNum       : Sample(4),
      partitionId     : Sample(2),
      applId          : Sample(1),
      applMsgId       : Sample(16),
      lastFragment    : Sample(1) ]

EncodeResponseHeaderMeComp4(message) ==
    message.requestTime
        \o message.requestOut
        \o message.trdRegTsTimeIn
        \o message.trdRegTsTimeOut
        \o message.responseIn
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.partitionId
        \o message.applId
        \o message.applMsgId
        \o message.lastFragment

DecodeResponseHeaderMeComp4(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET requestOut == ReadBytes(requestTime.rest, 8) IN IF ~requestOut.ok THEN Fail ELSE
    LET trdRegTsTimeIn == ReadBytes(requestOut.rest, 8) IN IF ~trdRegTsTimeIn.ok THEN Fail ELSE
    LET trdRegTsTimeOut == ReadBytes(trdRegTsTimeIn.rest, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET responseIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~responseIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(responseIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET partitionId == ReadBytes(msgSeqNum.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applId == ReadBytes(partitionId.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET applMsgId == ReadBytes(applId.rest, 16) IN IF ~applMsgId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applMsgId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    Ok([ requestTime     |-> requestTime.value,
         requestOut      |-> requestOut.value,
         trdRegTsTimeIn  |-> trdRegTsTimeIn.value,
         trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         responseIn      |-> responseIn.value,
         sendingTime     |-> sendingTime.value,
         msgSeqNum       |-> msgSeqNum.value,
         partitionId     |-> partitionId.value,
         applId          |-> applId.value,
         applMsgId       |-> applMsgId.value,
         lastFragment    |-> lastFragment.value ], lastFragment.rest)

ZeroResponseHeaderMeComp4 ==
    [ requestTime     |-> [i \in 1 .. 8 |-> 0],
      requestOut      |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeIn  |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      responseIn      |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum       |-> [i \in 1 .. 4 |-> 0],
      partitionId     |-> [i \in 1 .. 2 |-> 0],
      applId          |-> [i \in 1 .. 1 |-> 0],
      applMsgId       |-> [i \in 1 .. 16 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0] ]

(* Response Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderMeComp4 ==
    { ZeroResponseHeaderMeComp4 }
        \cup { [ZeroResponseHeaderMeComp4 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp4 EXCEPT !.requestOut = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp4 EXCEPT !.trdRegTsTimeIn = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp4 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp4 EXCEPT !.responseIn = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp4 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp4 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderMeComp4 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroResponseHeaderMeComp4 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroResponseHeaderMeComp4 EXCEPT !.applMsgId = one] : one \in Sample(16) }
        \cup { [ZeroResponseHeaderMeComp4 EXCEPT !.lastFragment = one] : one \in Sample(1) }

(***************************************************************************)
(* New Order Response: 130 bytes                                           *)
(***************************************************************************)

NewOrderResponse ==
    [ pad2                  : Sample(2),
      responseHeaderMeComp  : ResponseHeaderMeComp4,
      orderId               : Sample(8),
      clOrdId               : Sample(8),
      securityId            : Sample(8),
      execId                : Sample(8),
      trdRegTsEntryTime     : Sample(8),
      trdRegTsTimePriority  : Sample(8),
      ordStatus             : Sample(1),
      execType              : Sample(1),
      execRestatementReason : Sample(2),
      crossed               : Sample(1),
      productComplex        : Sample(1),
      triggered             : Sample(1),
      pad1                  : Sample(1) ]

EncodeNewOrderResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderMeComp4(message.responseHeaderMeComp)
        \o message.orderId
        \o message.clOrdId
        \o message.securityId
        \o message.execId
        \o message.trdRegTsEntryTime
        \o message.trdRegTsTimePriority
        \o message.ordStatus
        \o message.execType
        \o message.execRestatementReason
        \o message.crossed
        \o message.productComplex
        \o message.triggered
        \o message.pad1

DecodeNewOrderResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderMeComp == DecodeResponseHeaderMeComp4(pad2.rest) IN IF ~responseHeaderMeComp.ok THEN Fail ELSE
    LET orderId == ReadBytes(responseHeaderMeComp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(orderId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET securityId == ReadBytes(clOrdId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET execId == ReadBytes(securityId.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET trdRegTsEntryTime == ReadBytes(execId.rest, 8) IN IF ~trdRegTsEntryTime.ok THEN Fail ELSE
    LET trdRegTsTimePriority == ReadBytes(trdRegTsEntryTime.rest, 8) IN IF ~trdRegTsTimePriority.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(trdRegTsTimePriority.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET execType == ReadBytes(ordStatus.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET execRestatementReason == ReadBytes(execType.rest, 2) IN IF ~execRestatementReason.ok THEN Fail ELSE
    LET crossed == ReadBytes(execRestatementReason.rest, 1) IN IF ~crossed.ok THEN Fail ELSE
    LET productComplex == ReadBytes(crossed.rest, 1) IN IF ~productComplex.ok THEN Fail ELSE
    LET triggered == ReadBytes(productComplex.rest, 1) IN IF ~triggered.ok THEN Fail ELSE
    LET pad1 == ReadBytes(triggered.rest, 1) IN IF ~pad1.ok THEN Fail ELSE
    Ok([ pad2                  |-> pad2.value,
         responseHeaderMeComp  |-> responseHeaderMeComp.value,
         orderId               |-> orderId.value,
         clOrdId               |-> clOrdId.value,
         securityId            |-> securityId.value,
         execId                |-> execId.value,
         trdRegTsEntryTime     |-> trdRegTsEntryTime.value,
         trdRegTsTimePriority  |-> trdRegTsTimePriority.value,
         ordStatus             |-> ordStatus.value,
         execType              |-> execType.value,
         execRestatementReason |-> execRestatementReason.value,
         crossed               |-> crossed.value,
         productComplex        |-> productComplex.value,
         triggered             |-> triggered.value,
         pad1                  |-> pad1.value ], pad1.rest)

ZeroNewOrderResponse ==
    [ pad2                  |-> [i \in 1 .. 2 |-> 0],
      responseHeaderMeComp  |-> ZeroResponseHeaderMeComp4,
      orderId               |-> [i \in 1 .. 8 |-> 0],
      clOrdId               |-> [i \in 1 .. 8 |-> 0],
      securityId            |-> [i \in 1 .. 8 |-> 0],
      execId                |-> [i \in 1 .. 8 |-> 0],
      trdRegTsEntryTime     |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimePriority  |-> [i \in 1 .. 8 |-> 0],
      ordStatus             |-> [i \in 1 .. 1 |-> 0],
      execType              |-> [i \in 1 .. 1 |-> 0],
      execRestatementReason |-> [i \in 1 .. 2 |-> 0],
      crossed               |-> [i \in 1 .. 1 |-> 0],
      productComplex        |-> [i \in 1 .. 1 |-> 0],
      triggered             |-> [i \in 1 .. 1 |-> 0],
      pad1                  |-> [i \in 1 .. 1 |-> 0] ]

(* New Order Response at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderResponse ==
    { ZeroNewOrderResponse }
        \cup { [ZeroNewOrderResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderResponse EXCEPT !.responseHeaderMeComp = one] : one \in CheckedResponseHeaderMeComp4 }
        \cup { [ZeroNewOrderResponse EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderResponse EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderResponse EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderResponse EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderResponse EXCEPT !.trdRegTsEntryTime = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderResponse EXCEPT !.trdRegTsTimePriority = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderResponse EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderResponse EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderResponse EXCEPT !.execRestatementReason = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderResponse EXCEPT !.crossed = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderResponse EXCEPT !.productComplex = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderResponse EXCEPT !.triggered = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderResponse EXCEPT !.pad1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp2 ==
    [ sendingTime    : Sample(8),
      applSeqNum     : Sample(8),
      applSubId      : Sample(4),
      partitionId    : Sample(2),
      applResendFlag : Sample(1),
      applId         : Sample(1),
      lastFragment   : Sample(1),
      pad7           : Sample(7) ]

EncodeRbcHeaderComp2(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.applSubId
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderComp2(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET applSubId == ReadBytes(applSeqNum.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ sendingTime    |-> sendingTime.value,
         applSeqNum     |-> applSeqNum.value,
         applSubId      |-> applSubId.value,
         partitionId    |-> partitionId.value,
         applResendFlag |-> applResendFlag.value,
         applId         |-> applId.value,
         lastFragment   |-> lastFragment.value,
         pad7           |-> pad7.value ], pad7.rest)

ZeroRbcHeaderComp2 ==
    [ sendingTime    |-> [i \in 1 .. 8 |-> 0],
      applSeqNum     |-> [i \in 1 .. 8 |-> 0],
      applSubId      |-> [i \in 1 .. 4 |-> 0],
      partitionId    |-> [i \in 1 .. 2 |-> 0],
      applResendFlag |-> [i \in 1 .. 1 |-> 0],
      applId         |-> [i \in 1 .. 1 |-> 0],
      lastFragment   |-> [i \in 1 .. 1 |-> 0],
      pad7           |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp2 ==
    { ZeroRbcHeaderComp2 }
        \cup { [ZeroRbcHeaderComp2 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp2 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp2 EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp2 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp2 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp2 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp2 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp2 EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* News Broadcast                                                          *)
(***************************************************************************)

NewsBroadcast ==
    [ pad2             : Sample(2),
      rbcHeaderComp    : RbcHeaderComp2,
      origTime         : Sample(8),
      headline         : Sample(256),
      pad6             : Sample(6),
      varText          : SampleBytes,
      alignmentPadding : SampleBytes ]

EncodeNewsBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderComp2(message.rbcHeaderComp)
        \o message.origTime
        \o EncodeUIntLE(Len(message.varText), 2)
        \o message.headline
        \o message.pad6
        \o message.varText
        \o message.alignmentPadding

DecodeNewsBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp2(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET origTime == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~origTime.ok THEN Fail ELSE
    LET varTextLen == ReadUIntLE(origTime.rest, 2) IN IF ~varTextLen.ok THEN Fail ELSE
    LET headline == ReadBytes(varTextLen.rest, 256) IN IF ~headline.ok THEN Fail ELSE
    LET pad6 == ReadBytes(headline.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    LET varText == ReadBytes(pad6.rest, varTextLen.value) IN IF ~varText.ok THEN Fail ELSE
    LET alignmentPadding == Ok(varText.rest, << >>) IN IF ~alignmentPadding.ok THEN Fail ELSE
    Ok([ pad2             |-> pad2.value,
         rbcHeaderComp    |-> rbcHeaderComp.value,
         origTime         |-> origTime.value,
         headline         |-> headline.value,
         pad6             |-> pad6.value,
         varText          |-> varText.value,
         alignmentPadding |-> alignmentPadding.value ], alignmentPadding.rest)

ZeroNewsBroadcast ==
    [ pad2             |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp    |-> ZeroRbcHeaderComp2,
      origTime         |-> [i \in 1 .. 8 |-> 0],
      headline         |-> [i \in 1 .. 256 |-> 0],
      pad6             |-> [i \in 1 .. 6 |-> 0],
      varText          |-> << >>,
      alignmentPadding |-> << >> ]

(* News Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedNewsBroadcast ==
    { ZeroNewsBroadcast }
        \cup { [ZeroNewsBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroNewsBroadcast EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp2 }
        \cup { [ZeroNewsBroadcast EXCEPT !.origTime = one] : one \in Sample(8) }
        \cup { [ZeroNewsBroadcast EXCEPT !.headline = one] : one \in Sample(256) }
        \cup { [ZeroNewsBroadcast EXCEPT !.pad6 = one] : one \in Sample(6) }
        \cup { [ZeroNewsBroadcast EXCEPT !.varText = one] : one \in SampleBytes }
        \cup { [ZeroNewsBroadcast EXCEPT !.alignmentPadding = one] : one \in SampleBytes }

(***************************************************************************)
(* Rbc Header Me Comp: 56 bytes                                            *)
(***************************************************************************)

RbcHeaderMeComp5 ==
    [ trdRegTsTimeOut : Sample(8),
      notificationIn  : Sample(8),
      sendingTime     : Sample(8),
      applSubId       : Sample(4),
      partitionId     : Sample(2),
      applMsgId       : Sample(16),
      applId          : Sample(1),
      applResendFlag  : Sample(1),
      lastFragment    : Sample(1),
      pad7            : Sample(7) ]

EncodeRbcHeaderMeComp5(message) ==
    message.trdRegTsTimeOut
        \o message.notificationIn
        \o message.sendingTime
        \o message.applSubId
        \o message.partitionId
        \o message.applMsgId
        \o message.applId
        \o message.applResendFlag
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderMeComp5(bytes) ==
    LET trdRegTsTimeOut == ReadBytes(bytes, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET notificationIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~notificationIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(notificationIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSubId == ReadBytes(sendingTime.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applMsgId == ReadBytes(partitionId.rest, 16) IN IF ~applMsgId.ok THEN Fail ELSE
    LET applId == ReadBytes(applMsgId.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(applId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applResendFlag.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         notificationIn  |-> notificationIn.value,
         sendingTime     |-> sendingTime.value,
         applSubId       |-> applSubId.value,
         partitionId     |-> partitionId.value,
         applMsgId       |-> applMsgId.value,
         applId          |-> applId.value,
         applResendFlag  |-> applResendFlag.value,
         lastFragment    |-> lastFragment.value,
         pad7            |-> pad7.value ], pad7.rest)

ZeroRbcHeaderMeComp5 ==
    [ trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      notificationIn  |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      applSubId       |-> [i \in 1 .. 4 |-> 0],
      partitionId     |-> [i \in 1 .. 2 |-> 0],
      applMsgId       |-> [i \in 1 .. 16 |-> 0],
      applId          |-> [i \in 1 .. 1 |-> 0],
      applResendFlag  |-> [i \in 1 .. 1 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad7            |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderMeComp5 ==
    { ZeroRbcHeaderMeComp5 }
        \cup { [ZeroRbcHeaderMeComp5 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp5 EXCEPT !.notificationIn = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp5 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp5 EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderMeComp5 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderMeComp5 EXCEPT !.applMsgId = one] : one \in Sample(16) }
        \cup { [ZeroRbcHeaderMeComp5 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp5 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp5 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp5 EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Fills Grp Comp: 24 bytes                                                *)
(***************************************************************************)

FillsGrpComp ==
    [ fillPx           : Sample(8),
      fillQty          : Sample(4),
      fillMatchId      : Sample(4),
      fillExecId       : Sample(4),
      fillLiquidityInd : Sample(1),
      pad3             : Sample(3) ]

EncodeFillsGrpComp(message) ==
    message.fillPx
        \o message.fillQty
        \o message.fillMatchId
        \o message.fillExecId
        \o message.fillLiquidityInd
        \o message.pad3

DecodeFillsGrpComp(bytes) ==
    LET fillPx == ReadBytes(bytes, 8) IN IF ~fillPx.ok THEN Fail ELSE
    LET fillQty == ReadBytes(fillPx.rest, 4) IN IF ~fillQty.ok THEN Fail ELSE
    LET fillMatchId == ReadBytes(fillQty.rest, 4) IN IF ~fillMatchId.ok THEN Fail ELSE
    LET fillExecId == ReadBytes(fillMatchId.rest, 4) IN IF ~fillExecId.ok THEN Fail ELSE
    LET fillLiquidityInd == ReadBytes(fillExecId.rest, 1) IN IF ~fillLiquidityInd.ok THEN Fail ELSE
    LET pad3 == ReadBytes(fillLiquidityInd.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ fillPx           |-> fillPx.value,
         fillQty          |-> fillQty.value,
         fillMatchId      |-> fillMatchId.value,
         fillExecId       |-> fillExecId.value,
         fillLiquidityInd |-> fillLiquidityInd.value,
         pad3             |-> pad3.value ], pad3.rest)

ZeroFillsGrpComp ==
    [ fillPx           |-> [i \in 1 .. 8 |-> 0],
      fillQty          |-> [i \in 1 .. 4 |-> 0],
      fillMatchId      |-> [i \in 1 .. 4 |-> 0],
      fillExecId       |-> [i \in 1 .. 4 |-> 0],
      fillLiquidityInd |-> [i \in 1 .. 1 |-> 0],
      pad3             |-> [i \in 1 .. 3 |-> 0] ]

(* Fills Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedFillsGrpComp ==
    { ZeroFillsGrpComp }
        \cup { [ZeroFillsGrpComp EXCEPT !.fillPx = one] : one \in Sample(8) }
        \cup { [ZeroFillsGrpComp EXCEPT !.fillQty = one] : one \in Sample(4) }
        \cup { [ZeroFillsGrpComp EXCEPT !.fillMatchId = one] : one \in Sample(4) }
        \cup { [ZeroFillsGrpComp EXCEPT !.fillExecId = one] : one \in Sample(4) }
        \cup { [ZeroFillsGrpComp EXCEPT !.fillLiquidityInd = one] : one \in Sample(1) }
        \cup { [ZeroFillsGrpComp EXCEPT !.pad3 = one] : one \in Sample(3) }

(* A run of Fills Grp Comp, written one after another *)
RECURSIVE EncodeFillsGrpCompList(_)
EncodeFillsGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFillsGrpComp(Head(messages)) \o EncodeFillsGrpCompList(Tail(messages))

(* As many Fills Grp Comp as the field that counts them says *)
RECURSIVE ReadFillsGrpCompList(_, _)
ReadFillsGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFillsGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFillsGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Fills Grp Comp of each kind, for the lists that carry them *)
OneFillsGrpComp == { ZeroFillsGrpComp }

(***************************************************************************)
(* Instrmnt Leg Exec Grp Comp: 32 bytes                                    *)
(***************************************************************************)

InstrmntLegExecGrpComp ==
    [ legSecurityId : Sample(8),
      legLastPx     : Sample(8),
      legLastQty    : Sample(4),
      legExecId     : Sample(4),
      legSide       : Sample(1),
      fillRefId     : Sample(1),
      pad6          : Sample(6) ]

EncodeInstrmntLegExecGrpComp(message) ==
    message.legSecurityId
        \o message.legLastPx
        \o message.legLastQty
        \o message.legExecId
        \o message.legSide
        \o message.fillRefId
        \o message.pad6

DecodeInstrmntLegExecGrpComp(bytes) ==
    LET legSecurityId == ReadBytes(bytes, 8) IN IF ~legSecurityId.ok THEN Fail ELSE
    LET legLastPx == ReadBytes(legSecurityId.rest, 8) IN IF ~legLastPx.ok THEN Fail ELSE
    LET legLastQty == ReadBytes(legLastPx.rest, 4) IN IF ~legLastQty.ok THEN Fail ELSE
    LET legExecId == ReadBytes(legLastQty.rest, 4) IN IF ~legExecId.ok THEN Fail ELSE
    LET legSide == ReadBytes(legExecId.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET fillRefId == ReadBytes(legSide.rest, 1) IN IF ~fillRefId.ok THEN Fail ELSE
    LET pad6 == ReadBytes(fillRefId.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ legSecurityId |-> legSecurityId.value,
         legLastPx     |-> legLastPx.value,
         legLastQty    |-> legLastQty.value,
         legExecId     |-> legExecId.value,
         legSide       |-> legSide.value,
         fillRefId     |-> fillRefId.value,
         pad6          |-> pad6.value ], pad6.rest)

ZeroInstrmntLegExecGrpComp ==
    [ legSecurityId |-> [i \in 1 .. 8 |-> 0],
      legLastPx     |-> [i \in 1 .. 8 |-> 0],
      legLastQty    |-> [i \in 1 .. 4 |-> 0],
      legExecId     |-> [i \in 1 .. 4 |-> 0],
      legSide       |-> [i \in 1 .. 1 |-> 0],
      fillRefId     |-> [i \in 1 .. 1 |-> 0],
      pad6          |-> [i \in 1 .. 6 |-> 0] ]

(* Instrmnt Leg Exec Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedInstrmntLegExecGrpComp ==
    { ZeroInstrmntLegExecGrpComp }
        \cup { [ZeroInstrmntLegExecGrpComp EXCEPT !.legSecurityId = one] : one \in Sample(8) }
        \cup { [ZeroInstrmntLegExecGrpComp EXCEPT !.legLastPx = one] : one \in Sample(8) }
        \cup { [ZeroInstrmntLegExecGrpComp EXCEPT !.legLastQty = one] : one \in Sample(4) }
        \cup { [ZeroInstrmntLegExecGrpComp EXCEPT !.legExecId = one] : one \in Sample(4) }
        \cup { [ZeroInstrmntLegExecGrpComp EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroInstrmntLegExecGrpComp EXCEPT !.fillRefId = one] : one \in Sample(1) }
        \cup { [ZeroInstrmntLegExecGrpComp EXCEPT !.pad6 = one] : one \in Sample(6) }

(* A run of Instrmnt Leg Exec Grp Comp, written one after another *)
RECURSIVE EncodeInstrmntLegExecGrpCompList(_)
EncodeInstrmntLegExecGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstrmntLegExecGrpComp(Head(messages)) \o EncodeInstrmntLegExecGrpCompList(Tail(messages))

(* As many Instrmnt Leg Exec Grp Comp as the field that counts them says *)
RECURSIVE ReadInstrmntLegExecGrpCompList(_, _)
ReadInstrmntLegExecGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstrmntLegExecGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstrmntLegExecGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Instrmnt Leg Exec Grp Comp of each kind, for the lists that carry them *)
OneInstrmntLegExecGrpComp == { ZeroInstrmntLegExecGrpComp }

(***************************************************************************)
(* Order Exec Notification                                                 *)
(***************************************************************************)

OrderExecNotification ==
    [ pad2                   : Sample(2),
      rbcHeaderMeComp        : RbcHeaderMeComp5,
      orderId                : Sample(8),
      clOrdId                : Sample(8),
      origClOrdId            : Sample(8),
      securityId             : Sample(8),
      execId                 : Sample(8),
      marketSegmentId        : Sample(4),
      leavesQty              : Sample(4),
      cumQty                 : Sample(4),
      cxlQty                 : Sample(4),
      execRestatementReason  : Sample(2),
      side                   : Sample(1),
      productComplex         : Sample(1),
      ordStatus              : Sample(1),
      execType               : Sample(1),
      triggered              : Sample(1),
      crossed                : Sample(1),
      pad5                   : Sample(5),
      fillsGrpComp           : SampleLists(OneFillsGrpComp),
      instrmntLegExecGrpComp : SampleLists(OneInstrmntLegExecGrpComp) ]

EncodeOrderExecNotification(message) ==
    message.pad2
        \o EncodeRbcHeaderMeComp5(message.rbcHeaderMeComp)
        \o message.orderId
        \o message.clOrdId
        \o message.origClOrdId
        \o message.securityId
        \o message.execId
        \o message.marketSegmentId
        \o message.leavesQty
        \o message.cumQty
        \o message.cxlQty
        \o EncodeUIntLE(Len(message.instrmntLegExecGrpComp), 2)
        \o message.execRestatementReason
        \o message.side
        \o message.productComplex
        \o message.ordStatus
        \o message.execType
        \o message.triggered
        \o message.crossed
        \o EncodeUIntBE(Len(message.fillsGrpComp), 1)
        \o message.pad5
        \o EncodeFillsGrpCompList(message.fillsGrpComp)
        \o EncodeInstrmntLegExecGrpCompList(message.instrmntLegExecGrpComp)

DecodeOrderExecNotification(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderMeComp == DecodeRbcHeaderMeComp5(pad2.rest) IN IF ~rbcHeaderMeComp.ok THEN Fail ELSE
    LET orderId == ReadBytes(rbcHeaderMeComp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(orderId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET securityId == ReadBytes(origClOrdId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET execId == ReadBytes(securityId.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(execId.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(marketSegmentId.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(leavesQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET cxlQty == ReadBytes(cumQty.rest, 4) IN IF ~cxlQty.ok THEN Fail ELSE
    LET noLegExecs == ReadUIntLE(cxlQty.rest, 2) IN IF ~noLegExecs.ok THEN Fail ELSE
    LET execRestatementReason == ReadBytes(noLegExecs.rest, 2) IN IF ~execRestatementReason.ok THEN Fail ELSE
    LET side == ReadBytes(execRestatementReason.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET productComplex == ReadBytes(side.rest, 1) IN IF ~productComplex.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(productComplex.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET execType == ReadBytes(ordStatus.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET triggered == ReadBytes(execType.rest, 1) IN IF ~triggered.ok THEN Fail ELSE
    LET crossed == ReadBytes(triggered.rest, 1) IN IF ~crossed.ok THEN Fail ELSE
    LET noFills == ReadUIntBE(crossed.rest, 1) IN IF ~noFills.ok THEN Fail ELSE
    LET pad5 == ReadBytes(noFills.rest, 5) IN IF ~pad5.ok THEN Fail ELSE
    LET fillsGrpComp == ReadFillsGrpCompList(pad5.rest, noFills.value) IN IF ~fillsGrpComp.ok THEN Fail ELSE
    LET instrmntLegExecGrpComp == ReadInstrmntLegExecGrpCompList(fillsGrpComp.rest, noLegExecs.value) IN IF ~instrmntLegExecGrpComp.ok THEN Fail ELSE
    Ok([ pad2                   |-> pad2.value,
         rbcHeaderMeComp        |-> rbcHeaderMeComp.value,
         orderId                |-> orderId.value,
         clOrdId                |-> clOrdId.value,
         origClOrdId            |-> origClOrdId.value,
         securityId             |-> securityId.value,
         execId                 |-> execId.value,
         marketSegmentId        |-> marketSegmentId.value,
         leavesQty              |-> leavesQty.value,
         cumQty                 |-> cumQty.value,
         cxlQty                 |-> cxlQty.value,
         execRestatementReason  |-> execRestatementReason.value,
         side                   |-> side.value,
         productComplex         |-> productComplex.value,
         ordStatus              |-> ordStatus.value,
         execType               |-> execType.value,
         triggered              |-> triggered.value,
         crossed                |-> crossed.value,
         pad5                   |-> pad5.value,
         fillsGrpComp           |-> fillsGrpComp.value,
         instrmntLegExecGrpComp |-> instrmntLegExecGrpComp.value ], instrmntLegExecGrpComp.rest)

ZeroOrderExecNotification ==
    [ pad2                   |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderMeComp        |-> ZeroRbcHeaderMeComp5,
      orderId                |-> [i \in 1 .. 8 |-> 0],
      clOrdId                |-> [i \in 1 .. 8 |-> 0],
      origClOrdId            |-> [i \in 1 .. 8 |-> 0],
      securityId             |-> [i \in 1 .. 8 |-> 0],
      execId                 |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId        |-> [i \in 1 .. 4 |-> 0],
      leavesQty              |-> [i \in 1 .. 4 |-> 0],
      cumQty                 |-> [i \in 1 .. 4 |-> 0],
      cxlQty                 |-> [i \in 1 .. 4 |-> 0],
      execRestatementReason  |-> [i \in 1 .. 2 |-> 0],
      side                   |-> [i \in 1 .. 1 |-> 0],
      productComplex         |-> [i \in 1 .. 1 |-> 0],
      ordStatus              |-> [i \in 1 .. 1 |-> 0],
      execType               |-> [i \in 1 .. 1 |-> 0],
      triggered              |-> [i \in 1 .. 1 |-> 0],
      crossed                |-> [i \in 1 .. 1 |-> 0],
      pad5                   |-> [i \in 1 .. 5 |-> 0],
      fillsGrpComp           |-> << >>,
      instrmntLegExecGrpComp |-> << >> ]

(* Order Exec Notification at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecNotification ==
    { ZeroOrderExecNotification }
        \cup { [ZeroOrderExecNotification EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroOrderExecNotification EXCEPT !.rbcHeaderMeComp = one] : one \in CheckedRbcHeaderMeComp5 }
        \cup { [ZeroOrderExecNotification EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecNotification EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecNotification EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecNotification EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecNotification EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecNotification EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecNotification EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecNotification EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecNotification EXCEPT !.cxlQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecNotification EXCEPT !.execRestatementReason = one] : one \in Sample(2) }
        \cup { [ZeroOrderExecNotification EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecNotification EXCEPT !.productComplex = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecNotification EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecNotification EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecNotification EXCEPT !.triggered = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecNotification EXCEPT !.crossed = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecNotification EXCEPT !.pad5 = one] : one \in Sample(5) }
        \cup { [ZeroOrderExecNotification EXCEPT !.fillsGrpComp = one] : one \in SampleLists(OneFillsGrpComp) }
        \cup { [ZeroOrderExecNotification EXCEPT !.instrmntLegExecGrpComp = one] : one \in SampleLists(OneInstrmntLegExecGrpComp) }

(***************************************************************************)
(* Rbc Header Me Comp: 56 bytes                                            *)
(***************************************************************************)

RbcHeaderMeComp6 ==
    [ trdRegTsTimeOut : Sample(8),
      notificationIn  : Sample(8),
      sendingTime     : Sample(8),
      applSubId       : Sample(4),
      partitionId     : Sample(2),
      applMsgId       : Sample(16),
      applId          : Sample(1),
      applResendFlag  : Sample(1),
      lastFragment    : Sample(1),
      pad7            : Sample(7) ]

EncodeRbcHeaderMeComp6(message) ==
    message.trdRegTsTimeOut
        \o message.notificationIn
        \o message.sendingTime
        \o message.applSubId
        \o message.partitionId
        \o message.applMsgId
        \o message.applId
        \o message.applResendFlag
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderMeComp6(bytes) ==
    LET trdRegTsTimeOut == ReadBytes(bytes, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET notificationIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~notificationIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(notificationIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSubId == ReadBytes(sendingTime.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applMsgId == ReadBytes(partitionId.rest, 16) IN IF ~applMsgId.ok THEN Fail ELSE
    LET applId == ReadBytes(applMsgId.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(applId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applResendFlag.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         notificationIn  |-> notificationIn.value,
         sendingTime     |-> sendingTime.value,
         applSubId       |-> applSubId.value,
         partitionId     |-> partitionId.value,
         applMsgId       |-> applMsgId.value,
         applId          |-> applId.value,
         applResendFlag  |-> applResendFlag.value,
         lastFragment    |-> lastFragment.value,
         pad7            |-> pad7.value ], pad7.rest)

ZeroRbcHeaderMeComp6 ==
    [ trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      notificationIn  |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      applSubId       |-> [i \in 1 .. 4 |-> 0],
      partitionId     |-> [i \in 1 .. 2 |-> 0],
      applMsgId       |-> [i \in 1 .. 16 |-> 0],
      applId          |-> [i \in 1 .. 1 |-> 0],
      applResendFlag  |-> [i \in 1 .. 1 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad7            |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderMeComp6 ==
    { ZeroRbcHeaderMeComp6 }
        \cup { [ZeroRbcHeaderMeComp6 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp6 EXCEPT !.notificationIn = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp6 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp6 EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderMeComp6 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderMeComp6 EXCEPT !.applMsgId = one] : one \in Sample(16) }
        \cup { [ZeroRbcHeaderMeComp6 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp6 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp6 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp6 EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Leg Ord Grp Comp: 8 bytes                                               *)
(***************************************************************************)

LegOrdGrpComp ==
    [ legAccount        : Sample(2),
      legPositionEffect : Sample(1),
      pad5              : Sample(5) ]

EncodeLegOrdGrpComp(message) ==
    message.legAccount
        \o message.legPositionEffect
        \o message.pad5

DecodeLegOrdGrpComp(bytes) ==
    LET legAccount == ReadBytes(bytes, 2) IN IF ~legAccount.ok THEN Fail ELSE
    LET legPositionEffect == ReadBytes(legAccount.rest, 1) IN IF ~legPositionEffect.ok THEN Fail ELSE
    LET pad5 == ReadBytes(legPositionEffect.rest, 5) IN IF ~pad5.ok THEN Fail ELSE
    Ok([ legAccount        |-> legAccount.value,
         legPositionEffect |-> legPositionEffect.value,
         pad5              |-> pad5.value ], pad5.rest)

ZeroLegOrdGrpComp ==
    [ legAccount        |-> [i \in 1 .. 2 |-> 0],
      legPositionEffect |-> [i \in 1 .. 1 |-> 0],
      pad5              |-> [i \in 1 .. 5 |-> 0] ]

(* Leg Ord Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedLegOrdGrpComp ==
    { ZeroLegOrdGrpComp }
        \cup { [ZeroLegOrdGrpComp EXCEPT !.legAccount = one] : one \in Sample(2) }
        \cup { [ZeroLegOrdGrpComp EXCEPT !.legPositionEffect = one] : one \in Sample(1) }
        \cup { [ZeroLegOrdGrpComp EXCEPT !.pad5 = one] : one \in Sample(5) }

(* A run of Leg Ord Grp Comp, written one after another *)
RECURSIVE EncodeLegOrdGrpCompList(_)
EncodeLegOrdGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLegOrdGrpComp(Head(messages)) \o EncodeLegOrdGrpCompList(Tail(messages))

(* As many Leg Ord Grp Comp as the field that counts them says *)
RECURSIVE ReadLegOrdGrpCompList(_, _)
ReadLegOrdGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLegOrdGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLegOrdGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Leg Ord Grp Comp of each kind, for the lists that carry them *)
OneLegOrdGrpComp == { ZeroLegOrdGrpComp }

(***************************************************************************)
(* Fills Grp Comp: 24 bytes                                                *)
(***************************************************************************)

FillsGrpComp2 ==
    [ fillPx           : Sample(8),
      fillQty          : Sample(4),
      fillMatchId      : Sample(4),
      fillExecId       : Sample(4),
      fillLiquidityInd : Sample(1),
      pad3             : Sample(3) ]

EncodeFillsGrpComp2(message) ==
    message.fillPx
        \o message.fillQty
        \o message.fillMatchId
        \o message.fillExecId
        \o message.fillLiquidityInd
        \o message.pad3

DecodeFillsGrpComp2(bytes) ==
    LET fillPx == ReadBytes(bytes, 8) IN IF ~fillPx.ok THEN Fail ELSE
    LET fillQty == ReadBytes(fillPx.rest, 4) IN IF ~fillQty.ok THEN Fail ELSE
    LET fillMatchId == ReadBytes(fillQty.rest, 4) IN IF ~fillMatchId.ok THEN Fail ELSE
    LET fillExecId == ReadBytes(fillMatchId.rest, 4) IN IF ~fillExecId.ok THEN Fail ELSE
    LET fillLiquidityInd == ReadBytes(fillExecId.rest, 1) IN IF ~fillLiquidityInd.ok THEN Fail ELSE
    LET pad3 == ReadBytes(fillLiquidityInd.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ fillPx           |-> fillPx.value,
         fillQty          |-> fillQty.value,
         fillMatchId      |-> fillMatchId.value,
         fillExecId       |-> fillExecId.value,
         fillLiquidityInd |-> fillLiquidityInd.value,
         pad3             |-> pad3.value ], pad3.rest)

ZeroFillsGrpComp2 ==
    [ fillPx           |-> [i \in 1 .. 8 |-> 0],
      fillQty          |-> [i \in 1 .. 4 |-> 0],
      fillMatchId      |-> [i \in 1 .. 4 |-> 0],
      fillExecId       |-> [i \in 1 .. 4 |-> 0],
      fillLiquidityInd |-> [i \in 1 .. 1 |-> 0],
      pad3             |-> [i \in 1 .. 3 |-> 0] ]

(* Fills Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedFillsGrpComp2 ==
    { ZeroFillsGrpComp2 }
        \cup { [ZeroFillsGrpComp2 EXCEPT !.fillPx = one] : one \in Sample(8) }
        \cup { [ZeroFillsGrpComp2 EXCEPT !.fillQty = one] : one \in Sample(4) }
        \cup { [ZeroFillsGrpComp2 EXCEPT !.fillMatchId = one] : one \in Sample(4) }
        \cup { [ZeroFillsGrpComp2 EXCEPT !.fillExecId = one] : one \in Sample(4) }
        \cup { [ZeroFillsGrpComp2 EXCEPT !.fillLiquidityInd = one] : one \in Sample(1) }
        \cup { [ZeroFillsGrpComp2 EXCEPT !.pad3 = one] : one \in Sample(3) }

(* A run of Fills Grp Comp, written one after another *)
RECURSIVE EncodeFillsGrpComp2List(_)
EncodeFillsGrpComp2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFillsGrpComp2(Head(messages)) \o EncodeFillsGrpComp2List(Tail(messages))

(* As many Fills Grp Comp as the field that counts them says *)
RECURSIVE ReadFillsGrpComp2List(_, _)
ReadFillsGrpComp2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFillsGrpComp2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFillsGrpComp2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Fills Grp Comp of each kind, for the lists that carry them *)
OneFillsGrpComp2 == { ZeroFillsGrpComp2 }

(***************************************************************************)
(* Instrmnt Leg Exec Grp Comp: 32 bytes                                    *)
(***************************************************************************)

InstrmntLegExecGrpComp2 ==
    [ legSecurityId : Sample(8),
      legLastPx     : Sample(8),
      legLastQty    : Sample(4),
      legExecId     : Sample(4),
      legSide       : Sample(1),
      fillRefId     : Sample(1),
      pad6          : Sample(6) ]

EncodeInstrmntLegExecGrpComp2(message) ==
    message.legSecurityId
        \o message.legLastPx
        \o message.legLastQty
        \o message.legExecId
        \o message.legSide
        \o message.fillRefId
        \o message.pad6

DecodeInstrmntLegExecGrpComp2(bytes) ==
    LET legSecurityId == ReadBytes(bytes, 8) IN IF ~legSecurityId.ok THEN Fail ELSE
    LET legLastPx == ReadBytes(legSecurityId.rest, 8) IN IF ~legLastPx.ok THEN Fail ELSE
    LET legLastQty == ReadBytes(legLastPx.rest, 4) IN IF ~legLastQty.ok THEN Fail ELSE
    LET legExecId == ReadBytes(legLastQty.rest, 4) IN IF ~legExecId.ok THEN Fail ELSE
    LET legSide == ReadBytes(legExecId.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET fillRefId == ReadBytes(legSide.rest, 1) IN IF ~fillRefId.ok THEN Fail ELSE
    LET pad6 == ReadBytes(fillRefId.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ legSecurityId |-> legSecurityId.value,
         legLastPx     |-> legLastPx.value,
         legLastQty    |-> legLastQty.value,
         legExecId     |-> legExecId.value,
         legSide       |-> legSide.value,
         fillRefId     |-> fillRefId.value,
         pad6          |-> pad6.value ], pad6.rest)

ZeroInstrmntLegExecGrpComp2 ==
    [ legSecurityId |-> [i \in 1 .. 8 |-> 0],
      legLastPx     |-> [i \in 1 .. 8 |-> 0],
      legLastQty    |-> [i \in 1 .. 4 |-> 0],
      legExecId     |-> [i \in 1 .. 4 |-> 0],
      legSide       |-> [i \in 1 .. 1 |-> 0],
      fillRefId     |-> [i \in 1 .. 1 |-> 0],
      pad6          |-> [i \in 1 .. 6 |-> 0] ]

(* Instrmnt Leg Exec Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedInstrmntLegExecGrpComp2 ==
    { ZeroInstrmntLegExecGrpComp2 }
        \cup { [ZeroInstrmntLegExecGrpComp2 EXCEPT !.legSecurityId = one] : one \in Sample(8) }
        \cup { [ZeroInstrmntLegExecGrpComp2 EXCEPT !.legLastPx = one] : one \in Sample(8) }
        \cup { [ZeroInstrmntLegExecGrpComp2 EXCEPT !.legLastQty = one] : one \in Sample(4) }
        \cup { [ZeroInstrmntLegExecGrpComp2 EXCEPT !.legExecId = one] : one \in Sample(4) }
        \cup { [ZeroInstrmntLegExecGrpComp2 EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroInstrmntLegExecGrpComp2 EXCEPT !.fillRefId = one] : one \in Sample(1) }
        \cup { [ZeroInstrmntLegExecGrpComp2 EXCEPT !.pad6 = one] : one \in Sample(6) }

(* A run of Instrmnt Leg Exec Grp Comp, written one after another *)
RECURSIVE EncodeInstrmntLegExecGrpComp2List(_)
EncodeInstrmntLegExecGrpComp2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstrmntLegExecGrpComp2(Head(messages)) \o EncodeInstrmntLegExecGrpComp2List(Tail(messages))

(* As many Instrmnt Leg Exec Grp Comp as the field that counts them says *)
RECURSIVE ReadInstrmntLegExecGrpComp2List(_, _)
ReadInstrmntLegExecGrpComp2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstrmntLegExecGrpComp2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstrmntLegExecGrpComp2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Instrmnt Leg Exec Grp Comp of each kind, for the lists that carry them *)
OneInstrmntLegExecGrpComp2 == { ZeroInstrmntLegExecGrpComp2 }

(***************************************************************************)
(* Order Exec Report Broadcast                                             *)
(***************************************************************************)

OrderExecReportBroadcast ==
    [ pad2                        : Sample(2),
      rbcHeaderMeComp             : RbcHeaderMeComp6,
      orderId                     : Sample(8),
      clOrdId                     : Sample(8),
      origClOrdId                 : Sample(8),
      securityId                  : Sample(8),
      execId                      : Sample(8),
      trdRegTsEntryTime           : Sample(8),
      trdRegTsTimePriority        : Sample(8),
      price                       : Sample(8),
      stopPx                      : Sample(8),
      marketSegmentId             : Sample(4),
      leavesQty                   : Sample(4),
      cumQty                      : Sample(4),
      cxlQty                      : Sample(4),
      orderQty                    : Sample(4),
      expireDate                  : Sample(4),
      matchInstCrossId            : Sample(4),
      partyIdExecutingUnit        : Sample(4),
      partyIdSessionId            : Sample(4),
      partyIdExecutingTrader      : Sample(4),
      partyIdEnteringTrader       : Sample(4),
      execRestatementReason       : Sample(2),
      partyIdEnteringFirm         : Sample(1),
      productComplex              : Sample(1),
      ordStatus                   : Sample(1),
      execType                    : Sample(1),
      side                        : Sample(1),
      ordType                     : Sample(1),
      tradingCapacity             : Sample(1),
      timeInForce                 : Sample(1),
      execInst                    : Sample(1),
      tradingSessionSubId         : Sample(1),
      applSeqIndicator            : Sample(1),
      account                     : Sample(2),
      partyIdPositionAccount      : Sample(32),
      positionEffect              : Sample(1),
      partyIdTakeUpTradingFirm    : Sample(5),
      partyIdOrderOriginationFirm : Sample(7),
      partyIdBeneficiary          : Sample(9),
      partyIdLocationId           : Sample(2),
      custOrderHandlingInst       : Sample(1),
      complianceText              : Sample(20),
      freeText1                   : Sample(12),
      freeText2                   : Sample(12),
      freeText3                   : Sample(12),
      triggered                   : Sample(1),
      crossed                     : Sample(1),
      pad6                        : Sample(6),
      legOrdGrpComp               : SampleLists(OneLegOrdGrpComp),
      fillsGrpComp                : SampleLists(OneFillsGrpComp2),
      instrmntLegExecGrpComp      : SampleLists(OneInstrmntLegExecGrpComp2) ]

EncodeOrderExecReportBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderMeComp6(message.rbcHeaderMeComp)
        \o message.orderId
        \o message.clOrdId
        \o message.origClOrdId
        \o message.securityId
        \o message.execId
        \o message.trdRegTsEntryTime
        \o message.trdRegTsTimePriority
        \o message.price
        \o message.stopPx
        \o message.marketSegmentId
        \o message.leavesQty
        \o message.cumQty
        \o message.cxlQty
        \o message.orderQty
        \o message.expireDate
        \o message.matchInstCrossId
        \o message.partyIdExecutingUnit
        \o message.partyIdSessionId
        \o message.partyIdExecutingTrader
        \o message.partyIdEnteringTrader
        \o EncodeUIntLE(Len(message.instrmntLegExecGrpComp), 2)
        \o message.execRestatementReason
        \o message.partyIdEnteringFirm
        \o message.productComplex
        \o message.ordStatus
        \o message.execType
        \o message.side
        \o message.ordType
        \o message.tradingCapacity
        \o message.timeInForce
        \o message.execInst
        \o message.tradingSessionSubId
        \o message.applSeqIndicator
        \o message.account
        \o message.partyIdPositionAccount
        \o message.positionEffect
        \o message.partyIdTakeUpTradingFirm
        \o message.partyIdOrderOriginationFirm
        \o message.partyIdBeneficiary
        \o message.partyIdLocationId
        \o message.custOrderHandlingInst
        \o message.complianceText
        \o message.freeText1
        \o message.freeText2
        \o message.freeText3
        \o EncodeUIntBE(Len(message.fillsGrpComp), 1)
        \o EncodeUIntBE(Len(message.legOrdGrpComp), 1)
        \o message.triggered
        \o message.crossed
        \o message.pad6
        \o EncodeLegOrdGrpCompList(message.legOrdGrpComp)
        \o EncodeFillsGrpComp2List(message.fillsGrpComp)
        \o EncodeInstrmntLegExecGrpComp2List(message.instrmntLegExecGrpComp)

DecodeOrderExecReportBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderMeComp == DecodeRbcHeaderMeComp6(pad2.rest) IN IF ~rbcHeaderMeComp.ok THEN Fail ELSE
    LET orderId == ReadBytes(rbcHeaderMeComp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(orderId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET securityId == ReadBytes(origClOrdId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET execId == ReadBytes(securityId.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET trdRegTsEntryTime == ReadBytes(execId.rest, 8) IN IF ~trdRegTsEntryTime.ok THEN Fail ELSE
    LET trdRegTsTimePriority == ReadBytes(trdRegTsEntryTime.rest, 8) IN IF ~trdRegTsTimePriority.ok THEN Fail ELSE
    LET price == ReadBytes(trdRegTsTimePriority.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET stopPx == ReadBytes(price.rest, 8) IN IF ~stopPx.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(stopPx.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(marketSegmentId.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(leavesQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET cxlQty == ReadBytes(cumQty.rest, 4) IN IF ~cxlQty.ok THEN Fail ELSE
    LET orderQty == ReadBytes(cxlQty.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET expireDate == ReadBytes(orderQty.rest, 4) IN IF ~expireDate.ok THEN Fail ELSE
    LET matchInstCrossId == ReadBytes(expireDate.rest, 4) IN IF ~matchInstCrossId.ok THEN Fail ELSE
    LET partyIdExecutingUnit == ReadBytes(matchInstCrossId.rest, 4) IN IF ~partyIdExecutingUnit.ok THEN Fail ELSE
    LET partyIdSessionId == ReadBytes(partyIdExecutingUnit.rest, 4) IN IF ~partyIdSessionId.ok THEN Fail ELSE
    LET partyIdExecutingTrader == ReadBytes(partyIdSessionId.rest, 4) IN IF ~partyIdExecutingTrader.ok THEN Fail ELSE
    LET partyIdEnteringTrader == ReadBytes(partyIdExecutingTrader.rest, 4) IN IF ~partyIdEnteringTrader.ok THEN Fail ELSE
    LET noLegExecs == ReadUIntLE(partyIdEnteringTrader.rest, 2) IN IF ~noLegExecs.ok THEN Fail ELSE
    LET execRestatementReason == ReadBytes(noLegExecs.rest, 2) IN IF ~execRestatementReason.ok THEN Fail ELSE
    LET partyIdEnteringFirm == ReadBytes(execRestatementReason.rest, 1) IN IF ~partyIdEnteringFirm.ok THEN Fail ELSE
    LET productComplex == ReadBytes(partyIdEnteringFirm.rest, 1) IN IF ~productComplex.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(productComplex.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET execType == ReadBytes(ordStatus.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET side == ReadBytes(execType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET ordType == ReadBytes(side.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(ordType.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(tradingCapacity.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET execInst == ReadBytes(timeInForce.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET tradingSessionSubId == ReadBytes(execInst.rest, 1) IN IF ~tradingSessionSubId.ok THEN Fail ELSE
    LET applSeqIndicator == ReadBytes(tradingSessionSubId.rest, 1) IN IF ~applSeqIndicator.ok THEN Fail ELSE
    LET account == ReadBytes(applSeqIndicator.rest, 2) IN IF ~account.ok THEN Fail ELSE
    LET partyIdPositionAccount == ReadBytes(account.rest, 32) IN IF ~partyIdPositionAccount.ok THEN Fail ELSE
    LET positionEffect == ReadBytes(partyIdPositionAccount.rest, 1) IN IF ~positionEffect.ok THEN Fail ELSE
    LET partyIdTakeUpTradingFirm == ReadBytes(positionEffect.rest, 5) IN IF ~partyIdTakeUpTradingFirm.ok THEN Fail ELSE
    LET partyIdOrderOriginationFirm == ReadBytes(partyIdTakeUpTradingFirm.rest, 7) IN IF ~partyIdOrderOriginationFirm.ok THEN Fail ELSE
    LET partyIdBeneficiary == ReadBytes(partyIdOrderOriginationFirm.rest, 9) IN IF ~partyIdBeneficiary.ok THEN Fail ELSE
    LET partyIdLocationId == ReadBytes(partyIdBeneficiary.rest, 2) IN IF ~partyIdLocationId.ok THEN Fail ELSE
    LET custOrderHandlingInst == ReadBytes(partyIdLocationId.rest, 1) IN IF ~custOrderHandlingInst.ok THEN Fail ELSE
    LET complianceText == ReadBytes(custOrderHandlingInst.rest, 20) IN IF ~complianceText.ok THEN Fail ELSE
    LET freeText1 == ReadBytes(complianceText.rest, 12) IN IF ~freeText1.ok THEN Fail ELSE
    LET freeText2 == ReadBytes(freeText1.rest, 12) IN IF ~freeText2.ok THEN Fail ELSE
    LET freeText3 == ReadBytes(freeText2.rest, 12) IN IF ~freeText3.ok THEN Fail ELSE
    LET noFills == ReadUIntBE(freeText3.rest, 1) IN IF ~noFills.ok THEN Fail ELSE
    LET noLegs == ReadUIntBE(noFills.rest, 1) IN IF ~noLegs.ok THEN Fail ELSE
    LET triggered == ReadBytes(noLegs.rest, 1) IN IF ~triggered.ok THEN Fail ELSE
    LET crossed == ReadBytes(triggered.rest, 1) IN IF ~crossed.ok THEN Fail ELSE
    LET pad6 == ReadBytes(crossed.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    LET legOrdGrpComp == ReadLegOrdGrpCompList(pad6.rest, noLegs.value) IN IF ~legOrdGrpComp.ok THEN Fail ELSE
    LET fillsGrpComp == ReadFillsGrpComp2List(legOrdGrpComp.rest, noFills.value) IN IF ~fillsGrpComp.ok THEN Fail ELSE
    LET instrmntLegExecGrpComp == ReadInstrmntLegExecGrpComp2List(fillsGrpComp.rest, noLegExecs.value) IN IF ~instrmntLegExecGrpComp.ok THEN Fail ELSE
    Ok([ pad2                        |-> pad2.value,
         rbcHeaderMeComp             |-> rbcHeaderMeComp.value,
         orderId                     |-> orderId.value,
         clOrdId                     |-> clOrdId.value,
         origClOrdId                 |-> origClOrdId.value,
         securityId                  |-> securityId.value,
         execId                      |-> execId.value,
         trdRegTsEntryTime           |-> trdRegTsEntryTime.value,
         trdRegTsTimePriority        |-> trdRegTsTimePriority.value,
         price                       |-> price.value,
         stopPx                      |-> stopPx.value,
         marketSegmentId             |-> marketSegmentId.value,
         leavesQty                   |-> leavesQty.value,
         cumQty                      |-> cumQty.value,
         cxlQty                      |-> cxlQty.value,
         orderQty                    |-> orderQty.value,
         expireDate                  |-> expireDate.value,
         matchInstCrossId            |-> matchInstCrossId.value,
         partyIdExecutingUnit        |-> partyIdExecutingUnit.value,
         partyIdSessionId            |-> partyIdSessionId.value,
         partyIdExecutingTrader      |-> partyIdExecutingTrader.value,
         partyIdEnteringTrader       |-> partyIdEnteringTrader.value,
         execRestatementReason       |-> execRestatementReason.value,
         partyIdEnteringFirm         |-> partyIdEnteringFirm.value,
         productComplex              |-> productComplex.value,
         ordStatus                   |-> ordStatus.value,
         execType                    |-> execType.value,
         side                        |-> side.value,
         ordType                     |-> ordType.value,
         tradingCapacity             |-> tradingCapacity.value,
         timeInForce                 |-> timeInForce.value,
         execInst                    |-> execInst.value,
         tradingSessionSubId         |-> tradingSessionSubId.value,
         applSeqIndicator            |-> applSeqIndicator.value,
         account                     |-> account.value,
         partyIdPositionAccount      |-> partyIdPositionAccount.value,
         positionEffect              |-> positionEffect.value,
         partyIdTakeUpTradingFirm    |-> partyIdTakeUpTradingFirm.value,
         partyIdOrderOriginationFirm |-> partyIdOrderOriginationFirm.value,
         partyIdBeneficiary          |-> partyIdBeneficiary.value,
         partyIdLocationId           |-> partyIdLocationId.value,
         custOrderHandlingInst       |-> custOrderHandlingInst.value,
         complianceText              |-> complianceText.value,
         freeText1                   |-> freeText1.value,
         freeText2                   |-> freeText2.value,
         freeText3                   |-> freeText3.value,
         triggered                   |-> triggered.value,
         crossed                     |-> crossed.value,
         pad6                        |-> pad6.value,
         legOrdGrpComp               |-> legOrdGrpComp.value,
         fillsGrpComp                |-> fillsGrpComp.value,
         instrmntLegExecGrpComp      |-> instrmntLegExecGrpComp.value ], instrmntLegExecGrpComp.rest)

ZeroOrderExecReportBroadcast ==
    [ pad2                        |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderMeComp             |-> ZeroRbcHeaderMeComp6,
      orderId                     |-> [i \in 1 .. 8 |-> 0],
      clOrdId                     |-> [i \in 1 .. 8 |-> 0],
      origClOrdId                 |-> [i \in 1 .. 8 |-> 0],
      securityId                  |-> [i \in 1 .. 8 |-> 0],
      execId                      |-> [i \in 1 .. 8 |-> 0],
      trdRegTsEntryTime           |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimePriority        |-> [i \in 1 .. 8 |-> 0],
      price                       |-> [i \in 1 .. 8 |-> 0],
      stopPx                      |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId             |-> [i \in 1 .. 4 |-> 0],
      leavesQty                   |-> [i \in 1 .. 4 |-> 0],
      cumQty                      |-> [i \in 1 .. 4 |-> 0],
      cxlQty                      |-> [i \in 1 .. 4 |-> 0],
      orderQty                    |-> [i \in 1 .. 4 |-> 0],
      expireDate                  |-> [i \in 1 .. 4 |-> 0],
      matchInstCrossId            |-> [i \in 1 .. 4 |-> 0],
      partyIdExecutingUnit        |-> [i \in 1 .. 4 |-> 0],
      partyIdSessionId            |-> [i \in 1 .. 4 |-> 0],
      partyIdExecutingTrader      |-> [i \in 1 .. 4 |-> 0],
      partyIdEnteringTrader       |-> [i \in 1 .. 4 |-> 0],
      execRestatementReason       |-> [i \in 1 .. 2 |-> 0],
      partyIdEnteringFirm         |-> [i \in 1 .. 1 |-> 0],
      productComplex              |-> [i \in 1 .. 1 |-> 0],
      ordStatus                   |-> [i \in 1 .. 1 |-> 0],
      execType                    |-> [i \in 1 .. 1 |-> 0],
      side                        |-> [i \in 1 .. 1 |-> 0],
      ordType                     |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity             |-> [i \in 1 .. 1 |-> 0],
      timeInForce                 |-> [i \in 1 .. 1 |-> 0],
      execInst                    |-> [i \in 1 .. 1 |-> 0],
      tradingSessionSubId         |-> [i \in 1 .. 1 |-> 0],
      applSeqIndicator            |-> [i \in 1 .. 1 |-> 0],
      account                     |-> [i \in 1 .. 2 |-> 0],
      partyIdPositionAccount      |-> [i \in 1 .. 32 |-> 0],
      positionEffect              |-> [i \in 1 .. 1 |-> 0],
      partyIdTakeUpTradingFirm    |-> [i \in 1 .. 5 |-> 0],
      partyIdOrderOriginationFirm |-> [i \in 1 .. 7 |-> 0],
      partyIdBeneficiary          |-> [i \in 1 .. 9 |-> 0],
      partyIdLocationId           |-> [i \in 1 .. 2 |-> 0],
      custOrderHandlingInst       |-> [i \in 1 .. 1 |-> 0],
      complianceText              |-> [i \in 1 .. 20 |-> 0],
      freeText1                   |-> [i \in 1 .. 12 |-> 0],
      freeText2                   |-> [i \in 1 .. 12 |-> 0],
      freeText3                   |-> [i \in 1 .. 12 |-> 0],
      triggered                   |-> [i \in 1 .. 1 |-> 0],
      crossed                     |-> [i \in 1 .. 1 |-> 0],
      pad6                        |-> [i \in 1 .. 6 |-> 0],
      legOrdGrpComp               |-> << >>,
      fillsGrpComp                |-> << >>,
      instrmntLegExecGrpComp      |-> << >> ]

(* Order Exec Report Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecReportBroadcast ==
    { ZeroOrderExecReportBroadcast }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.rbcHeaderMeComp = one] : one \in CheckedRbcHeaderMeComp6 }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.trdRegTsEntryTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.trdRegTsTimePriority = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.cxlQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.expireDate = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.matchInstCrossId = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.partyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.partyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.partyIdExecutingTrader = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.partyIdEnteringTrader = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.execRestatementReason = one] : one \in Sample(2) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.partyIdEnteringFirm = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.productComplex = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.tradingSessionSubId = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.applSeqIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.account = one] : one \in Sample(2) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.partyIdPositionAccount = one] : one \in Sample(32) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.positionEffect = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.partyIdTakeUpTradingFirm = one] : one \in Sample(5) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.partyIdOrderOriginationFirm = one] : one \in Sample(7) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.partyIdBeneficiary = one] : one \in Sample(9) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.partyIdLocationId = one] : one \in Sample(2) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.custOrderHandlingInst = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.complianceText = one] : one \in Sample(20) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.freeText1 = one] : one \in Sample(12) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.freeText2 = one] : one \in Sample(12) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.freeText3 = one] : one \in Sample(12) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.triggered = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.crossed = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.pad6 = one] : one \in Sample(6) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.legOrdGrpComp = one] : one \in SampleLists(OneLegOrdGrpComp) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.fillsGrpComp = one] : one \in SampleLists(OneFillsGrpComp2) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.instrmntLegExecGrpComp = one] : one \in SampleLists(OneInstrmntLegExecGrpComp2) }

(***************************************************************************)
(* Response Header Me Comp: 72 bytes                                       *)
(***************************************************************************)

ResponseHeaderMeComp5 ==
    [ requestTime     : Sample(8),
      requestOut      : Sample(8),
      trdRegTsTimeIn  : Sample(8),
      trdRegTsTimeOut : Sample(8),
      responseIn      : Sample(8),
      sendingTime     : Sample(8),
      msgSeqNum       : Sample(4),
      partitionId     : Sample(2),
      applId          : Sample(1),
      applMsgId       : Sample(16),
      lastFragment    : Sample(1) ]

EncodeResponseHeaderMeComp5(message) ==
    message.requestTime
        \o message.requestOut
        \o message.trdRegTsTimeIn
        \o message.trdRegTsTimeOut
        \o message.responseIn
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.partitionId
        \o message.applId
        \o message.applMsgId
        \o message.lastFragment

DecodeResponseHeaderMeComp5(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET requestOut == ReadBytes(requestTime.rest, 8) IN IF ~requestOut.ok THEN Fail ELSE
    LET trdRegTsTimeIn == ReadBytes(requestOut.rest, 8) IN IF ~trdRegTsTimeIn.ok THEN Fail ELSE
    LET trdRegTsTimeOut == ReadBytes(trdRegTsTimeIn.rest, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET responseIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~responseIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(responseIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET partitionId == ReadBytes(msgSeqNum.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applId == ReadBytes(partitionId.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET applMsgId == ReadBytes(applId.rest, 16) IN IF ~applMsgId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applMsgId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    Ok([ requestTime     |-> requestTime.value,
         requestOut      |-> requestOut.value,
         trdRegTsTimeIn  |-> trdRegTsTimeIn.value,
         trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         responseIn      |-> responseIn.value,
         sendingTime     |-> sendingTime.value,
         msgSeqNum       |-> msgSeqNum.value,
         partitionId     |-> partitionId.value,
         applId          |-> applId.value,
         applMsgId       |-> applMsgId.value,
         lastFragment    |-> lastFragment.value ], lastFragment.rest)

ZeroResponseHeaderMeComp5 ==
    [ requestTime     |-> [i \in 1 .. 8 |-> 0],
      requestOut      |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeIn  |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      responseIn      |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum       |-> [i \in 1 .. 4 |-> 0],
      partitionId     |-> [i \in 1 .. 2 |-> 0],
      applId          |-> [i \in 1 .. 1 |-> 0],
      applMsgId       |-> [i \in 1 .. 16 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0] ]

(* Response Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderMeComp5 ==
    { ZeroResponseHeaderMeComp5 }
        \cup { [ZeroResponseHeaderMeComp5 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp5 EXCEPT !.requestOut = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp5 EXCEPT !.trdRegTsTimeIn = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp5 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp5 EXCEPT !.responseIn = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp5 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderMeComp5 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderMeComp5 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroResponseHeaderMeComp5 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroResponseHeaderMeComp5 EXCEPT !.applMsgId = one] : one \in Sample(16) }
        \cup { [ZeroResponseHeaderMeComp5 EXCEPT !.lastFragment = one] : one \in Sample(1) }

(***************************************************************************)
(* Fills Grp Comp: 24 bytes                                                *)
(***************************************************************************)

FillsGrpComp3 ==
    [ fillPx           : Sample(8),
      fillQty          : Sample(4),
      fillMatchId      : Sample(4),
      fillExecId       : Sample(4),
      fillLiquidityInd : Sample(1),
      pad3             : Sample(3) ]

EncodeFillsGrpComp3(message) ==
    message.fillPx
        \o message.fillQty
        \o message.fillMatchId
        \o message.fillExecId
        \o message.fillLiquidityInd
        \o message.pad3

DecodeFillsGrpComp3(bytes) ==
    LET fillPx == ReadBytes(bytes, 8) IN IF ~fillPx.ok THEN Fail ELSE
    LET fillQty == ReadBytes(fillPx.rest, 4) IN IF ~fillQty.ok THEN Fail ELSE
    LET fillMatchId == ReadBytes(fillQty.rest, 4) IN IF ~fillMatchId.ok THEN Fail ELSE
    LET fillExecId == ReadBytes(fillMatchId.rest, 4) IN IF ~fillExecId.ok THEN Fail ELSE
    LET fillLiquidityInd == ReadBytes(fillExecId.rest, 1) IN IF ~fillLiquidityInd.ok THEN Fail ELSE
    LET pad3 == ReadBytes(fillLiquidityInd.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ fillPx           |-> fillPx.value,
         fillQty          |-> fillQty.value,
         fillMatchId      |-> fillMatchId.value,
         fillExecId       |-> fillExecId.value,
         fillLiquidityInd |-> fillLiquidityInd.value,
         pad3             |-> pad3.value ], pad3.rest)

ZeroFillsGrpComp3 ==
    [ fillPx           |-> [i \in 1 .. 8 |-> 0],
      fillQty          |-> [i \in 1 .. 4 |-> 0],
      fillMatchId      |-> [i \in 1 .. 4 |-> 0],
      fillExecId       |-> [i \in 1 .. 4 |-> 0],
      fillLiquidityInd |-> [i \in 1 .. 1 |-> 0],
      pad3             |-> [i \in 1 .. 3 |-> 0] ]

(* Fills Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedFillsGrpComp3 ==
    { ZeroFillsGrpComp3 }
        \cup { [ZeroFillsGrpComp3 EXCEPT !.fillPx = one] : one \in Sample(8) }
        \cup { [ZeroFillsGrpComp3 EXCEPT !.fillQty = one] : one \in Sample(4) }
        \cup { [ZeroFillsGrpComp3 EXCEPT !.fillMatchId = one] : one \in Sample(4) }
        \cup { [ZeroFillsGrpComp3 EXCEPT !.fillExecId = one] : one \in Sample(4) }
        \cup { [ZeroFillsGrpComp3 EXCEPT !.fillLiquidityInd = one] : one \in Sample(1) }
        \cup { [ZeroFillsGrpComp3 EXCEPT !.pad3 = one] : one \in Sample(3) }

(* A run of Fills Grp Comp, written one after another *)
RECURSIVE EncodeFillsGrpComp3List(_)
EncodeFillsGrpComp3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFillsGrpComp3(Head(messages)) \o EncodeFillsGrpComp3List(Tail(messages))

(* As many Fills Grp Comp as the field that counts them says *)
RECURSIVE ReadFillsGrpComp3List(_, _)
ReadFillsGrpComp3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFillsGrpComp3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFillsGrpComp3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Fills Grp Comp of each kind, for the lists that carry them *)
OneFillsGrpComp3 == { ZeroFillsGrpComp3 }

(***************************************************************************)
(* Instrmnt Leg Exec Grp Comp: 32 bytes                                    *)
(***************************************************************************)

InstrmntLegExecGrpComp3 ==
    [ legSecurityId : Sample(8),
      legLastPx     : Sample(8),
      legLastQty    : Sample(4),
      legExecId     : Sample(4),
      legSide       : Sample(1),
      fillRefId     : Sample(1),
      pad6          : Sample(6) ]

EncodeInstrmntLegExecGrpComp3(message) ==
    message.legSecurityId
        \o message.legLastPx
        \o message.legLastQty
        \o message.legExecId
        \o message.legSide
        \o message.fillRefId
        \o message.pad6

DecodeInstrmntLegExecGrpComp3(bytes) ==
    LET legSecurityId == ReadBytes(bytes, 8) IN IF ~legSecurityId.ok THEN Fail ELSE
    LET legLastPx == ReadBytes(legSecurityId.rest, 8) IN IF ~legLastPx.ok THEN Fail ELSE
    LET legLastQty == ReadBytes(legLastPx.rest, 4) IN IF ~legLastQty.ok THEN Fail ELSE
    LET legExecId == ReadBytes(legLastQty.rest, 4) IN IF ~legExecId.ok THEN Fail ELSE
    LET legSide == ReadBytes(legExecId.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET fillRefId == ReadBytes(legSide.rest, 1) IN IF ~fillRefId.ok THEN Fail ELSE
    LET pad6 == ReadBytes(fillRefId.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ legSecurityId |-> legSecurityId.value,
         legLastPx     |-> legLastPx.value,
         legLastQty    |-> legLastQty.value,
         legExecId     |-> legExecId.value,
         legSide       |-> legSide.value,
         fillRefId     |-> fillRefId.value,
         pad6          |-> pad6.value ], pad6.rest)

ZeroInstrmntLegExecGrpComp3 ==
    [ legSecurityId |-> [i \in 1 .. 8 |-> 0],
      legLastPx     |-> [i \in 1 .. 8 |-> 0],
      legLastQty    |-> [i \in 1 .. 4 |-> 0],
      legExecId     |-> [i \in 1 .. 4 |-> 0],
      legSide       |-> [i \in 1 .. 1 |-> 0],
      fillRefId     |-> [i \in 1 .. 1 |-> 0],
      pad6          |-> [i \in 1 .. 6 |-> 0] ]

(* Instrmnt Leg Exec Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedInstrmntLegExecGrpComp3 ==
    { ZeroInstrmntLegExecGrpComp3 }
        \cup { [ZeroInstrmntLegExecGrpComp3 EXCEPT !.legSecurityId = one] : one \in Sample(8) }
        \cup { [ZeroInstrmntLegExecGrpComp3 EXCEPT !.legLastPx = one] : one \in Sample(8) }
        \cup { [ZeroInstrmntLegExecGrpComp3 EXCEPT !.legLastQty = one] : one \in Sample(4) }
        \cup { [ZeroInstrmntLegExecGrpComp3 EXCEPT !.legExecId = one] : one \in Sample(4) }
        \cup { [ZeroInstrmntLegExecGrpComp3 EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroInstrmntLegExecGrpComp3 EXCEPT !.fillRefId = one] : one \in Sample(1) }
        \cup { [ZeroInstrmntLegExecGrpComp3 EXCEPT !.pad6 = one] : one \in Sample(6) }

(* A run of Instrmnt Leg Exec Grp Comp, written one after another *)
RECURSIVE EncodeInstrmntLegExecGrpComp3List(_)
EncodeInstrmntLegExecGrpComp3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstrmntLegExecGrpComp3(Head(messages)) \o EncodeInstrmntLegExecGrpComp3List(Tail(messages))

(* As many Instrmnt Leg Exec Grp Comp as the field that counts them says *)
RECURSIVE ReadInstrmntLegExecGrpComp3List(_, _)
ReadInstrmntLegExecGrpComp3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstrmntLegExecGrpComp3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstrmntLegExecGrpComp3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Instrmnt Leg Exec Grp Comp of each kind, for the lists that carry them *)
OneInstrmntLegExecGrpComp3 == { ZeroInstrmntLegExecGrpComp3 }

(***************************************************************************)
(* Order Exec Response                                                     *)
(***************************************************************************)

OrderExecResponse ==
    [ pad2                   : Sample(2),
      responseHeaderMeComp   : ResponseHeaderMeComp5,
      orderId                : Sample(8),
      clOrdId                : Sample(8),
      origClOrdId            : Sample(8),
      securityId             : Sample(8),
      execId                 : Sample(8),
      trdRegTsEntryTime      : Sample(8),
      trdRegTsTimePriority   : Sample(8),
      marketSegmentId        : Sample(4),
      leavesQty              : Sample(4),
      cumQty                 : Sample(4),
      cxlQty                 : Sample(4),
      execRestatementReason  : Sample(2),
      side                   : Sample(1),
      productComplex         : Sample(1),
      ordStatus              : Sample(1),
      execType               : Sample(1),
      triggered              : Sample(1),
      crossed                : Sample(1),
      pad5                   : Sample(5),
      fillsGrpComp           : SampleLists(OneFillsGrpComp3),
      instrmntLegExecGrpComp : SampleLists(OneInstrmntLegExecGrpComp3) ]

EncodeOrderExecResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderMeComp5(message.responseHeaderMeComp)
        \o message.orderId
        \o message.clOrdId
        \o message.origClOrdId
        \o message.securityId
        \o message.execId
        \o message.trdRegTsEntryTime
        \o message.trdRegTsTimePriority
        \o message.marketSegmentId
        \o message.leavesQty
        \o message.cumQty
        \o message.cxlQty
        \o EncodeUIntLE(Len(message.instrmntLegExecGrpComp), 2)
        \o message.execRestatementReason
        \o message.side
        \o message.productComplex
        \o message.ordStatus
        \o message.execType
        \o message.triggered
        \o message.crossed
        \o EncodeUIntBE(Len(message.fillsGrpComp), 1)
        \o message.pad5
        \o EncodeFillsGrpComp3List(message.fillsGrpComp)
        \o EncodeInstrmntLegExecGrpComp3List(message.instrmntLegExecGrpComp)

DecodeOrderExecResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderMeComp == DecodeResponseHeaderMeComp5(pad2.rest) IN IF ~responseHeaderMeComp.ok THEN Fail ELSE
    LET orderId == ReadBytes(responseHeaderMeComp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(orderId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET securityId == ReadBytes(origClOrdId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET execId == ReadBytes(securityId.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET trdRegTsEntryTime == ReadBytes(execId.rest, 8) IN IF ~trdRegTsEntryTime.ok THEN Fail ELSE
    LET trdRegTsTimePriority == ReadBytes(trdRegTsEntryTime.rest, 8) IN IF ~trdRegTsTimePriority.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(trdRegTsTimePriority.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(marketSegmentId.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(leavesQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET cxlQty == ReadBytes(cumQty.rest, 4) IN IF ~cxlQty.ok THEN Fail ELSE
    LET noLegExecs == ReadUIntLE(cxlQty.rest, 2) IN IF ~noLegExecs.ok THEN Fail ELSE
    LET execRestatementReason == ReadBytes(noLegExecs.rest, 2) IN IF ~execRestatementReason.ok THEN Fail ELSE
    LET side == ReadBytes(execRestatementReason.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET productComplex == ReadBytes(side.rest, 1) IN IF ~productComplex.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(productComplex.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET execType == ReadBytes(ordStatus.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET triggered == ReadBytes(execType.rest, 1) IN IF ~triggered.ok THEN Fail ELSE
    LET crossed == ReadBytes(triggered.rest, 1) IN IF ~crossed.ok THEN Fail ELSE
    LET noFills == ReadUIntBE(crossed.rest, 1) IN IF ~noFills.ok THEN Fail ELSE
    LET pad5 == ReadBytes(noFills.rest, 5) IN IF ~pad5.ok THEN Fail ELSE
    LET fillsGrpComp == ReadFillsGrpComp3List(pad5.rest, noFills.value) IN IF ~fillsGrpComp.ok THEN Fail ELSE
    LET instrmntLegExecGrpComp == ReadInstrmntLegExecGrpComp3List(fillsGrpComp.rest, noLegExecs.value) IN IF ~instrmntLegExecGrpComp.ok THEN Fail ELSE
    Ok([ pad2                   |-> pad2.value,
         responseHeaderMeComp   |-> responseHeaderMeComp.value,
         orderId                |-> orderId.value,
         clOrdId                |-> clOrdId.value,
         origClOrdId            |-> origClOrdId.value,
         securityId             |-> securityId.value,
         execId                 |-> execId.value,
         trdRegTsEntryTime      |-> trdRegTsEntryTime.value,
         trdRegTsTimePriority   |-> trdRegTsTimePriority.value,
         marketSegmentId        |-> marketSegmentId.value,
         leavesQty              |-> leavesQty.value,
         cumQty                 |-> cumQty.value,
         cxlQty                 |-> cxlQty.value,
         execRestatementReason  |-> execRestatementReason.value,
         side                   |-> side.value,
         productComplex         |-> productComplex.value,
         ordStatus              |-> ordStatus.value,
         execType               |-> execType.value,
         triggered              |-> triggered.value,
         crossed                |-> crossed.value,
         pad5                   |-> pad5.value,
         fillsGrpComp           |-> fillsGrpComp.value,
         instrmntLegExecGrpComp |-> instrmntLegExecGrpComp.value ], instrmntLegExecGrpComp.rest)

ZeroOrderExecResponse ==
    [ pad2                   |-> [i \in 1 .. 2 |-> 0],
      responseHeaderMeComp   |-> ZeroResponseHeaderMeComp5,
      orderId                |-> [i \in 1 .. 8 |-> 0],
      clOrdId                |-> [i \in 1 .. 8 |-> 0],
      origClOrdId            |-> [i \in 1 .. 8 |-> 0],
      securityId             |-> [i \in 1 .. 8 |-> 0],
      execId                 |-> [i \in 1 .. 8 |-> 0],
      trdRegTsEntryTime      |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimePriority   |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId        |-> [i \in 1 .. 4 |-> 0],
      leavesQty              |-> [i \in 1 .. 4 |-> 0],
      cumQty                 |-> [i \in 1 .. 4 |-> 0],
      cxlQty                 |-> [i \in 1 .. 4 |-> 0],
      execRestatementReason  |-> [i \in 1 .. 2 |-> 0],
      side                   |-> [i \in 1 .. 1 |-> 0],
      productComplex         |-> [i \in 1 .. 1 |-> 0],
      ordStatus              |-> [i \in 1 .. 1 |-> 0],
      execType               |-> [i \in 1 .. 1 |-> 0],
      triggered              |-> [i \in 1 .. 1 |-> 0],
      crossed                |-> [i \in 1 .. 1 |-> 0],
      pad5                   |-> [i \in 1 .. 5 |-> 0],
      fillsGrpComp           |-> << >>,
      instrmntLegExecGrpComp |-> << >> ]

(* Order Exec Response at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecResponse ==
    { ZeroOrderExecResponse }
        \cup { [ZeroOrderExecResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroOrderExecResponse EXCEPT !.responseHeaderMeComp = one] : one \in CheckedResponseHeaderMeComp5 }
        \cup { [ZeroOrderExecResponse EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecResponse EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecResponse EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecResponse EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecResponse EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecResponse EXCEPT !.trdRegTsEntryTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecResponse EXCEPT !.trdRegTsTimePriority = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecResponse EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecResponse EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecResponse EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecResponse EXCEPT !.cxlQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecResponse EXCEPT !.execRestatementReason = one] : one \in Sample(2) }
        \cup { [ZeroOrderExecResponse EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecResponse EXCEPT !.productComplex = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecResponse EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecResponse EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecResponse EXCEPT !.triggered = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecResponse EXCEPT !.crossed = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecResponse EXCEPT !.pad5 = one] : one \in Sample(5) }
        \cup { [ZeroOrderExecResponse EXCEPT !.fillsGrpComp = one] : one \in SampleLists(OneFillsGrpComp3) }
        \cup { [ZeroOrderExecResponse EXCEPT !.instrmntLegExecGrpComp = one] : one \in SampleLists(OneInstrmntLegExecGrpComp3) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp3 ==
    [ sendingTime    : Sample(8),
      applSeqNum     : Sample(8),
      applSubId      : Sample(4),
      partitionId    : Sample(2),
      applResendFlag : Sample(1),
      applId         : Sample(1),
      lastFragment   : Sample(1),
      pad7           : Sample(7) ]

EncodeRbcHeaderComp3(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.applSubId
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderComp3(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET applSubId == ReadBytes(applSeqNum.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ sendingTime    |-> sendingTime.value,
         applSeqNum     |-> applSeqNum.value,
         applSubId      |-> applSubId.value,
         partitionId    |-> partitionId.value,
         applResendFlag |-> applResendFlag.value,
         applId         |-> applId.value,
         lastFragment   |-> lastFragment.value,
         pad7           |-> pad7.value ], pad7.rest)

ZeroRbcHeaderComp3 ==
    [ sendingTime    |-> [i \in 1 .. 8 |-> 0],
      applSeqNum     |-> [i \in 1 .. 8 |-> 0],
      applSubId      |-> [i \in 1 .. 4 |-> 0],
      partitionId    |-> [i \in 1 .. 2 |-> 0],
      applResendFlag |-> [i \in 1 .. 1 |-> 0],
      applId         |-> [i \in 1 .. 1 |-> 0],
      lastFragment   |-> [i \in 1 .. 1 |-> 0],
      pad7           |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp3 ==
    { ZeroRbcHeaderComp3 }
        \cup { [ZeroRbcHeaderComp3 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp3 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp3 EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp3 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp3 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp3 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp3 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp3 EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Party Action Report: 66 bytes                                           *)
(***************************************************************************)

PartyActionReport ==
    [ pad2                             : Sample(2),
      rbcHeaderComp                    : RbcHeaderComp3,
      transactTime                     : Sample(8),
      tradeDate                        : Sample(4),
      requestingPartyIdExecutingTrader : Sample(4),
      partyIdExecutingUnit             : Sample(4),
      partyIdExecutingTrader           : Sample(4),
      requestingPartyIdExecutingSystem : Sample(4),
      marketId                         : Sample(2),
      partyActionType                  : Sample(1),
      requestingPartyIdEnteringFirm    : Sample(1) ]

EncodePartyActionReport(message) ==
    message.pad2
        \o EncodeRbcHeaderComp3(message.rbcHeaderComp)
        \o message.transactTime
        \o message.tradeDate
        \o message.requestingPartyIdExecutingTrader
        \o message.partyIdExecutingUnit
        \o message.partyIdExecutingTrader
        \o message.requestingPartyIdExecutingSystem
        \o message.marketId
        \o message.partyActionType
        \o message.requestingPartyIdEnteringFirm

DecodePartyActionReport(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp3(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET transactTime == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(transactTime.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    LET requestingPartyIdExecutingTrader == ReadBytes(tradeDate.rest, 4) IN IF ~requestingPartyIdExecutingTrader.ok THEN Fail ELSE
    LET partyIdExecutingUnit == ReadBytes(requestingPartyIdExecutingTrader.rest, 4) IN IF ~partyIdExecutingUnit.ok THEN Fail ELSE
    LET partyIdExecutingTrader == ReadBytes(partyIdExecutingUnit.rest, 4) IN IF ~partyIdExecutingTrader.ok THEN Fail ELSE
    LET requestingPartyIdExecutingSystem == ReadBytes(partyIdExecutingTrader.rest, 4) IN IF ~requestingPartyIdExecutingSystem.ok THEN Fail ELSE
    LET marketId == ReadBytes(requestingPartyIdExecutingSystem.rest, 2) IN IF ~marketId.ok THEN Fail ELSE
    LET partyActionType == ReadBytes(marketId.rest, 1) IN IF ~partyActionType.ok THEN Fail ELSE
    LET requestingPartyIdEnteringFirm == ReadBytes(partyActionType.rest, 1) IN IF ~requestingPartyIdEnteringFirm.ok THEN Fail ELSE
    Ok([ pad2                             |-> pad2.value,
         rbcHeaderComp                    |-> rbcHeaderComp.value,
         transactTime                     |-> transactTime.value,
         tradeDate                        |-> tradeDate.value,
         requestingPartyIdExecutingTrader |-> requestingPartyIdExecutingTrader.value,
         partyIdExecutingUnit             |-> partyIdExecutingUnit.value,
         partyIdExecutingTrader           |-> partyIdExecutingTrader.value,
         requestingPartyIdExecutingSystem |-> requestingPartyIdExecutingSystem.value,
         marketId                         |-> marketId.value,
         partyActionType                  |-> partyActionType.value,
         requestingPartyIdEnteringFirm    |-> requestingPartyIdEnteringFirm.value ], requestingPartyIdEnteringFirm.rest)

ZeroPartyActionReport ==
    [ pad2                             |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp                    |-> ZeroRbcHeaderComp3,
      transactTime                     |-> [i \in 1 .. 8 |-> 0],
      tradeDate                        |-> [i \in 1 .. 4 |-> 0],
      requestingPartyIdExecutingTrader |-> [i \in 1 .. 4 |-> 0],
      partyIdExecutingUnit             |-> [i \in 1 .. 4 |-> 0],
      partyIdExecutingTrader           |-> [i \in 1 .. 4 |-> 0],
      requestingPartyIdExecutingSystem |-> [i \in 1 .. 4 |-> 0],
      marketId                         |-> [i \in 1 .. 2 |-> 0],
      partyActionType                  |-> [i \in 1 .. 1 |-> 0],
      requestingPartyIdEnteringFirm    |-> [i \in 1 .. 1 |-> 0] ]

(* Party Action Report at zero, then each field in turn at the values it is checked at *)
CheckedPartyActionReport ==
    { ZeroPartyActionReport }
        \cup { [ZeroPartyActionReport EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroPartyActionReport EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp3 }
        \cup { [ZeroPartyActionReport EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroPartyActionReport EXCEPT !.tradeDate = one] : one \in Sample(4) }
        \cup { [ZeroPartyActionReport EXCEPT !.requestingPartyIdExecutingTrader = one] : one \in Sample(4) }
        \cup { [ZeroPartyActionReport EXCEPT !.partyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroPartyActionReport EXCEPT !.partyIdExecutingTrader = one] : one \in Sample(4) }
        \cup { [ZeroPartyActionReport EXCEPT !.requestingPartyIdExecutingSystem = one] : one \in Sample(4) }
        \cup { [ZeroPartyActionReport EXCEPT !.marketId = one] : one \in Sample(2) }
        \cup { [ZeroPartyActionReport EXCEPT !.partyActionType = one] : one \in Sample(1) }
        \cup { [ZeroPartyActionReport EXCEPT !.requestingPartyIdEnteringFirm = one] : one \in Sample(1) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp4 ==
    [ sendingTime    : Sample(8),
      applSeqNum     : Sample(8),
      applSubId      : Sample(4),
      partitionId    : Sample(2),
      applResendFlag : Sample(1),
      applId         : Sample(1),
      lastFragment   : Sample(1),
      pad7           : Sample(7) ]

EncodeRbcHeaderComp4(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.applSubId
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderComp4(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET applSubId == ReadBytes(applSeqNum.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ sendingTime    |-> sendingTime.value,
         applSeqNum     |-> applSeqNum.value,
         applSubId      |-> applSubId.value,
         partitionId    |-> partitionId.value,
         applResendFlag |-> applResendFlag.value,
         applId         |-> applId.value,
         lastFragment   |-> lastFragment.value,
         pad7           |-> pad7.value ], pad7.rest)

ZeroRbcHeaderComp4 ==
    [ sendingTime    |-> [i \in 1 .. 8 |-> 0],
      applSeqNum     |-> [i \in 1 .. 8 |-> 0],
      applSubId      |-> [i \in 1 .. 4 |-> 0],
      partitionId    |-> [i \in 1 .. 2 |-> 0],
      applResendFlag |-> [i \in 1 .. 1 |-> 0],
      applId         |-> [i \in 1 .. 1 |-> 0],
      lastFragment   |-> [i \in 1 .. 1 |-> 0],
      pad7           |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp4 ==
    { ZeroRbcHeaderComp4 }
        \cup { [ZeroRbcHeaderComp4 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp4 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp4 EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp4 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp4 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp4 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp4 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp4 EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Party Entitlements Update Report: 82 bytes                              *)
(***************************************************************************)

PartyEntitlementsUpdateReport ==
    [ pad2                             : Sample(2),
      rbcHeaderComp                    : RbcHeaderComp4,
      transactTime                     : Sample(8),
      tradeDate                        : Sample(4),
      partyDetailIdExecutingUnit       : Sample(4),
      requestingPartyIdExecutingSystem : Sample(4),
      marketId                         : Sample(2),
      listUpdateAction                 : Sample(1),
      requestingPartyEnteringFirm      : Sample(9),
      requestingPartyClearingFirm      : Sample(9),
      partyDetailStatus                : Sample(1),
      pad6                             : Sample(6) ]

EncodePartyEntitlementsUpdateReport(message) ==
    message.pad2
        \o EncodeRbcHeaderComp4(message.rbcHeaderComp)
        \o message.transactTime
        \o message.tradeDate
        \o message.partyDetailIdExecutingUnit
        \o message.requestingPartyIdExecutingSystem
        \o message.marketId
        \o message.listUpdateAction
        \o message.requestingPartyEnteringFirm
        \o message.requestingPartyClearingFirm
        \o message.partyDetailStatus
        \o message.pad6

DecodePartyEntitlementsUpdateReport(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp4(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET transactTime == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(transactTime.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    LET partyDetailIdExecutingUnit == ReadBytes(tradeDate.rest, 4) IN IF ~partyDetailIdExecutingUnit.ok THEN Fail ELSE
    LET requestingPartyIdExecutingSystem == ReadBytes(partyDetailIdExecutingUnit.rest, 4) IN IF ~requestingPartyIdExecutingSystem.ok THEN Fail ELSE
    LET marketId == ReadBytes(requestingPartyIdExecutingSystem.rest, 2) IN IF ~marketId.ok THEN Fail ELSE
    LET listUpdateAction == ReadBytes(marketId.rest, 1) IN IF ~listUpdateAction.ok THEN Fail ELSE
    LET requestingPartyEnteringFirm == ReadBytes(listUpdateAction.rest, 9) IN IF ~requestingPartyEnteringFirm.ok THEN Fail ELSE
    LET requestingPartyClearingFirm == ReadBytes(requestingPartyEnteringFirm.rest, 9) IN IF ~requestingPartyClearingFirm.ok THEN Fail ELSE
    LET partyDetailStatus == ReadBytes(requestingPartyClearingFirm.rest, 1) IN IF ~partyDetailStatus.ok THEN Fail ELSE
    LET pad6 == ReadBytes(partyDetailStatus.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ pad2                             |-> pad2.value,
         rbcHeaderComp                    |-> rbcHeaderComp.value,
         transactTime                     |-> transactTime.value,
         tradeDate                        |-> tradeDate.value,
         partyDetailIdExecutingUnit       |-> partyDetailIdExecutingUnit.value,
         requestingPartyIdExecutingSystem |-> requestingPartyIdExecutingSystem.value,
         marketId                         |-> marketId.value,
         listUpdateAction                 |-> listUpdateAction.value,
         requestingPartyEnteringFirm      |-> requestingPartyEnteringFirm.value,
         requestingPartyClearingFirm      |-> requestingPartyClearingFirm.value,
         partyDetailStatus                |-> partyDetailStatus.value,
         pad6                             |-> pad6.value ], pad6.rest)

ZeroPartyEntitlementsUpdateReport ==
    [ pad2                             |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp                    |-> ZeroRbcHeaderComp4,
      transactTime                     |-> [i \in 1 .. 8 |-> 0],
      tradeDate                        |-> [i \in 1 .. 4 |-> 0],
      partyDetailIdExecutingUnit       |-> [i \in 1 .. 4 |-> 0],
      requestingPartyIdExecutingSystem |-> [i \in 1 .. 4 |-> 0],
      marketId                         |-> [i \in 1 .. 2 |-> 0],
      listUpdateAction                 |-> [i \in 1 .. 1 |-> 0],
      requestingPartyEnteringFirm      |-> [i \in 1 .. 9 |-> 0],
      requestingPartyClearingFirm      |-> [i \in 1 .. 9 |-> 0],
      partyDetailStatus                |-> [i \in 1 .. 1 |-> 0],
      pad6                             |-> [i \in 1 .. 6 |-> 0] ]

(* Party Entitlements Update Report at zero, then each field in turn at the values it is checked at *)
CheckedPartyEntitlementsUpdateReport ==
    { ZeroPartyEntitlementsUpdateReport }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp4 }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.tradeDate = one] : one \in Sample(4) }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.partyDetailIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.requestingPartyIdExecutingSystem = one] : one \in Sample(4) }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.marketId = one] : one \in Sample(2) }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.listUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.requestingPartyEnteringFirm = one] : one \in Sample(9) }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.requestingPartyClearingFirm = one] : one \in Sample(9) }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.partyDetailStatus = one] : one \in Sample(1) }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.pad6 = one] : one \in Sample(6) }

(***************************************************************************)
(* Rbc Header Me Comp: 56 bytes                                            *)
(***************************************************************************)

RbcHeaderMeComp7 ==
    [ trdRegTsTimeOut : Sample(8),
      notificationIn  : Sample(8),
      sendingTime     : Sample(8),
      applSubId       : Sample(4),
      partitionId     : Sample(2),
      applMsgId       : Sample(16),
      applId          : Sample(1),
      applResendFlag  : Sample(1),
      lastFragment    : Sample(1),
      pad7            : Sample(7) ]

EncodeRbcHeaderMeComp7(message) ==
    message.trdRegTsTimeOut
        \o message.notificationIn
        \o message.sendingTime
        \o message.applSubId
        \o message.partitionId
        \o message.applMsgId
        \o message.applId
        \o message.applResendFlag
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderMeComp7(bytes) ==
    LET trdRegTsTimeOut == ReadBytes(bytes, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET notificationIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~notificationIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(notificationIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSubId == ReadBytes(sendingTime.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applMsgId == ReadBytes(partitionId.rest, 16) IN IF ~applMsgId.ok THEN Fail ELSE
    LET applId == ReadBytes(applMsgId.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(applId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applResendFlag.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         notificationIn  |-> notificationIn.value,
         sendingTime     |-> sendingTime.value,
         applSubId       |-> applSubId.value,
         partitionId     |-> partitionId.value,
         applMsgId       |-> applMsgId.value,
         applId          |-> applId.value,
         applResendFlag  |-> applResendFlag.value,
         lastFragment    |-> lastFragment.value,
         pad7            |-> pad7.value ], pad7.rest)

ZeroRbcHeaderMeComp7 ==
    [ trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      notificationIn  |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      applSubId       |-> [i \in 1 .. 4 |-> 0],
      partitionId     |-> [i \in 1 .. 2 |-> 0],
      applMsgId       |-> [i \in 1 .. 16 |-> 0],
      applId          |-> [i \in 1 .. 1 |-> 0],
      applResendFlag  |-> [i \in 1 .. 1 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad7            |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderMeComp7 ==
    { ZeroRbcHeaderMeComp7 }
        \cup { [ZeroRbcHeaderMeComp7 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp7 EXCEPT !.notificationIn = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp7 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp7 EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderMeComp7 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderMeComp7 EXCEPT !.applMsgId = one] : one \in Sample(16) }
        \cup { [ZeroRbcHeaderMeComp7 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp7 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp7 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp7 EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Not Affected Securities Grp Comp: 8 bytes                               *)
(***************************************************************************)

NotAffectedSecuritiesGrpComp3 ==
    [ notAffectedSecurityId : Sample(8) ]

EncodeNotAffectedSecuritiesGrpComp3(message) ==
    message.notAffectedSecurityId

DecodeNotAffectedSecuritiesGrpComp3(bytes) ==
    LET notAffectedSecurityId == ReadBytes(bytes, 8) IN IF ~notAffectedSecurityId.ok THEN Fail ELSE
    Ok([ notAffectedSecurityId |-> notAffectedSecurityId.value ], notAffectedSecurityId.rest)

ZeroNotAffectedSecuritiesGrpComp3 ==
    [ notAffectedSecurityId |-> [i \in 1 .. 8 |-> 0] ]

(* Not Affected Securities Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedNotAffectedSecuritiesGrpComp3 ==
    { ZeroNotAffectedSecuritiesGrpComp3 }
        \cup { [ZeroNotAffectedSecuritiesGrpComp3 EXCEPT !.notAffectedSecurityId = one] : one \in Sample(8) }

(* A run of Not Affected Securities Grp Comp, written one after another *)
RECURSIVE EncodeNotAffectedSecuritiesGrpComp3List(_)
EncodeNotAffectedSecuritiesGrpComp3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeNotAffectedSecuritiesGrpComp3(Head(messages)) \o EncodeNotAffectedSecuritiesGrpComp3List(Tail(messages))

(* As many Not Affected Securities Grp Comp as the field that counts them says *)
RECURSIVE ReadNotAffectedSecuritiesGrpComp3List(_, _)
ReadNotAffectedSecuritiesGrpComp3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeNotAffectedSecuritiesGrpComp3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadNotAffectedSecuritiesGrpComp3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Not Affected Securities Grp Comp of each kind, for the lists that carry them *)
OneNotAffectedSecuritiesGrpComp3 == { ZeroNotAffectedSecuritiesGrpComp3 }

(***************************************************************************)
(* Quote Activation Notification                                           *)
(***************************************************************************)

QuoteActivationNotification ==
    [ pad2                         : Sample(2),
      rbcHeaderMeComp              : RbcHeaderMeComp7,
      massActionReportId           : Sample(8),
      marketSegmentId              : Sample(4),
      partyIdEnteringTrader        : Sample(4),
      partyIdEnteringFirm          : Sample(1),
      productComplex               : Sample(1),
      massActionType               : Sample(1),
      massActionReason             : Sample(1),
      pad2v2                       : Sample(2),
      notAffectedSecuritiesGrpComp : SampleLists(OneNotAffectedSecuritiesGrpComp3) ]

EncodeQuoteActivationNotification(message) ==
    message.pad2
        \o EncodeRbcHeaderMeComp7(message.rbcHeaderMeComp)
        \o message.massActionReportId
        \o message.marketSegmentId
        \o message.partyIdEnteringTrader
        \o EncodeUIntLE(Len(message.notAffectedSecuritiesGrpComp), 2)
        \o message.partyIdEnteringFirm
        \o message.productComplex
        \o message.massActionType
        \o message.massActionReason
        \o message.pad2v2
        \o EncodeNotAffectedSecuritiesGrpComp3List(message.notAffectedSecuritiesGrpComp)

DecodeQuoteActivationNotification(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderMeComp == DecodeRbcHeaderMeComp7(pad2.rest) IN IF ~rbcHeaderMeComp.ok THEN Fail ELSE
    LET massActionReportId == ReadBytes(rbcHeaderMeComp.rest, 8) IN IF ~massActionReportId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(massActionReportId.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET partyIdEnteringTrader == ReadBytes(marketSegmentId.rest, 4) IN IF ~partyIdEnteringTrader.ok THEN Fail ELSE
    LET noNotAffectedSecurities == ReadUIntLE(partyIdEnteringTrader.rest, 2) IN IF ~noNotAffectedSecurities.ok THEN Fail ELSE
    LET partyIdEnteringFirm == ReadBytes(noNotAffectedSecurities.rest, 1) IN IF ~partyIdEnteringFirm.ok THEN Fail ELSE
    LET productComplex == ReadBytes(partyIdEnteringFirm.rest, 1) IN IF ~productComplex.ok THEN Fail ELSE
    LET massActionType == ReadBytes(productComplex.rest, 1) IN IF ~massActionType.ok THEN Fail ELSE
    LET massActionReason == ReadBytes(massActionType.rest, 1) IN IF ~massActionReason.ok THEN Fail ELSE
    LET pad2v2 == ReadBytes(massActionReason.rest, 2) IN IF ~pad2v2.ok THEN Fail ELSE
    LET notAffectedSecuritiesGrpComp == ReadNotAffectedSecuritiesGrpComp3List(pad2v2.rest, noNotAffectedSecurities.value) IN IF ~notAffectedSecuritiesGrpComp.ok THEN Fail ELSE
    Ok([ pad2                         |-> pad2.value,
         rbcHeaderMeComp              |-> rbcHeaderMeComp.value,
         massActionReportId           |-> massActionReportId.value,
         marketSegmentId              |-> marketSegmentId.value,
         partyIdEnteringTrader        |-> partyIdEnteringTrader.value,
         partyIdEnteringFirm          |-> partyIdEnteringFirm.value,
         productComplex               |-> productComplex.value,
         massActionType               |-> massActionType.value,
         massActionReason             |-> massActionReason.value,
         pad2v2                       |-> pad2v2.value,
         notAffectedSecuritiesGrpComp |-> notAffectedSecuritiesGrpComp.value ], notAffectedSecuritiesGrpComp.rest)

ZeroQuoteActivationNotification ==
    [ pad2                         |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderMeComp              |-> ZeroRbcHeaderMeComp7,
      massActionReportId           |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId              |-> [i \in 1 .. 4 |-> 0],
      partyIdEnteringTrader        |-> [i \in 1 .. 4 |-> 0],
      partyIdEnteringFirm          |-> [i \in 1 .. 1 |-> 0],
      productComplex               |-> [i \in 1 .. 1 |-> 0],
      massActionType               |-> [i \in 1 .. 1 |-> 0],
      massActionReason             |-> [i \in 1 .. 1 |-> 0],
      pad2v2                       |-> [i \in 1 .. 2 |-> 0],
      notAffectedSecuritiesGrpComp |-> << >> ]

(* Quote Activation Notification at zero, then each field in turn at the values it is checked at *)
CheckedQuoteActivationNotification ==
    { ZeroQuoteActivationNotification }
        \cup { [ZeroQuoteActivationNotification EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroQuoteActivationNotification EXCEPT !.rbcHeaderMeComp = one] : one \in CheckedRbcHeaderMeComp7 }
        \cup { [ZeroQuoteActivationNotification EXCEPT !.massActionReportId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteActivationNotification EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteActivationNotification EXCEPT !.partyIdEnteringTrader = one] : one \in Sample(4) }
        \cup { [ZeroQuoteActivationNotification EXCEPT !.partyIdEnteringFirm = one] : one \in Sample(1) }
        \cup { [ZeroQuoteActivationNotification EXCEPT !.productComplex = one] : one \in Sample(1) }
        \cup { [ZeroQuoteActivationNotification EXCEPT !.massActionType = one] : one \in Sample(1) }
        \cup { [ZeroQuoteActivationNotification EXCEPT !.massActionReason = one] : one \in Sample(1) }
        \cup { [ZeroQuoteActivationNotification EXCEPT !.pad2v2 = one] : one \in Sample(2) }
        \cup { [ZeroQuoteActivationNotification EXCEPT !.notAffectedSecuritiesGrpComp = one] : one \in SampleLists(OneNotAffectedSecuritiesGrpComp3) }

(***************************************************************************)
(* Nr Response Header Me Comp: 56 bytes                                    *)
(***************************************************************************)

NrResponseHeaderMeComp12 ==
    [ requestTime     : Sample(8),
      requestOut      : Sample(8),
      trdRegTsTimeIn  : Sample(8),
      trdRegTsTimeOut : Sample(8),
      responseIn      : Sample(8),
      sendingTime     : Sample(8),
      msgSeqNum       : Sample(4),
      lastFragment    : Sample(1),
      pad3            : Sample(3) ]

EncodeNrResponseHeaderMeComp12(message) ==
    message.requestTime
        \o message.requestOut
        \o message.trdRegTsTimeIn
        \o message.trdRegTsTimeOut
        \o message.responseIn
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.lastFragment
        \o message.pad3

DecodeNrResponseHeaderMeComp12(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET requestOut == ReadBytes(requestTime.rest, 8) IN IF ~requestOut.ok THEN Fail ELSE
    LET trdRegTsTimeIn == ReadBytes(requestOut.rest, 8) IN IF ~trdRegTsTimeIn.ok THEN Fail ELSE
    LET trdRegTsTimeOut == ReadBytes(trdRegTsTimeIn.rest, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET responseIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~responseIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(responseIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(msgSeqNum.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ requestTime     |-> requestTime.value,
         requestOut      |-> requestOut.value,
         trdRegTsTimeIn  |-> trdRegTsTimeIn.value,
         trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         responseIn      |-> responseIn.value,
         sendingTime     |-> sendingTime.value,
         msgSeqNum       |-> msgSeqNum.value,
         lastFragment    |-> lastFragment.value,
         pad3            |-> pad3.value ], pad3.rest)

ZeroNrResponseHeaderMeComp12 ==
    [ requestTime     |-> [i \in 1 .. 8 |-> 0],
      requestOut      |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeIn  |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      responseIn      |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum       |-> [i \in 1 .. 4 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad3            |-> [i \in 1 .. 3 |-> 0] ]

(* Nr Response Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedNrResponseHeaderMeComp12 ==
    { ZeroNrResponseHeaderMeComp12 }
        \cup { [ZeroNrResponseHeaderMeComp12 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp12 EXCEPT !.requestOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp12 EXCEPT !.trdRegTsTimeIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp12 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp12 EXCEPT !.responseIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp12 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp12 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroNrResponseHeaderMeComp12 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroNrResponseHeaderMeComp12 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Not Affected Securities Grp Comp: 8 bytes                               *)
(***************************************************************************)

NotAffectedSecuritiesGrpComp4 ==
    [ notAffectedSecurityId : Sample(8) ]

EncodeNotAffectedSecuritiesGrpComp4(message) ==
    message.notAffectedSecurityId

DecodeNotAffectedSecuritiesGrpComp4(bytes) ==
    LET notAffectedSecurityId == ReadBytes(bytes, 8) IN IF ~notAffectedSecurityId.ok THEN Fail ELSE
    Ok([ notAffectedSecurityId |-> notAffectedSecurityId.value ], notAffectedSecurityId.rest)

ZeroNotAffectedSecuritiesGrpComp4 ==
    [ notAffectedSecurityId |-> [i \in 1 .. 8 |-> 0] ]

(* Not Affected Securities Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedNotAffectedSecuritiesGrpComp4 ==
    { ZeroNotAffectedSecuritiesGrpComp4 }
        \cup { [ZeroNotAffectedSecuritiesGrpComp4 EXCEPT !.notAffectedSecurityId = one] : one \in Sample(8) }

(* A run of Not Affected Securities Grp Comp, written one after another *)
RECURSIVE EncodeNotAffectedSecuritiesGrpComp4List(_)
EncodeNotAffectedSecuritiesGrpComp4List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeNotAffectedSecuritiesGrpComp4(Head(messages)) \o EncodeNotAffectedSecuritiesGrpComp4List(Tail(messages))

(* As many Not Affected Securities Grp Comp as the field that counts them says *)
RECURSIVE ReadNotAffectedSecuritiesGrpComp4List(_, _)
ReadNotAffectedSecuritiesGrpComp4List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeNotAffectedSecuritiesGrpComp4(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadNotAffectedSecuritiesGrpComp4List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Not Affected Securities Grp Comp of each kind, for the lists that carry them *)
OneNotAffectedSecuritiesGrpComp4 == { ZeroNotAffectedSecuritiesGrpComp4 }

(***************************************************************************)
(* Quote Activation Response                                               *)
(***************************************************************************)

QuoteActivationResponse ==
    [ pad2                         : Sample(2),
      nrResponseHeaderMeComp       : NrResponseHeaderMeComp12,
      massActionReportId           : Sample(8),
      pad6                         : Sample(6),
      notAffectedSecuritiesGrpComp : SampleLists(OneNotAffectedSecuritiesGrpComp4) ]

EncodeQuoteActivationResponse(message) ==
    message.pad2
        \o EncodeNrResponseHeaderMeComp12(message.nrResponseHeaderMeComp)
        \o message.massActionReportId
        \o EncodeUIntLE(Len(message.notAffectedSecuritiesGrpComp), 2)
        \o message.pad6
        \o EncodeNotAffectedSecuritiesGrpComp4List(message.notAffectedSecuritiesGrpComp)

DecodeQuoteActivationResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET nrResponseHeaderMeComp == DecodeNrResponseHeaderMeComp12(pad2.rest) IN IF ~nrResponseHeaderMeComp.ok THEN Fail ELSE
    LET massActionReportId == ReadBytes(nrResponseHeaderMeComp.rest, 8) IN IF ~massActionReportId.ok THEN Fail ELSE
    LET noNotAffectedSecurities == ReadUIntLE(massActionReportId.rest, 2) IN IF ~noNotAffectedSecurities.ok THEN Fail ELSE
    LET pad6 == ReadBytes(noNotAffectedSecurities.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    LET notAffectedSecuritiesGrpComp == ReadNotAffectedSecuritiesGrpComp4List(pad6.rest, noNotAffectedSecurities.value) IN IF ~notAffectedSecuritiesGrpComp.ok THEN Fail ELSE
    Ok([ pad2                         |-> pad2.value,
         nrResponseHeaderMeComp       |-> nrResponseHeaderMeComp.value,
         massActionReportId           |-> massActionReportId.value,
         pad6                         |-> pad6.value,
         notAffectedSecuritiesGrpComp |-> notAffectedSecuritiesGrpComp.value ], notAffectedSecuritiesGrpComp.rest)

ZeroQuoteActivationResponse ==
    [ pad2                         |-> [i \in 1 .. 2 |-> 0],
      nrResponseHeaderMeComp       |-> ZeroNrResponseHeaderMeComp12,
      massActionReportId           |-> [i \in 1 .. 8 |-> 0],
      pad6                         |-> [i \in 1 .. 6 |-> 0],
      notAffectedSecuritiesGrpComp |-> << >> ]

(* Quote Activation Response at zero, then each field in turn at the values it is checked at *)
CheckedQuoteActivationResponse ==
    { ZeroQuoteActivationResponse }
        \cup { [ZeroQuoteActivationResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroQuoteActivationResponse EXCEPT !.nrResponseHeaderMeComp = one] : one \in CheckedNrResponseHeaderMeComp12 }
        \cup { [ZeroQuoteActivationResponse EXCEPT !.massActionReportId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteActivationResponse EXCEPT !.pad6 = one] : one \in Sample(6) }
        \cup { [ZeroQuoteActivationResponse EXCEPT !.notAffectedSecuritiesGrpComp = one] : one \in SampleLists(OneNotAffectedSecuritiesGrpComp4) }

(***************************************************************************)
(* Rbc Header Me Comp: 56 bytes                                            *)
(***************************************************************************)

RbcHeaderMeComp8 ==
    [ trdRegTsTimeOut : Sample(8),
      notificationIn  : Sample(8),
      sendingTime     : Sample(8),
      applSubId       : Sample(4),
      partitionId     : Sample(2),
      applMsgId       : Sample(16),
      applId          : Sample(1),
      applResendFlag  : Sample(1),
      lastFragment    : Sample(1),
      pad7            : Sample(7) ]

EncodeRbcHeaderMeComp8(message) ==
    message.trdRegTsTimeOut
        \o message.notificationIn
        \o message.sendingTime
        \o message.applSubId
        \o message.partitionId
        \o message.applMsgId
        \o message.applId
        \o message.applResendFlag
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderMeComp8(bytes) ==
    LET trdRegTsTimeOut == ReadBytes(bytes, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET notificationIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~notificationIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(notificationIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSubId == ReadBytes(sendingTime.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applMsgId == ReadBytes(partitionId.rest, 16) IN IF ~applMsgId.ok THEN Fail ELSE
    LET applId == ReadBytes(applMsgId.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(applId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applResendFlag.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         notificationIn  |-> notificationIn.value,
         sendingTime     |-> sendingTime.value,
         applSubId       |-> applSubId.value,
         partitionId     |-> partitionId.value,
         applMsgId       |-> applMsgId.value,
         applId          |-> applId.value,
         applResendFlag  |-> applResendFlag.value,
         lastFragment    |-> lastFragment.value,
         pad7            |-> pad7.value ], pad7.rest)

ZeroRbcHeaderMeComp8 ==
    [ trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      notificationIn  |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      applSubId       |-> [i \in 1 .. 4 |-> 0],
      partitionId     |-> [i \in 1 .. 2 |-> 0],
      applMsgId       |-> [i \in 1 .. 16 |-> 0],
      applId          |-> [i \in 1 .. 1 |-> 0],
      applResendFlag  |-> [i \in 1 .. 1 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad7            |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderMeComp8 ==
    { ZeroRbcHeaderMeComp8 }
        \cup { [ZeroRbcHeaderMeComp8 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp8 EXCEPT !.notificationIn = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp8 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp8 EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderMeComp8 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderMeComp8 EXCEPT !.applMsgId = one] : one \in Sample(16) }
        \cup { [ZeroRbcHeaderMeComp8 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp8 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp8 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp8 EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Quote Event Grp Comp: 40 bytes                                          *)
(***************************************************************************)

QuoteEventGrpComp ==
    [ securityId             : Sample(8),
      quoteEventPx           : Sample(8),
      quoteMsgId             : Sample(8),
      quoteEventMatchId      : Sample(4),
      quoteEventExecId       : Sample(4),
      quoteEventQty          : Sample(4),
      quoteEventType         : Sample(1),
      quoteEventSide         : Sample(1),
      quoteEventLiquidityInd : Sample(1),
      quoteEventReason       : Sample(1) ]

EncodeQuoteEventGrpComp(message) ==
    message.securityId
        \o message.quoteEventPx
        \o message.quoteMsgId
        \o message.quoteEventMatchId
        \o message.quoteEventExecId
        \o message.quoteEventQty
        \o message.quoteEventType
        \o message.quoteEventSide
        \o message.quoteEventLiquidityInd
        \o message.quoteEventReason

DecodeQuoteEventGrpComp(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET quoteEventPx == ReadBytes(securityId.rest, 8) IN IF ~quoteEventPx.ok THEN Fail ELSE
    LET quoteMsgId == ReadBytes(quoteEventPx.rest, 8) IN IF ~quoteMsgId.ok THEN Fail ELSE
    LET quoteEventMatchId == ReadBytes(quoteMsgId.rest, 4) IN IF ~quoteEventMatchId.ok THEN Fail ELSE
    LET quoteEventExecId == ReadBytes(quoteEventMatchId.rest, 4) IN IF ~quoteEventExecId.ok THEN Fail ELSE
    LET quoteEventQty == ReadBytes(quoteEventExecId.rest, 4) IN IF ~quoteEventQty.ok THEN Fail ELSE
    LET quoteEventType == ReadBytes(quoteEventQty.rest, 1) IN IF ~quoteEventType.ok THEN Fail ELSE
    LET quoteEventSide == ReadBytes(quoteEventType.rest, 1) IN IF ~quoteEventSide.ok THEN Fail ELSE
    LET quoteEventLiquidityInd == ReadBytes(quoteEventSide.rest, 1) IN IF ~quoteEventLiquidityInd.ok THEN Fail ELSE
    LET quoteEventReason == ReadBytes(quoteEventLiquidityInd.rest, 1) IN IF ~quoteEventReason.ok THEN Fail ELSE
    Ok([ securityId             |-> securityId.value,
         quoteEventPx           |-> quoteEventPx.value,
         quoteMsgId             |-> quoteMsgId.value,
         quoteEventMatchId      |-> quoteEventMatchId.value,
         quoteEventExecId       |-> quoteEventExecId.value,
         quoteEventQty          |-> quoteEventQty.value,
         quoteEventType         |-> quoteEventType.value,
         quoteEventSide         |-> quoteEventSide.value,
         quoteEventLiquidityInd |-> quoteEventLiquidityInd.value,
         quoteEventReason       |-> quoteEventReason.value ], quoteEventReason.rest)

ZeroQuoteEventGrpComp ==
    [ securityId             |-> [i \in 1 .. 8 |-> 0],
      quoteEventPx           |-> [i \in 1 .. 8 |-> 0],
      quoteMsgId             |-> [i \in 1 .. 8 |-> 0],
      quoteEventMatchId      |-> [i \in 1 .. 4 |-> 0],
      quoteEventExecId       |-> [i \in 1 .. 4 |-> 0],
      quoteEventQty          |-> [i \in 1 .. 4 |-> 0],
      quoteEventType         |-> [i \in 1 .. 1 |-> 0],
      quoteEventSide         |-> [i \in 1 .. 1 |-> 0],
      quoteEventLiquidityInd |-> [i \in 1 .. 1 |-> 0],
      quoteEventReason       |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Event Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedQuoteEventGrpComp ==
    { ZeroQuoteEventGrpComp }
        \cup { [ZeroQuoteEventGrpComp EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteEventGrpComp EXCEPT !.quoteEventPx = one] : one \in Sample(8) }
        \cup { [ZeroQuoteEventGrpComp EXCEPT !.quoteMsgId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteEventGrpComp EXCEPT !.quoteEventMatchId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteEventGrpComp EXCEPT !.quoteEventExecId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteEventGrpComp EXCEPT !.quoteEventQty = one] : one \in Sample(4) }
        \cup { [ZeroQuoteEventGrpComp EXCEPT !.quoteEventType = one] : one \in Sample(1) }
        \cup { [ZeroQuoteEventGrpComp EXCEPT !.quoteEventSide = one] : one \in Sample(1) }
        \cup { [ZeroQuoteEventGrpComp EXCEPT !.quoteEventLiquidityInd = one] : one \in Sample(1) }
        \cup { [ZeroQuoteEventGrpComp EXCEPT !.quoteEventReason = one] : one \in Sample(1) }

(* A run of Quote Event Grp Comp, written one after another *)
RECURSIVE EncodeQuoteEventGrpCompList(_)
EncodeQuoteEventGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeQuoteEventGrpComp(Head(messages)) \o EncodeQuoteEventGrpCompList(Tail(messages))

(* As many Quote Event Grp Comp as the field that counts them says *)
RECURSIVE ReadQuoteEventGrpCompList(_, _)
ReadQuoteEventGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeQuoteEventGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadQuoteEventGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Quote Event Grp Comp of each kind, for the lists that carry them *)
OneQuoteEventGrpComp == { ZeroQuoteEventGrpComp }

(***************************************************************************)
(* Quote Leg Exec Grp Comp: 32 bytes                                       *)
(***************************************************************************)

QuoteLegExecGrpComp ==
    [ legSecurityId      : Sample(8),
      legLastPx          : Sample(8),
      legLastQty         : Sample(4),
      legExecId          : Sample(4),
      legSide            : Sample(1),
      noQuoteEventsIndex : Sample(1),
      pad6               : Sample(6) ]

EncodeQuoteLegExecGrpComp(message) ==
    message.legSecurityId
        \o message.legLastPx
        \o message.legLastQty
        \o message.legExecId
        \o message.legSide
        \o message.noQuoteEventsIndex
        \o message.pad6

DecodeQuoteLegExecGrpComp(bytes) ==
    LET legSecurityId == ReadBytes(bytes, 8) IN IF ~legSecurityId.ok THEN Fail ELSE
    LET legLastPx == ReadBytes(legSecurityId.rest, 8) IN IF ~legLastPx.ok THEN Fail ELSE
    LET legLastQty == ReadBytes(legLastPx.rest, 4) IN IF ~legLastQty.ok THEN Fail ELSE
    LET legExecId == ReadBytes(legLastQty.rest, 4) IN IF ~legExecId.ok THEN Fail ELSE
    LET legSide == ReadBytes(legExecId.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET noQuoteEventsIndex == ReadBytes(legSide.rest, 1) IN IF ~noQuoteEventsIndex.ok THEN Fail ELSE
    LET pad6 == ReadBytes(noQuoteEventsIndex.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ legSecurityId      |-> legSecurityId.value,
         legLastPx          |-> legLastPx.value,
         legLastQty         |-> legLastQty.value,
         legExecId          |-> legExecId.value,
         legSide            |-> legSide.value,
         noQuoteEventsIndex |-> noQuoteEventsIndex.value,
         pad6               |-> pad6.value ], pad6.rest)

ZeroQuoteLegExecGrpComp ==
    [ legSecurityId      |-> [i \in 1 .. 8 |-> 0],
      legLastPx          |-> [i \in 1 .. 8 |-> 0],
      legLastQty         |-> [i \in 1 .. 4 |-> 0],
      legExecId          |-> [i \in 1 .. 4 |-> 0],
      legSide            |-> [i \in 1 .. 1 |-> 0],
      noQuoteEventsIndex |-> [i \in 1 .. 1 |-> 0],
      pad6               |-> [i \in 1 .. 6 |-> 0] ]

(* Quote Leg Exec Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedQuoteLegExecGrpComp ==
    { ZeroQuoteLegExecGrpComp }
        \cup { [ZeroQuoteLegExecGrpComp EXCEPT !.legSecurityId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteLegExecGrpComp EXCEPT !.legLastPx = one] : one \in Sample(8) }
        \cup { [ZeroQuoteLegExecGrpComp EXCEPT !.legLastQty = one] : one \in Sample(4) }
        \cup { [ZeroQuoteLegExecGrpComp EXCEPT !.legExecId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteLegExecGrpComp EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroQuoteLegExecGrpComp EXCEPT !.noQuoteEventsIndex = one] : one \in Sample(1) }
        \cup { [ZeroQuoteLegExecGrpComp EXCEPT !.pad6 = one] : one \in Sample(6) }

(* A run of Quote Leg Exec Grp Comp, written one after another *)
RECURSIVE EncodeQuoteLegExecGrpCompList(_)
EncodeQuoteLegExecGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeQuoteLegExecGrpComp(Head(messages)) \o EncodeQuoteLegExecGrpCompList(Tail(messages))

(* As many Quote Leg Exec Grp Comp as the field that counts them says *)
RECURSIVE ReadQuoteLegExecGrpCompList(_, _)
ReadQuoteLegExecGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeQuoteLegExecGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadQuoteLegExecGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Quote Leg Exec Grp Comp of each kind, for the lists that carry them *)
OneQuoteLegExecGrpComp == { ZeroQuoteLegExecGrpComp }

(***************************************************************************)
(* Quote Execution Report                                                  *)
(***************************************************************************)

QuoteExecutionReport ==
    [ pad2                : Sample(2),
      rbcHeaderMeComp     : RbcHeaderMeComp8,
      execId              : Sample(8),
      marketSegmentId     : Sample(4),
      pad1                : Sample(1),
      quoteEventGrpComp   : SampleLists(OneQuoteEventGrpComp),
      quoteLegExecGrpComp : SampleLists(OneQuoteLegExecGrpComp) ]

EncodeQuoteExecutionReport(message) ==
    message.pad2
        \o EncodeRbcHeaderMeComp8(message.rbcHeaderMeComp)
        \o message.execId
        \o message.marketSegmentId
        \o EncodeUIntLE(Len(message.quoteLegExecGrpComp), 2)
        \o EncodeUIntBE(Len(message.quoteEventGrpComp), 1)
        \o message.pad1
        \o EncodeQuoteEventGrpCompList(message.quoteEventGrpComp)
        \o EncodeQuoteLegExecGrpCompList(message.quoteLegExecGrpComp)

DecodeQuoteExecutionReport(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderMeComp == DecodeRbcHeaderMeComp8(pad2.rest) IN IF ~rbcHeaderMeComp.ok THEN Fail ELSE
    LET execId == ReadBytes(rbcHeaderMeComp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(execId.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET noLegExecs == ReadUIntLE(marketSegmentId.rest, 2) IN IF ~noLegExecs.ok THEN Fail ELSE
    LET noQuoteEvents == ReadUIntBE(noLegExecs.rest, 1) IN IF ~noQuoteEvents.ok THEN Fail ELSE
    LET pad1 == ReadBytes(noQuoteEvents.rest, 1) IN IF ~pad1.ok THEN Fail ELSE
    LET quoteEventGrpComp == ReadQuoteEventGrpCompList(pad1.rest, noQuoteEvents.value) IN IF ~quoteEventGrpComp.ok THEN Fail ELSE
    LET quoteLegExecGrpComp == ReadQuoteLegExecGrpCompList(quoteEventGrpComp.rest, noLegExecs.value) IN IF ~quoteLegExecGrpComp.ok THEN Fail ELSE
    Ok([ pad2                |-> pad2.value,
         rbcHeaderMeComp     |-> rbcHeaderMeComp.value,
         execId              |-> execId.value,
         marketSegmentId     |-> marketSegmentId.value,
         pad1                |-> pad1.value,
         quoteEventGrpComp   |-> quoteEventGrpComp.value,
         quoteLegExecGrpComp |-> quoteLegExecGrpComp.value ], quoteLegExecGrpComp.rest)

ZeroQuoteExecutionReport ==
    [ pad2                |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderMeComp     |-> ZeroRbcHeaderMeComp8,
      execId              |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId     |-> [i \in 1 .. 4 |-> 0],
      pad1                |-> [i \in 1 .. 1 |-> 0],
      quoteEventGrpComp   |-> << >>,
      quoteLegExecGrpComp |-> << >> ]

(* Quote Execution Report at zero, then each field in turn at the values it is checked at *)
CheckedQuoteExecutionReport ==
    { ZeroQuoteExecutionReport }
        \cup { [ZeroQuoteExecutionReport EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroQuoteExecutionReport EXCEPT !.rbcHeaderMeComp = one] : one \in CheckedRbcHeaderMeComp8 }
        \cup { [ZeroQuoteExecutionReport EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteExecutionReport EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteExecutionReport EXCEPT !.pad1 = one] : one \in Sample(1) }
        \cup { [ZeroQuoteExecutionReport EXCEPT !.quoteEventGrpComp = one] : one \in SampleLists(OneQuoteEventGrpComp) }
        \cup { [ZeroQuoteExecutionReport EXCEPT !.quoteLegExecGrpComp = one] : one \in SampleLists(OneQuoteLegExecGrpComp) }

(***************************************************************************)
(* Nr Response Header Me Comp: 56 bytes                                    *)
(***************************************************************************)

NrResponseHeaderMeComp13 ==
    [ requestTime     : Sample(8),
      requestOut      : Sample(8),
      trdRegTsTimeIn  : Sample(8),
      trdRegTsTimeOut : Sample(8),
      responseIn      : Sample(8),
      sendingTime     : Sample(8),
      msgSeqNum       : Sample(4),
      lastFragment    : Sample(1),
      pad3            : Sample(3) ]

EncodeNrResponseHeaderMeComp13(message) ==
    message.requestTime
        \o message.requestOut
        \o message.trdRegTsTimeIn
        \o message.trdRegTsTimeOut
        \o message.responseIn
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.lastFragment
        \o message.pad3

DecodeNrResponseHeaderMeComp13(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET requestOut == ReadBytes(requestTime.rest, 8) IN IF ~requestOut.ok THEN Fail ELSE
    LET trdRegTsTimeIn == ReadBytes(requestOut.rest, 8) IN IF ~trdRegTsTimeIn.ok THEN Fail ELSE
    LET trdRegTsTimeOut == ReadBytes(trdRegTsTimeIn.rest, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET responseIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~responseIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(responseIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(msgSeqNum.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ requestTime     |-> requestTime.value,
         requestOut      |-> requestOut.value,
         trdRegTsTimeIn  |-> trdRegTsTimeIn.value,
         trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         responseIn      |-> responseIn.value,
         sendingTime     |-> sendingTime.value,
         msgSeqNum       |-> msgSeqNum.value,
         lastFragment    |-> lastFragment.value,
         pad3            |-> pad3.value ], pad3.rest)

ZeroNrResponseHeaderMeComp13 ==
    [ requestTime     |-> [i \in 1 .. 8 |-> 0],
      requestOut      |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeIn  |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      responseIn      |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum       |-> [i \in 1 .. 4 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad3            |-> [i \in 1 .. 3 |-> 0] ]

(* Nr Response Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedNrResponseHeaderMeComp13 ==
    { ZeroNrResponseHeaderMeComp13 }
        \cup { [ZeroNrResponseHeaderMeComp13 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp13 EXCEPT !.requestOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp13 EXCEPT !.trdRegTsTimeIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp13 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp13 EXCEPT !.responseIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp13 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp13 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroNrResponseHeaderMeComp13 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroNrResponseHeaderMeComp13 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Rfq Response: 66 bytes                                                  *)
(***************************************************************************)

RfqResponse ==
    [ pad2                   : Sample(2),
      nrResponseHeaderMeComp : NrResponseHeaderMeComp13,
      execId                 : Sample(8) ]

EncodeRfqResponse(message) ==
    message.pad2
        \o EncodeNrResponseHeaderMeComp13(message.nrResponseHeaderMeComp)
        \o message.execId

DecodeRfqResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET nrResponseHeaderMeComp == DecodeNrResponseHeaderMeComp13(pad2.rest) IN IF ~nrResponseHeaderMeComp.ok THEN Fail ELSE
    LET execId == ReadBytes(nrResponseHeaderMeComp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    Ok([ pad2                   |-> pad2.value,
         nrResponseHeaderMeComp |-> nrResponseHeaderMeComp.value,
         execId                 |-> execId.value ], execId.rest)

ZeroRfqResponse ==
    [ pad2                   |-> [i \in 1 .. 2 |-> 0],
      nrResponseHeaderMeComp |-> ZeroNrResponseHeaderMeComp13,
      execId                 |-> [i \in 1 .. 8 |-> 0] ]

(* Rfq Response at zero, then each field in turn at the values it is checked at *)
CheckedRfqResponse ==
    { ZeroRfqResponse }
        \cup { [ZeroRfqResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroRfqResponse EXCEPT !.nrResponseHeaderMeComp = one] : one \in CheckedNrResponseHeaderMeComp13 }
        \cup { [ZeroRfqResponse EXCEPT !.execId = one] : one \in Sample(8) }

(***************************************************************************)
(* Nr Response Header Me Comp: 56 bytes                                    *)
(***************************************************************************)

NrResponseHeaderMeComp14 ==
    [ requestTime     : Sample(8),
      requestOut      : Sample(8),
      trdRegTsTimeIn  : Sample(8),
      trdRegTsTimeOut : Sample(8),
      responseIn      : Sample(8),
      sendingTime     : Sample(8),
      msgSeqNum       : Sample(4),
      lastFragment    : Sample(1),
      pad3            : Sample(3) ]

EncodeNrResponseHeaderMeComp14(message) ==
    message.requestTime
        \o message.requestOut
        \o message.trdRegTsTimeIn
        \o message.trdRegTsTimeOut
        \o message.responseIn
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.lastFragment
        \o message.pad3

DecodeNrResponseHeaderMeComp14(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET requestOut == ReadBytes(requestTime.rest, 8) IN IF ~requestOut.ok THEN Fail ELSE
    LET trdRegTsTimeIn == ReadBytes(requestOut.rest, 8) IN IF ~trdRegTsTimeIn.ok THEN Fail ELSE
    LET trdRegTsTimeOut == ReadBytes(trdRegTsTimeIn.rest, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET responseIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~responseIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(responseIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(msgSeqNum.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ requestTime     |-> requestTime.value,
         requestOut      |-> requestOut.value,
         trdRegTsTimeIn  |-> trdRegTsTimeIn.value,
         trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         responseIn      |-> responseIn.value,
         sendingTime     |-> sendingTime.value,
         msgSeqNum       |-> msgSeqNum.value,
         lastFragment    |-> lastFragment.value,
         pad3            |-> pad3.value ], pad3.rest)

ZeroNrResponseHeaderMeComp14 ==
    [ requestTime     |-> [i \in 1 .. 8 |-> 0],
      requestOut      |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeIn  |-> [i \in 1 .. 8 |-> 0],
      trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      responseIn      |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum       |-> [i \in 1 .. 4 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad3            |-> [i \in 1 .. 3 |-> 0] ]

(* Nr Response Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedNrResponseHeaderMeComp14 ==
    { ZeroNrResponseHeaderMeComp14 }
        \cup { [ZeroNrResponseHeaderMeComp14 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp14 EXCEPT !.requestOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp14 EXCEPT !.trdRegTsTimeIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp14 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp14 EXCEPT !.responseIn = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp14 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroNrResponseHeaderMeComp14 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroNrResponseHeaderMeComp14 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroNrResponseHeaderMeComp14 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Reject                                                                  *)
(***************************************************************************)

Reject ==
    [ pad2                   : Sample(2),
      nrResponseHeaderMeComp : NrResponseHeaderMeComp14,
      sessionRejectReason    : Sample(4),
      sessionStatus          : Sample(1),
      pad1                   : Sample(1),
      varText                : SampleBytes,
      alignmentPadding       : SampleBytes ]

EncodeReject(message) ==
    message.pad2
        \o EncodeNrResponseHeaderMeComp14(message.nrResponseHeaderMeComp)
        \o message.sessionRejectReason
        \o EncodeUIntLE(Len(message.varText), 2)
        \o message.sessionStatus
        \o message.pad1
        \o message.varText
        \o message.alignmentPadding

DecodeReject(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET nrResponseHeaderMeComp == DecodeNrResponseHeaderMeComp14(pad2.rest) IN IF ~nrResponseHeaderMeComp.ok THEN Fail ELSE
    LET sessionRejectReason == ReadBytes(nrResponseHeaderMeComp.rest, 4) IN IF ~sessionRejectReason.ok THEN Fail ELSE
    LET varTextLen == ReadUIntLE(sessionRejectReason.rest, 2) IN IF ~varTextLen.ok THEN Fail ELSE
    LET sessionStatus == ReadBytes(varTextLen.rest, 1) IN IF ~sessionStatus.ok THEN Fail ELSE
    LET pad1 == ReadBytes(sessionStatus.rest, 1) IN IF ~pad1.ok THEN Fail ELSE
    LET varText == ReadBytes(pad1.rest, varTextLen.value) IN IF ~varText.ok THEN Fail ELSE
    LET alignmentPadding == Ok(varText.rest, << >>) IN IF ~alignmentPadding.ok THEN Fail ELSE
    Ok([ pad2                   |-> pad2.value,
         nrResponseHeaderMeComp |-> nrResponseHeaderMeComp.value,
         sessionRejectReason    |-> sessionRejectReason.value,
         sessionStatus          |-> sessionStatus.value,
         pad1                   |-> pad1.value,
         varText                |-> varText.value,
         alignmentPadding       |-> alignmentPadding.value ], alignmentPadding.rest)

ZeroReject ==
    [ pad2                   |-> [i \in 1 .. 2 |-> 0],
      nrResponseHeaderMeComp |-> ZeroNrResponseHeaderMeComp14,
      sessionRejectReason    |-> [i \in 1 .. 4 |-> 0],
      sessionStatus          |-> [i \in 1 .. 1 |-> 0],
      pad1                   |-> [i \in 1 .. 1 |-> 0],
      varText                |-> << >>,
      alignmentPadding       |-> << >> ]

(* Reject at zero, then each field in turn at the values it is checked at *)
CheckedReject ==
    { ZeroReject }
        \cup { [ZeroReject EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroReject EXCEPT !.nrResponseHeaderMeComp = one] : one \in CheckedNrResponseHeaderMeComp14 }
        \cup { [ZeroReject EXCEPT !.sessionRejectReason = one] : one \in Sample(4) }
        \cup { [ZeroReject EXCEPT !.sessionStatus = one] : one \in Sample(1) }
        \cup { [ZeroReject EXCEPT !.pad1 = one] : one \in Sample(1) }
        \cup { [ZeroReject EXCEPT !.varText = one] : one \in SampleBytes }
        \cup { [ZeroReject EXCEPT !.alignmentPadding = one] : one \in SampleBytes }

(***************************************************************************)
(* Response Header Comp: 24 bytes                                          *)
(***************************************************************************)

ResponseHeaderComp7 ==
    [ requestTime : Sample(8),
      sendingTime : Sample(8),
      msgSeqNum   : Sample(4),
      pad4        : Sample(4) ]

EncodeResponseHeaderComp7(message) ==
    message.requestTime
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.pad4

DecodeResponseHeaderComp7(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(requestTime.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET pad4 == ReadBytes(msgSeqNum.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ requestTime |-> requestTime.value,
         sendingTime |-> sendingTime.value,
         msgSeqNum   |-> msgSeqNum.value,
         pad4        |-> pad4.value ], pad4.rest)

ZeroResponseHeaderComp7 ==
    [ requestTime |-> [i \in 1 .. 8 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      pad4        |-> [i \in 1 .. 4 |-> 0] ]

(* Response Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderComp7 ==
    { ZeroResponseHeaderComp7 }
        \cup { [ZeroResponseHeaderComp7 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp7 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp7 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderComp7 EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Retransmit Me Message Response: 66 bytes                                *)
(***************************************************************************)

RetransmitMeMessageResponse ==
    [ pad2                  : Sample(2),
      responseHeaderComp    : ResponseHeaderComp7,
      applTotalMessageCount : Sample(2),
      applEndMsgId          : Sample(16),
      refApplLastMsgId      : Sample(16),
      pad6                  : Sample(6) ]

EncodeRetransmitMeMessageResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderComp7(message.responseHeaderComp)
        \o message.applTotalMessageCount
        \o message.applEndMsgId
        \o message.refApplLastMsgId
        \o message.pad6

DecodeRetransmitMeMessageResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderComp == DecodeResponseHeaderComp7(pad2.rest) IN IF ~responseHeaderComp.ok THEN Fail ELSE
    LET applTotalMessageCount == ReadBytes(responseHeaderComp.rest, 2) IN IF ~applTotalMessageCount.ok THEN Fail ELSE
    LET applEndMsgId == ReadBytes(applTotalMessageCount.rest, 16) IN IF ~applEndMsgId.ok THEN Fail ELSE
    LET refApplLastMsgId == ReadBytes(applEndMsgId.rest, 16) IN IF ~refApplLastMsgId.ok THEN Fail ELSE
    LET pad6 == ReadBytes(refApplLastMsgId.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ pad2                  |-> pad2.value,
         responseHeaderComp    |-> responseHeaderComp.value,
         applTotalMessageCount |-> applTotalMessageCount.value,
         applEndMsgId          |-> applEndMsgId.value,
         refApplLastMsgId      |-> refApplLastMsgId.value,
         pad6                  |-> pad6.value ], pad6.rest)

ZeroRetransmitMeMessageResponse ==
    [ pad2                  |-> [i \in 1 .. 2 |-> 0],
      responseHeaderComp    |-> ZeroResponseHeaderComp7,
      applTotalMessageCount |-> [i \in 1 .. 2 |-> 0],
      applEndMsgId          |-> [i \in 1 .. 16 |-> 0],
      refApplLastMsgId      |-> [i \in 1 .. 16 |-> 0],
      pad6                  |-> [i \in 1 .. 6 |-> 0] ]

(* Retransmit Me Message Response at zero, then each field in turn at the values it is checked at *)
CheckedRetransmitMeMessageResponse ==
    { ZeroRetransmitMeMessageResponse }
        \cup { [ZeroRetransmitMeMessageResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroRetransmitMeMessageResponse EXCEPT !.responseHeaderComp = one] : one \in CheckedResponseHeaderComp7 }
        \cup { [ZeroRetransmitMeMessageResponse EXCEPT !.applTotalMessageCount = one] : one \in Sample(2) }
        \cup { [ZeroRetransmitMeMessageResponse EXCEPT !.applEndMsgId = one] : one \in Sample(16) }
        \cup { [ZeroRetransmitMeMessageResponse EXCEPT !.refApplLastMsgId = one] : one \in Sample(16) }
        \cup { [ZeroRetransmitMeMessageResponse EXCEPT !.pad6 = one] : one \in Sample(6) }

(***************************************************************************)
(* Response Header Comp: 24 bytes                                          *)
(***************************************************************************)

ResponseHeaderComp8 ==
    [ requestTime : Sample(8),
      sendingTime : Sample(8),
      msgSeqNum   : Sample(4),
      pad4        : Sample(4) ]

EncodeResponseHeaderComp8(message) ==
    message.requestTime
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.pad4

DecodeResponseHeaderComp8(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(requestTime.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET pad4 == ReadBytes(msgSeqNum.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ requestTime |-> requestTime.value,
         sendingTime |-> sendingTime.value,
         msgSeqNum   |-> msgSeqNum.value,
         pad4        |-> pad4.value ], pad4.rest)

ZeroResponseHeaderComp8 ==
    [ requestTime |-> [i \in 1 .. 8 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      pad4        |-> [i \in 1 .. 4 |-> 0] ]

(* Response Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderComp8 ==
    { ZeroResponseHeaderComp8 }
        \cup { [ZeroResponseHeaderComp8 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp8 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp8 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderComp8 EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Retransmit Response: 50 bytes                                           *)
(***************************************************************************)

RetransmitResponse ==
    [ pad2                  : Sample(2),
      responseHeaderComp    : ResponseHeaderComp8,
      applEndSeqNum         : Sample(8),
      refApplLastSeqNum     : Sample(8),
      applTotalMessageCount : Sample(2),
      pad6                  : Sample(6) ]

EncodeRetransmitResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderComp8(message.responseHeaderComp)
        \o message.applEndSeqNum
        \o message.refApplLastSeqNum
        \o message.applTotalMessageCount
        \o message.pad6

DecodeRetransmitResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderComp == DecodeResponseHeaderComp8(pad2.rest) IN IF ~responseHeaderComp.ok THEN Fail ELSE
    LET applEndSeqNum == ReadBytes(responseHeaderComp.rest, 8) IN IF ~applEndSeqNum.ok THEN Fail ELSE
    LET refApplLastSeqNum == ReadBytes(applEndSeqNum.rest, 8) IN IF ~refApplLastSeqNum.ok THEN Fail ELSE
    LET applTotalMessageCount == ReadBytes(refApplLastSeqNum.rest, 2) IN IF ~applTotalMessageCount.ok THEN Fail ELSE
    LET pad6 == ReadBytes(applTotalMessageCount.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ pad2                  |-> pad2.value,
         responseHeaderComp    |-> responseHeaderComp.value,
         applEndSeqNum         |-> applEndSeqNum.value,
         refApplLastSeqNum     |-> refApplLastSeqNum.value,
         applTotalMessageCount |-> applTotalMessageCount.value,
         pad6                  |-> pad6.value ], pad6.rest)

ZeroRetransmitResponse ==
    [ pad2                  |-> [i \in 1 .. 2 |-> 0],
      responseHeaderComp    |-> ZeroResponseHeaderComp8,
      applEndSeqNum         |-> [i \in 1 .. 8 |-> 0],
      refApplLastSeqNum     |-> [i \in 1 .. 8 |-> 0],
      applTotalMessageCount |-> [i \in 1 .. 2 |-> 0],
      pad6                  |-> [i \in 1 .. 6 |-> 0] ]

(* Retransmit Response at zero, then each field in turn at the values it is checked at *)
CheckedRetransmitResponse ==
    { ZeroRetransmitResponse }
        \cup { [ZeroRetransmitResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroRetransmitResponse EXCEPT !.responseHeaderComp = one] : one \in CheckedResponseHeaderComp8 }
        \cup { [ZeroRetransmitResponse EXCEPT !.applEndSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRetransmitResponse EXCEPT !.refApplLastSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRetransmitResponse EXCEPT !.applTotalMessageCount = one] : one \in Sample(2) }
        \cup { [ZeroRetransmitResponse EXCEPT !.pad6 = one] : one \in Sample(6) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp5 ==
    [ sendingTime    : Sample(8),
      applSeqNum     : Sample(8),
      applSubId      : Sample(4),
      partitionId    : Sample(2),
      applResendFlag : Sample(1),
      applId         : Sample(1),
      lastFragment   : Sample(1),
      pad7           : Sample(7) ]

EncodeRbcHeaderComp5(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.applSubId
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderComp5(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET applSubId == ReadBytes(applSeqNum.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ sendingTime    |-> sendingTime.value,
         applSeqNum     |-> applSeqNum.value,
         applSubId      |-> applSubId.value,
         partitionId    |-> partitionId.value,
         applResendFlag |-> applResendFlag.value,
         applId         |-> applId.value,
         lastFragment   |-> lastFragment.value,
         pad7           |-> pad7.value ], pad7.rest)

ZeroRbcHeaderComp5 ==
    [ sendingTime    |-> [i \in 1 .. 8 |-> 0],
      applSeqNum     |-> [i \in 1 .. 8 |-> 0],
      applSubId      |-> [i \in 1 .. 4 |-> 0],
      partitionId    |-> [i \in 1 .. 2 |-> 0],
      applResendFlag |-> [i \in 1 .. 1 |-> 0],
      applId         |-> [i \in 1 .. 1 |-> 0],
      lastFragment   |-> [i \in 1 .. 1 |-> 0],
      pad7           |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp5 ==
    { ZeroRbcHeaderComp5 }
        \cup { [ZeroRbcHeaderComp5 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp5 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp5 EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp5 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp5 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp5 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp5 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp5 EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Risk Notification Broadcast: 82 bytes                                   *)
(***************************************************************************)

RiskNotificationBroadcast ==
    [ pad2                             : Sample(2),
      rbcHeaderComp                    : RbcHeaderComp5,
      transactTime                     : Sample(8),
      tradeDate                        : Sample(4),
      partyDetailIdExecutingUnit       : Sample(4),
      requestingPartyIdExecutingSystem : Sample(4),
      marketId                         : Sample(2),
      listUpdateAction                 : Sample(1),
      riskLimitAction                  : Sample(1),
      requestingPartyEnteringFirm      : Sample(9),
      requestingPartyClearingFirm      : Sample(9),
      pad6                             : Sample(6) ]

EncodeRiskNotificationBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderComp5(message.rbcHeaderComp)
        \o message.transactTime
        \o message.tradeDate
        \o message.partyDetailIdExecutingUnit
        \o message.requestingPartyIdExecutingSystem
        \o message.marketId
        \o message.listUpdateAction
        \o message.riskLimitAction
        \o message.requestingPartyEnteringFirm
        \o message.requestingPartyClearingFirm
        \o message.pad6

DecodeRiskNotificationBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp5(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET transactTime == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(transactTime.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    LET partyDetailIdExecutingUnit == ReadBytes(tradeDate.rest, 4) IN IF ~partyDetailIdExecutingUnit.ok THEN Fail ELSE
    LET requestingPartyIdExecutingSystem == ReadBytes(partyDetailIdExecutingUnit.rest, 4) IN IF ~requestingPartyIdExecutingSystem.ok THEN Fail ELSE
    LET marketId == ReadBytes(requestingPartyIdExecutingSystem.rest, 2) IN IF ~marketId.ok THEN Fail ELSE
    LET listUpdateAction == ReadBytes(marketId.rest, 1) IN IF ~listUpdateAction.ok THEN Fail ELSE
    LET riskLimitAction == ReadBytes(listUpdateAction.rest, 1) IN IF ~riskLimitAction.ok THEN Fail ELSE
    LET requestingPartyEnteringFirm == ReadBytes(riskLimitAction.rest, 9) IN IF ~requestingPartyEnteringFirm.ok THEN Fail ELSE
    LET requestingPartyClearingFirm == ReadBytes(requestingPartyEnteringFirm.rest, 9) IN IF ~requestingPartyClearingFirm.ok THEN Fail ELSE
    LET pad6 == ReadBytes(requestingPartyClearingFirm.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ pad2                             |-> pad2.value,
         rbcHeaderComp                    |-> rbcHeaderComp.value,
         transactTime                     |-> transactTime.value,
         tradeDate                        |-> tradeDate.value,
         partyDetailIdExecutingUnit       |-> partyDetailIdExecutingUnit.value,
         requestingPartyIdExecutingSystem |-> requestingPartyIdExecutingSystem.value,
         marketId                         |-> marketId.value,
         listUpdateAction                 |-> listUpdateAction.value,
         riskLimitAction                  |-> riskLimitAction.value,
         requestingPartyEnteringFirm      |-> requestingPartyEnteringFirm.value,
         requestingPartyClearingFirm      |-> requestingPartyClearingFirm.value,
         pad6                             |-> pad6.value ], pad6.rest)

ZeroRiskNotificationBroadcast ==
    [ pad2                             |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp                    |-> ZeroRbcHeaderComp5,
      transactTime                     |-> [i \in 1 .. 8 |-> 0],
      tradeDate                        |-> [i \in 1 .. 4 |-> 0],
      partyDetailIdExecutingUnit       |-> [i \in 1 .. 4 |-> 0],
      requestingPartyIdExecutingSystem |-> [i \in 1 .. 4 |-> 0],
      marketId                         |-> [i \in 1 .. 2 |-> 0],
      listUpdateAction                 |-> [i \in 1 .. 1 |-> 0],
      riskLimitAction                  |-> [i \in 1 .. 1 |-> 0],
      requestingPartyEnteringFirm      |-> [i \in 1 .. 9 |-> 0],
      requestingPartyClearingFirm      |-> [i \in 1 .. 9 |-> 0],
      pad6                             |-> [i \in 1 .. 6 |-> 0] ]

(* Risk Notification Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedRiskNotificationBroadcast ==
    { ZeroRiskNotificationBroadcast }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp5 }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.tradeDate = one] : one \in Sample(4) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.partyDetailIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.requestingPartyIdExecutingSystem = one] : one \in Sample(4) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.marketId = one] : one \in Sample(2) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.listUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.riskLimitAction = one] : one \in Sample(1) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.requestingPartyEnteringFirm = one] : one \in Sample(9) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.requestingPartyClearingFirm = one] : one \in Sample(9) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.pad6 = one] : one \in Sample(6) }

(***************************************************************************)
(* Nrbc Header Comp: 16 bytes                                              *)
(***************************************************************************)

NrbcHeaderComp ==
    [ sendingTime  : Sample(8),
      applSubId    : Sample(4),
      applId       : Sample(1),
      lastFragment : Sample(1),
      pad2         : Sample(2) ]

EncodeNrbcHeaderComp(message) ==
    message.sendingTime
        \o message.applSubId
        \o message.applId
        \o message.lastFragment
        \o message.pad2

DecodeNrbcHeaderComp(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSubId == ReadBytes(sendingTime.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET applId == ReadBytes(applSubId.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad2 == ReadBytes(lastFragment.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    Ok([ sendingTime  |-> sendingTime.value,
         applSubId    |-> applSubId.value,
         applId       |-> applId.value,
         lastFragment |-> lastFragment.value,
         pad2         |-> pad2.value ], pad2.rest)

ZeroNrbcHeaderComp ==
    [ sendingTime  |-> [i \in 1 .. 8 |-> 0],
      applSubId    |-> [i \in 1 .. 4 |-> 0],
      applId       |-> [i \in 1 .. 1 |-> 0],
      lastFragment |-> [i \in 1 .. 1 |-> 0],
      pad2         |-> [i \in 1 .. 2 |-> 0] ]

(* Nrbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedNrbcHeaderComp ==
    { ZeroNrbcHeaderComp }
        \cup { [ZeroNrbcHeaderComp EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroNrbcHeaderComp EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroNrbcHeaderComp EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroNrbcHeaderComp EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroNrbcHeaderComp EXCEPT !.pad2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Service Availability Broadcast: 50 bytes                                *)
(***************************************************************************)

ServiceAvailabilityBroadcast ==
    [ pad2                       : Sample(2),
      nrbcHeaderComp             : NrbcHeaderComp,
      matchingEngineTradeDate    : Sample(4),
      tradeManagerTradeDate      : Sample(4),
      applSeqTradeDate           : Sample(4),
      t7EntryServiceTradeDate    : Sample(4),
      t7EntryServiceRtmTradeDate : Sample(4),
      partitionId                : Sample(2),
      matchingEngineStatus       : Sample(1),
      tradeManagerStatus         : Sample(1),
      applSeqStatus              : Sample(1),
      t7EntryServiceStatus       : Sample(1),
      t7EntryServiceRtmStatus    : Sample(1),
      pad5                       : Sample(5) ]

EncodeServiceAvailabilityBroadcast(message) ==
    message.pad2
        \o EncodeNrbcHeaderComp(message.nrbcHeaderComp)
        \o message.matchingEngineTradeDate
        \o message.tradeManagerTradeDate
        \o message.applSeqTradeDate
        \o message.t7EntryServiceTradeDate
        \o message.t7EntryServiceRtmTradeDate
        \o message.partitionId
        \o message.matchingEngineStatus
        \o message.tradeManagerStatus
        \o message.applSeqStatus
        \o message.t7EntryServiceStatus
        \o message.t7EntryServiceRtmStatus
        \o message.pad5

DecodeServiceAvailabilityBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET nrbcHeaderComp == DecodeNrbcHeaderComp(pad2.rest) IN IF ~nrbcHeaderComp.ok THEN Fail ELSE
    LET matchingEngineTradeDate == ReadBytes(nrbcHeaderComp.rest, 4) IN IF ~matchingEngineTradeDate.ok THEN Fail ELSE
    LET tradeManagerTradeDate == ReadBytes(matchingEngineTradeDate.rest, 4) IN IF ~tradeManagerTradeDate.ok THEN Fail ELSE
    LET applSeqTradeDate == ReadBytes(tradeManagerTradeDate.rest, 4) IN IF ~applSeqTradeDate.ok THEN Fail ELSE
    LET t7EntryServiceTradeDate == ReadBytes(applSeqTradeDate.rest, 4) IN IF ~t7EntryServiceTradeDate.ok THEN Fail ELSE
    LET t7EntryServiceRtmTradeDate == ReadBytes(t7EntryServiceTradeDate.rest, 4) IN IF ~t7EntryServiceRtmTradeDate.ok THEN Fail ELSE
    LET partitionId == ReadBytes(t7EntryServiceRtmTradeDate.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET matchingEngineStatus == ReadBytes(partitionId.rest, 1) IN IF ~matchingEngineStatus.ok THEN Fail ELSE
    LET tradeManagerStatus == ReadBytes(matchingEngineStatus.rest, 1) IN IF ~tradeManagerStatus.ok THEN Fail ELSE
    LET applSeqStatus == ReadBytes(tradeManagerStatus.rest, 1) IN IF ~applSeqStatus.ok THEN Fail ELSE
    LET t7EntryServiceStatus == ReadBytes(applSeqStatus.rest, 1) IN IF ~t7EntryServiceStatus.ok THEN Fail ELSE
    LET t7EntryServiceRtmStatus == ReadBytes(t7EntryServiceStatus.rest, 1) IN IF ~t7EntryServiceRtmStatus.ok THEN Fail ELSE
    LET pad5 == ReadBytes(t7EntryServiceRtmStatus.rest, 5) IN IF ~pad5.ok THEN Fail ELSE
    Ok([ pad2                       |-> pad2.value,
         nrbcHeaderComp             |-> nrbcHeaderComp.value,
         matchingEngineTradeDate    |-> matchingEngineTradeDate.value,
         tradeManagerTradeDate      |-> tradeManagerTradeDate.value,
         applSeqTradeDate           |-> applSeqTradeDate.value,
         t7EntryServiceTradeDate    |-> t7EntryServiceTradeDate.value,
         t7EntryServiceRtmTradeDate |-> t7EntryServiceRtmTradeDate.value,
         partitionId                |-> partitionId.value,
         matchingEngineStatus       |-> matchingEngineStatus.value,
         tradeManagerStatus         |-> tradeManagerStatus.value,
         applSeqStatus              |-> applSeqStatus.value,
         t7EntryServiceStatus       |-> t7EntryServiceStatus.value,
         t7EntryServiceRtmStatus    |-> t7EntryServiceRtmStatus.value,
         pad5                       |-> pad5.value ], pad5.rest)

ZeroServiceAvailabilityBroadcast ==
    [ pad2                       |-> [i \in 1 .. 2 |-> 0],
      nrbcHeaderComp             |-> ZeroNrbcHeaderComp,
      matchingEngineTradeDate    |-> [i \in 1 .. 4 |-> 0],
      tradeManagerTradeDate      |-> [i \in 1 .. 4 |-> 0],
      applSeqTradeDate           |-> [i \in 1 .. 4 |-> 0],
      t7EntryServiceTradeDate    |-> [i \in 1 .. 4 |-> 0],
      t7EntryServiceRtmTradeDate |-> [i \in 1 .. 4 |-> 0],
      partitionId                |-> [i \in 1 .. 2 |-> 0],
      matchingEngineStatus       |-> [i \in 1 .. 1 |-> 0],
      tradeManagerStatus         |-> [i \in 1 .. 1 |-> 0],
      applSeqStatus              |-> [i \in 1 .. 1 |-> 0],
      t7EntryServiceStatus       |-> [i \in 1 .. 1 |-> 0],
      t7EntryServiceRtmStatus    |-> [i \in 1 .. 1 |-> 0],
      pad5                       |-> [i \in 1 .. 5 |-> 0] ]

(* Service Availability Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedServiceAvailabilityBroadcast ==
    { ZeroServiceAvailabilityBroadcast }
        \cup { [ZeroServiceAvailabilityBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroServiceAvailabilityBroadcast EXCEPT !.nrbcHeaderComp = one] : one \in CheckedNrbcHeaderComp }
        \cup { [ZeroServiceAvailabilityBroadcast EXCEPT !.matchingEngineTradeDate = one] : one \in Sample(4) }
        \cup { [ZeroServiceAvailabilityBroadcast EXCEPT !.tradeManagerTradeDate = one] : one \in Sample(4) }
        \cup { [ZeroServiceAvailabilityBroadcast EXCEPT !.applSeqTradeDate = one] : one \in Sample(4) }
        \cup { [ZeroServiceAvailabilityBroadcast EXCEPT !.t7EntryServiceTradeDate = one] : one \in Sample(4) }
        \cup { [ZeroServiceAvailabilityBroadcast EXCEPT !.t7EntryServiceRtmTradeDate = one] : one \in Sample(4) }
        \cup { [ZeroServiceAvailabilityBroadcast EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroServiceAvailabilityBroadcast EXCEPT !.matchingEngineStatus = one] : one \in Sample(1) }
        \cup { [ZeroServiceAvailabilityBroadcast EXCEPT !.tradeManagerStatus = one] : one \in Sample(1) }
        \cup { [ZeroServiceAvailabilityBroadcast EXCEPT !.applSeqStatus = one] : one \in Sample(1) }
        \cup { [ZeroServiceAvailabilityBroadcast EXCEPT !.t7EntryServiceStatus = one] : one \in Sample(1) }
        \cup { [ZeroServiceAvailabilityBroadcast EXCEPT !.t7EntryServiceRtmStatus = one] : one \in Sample(1) }
        \cup { [ZeroServiceAvailabilityBroadcast EXCEPT !.pad5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Response Header Comp: 24 bytes                                          *)
(***************************************************************************)

ResponseHeaderComp9 ==
    [ requestTime : Sample(8),
      sendingTime : Sample(8),
      msgSeqNum   : Sample(4),
      pad4        : Sample(4) ]

EncodeResponseHeaderComp9(message) ==
    message.requestTime
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.pad4

DecodeResponseHeaderComp9(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(requestTime.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET pad4 == ReadBytes(msgSeqNum.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ requestTime |-> requestTime.value,
         sendingTime |-> sendingTime.value,
         msgSeqNum   |-> msgSeqNum.value,
         pad4        |-> pad4.value ], pad4.rest)

ZeroResponseHeaderComp9 ==
    [ requestTime |-> [i \in 1 .. 8 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      pad4        |-> [i \in 1 .. 4 |-> 0] ]

(* Response Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderComp9 ==
    { ZeroResponseHeaderComp9 }
        \cup { [ZeroResponseHeaderComp9 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp9 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp9 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderComp9 EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Subscribe Response: 34 bytes                                            *)
(***************************************************************************)

SubscribeResponse ==
    [ pad2               : Sample(2),
      responseHeaderComp : ResponseHeaderComp9,
      applSubId          : Sample(4),
      pad4               : Sample(4) ]

EncodeSubscribeResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderComp9(message.responseHeaderComp)
        \o message.applSubId
        \o message.pad4

DecodeSubscribeResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderComp == DecodeResponseHeaderComp9(pad2.rest) IN IF ~responseHeaderComp.ok THEN Fail ELSE
    LET applSubId == ReadBytes(responseHeaderComp.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET pad4 == ReadBytes(applSubId.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ pad2               |-> pad2.value,
         responseHeaderComp |-> responseHeaderComp.value,
         applSubId          |-> applSubId.value,
         pad4               |-> pad4.value ], pad4.rest)

ZeroSubscribeResponse ==
    [ pad2               |-> [i \in 1 .. 2 |-> 0],
      responseHeaderComp |-> ZeroResponseHeaderComp9,
      applSubId          |-> [i \in 1 .. 4 |-> 0],
      pad4               |-> [i \in 1 .. 4 |-> 0] ]

(* Subscribe Response at zero, then each field in turn at the values it is checked at *)
CheckedSubscribeResponse ==
    { ZeroSubscribeResponse }
        \cup { [ZeroSubscribeResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroSubscribeResponse EXCEPT !.responseHeaderComp = one] : one \in CheckedResponseHeaderComp9 }
        \cup { [ZeroSubscribeResponse EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroSubscribeResponse EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp6 ==
    [ sendingTime    : Sample(8),
      applSeqNum     : Sample(8),
      applSubId      : Sample(4),
      partitionId    : Sample(2),
      applResendFlag : Sample(1),
      applId         : Sample(1),
      lastFragment   : Sample(1),
      pad7           : Sample(7) ]

EncodeRbcHeaderComp6(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.applSubId
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderComp6(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET applSubId == ReadBytes(applSeqNum.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ sendingTime    |-> sendingTime.value,
         applSeqNum     |-> applSeqNum.value,
         applSubId      |-> applSubId.value,
         partitionId    |-> partitionId.value,
         applResendFlag |-> applResendFlag.value,
         applId         |-> applId.value,
         lastFragment   |-> lastFragment.value,
         pad7           |-> pad7.value ], pad7.rest)

ZeroRbcHeaderComp6 ==
    [ sendingTime    |-> [i \in 1 .. 8 |-> 0],
      applSeqNum     |-> [i \in 1 .. 8 |-> 0],
      applSubId      |-> [i \in 1 .. 4 |-> 0],
      partitionId    |-> [i \in 1 .. 2 |-> 0],
      applResendFlag |-> [i \in 1 .. 1 |-> 0],
      applId         |-> [i \in 1 .. 1 |-> 0],
      lastFragment   |-> [i \in 1 .. 1 |-> 0],
      pad7           |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp6 ==
    { ZeroRbcHeaderComp6 }
        \cup { [ZeroRbcHeaderComp6 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp6 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp6 EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp6 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp6 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp6 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp6 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp6 EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Instrument Event Grp Comp: 8 bytes                                      *)
(***************************************************************************)

InstrumentEventGrpComp ==
    [ eventDate : Sample(4),
      eventType : Sample(1),
      pad3      : Sample(3) ]

EncodeInstrumentEventGrpComp(message) ==
    message.eventDate
        \o message.eventType
        \o message.pad3

DecodeInstrumentEventGrpComp(bytes) ==
    LET eventDate == ReadBytes(bytes, 4) IN IF ~eventDate.ok THEN Fail ELSE
    LET eventType == ReadBytes(eventDate.rest, 1) IN IF ~eventType.ok THEN Fail ELSE
    LET pad3 == ReadBytes(eventType.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ eventDate |-> eventDate.value,
         eventType |-> eventType.value,
         pad3      |-> pad3.value ], pad3.rest)

ZeroInstrumentEventGrpComp ==
    [ eventDate |-> [i \in 1 .. 4 |-> 0],
      eventType |-> [i \in 1 .. 1 |-> 0],
      pad3      |-> [i \in 1 .. 3 |-> 0] ]

(* Instrument Event Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentEventGrpComp ==
    { ZeroInstrumentEventGrpComp }
        \cup { [ZeroInstrumentEventGrpComp EXCEPT !.eventDate = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentEventGrpComp EXCEPT !.eventType = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentEventGrpComp EXCEPT !.pad3 = one] : one \in Sample(3) }

(* A run of Instrument Event Grp Comp, written one after another *)
RECURSIVE EncodeInstrumentEventGrpCompList(_)
EncodeInstrumentEventGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstrumentEventGrpComp(Head(messages)) \o EncodeInstrumentEventGrpCompList(Tail(messages))

(* As many Instrument Event Grp Comp as the field that counts them says *)
RECURSIVE ReadInstrumentEventGrpCompList(_, _)
ReadInstrumentEventGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstrumentEventGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstrumentEventGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Instrument Event Grp Comp of each kind, for the lists that carry them *)
OneInstrumentEventGrpComp == { ZeroInstrumentEventGrpComp }

(***************************************************************************)
(* Instrument Attribute Grp Comp: 40 bytes                                 *)
(***************************************************************************)

InstrumentAttributeGrpComp ==
    [ instrAttribType  : Sample(1),
      instrAttribValue : Sample(32),
      pad7             : Sample(7) ]

EncodeInstrumentAttributeGrpComp(message) ==
    message.instrAttribType
        \o message.instrAttribValue
        \o message.pad7

DecodeInstrumentAttributeGrpComp(bytes) ==
    LET instrAttribType == ReadBytes(bytes, 1) IN IF ~instrAttribType.ok THEN Fail ELSE
    LET instrAttribValue == ReadBytes(instrAttribType.rest, 32) IN IF ~instrAttribValue.ok THEN Fail ELSE
    LET pad7 == ReadBytes(instrAttribValue.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ instrAttribType  |-> instrAttribType.value,
         instrAttribValue |-> instrAttribValue.value,
         pad7             |-> pad7.value ], pad7.rest)

ZeroInstrumentAttributeGrpComp ==
    [ instrAttribType  |-> [i \in 1 .. 1 |-> 0],
      instrAttribValue |-> [i \in 1 .. 32 |-> 0],
      pad7             |-> [i \in 1 .. 7 |-> 0] ]

(* Instrument Attribute Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentAttributeGrpComp ==
    { ZeroInstrumentAttributeGrpComp }
        \cup { [ZeroInstrumentAttributeGrpComp EXCEPT !.instrAttribType = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentAttributeGrpComp EXCEPT !.instrAttribValue = one] : one \in Sample(32) }
        \cup { [ZeroInstrumentAttributeGrpComp EXCEPT !.pad7 = one] : one \in Sample(7) }

(* A run of Instrument Attribute Grp Comp, written one after another *)
RECURSIVE EncodeInstrumentAttributeGrpCompList(_)
EncodeInstrumentAttributeGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstrumentAttributeGrpComp(Head(messages)) \o EncodeInstrumentAttributeGrpCompList(Tail(messages))

(* As many Instrument Attribute Grp Comp as the field that counts them says *)
RECURSIVE ReadInstrumentAttributeGrpCompList(_, _)
ReadInstrumentAttributeGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstrumentAttributeGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstrumentAttributeGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Instrument Attribute Grp Comp of each kind, for the lists that carry them *)
OneInstrumentAttributeGrpComp == { ZeroInstrumentAttributeGrpComp }

(***************************************************************************)
(* Underlying Stip Grp Comp: 40 bytes                                      *)
(***************************************************************************)

UnderlyingStipGrpComp ==
    [ underlyingStipValue : Sample(32),
      underlyingStipType  : Sample(7),
      pad1                : Sample(1) ]

EncodeUnderlyingStipGrpComp(message) ==
    message.underlyingStipValue
        \o message.underlyingStipType
        \o message.pad1

DecodeUnderlyingStipGrpComp(bytes) ==
    LET underlyingStipValue == ReadBytes(bytes, 32) IN IF ~underlyingStipValue.ok THEN Fail ELSE
    LET underlyingStipType == ReadBytes(underlyingStipValue.rest, 7) IN IF ~underlyingStipType.ok THEN Fail ELSE
    LET pad1 == ReadBytes(underlyingStipType.rest, 1) IN IF ~pad1.ok THEN Fail ELSE
    Ok([ underlyingStipValue |-> underlyingStipValue.value,
         underlyingStipType  |-> underlyingStipType.value,
         pad1                |-> pad1.value ], pad1.rest)

ZeroUnderlyingStipGrpComp ==
    [ underlyingStipValue |-> [i \in 1 .. 32 |-> 0],
      underlyingStipType  |-> [i \in 1 .. 7 |-> 0],
      pad1                |-> [i \in 1 .. 1 |-> 0] ]

(* Underlying Stip Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedUnderlyingStipGrpComp ==
    { ZeroUnderlyingStipGrpComp }
        \cup { [ZeroUnderlyingStipGrpComp EXCEPT !.underlyingStipValue = one] : one \in Sample(32) }
        \cup { [ZeroUnderlyingStipGrpComp EXCEPT !.underlyingStipType = one] : one \in Sample(7) }
        \cup { [ZeroUnderlyingStipGrpComp EXCEPT !.pad1 = one] : one \in Sample(1) }

(* A run of Underlying Stip Grp Comp, written one after another *)
RECURSIVE EncodeUnderlyingStipGrpCompList(_)
EncodeUnderlyingStipGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeUnderlyingStipGrpComp(Head(messages)) \o EncodeUnderlyingStipGrpCompList(Tail(messages))

(* As many Underlying Stip Grp Comp as the field that counts them says *)
RECURSIVE ReadUnderlyingStipGrpCompList(_, _)
ReadUnderlyingStipGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeUnderlyingStipGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadUnderlyingStipGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Underlying Stip Grp Comp of each kind, for the lists that carry them *)
OneUnderlyingStipGrpComp == { ZeroUnderlyingStipGrpComp }

(***************************************************************************)
(* Tes Approve Broadcast                                                   *)
(***************************************************************************)

TesApproveBroadcast ==
    [ pad2                        : Sample(2),
      rbcHeaderComp               : RbcHeaderComp6,
      securityId                  : Sample(8),
      lastPx                      : Sample(8),
      transactTime                : Sample(8),
      underlyingPx                : Sample(8),
      underlyingQty               : Sample(8),
      transBkdTime                : Sample(8),
      relatedClosePrice           : Sample(8),
      marketSegmentId             : Sample(4),
      packageId                   : Sample(4),
      tesExecId                   : Sample(4),
      allocQty                    : Sample(4),
      allocId                     : Sample(4),
      underlyingSettlementDate    : Sample(4),
      underlyingMaturityDate      : Sample(4),
      relatedTradeId              : Sample(4),
      relatedMarketSegmentId      : Sample(4),
      relatedTradeQuantity        : Sample(4),
      trdType                     : Sample(2),
      side                        : Sample(1),
      tradePublishIndicator       : Sample(1),
      productComplex              : Sample(1),
      tradeReportType             : Sample(1),
      tradingCapacity             : Sample(1),
      partyIdSettlementLocation   : Sample(1),
      tradeAllocStatus            : Sample(1),
      hedgeType                   : Sample(1),
      messageEventSource          : Sample(1),
      tradeReportId               : Sample(20),
      partyExecutingFirm          : Sample(5),
      partyExecutingTrader        : Sample(6),
      partyIdEnteringFirm         : Sample(1),
      partyEnteringTrader         : Sample(6),
      positionEffect              : Sample(1),
      rootPartyExecutingFirm      : Sample(5),
      rootPartyExecutingTrader    : Sample(6),
      freeText1                   : Sample(12),
      freeText2                   : Sample(12),
      freeText3                   : Sample(12),
      partyIdTakeUpTradingFirm    : Sample(5),
      account                     : Sample(2),
      partyIdPositionAccount      : Sample(32),
      partyIdOrderOriginationFirm : Sample(7),
      partyIdBeneficiary          : Sample(9),
      partyIdLocationId           : Sample(2),
      custOrderHandlingInst       : Sample(1),
      complianceText              : Sample(20),
      underlyingSecurityId        : Sample(12),
      underlyingSecurityDesc      : Sample(30),
      underlyingCurrency          : Sample(3),
      underlyingIssuer            : Sample(30),
      pad3                        : Sample(3),
      instrumentEventGrpComp      : SampleLists(OneInstrumentEventGrpComp),
      instrumentAttributeGrpComp  : SampleLists(OneInstrumentAttributeGrpComp),
      underlyingStipGrpComp       : SampleLists(OneUnderlyingStipGrpComp) ]

EncodeTesApproveBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderComp6(message.rbcHeaderComp)
        \o message.securityId
        \o message.lastPx
        \o message.transactTime
        \o message.underlyingPx
        \o message.underlyingQty
        \o message.transBkdTime
        \o message.relatedClosePrice
        \o message.marketSegmentId
        \o message.packageId
        \o message.tesExecId
        \o message.allocQty
        \o message.allocId
        \o message.underlyingSettlementDate
        \o message.underlyingMaturityDate
        \o message.relatedTradeId
        \o message.relatedMarketSegmentId
        \o message.relatedTradeQuantity
        \o message.trdType
        \o message.side
        \o message.tradePublishIndicator
        \o message.productComplex
        \o message.tradeReportType
        \o message.tradingCapacity
        \o message.partyIdSettlementLocation
        \o message.tradeAllocStatus
        \o message.hedgeType
        \o EncodeUIntBE(Len(message.instrumentEventGrpComp), 1)
        \o EncodeUIntBE(Len(message.instrumentAttributeGrpComp), 1)
        \o EncodeUIntBE(Len(message.underlyingStipGrpComp), 1)
        \o message.messageEventSource
        \o message.tradeReportId
        \o message.partyExecutingFirm
        \o message.partyExecutingTrader
        \o message.partyIdEnteringFirm
        \o message.partyEnteringTrader
        \o message.positionEffect
        \o message.rootPartyExecutingFirm
        \o message.rootPartyExecutingTrader
        \o message.freeText1
        \o message.freeText2
        \o message.freeText3
        \o message.partyIdTakeUpTradingFirm
        \o message.account
        \o message.partyIdPositionAccount
        \o message.partyIdOrderOriginationFirm
        \o message.partyIdBeneficiary
        \o message.partyIdLocationId
        \o message.custOrderHandlingInst
        \o message.complianceText
        \o message.underlyingSecurityId
        \o message.underlyingSecurityDesc
        \o message.underlyingCurrency
        \o message.underlyingIssuer
        \o message.pad3
        \o EncodeInstrumentEventGrpCompList(message.instrumentEventGrpComp)
        \o EncodeInstrumentAttributeGrpCompList(message.instrumentAttributeGrpComp)
        \o EncodeUnderlyingStipGrpCompList(message.underlyingStipGrpComp)

DecodeTesApproveBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp6(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET securityId == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET lastPx == ReadBytes(securityId.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET transactTime == ReadBytes(lastPx.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET underlyingPx == ReadBytes(transactTime.rest, 8) IN IF ~underlyingPx.ok THEN Fail ELSE
    LET underlyingQty == ReadBytes(underlyingPx.rest, 8) IN IF ~underlyingQty.ok THEN Fail ELSE
    LET transBkdTime == ReadBytes(underlyingQty.rest, 8) IN IF ~transBkdTime.ok THEN Fail ELSE
    LET relatedClosePrice == ReadBytes(transBkdTime.rest, 8) IN IF ~relatedClosePrice.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(relatedClosePrice.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET packageId == ReadBytes(marketSegmentId.rest, 4) IN IF ~packageId.ok THEN Fail ELSE
    LET tesExecId == ReadBytes(packageId.rest, 4) IN IF ~tesExecId.ok THEN Fail ELSE
    LET allocQty == ReadBytes(tesExecId.rest, 4) IN IF ~allocQty.ok THEN Fail ELSE
    LET allocId == ReadBytes(allocQty.rest, 4) IN IF ~allocId.ok THEN Fail ELSE
    LET underlyingSettlementDate == ReadBytes(allocId.rest, 4) IN IF ~underlyingSettlementDate.ok THEN Fail ELSE
    LET underlyingMaturityDate == ReadBytes(underlyingSettlementDate.rest, 4) IN IF ~underlyingMaturityDate.ok THEN Fail ELSE
    LET relatedTradeId == ReadBytes(underlyingMaturityDate.rest, 4) IN IF ~relatedTradeId.ok THEN Fail ELSE
    LET relatedMarketSegmentId == ReadBytes(relatedTradeId.rest, 4) IN IF ~relatedMarketSegmentId.ok THEN Fail ELSE
    LET relatedTradeQuantity == ReadBytes(relatedMarketSegmentId.rest, 4) IN IF ~relatedTradeQuantity.ok THEN Fail ELSE
    LET trdType == ReadBytes(relatedTradeQuantity.rest, 2) IN IF ~trdType.ok THEN Fail ELSE
    LET side == ReadBytes(trdType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET tradePublishIndicator == ReadBytes(side.rest, 1) IN IF ~tradePublishIndicator.ok THEN Fail ELSE
    LET productComplex == ReadBytes(tradePublishIndicator.rest, 1) IN IF ~productComplex.ok THEN Fail ELSE
    LET tradeReportType == ReadBytes(productComplex.rest, 1) IN IF ~tradeReportType.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(tradeReportType.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET partyIdSettlementLocation == ReadBytes(tradingCapacity.rest, 1) IN IF ~partyIdSettlementLocation.ok THEN Fail ELSE
    LET tradeAllocStatus == ReadBytes(partyIdSettlementLocation.rest, 1) IN IF ~tradeAllocStatus.ok THEN Fail ELSE
    LET hedgeType == ReadBytes(tradeAllocStatus.rest, 1) IN IF ~hedgeType.ok THEN Fail ELSE
    LET noEvents == ReadUIntBE(hedgeType.rest, 1) IN IF ~noEvents.ok THEN Fail ELSE
    LET noInstrAttrib == ReadUIntBE(noEvents.rest, 1) IN IF ~noInstrAttrib.ok THEN Fail ELSE
    LET noUnderlyingStips == ReadUIntBE(noInstrAttrib.rest, 1) IN IF ~noUnderlyingStips.ok THEN Fail ELSE
    LET messageEventSource == ReadBytes(noUnderlyingStips.rest, 1) IN IF ~messageEventSource.ok THEN Fail ELSE
    LET tradeReportId == ReadBytes(messageEventSource.rest, 20) IN IF ~tradeReportId.ok THEN Fail ELSE
    LET partyExecutingFirm == ReadBytes(tradeReportId.rest, 5) IN IF ~partyExecutingFirm.ok THEN Fail ELSE
    LET partyExecutingTrader == ReadBytes(partyExecutingFirm.rest, 6) IN IF ~partyExecutingTrader.ok THEN Fail ELSE
    LET partyIdEnteringFirm == ReadBytes(partyExecutingTrader.rest, 1) IN IF ~partyIdEnteringFirm.ok THEN Fail ELSE
    LET partyEnteringTrader == ReadBytes(partyIdEnteringFirm.rest, 6) IN IF ~partyEnteringTrader.ok THEN Fail ELSE
    LET positionEffect == ReadBytes(partyEnteringTrader.rest, 1) IN IF ~positionEffect.ok THEN Fail ELSE
    LET rootPartyExecutingFirm == ReadBytes(positionEffect.rest, 5) IN IF ~rootPartyExecutingFirm.ok THEN Fail ELSE
    LET rootPartyExecutingTrader == ReadBytes(rootPartyExecutingFirm.rest, 6) IN IF ~rootPartyExecutingTrader.ok THEN Fail ELSE
    LET freeText1 == ReadBytes(rootPartyExecutingTrader.rest, 12) IN IF ~freeText1.ok THEN Fail ELSE
    LET freeText2 == ReadBytes(freeText1.rest, 12) IN IF ~freeText2.ok THEN Fail ELSE
    LET freeText3 == ReadBytes(freeText2.rest, 12) IN IF ~freeText3.ok THEN Fail ELSE
    LET partyIdTakeUpTradingFirm == ReadBytes(freeText3.rest, 5) IN IF ~partyIdTakeUpTradingFirm.ok THEN Fail ELSE
    LET account == ReadBytes(partyIdTakeUpTradingFirm.rest, 2) IN IF ~account.ok THEN Fail ELSE
    LET partyIdPositionAccount == ReadBytes(account.rest, 32) IN IF ~partyIdPositionAccount.ok THEN Fail ELSE
    LET partyIdOrderOriginationFirm == ReadBytes(partyIdPositionAccount.rest, 7) IN IF ~partyIdOrderOriginationFirm.ok THEN Fail ELSE
    LET partyIdBeneficiary == ReadBytes(partyIdOrderOriginationFirm.rest, 9) IN IF ~partyIdBeneficiary.ok THEN Fail ELSE
    LET partyIdLocationId == ReadBytes(partyIdBeneficiary.rest, 2) IN IF ~partyIdLocationId.ok THEN Fail ELSE
    LET custOrderHandlingInst == ReadBytes(partyIdLocationId.rest, 1) IN IF ~custOrderHandlingInst.ok THEN Fail ELSE
    LET complianceText == ReadBytes(custOrderHandlingInst.rest, 20) IN IF ~complianceText.ok THEN Fail ELSE
    LET underlyingSecurityId == ReadBytes(complianceText.rest, 12) IN IF ~underlyingSecurityId.ok THEN Fail ELSE
    LET underlyingSecurityDesc == ReadBytes(underlyingSecurityId.rest, 30) IN IF ~underlyingSecurityDesc.ok THEN Fail ELSE
    LET underlyingCurrency == ReadBytes(underlyingSecurityDesc.rest, 3) IN IF ~underlyingCurrency.ok THEN Fail ELSE
    LET underlyingIssuer == ReadBytes(underlyingCurrency.rest, 30) IN IF ~underlyingIssuer.ok THEN Fail ELSE
    LET pad3 == ReadBytes(underlyingIssuer.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    LET instrumentEventGrpComp == ReadInstrumentEventGrpCompList(pad3.rest, noEvents.value) IN IF ~instrumentEventGrpComp.ok THEN Fail ELSE
    LET instrumentAttributeGrpComp == ReadInstrumentAttributeGrpCompList(instrumentEventGrpComp.rest, noInstrAttrib.value) IN IF ~instrumentAttributeGrpComp.ok THEN Fail ELSE
    LET underlyingStipGrpComp == ReadUnderlyingStipGrpCompList(instrumentAttributeGrpComp.rest, noUnderlyingStips.value) IN IF ~underlyingStipGrpComp.ok THEN Fail ELSE
    Ok([ pad2                        |-> pad2.value,
         rbcHeaderComp               |-> rbcHeaderComp.value,
         securityId                  |-> securityId.value,
         lastPx                      |-> lastPx.value,
         transactTime                |-> transactTime.value,
         underlyingPx                |-> underlyingPx.value,
         underlyingQty               |-> underlyingQty.value,
         transBkdTime                |-> transBkdTime.value,
         relatedClosePrice           |-> relatedClosePrice.value,
         marketSegmentId             |-> marketSegmentId.value,
         packageId                   |-> packageId.value,
         tesExecId                   |-> tesExecId.value,
         allocQty                    |-> allocQty.value,
         allocId                     |-> allocId.value,
         underlyingSettlementDate    |-> underlyingSettlementDate.value,
         underlyingMaturityDate      |-> underlyingMaturityDate.value,
         relatedTradeId              |-> relatedTradeId.value,
         relatedMarketSegmentId      |-> relatedMarketSegmentId.value,
         relatedTradeQuantity        |-> relatedTradeQuantity.value,
         trdType                     |-> trdType.value,
         side                        |-> side.value,
         tradePublishIndicator       |-> tradePublishIndicator.value,
         productComplex              |-> productComplex.value,
         tradeReportType             |-> tradeReportType.value,
         tradingCapacity             |-> tradingCapacity.value,
         partyIdSettlementLocation   |-> partyIdSettlementLocation.value,
         tradeAllocStatus            |-> tradeAllocStatus.value,
         hedgeType                   |-> hedgeType.value,
         messageEventSource          |-> messageEventSource.value,
         tradeReportId               |-> tradeReportId.value,
         partyExecutingFirm          |-> partyExecutingFirm.value,
         partyExecutingTrader        |-> partyExecutingTrader.value,
         partyIdEnteringFirm         |-> partyIdEnteringFirm.value,
         partyEnteringTrader         |-> partyEnteringTrader.value,
         positionEffect              |-> positionEffect.value,
         rootPartyExecutingFirm      |-> rootPartyExecutingFirm.value,
         rootPartyExecutingTrader    |-> rootPartyExecutingTrader.value,
         freeText1                   |-> freeText1.value,
         freeText2                   |-> freeText2.value,
         freeText3                   |-> freeText3.value,
         partyIdTakeUpTradingFirm    |-> partyIdTakeUpTradingFirm.value,
         account                     |-> account.value,
         partyIdPositionAccount      |-> partyIdPositionAccount.value,
         partyIdOrderOriginationFirm |-> partyIdOrderOriginationFirm.value,
         partyIdBeneficiary          |-> partyIdBeneficiary.value,
         partyIdLocationId           |-> partyIdLocationId.value,
         custOrderHandlingInst       |-> custOrderHandlingInst.value,
         complianceText              |-> complianceText.value,
         underlyingSecurityId        |-> underlyingSecurityId.value,
         underlyingSecurityDesc      |-> underlyingSecurityDesc.value,
         underlyingCurrency          |-> underlyingCurrency.value,
         underlyingIssuer            |-> underlyingIssuer.value,
         pad3                        |-> pad3.value,
         instrumentEventGrpComp      |-> instrumentEventGrpComp.value,
         instrumentAttributeGrpComp  |-> instrumentAttributeGrpComp.value,
         underlyingStipGrpComp       |-> underlyingStipGrpComp.value ], underlyingStipGrpComp.rest)

ZeroTesApproveBroadcast ==
    [ pad2                        |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp               |-> ZeroRbcHeaderComp6,
      securityId                  |-> [i \in 1 .. 8 |-> 0],
      lastPx                      |-> [i \in 1 .. 8 |-> 0],
      transactTime                |-> [i \in 1 .. 8 |-> 0],
      underlyingPx                |-> [i \in 1 .. 8 |-> 0],
      underlyingQty               |-> [i \in 1 .. 8 |-> 0],
      transBkdTime                |-> [i \in 1 .. 8 |-> 0],
      relatedClosePrice           |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId             |-> [i \in 1 .. 4 |-> 0],
      packageId                   |-> [i \in 1 .. 4 |-> 0],
      tesExecId                   |-> [i \in 1 .. 4 |-> 0],
      allocQty                    |-> [i \in 1 .. 4 |-> 0],
      allocId                     |-> [i \in 1 .. 4 |-> 0],
      underlyingSettlementDate    |-> [i \in 1 .. 4 |-> 0],
      underlyingMaturityDate      |-> [i \in 1 .. 4 |-> 0],
      relatedTradeId              |-> [i \in 1 .. 4 |-> 0],
      relatedMarketSegmentId      |-> [i \in 1 .. 4 |-> 0],
      relatedTradeQuantity        |-> [i \in 1 .. 4 |-> 0],
      trdType                     |-> [i \in 1 .. 2 |-> 0],
      side                        |-> [i \in 1 .. 1 |-> 0],
      tradePublishIndicator       |-> [i \in 1 .. 1 |-> 0],
      productComplex              |-> [i \in 1 .. 1 |-> 0],
      tradeReportType             |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity             |-> [i \in 1 .. 1 |-> 0],
      partyIdSettlementLocation   |-> [i \in 1 .. 1 |-> 0],
      tradeAllocStatus            |-> [i \in 1 .. 1 |-> 0],
      hedgeType                   |-> [i \in 1 .. 1 |-> 0],
      messageEventSource          |-> [i \in 1 .. 1 |-> 0],
      tradeReportId               |-> [i \in 1 .. 20 |-> 0],
      partyExecutingFirm          |-> [i \in 1 .. 5 |-> 0],
      partyExecutingTrader        |-> [i \in 1 .. 6 |-> 0],
      partyIdEnteringFirm         |-> [i \in 1 .. 1 |-> 0],
      partyEnteringTrader         |-> [i \in 1 .. 6 |-> 0],
      positionEffect              |-> [i \in 1 .. 1 |-> 0],
      rootPartyExecutingFirm      |-> [i \in 1 .. 5 |-> 0],
      rootPartyExecutingTrader    |-> [i \in 1 .. 6 |-> 0],
      freeText1                   |-> [i \in 1 .. 12 |-> 0],
      freeText2                   |-> [i \in 1 .. 12 |-> 0],
      freeText3                   |-> [i \in 1 .. 12 |-> 0],
      partyIdTakeUpTradingFirm    |-> [i \in 1 .. 5 |-> 0],
      account                     |-> [i \in 1 .. 2 |-> 0],
      partyIdPositionAccount      |-> [i \in 1 .. 32 |-> 0],
      partyIdOrderOriginationFirm |-> [i \in 1 .. 7 |-> 0],
      partyIdBeneficiary          |-> [i \in 1 .. 9 |-> 0],
      partyIdLocationId           |-> [i \in 1 .. 2 |-> 0],
      custOrderHandlingInst       |-> [i \in 1 .. 1 |-> 0],
      complianceText              |-> [i \in 1 .. 20 |-> 0],
      underlyingSecurityId        |-> [i \in 1 .. 12 |-> 0],
      underlyingSecurityDesc      |-> [i \in 1 .. 30 |-> 0],
      underlyingCurrency          |-> [i \in 1 .. 3 |-> 0],
      underlyingIssuer            |-> [i \in 1 .. 30 |-> 0],
      pad3                        |-> [i \in 1 .. 3 |-> 0],
      instrumentEventGrpComp      |-> << >>,
      instrumentAttributeGrpComp  |-> << >>,
      underlyingStipGrpComp       |-> << >> ]

(* Tes Approve Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedTesApproveBroadcast ==
    { ZeroTesApproveBroadcast }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp6 }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.underlyingPx = one] : one \in Sample(8) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.underlyingQty = one] : one \in Sample(8) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.transBkdTime = one] : one \in Sample(8) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.relatedClosePrice = one] : one \in Sample(8) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.packageId = one] : one \in Sample(4) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.tesExecId = one] : one \in Sample(4) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.allocQty = one] : one \in Sample(4) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.allocId = one] : one \in Sample(4) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.underlyingSettlementDate = one] : one \in Sample(4) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.underlyingMaturityDate = one] : one \in Sample(4) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.relatedTradeId = one] : one \in Sample(4) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.relatedMarketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.relatedTradeQuantity = one] : one \in Sample(4) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.trdType = one] : one \in Sample(2) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.tradePublishIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.productComplex = one] : one \in Sample(1) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.tradeReportType = one] : one \in Sample(1) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.partyIdSettlementLocation = one] : one \in Sample(1) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.tradeAllocStatus = one] : one \in Sample(1) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.hedgeType = one] : one \in Sample(1) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.messageEventSource = one] : one \in Sample(1) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.tradeReportId = one] : one \in Sample(20) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.partyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.partyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.partyIdEnteringFirm = one] : one \in Sample(1) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.partyEnteringTrader = one] : one \in Sample(6) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.positionEffect = one] : one \in Sample(1) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.rootPartyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.rootPartyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.freeText1 = one] : one \in Sample(12) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.freeText2 = one] : one \in Sample(12) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.freeText3 = one] : one \in Sample(12) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.partyIdTakeUpTradingFirm = one] : one \in Sample(5) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.account = one] : one \in Sample(2) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.partyIdPositionAccount = one] : one \in Sample(32) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.partyIdOrderOriginationFirm = one] : one \in Sample(7) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.partyIdBeneficiary = one] : one \in Sample(9) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.partyIdLocationId = one] : one \in Sample(2) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.custOrderHandlingInst = one] : one \in Sample(1) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.complianceText = one] : one \in Sample(20) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.underlyingSecurityId = one] : one \in Sample(12) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.underlyingSecurityDesc = one] : one \in Sample(30) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.underlyingCurrency = one] : one \in Sample(3) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.underlyingIssuer = one] : one \in Sample(30) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.pad3 = one] : one \in Sample(3) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.instrumentEventGrpComp = one] : one \in SampleLists(OneInstrumentEventGrpComp) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.instrumentAttributeGrpComp = one] : one \in SampleLists(OneInstrumentAttributeGrpComp) }
        \cup { [ZeroTesApproveBroadcast EXCEPT !.underlyingStipGrpComp = one] : one \in SampleLists(OneUnderlyingStipGrpComp) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp7 ==
    [ sendingTime    : Sample(8),
      applSeqNum     : Sample(8),
      applSubId      : Sample(4),
      partitionId    : Sample(2),
      applResendFlag : Sample(1),
      applId         : Sample(1),
      lastFragment   : Sample(1),
      pad7           : Sample(7) ]

EncodeRbcHeaderComp7(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.applSubId
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderComp7(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET applSubId == ReadBytes(applSeqNum.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ sendingTime    |-> sendingTime.value,
         applSeqNum     |-> applSeqNum.value,
         applSubId      |-> applSubId.value,
         partitionId    |-> partitionId.value,
         applResendFlag |-> applResendFlag.value,
         applId         |-> applId.value,
         lastFragment   |-> lastFragment.value,
         pad7           |-> pad7.value ], pad7.rest)

ZeroRbcHeaderComp7 ==
    [ sendingTime    |-> [i \in 1 .. 8 |-> 0],
      applSeqNum     |-> [i \in 1 .. 8 |-> 0],
      applSubId      |-> [i \in 1 .. 4 |-> 0],
      partitionId    |-> [i \in 1 .. 2 |-> 0],
      applResendFlag |-> [i \in 1 .. 1 |-> 0],
      applId         |-> [i \in 1 .. 1 |-> 0],
      lastFragment   |-> [i \in 1 .. 1 |-> 0],
      pad7           |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp7 ==
    { ZeroRbcHeaderComp7 }
        \cup { [ZeroRbcHeaderComp7 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp7 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp7 EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp7 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp7 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp7 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp7 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp7 EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Side Alloc Grp Bc Comp: 24 bytes                                        *)
(***************************************************************************)

SideAllocGrpBcComp ==
    [ individualAllocId    : Sample(4),
      allocQty             : Sample(4),
      partyExecutingFirm   : Sample(5),
      partyExecutingTrader : Sample(6),
      side                 : Sample(1),
      tradeAllocStatus     : Sample(1),
      pad3                 : Sample(3) ]

EncodeSideAllocGrpBcComp(message) ==
    message.individualAllocId
        \o message.allocQty
        \o message.partyExecutingFirm
        \o message.partyExecutingTrader
        \o message.side
        \o message.tradeAllocStatus
        \o message.pad3

DecodeSideAllocGrpBcComp(bytes) ==
    LET individualAllocId == ReadBytes(bytes, 4) IN IF ~individualAllocId.ok THEN Fail ELSE
    LET allocQty == ReadBytes(individualAllocId.rest, 4) IN IF ~allocQty.ok THEN Fail ELSE
    LET partyExecutingFirm == ReadBytes(allocQty.rest, 5) IN IF ~partyExecutingFirm.ok THEN Fail ELSE
    LET partyExecutingTrader == ReadBytes(partyExecutingFirm.rest, 6) IN IF ~partyExecutingTrader.ok THEN Fail ELSE
    LET side == ReadBytes(partyExecutingTrader.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET tradeAllocStatus == ReadBytes(side.rest, 1) IN IF ~tradeAllocStatus.ok THEN Fail ELSE
    LET pad3 == ReadBytes(tradeAllocStatus.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ individualAllocId    |-> individualAllocId.value,
         allocQty             |-> allocQty.value,
         partyExecutingFirm   |-> partyExecutingFirm.value,
         partyExecutingTrader |-> partyExecutingTrader.value,
         side                 |-> side.value,
         tradeAllocStatus     |-> tradeAllocStatus.value,
         pad3                 |-> pad3.value ], pad3.rest)

ZeroSideAllocGrpBcComp ==
    [ individualAllocId    |-> [i \in 1 .. 4 |-> 0],
      allocQty             |-> [i \in 1 .. 4 |-> 0],
      partyExecutingFirm   |-> [i \in 1 .. 5 |-> 0],
      partyExecutingTrader |-> [i \in 1 .. 6 |-> 0],
      side                 |-> [i \in 1 .. 1 |-> 0],
      tradeAllocStatus     |-> [i \in 1 .. 1 |-> 0],
      pad3                 |-> [i \in 1 .. 3 |-> 0] ]

(* Side Alloc Grp Bc Comp at zero, then each field in turn at the values it is checked at *)
CheckedSideAllocGrpBcComp ==
    { ZeroSideAllocGrpBcComp }
        \cup { [ZeroSideAllocGrpBcComp EXCEPT !.individualAllocId = one] : one \in Sample(4) }
        \cup { [ZeroSideAllocGrpBcComp EXCEPT !.allocQty = one] : one \in Sample(4) }
        \cup { [ZeroSideAllocGrpBcComp EXCEPT !.partyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroSideAllocGrpBcComp EXCEPT !.partyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroSideAllocGrpBcComp EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroSideAllocGrpBcComp EXCEPT !.tradeAllocStatus = one] : one \in Sample(1) }
        \cup { [ZeroSideAllocGrpBcComp EXCEPT !.pad3 = one] : one \in Sample(3) }

(* A run of Side Alloc Grp Bc Comp, written one after another *)
RECURSIVE EncodeSideAllocGrpBcCompList(_)
EncodeSideAllocGrpBcCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSideAllocGrpBcComp(Head(messages)) \o EncodeSideAllocGrpBcCompList(Tail(messages))

(* As many Side Alloc Grp Bc Comp as the field that counts them says *)
RECURSIVE ReadSideAllocGrpBcCompList(_, _)
ReadSideAllocGrpBcCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSideAllocGrpBcComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSideAllocGrpBcCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Side Alloc Grp Bc Comp of each kind, for the lists that carry them *)
OneSideAllocGrpBcComp == { ZeroSideAllocGrpBcComp }

(***************************************************************************)
(* Instrument Event Grp Comp: 8 bytes                                      *)
(***************************************************************************)

InstrumentEventGrpComp2 ==
    [ eventDate : Sample(4),
      eventType : Sample(1),
      pad3      : Sample(3) ]

EncodeInstrumentEventGrpComp2(message) ==
    message.eventDate
        \o message.eventType
        \o message.pad3

DecodeInstrumentEventGrpComp2(bytes) ==
    LET eventDate == ReadBytes(bytes, 4) IN IF ~eventDate.ok THEN Fail ELSE
    LET eventType == ReadBytes(eventDate.rest, 1) IN IF ~eventType.ok THEN Fail ELSE
    LET pad3 == ReadBytes(eventType.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ eventDate |-> eventDate.value,
         eventType |-> eventType.value,
         pad3      |-> pad3.value ], pad3.rest)

ZeroInstrumentEventGrpComp2 ==
    [ eventDate |-> [i \in 1 .. 4 |-> 0],
      eventType |-> [i \in 1 .. 1 |-> 0],
      pad3      |-> [i \in 1 .. 3 |-> 0] ]

(* Instrument Event Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentEventGrpComp2 ==
    { ZeroInstrumentEventGrpComp2 }
        \cup { [ZeroInstrumentEventGrpComp2 EXCEPT !.eventDate = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentEventGrpComp2 EXCEPT !.eventType = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentEventGrpComp2 EXCEPT !.pad3 = one] : one \in Sample(3) }

(* A run of Instrument Event Grp Comp, written one after another *)
RECURSIVE EncodeInstrumentEventGrpComp2List(_)
EncodeInstrumentEventGrpComp2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstrumentEventGrpComp2(Head(messages)) \o EncodeInstrumentEventGrpComp2List(Tail(messages))

(* As many Instrument Event Grp Comp as the field that counts them says *)
RECURSIVE ReadInstrumentEventGrpComp2List(_, _)
ReadInstrumentEventGrpComp2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstrumentEventGrpComp2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstrumentEventGrpComp2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Instrument Event Grp Comp of each kind, for the lists that carry them *)
OneInstrumentEventGrpComp2 == { ZeroInstrumentEventGrpComp2 }

(***************************************************************************)
(* Instrument Attribute Grp Comp: 40 bytes                                 *)
(***************************************************************************)

InstrumentAttributeGrpComp2 ==
    [ instrAttribType  : Sample(1),
      instrAttribValue : Sample(32),
      pad7             : Sample(7) ]

EncodeInstrumentAttributeGrpComp2(message) ==
    message.instrAttribType
        \o message.instrAttribValue
        \o message.pad7

DecodeInstrumentAttributeGrpComp2(bytes) ==
    LET instrAttribType == ReadBytes(bytes, 1) IN IF ~instrAttribType.ok THEN Fail ELSE
    LET instrAttribValue == ReadBytes(instrAttribType.rest, 32) IN IF ~instrAttribValue.ok THEN Fail ELSE
    LET pad7 == ReadBytes(instrAttribValue.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ instrAttribType  |-> instrAttribType.value,
         instrAttribValue |-> instrAttribValue.value,
         pad7             |-> pad7.value ], pad7.rest)

ZeroInstrumentAttributeGrpComp2 ==
    [ instrAttribType  |-> [i \in 1 .. 1 |-> 0],
      instrAttribValue |-> [i \in 1 .. 32 |-> 0],
      pad7             |-> [i \in 1 .. 7 |-> 0] ]

(* Instrument Attribute Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentAttributeGrpComp2 ==
    { ZeroInstrumentAttributeGrpComp2 }
        \cup { [ZeroInstrumentAttributeGrpComp2 EXCEPT !.instrAttribType = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentAttributeGrpComp2 EXCEPT !.instrAttribValue = one] : one \in Sample(32) }
        \cup { [ZeroInstrumentAttributeGrpComp2 EXCEPT !.pad7 = one] : one \in Sample(7) }

(* A run of Instrument Attribute Grp Comp, written one after another *)
RECURSIVE EncodeInstrumentAttributeGrpComp2List(_)
EncodeInstrumentAttributeGrpComp2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstrumentAttributeGrpComp2(Head(messages)) \o EncodeInstrumentAttributeGrpComp2List(Tail(messages))

(* As many Instrument Attribute Grp Comp as the field that counts them says *)
RECURSIVE ReadInstrumentAttributeGrpComp2List(_, _)
ReadInstrumentAttributeGrpComp2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstrumentAttributeGrpComp2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstrumentAttributeGrpComp2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Instrument Attribute Grp Comp of each kind, for the lists that carry them *)
OneInstrumentAttributeGrpComp2 == { ZeroInstrumentAttributeGrpComp2 }

(***************************************************************************)
(* Underlying Stip Grp Comp: 40 bytes                                      *)
(***************************************************************************)

UnderlyingStipGrpComp2 ==
    [ underlyingStipValue : Sample(32),
      underlyingStipType  : Sample(7),
      pad1                : Sample(1) ]

EncodeUnderlyingStipGrpComp2(message) ==
    message.underlyingStipValue
        \o message.underlyingStipType
        \o message.pad1

DecodeUnderlyingStipGrpComp2(bytes) ==
    LET underlyingStipValue == ReadBytes(bytes, 32) IN IF ~underlyingStipValue.ok THEN Fail ELSE
    LET underlyingStipType == ReadBytes(underlyingStipValue.rest, 7) IN IF ~underlyingStipType.ok THEN Fail ELSE
    LET pad1 == ReadBytes(underlyingStipType.rest, 1) IN IF ~pad1.ok THEN Fail ELSE
    Ok([ underlyingStipValue |-> underlyingStipValue.value,
         underlyingStipType  |-> underlyingStipType.value,
         pad1                |-> pad1.value ], pad1.rest)

ZeroUnderlyingStipGrpComp2 ==
    [ underlyingStipValue |-> [i \in 1 .. 32 |-> 0],
      underlyingStipType  |-> [i \in 1 .. 7 |-> 0],
      pad1                |-> [i \in 1 .. 1 |-> 0] ]

(* Underlying Stip Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedUnderlyingStipGrpComp2 ==
    { ZeroUnderlyingStipGrpComp2 }
        \cup { [ZeroUnderlyingStipGrpComp2 EXCEPT !.underlyingStipValue = one] : one \in Sample(32) }
        \cup { [ZeroUnderlyingStipGrpComp2 EXCEPT !.underlyingStipType = one] : one \in Sample(7) }
        \cup { [ZeroUnderlyingStipGrpComp2 EXCEPT !.pad1 = one] : one \in Sample(1) }

(* A run of Underlying Stip Grp Comp, written one after another *)
RECURSIVE EncodeUnderlyingStipGrpComp2List(_)
EncodeUnderlyingStipGrpComp2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeUnderlyingStipGrpComp2(Head(messages)) \o EncodeUnderlyingStipGrpComp2List(Tail(messages))

(* As many Underlying Stip Grp Comp as the field that counts them says *)
RECURSIVE ReadUnderlyingStipGrpComp2List(_, _)
ReadUnderlyingStipGrpComp2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeUnderlyingStipGrpComp2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadUnderlyingStipGrpComp2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Underlying Stip Grp Comp of each kind, for the lists that carry them *)
OneUnderlyingStipGrpComp2 == { ZeroUnderlyingStipGrpComp2 }

(***************************************************************************)
(* Tes Broadcast                                                           *)
(***************************************************************************)

TesBroadcast ==
    [ pad2                       : Sample(2),
      rbcHeaderComp              : RbcHeaderComp7,
      securityId                 : Sample(8),
      lastPx                     : Sample(8),
      transactTime               : Sample(8),
      underlyingPx               : Sample(8),
      underlyingQty              : Sample(8),
      transBkdTime               : Sample(8),
      relatedClosePrice          : Sample(8),
      marketSegmentId            : Sample(4),
      packageId                  : Sample(4),
      tesExecId                  : Sample(4),
      underlyingSettlementDate   : Sample(4),
      underlyingMaturityDate     : Sample(4),
      relatedTradeId             : Sample(4),
      relatedMarketSegmentId     : Sample(4),
      relatedTradeQuantity       : Sample(4),
      trdType                    : Sample(2),
      tradeReportType            : Sample(1),
      productComplex             : Sample(1),
      tradePublishIndicator      : Sample(1),
      partyIdSettlementLocation  : Sample(1),
      hedgeType                  : Sample(1),
      messageEventSource         : Sample(1),
      tradeReportText            : Sample(20),
      tradeReportId              : Sample(20),
      rootPartyExecutingFirm     : Sample(5),
      rootPartyExecutingTrader   : Sample(6),
      underlyingSecurityId       : Sample(12),
      underlyingSecurityDesc     : Sample(30),
      underlyingCurrency         : Sample(3),
      underlyingIssuer           : Sample(30),
      pad6                       : Sample(6),
      sideAllocGrpBcComp         : SampleLists(OneSideAllocGrpBcComp),
      instrumentEventGrpComp     : SampleLists(OneInstrumentEventGrpComp2),
      instrumentAttributeGrpComp : SampleLists(OneInstrumentAttributeGrpComp2),
      underlyingStipGrpComp      : SampleLists(OneUnderlyingStipGrpComp2) ]

EncodeTesBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderComp7(message.rbcHeaderComp)
        \o message.securityId
        \o message.lastPx
        \o message.transactTime
        \o message.underlyingPx
        \o message.underlyingQty
        \o message.transBkdTime
        \o message.relatedClosePrice
        \o message.marketSegmentId
        \o message.packageId
        \o message.tesExecId
        \o message.underlyingSettlementDate
        \o message.underlyingMaturityDate
        \o message.relatedTradeId
        \o message.relatedMarketSegmentId
        \o message.relatedTradeQuantity
        \o message.trdType
        \o message.tradeReportType
        \o message.productComplex
        \o message.tradePublishIndicator
        \o EncodeUIntBE(Len(message.instrumentEventGrpComp), 1)
        \o EncodeUIntBE(Len(message.instrumentAttributeGrpComp), 1)
        \o EncodeUIntBE(Len(message.underlyingStipGrpComp), 1)
        \o EncodeUIntBE(Len(message.sideAllocGrpBcComp), 1)
        \o message.partyIdSettlementLocation
        \o message.hedgeType
        \o message.messageEventSource
        \o message.tradeReportText
        \o message.tradeReportId
        \o message.rootPartyExecutingFirm
        \o message.rootPartyExecutingTrader
        \o message.underlyingSecurityId
        \o message.underlyingSecurityDesc
        \o message.underlyingCurrency
        \o message.underlyingIssuer
        \o message.pad6
        \o EncodeSideAllocGrpBcCompList(message.sideAllocGrpBcComp)
        \o EncodeInstrumentEventGrpComp2List(message.instrumentEventGrpComp)
        \o EncodeInstrumentAttributeGrpComp2List(message.instrumentAttributeGrpComp)
        \o EncodeUnderlyingStipGrpComp2List(message.underlyingStipGrpComp)

DecodeTesBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp7(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET securityId == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET lastPx == ReadBytes(securityId.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET transactTime == ReadBytes(lastPx.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET underlyingPx == ReadBytes(transactTime.rest, 8) IN IF ~underlyingPx.ok THEN Fail ELSE
    LET underlyingQty == ReadBytes(underlyingPx.rest, 8) IN IF ~underlyingQty.ok THEN Fail ELSE
    LET transBkdTime == ReadBytes(underlyingQty.rest, 8) IN IF ~transBkdTime.ok THEN Fail ELSE
    LET relatedClosePrice == ReadBytes(transBkdTime.rest, 8) IN IF ~relatedClosePrice.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(relatedClosePrice.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET packageId == ReadBytes(marketSegmentId.rest, 4) IN IF ~packageId.ok THEN Fail ELSE
    LET tesExecId == ReadBytes(packageId.rest, 4) IN IF ~tesExecId.ok THEN Fail ELSE
    LET underlyingSettlementDate == ReadBytes(tesExecId.rest, 4) IN IF ~underlyingSettlementDate.ok THEN Fail ELSE
    LET underlyingMaturityDate == ReadBytes(underlyingSettlementDate.rest, 4) IN IF ~underlyingMaturityDate.ok THEN Fail ELSE
    LET relatedTradeId == ReadBytes(underlyingMaturityDate.rest, 4) IN IF ~relatedTradeId.ok THEN Fail ELSE
    LET relatedMarketSegmentId == ReadBytes(relatedTradeId.rest, 4) IN IF ~relatedMarketSegmentId.ok THEN Fail ELSE
    LET relatedTradeQuantity == ReadBytes(relatedMarketSegmentId.rest, 4) IN IF ~relatedTradeQuantity.ok THEN Fail ELSE
    LET trdType == ReadBytes(relatedTradeQuantity.rest, 2) IN IF ~trdType.ok THEN Fail ELSE
    LET tradeReportType == ReadBytes(trdType.rest, 1) IN IF ~tradeReportType.ok THEN Fail ELSE
    LET productComplex == ReadBytes(tradeReportType.rest, 1) IN IF ~productComplex.ok THEN Fail ELSE
    LET tradePublishIndicator == ReadBytes(productComplex.rest, 1) IN IF ~tradePublishIndicator.ok THEN Fail ELSE
    LET noEvents == ReadUIntBE(tradePublishIndicator.rest, 1) IN IF ~noEvents.ok THEN Fail ELSE
    LET noInstrAttrib == ReadUIntBE(noEvents.rest, 1) IN IF ~noInstrAttrib.ok THEN Fail ELSE
    LET noUnderlyingStips == ReadUIntBE(noInstrAttrib.rest, 1) IN IF ~noUnderlyingStips.ok THEN Fail ELSE
    LET noSideAllocs == ReadUIntBE(noUnderlyingStips.rest, 1) IN IF ~noSideAllocs.ok THEN Fail ELSE
    LET partyIdSettlementLocation == ReadBytes(noSideAllocs.rest, 1) IN IF ~partyIdSettlementLocation.ok THEN Fail ELSE
    LET hedgeType == ReadBytes(partyIdSettlementLocation.rest, 1) IN IF ~hedgeType.ok THEN Fail ELSE
    LET messageEventSource == ReadBytes(hedgeType.rest, 1) IN IF ~messageEventSource.ok THEN Fail ELSE
    LET tradeReportText == ReadBytes(messageEventSource.rest, 20) IN IF ~tradeReportText.ok THEN Fail ELSE
    LET tradeReportId == ReadBytes(tradeReportText.rest, 20) IN IF ~tradeReportId.ok THEN Fail ELSE
    LET rootPartyExecutingFirm == ReadBytes(tradeReportId.rest, 5) IN IF ~rootPartyExecutingFirm.ok THEN Fail ELSE
    LET rootPartyExecutingTrader == ReadBytes(rootPartyExecutingFirm.rest, 6) IN IF ~rootPartyExecutingTrader.ok THEN Fail ELSE
    LET underlyingSecurityId == ReadBytes(rootPartyExecutingTrader.rest, 12) IN IF ~underlyingSecurityId.ok THEN Fail ELSE
    LET underlyingSecurityDesc == ReadBytes(underlyingSecurityId.rest, 30) IN IF ~underlyingSecurityDesc.ok THEN Fail ELSE
    LET underlyingCurrency == ReadBytes(underlyingSecurityDesc.rest, 3) IN IF ~underlyingCurrency.ok THEN Fail ELSE
    LET underlyingIssuer == ReadBytes(underlyingCurrency.rest, 30) IN IF ~underlyingIssuer.ok THEN Fail ELSE
    LET pad6 == ReadBytes(underlyingIssuer.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    LET sideAllocGrpBcComp == ReadSideAllocGrpBcCompList(pad6.rest, noSideAllocs.value) IN IF ~sideAllocGrpBcComp.ok THEN Fail ELSE
    LET instrumentEventGrpComp == ReadInstrumentEventGrpComp2List(sideAllocGrpBcComp.rest, noEvents.value) IN IF ~instrumentEventGrpComp.ok THEN Fail ELSE
    LET instrumentAttributeGrpComp == ReadInstrumentAttributeGrpComp2List(instrumentEventGrpComp.rest, noInstrAttrib.value) IN IF ~instrumentAttributeGrpComp.ok THEN Fail ELSE
    LET underlyingStipGrpComp == ReadUnderlyingStipGrpComp2List(instrumentAttributeGrpComp.rest, noUnderlyingStips.value) IN IF ~underlyingStipGrpComp.ok THEN Fail ELSE
    Ok([ pad2                       |-> pad2.value,
         rbcHeaderComp              |-> rbcHeaderComp.value,
         securityId                 |-> securityId.value,
         lastPx                     |-> lastPx.value,
         transactTime               |-> transactTime.value,
         underlyingPx               |-> underlyingPx.value,
         underlyingQty              |-> underlyingQty.value,
         transBkdTime               |-> transBkdTime.value,
         relatedClosePrice          |-> relatedClosePrice.value,
         marketSegmentId            |-> marketSegmentId.value,
         packageId                  |-> packageId.value,
         tesExecId                  |-> tesExecId.value,
         underlyingSettlementDate   |-> underlyingSettlementDate.value,
         underlyingMaturityDate     |-> underlyingMaturityDate.value,
         relatedTradeId             |-> relatedTradeId.value,
         relatedMarketSegmentId     |-> relatedMarketSegmentId.value,
         relatedTradeQuantity       |-> relatedTradeQuantity.value,
         trdType                    |-> trdType.value,
         tradeReportType            |-> tradeReportType.value,
         productComplex             |-> productComplex.value,
         tradePublishIndicator      |-> tradePublishIndicator.value,
         partyIdSettlementLocation  |-> partyIdSettlementLocation.value,
         hedgeType                  |-> hedgeType.value,
         messageEventSource         |-> messageEventSource.value,
         tradeReportText            |-> tradeReportText.value,
         tradeReportId              |-> tradeReportId.value,
         rootPartyExecutingFirm     |-> rootPartyExecutingFirm.value,
         rootPartyExecutingTrader   |-> rootPartyExecutingTrader.value,
         underlyingSecurityId       |-> underlyingSecurityId.value,
         underlyingSecurityDesc     |-> underlyingSecurityDesc.value,
         underlyingCurrency         |-> underlyingCurrency.value,
         underlyingIssuer           |-> underlyingIssuer.value,
         pad6                       |-> pad6.value,
         sideAllocGrpBcComp         |-> sideAllocGrpBcComp.value,
         instrumentEventGrpComp     |-> instrumentEventGrpComp.value,
         instrumentAttributeGrpComp |-> instrumentAttributeGrpComp.value,
         underlyingStipGrpComp      |-> underlyingStipGrpComp.value ], underlyingStipGrpComp.rest)

ZeroTesBroadcast ==
    [ pad2                       |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp              |-> ZeroRbcHeaderComp7,
      securityId                 |-> [i \in 1 .. 8 |-> 0],
      lastPx                     |-> [i \in 1 .. 8 |-> 0],
      transactTime               |-> [i \in 1 .. 8 |-> 0],
      underlyingPx               |-> [i \in 1 .. 8 |-> 0],
      underlyingQty              |-> [i \in 1 .. 8 |-> 0],
      transBkdTime               |-> [i \in 1 .. 8 |-> 0],
      relatedClosePrice          |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId            |-> [i \in 1 .. 4 |-> 0],
      packageId                  |-> [i \in 1 .. 4 |-> 0],
      tesExecId                  |-> [i \in 1 .. 4 |-> 0],
      underlyingSettlementDate   |-> [i \in 1 .. 4 |-> 0],
      underlyingMaturityDate     |-> [i \in 1 .. 4 |-> 0],
      relatedTradeId             |-> [i \in 1 .. 4 |-> 0],
      relatedMarketSegmentId     |-> [i \in 1 .. 4 |-> 0],
      relatedTradeQuantity       |-> [i \in 1 .. 4 |-> 0],
      trdType                    |-> [i \in 1 .. 2 |-> 0],
      tradeReportType            |-> [i \in 1 .. 1 |-> 0],
      productComplex             |-> [i \in 1 .. 1 |-> 0],
      tradePublishIndicator      |-> [i \in 1 .. 1 |-> 0],
      partyIdSettlementLocation  |-> [i \in 1 .. 1 |-> 0],
      hedgeType                  |-> [i \in 1 .. 1 |-> 0],
      messageEventSource         |-> [i \in 1 .. 1 |-> 0],
      tradeReportText            |-> [i \in 1 .. 20 |-> 0],
      tradeReportId              |-> [i \in 1 .. 20 |-> 0],
      rootPartyExecutingFirm     |-> [i \in 1 .. 5 |-> 0],
      rootPartyExecutingTrader   |-> [i \in 1 .. 6 |-> 0],
      underlyingSecurityId       |-> [i \in 1 .. 12 |-> 0],
      underlyingSecurityDesc     |-> [i \in 1 .. 30 |-> 0],
      underlyingCurrency         |-> [i \in 1 .. 3 |-> 0],
      underlyingIssuer           |-> [i \in 1 .. 30 |-> 0],
      pad6                       |-> [i \in 1 .. 6 |-> 0],
      sideAllocGrpBcComp         |-> << >>,
      instrumentEventGrpComp     |-> << >>,
      instrumentAttributeGrpComp |-> << >>,
      underlyingStipGrpComp      |-> << >> ]

(* Tes Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedTesBroadcast ==
    { ZeroTesBroadcast }
        \cup { [ZeroTesBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroTesBroadcast EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp7 }
        \cup { [ZeroTesBroadcast EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroTesBroadcast EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroTesBroadcast EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroTesBroadcast EXCEPT !.underlyingPx = one] : one \in Sample(8) }
        \cup { [ZeroTesBroadcast EXCEPT !.underlyingQty = one] : one \in Sample(8) }
        \cup { [ZeroTesBroadcast EXCEPT !.transBkdTime = one] : one \in Sample(8) }
        \cup { [ZeroTesBroadcast EXCEPT !.relatedClosePrice = one] : one \in Sample(8) }
        \cup { [ZeroTesBroadcast EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroTesBroadcast EXCEPT !.packageId = one] : one \in Sample(4) }
        \cup { [ZeroTesBroadcast EXCEPT !.tesExecId = one] : one \in Sample(4) }
        \cup { [ZeroTesBroadcast EXCEPT !.underlyingSettlementDate = one] : one \in Sample(4) }
        \cup { [ZeroTesBroadcast EXCEPT !.underlyingMaturityDate = one] : one \in Sample(4) }
        \cup { [ZeroTesBroadcast EXCEPT !.relatedTradeId = one] : one \in Sample(4) }
        \cup { [ZeroTesBroadcast EXCEPT !.relatedMarketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroTesBroadcast EXCEPT !.relatedTradeQuantity = one] : one \in Sample(4) }
        \cup { [ZeroTesBroadcast EXCEPT !.trdType = one] : one \in Sample(2) }
        \cup { [ZeroTesBroadcast EXCEPT !.tradeReportType = one] : one \in Sample(1) }
        \cup { [ZeroTesBroadcast EXCEPT !.productComplex = one] : one \in Sample(1) }
        \cup { [ZeroTesBroadcast EXCEPT !.tradePublishIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTesBroadcast EXCEPT !.partyIdSettlementLocation = one] : one \in Sample(1) }
        \cup { [ZeroTesBroadcast EXCEPT !.hedgeType = one] : one \in Sample(1) }
        \cup { [ZeroTesBroadcast EXCEPT !.messageEventSource = one] : one \in Sample(1) }
        \cup { [ZeroTesBroadcast EXCEPT !.tradeReportText = one] : one \in Sample(20) }
        \cup { [ZeroTesBroadcast EXCEPT !.tradeReportId = one] : one \in Sample(20) }
        \cup { [ZeroTesBroadcast EXCEPT !.rootPartyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroTesBroadcast EXCEPT !.rootPartyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroTesBroadcast EXCEPT !.underlyingSecurityId = one] : one \in Sample(12) }
        \cup { [ZeroTesBroadcast EXCEPT !.underlyingSecurityDesc = one] : one \in Sample(30) }
        \cup { [ZeroTesBroadcast EXCEPT !.underlyingCurrency = one] : one \in Sample(3) }
        \cup { [ZeroTesBroadcast EXCEPT !.underlyingIssuer = one] : one \in Sample(30) }
        \cup { [ZeroTesBroadcast EXCEPT !.pad6 = one] : one \in Sample(6) }
        \cup { [ZeroTesBroadcast EXCEPT !.sideAllocGrpBcComp = one] : one \in SampleLists(OneSideAllocGrpBcComp) }
        \cup { [ZeroTesBroadcast EXCEPT !.instrumentEventGrpComp = one] : one \in SampleLists(OneInstrumentEventGrpComp2) }
        \cup { [ZeroTesBroadcast EXCEPT !.instrumentAttributeGrpComp = one] : one \in SampleLists(OneInstrumentAttributeGrpComp2) }
        \cup { [ZeroTesBroadcast EXCEPT !.underlyingStipGrpComp = one] : one \in SampleLists(OneUnderlyingStipGrpComp2) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp8 ==
    [ sendingTime    : Sample(8),
      applSeqNum     : Sample(8),
      applSubId      : Sample(4),
      partitionId    : Sample(2),
      applResendFlag : Sample(1),
      applId         : Sample(1),
      lastFragment   : Sample(1),
      pad7           : Sample(7) ]

EncodeRbcHeaderComp8(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.applSubId
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderComp8(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET applSubId == ReadBytes(applSeqNum.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ sendingTime    |-> sendingTime.value,
         applSeqNum     |-> applSeqNum.value,
         applSubId      |-> applSubId.value,
         partitionId    |-> partitionId.value,
         applResendFlag |-> applResendFlag.value,
         applId         |-> applId.value,
         lastFragment   |-> lastFragment.value,
         pad7           |-> pad7.value ], pad7.rest)

ZeroRbcHeaderComp8 ==
    [ sendingTime    |-> [i \in 1 .. 8 |-> 0],
      applSeqNum     |-> [i \in 1 .. 8 |-> 0],
      applSubId      |-> [i \in 1 .. 4 |-> 0],
      partitionId    |-> [i \in 1 .. 2 |-> 0],
      applResendFlag |-> [i \in 1 .. 1 |-> 0],
      applId         |-> [i \in 1 .. 1 |-> 0],
      lastFragment   |-> [i \in 1 .. 1 |-> 0],
      pad7           |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp8 ==
    { ZeroRbcHeaderComp8 }
        \cup { [ZeroRbcHeaderComp8 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp8 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp8 EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp8 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp8 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp8 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp8 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp8 EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Tes Delete Broadcast: 82 bytes                                          *)
(***************************************************************************)

TesDeleteBroadcast ==
    [ pad2               : Sample(2),
      rbcHeaderComp      : RbcHeaderComp8,
      transactTime       : Sample(8),
      marketSegmentId    : Sample(4),
      packageId          : Sample(4),
      tesExecId          : Sample(4),
      trdType            : Sample(2),
      deleteReason       : Sample(1),
      tradeReportType    : Sample(1),
      messageEventSource : Sample(1),
      tradeReportId      : Sample(20),
      pad3               : Sample(3) ]

EncodeTesDeleteBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderComp8(message.rbcHeaderComp)
        \o message.transactTime
        \o message.marketSegmentId
        \o message.packageId
        \o message.tesExecId
        \o message.trdType
        \o message.deleteReason
        \o message.tradeReportType
        \o message.messageEventSource
        \o message.tradeReportId
        \o message.pad3

DecodeTesDeleteBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp8(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET transactTime == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(transactTime.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET packageId == ReadBytes(marketSegmentId.rest, 4) IN IF ~packageId.ok THEN Fail ELSE
    LET tesExecId == ReadBytes(packageId.rest, 4) IN IF ~tesExecId.ok THEN Fail ELSE
    LET trdType == ReadBytes(tesExecId.rest, 2) IN IF ~trdType.ok THEN Fail ELSE
    LET deleteReason == ReadBytes(trdType.rest, 1) IN IF ~deleteReason.ok THEN Fail ELSE
    LET tradeReportType == ReadBytes(deleteReason.rest, 1) IN IF ~tradeReportType.ok THEN Fail ELSE
    LET messageEventSource == ReadBytes(tradeReportType.rest, 1) IN IF ~messageEventSource.ok THEN Fail ELSE
    LET tradeReportId == ReadBytes(messageEventSource.rest, 20) IN IF ~tradeReportId.ok THEN Fail ELSE
    LET pad3 == ReadBytes(tradeReportId.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ pad2               |-> pad2.value,
         rbcHeaderComp      |-> rbcHeaderComp.value,
         transactTime       |-> transactTime.value,
         marketSegmentId    |-> marketSegmentId.value,
         packageId          |-> packageId.value,
         tesExecId          |-> tesExecId.value,
         trdType            |-> trdType.value,
         deleteReason       |-> deleteReason.value,
         tradeReportType    |-> tradeReportType.value,
         messageEventSource |-> messageEventSource.value,
         tradeReportId      |-> tradeReportId.value,
         pad3               |-> pad3.value ], pad3.rest)

ZeroTesDeleteBroadcast ==
    [ pad2               |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp      |-> ZeroRbcHeaderComp8,
      transactTime       |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId    |-> [i \in 1 .. 4 |-> 0],
      packageId          |-> [i \in 1 .. 4 |-> 0],
      tesExecId          |-> [i \in 1 .. 4 |-> 0],
      trdType            |-> [i \in 1 .. 2 |-> 0],
      deleteReason       |-> [i \in 1 .. 1 |-> 0],
      tradeReportType    |-> [i \in 1 .. 1 |-> 0],
      messageEventSource |-> [i \in 1 .. 1 |-> 0],
      tradeReportId      |-> [i \in 1 .. 20 |-> 0],
      pad3               |-> [i \in 1 .. 3 |-> 0] ]

(* Tes Delete Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedTesDeleteBroadcast ==
    { ZeroTesDeleteBroadcast }
        \cup { [ZeroTesDeleteBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroTesDeleteBroadcast EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp8 }
        \cup { [ZeroTesDeleteBroadcast EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroTesDeleteBroadcast EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroTesDeleteBroadcast EXCEPT !.packageId = one] : one \in Sample(4) }
        \cup { [ZeroTesDeleteBroadcast EXCEPT !.tesExecId = one] : one \in Sample(4) }
        \cup { [ZeroTesDeleteBroadcast EXCEPT !.trdType = one] : one \in Sample(2) }
        \cup { [ZeroTesDeleteBroadcast EXCEPT !.deleteReason = one] : one \in Sample(1) }
        \cup { [ZeroTesDeleteBroadcast EXCEPT !.tradeReportType = one] : one \in Sample(1) }
        \cup { [ZeroTesDeleteBroadcast EXCEPT !.messageEventSource = one] : one \in Sample(1) }
        \cup { [ZeroTesDeleteBroadcast EXCEPT !.tradeReportId = one] : one \in Sample(20) }
        \cup { [ZeroTesDeleteBroadcast EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp9 ==
    [ sendingTime    : Sample(8),
      applSeqNum     : Sample(8),
      applSubId      : Sample(4),
      partitionId    : Sample(2),
      applResendFlag : Sample(1),
      applId         : Sample(1),
      lastFragment   : Sample(1),
      pad7           : Sample(7) ]

EncodeRbcHeaderComp9(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.applSubId
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderComp9(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET applSubId == ReadBytes(applSeqNum.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ sendingTime    |-> sendingTime.value,
         applSeqNum     |-> applSeqNum.value,
         applSubId      |-> applSubId.value,
         partitionId    |-> partitionId.value,
         applResendFlag |-> applResendFlag.value,
         applId         |-> applId.value,
         lastFragment   |-> lastFragment.value,
         pad7           |-> pad7.value ], pad7.rest)

ZeroRbcHeaderComp9 ==
    [ sendingTime    |-> [i \in 1 .. 8 |-> 0],
      applSeqNum     |-> [i \in 1 .. 8 |-> 0],
      applSubId      |-> [i \in 1 .. 4 |-> 0],
      partitionId    |-> [i \in 1 .. 2 |-> 0],
      applResendFlag |-> [i \in 1 .. 1 |-> 0],
      applId         |-> [i \in 1 .. 1 |-> 0],
      lastFragment   |-> [i \in 1 .. 1 |-> 0],
      pad7           |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp9 ==
    { ZeroRbcHeaderComp9 }
        \cup { [ZeroRbcHeaderComp9 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp9 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp9 EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp9 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp9 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp9 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp9 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp9 EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Tes Execution Broadcast: 66 bytes                                       *)
(***************************************************************************)

TesExecutionBroadcast ==
    [ pad2               : Sample(2),
      rbcHeaderComp      : RbcHeaderComp9,
      transactTime       : Sample(8),
      marketSegmentId    : Sample(4),
      packageId          : Sample(4),
      tesExecId          : Sample(4),
      allocId            : Sample(4),
      trdType            : Sample(2),
      tradeReportType    : Sample(1),
      messageEventSource : Sample(1),
      pad4               : Sample(4) ]

EncodeTesExecutionBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderComp9(message.rbcHeaderComp)
        \o message.transactTime
        \o message.marketSegmentId
        \o message.packageId
        \o message.tesExecId
        \o message.allocId
        \o message.trdType
        \o message.tradeReportType
        \o message.messageEventSource
        \o message.pad4

DecodeTesExecutionBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp9(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET transactTime == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(transactTime.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET packageId == ReadBytes(marketSegmentId.rest, 4) IN IF ~packageId.ok THEN Fail ELSE
    LET tesExecId == ReadBytes(packageId.rest, 4) IN IF ~tesExecId.ok THEN Fail ELSE
    LET allocId == ReadBytes(tesExecId.rest, 4) IN IF ~allocId.ok THEN Fail ELSE
    LET trdType == ReadBytes(allocId.rest, 2) IN IF ~trdType.ok THEN Fail ELSE
    LET tradeReportType == ReadBytes(trdType.rest, 1) IN IF ~tradeReportType.ok THEN Fail ELSE
    LET messageEventSource == ReadBytes(tradeReportType.rest, 1) IN IF ~messageEventSource.ok THEN Fail ELSE
    LET pad4 == ReadBytes(messageEventSource.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ pad2               |-> pad2.value,
         rbcHeaderComp      |-> rbcHeaderComp.value,
         transactTime       |-> transactTime.value,
         marketSegmentId    |-> marketSegmentId.value,
         packageId          |-> packageId.value,
         tesExecId          |-> tesExecId.value,
         allocId            |-> allocId.value,
         trdType            |-> trdType.value,
         tradeReportType    |-> tradeReportType.value,
         messageEventSource |-> messageEventSource.value,
         pad4               |-> pad4.value ], pad4.rest)

ZeroTesExecutionBroadcast ==
    [ pad2               |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp      |-> ZeroRbcHeaderComp9,
      transactTime       |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId    |-> [i \in 1 .. 4 |-> 0],
      packageId          |-> [i \in 1 .. 4 |-> 0],
      tesExecId          |-> [i \in 1 .. 4 |-> 0],
      allocId            |-> [i \in 1 .. 4 |-> 0],
      trdType            |-> [i \in 1 .. 2 |-> 0],
      tradeReportType    |-> [i \in 1 .. 1 |-> 0],
      messageEventSource |-> [i \in 1 .. 1 |-> 0],
      pad4               |-> [i \in 1 .. 4 |-> 0] ]

(* Tes Execution Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedTesExecutionBroadcast ==
    { ZeroTesExecutionBroadcast }
        \cup { [ZeroTesExecutionBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroTesExecutionBroadcast EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp9 }
        \cup { [ZeroTesExecutionBroadcast EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroTesExecutionBroadcast EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroTesExecutionBroadcast EXCEPT !.packageId = one] : one \in Sample(4) }
        \cup { [ZeroTesExecutionBroadcast EXCEPT !.tesExecId = one] : one \in Sample(4) }
        \cup { [ZeroTesExecutionBroadcast EXCEPT !.allocId = one] : one \in Sample(4) }
        \cup { [ZeroTesExecutionBroadcast EXCEPT !.trdType = one] : one \in Sample(2) }
        \cup { [ZeroTesExecutionBroadcast EXCEPT !.tradeReportType = one] : one \in Sample(1) }
        \cup { [ZeroTesExecutionBroadcast EXCEPT !.messageEventSource = one] : one \in Sample(1) }
        \cup { [ZeroTesExecutionBroadcast EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Response Header Comp: 24 bytes                                          *)
(***************************************************************************)

ResponseHeaderComp10 ==
    [ requestTime : Sample(8),
      sendingTime : Sample(8),
      msgSeqNum   : Sample(4),
      pad4        : Sample(4) ]

EncodeResponseHeaderComp10(message) ==
    message.requestTime
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.pad4

DecodeResponseHeaderComp10(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(requestTime.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET pad4 == ReadBytes(msgSeqNum.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ requestTime |-> requestTime.value,
         sendingTime |-> sendingTime.value,
         msgSeqNum   |-> msgSeqNum.value,
         pad4        |-> pad4.value ], pad4.rest)

ZeroResponseHeaderComp10 ==
    [ requestTime |-> [i \in 1 .. 8 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      pad4        |-> [i \in 1 .. 4 |-> 0] ]

(* Response Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderComp10 ==
    { ZeroResponseHeaderComp10 }
        \cup { [ZeroResponseHeaderComp10 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp10 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp10 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderComp10 EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Tes Response: 50 bytes                                                  *)
(***************************************************************************)

TesResponse ==
    [ pad2               : Sample(2),
      responseHeaderComp : ResponseHeaderComp10,
      tesExecId          : Sample(4),
      tradeReportId      : Sample(20) ]

EncodeTesResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderComp10(message.responseHeaderComp)
        \o message.tesExecId
        \o message.tradeReportId

DecodeTesResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderComp == DecodeResponseHeaderComp10(pad2.rest) IN IF ~responseHeaderComp.ok THEN Fail ELSE
    LET tesExecId == ReadBytes(responseHeaderComp.rest, 4) IN IF ~tesExecId.ok THEN Fail ELSE
    LET tradeReportId == ReadBytes(tesExecId.rest, 20) IN IF ~tradeReportId.ok THEN Fail ELSE
    Ok([ pad2               |-> pad2.value,
         responseHeaderComp |-> responseHeaderComp.value,
         tesExecId          |-> tesExecId.value,
         tradeReportId      |-> tradeReportId.value ], tradeReportId.rest)

ZeroTesResponse ==
    [ pad2               |-> [i \in 1 .. 2 |-> 0],
      responseHeaderComp |-> ZeroResponseHeaderComp10,
      tesExecId          |-> [i \in 1 .. 4 |-> 0],
      tradeReportId      |-> [i \in 1 .. 20 |-> 0] ]

(* Tes Response at zero, then each field in turn at the values it is checked at *)
CheckedTesResponse ==
    { ZeroTesResponse }
        \cup { [ZeroTesResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroTesResponse EXCEPT !.responseHeaderComp = one] : one \in CheckedResponseHeaderComp10 }
        \cup { [ZeroTesResponse EXCEPT !.tesExecId = one] : one \in Sample(4) }
        \cup { [ZeroTesResponse EXCEPT !.tradeReportId = one] : one \in Sample(20) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp10 ==
    [ sendingTime    : Sample(8),
      applSeqNum     : Sample(8),
      applSubId      : Sample(4),
      partitionId    : Sample(2),
      applResendFlag : Sample(1),
      applId         : Sample(1),
      lastFragment   : Sample(1),
      pad7           : Sample(7) ]

EncodeRbcHeaderComp10(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.applSubId
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderComp10(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET applSubId == ReadBytes(applSeqNum.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ sendingTime    |-> sendingTime.value,
         applSeqNum     |-> applSeqNum.value,
         applSubId      |-> applSubId.value,
         partitionId    |-> partitionId.value,
         applResendFlag |-> applResendFlag.value,
         applId         |-> applId.value,
         lastFragment   |-> lastFragment.value,
         pad7           |-> pad7.value ], pad7.rest)

ZeroRbcHeaderComp10 ==
    [ sendingTime    |-> [i \in 1 .. 8 |-> 0],
      applSeqNum     |-> [i \in 1 .. 8 |-> 0],
      applSubId      |-> [i \in 1 .. 4 |-> 0],
      partitionId    |-> [i \in 1 .. 2 |-> 0],
      applResendFlag |-> [i \in 1 .. 1 |-> 0],
      applId         |-> [i \in 1 .. 1 |-> 0],
      lastFragment   |-> [i \in 1 .. 1 |-> 0],
      pad7           |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp10 ==
    { ZeroRbcHeaderComp10 }
        \cup { [ZeroRbcHeaderComp10 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp10 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp10 EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp10 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp10 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp10 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp10 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp10 EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Tes Trade Broadcast: 258 bytes                                          *)
(***************************************************************************)

TesTradeBroadcast ==
    [ pad2                            : Sample(2),
      rbcHeaderComp                   : RbcHeaderComp10,
      securityId                      : Sample(8),
      lastPx                          : Sample(8),
      clearingTradePrice              : Sample(8),
      transactTime                    : Sample(8),
      relatedSecurityId               : Sample(8),
      packageId                       : Sample(4),
      lastQty                         : Sample(4),
      marketSegmentId                 : Sample(4),
      tradeId                         : Sample(4),
      tradeDate                       : Sample(4),
      sideTradeId                     : Sample(4),
      rootPartyIdSessionId            : Sample(4),
      origTradeId                     : Sample(4),
      clearingTradeQty                : Sample(4),
      rootPartyIdExecutingUnit        : Sample(4),
      rootPartyIdExecutingTrader      : Sample(4),
      rootPartyIdClearingUnit         : Sample(4),
      strategyLinkId                  : Sample(4),
      relatedSymbol                   : Sample(4),
      totNumTradeReports              : Sample(4),
      trdType                         : Sample(2),
      productComplex                  : Sample(1),
      relatedProductComplex           : Sample(1),
      side                            : Sample(1),
      tradingCapacity                 : Sample(1),
      tradeReportType                 : Sample(1),
      transferReason                  : Sample(1),
      multiLegReportingType           : Sample(1),
      positionEffect                  : Sample(1),
      account                         : Sample(2),
      rootPartyIdPositionAccount      : Sample(32),
      custOrderHandlingInst           : Sample(1),
      freeText1                       : Sample(12),
      freeText2                       : Sample(12),
      freeText3                       : Sample(12),
      rootPartyExecutingFirm          : Sample(5),
      rootPartyExecutingTrader        : Sample(6),
      rootPartyClearingFirm           : Sample(5),
      rootPartyClearingOrganization   : Sample(4),
      rootPartyIdBeneficiary          : Sample(9),
      rootPartyIdTakeUpTradingFirm    : Sample(5),
      rootPartyIdOrderOriginationFirm : Sample(7),
      pad2v2                          : Sample(2) ]

EncodeTesTradeBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderComp10(message.rbcHeaderComp)
        \o message.securityId
        \o message.lastPx
        \o message.clearingTradePrice
        \o message.transactTime
        \o message.relatedSecurityId
        \o message.packageId
        \o message.lastQty
        \o message.marketSegmentId
        \o message.tradeId
        \o message.tradeDate
        \o message.sideTradeId
        \o message.rootPartyIdSessionId
        \o message.origTradeId
        \o message.clearingTradeQty
        \o message.rootPartyIdExecutingUnit
        \o message.rootPartyIdExecutingTrader
        \o message.rootPartyIdClearingUnit
        \o message.strategyLinkId
        \o message.relatedSymbol
        \o message.totNumTradeReports
        \o message.trdType
        \o message.productComplex
        \o message.relatedProductComplex
        \o message.side
        \o message.tradingCapacity
        \o message.tradeReportType
        \o message.transferReason
        \o message.multiLegReportingType
        \o message.positionEffect
        \o message.account
        \o message.rootPartyIdPositionAccount
        \o message.custOrderHandlingInst
        \o message.freeText1
        \o message.freeText2
        \o message.freeText3
        \o message.rootPartyExecutingFirm
        \o message.rootPartyExecutingTrader
        \o message.rootPartyClearingFirm
        \o message.rootPartyClearingOrganization
        \o message.rootPartyIdBeneficiary
        \o message.rootPartyIdTakeUpTradingFirm
        \o message.rootPartyIdOrderOriginationFirm
        \o message.pad2v2

DecodeTesTradeBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp10(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET securityId == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET lastPx == ReadBytes(securityId.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET clearingTradePrice == ReadBytes(lastPx.rest, 8) IN IF ~clearingTradePrice.ok THEN Fail ELSE
    LET transactTime == ReadBytes(clearingTradePrice.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET relatedSecurityId == ReadBytes(transactTime.rest, 8) IN IF ~relatedSecurityId.ok THEN Fail ELSE
    LET packageId == ReadBytes(relatedSecurityId.rest, 4) IN IF ~packageId.ok THEN Fail ELSE
    LET lastQty == ReadBytes(packageId.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(lastQty.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET tradeId == ReadBytes(marketSegmentId.rest, 4) IN IF ~tradeId.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(tradeId.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    LET sideTradeId == ReadBytes(tradeDate.rest, 4) IN IF ~sideTradeId.ok THEN Fail ELSE
    LET rootPartyIdSessionId == ReadBytes(sideTradeId.rest, 4) IN IF ~rootPartyIdSessionId.ok THEN Fail ELSE
    LET origTradeId == ReadBytes(rootPartyIdSessionId.rest, 4) IN IF ~origTradeId.ok THEN Fail ELSE
    LET clearingTradeQty == ReadBytes(origTradeId.rest, 4) IN IF ~clearingTradeQty.ok THEN Fail ELSE
    LET rootPartyIdExecutingUnit == ReadBytes(clearingTradeQty.rest, 4) IN IF ~rootPartyIdExecutingUnit.ok THEN Fail ELSE
    LET rootPartyIdExecutingTrader == ReadBytes(rootPartyIdExecutingUnit.rest, 4) IN IF ~rootPartyIdExecutingTrader.ok THEN Fail ELSE
    LET rootPartyIdClearingUnit == ReadBytes(rootPartyIdExecutingTrader.rest, 4) IN IF ~rootPartyIdClearingUnit.ok THEN Fail ELSE
    LET strategyLinkId == ReadBytes(rootPartyIdClearingUnit.rest, 4) IN IF ~strategyLinkId.ok THEN Fail ELSE
    LET relatedSymbol == ReadBytes(strategyLinkId.rest, 4) IN IF ~relatedSymbol.ok THEN Fail ELSE
    LET totNumTradeReports == ReadBytes(relatedSymbol.rest, 4) IN IF ~totNumTradeReports.ok THEN Fail ELSE
    LET trdType == ReadBytes(totNumTradeReports.rest, 2) IN IF ~trdType.ok THEN Fail ELSE
    LET productComplex == ReadBytes(trdType.rest, 1) IN IF ~productComplex.ok THEN Fail ELSE
    LET relatedProductComplex == ReadBytes(productComplex.rest, 1) IN IF ~relatedProductComplex.ok THEN Fail ELSE
    LET side == ReadBytes(relatedProductComplex.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(side.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET tradeReportType == ReadBytes(tradingCapacity.rest, 1) IN IF ~tradeReportType.ok THEN Fail ELSE
    LET transferReason == ReadBytes(tradeReportType.rest, 1) IN IF ~transferReason.ok THEN Fail ELSE
    LET multiLegReportingType == ReadBytes(transferReason.rest, 1) IN IF ~multiLegReportingType.ok THEN Fail ELSE
    LET positionEffect == ReadBytes(multiLegReportingType.rest, 1) IN IF ~positionEffect.ok THEN Fail ELSE
    LET account == ReadBytes(positionEffect.rest, 2) IN IF ~account.ok THEN Fail ELSE
    LET rootPartyIdPositionAccount == ReadBytes(account.rest, 32) IN IF ~rootPartyIdPositionAccount.ok THEN Fail ELSE
    LET custOrderHandlingInst == ReadBytes(rootPartyIdPositionAccount.rest, 1) IN IF ~custOrderHandlingInst.ok THEN Fail ELSE
    LET freeText1 == ReadBytes(custOrderHandlingInst.rest, 12) IN IF ~freeText1.ok THEN Fail ELSE
    LET freeText2 == ReadBytes(freeText1.rest, 12) IN IF ~freeText2.ok THEN Fail ELSE
    LET freeText3 == ReadBytes(freeText2.rest, 12) IN IF ~freeText3.ok THEN Fail ELSE
    LET rootPartyExecutingFirm == ReadBytes(freeText3.rest, 5) IN IF ~rootPartyExecutingFirm.ok THEN Fail ELSE
    LET rootPartyExecutingTrader == ReadBytes(rootPartyExecutingFirm.rest, 6) IN IF ~rootPartyExecutingTrader.ok THEN Fail ELSE
    LET rootPartyClearingFirm == ReadBytes(rootPartyExecutingTrader.rest, 5) IN IF ~rootPartyClearingFirm.ok THEN Fail ELSE
    LET rootPartyClearingOrganization == ReadBytes(rootPartyClearingFirm.rest, 4) IN IF ~rootPartyClearingOrganization.ok THEN Fail ELSE
    LET rootPartyIdBeneficiary == ReadBytes(rootPartyClearingOrganization.rest, 9) IN IF ~rootPartyIdBeneficiary.ok THEN Fail ELSE
    LET rootPartyIdTakeUpTradingFirm == ReadBytes(rootPartyIdBeneficiary.rest, 5) IN IF ~rootPartyIdTakeUpTradingFirm.ok THEN Fail ELSE
    LET rootPartyIdOrderOriginationFirm == ReadBytes(rootPartyIdTakeUpTradingFirm.rest, 7) IN IF ~rootPartyIdOrderOriginationFirm.ok THEN Fail ELSE
    LET pad2v2 == ReadBytes(rootPartyIdOrderOriginationFirm.rest, 2) IN IF ~pad2v2.ok THEN Fail ELSE
    Ok([ pad2                            |-> pad2.value,
         rbcHeaderComp                   |-> rbcHeaderComp.value,
         securityId                      |-> securityId.value,
         lastPx                          |-> lastPx.value,
         clearingTradePrice              |-> clearingTradePrice.value,
         transactTime                    |-> transactTime.value,
         relatedSecurityId               |-> relatedSecurityId.value,
         packageId                       |-> packageId.value,
         lastQty                         |-> lastQty.value,
         marketSegmentId                 |-> marketSegmentId.value,
         tradeId                         |-> tradeId.value,
         tradeDate                       |-> tradeDate.value,
         sideTradeId                     |-> sideTradeId.value,
         rootPartyIdSessionId            |-> rootPartyIdSessionId.value,
         origTradeId                     |-> origTradeId.value,
         clearingTradeQty                |-> clearingTradeQty.value,
         rootPartyIdExecutingUnit        |-> rootPartyIdExecutingUnit.value,
         rootPartyIdExecutingTrader      |-> rootPartyIdExecutingTrader.value,
         rootPartyIdClearingUnit         |-> rootPartyIdClearingUnit.value,
         strategyLinkId                  |-> strategyLinkId.value,
         relatedSymbol                   |-> relatedSymbol.value,
         totNumTradeReports              |-> totNumTradeReports.value,
         trdType                         |-> trdType.value,
         productComplex                  |-> productComplex.value,
         relatedProductComplex           |-> relatedProductComplex.value,
         side                            |-> side.value,
         tradingCapacity                 |-> tradingCapacity.value,
         tradeReportType                 |-> tradeReportType.value,
         transferReason                  |-> transferReason.value,
         multiLegReportingType           |-> multiLegReportingType.value,
         positionEffect                  |-> positionEffect.value,
         account                         |-> account.value,
         rootPartyIdPositionAccount      |-> rootPartyIdPositionAccount.value,
         custOrderHandlingInst           |-> custOrderHandlingInst.value,
         freeText1                       |-> freeText1.value,
         freeText2                       |-> freeText2.value,
         freeText3                       |-> freeText3.value,
         rootPartyExecutingFirm          |-> rootPartyExecutingFirm.value,
         rootPartyExecutingTrader        |-> rootPartyExecutingTrader.value,
         rootPartyClearingFirm           |-> rootPartyClearingFirm.value,
         rootPartyClearingOrganization   |-> rootPartyClearingOrganization.value,
         rootPartyIdBeneficiary          |-> rootPartyIdBeneficiary.value,
         rootPartyIdTakeUpTradingFirm    |-> rootPartyIdTakeUpTradingFirm.value,
         rootPartyIdOrderOriginationFirm |-> rootPartyIdOrderOriginationFirm.value,
         pad2v2                          |-> pad2v2.value ], pad2v2.rest)

ZeroTesTradeBroadcast ==
    [ pad2                            |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp                   |-> ZeroRbcHeaderComp10,
      securityId                      |-> [i \in 1 .. 8 |-> 0],
      lastPx                          |-> [i \in 1 .. 8 |-> 0],
      clearingTradePrice              |-> [i \in 1 .. 8 |-> 0],
      transactTime                    |-> [i \in 1 .. 8 |-> 0],
      relatedSecurityId               |-> [i \in 1 .. 8 |-> 0],
      packageId                       |-> [i \in 1 .. 4 |-> 0],
      lastQty                         |-> [i \in 1 .. 4 |-> 0],
      marketSegmentId                 |-> [i \in 1 .. 4 |-> 0],
      tradeId                         |-> [i \in 1 .. 4 |-> 0],
      tradeDate                       |-> [i \in 1 .. 4 |-> 0],
      sideTradeId                     |-> [i \in 1 .. 4 |-> 0],
      rootPartyIdSessionId            |-> [i \in 1 .. 4 |-> 0],
      origTradeId                     |-> [i \in 1 .. 4 |-> 0],
      clearingTradeQty                |-> [i \in 1 .. 4 |-> 0],
      rootPartyIdExecutingUnit        |-> [i \in 1 .. 4 |-> 0],
      rootPartyIdExecutingTrader      |-> [i \in 1 .. 4 |-> 0],
      rootPartyIdClearingUnit         |-> [i \in 1 .. 4 |-> 0],
      strategyLinkId                  |-> [i \in 1 .. 4 |-> 0],
      relatedSymbol                   |-> [i \in 1 .. 4 |-> 0],
      totNumTradeReports              |-> [i \in 1 .. 4 |-> 0],
      trdType                         |-> [i \in 1 .. 2 |-> 0],
      productComplex                  |-> [i \in 1 .. 1 |-> 0],
      relatedProductComplex           |-> [i \in 1 .. 1 |-> 0],
      side                            |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                 |-> [i \in 1 .. 1 |-> 0],
      tradeReportType                 |-> [i \in 1 .. 1 |-> 0],
      transferReason                  |-> [i \in 1 .. 1 |-> 0],
      multiLegReportingType           |-> [i \in 1 .. 1 |-> 0],
      positionEffect                  |-> [i \in 1 .. 1 |-> 0],
      account                         |-> [i \in 1 .. 2 |-> 0],
      rootPartyIdPositionAccount      |-> [i \in 1 .. 32 |-> 0],
      custOrderHandlingInst           |-> [i \in 1 .. 1 |-> 0],
      freeText1                       |-> [i \in 1 .. 12 |-> 0],
      freeText2                       |-> [i \in 1 .. 12 |-> 0],
      freeText3                       |-> [i \in 1 .. 12 |-> 0],
      rootPartyExecutingFirm          |-> [i \in 1 .. 5 |-> 0],
      rootPartyExecutingTrader        |-> [i \in 1 .. 6 |-> 0],
      rootPartyClearingFirm           |-> [i \in 1 .. 5 |-> 0],
      rootPartyClearingOrganization   |-> [i \in 1 .. 4 |-> 0],
      rootPartyIdBeneficiary          |-> [i \in 1 .. 9 |-> 0],
      rootPartyIdTakeUpTradingFirm    |-> [i \in 1 .. 5 |-> 0],
      rootPartyIdOrderOriginationFirm |-> [i \in 1 .. 7 |-> 0],
      pad2v2                          |-> [i \in 1 .. 2 |-> 0] ]

(* Tes Trade Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedTesTradeBroadcast ==
    { ZeroTesTradeBroadcast }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp10 }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.clearingTradePrice = one] : one \in Sample(8) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.relatedSecurityId = one] : one \in Sample(8) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.packageId = one] : one \in Sample(4) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.tradeId = one] : one \in Sample(4) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.tradeDate = one] : one \in Sample(4) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.sideTradeId = one] : one \in Sample(4) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.rootPartyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.origTradeId = one] : one \in Sample(4) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.clearingTradeQty = one] : one \in Sample(4) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.rootPartyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.rootPartyIdExecutingTrader = one] : one \in Sample(4) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.rootPartyIdClearingUnit = one] : one \in Sample(4) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.strategyLinkId = one] : one \in Sample(4) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.relatedSymbol = one] : one \in Sample(4) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.totNumTradeReports = one] : one \in Sample(4) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.trdType = one] : one \in Sample(2) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.productComplex = one] : one \in Sample(1) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.relatedProductComplex = one] : one \in Sample(1) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.tradeReportType = one] : one \in Sample(1) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.transferReason = one] : one \in Sample(1) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.multiLegReportingType = one] : one \in Sample(1) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.positionEffect = one] : one \in Sample(1) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.account = one] : one \in Sample(2) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.rootPartyIdPositionAccount = one] : one \in Sample(32) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.custOrderHandlingInst = one] : one \in Sample(1) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.freeText1 = one] : one \in Sample(12) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.freeText2 = one] : one \in Sample(12) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.freeText3 = one] : one \in Sample(12) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.rootPartyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.rootPartyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.rootPartyClearingFirm = one] : one \in Sample(5) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.rootPartyClearingOrganization = one] : one \in Sample(4) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.rootPartyIdBeneficiary = one] : one \in Sample(9) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.rootPartyIdTakeUpTradingFirm = one] : one \in Sample(5) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.rootPartyIdOrderOriginationFirm = one] : one \in Sample(7) }
        \cup { [ZeroTesTradeBroadcast EXCEPT !.pad2v2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp11 ==
    [ sendingTime    : Sample(8),
      applSeqNum     : Sample(8),
      applSubId      : Sample(4),
      partitionId    : Sample(2),
      applResendFlag : Sample(1),
      applId         : Sample(1),
      lastFragment   : Sample(1),
      pad7           : Sample(7) ]

EncodeRbcHeaderComp11(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.applSubId
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderComp11(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET applSubId == ReadBytes(applSeqNum.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ sendingTime    |-> sendingTime.value,
         applSeqNum     |-> applSeqNum.value,
         applSubId      |-> applSubId.value,
         partitionId    |-> partitionId.value,
         applResendFlag |-> applResendFlag.value,
         applId         |-> applId.value,
         lastFragment   |-> lastFragment.value,
         pad7           |-> pad7.value ], pad7.rest)

ZeroRbcHeaderComp11 ==
    [ sendingTime    |-> [i \in 1 .. 8 |-> 0],
      applSeqNum     |-> [i \in 1 .. 8 |-> 0],
      applSubId      |-> [i \in 1 .. 4 |-> 0],
      partitionId    |-> [i \in 1 .. 2 |-> 0],
      applResendFlag |-> [i \in 1 .. 1 |-> 0],
      applId         |-> [i \in 1 .. 1 |-> 0],
      lastFragment   |-> [i \in 1 .. 1 |-> 0],
      pad7           |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp11 ==
    { ZeroRbcHeaderComp11 }
        \cup { [ZeroRbcHeaderComp11 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp11 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp11 EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp11 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp11 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp11 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp11 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp11 EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Tes Trading Session Status Broadcast: 42 bytes                          *)
(***************************************************************************)

TesTradingSessionStatusBroadcast ==
    [ pad2          : Sample(2),
      rbcHeaderComp : RbcHeaderComp11,
      tradeDate     : Sample(4),
      tradSesEvent  : Sample(1),
      pad3          : Sample(3) ]

EncodeTesTradingSessionStatusBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderComp11(message.rbcHeaderComp)
        \o message.tradeDate
        \o message.tradSesEvent
        \o message.pad3

DecodeTesTradingSessionStatusBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp11(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(rbcHeaderComp.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    LET tradSesEvent == ReadBytes(tradeDate.rest, 1) IN IF ~tradSesEvent.ok THEN Fail ELSE
    LET pad3 == ReadBytes(tradSesEvent.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ pad2          |-> pad2.value,
         rbcHeaderComp |-> rbcHeaderComp.value,
         tradeDate     |-> tradeDate.value,
         tradSesEvent  |-> tradSesEvent.value,
         pad3          |-> pad3.value ], pad3.rest)

ZeroTesTradingSessionStatusBroadcast ==
    [ pad2          |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp |-> ZeroRbcHeaderComp11,
      tradeDate     |-> [i \in 1 .. 4 |-> 0],
      tradSesEvent  |-> [i \in 1 .. 1 |-> 0],
      pad3          |-> [i \in 1 .. 3 |-> 0] ]

(* Tes Trading Session Status Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedTesTradingSessionStatusBroadcast ==
    { ZeroTesTradingSessionStatusBroadcast }
        \cup { [ZeroTesTradingSessionStatusBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroTesTradingSessionStatusBroadcast EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp11 }
        \cup { [ZeroTesTradingSessionStatusBroadcast EXCEPT !.tradeDate = one] : one \in Sample(4) }
        \cup { [ZeroTesTradingSessionStatusBroadcast EXCEPT !.tradSesEvent = one] : one \in Sample(1) }
        \cup { [ZeroTesTradingSessionStatusBroadcast EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp12 ==
    [ sendingTime    : Sample(8),
      applSeqNum     : Sample(8),
      applSubId      : Sample(4),
      partitionId    : Sample(2),
      applResendFlag : Sample(1),
      applId         : Sample(1),
      lastFragment   : Sample(1),
      pad7           : Sample(7) ]

EncodeRbcHeaderComp12(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.applSubId
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderComp12(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET applSubId == ReadBytes(applSeqNum.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ sendingTime    |-> sendingTime.value,
         applSeqNum     |-> applSeqNum.value,
         applSubId      |-> applSubId.value,
         partitionId    |-> partitionId.value,
         applResendFlag |-> applResendFlag.value,
         applId         |-> applId.value,
         lastFragment   |-> lastFragment.value,
         pad7           |-> pad7.value ], pad7.rest)

ZeroRbcHeaderComp12 ==
    [ sendingTime    |-> [i \in 1 .. 8 |-> 0],
      applSeqNum     |-> [i \in 1 .. 8 |-> 0],
      applSubId      |-> [i \in 1 .. 4 |-> 0],
      partitionId    |-> [i \in 1 .. 2 |-> 0],
      applResendFlag |-> [i \in 1 .. 1 |-> 0],
      applId         |-> [i \in 1 .. 1 |-> 0],
      lastFragment   |-> [i \in 1 .. 1 |-> 0],
      pad7           |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp12 ==
    { ZeroRbcHeaderComp12 }
        \cup { [ZeroRbcHeaderComp12 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp12 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp12 EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp12 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp12 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp12 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp12 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp12 EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Side Alloc Ext Grp Comp: 152 bytes                                      *)
(***************************************************************************)

SideAllocExtGrpComp ==
    [ complianceId                : Sample(8),
      individualAllocId           : Sample(4),
      allocQty                    : Sample(4),
      partyExecutingFirm          : Sample(5),
      partyExecutingTrader        : Sample(6),
      side                        : Sample(1),
      tradeAllocStatus            : Sample(1),
      tradingCapacity             : Sample(1),
      positionEffect              : Sample(1),
      account                     : Sample(2),
      partyIdPositionAccount      : Sample(32),
      partyIdTakeUpTradingFirm    : Sample(5),
      freeText1                   : Sample(12),
      freeText2                   : Sample(12),
      freeText3                   : Sample(12),
      partyIdOrderOriginationFirm : Sample(7),
      partyIdBeneficiary          : Sample(9),
      partyIdLocationId           : Sample(2),
      custOrderHandlingInst       : Sample(1),
      complianceText              : Sample(20),
      pad7                        : Sample(7) ]

EncodeSideAllocExtGrpComp(message) ==
    message.complianceId
        \o message.individualAllocId
        \o message.allocQty
        \o message.partyExecutingFirm
        \o message.partyExecutingTrader
        \o message.side
        \o message.tradeAllocStatus
        \o message.tradingCapacity
        \o message.positionEffect
        \o message.account
        \o message.partyIdPositionAccount
        \o message.partyIdTakeUpTradingFirm
        \o message.freeText1
        \o message.freeText2
        \o message.freeText3
        \o message.partyIdOrderOriginationFirm
        \o message.partyIdBeneficiary
        \o message.partyIdLocationId
        \o message.custOrderHandlingInst
        \o message.complianceText
        \o message.pad7

DecodeSideAllocExtGrpComp(bytes) ==
    LET complianceId == ReadBytes(bytes, 8) IN IF ~complianceId.ok THEN Fail ELSE
    LET individualAllocId == ReadBytes(complianceId.rest, 4) IN IF ~individualAllocId.ok THEN Fail ELSE
    LET allocQty == ReadBytes(individualAllocId.rest, 4) IN IF ~allocQty.ok THEN Fail ELSE
    LET partyExecutingFirm == ReadBytes(allocQty.rest, 5) IN IF ~partyExecutingFirm.ok THEN Fail ELSE
    LET partyExecutingTrader == ReadBytes(partyExecutingFirm.rest, 6) IN IF ~partyExecutingTrader.ok THEN Fail ELSE
    LET side == ReadBytes(partyExecutingTrader.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET tradeAllocStatus == ReadBytes(side.rest, 1) IN IF ~tradeAllocStatus.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(tradeAllocStatus.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET positionEffect == ReadBytes(tradingCapacity.rest, 1) IN IF ~positionEffect.ok THEN Fail ELSE
    LET account == ReadBytes(positionEffect.rest, 2) IN IF ~account.ok THEN Fail ELSE
    LET partyIdPositionAccount == ReadBytes(account.rest, 32) IN IF ~partyIdPositionAccount.ok THEN Fail ELSE
    LET partyIdTakeUpTradingFirm == ReadBytes(partyIdPositionAccount.rest, 5) IN IF ~partyIdTakeUpTradingFirm.ok THEN Fail ELSE
    LET freeText1 == ReadBytes(partyIdTakeUpTradingFirm.rest, 12) IN IF ~freeText1.ok THEN Fail ELSE
    LET freeText2 == ReadBytes(freeText1.rest, 12) IN IF ~freeText2.ok THEN Fail ELSE
    LET freeText3 == ReadBytes(freeText2.rest, 12) IN IF ~freeText3.ok THEN Fail ELSE
    LET partyIdOrderOriginationFirm == ReadBytes(freeText3.rest, 7) IN IF ~partyIdOrderOriginationFirm.ok THEN Fail ELSE
    LET partyIdBeneficiary == ReadBytes(partyIdOrderOriginationFirm.rest, 9) IN IF ~partyIdBeneficiary.ok THEN Fail ELSE
    LET partyIdLocationId == ReadBytes(partyIdBeneficiary.rest, 2) IN IF ~partyIdLocationId.ok THEN Fail ELSE
    LET custOrderHandlingInst == ReadBytes(partyIdLocationId.rest, 1) IN IF ~custOrderHandlingInst.ok THEN Fail ELSE
    LET complianceText == ReadBytes(custOrderHandlingInst.rest, 20) IN IF ~complianceText.ok THEN Fail ELSE
    LET pad7 == ReadBytes(complianceText.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ complianceId                |-> complianceId.value,
         individualAllocId           |-> individualAllocId.value,
         allocQty                    |-> allocQty.value,
         partyExecutingFirm          |-> partyExecutingFirm.value,
         partyExecutingTrader        |-> partyExecutingTrader.value,
         side                        |-> side.value,
         tradeAllocStatus            |-> tradeAllocStatus.value,
         tradingCapacity             |-> tradingCapacity.value,
         positionEffect              |-> positionEffect.value,
         account                     |-> account.value,
         partyIdPositionAccount      |-> partyIdPositionAccount.value,
         partyIdTakeUpTradingFirm    |-> partyIdTakeUpTradingFirm.value,
         freeText1                   |-> freeText1.value,
         freeText2                   |-> freeText2.value,
         freeText3                   |-> freeText3.value,
         partyIdOrderOriginationFirm |-> partyIdOrderOriginationFirm.value,
         partyIdBeneficiary          |-> partyIdBeneficiary.value,
         partyIdLocationId           |-> partyIdLocationId.value,
         custOrderHandlingInst       |-> custOrderHandlingInst.value,
         complianceText              |-> complianceText.value,
         pad7                        |-> pad7.value ], pad7.rest)

ZeroSideAllocExtGrpComp ==
    [ complianceId                |-> [i \in 1 .. 8 |-> 0],
      individualAllocId           |-> [i \in 1 .. 4 |-> 0],
      allocQty                    |-> [i \in 1 .. 4 |-> 0],
      partyExecutingFirm          |-> [i \in 1 .. 5 |-> 0],
      partyExecutingTrader        |-> [i \in 1 .. 6 |-> 0],
      side                        |-> [i \in 1 .. 1 |-> 0],
      tradeAllocStatus            |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity             |-> [i \in 1 .. 1 |-> 0],
      positionEffect              |-> [i \in 1 .. 1 |-> 0],
      account                     |-> [i \in 1 .. 2 |-> 0],
      partyIdPositionAccount      |-> [i \in 1 .. 32 |-> 0],
      partyIdTakeUpTradingFirm    |-> [i \in 1 .. 5 |-> 0],
      freeText1                   |-> [i \in 1 .. 12 |-> 0],
      freeText2                   |-> [i \in 1 .. 12 |-> 0],
      freeText3                   |-> [i \in 1 .. 12 |-> 0],
      partyIdOrderOriginationFirm |-> [i \in 1 .. 7 |-> 0],
      partyIdBeneficiary          |-> [i \in 1 .. 9 |-> 0],
      partyIdLocationId           |-> [i \in 1 .. 2 |-> 0],
      custOrderHandlingInst       |-> [i \in 1 .. 1 |-> 0],
      complianceText              |-> [i \in 1 .. 20 |-> 0],
      pad7                        |-> [i \in 1 .. 7 |-> 0] ]

(* Side Alloc Ext Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedSideAllocExtGrpComp ==
    { ZeroSideAllocExtGrpComp }
        \cup { [ZeroSideAllocExtGrpComp EXCEPT !.complianceId = one] : one \in Sample(8) }
        \cup { [ZeroSideAllocExtGrpComp EXCEPT !.individualAllocId = one] : one \in Sample(4) }
        \cup { [ZeroSideAllocExtGrpComp EXCEPT !.allocQty = one] : one \in Sample(4) }
        \cup { [ZeroSideAllocExtGrpComp EXCEPT !.partyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroSideAllocExtGrpComp EXCEPT !.partyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroSideAllocExtGrpComp EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroSideAllocExtGrpComp EXCEPT !.tradeAllocStatus = one] : one \in Sample(1) }
        \cup { [ZeroSideAllocExtGrpComp EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroSideAllocExtGrpComp EXCEPT !.positionEffect = one] : one \in Sample(1) }
        \cup { [ZeroSideAllocExtGrpComp EXCEPT !.account = one] : one \in Sample(2) }
        \cup { [ZeroSideAllocExtGrpComp EXCEPT !.partyIdPositionAccount = one] : one \in Sample(32) }
        \cup { [ZeroSideAllocExtGrpComp EXCEPT !.partyIdTakeUpTradingFirm = one] : one \in Sample(5) }
        \cup { [ZeroSideAllocExtGrpComp EXCEPT !.freeText1 = one] : one \in Sample(12) }
        \cup { [ZeroSideAllocExtGrpComp EXCEPT !.freeText2 = one] : one \in Sample(12) }
        \cup { [ZeroSideAllocExtGrpComp EXCEPT !.freeText3 = one] : one \in Sample(12) }
        \cup { [ZeroSideAllocExtGrpComp EXCEPT !.partyIdOrderOriginationFirm = one] : one \in Sample(7) }
        \cup { [ZeroSideAllocExtGrpComp EXCEPT !.partyIdBeneficiary = one] : one \in Sample(9) }
        \cup { [ZeroSideAllocExtGrpComp EXCEPT !.partyIdLocationId = one] : one \in Sample(2) }
        \cup { [ZeroSideAllocExtGrpComp EXCEPT !.custOrderHandlingInst = one] : one \in Sample(1) }
        \cup { [ZeroSideAllocExtGrpComp EXCEPT !.complianceText = one] : one \in Sample(20) }
        \cup { [ZeroSideAllocExtGrpComp EXCEPT !.pad7 = one] : one \in Sample(7) }

(* A run of Side Alloc Ext Grp Comp, written one after another *)
RECURSIVE EncodeSideAllocExtGrpCompList(_)
EncodeSideAllocExtGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSideAllocExtGrpComp(Head(messages)) \o EncodeSideAllocExtGrpCompList(Tail(messages))

(* As many Side Alloc Ext Grp Comp as the field that counts them says *)
RECURSIVE ReadSideAllocExtGrpCompList(_, _)
ReadSideAllocExtGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSideAllocExtGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSideAllocExtGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Side Alloc Ext Grp Comp of each kind, for the lists that carry them *)
OneSideAllocExtGrpComp == { ZeroSideAllocExtGrpComp }

(***************************************************************************)
(* Instrument Event Grp Comp: 8 bytes                                      *)
(***************************************************************************)

InstrumentEventGrpComp3 ==
    [ eventDate : Sample(4),
      eventType : Sample(1),
      pad3      : Sample(3) ]

EncodeInstrumentEventGrpComp3(message) ==
    message.eventDate
        \o message.eventType
        \o message.pad3

DecodeInstrumentEventGrpComp3(bytes) ==
    LET eventDate == ReadBytes(bytes, 4) IN IF ~eventDate.ok THEN Fail ELSE
    LET eventType == ReadBytes(eventDate.rest, 1) IN IF ~eventType.ok THEN Fail ELSE
    LET pad3 == ReadBytes(eventType.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ eventDate |-> eventDate.value,
         eventType |-> eventType.value,
         pad3      |-> pad3.value ], pad3.rest)

ZeroInstrumentEventGrpComp3 ==
    [ eventDate |-> [i \in 1 .. 4 |-> 0],
      eventType |-> [i \in 1 .. 1 |-> 0],
      pad3      |-> [i \in 1 .. 3 |-> 0] ]

(* Instrument Event Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentEventGrpComp3 ==
    { ZeroInstrumentEventGrpComp3 }
        \cup { [ZeroInstrumentEventGrpComp3 EXCEPT !.eventDate = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentEventGrpComp3 EXCEPT !.eventType = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentEventGrpComp3 EXCEPT !.pad3 = one] : one \in Sample(3) }

(* A run of Instrument Event Grp Comp, written one after another *)
RECURSIVE EncodeInstrumentEventGrpComp3List(_)
EncodeInstrumentEventGrpComp3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstrumentEventGrpComp3(Head(messages)) \o EncodeInstrumentEventGrpComp3List(Tail(messages))

(* As many Instrument Event Grp Comp as the field that counts them says *)
RECURSIVE ReadInstrumentEventGrpComp3List(_, _)
ReadInstrumentEventGrpComp3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstrumentEventGrpComp3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstrumentEventGrpComp3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Instrument Event Grp Comp of each kind, for the lists that carry them *)
OneInstrumentEventGrpComp3 == { ZeroInstrumentEventGrpComp3 }

(***************************************************************************)
(* Instrument Attribute Grp Comp: 40 bytes                                 *)
(***************************************************************************)

InstrumentAttributeGrpComp3 ==
    [ instrAttribType  : Sample(1),
      instrAttribValue : Sample(32),
      pad7             : Sample(7) ]

EncodeInstrumentAttributeGrpComp3(message) ==
    message.instrAttribType
        \o message.instrAttribValue
        \o message.pad7

DecodeInstrumentAttributeGrpComp3(bytes) ==
    LET instrAttribType == ReadBytes(bytes, 1) IN IF ~instrAttribType.ok THEN Fail ELSE
    LET instrAttribValue == ReadBytes(instrAttribType.rest, 32) IN IF ~instrAttribValue.ok THEN Fail ELSE
    LET pad7 == ReadBytes(instrAttribValue.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ instrAttribType  |-> instrAttribType.value,
         instrAttribValue |-> instrAttribValue.value,
         pad7             |-> pad7.value ], pad7.rest)

ZeroInstrumentAttributeGrpComp3 ==
    [ instrAttribType  |-> [i \in 1 .. 1 |-> 0],
      instrAttribValue |-> [i \in 1 .. 32 |-> 0],
      pad7             |-> [i \in 1 .. 7 |-> 0] ]

(* Instrument Attribute Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentAttributeGrpComp3 ==
    { ZeroInstrumentAttributeGrpComp3 }
        \cup { [ZeroInstrumentAttributeGrpComp3 EXCEPT !.instrAttribType = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentAttributeGrpComp3 EXCEPT !.instrAttribValue = one] : one \in Sample(32) }
        \cup { [ZeroInstrumentAttributeGrpComp3 EXCEPT !.pad7 = one] : one \in Sample(7) }

(* A run of Instrument Attribute Grp Comp, written one after another *)
RECURSIVE EncodeInstrumentAttributeGrpComp3List(_)
EncodeInstrumentAttributeGrpComp3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstrumentAttributeGrpComp3(Head(messages)) \o EncodeInstrumentAttributeGrpComp3List(Tail(messages))

(* As many Instrument Attribute Grp Comp as the field that counts them says *)
RECURSIVE ReadInstrumentAttributeGrpComp3List(_, _)
ReadInstrumentAttributeGrpComp3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstrumentAttributeGrpComp3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstrumentAttributeGrpComp3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Instrument Attribute Grp Comp of each kind, for the lists that carry them *)
OneInstrumentAttributeGrpComp3 == { ZeroInstrumentAttributeGrpComp3 }

(***************************************************************************)
(* Underlying Stip Grp Comp: 40 bytes                                      *)
(***************************************************************************)

UnderlyingStipGrpComp3 ==
    [ underlyingStipValue : Sample(32),
      underlyingStipType  : Sample(7),
      pad1                : Sample(1) ]

EncodeUnderlyingStipGrpComp3(message) ==
    message.underlyingStipValue
        \o message.underlyingStipType
        \o message.pad1

DecodeUnderlyingStipGrpComp3(bytes) ==
    LET underlyingStipValue == ReadBytes(bytes, 32) IN IF ~underlyingStipValue.ok THEN Fail ELSE
    LET underlyingStipType == ReadBytes(underlyingStipValue.rest, 7) IN IF ~underlyingStipType.ok THEN Fail ELSE
    LET pad1 == ReadBytes(underlyingStipType.rest, 1) IN IF ~pad1.ok THEN Fail ELSE
    Ok([ underlyingStipValue |-> underlyingStipValue.value,
         underlyingStipType  |-> underlyingStipType.value,
         pad1                |-> pad1.value ], pad1.rest)

ZeroUnderlyingStipGrpComp3 ==
    [ underlyingStipValue |-> [i \in 1 .. 32 |-> 0],
      underlyingStipType  |-> [i \in 1 .. 7 |-> 0],
      pad1                |-> [i \in 1 .. 1 |-> 0] ]

(* Underlying Stip Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedUnderlyingStipGrpComp3 ==
    { ZeroUnderlyingStipGrpComp3 }
        \cup { [ZeroUnderlyingStipGrpComp3 EXCEPT !.underlyingStipValue = one] : one \in Sample(32) }
        \cup { [ZeroUnderlyingStipGrpComp3 EXCEPT !.underlyingStipType = one] : one \in Sample(7) }
        \cup { [ZeroUnderlyingStipGrpComp3 EXCEPT !.pad1 = one] : one \in Sample(1) }

(* A run of Underlying Stip Grp Comp, written one after another *)
RECURSIVE EncodeUnderlyingStipGrpComp3List(_)
EncodeUnderlyingStipGrpComp3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeUnderlyingStipGrpComp3(Head(messages)) \o EncodeUnderlyingStipGrpComp3List(Tail(messages))

(* As many Underlying Stip Grp Comp as the field that counts them says *)
RECURSIVE ReadUnderlyingStipGrpComp3List(_, _)
ReadUnderlyingStipGrpComp3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeUnderlyingStipGrpComp3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadUnderlyingStipGrpComp3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Underlying Stip Grp Comp of each kind, for the lists that carry them *)
OneUnderlyingStipGrpComp3 == { ZeroUnderlyingStipGrpComp3 }

(***************************************************************************)
(* Tes Upload Broadcast                                                    *)
(***************************************************************************)

TesUploadBroadcast ==
    [ pad2                       : Sample(2),
      rbcHeaderComp              : RbcHeaderComp12,
      securityId                 : Sample(8),
      lastPx                     : Sample(8),
      transBkdTime               : Sample(8),
      transactTime               : Sample(8),
      underlyingPx               : Sample(8),
      underlyingQty              : Sample(8),
      relatedClosePrice          : Sample(8),
      marketSegmentId            : Sample(4),
      packageId                  : Sample(4),
      tesExecId                  : Sample(4),
      underlyingSettlementDate   : Sample(4),
      underlyingMaturityDate     : Sample(4),
      relatedTradeId             : Sample(4),
      relatedMarketSegmentId     : Sample(4),
      relatedTradeQuantity       : Sample(4),
      trdType                    : Sample(2),
      productComplex             : Sample(1),
      tradeReportType            : Sample(1),
      tradePublishIndicator      : Sample(1),
      hedgeType                  : Sample(1),
      partyIdSettlementLocation  : Sample(1),
      messageEventSource         : Sample(1),
      tradeReportId              : Sample(20),
      rootPartyExecutingFirm     : Sample(5),
      rootPartyExecutingTrader   : Sample(6),
      underlyingSecurityId       : Sample(12),
      underlyingSecurityDesc     : Sample(30),
      underlyingCurrency         : Sample(3),
      underlyingIssuer           : Sample(30),
      pad2v2                     : Sample(2),
      sideAllocExtGrpComp        : SampleLists(OneSideAllocExtGrpComp),
      instrumentEventGrpComp     : SampleLists(OneInstrumentEventGrpComp3),
      instrumentAttributeGrpComp : SampleLists(OneInstrumentAttributeGrpComp3),
      underlyingStipGrpComp      : SampleLists(OneUnderlyingStipGrpComp3) ]

EncodeTesUploadBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderComp12(message.rbcHeaderComp)
        \o message.securityId
        \o message.lastPx
        \o message.transBkdTime
        \o message.transactTime
        \o message.underlyingPx
        \o message.underlyingQty
        \o message.relatedClosePrice
        \o message.marketSegmentId
        \o message.packageId
        \o message.tesExecId
        \o message.underlyingSettlementDate
        \o message.underlyingMaturityDate
        \o message.relatedTradeId
        \o message.relatedMarketSegmentId
        \o message.relatedTradeQuantity
        \o message.trdType
        \o message.productComplex
        \o message.tradeReportType
        \o message.tradePublishIndicator
        \o EncodeUIntBE(Len(message.sideAllocExtGrpComp), 1)
        \o EncodeUIntBE(Len(message.instrumentEventGrpComp), 1)
        \o EncodeUIntBE(Len(message.instrumentAttributeGrpComp), 1)
        \o EncodeUIntBE(Len(message.underlyingStipGrpComp), 1)
        \o message.hedgeType
        \o message.partyIdSettlementLocation
        \o message.messageEventSource
        \o message.tradeReportId
        \o message.rootPartyExecutingFirm
        \o message.rootPartyExecutingTrader
        \o message.underlyingSecurityId
        \o message.underlyingSecurityDesc
        \o message.underlyingCurrency
        \o message.underlyingIssuer
        \o message.pad2v2
        \o EncodeSideAllocExtGrpCompList(message.sideAllocExtGrpComp)
        \o EncodeInstrumentEventGrpComp3List(message.instrumentEventGrpComp)
        \o EncodeInstrumentAttributeGrpComp3List(message.instrumentAttributeGrpComp)
        \o EncodeUnderlyingStipGrpComp3List(message.underlyingStipGrpComp)

DecodeTesUploadBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp12(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET securityId == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET lastPx == ReadBytes(securityId.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET transBkdTime == ReadBytes(lastPx.rest, 8) IN IF ~transBkdTime.ok THEN Fail ELSE
    LET transactTime == ReadBytes(transBkdTime.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET underlyingPx == ReadBytes(transactTime.rest, 8) IN IF ~underlyingPx.ok THEN Fail ELSE
    LET underlyingQty == ReadBytes(underlyingPx.rest, 8) IN IF ~underlyingQty.ok THEN Fail ELSE
    LET relatedClosePrice == ReadBytes(underlyingQty.rest, 8) IN IF ~relatedClosePrice.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(relatedClosePrice.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET packageId == ReadBytes(marketSegmentId.rest, 4) IN IF ~packageId.ok THEN Fail ELSE
    LET tesExecId == ReadBytes(packageId.rest, 4) IN IF ~tesExecId.ok THEN Fail ELSE
    LET underlyingSettlementDate == ReadBytes(tesExecId.rest, 4) IN IF ~underlyingSettlementDate.ok THEN Fail ELSE
    LET underlyingMaturityDate == ReadBytes(underlyingSettlementDate.rest, 4) IN IF ~underlyingMaturityDate.ok THEN Fail ELSE
    LET relatedTradeId == ReadBytes(underlyingMaturityDate.rest, 4) IN IF ~relatedTradeId.ok THEN Fail ELSE
    LET relatedMarketSegmentId == ReadBytes(relatedTradeId.rest, 4) IN IF ~relatedMarketSegmentId.ok THEN Fail ELSE
    LET relatedTradeQuantity == ReadBytes(relatedMarketSegmentId.rest, 4) IN IF ~relatedTradeQuantity.ok THEN Fail ELSE
    LET trdType == ReadBytes(relatedTradeQuantity.rest, 2) IN IF ~trdType.ok THEN Fail ELSE
    LET productComplex == ReadBytes(trdType.rest, 1) IN IF ~productComplex.ok THEN Fail ELSE
    LET tradeReportType == ReadBytes(productComplex.rest, 1) IN IF ~tradeReportType.ok THEN Fail ELSE
    LET tradePublishIndicator == ReadBytes(tradeReportType.rest, 1) IN IF ~tradePublishIndicator.ok THEN Fail ELSE
    LET noSideAllocs == ReadUIntBE(tradePublishIndicator.rest, 1) IN IF ~noSideAllocs.ok THEN Fail ELSE
    LET noEvents == ReadUIntBE(noSideAllocs.rest, 1) IN IF ~noEvents.ok THEN Fail ELSE
    LET noInstrAttrib == ReadUIntBE(noEvents.rest, 1) IN IF ~noInstrAttrib.ok THEN Fail ELSE
    LET noUnderlyingStips == ReadUIntBE(noInstrAttrib.rest, 1) IN IF ~noUnderlyingStips.ok THEN Fail ELSE
    LET hedgeType == ReadBytes(noUnderlyingStips.rest, 1) IN IF ~hedgeType.ok THEN Fail ELSE
    LET partyIdSettlementLocation == ReadBytes(hedgeType.rest, 1) IN IF ~partyIdSettlementLocation.ok THEN Fail ELSE
    LET messageEventSource == ReadBytes(partyIdSettlementLocation.rest, 1) IN IF ~messageEventSource.ok THEN Fail ELSE
    LET tradeReportId == ReadBytes(messageEventSource.rest, 20) IN IF ~tradeReportId.ok THEN Fail ELSE
    LET rootPartyExecutingFirm == ReadBytes(tradeReportId.rest, 5) IN IF ~rootPartyExecutingFirm.ok THEN Fail ELSE
    LET rootPartyExecutingTrader == ReadBytes(rootPartyExecutingFirm.rest, 6) IN IF ~rootPartyExecutingTrader.ok THEN Fail ELSE
    LET underlyingSecurityId == ReadBytes(rootPartyExecutingTrader.rest, 12) IN IF ~underlyingSecurityId.ok THEN Fail ELSE
    LET underlyingSecurityDesc == ReadBytes(underlyingSecurityId.rest, 30) IN IF ~underlyingSecurityDesc.ok THEN Fail ELSE
    LET underlyingCurrency == ReadBytes(underlyingSecurityDesc.rest, 3) IN IF ~underlyingCurrency.ok THEN Fail ELSE
    LET underlyingIssuer == ReadBytes(underlyingCurrency.rest, 30) IN IF ~underlyingIssuer.ok THEN Fail ELSE
    LET pad2v2 == ReadBytes(underlyingIssuer.rest, 2) IN IF ~pad2v2.ok THEN Fail ELSE
    LET sideAllocExtGrpComp == ReadSideAllocExtGrpCompList(pad2v2.rest, noSideAllocs.value) IN IF ~sideAllocExtGrpComp.ok THEN Fail ELSE
    LET instrumentEventGrpComp == ReadInstrumentEventGrpComp3List(sideAllocExtGrpComp.rest, noEvents.value) IN IF ~instrumentEventGrpComp.ok THEN Fail ELSE
    LET instrumentAttributeGrpComp == ReadInstrumentAttributeGrpComp3List(instrumentEventGrpComp.rest, noInstrAttrib.value) IN IF ~instrumentAttributeGrpComp.ok THEN Fail ELSE
    LET underlyingStipGrpComp == ReadUnderlyingStipGrpComp3List(instrumentAttributeGrpComp.rest, noUnderlyingStips.value) IN IF ~underlyingStipGrpComp.ok THEN Fail ELSE
    Ok([ pad2                       |-> pad2.value,
         rbcHeaderComp              |-> rbcHeaderComp.value,
         securityId                 |-> securityId.value,
         lastPx                     |-> lastPx.value,
         transBkdTime               |-> transBkdTime.value,
         transactTime               |-> transactTime.value,
         underlyingPx               |-> underlyingPx.value,
         underlyingQty              |-> underlyingQty.value,
         relatedClosePrice          |-> relatedClosePrice.value,
         marketSegmentId            |-> marketSegmentId.value,
         packageId                  |-> packageId.value,
         tesExecId                  |-> tesExecId.value,
         underlyingSettlementDate   |-> underlyingSettlementDate.value,
         underlyingMaturityDate     |-> underlyingMaturityDate.value,
         relatedTradeId             |-> relatedTradeId.value,
         relatedMarketSegmentId     |-> relatedMarketSegmentId.value,
         relatedTradeQuantity       |-> relatedTradeQuantity.value,
         trdType                    |-> trdType.value,
         productComplex             |-> productComplex.value,
         tradeReportType            |-> tradeReportType.value,
         tradePublishIndicator      |-> tradePublishIndicator.value,
         hedgeType                  |-> hedgeType.value,
         partyIdSettlementLocation  |-> partyIdSettlementLocation.value,
         messageEventSource         |-> messageEventSource.value,
         tradeReportId              |-> tradeReportId.value,
         rootPartyExecutingFirm     |-> rootPartyExecutingFirm.value,
         rootPartyExecutingTrader   |-> rootPartyExecutingTrader.value,
         underlyingSecurityId       |-> underlyingSecurityId.value,
         underlyingSecurityDesc     |-> underlyingSecurityDesc.value,
         underlyingCurrency         |-> underlyingCurrency.value,
         underlyingIssuer           |-> underlyingIssuer.value,
         pad2v2                     |-> pad2v2.value,
         sideAllocExtGrpComp        |-> sideAllocExtGrpComp.value,
         instrumentEventGrpComp     |-> instrumentEventGrpComp.value,
         instrumentAttributeGrpComp |-> instrumentAttributeGrpComp.value,
         underlyingStipGrpComp      |-> underlyingStipGrpComp.value ], underlyingStipGrpComp.rest)

ZeroTesUploadBroadcast ==
    [ pad2                       |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp              |-> ZeroRbcHeaderComp12,
      securityId                 |-> [i \in 1 .. 8 |-> 0],
      lastPx                     |-> [i \in 1 .. 8 |-> 0],
      transBkdTime               |-> [i \in 1 .. 8 |-> 0],
      transactTime               |-> [i \in 1 .. 8 |-> 0],
      underlyingPx               |-> [i \in 1 .. 8 |-> 0],
      underlyingQty              |-> [i \in 1 .. 8 |-> 0],
      relatedClosePrice          |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId            |-> [i \in 1 .. 4 |-> 0],
      packageId                  |-> [i \in 1 .. 4 |-> 0],
      tesExecId                  |-> [i \in 1 .. 4 |-> 0],
      underlyingSettlementDate   |-> [i \in 1 .. 4 |-> 0],
      underlyingMaturityDate     |-> [i \in 1 .. 4 |-> 0],
      relatedTradeId             |-> [i \in 1 .. 4 |-> 0],
      relatedMarketSegmentId     |-> [i \in 1 .. 4 |-> 0],
      relatedTradeQuantity       |-> [i \in 1 .. 4 |-> 0],
      trdType                    |-> [i \in 1 .. 2 |-> 0],
      productComplex             |-> [i \in 1 .. 1 |-> 0],
      tradeReportType            |-> [i \in 1 .. 1 |-> 0],
      tradePublishIndicator      |-> [i \in 1 .. 1 |-> 0],
      hedgeType                  |-> [i \in 1 .. 1 |-> 0],
      partyIdSettlementLocation  |-> [i \in 1 .. 1 |-> 0],
      messageEventSource         |-> [i \in 1 .. 1 |-> 0],
      tradeReportId              |-> [i \in 1 .. 20 |-> 0],
      rootPartyExecutingFirm     |-> [i \in 1 .. 5 |-> 0],
      rootPartyExecutingTrader   |-> [i \in 1 .. 6 |-> 0],
      underlyingSecurityId       |-> [i \in 1 .. 12 |-> 0],
      underlyingSecurityDesc     |-> [i \in 1 .. 30 |-> 0],
      underlyingCurrency         |-> [i \in 1 .. 3 |-> 0],
      underlyingIssuer           |-> [i \in 1 .. 30 |-> 0],
      pad2v2                     |-> [i \in 1 .. 2 |-> 0],
      sideAllocExtGrpComp        |-> << >>,
      instrumentEventGrpComp     |-> << >>,
      instrumentAttributeGrpComp |-> << >>,
      underlyingStipGrpComp      |-> << >> ]

(* Tes Upload Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedTesUploadBroadcast ==
    { ZeroTesUploadBroadcast }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp12 }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.transBkdTime = one] : one \in Sample(8) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.underlyingPx = one] : one \in Sample(8) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.underlyingQty = one] : one \in Sample(8) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.relatedClosePrice = one] : one \in Sample(8) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.packageId = one] : one \in Sample(4) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.tesExecId = one] : one \in Sample(4) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.underlyingSettlementDate = one] : one \in Sample(4) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.underlyingMaturityDate = one] : one \in Sample(4) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.relatedTradeId = one] : one \in Sample(4) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.relatedMarketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.relatedTradeQuantity = one] : one \in Sample(4) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.trdType = one] : one \in Sample(2) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.productComplex = one] : one \in Sample(1) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.tradeReportType = one] : one \in Sample(1) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.tradePublishIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.hedgeType = one] : one \in Sample(1) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.partyIdSettlementLocation = one] : one \in Sample(1) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.messageEventSource = one] : one \in Sample(1) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.tradeReportId = one] : one \in Sample(20) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.rootPartyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.rootPartyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.underlyingSecurityId = one] : one \in Sample(12) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.underlyingSecurityDesc = one] : one \in Sample(30) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.underlyingCurrency = one] : one \in Sample(3) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.underlyingIssuer = one] : one \in Sample(30) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.pad2v2 = one] : one \in Sample(2) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.sideAllocExtGrpComp = one] : one \in SampleLists(OneSideAllocExtGrpComp) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.instrumentEventGrpComp = one] : one \in SampleLists(OneInstrumentEventGrpComp3) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.instrumentAttributeGrpComp = one] : one \in SampleLists(OneInstrumentAttributeGrpComp3) }
        \cup { [ZeroTesUploadBroadcast EXCEPT !.underlyingStipGrpComp = one] : one \in SampleLists(OneUnderlyingStipGrpComp3) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp13 ==
    [ sendingTime    : Sample(8),
      applSeqNum     : Sample(8),
      applSubId      : Sample(4),
      partitionId    : Sample(2),
      applResendFlag : Sample(1),
      applId         : Sample(1),
      lastFragment   : Sample(1),
      pad7           : Sample(7) ]

EncodeRbcHeaderComp13(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.applSubId
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderComp13(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET applSubId == ReadBytes(applSeqNum.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ sendingTime    |-> sendingTime.value,
         applSeqNum     |-> applSeqNum.value,
         applSubId      |-> applSubId.value,
         partitionId    |-> partitionId.value,
         applResendFlag |-> applResendFlag.value,
         applId         |-> applId.value,
         lastFragment   |-> lastFragment.value,
         pad7           |-> pad7.value ], pad7.rest)

ZeroRbcHeaderComp13 ==
    [ sendingTime    |-> [i \in 1 .. 8 |-> 0],
      applSeqNum     |-> [i \in 1 .. 8 |-> 0],
      applSubId      |-> [i \in 1 .. 4 |-> 0],
      partitionId    |-> [i \in 1 .. 2 |-> 0],
      applResendFlag |-> [i \in 1 .. 1 |-> 0],
      applId         |-> [i \in 1 .. 1 |-> 0],
      lastFragment   |-> [i \in 1 .. 1 |-> 0],
      pad7           |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp13 ==
    { ZeroRbcHeaderComp13 }
        \cup { [ZeroRbcHeaderComp13 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp13 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp13 EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp13 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp13 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp13 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp13 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp13 EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Tm Trading Session Status Broadcast: 42 bytes                           *)
(***************************************************************************)

TmTradingSessionStatusBroadcast ==
    [ pad2          : Sample(2),
      rbcHeaderComp : RbcHeaderComp13,
      tradSesEvent  : Sample(1),
      pad7          : Sample(7) ]

EncodeTmTradingSessionStatusBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderComp13(message.rbcHeaderComp)
        \o message.tradSesEvent
        \o message.pad7

DecodeTmTradingSessionStatusBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp13(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET tradSesEvent == ReadBytes(rbcHeaderComp.rest, 1) IN IF ~tradSesEvent.ok THEN Fail ELSE
    LET pad7 == ReadBytes(tradSesEvent.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ pad2          |-> pad2.value,
         rbcHeaderComp |-> rbcHeaderComp.value,
         tradSesEvent  |-> tradSesEvent.value,
         pad7          |-> pad7.value ], pad7.rest)

ZeroTmTradingSessionStatusBroadcast ==
    [ pad2          |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp |-> ZeroRbcHeaderComp13,
      tradSesEvent  |-> [i \in 1 .. 1 |-> 0],
      pad7          |-> [i \in 1 .. 7 |-> 0] ]

(* Tm Trading Session Status Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedTmTradingSessionStatusBroadcast ==
    { ZeroTmTradingSessionStatusBroadcast }
        \cup { [ZeroTmTradingSessionStatusBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroTmTradingSessionStatusBroadcast EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp13 }
        \cup { [ZeroTmTradingSessionStatusBroadcast EXCEPT !.tradSesEvent = one] : one \in Sample(1) }
        \cup { [ZeroTmTradingSessionStatusBroadcast EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Notif Header Comp: 8 bytes                                              *)
(***************************************************************************)

NotifHeaderComp5 ==
    [ sendingTime : Sample(8) ]

EncodeNotifHeaderComp5(message) ==
    message.sendingTime

DecodeNotifHeaderComp5(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ sendingTime |-> sendingTime.value ], sendingTime.rest)

ZeroNotifHeaderComp5 ==
    [ sendingTime |-> [i \in 1 .. 8 |-> 0] ]

(* Notif Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedNotifHeaderComp5 ==
    { ZeroNotifHeaderComp5 }
        \cup { [ZeroNotifHeaderComp5 EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Throttle Update Notification: 26 bytes                                  *)
(***************************************************************************)

ThrottleUpdateNotification ==
    [ pad2                    : Sample(2),
      notifHeaderComp         : NotifHeaderComp5,
      throttleTimeInterval    : Sample(8),
      throttleNoMsgs          : Sample(4),
      throttleDisconnectLimit : Sample(4) ]

EncodeThrottleUpdateNotification(message) ==
    message.pad2
        \o EncodeNotifHeaderComp5(message.notifHeaderComp)
        \o message.throttleTimeInterval
        \o message.throttleNoMsgs
        \o message.throttleDisconnectLimit

DecodeThrottleUpdateNotification(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET notifHeaderComp == DecodeNotifHeaderComp5(pad2.rest) IN IF ~notifHeaderComp.ok THEN Fail ELSE
    LET throttleTimeInterval == ReadBytes(notifHeaderComp.rest, 8) IN IF ~throttleTimeInterval.ok THEN Fail ELSE
    LET throttleNoMsgs == ReadBytes(throttleTimeInterval.rest, 4) IN IF ~throttleNoMsgs.ok THEN Fail ELSE
    LET throttleDisconnectLimit == ReadBytes(throttleNoMsgs.rest, 4) IN IF ~throttleDisconnectLimit.ok THEN Fail ELSE
    Ok([ pad2                    |-> pad2.value,
         notifHeaderComp         |-> notifHeaderComp.value,
         throttleTimeInterval    |-> throttleTimeInterval.value,
         throttleNoMsgs          |-> throttleNoMsgs.value,
         throttleDisconnectLimit |-> throttleDisconnectLimit.value ], throttleDisconnectLimit.rest)

ZeroThrottleUpdateNotification ==
    [ pad2                    |-> [i \in 1 .. 2 |-> 0],
      notifHeaderComp         |-> ZeroNotifHeaderComp5,
      throttleTimeInterval    |-> [i \in 1 .. 8 |-> 0],
      throttleNoMsgs          |-> [i \in 1 .. 4 |-> 0],
      throttleDisconnectLimit |-> [i \in 1 .. 4 |-> 0] ]

(* Throttle Update Notification at zero, then each field in turn at the values it is checked at *)
CheckedThrottleUpdateNotification ==
    { ZeroThrottleUpdateNotification }
        \cup { [ZeroThrottleUpdateNotification EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroThrottleUpdateNotification EXCEPT !.notifHeaderComp = one] : one \in CheckedNotifHeaderComp5 }
        \cup { [ZeroThrottleUpdateNotification EXCEPT !.throttleTimeInterval = one] : one \in Sample(8) }
        \cup { [ZeroThrottleUpdateNotification EXCEPT !.throttleNoMsgs = one] : one \in Sample(4) }
        \cup { [ZeroThrottleUpdateNotification EXCEPT !.throttleDisconnectLimit = one] : one \in Sample(4) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp14 ==
    [ sendingTime    : Sample(8),
      applSeqNum     : Sample(8),
      applSubId      : Sample(4),
      partitionId    : Sample(2),
      applResendFlag : Sample(1),
      applId         : Sample(1),
      lastFragment   : Sample(1),
      pad7           : Sample(7) ]

EncodeRbcHeaderComp14(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.applSubId
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderComp14(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET applSubId == ReadBytes(applSeqNum.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ sendingTime    |-> sendingTime.value,
         applSeqNum     |-> applSeqNum.value,
         applSubId      |-> applSubId.value,
         partitionId    |-> partitionId.value,
         applResendFlag |-> applResendFlag.value,
         applId         |-> applId.value,
         lastFragment   |-> lastFragment.value,
         pad7           |-> pad7.value ], pad7.rest)

ZeroRbcHeaderComp14 ==
    [ sendingTime    |-> [i \in 1 .. 8 |-> 0],
      applSeqNum     |-> [i \in 1 .. 8 |-> 0],
      applSubId      |-> [i \in 1 .. 4 |-> 0],
      partitionId    |-> [i \in 1 .. 2 |-> 0],
      applResendFlag |-> [i \in 1 .. 1 |-> 0],
      applId         |-> [i \in 1 .. 1 |-> 0],
      lastFragment   |-> [i \in 1 .. 1 |-> 0],
      pad7           |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp14 ==
    { ZeroRbcHeaderComp14 }
        \cup { [ZeroRbcHeaderComp14 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp14 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp14 EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp14 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp14 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp14 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp14 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp14 EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Trade Broadcast: 306 bytes                                              *)
(***************************************************************************)

TradeBroadcast ==
    [ pad2                            : Sample(2),
      rbcHeaderComp                   : RbcHeaderComp14,
      securityId                      : Sample(8),
      relatedSecurityId               : Sample(8),
      price                           : Sample(8),
      lastPx                          : Sample(8),
      sideLastPx                      : Sample(8),
      clearingTradePrice              : Sample(8),
      transactTime                    : Sample(8),
      orderId                         : Sample(8),
      clOrdId                         : Sample(8),
      tradeId                         : Sample(4),
      origTradeId                     : Sample(4),
      rootPartyIdExecutingUnit        : Sample(4),
      rootPartyIdSessionId            : Sample(4),
      rootPartyIdExecutingTrader      : Sample(4),
      rootPartyIdClearingUnit         : Sample(4),
      cumQty                          : Sample(4),
      leavesQty                       : Sample(4),
      marketSegmentId                 : Sample(4),
      relatedSymbol                   : Sample(4),
      lastQty                         : Sample(4),
      sideLastQty                     : Sample(4),
      clearingTradeQty                : Sample(4),
      sideTradeId                     : Sample(4),
      matchDate                       : Sample(4),
      trdMatchId                      : Sample(4),
      strategyLinkId                  : Sample(4),
      totNumTradeReports              : Sample(4),
      multiLegReportingType           : Sample(1),
      tradeReportType                 : Sample(1),
      transferReason                  : Sample(1),
      rootPartyIdBeneficiary          : Sample(9),
      rootPartyIdTakeUpTradingFirm    : Sample(5),
      rootPartyIdOrderOriginationFirm : Sample(7),
      matchType                       : Sample(1),
      matchSubType                    : Sample(1),
      side                            : Sample(1),
      sideLiquidityInd                : Sample(1),
      tradingCapacity                 : Sample(1),
      account                         : Sample(2),
      rootPartyIdPositionAccount      : Sample(32),
      positionEffect                  : Sample(1),
      custOrderHandlingInst           : Sample(1),
      freeText1                       : Sample(12),
      freeText2                       : Sample(12),
      freeText3                       : Sample(12),
      orderCategory                   : Sample(1),
      ordType                         : Sample(1),
      relatedProductComplex           : Sample(1),
      orderSide                       : Sample(1),
      rootPartyClearingOrganization   : Sample(4),
      rootPartyExecutingFirm          : Sample(5),
      rootPartyExecutingTrader        : Sample(6),
      rootPartyClearingFirm           : Sample(5),
      pad3                            : Sample(3) ]

EncodeTradeBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderComp14(message.rbcHeaderComp)
        \o message.securityId
        \o message.relatedSecurityId
        \o message.price
        \o message.lastPx
        \o message.sideLastPx
        \o message.clearingTradePrice
        \o message.transactTime
        \o message.orderId
        \o message.clOrdId
        \o message.tradeId
        \o message.origTradeId
        \o message.rootPartyIdExecutingUnit
        \o message.rootPartyIdSessionId
        \o message.rootPartyIdExecutingTrader
        \o message.rootPartyIdClearingUnit
        \o message.cumQty
        \o message.leavesQty
        \o message.marketSegmentId
        \o message.relatedSymbol
        \o message.lastQty
        \o message.sideLastQty
        \o message.clearingTradeQty
        \o message.sideTradeId
        \o message.matchDate
        \o message.trdMatchId
        \o message.strategyLinkId
        \o message.totNumTradeReports
        \o message.multiLegReportingType
        \o message.tradeReportType
        \o message.transferReason
        \o message.rootPartyIdBeneficiary
        \o message.rootPartyIdTakeUpTradingFirm
        \o message.rootPartyIdOrderOriginationFirm
        \o message.matchType
        \o message.matchSubType
        \o message.side
        \o message.sideLiquidityInd
        \o message.tradingCapacity
        \o message.account
        \o message.rootPartyIdPositionAccount
        \o message.positionEffect
        \o message.custOrderHandlingInst
        \o message.freeText1
        \o message.freeText2
        \o message.freeText3
        \o message.orderCategory
        \o message.ordType
        \o message.relatedProductComplex
        \o message.orderSide
        \o message.rootPartyClearingOrganization
        \o message.rootPartyExecutingFirm
        \o message.rootPartyExecutingTrader
        \o message.rootPartyClearingFirm
        \o message.pad3

DecodeTradeBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp14(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET securityId == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET relatedSecurityId == ReadBytes(securityId.rest, 8) IN IF ~relatedSecurityId.ok THEN Fail ELSE
    LET price == ReadBytes(relatedSecurityId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET lastPx == ReadBytes(price.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET sideLastPx == ReadBytes(lastPx.rest, 8) IN IF ~sideLastPx.ok THEN Fail ELSE
    LET clearingTradePrice == ReadBytes(sideLastPx.rest, 8) IN IF ~clearingTradePrice.ok THEN Fail ELSE
    LET transactTime == ReadBytes(clearingTradePrice.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET orderId == ReadBytes(transactTime.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(orderId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET tradeId == ReadBytes(clOrdId.rest, 4) IN IF ~tradeId.ok THEN Fail ELSE
    LET origTradeId == ReadBytes(tradeId.rest, 4) IN IF ~origTradeId.ok THEN Fail ELSE
    LET rootPartyIdExecutingUnit == ReadBytes(origTradeId.rest, 4) IN IF ~rootPartyIdExecutingUnit.ok THEN Fail ELSE
    LET rootPartyIdSessionId == ReadBytes(rootPartyIdExecutingUnit.rest, 4) IN IF ~rootPartyIdSessionId.ok THEN Fail ELSE
    LET rootPartyIdExecutingTrader == ReadBytes(rootPartyIdSessionId.rest, 4) IN IF ~rootPartyIdExecutingTrader.ok THEN Fail ELSE
    LET rootPartyIdClearingUnit == ReadBytes(rootPartyIdExecutingTrader.rest, 4) IN IF ~rootPartyIdClearingUnit.ok THEN Fail ELSE
    LET cumQty == ReadBytes(rootPartyIdClearingUnit.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(cumQty.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(leavesQty.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET relatedSymbol == ReadBytes(marketSegmentId.rest, 4) IN IF ~relatedSymbol.ok THEN Fail ELSE
    LET lastQty == ReadBytes(relatedSymbol.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET sideLastQty == ReadBytes(lastQty.rest, 4) IN IF ~sideLastQty.ok THEN Fail ELSE
    LET clearingTradeQty == ReadBytes(sideLastQty.rest, 4) IN IF ~clearingTradeQty.ok THEN Fail ELSE
    LET sideTradeId == ReadBytes(clearingTradeQty.rest, 4) IN IF ~sideTradeId.ok THEN Fail ELSE
    LET matchDate == ReadBytes(sideTradeId.rest, 4) IN IF ~matchDate.ok THEN Fail ELSE
    LET trdMatchId == ReadBytes(matchDate.rest, 4) IN IF ~trdMatchId.ok THEN Fail ELSE
    LET strategyLinkId == ReadBytes(trdMatchId.rest, 4) IN IF ~strategyLinkId.ok THEN Fail ELSE
    LET totNumTradeReports == ReadBytes(strategyLinkId.rest, 4) IN IF ~totNumTradeReports.ok THEN Fail ELSE
    LET multiLegReportingType == ReadBytes(totNumTradeReports.rest, 1) IN IF ~multiLegReportingType.ok THEN Fail ELSE
    LET tradeReportType == ReadBytes(multiLegReportingType.rest, 1) IN IF ~tradeReportType.ok THEN Fail ELSE
    LET transferReason == ReadBytes(tradeReportType.rest, 1) IN IF ~transferReason.ok THEN Fail ELSE
    LET rootPartyIdBeneficiary == ReadBytes(transferReason.rest, 9) IN IF ~rootPartyIdBeneficiary.ok THEN Fail ELSE
    LET rootPartyIdTakeUpTradingFirm == ReadBytes(rootPartyIdBeneficiary.rest, 5) IN IF ~rootPartyIdTakeUpTradingFirm.ok THEN Fail ELSE
    LET rootPartyIdOrderOriginationFirm == ReadBytes(rootPartyIdTakeUpTradingFirm.rest, 7) IN IF ~rootPartyIdOrderOriginationFirm.ok THEN Fail ELSE
    LET matchType == ReadBytes(rootPartyIdOrderOriginationFirm.rest, 1) IN IF ~matchType.ok THEN Fail ELSE
    LET matchSubType == ReadBytes(matchType.rest, 1) IN IF ~matchSubType.ok THEN Fail ELSE
    LET side == ReadBytes(matchSubType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET sideLiquidityInd == ReadBytes(side.rest, 1) IN IF ~sideLiquidityInd.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(sideLiquidityInd.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET account == ReadBytes(tradingCapacity.rest, 2) IN IF ~account.ok THEN Fail ELSE
    LET rootPartyIdPositionAccount == ReadBytes(account.rest, 32) IN IF ~rootPartyIdPositionAccount.ok THEN Fail ELSE
    LET positionEffect == ReadBytes(rootPartyIdPositionAccount.rest, 1) IN IF ~positionEffect.ok THEN Fail ELSE
    LET custOrderHandlingInst == ReadBytes(positionEffect.rest, 1) IN IF ~custOrderHandlingInst.ok THEN Fail ELSE
    LET freeText1 == ReadBytes(custOrderHandlingInst.rest, 12) IN IF ~freeText1.ok THEN Fail ELSE
    LET freeText2 == ReadBytes(freeText1.rest, 12) IN IF ~freeText2.ok THEN Fail ELSE
    LET freeText3 == ReadBytes(freeText2.rest, 12) IN IF ~freeText3.ok THEN Fail ELSE
    LET orderCategory == ReadBytes(freeText3.rest, 1) IN IF ~orderCategory.ok THEN Fail ELSE
    LET ordType == ReadBytes(orderCategory.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET relatedProductComplex == ReadBytes(ordType.rest, 1) IN IF ~relatedProductComplex.ok THEN Fail ELSE
    LET orderSide == ReadBytes(relatedProductComplex.rest, 1) IN IF ~orderSide.ok THEN Fail ELSE
    LET rootPartyClearingOrganization == ReadBytes(orderSide.rest, 4) IN IF ~rootPartyClearingOrganization.ok THEN Fail ELSE
    LET rootPartyExecutingFirm == ReadBytes(rootPartyClearingOrganization.rest, 5) IN IF ~rootPartyExecutingFirm.ok THEN Fail ELSE
    LET rootPartyExecutingTrader == ReadBytes(rootPartyExecutingFirm.rest, 6) IN IF ~rootPartyExecutingTrader.ok THEN Fail ELSE
    LET rootPartyClearingFirm == ReadBytes(rootPartyExecutingTrader.rest, 5) IN IF ~rootPartyClearingFirm.ok THEN Fail ELSE
    LET pad3 == ReadBytes(rootPartyClearingFirm.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ pad2                            |-> pad2.value,
         rbcHeaderComp                   |-> rbcHeaderComp.value,
         securityId                      |-> securityId.value,
         relatedSecurityId               |-> relatedSecurityId.value,
         price                           |-> price.value,
         lastPx                          |-> lastPx.value,
         sideLastPx                      |-> sideLastPx.value,
         clearingTradePrice              |-> clearingTradePrice.value,
         transactTime                    |-> transactTime.value,
         orderId                         |-> orderId.value,
         clOrdId                         |-> clOrdId.value,
         tradeId                         |-> tradeId.value,
         origTradeId                     |-> origTradeId.value,
         rootPartyIdExecutingUnit        |-> rootPartyIdExecutingUnit.value,
         rootPartyIdSessionId            |-> rootPartyIdSessionId.value,
         rootPartyIdExecutingTrader      |-> rootPartyIdExecutingTrader.value,
         rootPartyIdClearingUnit         |-> rootPartyIdClearingUnit.value,
         cumQty                          |-> cumQty.value,
         leavesQty                       |-> leavesQty.value,
         marketSegmentId                 |-> marketSegmentId.value,
         relatedSymbol                   |-> relatedSymbol.value,
         lastQty                         |-> lastQty.value,
         sideLastQty                     |-> sideLastQty.value,
         clearingTradeQty                |-> clearingTradeQty.value,
         sideTradeId                     |-> sideTradeId.value,
         matchDate                       |-> matchDate.value,
         trdMatchId                      |-> trdMatchId.value,
         strategyLinkId                  |-> strategyLinkId.value,
         totNumTradeReports              |-> totNumTradeReports.value,
         multiLegReportingType           |-> multiLegReportingType.value,
         tradeReportType                 |-> tradeReportType.value,
         transferReason                  |-> transferReason.value,
         rootPartyIdBeneficiary          |-> rootPartyIdBeneficiary.value,
         rootPartyIdTakeUpTradingFirm    |-> rootPartyIdTakeUpTradingFirm.value,
         rootPartyIdOrderOriginationFirm |-> rootPartyIdOrderOriginationFirm.value,
         matchType                       |-> matchType.value,
         matchSubType                    |-> matchSubType.value,
         side                            |-> side.value,
         sideLiquidityInd                |-> sideLiquidityInd.value,
         tradingCapacity                 |-> tradingCapacity.value,
         account                         |-> account.value,
         rootPartyIdPositionAccount      |-> rootPartyIdPositionAccount.value,
         positionEffect                  |-> positionEffect.value,
         custOrderHandlingInst           |-> custOrderHandlingInst.value,
         freeText1                       |-> freeText1.value,
         freeText2                       |-> freeText2.value,
         freeText3                       |-> freeText3.value,
         orderCategory                   |-> orderCategory.value,
         ordType                         |-> ordType.value,
         relatedProductComplex           |-> relatedProductComplex.value,
         orderSide                       |-> orderSide.value,
         rootPartyClearingOrganization   |-> rootPartyClearingOrganization.value,
         rootPartyExecutingFirm          |-> rootPartyExecutingFirm.value,
         rootPartyExecutingTrader        |-> rootPartyExecutingTrader.value,
         rootPartyClearingFirm           |-> rootPartyClearingFirm.value,
         pad3                            |-> pad3.value ], pad3.rest)

ZeroTradeBroadcast ==
    [ pad2                            |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp                   |-> ZeroRbcHeaderComp14,
      securityId                      |-> [i \in 1 .. 8 |-> 0],
      relatedSecurityId               |-> [i \in 1 .. 8 |-> 0],
      price                           |-> [i \in 1 .. 8 |-> 0],
      lastPx                          |-> [i \in 1 .. 8 |-> 0],
      sideLastPx                      |-> [i \in 1 .. 8 |-> 0],
      clearingTradePrice              |-> [i \in 1 .. 8 |-> 0],
      transactTime                    |-> [i \in 1 .. 8 |-> 0],
      orderId                         |-> [i \in 1 .. 8 |-> 0],
      clOrdId                         |-> [i \in 1 .. 8 |-> 0],
      tradeId                         |-> [i \in 1 .. 4 |-> 0],
      origTradeId                     |-> [i \in 1 .. 4 |-> 0],
      rootPartyIdExecutingUnit        |-> [i \in 1 .. 4 |-> 0],
      rootPartyIdSessionId            |-> [i \in 1 .. 4 |-> 0],
      rootPartyIdExecutingTrader      |-> [i \in 1 .. 4 |-> 0],
      rootPartyIdClearingUnit         |-> [i \in 1 .. 4 |-> 0],
      cumQty                          |-> [i \in 1 .. 4 |-> 0],
      leavesQty                       |-> [i \in 1 .. 4 |-> 0],
      marketSegmentId                 |-> [i \in 1 .. 4 |-> 0],
      relatedSymbol                   |-> [i \in 1 .. 4 |-> 0],
      lastQty                         |-> [i \in 1 .. 4 |-> 0],
      sideLastQty                     |-> [i \in 1 .. 4 |-> 0],
      clearingTradeQty                |-> [i \in 1 .. 4 |-> 0],
      sideTradeId                     |-> [i \in 1 .. 4 |-> 0],
      matchDate                       |-> [i \in 1 .. 4 |-> 0],
      trdMatchId                      |-> [i \in 1 .. 4 |-> 0],
      strategyLinkId                  |-> [i \in 1 .. 4 |-> 0],
      totNumTradeReports              |-> [i \in 1 .. 4 |-> 0],
      multiLegReportingType           |-> [i \in 1 .. 1 |-> 0],
      tradeReportType                 |-> [i \in 1 .. 1 |-> 0],
      transferReason                  |-> [i \in 1 .. 1 |-> 0],
      rootPartyIdBeneficiary          |-> [i \in 1 .. 9 |-> 0],
      rootPartyIdTakeUpTradingFirm    |-> [i \in 1 .. 5 |-> 0],
      rootPartyIdOrderOriginationFirm |-> [i \in 1 .. 7 |-> 0],
      matchType                       |-> [i \in 1 .. 1 |-> 0],
      matchSubType                    |-> [i \in 1 .. 1 |-> 0],
      side                            |-> [i \in 1 .. 1 |-> 0],
      sideLiquidityInd                |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                 |-> [i \in 1 .. 1 |-> 0],
      account                         |-> [i \in 1 .. 2 |-> 0],
      rootPartyIdPositionAccount      |-> [i \in 1 .. 32 |-> 0],
      positionEffect                  |-> [i \in 1 .. 1 |-> 0],
      custOrderHandlingInst           |-> [i \in 1 .. 1 |-> 0],
      freeText1                       |-> [i \in 1 .. 12 |-> 0],
      freeText2                       |-> [i \in 1 .. 12 |-> 0],
      freeText3                       |-> [i \in 1 .. 12 |-> 0],
      orderCategory                   |-> [i \in 1 .. 1 |-> 0],
      ordType                         |-> [i \in 1 .. 1 |-> 0],
      relatedProductComplex           |-> [i \in 1 .. 1 |-> 0],
      orderSide                       |-> [i \in 1 .. 1 |-> 0],
      rootPartyClearingOrganization   |-> [i \in 1 .. 4 |-> 0],
      rootPartyExecutingFirm          |-> [i \in 1 .. 5 |-> 0],
      rootPartyExecutingTrader        |-> [i \in 1 .. 6 |-> 0],
      rootPartyClearingFirm           |-> [i \in 1 .. 5 |-> 0],
      pad3                            |-> [i \in 1 .. 3 |-> 0] ]

(* Trade Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedTradeBroadcast ==
    { ZeroTradeBroadcast }
        \cup { [ZeroTradeBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroTradeBroadcast EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp14 }
        \cup { [ZeroTradeBroadcast EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroTradeBroadcast EXCEPT !.relatedSecurityId = one] : one \in Sample(8) }
        \cup { [ZeroTradeBroadcast EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeBroadcast EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroTradeBroadcast EXCEPT !.sideLastPx = one] : one \in Sample(8) }
        \cup { [ZeroTradeBroadcast EXCEPT !.clearingTradePrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeBroadcast EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeBroadcast EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroTradeBroadcast EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroTradeBroadcast EXCEPT !.tradeId = one] : one \in Sample(4) }
        \cup { [ZeroTradeBroadcast EXCEPT !.origTradeId = one] : one \in Sample(4) }
        \cup { [ZeroTradeBroadcast EXCEPT !.rootPartyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroTradeBroadcast EXCEPT !.rootPartyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroTradeBroadcast EXCEPT !.rootPartyIdExecutingTrader = one] : one \in Sample(4) }
        \cup { [ZeroTradeBroadcast EXCEPT !.rootPartyIdClearingUnit = one] : one \in Sample(4) }
        \cup { [ZeroTradeBroadcast EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeBroadcast EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeBroadcast EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroTradeBroadcast EXCEPT !.relatedSymbol = one] : one \in Sample(4) }
        \cup { [ZeroTradeBroadcast EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeBroadcast EXCEPT !.sideLastQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeBroadcast EXCEPT !.clearingTradeQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeBroadcast EXCEPT !.sideTradeId = one] : one \in Sample(4) }
        \cup { [ZeroTradeBroadcast EXCEPT !.matchDate = one] : one \in Sample(4) }
        \cup { [ZeroTradeBroadcast EXCEPT !.trdMatchId = one] : one \in Sample(4) }
        \cup { [ZeroTradeBroadcast EXCEPT !.strategyLinkId = one] : one \in Sample(4) }
        \cup { [ZeroTradeBroadcast EXCEPT !.totNumTradeReports = one] : one \in Sample(4) }
        \cup { [ZeroTradeBroadcast EXCEPT !.multiLegReportingType = one] : one \in Sample(1) }
        \cup { [ZeroTradeBroadcast EXCEPT !.tradeReportType = one] : one \in Sample(1) }
        \cup { [ZeroTradeBroadcast EXCEPT !.transferReason = one] : one \in Sample(1) }
        \cup { [ZeroTradeBroadcast EXCEPT !.rootPartyIdBeneficiary = one] : one \in Sample(9) }
        \cup { [ZeroTradeBroadcast EXCEPT !.rootPartyIdTakeUpTradingFirm = one] : one \in Sample(5) }
        \cup { [ZeroTradeBroadcast EXCEPT !.rootPartyIdOrderOriginationFirm = one] : one \in Sample(7) }
        \cup { [ZeroTradeBroadcast EXCEPT !.matchType = one] : one \in Sample(1) }
        \cup { [ZeroTradeBroadcast EXCEPT !.matchSubType = one] : one \in Sample(1) }
        \cup { [ZeroTradeBroadcast EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroTradeBroadcast EXCEPT !.sideLiquidityInd = one] : one \in Sample(1) }
        \cup { [ZeroTradeBroadcast EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroTradeBroadcast EXCEPT !.account = one] : one \in Sample(2) }
        \cup { [ZeroTradeBroadcast EXCEPT !.rootPartyIdPositionAccount = one] : one \in Sample(32) }
        \cup { [ZeroTradeBroadcast EXCEPT !.positionEffect = one] : one \in Sample(1) }
        \cup { [ZeroTradeBroadcast EXCEPT !.custOrderHandlingInst = one] : one \in Sample(1) }
        \cup { [ZeroTradeBroadcast EXCEPT !.freeText1 = one] : one \in Sample(12) }
        \cup { [ZeroTradeBroadcast EXCEPT !.freeText2 = one] : one \in Sample(12) }
        \cup { [ZeroTradeBroadcast EXCEPT !.freeText3 = one] : one \in Sample(12) }
        \cup { [ZeroTradeBroadcast EXCEPT !.orderCategory = one] : one \in Sample(1) }
        \cup { [ZeroTradeBroadcast EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroTradeBroadcast EXCEPT !.relatedProductComplex = one] : one \in Sample(1) }
        \cup { [ZeroTradeBroadcast EXCEPT !.orderSide = one] : one \in Sample(1) }
        \cup { [ZeroTradeBroadcast EXCEPT !.rootPartyClearingOrganization = one] : one \in Sample(4) }
        \cup { [ZeroTradeBroadcast EXCEPT !.rootPartyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroTradeBroadcast EXCEPT !.rootPartyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroTradeBroadcast EXCEPT !.rootPartyClearingFirm = one] : one \in Sample(5) }
        \cup { [ZeroTradeBroadcast EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Rbc Header Me Comp: 56 bytes                                            *)
(***************************************************************************)

RbcHeaderMeComp9 ==
    [ trdRegTsTimeOut : Sample(8),
      notificationIn  : Sample(8),
      sendingTime     : Sample(8),
      applSubId       : Sample(4),
      partitionId     : Sample(2),
      applMsgId       : Sample(16),
      applId          : Sample(1),
      applResendFlag  : Sample(1),
      lastFragment    : Sample(1),
      pad7            : Sample(7) ]

EncodeRbcHeaderMeComp9(message) ==
    message.trdRegTsTimeOut
        \o message.notificationIn
        \o message.sendingTime
        \o message.applSubId
        \o message.partitionId
        \o message.applMsgId
        \o message.applId
        \o message.applResendFlag
        \o message.lastFragment
        \o message.pad7

DecodeRbcHeaderMeComp9(bytes) ==
    LET trdRegTsTimeOut == ReadBytes(bytes, 8) IN IF ~trdRegTsTimeOut.ok THEN Fail ELSE
    LET notificationIn == ReadBytes(trdRegTsTimeOut.rest, 8) IN IF ~notificationIn.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(notificationIn.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSubId == ReadBytes(sendingTime.rest, 4) IN IF ~applSubId.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applSubId.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applMsgId == ReadBytes(partitionId.rest, 16) IN IF ~applMsgId.ok THEN Fail ELSE
    LET applId == ReadBytes(applMsgId.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(applId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applResendFlag.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad7 == ReadBytes(lastFragment.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ trdRegTsTimeOut |-> trdRegTsTimeOut.value,
         notificationIn  |-> notificationIn.value,
         sendingTime     |-> sendingTime.value,
         applSubId       |-> applSubId.value,
         partitionId     |-> partitionId.value,
         applMsgId       |-> applMsgId.value,
         applId          |-> applId.value,
         applResendFlag  |-> applResendFlag.value,
         lastFragment    |-> lastFragment.value,
         pad7            |-> pad7.value ], pad7.rest)

ZeroRbcHeaderMeComp9 ==
    [ trdRegTsTimeOut |-> [i \in 1 .. 8 |-> 0],
      notificationIn  |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      applSubId       |-> [i \in 1 .. 4 |-> 0],
      partitionId     |-> [i \in 1 .. 2 |-> 0],
      applMsgId       |-> [i \in 1 .. 16 |-> 0],
      applId          |-> [i \in 1 .. 1 |-> 0],
      applResendFlag  |-> [i \in 1 .. 1 |-> 0],
      lastFragment    |-> [i \in 1 .. 1 |-> 0],
      pad7            |-> [i \in 1 .. 7 |-> 0] ]

(* Rbc Header Me Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderMeComp9 ==
    { ZeroRbcHeaderMeComp9 }
        \cup { [ZeroRbcHeaderMeComp9 EXCEPT !.trdRegTsTimeOut = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp9 EXCEPT !.notificationIn = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp9 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderMeComp9 EXCEPT !.applSubId = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderMeComp9 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderMeComp9 EXCEPT !.applMsgId = one] : one \in Sample(16) }
        \cup { [ZeroRbcHeaderMeComp9 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp9 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp9 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderMeComp9 EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Trading Session Status Broadcast: 90 bytes                              *)
(***************************************************************************)

TradingSessionStatusBroadcast ==
    [ pad2             : Sample(2),
      rbcHeaderMeComp  : RbcHeaderMeComp9,
      marketSegmentId  : Sample(4),
      tradeDate        : Sample(4),
      tradSesEvent     : Sample(1),
      refApplLastMsgId : Sample(16),
      pad7             : Sample(7) ]

EncodeTradingSessionStatusBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderMeComp9(message.rbcHeaderMeComp)
        \o message.marketSegmentId
        \o message.tradeDate
        \o message.tradSesEvent
        \o message.refApplLastMsgId
        \o message.pad7

DecodeTradingSessionStatusBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderMeComp == DecodeRbcHeaderMeComp9(pad2.rest) IN IF ~rbcHeaderMeComp.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(rbcHeaderMeComp.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(marketSegmentId.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    LET tradSesEvent == ReadBytes(tradeDate.rest, 1) IN IF ~tradSesEvent.ok THEN Fail ELSE
    LET refApplLastMsgId == ReadBytes(tradSesEvent.rest, 16) IN IF ~refApplLastMsgId.ok THEN Fail ELSE
    LET pad7 == ReadBytes(refApplLastMsgId.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ pad2             |-> pad2.value,
         rbcHeaderMeComp  |-> rbcHeaderMeComp.value,
         marketSegmentId  |-> marketSegmentId.value,
         tradeDate        |-> tradeDate.value,
         tradSesEvent     |-> tradSesEvent.value,
         refApplLastMsgId |-> refApplLastMsgId.value,
         pad7             |-> pad7.value ], pad7.rest)

ZeroTradingSessionStatusBroadcast ==
    [ pad2             |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderMeComp  |-> ZeroRbcHeaderMeComp9,
      marketSegmentId  |-> [i \in 1 .. 4 |-> 0],
      tradeDate        |-> [i \in 1 .. 4 |-> 0],
      tradSesEvent     |-> [i \in 1 .. 1 |-> 0],
      refApplLastMsgId |-> [i \in 1 .. 16 |-> 0],
      pad7             |-> [i \in 1 .. 7 |-> 0] ]

(* Trading Session Status Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedTradingSessionStatusBroadcast ==
    { ZeroTradingSessionStatusBroadcast }
        \cup { [ZeroTradingSessionStatusBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroTradingSessionStatusBroadcast EXCEPT !.rbcHeaderMeComp = one] : one \in CheckedRbcHeaderMeComp9 }
        \cup { [ZeroTradingSessionStatusBroadcast EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroTradingSessionStatusBroadcast EXCEPT !.tradeDate = one] : one \in Sample(4) }
        \cup { [ZeroTradingSessionStatusBroadcast EXCEPT !.tradSesEvent = one] : one \in Sample(1) }
        \cup { [ZeroTradingSessionStatusBroadcast EXCEPT !.refApplLastMsgId = one] : one \in Sample(16) }
        \cup { [ZeroTradingSessionStatusBroadcast EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Response Header Comp: 24 bytes                                          *)
(***************************************************************************)

ResponseHeaderComp11 ==
    [ requestTime : Sample(8),
      sendingTime : Sample(8),
      msgSeqNum   : Sample(4),
      pad4        : Sample(4) ]

EncodeResponseHeaderComp11(message) ==
    message.requestTime
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.pad4

DecodeResponseHeaderComp11(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(requestTime.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET pad4 == ReadBytes(msgSeqNum.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ requestTime |-> requestTime.value,
         sendingTime |-> sendingTime.value,
         msgSeqNum   |-> msgSeqNum.value,
         pad4        |-> pad4.value ], pad4.rest)

ZeroResponseHeaderComp11 ==
    [ requestTime |-> [i \in 1 .. 8 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      pad4        |-> [i \in 1 .. 4 |-> 0] ]

(* Response Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderComp11 ==
    { ZeroResponseHeaderComp11 }
        \cup { [ZeroResponseHeaderComp11 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp11 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp11 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderComp11 EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Unsubscribe Response: 26 bytes                                          *)
(***************************************************************************)

UnsubscribeResponse ==
    [ pad2               : Sample(2),
      responseHeaderComp : ResponseHeaderComp11 ]

EncodeUnsubscribeResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderComp11(message.responseHeaderComp)

DecodeUnsubscribeResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderComp == DecodeResponseHeaderComp11(pad2.rest) IN IF ~responseHeaderComp.ok THEN Fail ELSE
    Ok([ pad2               |-> pad2.value,
         responseHeaderComp |-> responseHeaderComp.value ], responseHeaderComp.rest)

ZeroUnsubscribeResponse ==
    [ pad2               |-> [i \in 1 .. 2 |-> 0],
      responseHeaderComp |-> ZeroResponseHeaderComp11 ]

(* Unsubscribe Response at zero, then each field in turn at the values it is checked at *)
CheckedUnsubscribeResponse ==
    { ZeroUnsubscribeResponse }
        \cup { [ZeroUnsubscribeResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroUnsubscribeResponse EXCEPT !.responseHeaderComp = one] : one \in CheckedResponseHeaderComp11 }

(***************************************************************************)
(* Response Header Comp: 24 bytes                                          *)
(***************************************************************************)

ResponseHeaderComp12 ==
    [ requestTime : Sample(8),
      sendingTime : Sample(8),
      msgSeqNum   : Sample(4),
      pad4        : Sample(4) ]

EncodeResponseHeaderComp12(message) ==
    message.requestTime
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.pad4

DecodeResponseHeaderComp12(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(requestTime.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET pad4 == ReadBytes(msgSeqNum.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ requestTime |-> requestTime.value,
         sendingTime |-> sendingTime.value,
         msgSeqNum   |-> msgSeqNum.value,
         pad4        |-> pad4.value ], pad4.rest)

ZeroResponseHeaderComp12 ==
    [ requestTime |-> [i \in 1 .. 8 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      pad4        |-> [i \in 1 .. 4 |-> 0] ]

(* Response Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderComp12 ==
    { ZeroResponseHeaderComp12 }
        \cup { [ZeroResponseHeaderComp12 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp12 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp12 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderComp12 EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* User Login Response: 26 bytes                                           *)
(***************************************************************************)

UserLoginResponse ==
    [ pad2               : Sample(2),
      responseHeaderComp : ResponseHeaderComp12 ]

EncodeUserLoginResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderComp12(message.responseHeaderComp)

DecodeUserLoginResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderComp == DecodeResponseHeaderComp12(pad2.rest) IN IF ~responseHeaderComp.ok THEN Fail ELSE
    Ok([ pad2               |-> pad2.value,
         responseHeaderComp |-> responseHeaderComp.value ], responseHeaderComp.rest)

ZeroUserLoginResponse ==
    [ pad2               |-> [i \in 1 .. 2 |-> 0],
      responseHeaderComp |-> ZeroResponseHeaderComp12 ]

(* User Login Response at zero, then each field in turn at the values it is checked at *)
CheckedUserLoginResponse ==
    { ZeroUserLoginResponse }
        \cup { [ZeroUserLoginResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroUserLoginResponse EXCEPT !.responseHeaderComp = one] : one \in CheckedResponseHeaderComp12 }

(***************************************************************************)
(* Response Header Comp: 24 bytes                                          *)
(***************************************************************************)

ResponseHeaderComp13 ==
    [ requestTime : Sample(8),
      sendingTime : Sample(8),
      msgSeqNum   : Sample(4),
      pad4        : Sample(4) ]

EncodeResponseHeaderComp13(message) ==
    message.requestTime
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.pad4

DecodeResponseHeaderComp13(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(requestTime.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET pad4 == ReadBytes(msgSeqNum.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ requestTime |-> requestTime.value,
         sendingTime |-> sendingTime.value,
         msgSeqNum   |-> msgSeqNum.value,
         pad4        |-> pad4.value ], pad4.rest)

ZeroResponseHeaderComp13 ==
    [ requestTime |-> [i \in 1 .. 8 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      pad4        |-> [i \in 1 .. 4 |-> 0] ]

(* Response Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderComp13 ==
    { ZeroResponseHeaderComp13 }
        \cup { [ZeroResponseHeaderComp13 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp13 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp13 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderComp13 EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* User Logout Response: 26 bytes                                          *)
(***************************************************************************)

UserLogoutResponse ==
    [ pad2               : Sample(2),
      responseHeaderComp : ResponseHeaderComp13 ]

EncodeUserLogoutResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderComp13(message.responseHeaderComp)

DecodeUserLogoutResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderComp == DecodeResponseHeaderComp13(pad2.rest) IN IF ~responseHeaderComp.ok THEN Fail ELSE
    Ok([ pad2               |-> pad2.value,
         responseHeaderComp |-> responseHeaderComp.value ], responseHeaderComp.rest)

ZeroUserLogoutResponse ==
    [ pad2               |-> [i \in 1 .. 2 |-> 0],
      responseHeaderComp |-> ZeroResponseHeaderComp13 ]

(* User Logout Response at zero, then each field in turn at the values it is checked at *)
CheckedUserLogoutResponse ==
    { ZeroUserLogoutResponse }
        \cup { [ZeroUserLogoutResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroUserLogoutResponse EXCEPT !.responseHeaderComp = one] : one \in CheckedResponseHeaderComp13 }

(***************************************************************************)
(* Server Payload, selected by Template Id                                 *)
(***************************************************************************)

AddComplexInstrumentResponseCode == 10302  \* 0x283e
AddFlexibleInstrumentResponseCode == 10310  \* 0x2846
BroadcastErrorNotificationCode == 10032  \* 0x2730
CrossRequestResponseCode == 10119  \* 0x2787
DeleteAllOrderBroadcastCode == 10122  \* 0x278a
DeleteAllOrderNrResponseCode == 10124  \* 0x278c
DeleteAllOrderQuoteEventBroadcastCode == 10308  \* 0x2844
DeleteAllOrderResponseCode == 10121  \* 0x2789
DeleteAllQuoteBroadcastCode == 10410  \* 0x28aa
DeleteAllQuoteResponseCode == 10409  \* 0x28a9
DeleteOrderBroadcastCode == 10112  \* 0x2780
DeleteOrderNrResponseCode == 10111  \* 0x277f
DeleteOrderResponseCode == 10110  \* 0x277e
ForcedLogoutNotificationCode == 10012  \* 0x271c
ForcedUserLogoutNotificationCode == 10043  \* 0x273b
GatewayResponseCode == 10021  \* 0x2725
HeartbeatNotificationCode == 10023  \* 0x2727
InquireEnrichmentRuleIdListResponseCode == 10041  \* 0x2739
InquireMmParameterResponseCode == 10306  \* 0x2842
InquireSessionListResponseCode == 10036  \* 0x2734
InquireUserResponseCode == 10039  \* 0x2737
LegalNotificationBroadcastCode == 10037  \* 0x2735
LogonResponseCode == 10001  \* 0x2711
LogoutResponseCode == 10003  \* 0x2713
MmParameterDefinitionResponseCode == 10304  \* 0x2840
MassQuoteResponseCode == 10406  \* 0x28a6
ModifyOrderNrResponseCode == 10108  \* 0x277c
ModifyOrderResponseCode == 10107  \* 0x277b
NewOrderNrResponseCode == 10102  \* 0x2776
NewOrderResponseCode == 10101  \* 0x2775
NewsBroadcastCode == 10031  \* 0x272f
OrderExecNotificationCode == 10104  \* 0x2778
OrderExecReportBroadcastCode == 10117  \* 0x2785
OrderExecResponseCode == 10103  \* 0x2777
PartyActionReportCode == 10042  \* 0x273a
PartyEntitlementsUpdateReportCode == 10034  \* 0x2732
QuoteActivationNotificationCode == 10411  \* 0x28ab
QuoteActivationResponseCode == 10404  \* 0x28a4
QuoteExecutionReportCode == 10407  \* 0x28a7
RfqResponseCode == 10402  \* 0x28a2
RejectCode == 10010  \* 0x271a
RetransmitMeMessageResponseCode == 10027  \* 0x272b
RetransmitResponseCode == 10009  \* 0x2719
RiskNotificationBroadcastCode == 10033  \* 0x2731
ServiceAvailabilityBroadcastCode == 10030  \* 0x272e
SubscribeResponseCode == 10005  \* 0x2715
TesApproveBroadcastCode == 10607  \* 0x296f
TesBroadcastCode == 10604  \* 0x296c
TesDeleteBroadcastCode == 10606  \* 0x296e
TesExecutionBroadcastCode == 10610  \* 0x2972
TesResponseCode == 10611  \* 0x2973
TesTradeBroadcastCode == 10614  \* 0x2976
TesTradingSessionStatusBroadcastCode == 10615  \* 0x2977
TesUploadBroadcastCode == 10613  \* 0x2975
TmTradingSessionStatusBroadcastCode == 10501  \* 0x2905
ThrottleUpdateNotificationCode == 10028  \* 0x272c
TradeBroadcastCode == 10500  \* 0x2904
TradingSessionStatusBroadcastCode == 10307  \* 0x2843
UnsubscribeResponseCode == 10007  \* 0x2717
UserLoginResponseCode == 10019  \* 0x2723
UserLogoutResponseCode == 10024  \* 0x2728

ServerPayload ==
    [ tag : {AddComplexInstrumentResponseCode}, body : AddComplexInstrumentResponse ]
        \cup [ tag : {AddFlexibleInstrumentResponseCode}, body : AddFlexibleInstrumentResponse ]
        \cup [ tag : {BroadcastErrorNotificationCode}, body : BroadcastErrorNotification ]
        \cup [ tag : {CrossRequestResponseCode}, body : CrossRequestResponse ]
        \cup [ tag : {DeleteAllOrderBroadcastCode}, body : DeleteAllOrderBroadcast ]
        \cup [ tag : {DeleteAllOrderNrResponseCode}, body : DeleteAllOrderNrResponse ]
        \cup [ tag : {DeleteAllOrderQuoteEventBroadcastCode}, body : DeleteAllOrderQuoteEventBroadcast ]
        \cup [ tag : {DeleteAllOrderResponseCode}, body : DeleteAllOrderResponse ]
        \cup [ tag : {DeleteAllQuoteBroadcastCode}, body : DeleteAllQuoteBroadcast ]
        \cup [ tag : {DeleteAllQuoteResponseCode}, body : DeleteAllQuoteResponse ]
        \cup [ tag : {DeleteOrderBroadcastCode}, body : DeleteOrderBroadcast ]
        \cup [ tag : {DeleteOrderNrResponseCode}, body : DeleteOrderNrResponse ]
        \cup [ tag : {DeleteOrderResponseCode}, body : DeleteOrderResponse ]
        \cup [ tag : {ForcedLogoutNotificationCode}, body : ForcedLogoutNotification ]
        \cup [ tag : {ForcedUserLogoutNotificationCode}, body : ForcedUserLogoutNotification ]
        \cup [ tag : {GatewayResponseCode}, body : GatewayResponse ]
        \cup [ tag : {HeartbeatNotificationCode}, body : HeartbeatNotification ]
        \cup [ tag : {InquireEnrichmentRuleIdListResponseCode}, body : InquireEnrichmentRuleIdListResponse ]
        \cup [ tag : {InquireMmParameterResponseCode}, body : InquireMmParameterResponse ]
        \cup [ tag : {InquireSessionListResponseCode}, body : InquireSessionListResponse ]
        \cup [ tag : {InquireUserResponseCode}, body : InquireUserResponse ]
        \cup [ tag : {LegalNotificationBroadcastCode}, body : LegalNotificationBroadcast ]
        \cup [ tag : {LogonResponseCode}, body : LogonResponse ]
        \cup [ tag : {LogoutResponseCode}, body : LogoutResponse ]
        \cup [ tag : {MmParameterDefinitionResponseCode}, body : MmParameterDefinitionResponse ]
        \cup [ tag : {MassQuoteResponseCode}, body : MassQuoteResponse ]
        \cup [ tag : {ModifyOrderNrResponseCode}, body : ModifyOrderNrResponse ]
        \cup [ tag : {ModifyOrderResponseCode}, body : ModifyOrderResponse ]
        \cup [ tag : {NewOrderNrResponseCode}, body : NewOrderNrResponse ]
        \cup [ tag : {NewOrderResponseCode}, body : NewOrderResponse ]
        \cup [ tag : {NewsBroadcastCode}, body : NewsBroadcast ]
        \cup [ tag : {OrderExecNotificationCode}, body : OrderExecNotification ]
        \cup [ tag : {OrderExecReportBroadcastCode}, body : OrderExecReportBroadcast ]
        \cup [ tag : {OrderExecResponseCode}, body : OrderExecResponse ]
        \cup [ tag : {PartyActionReportCode}, body : PartyActionReport ]
        \cup [ tag : {PartyEntitlementsUpdateReportCode}, body : PartyEntitlementsUpdateReport ]
        \cup [ tag : {QuoteActivationNotificationCode}, body : QuoteActivationNotification ]
        \cup [ tag : {QuoteActivationResponseCode}, body : QuoteActivationResponse ]
        \cup [ tag : {QuoteExecutionReportCode}, body : QuoteExecutionReport ]
        \cup [ tag : {RfqResponseCode}, body : RfqResponse ]
        \cup [ tag : {RejectCode}, body : Reject ]
        \cup [ tag : {RetransmitMeMessageResponseCode}, body : RetransmitMeMessageResponse ]
        \cup [ tag : {RetransmitResponseCode}, body : RetransmitResponse ]
        \cup [ tag : {RiskNotificationBroadcastCode}, body : RiskNotificationBroadcast ]
        \cup [ tag : {ServiceAvailabilityBroadcastCode}, body : ServiceAvailabilityBroadcast ]
        \cup [ tag : {SubscribeResponseCode}, body : SubscribeResponse ]
        \cup [ tag : {TesApproveBroadcastCode}, body : TesApproveBroadcast ]
        \cup [ tag : {TesBroadcastCode}, body : TesBroadcast ]
        \cup [ tag : {TesDeleteBroadcastCode}, body : TesDeleteBroadcast ]
        \cup [ tag : {TesExecutionBroadcastCode}, body : TesExecutionBroadcast ]
        \cup [ tag : {TesResponseCode}, body : TesResponse ]
        \cup [ tag : {TesTradeBroadcastCode}, body : TesTradeBroadcast ]
        \cup [ tag : {TesTradingSessionStatusBroadcastCode}, body : TesTradingSessionStatusBroadcast ]
        \cup [ tag : {TesUploadBroadcastCode}, body : TesUploadBroadcast ]
        \cup [ tag : {TmTradingSessionStatusBroadcastCode}, body : TmTradingSessionStatusBroadcast ]
        \cup [ tag : {ThrottleUpdateNotificationCode}, body : ThrottleUpdateNotification ]
        \cup [ tag : {TradeBroadcastCode}, body : TradeBroadcast ]
        \cup [ tag : {TradingSessionStatusBroadcastCode}, body : TradingSessionStatusBroadcast ]
        \cup [ tag : {UnsubscribeResponseCode}, body : UnsubscribeResponse ]
        \cup [ tag : {UserLoginResponseCode}, body : UserLoginResponse ]
        \cup [ tag : {UserLogoutResponseCode}, body : UserLogoutResponse ]

EncodeServerPayload(message) ==
    CASE message.tag = AddComplexInstrumentResponseCode -> EncodeAddComplexInstrumentResponse(message.body)
      [] message.tag = AddFlexibleInstrumentResponseCode -> EncodeAddFlexibleInstrumentResponse(message.body)
      [] message.tag = BroadcastErrorNotificationCode -> EncodeBroadcastErrorNotification(message.body)
      [] message.tag = CrossRequestResponseCode -> EncodeCrossRequestResponse(message.body)
      [] message.tag = DeleteAllOrderBroadcastCode -> EncodeDeleteAllOrderBroadcast(message.body)
      [] message.tag = DeleteAllOrderNrResponseCode -> EncodeDeleteAllOrderNrResponse(message.body)
      [] message.tag = DeleteAllOrderQuoteEventBroadcastCode -> EncodeDeleteAllOrderQuoteEventBroadcast(message.body)
      [] message.tag = DeleteAllOrderResponseCode -> EncodeDeleteAllOrderResponse(message.body)
      [] message.tag = DeleteAllQuoteBroadcastCode -> EncodeDeleteAllQuoteBroadcast(message.body)
      [] message.tag = DeleteAllQuoteResponseCode -> EncodeDeleteAllQuoteResponse(message.body)
      [] message.tag = DeleteOrderBroadcastCode -> EncodeDeleteOrderBroadcast(message.body)
      [] message.tag = DeleteOrderNrResponseCode -> EncodeDeleteOrderNrResponse(message.body)
      [] message.tag = DeleteOrderResponseCode -> EncodeDeleteOrderResponse(message.body)
      [] message.tag = ForcedLogoutNotificationCode -> EncodeForcedLogoutNotification(message.body)
      [] message.tag = ForcedUserLogoutNotificationCode -> EncodeForcedUserLogoutNotification(message.body)
      [] message.tag = GatewayResponseCode -> EncodeGatewayResponse(message.body)
      [] message.tag = HeartbeatNotificationCode -> EncodeHeartbeatNotification(message.body)
      [] message.tag = InquireEnrichmentRuleIdListResponseCode -> EncodeInquireEnrichmentRuleIdListResponse(message.body)
      [] message.tag = InquireMmParameterResponseCode -> EncodeInquireMmParameterResponse(message.body)
      [] message.tag = InquireSessionListResponseCode -> EncodeInquireSessionListResponse(message.body)
      [] message.tag = InquireUserResponseCode -> EncodeInquireUserResponse(message.body)
      [] message.tag = LegalNotificationBroadcastCode -> EncodeLegalNotificationBroadcast(message.body)
      [] message.tag = LogonResponseCode -> EncodeLogonResponse(message.body)
      [] message.tag = LogoutResponseCode -> EncodeLogoutResponse(message.body)
      [] message.tag = MmParameterDefinitionResponseCode -> EncodeMmParameterDefinitionResponse(message.body)
      [] message.tag = MassQuoteResponseCode -> EncodeMassQuoteResponse(message.body)
      [] message.tag = ModifyOrderNrResponseCode -> EncodeModifyOrderNrResponse(message.body)
      [] message.tag = ModifyOrderResponseCode -> EncodeModifyOrderResponse(message.body)
      [] message.tag = NewOrderNrResponseCode -> EncodeNewOrderNrResponse(message.body)
      [] message.tag = NewOrderResponseCode -> EncodeNewOrderResponse(message.body)
      [] message.tag = NewsBroadcastCode -> EncodeNewsBroadcast(message.body)
      [] message.tag = OrderExecNotificationCode -> EncodeOrderExecNotification(message.body)
      [] message.tag = OrderExecReportBroadcastCode -> EncodeOrderExecReportBroadcast(message.body)
      [] message.tag = OrderExecResponseCode -> EncodeOrderExecResponse(message.body)
      [] message.tag = PartyActionReportCode -> EncodePartyActionReport(message.body)
      [] message.tag = PartyEntitlementsUpdateReportCode -> EncodePartyEntitlementsUpdateReport(message.body)
      [] message.tag = QuoteActivationNotificationCode -> EncodeQuoteActivationNotification(message.body)
      [] message.tag = QuoteActivationResponseCode -> EncodeQuoteActivationResponse(message.body)
      [] message.tag = QuoteExecutionReportCode -> EncodeQuoteExecutionReport(message.body)
      [] message.tag = RfqResponseCode -> EncodeRfqResponse(message.body)
      [] message.tag = RejectCode -> EncodeReject(message.body)
      [] message.tag = RetransmitMeMessageResponseCode -> EncodeRetransmitMeMessageResponse(message.body)
      [] message.tag = RetransmitResponseCode -> EncodeRetransmitResponse(message.body)
      [] message.tag = RiskNotificationBroadcastCode -> EncodeRiskNotificationBroadcast(message.body)
      [] message.tag = ServiceAvailabilityBroadcastCode -> EncodeServiceAvailabilityBroadcast(message.body)
      [] message.tag = SubscribeResponseCode -> EncodeSubscribeResponse(message.body)
      [] message.tag = TesApproveBroadcastCode -> EncodeTesApproveBroadcast(message.body)
      [] message.tag = TesBroadcastCode -> EncodeTesBroadcast(message.body)
      [] message.tag = TesDeleteBroadcastCode -> EncodeTesDeleteBroadcast(message.body)
      [] message.tag = TesExecutionBroadcastCode -> EncodeTesExecutionBroadcast(message.body)
      [] message.tag = TesResponseCode -> EncodeTesResponse(message.body)
      [] message.tag = TesTradeBroadcastCode -> EncodeTesTradeBroadcast(message.body)
      [] message.tag = TesTradingSessionStatusBroadcastCode -> EncodeTesTradingSessionStatusBroadcast(message.body)
      [] message.tag = TesUploadBroadcastCode -> EncodeTesUploadBroadcast(message.body)
      [] message.tag = TmTradingSessionStatusBroadcastCode -> EncodeTmTradingSessionStatusBroadcast(message.body)
      [] message.tag = ThrottleUpdateNotificationCode -> EncodeThrottleUpdateNotification(message.body)
      [] message.tag = TradeBroadcastCode -> EncodeTradeBroadcast(message.body)
      [] message.tag = TradingSessionStatusBroadcastCode -> EncodeTradingSessionStatusBroadcast(message.body)
      [] message.tag = UnsubscribeResponseCode -> EncodeUnsubscribeResponse(message.body)
      [] message.tag = UserLoginResponseCode -> EncodeUserLoginResponse(message.body)
      [] message.tag = UserLogoutResponseCode -> EncodeUserLogoutResponse(message.body)

DecodeServerPayload(tag, bytes) ==
    LET read ==
            CASE tag = AddComplexInstrumentResponseCode -> DecodeAddComplexInstrumentResponse(bytes)
              [] tag = AddFlexibleInstrumentResponseCode -> DecodeAddFlexibleInstrumentResponse(bytes)
              [] tag = BroadcastErrorNotificationCode -> DecodeBroadcastErrorNotification(bytes)
              [] tag = CrossRequestResponseCode -> DecodeCrossRequestResponse(bytes)
              [] tag = DeleteAllOrderBroadcastCode -> DecodeDeleteAllOrderBroadcast(bytes)
              [] tag = DeleteAllOrderNrResponseCode -> DecodeDeleteAllOrderNrResponse(bytes)
              [] tag = DeleteAllOrderQuoteEventBroadcastCode -> DecodeDeleteAllOrderQuoteEventBroadcast(bytes)
              [] tag = DeleteAllOrderResponseCode -> DecodeDeleteAllOrderResponse(bytes)
              [] tag = DeleteAllQuoteBroadcastCode -> DecodeDeleteAllQuoteBroadcast(bytes)
              [] tag = DeleteAllQuoteResponseCode -> DecodeDeleteAllQuoteResponse(bytes)
              [] tag = DeleteOrderBroadcastCode -> DecodeDeleteOrderBroadcast(bytes)
              [] tag = DeleteOrderNrResponseCode -> DecodeDeleteOrderNrResponse(bytes)
              [] tag = DeleteOrderResponseCode -> DecodeDeleteOrderResponse(bytes)
              [] tag = ForcedLogoutNotificationCode -> DecodeForcedLogoutNotification(bytes)
              [] tag = ForcedUserLogoutNotificationCode -> DecodeForcedUserLogoutNotification(bytes)
              [] tag = GatewayResponseCode -> DecodeGatewayResponse(bytes)
              [] tag = HeartbeatNotificationCode -> DecodeHeartbeatNotification(bytes)
              [] tag = InquireEnrichmentRuleIdListResponseCode -> DecodeInquireEnrichmentRuleIdListResponse(bytes)
              [] tag = InquireMmParameterResponseCode -> DecodeInquireMmParameterResponse(bytes)
              [] tag = InquireSessionListResponseCode -> DecodeInquireSessionListResponse(bytes)
              [] tag = InquireUserResponseCode -> DecodeInquireUserResponse(bytes)
              [] tag = LegalNotificationBroadcastCode -> DecodeLegalNotificationBroadcast(bytes)
              [] tag = LogonResponseCode -> DecodeLogonResponse(bytes)
              [] tag = LogoutResponseCode -> DecodeLogoutResponse(bytes)
              [] tag = MmParameterDefinitionResponseCode -> DecodeMmParameterDefinitionResponse(bytes)
              [] tag = MassQuoteResponseCode -> DecodeMassQuoteResponse(bytes)
              [] tag = ModifyOrderNrResponseCode -> DecodeModifyOrderNrResponse(bytes)
              [] tag = ModifyOrderResponseCode -> DecodeModifyOrderResponse(bytes)
              [] tag = NewOrderNrResponseCode -> DecodeNewOrderNrResponse(bytes)
              [] tag = NewOrderResponseCode -> DecodeNewOrderResponse(bytes)
              [] tag = NewsBroadcastCode -> DecodeNewsBroadcast(bytes)
              [] tag = OrderExecNotificationCode -> DecodeOrderExecNotification(bytes)
              [] tag = OrderExecReportBroadcastCode -> DecodeOrderExecReportBroadcast(bytes)
              [] tag = OrderExecResponseCode -> DecodeOrderExecResponse(bytes)
              [] tag = PartyActionReportCode -> DecodePartyActionReport(bytes)
              [] tag = PartyEntitlementsUpdateReportCode -> DecodePartyEntitlementsUpdateReport(bytes)
              [] tag = QuoteActivationNotificationCode -> DecodeQuoteActivationNotification(bytes)
              [] tag = QuoteActivationResponseCode -> DecodeQuoteActivationResponse(bytes)
              [] tag = QuoteExecutionReportCode -> DecodeQuoteExecutionReport(bytes)
              [] tag = RfqResponseCode -> DecodeRfqResponse(bytes)
              [] tag = RejectCode -> DecodeReject(bytes)
              [] tag = RetransmitMeMessageResponseCode -> DecodeRetransmitMeMessageResponse(bytes)
              [] tag = RetransmitResponseCode -> DecodeRetransmitResponse(bytes)
              [] tag = RiskNotificationBroadcastCode -> DecodeRiskNotificationBroadcast(bytes)
              [] tag = ServiceAvailabilityBroadcastCode -> DecodeServiceAvailabilityBroadcast(bytes)
              [] tag = SubscribeResponseCode -> DecodeSubscribeResponse(bytes)
              [] tag = TesApproveBroadcastCode -> DecodeTesApproveBroadcast(bytes)
              [] tag = TesBroadcastCode -> DecodeTesBroadcast(bytes)
              [] tag = TesDeleteBroadcastCode -> DecodeTesDeleteBroadcast(bytes)
              [] tag = TesExecutionBroadcastCode -> DecodeTesExecutionBroadcast(bytes)
              [] tag = TesResponseCode -> DecodeTesResponse(bytes)
              [] tag = TesTradeBroadcastCode -> DecodeTesTradeBroadcast(bytes)
              [] tag = TesTradingSessionStatusBroadcastCode -> DecodeTesTradingSessionStatusBroadcast(bytes)
              [] tag = TesUploadBroadcastCode -> DecodeTesUploadBroadcast(bytes)
              [] tag = TmTradingSessionStatusBroadcastCode -> DecodeTmTradingSessionStatusBroadcast(bytes)
              [] tag = ThrottleUpdateNotificationCode -> DecodeThrottleUpdateNotification(bytes)
              [] tag = TradeBroadcastCode -> DecodeTradeBroadcast(bytes)
              [] tag = TradingSessionStatusBroadcastCode -> DecodeTradingSessionStatusBroadcast(bytes)
              [] tag = UnsubscribeResponseCode -> DecodeUnsubscribeResponse(bytes)
              [] tag = UserLoginResponseCode -> DecodeUserLoginResponse(bytes)
              [] tag = UserLogoutResponseCode -> DecodeUserLogoutResponse(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroServerPayload == [tag |-> AddComplexInstrumentResponseCode, body |-> ZeroAddComplexInstrumentResponse]

(* Each Server Payload in turn, at the values the message it names is checked at *)
CheckedServerPayload ==
    { [tag |-> AddComplexInstrumentResponseCode, body |-> one] : one \in CheckedAddComplexInstrumentResponse }
        \cup { [tag |-> AddFlexibleInstrumentResponseCode, body |-> one] : one \in CheckedAddFlexibleInstrumentResponse }
        \cup { [tag |-> BroadcastErrorNotificationCode, body |-> one] : one \in CheckedBroadcastErrorNotification }
        \cup { [tag |-> CrossRequestResponseCode, body |-> one] : one \in CheckedCrossRequestResponse }
        \cup { [tag |-> DeleteAllOrderBroadcastCode, body |-> one] : one \in CheckedDeleteAllOrderBroadcast }
        \cup { [tag |-> DeleteAllOrderNrResponseCode, body |-> one] : one \in CheckedDeleteAllOrderNrResponse }
        \cup { [tag |-> DeleteAllOrderQuoteEventBroadcastCode, body |-> one] : one \in CheckedDeleteAllOrderQuoteEventBroadcast }
        \cup { [tag |-> DeleteAllOrderResponseCode, body |-> one] : one \in CheckedDeleteAllOrderResponse }
        \cup { [tag |-> DeleteAllQuoteBroadcastCode, body |-> one] : one \in CheckedDeleteAllQuoteBroadcast }
        \cup { [tag |-> DeleteAllQuoteResponseCode, body |-> one] : one \in CheckedDeleteAllQuoteResponse }
        \cup { [tag |-> DeleteOrderBroadcastCode, body |-> one] : one \in CheckedDeleteOrderBroadcast }
        \cup { [tag |-> DeleteOrderNrResponseCode, body |-> one] : one \in CheckedDeleteOrderNrResponse }
        \cup { [tag |-> DeleteOrderResponseCode, body |-> one] : one \in CheckedDeleteOrderResponse }
        \cup { [tag |-> ForcedLogoutNotificationCode, body |-> one] : one \in CheckedForcedLogoutNotification }
        \cup { [tag |-> ForcedUserLogoutNotificationCode, body |-> one] : one \in CheckedForcedUserLogoutNotification }
        \cup { [tag |-> GatewayResponseCode, body |-> one] : one \in CheckedGatewayResponse }
        \cup { [tag |-> HeartbeatNotificationCode, body |-> one] : one \in CheckedHeartbeatNotification }
        \cup { [tag |-> InquireEnrichmentRuleIdListResponseCode, body |-> one] : one \in CheckedInquireEnrichmentRuleIdListResponse }
        \cup { [tag |-> InquireMmParameterResponseCode, body |-> one] : one \in CheckedInquireMmParameterResponse }
        \cup { [tag |-> InquireSessionListResponseCode, body |-> one] : one \in CheckedInquireSessionListResponse }
        \cup { [tag |-> InquireUserResponseCode, body |-> one] : one \in CheckedInquireUserResponse }
        \cup { [tag |-> LegalNotificationBroadcastCode, body |-> one] : one \in CheckedLegalNotificationBroadcast }
        \cup { [tag |-> LogonResponseCode, body |-> one] : one \in CheckedLogonResponse }
        \cup { [tag |-> LogoutResponseCode, body |-> one] : one \in CheckedLogoutResponse }
        \cup { [tag |-> MmParameterDefinitionResponseCode, body |-> one] : one \in CheckedMmParameterDefinitionResponse }
        \cup { [tag |-> MassQuoteResponseCode, body |-> one] : one \in CheckedMassQuoteResponse }
        \cup { [tag |-> ModifyOrderNrResponseCode, body |-> one] : one \in CheckedModifyOrderNrResponse }
        \cup { [tag |-> ModifyOrderResponseCode, body |-> one] : one \in CheckedModifyOrderResponse }
        \cup { [tag |-> NewOrderNrResponseCode, body |-> one] : one \in CheckedNewOrderNrResponse }
        \cup { [tag |-> NewOrderResponseCode, body |-> one] : one \in CheckedNewOrderResponse }
        \cup { [tag |-> NewsBroadcastCode, body |-> one] : one \in CheckedNewsBroadcast }
        \cup { [tag |-> OrderExecNotificationCode, body |-> one] : one \in CheckedOrderExecNotification }
        \cup { [tag |-> OrderExecReportBroadcastCode, body |-> one] : one \in CheckedOrderExecReportBroadcast }
        \cup { [tag |-> OrderExecResponseCode, body |-> one] : one \in CheckedOrderExecResponse }
        \cup { [tag |-> PartyActionReportCode, body |-> one] : one \in CheckedPartyActionReport }
        \cup { [tag |-> PartyEntitlementsUpdateReportCode, body |-> one] : one \in CheckedPartyEntitlementsUpdateReport }
        \cup { [tag |-> QuoteActivationNotificationCode, body |-> one] : one \in CheckedQuoteActivationNotification }
        \cup { [tag |-> QuoteActivationResponseCode, body |-> one] : one \in CheckedQuoteActivationResponse }
        \cup { [tag |-> QuoteExecutionReportCode, body |-> one] : one \in CheckedQuoteExecutionReport }
        \cup { [tag |-> RfqResponseCode, body |-> one] : one \in CheckedRfqResponse }
        \cup { [tag |-> RejectCode, body |-> one] : one \in CheckedReject }
        \cup { [tag |-> RetransmitMeMessageResponseCode, body |-> one] : one \in CheckedRetransmitMeMessageResponse }
        \cup { [tag |-> RetransmitResponseCode, body |-> one] : one \in CheckedRetransmitResponse }
        \cup { [tag |-> RiskNotificationBroadcastCode, body |-> one] : one \in CheckedRiskNotificationBroadcast }
        \cup { [tag |-> ServiceAvailabilityBroadcastCode, body |-> one] : one \in CheckedServiceAvailabilityBroadcast }
        \cup { [tag |-> SubscribeResponseCode, body |-> one] : one \in CheckedSubscribeResponse }
        \cup { [tag |-> TesApproveBroadcastCode, body |-> one] : one \in CheckedTesApproveBroadcast }
        \cup { [tag |-> TesBroadcastCode, body |-> one] : one \in CheckedTesBroadcast }
        \cup { [tag |-> TesDeleteBroadcastCode, body |-> one] : one \in CheckedTesDeleteBroadcast }
        \cup { [tag |-> TesExecutionBroadcastCode, body |-> one] : one \in CheckedTesExecutionBroadcast }
        \cup { [tag |-> TesResponseCode, body |-> one] : one \in CheckedTesResponse }
        \cup { [tag |-> TesTradeBroadcastCode, body |-> one] : one \in CheckedTesTradeBroadcast }
        \cup { [tag |-> TesTradingSessionStatusBroadcastCode, body |-> one] : one \in CheckedTesTradingSessionStatusBroadcast }
        \cup { [tag |-> TesUploadBroadcastCode, body |-> one] : one \in CheckedTesUploadBroadcast }
        \cup { [tag |-> TmTradingSessionStatusBroadcastCode, body |-> one] : one \in CheckedTmTradingSessionStatusBroadcast }
        \cup { [tag |-> ThrottleUpdateNotificationCode, body |-> one] : one \in CheckedThrottleUpdateNotification }
        \cup { [tag |-> TradeBroadcastCode, body |-> one] : one \in CheckedTradeBroadcast }
        \cup { [tag |-> TradingSessionStatusBroadcastCode, body |-> one] : one \in CheckedTradingSessionStatusBroadcast }
        \cup { [tag |-> UnsubscribeResponseCode, body |-> one] : one \in CheckedUnsubscribeResponse }
        \cup { [tag |-> UserLoginResponseCode, body |-> one] : one \in CheckedUserLoginResponse }
        \cup { [tag |-> UserLogoutResponseCode, body |-> one] : one \in CheckedUserLogoutResponse }

(***************************************************************************)
(* Server Message, framed by Body Len                                      *)
(***************************************************************************)

ServerMessage ==
    [ serverPayload : ServerPayload ]

EncodeServerMessageBody(message) ==
    EncodeUIntLE(message.serverPayload.tag, 2)
        \o EncodeServerPayload(message.serverPayload)

(* Body Len counts the bytes it frames, so it is written from them *)
EncodeServerMessage(message) ==
    LET body == EncodeServerMessageBody(message)
    IN  EncodeUIntLE(Len(body) + 4, 4) \o body

DecodeServerMessageBody(bytes) ==
    LET templateId == ReadUIntLE(bytes, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET serverPayload == DecodeServerPayload(templateId.value, templateId.rest) IN IF ~serverPayload.ok THEN Fail ELSE
    Ok([ serverPayload |-> serverPayload.value ], serverPayload.rest)

DecodeServerMessage(bytes) ==
    LET length == ReadUIntLE(bytes, 4) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 4 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeServerMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroServerMessage ==
    [ serverPayload |-> ZeroServerPayload ]

(* Server Message at zero, then each field in turn at the values it is checked at *)
CheckedServerMessage ==
    { ZeroServerMessage }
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
    { [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> AddComplexInstrumentResponseCode, body |-> ZeroAddComplexInstrumentResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> AddFlexibleInstrumentResponseCode, body |-> ZeroAddFlexibleInstrumentResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> BroadcastErrorNotificationCode, body |-> ZeroBroadcastErrorNotification]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> CrossRequestResponseCode, body |-> ZeroCrossRequestResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> DeleteAllOrderBroadcastCode, body |-> ZeroDeleteAllOrderBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> DeleteAllOrderNrResponseCode, body |-> ZeroDeleteAllOrderNrResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> DeleteAllOrderQuoteEventBroadcastCode, body |-> ZeroDeleteAllOrderQuoteEventBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> DeleteAllOrderResponseCode, body |-> ZeroDeleteAllOrderResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> DeleteAllQuoteBroadcastCode, body |-> ZeroDeleteAllQuoteBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> DeleteAllQuoteResponseCode, body |-> ZeroDeleteAllQuoteResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> DeleteOrderBroadcastCode, body |-> ZeroDeleteOrderBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> DeleteOrderNrResponseCode, body |-> ZeroDeleteOrderNrResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> DeleteOrderResponseCode, body |-> ZeroDeleteOrderResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> ForcedLogoutNotificationCode, body |-> ZeroForcedLogoutNotification]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> ForcedUserLogoutNotificationCode, body |-> ZeroForcedUserLogoutNotification]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> GatewayResponseCode, body |-> ZeroGatewayResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> HeartbeatNotificationCode, body |-> ZeroHeartbeatNotification]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> InquireEnrichmentRuleIdListResponseCode, body |-> ZeroInquireEnrichmentRuleIdListResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> InquireMmParameterResponseCode, body |-> ZeroInquireMmParameterResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> InquireSessionListResponseCode, body |-> ZeroInquireSessionListResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> InquireUserResponseCode, body |-> ZeroInquireUserResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> LegalNotificationBroadcastCode, body |-> ZeroLegalNotificationBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> LogonResponseCode, body |-> ZeroLogonResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> LogoutResponseCode, body |-> ZeroLogoutResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> MmParameterDefinitionResponseCode, body |-> ZeroMmParameterDefinitionResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> MassQuoteResponseCode, body |-> ZeroMassQuoteResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> ModifyOrderNrResponseCode, body |-> ZeroModifyOrderNrResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> ModifyOrderResponseCode, body |-> ZeroModifyOrderResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> NewOrderNrResponseCode, body |-> ZeroNewOrderNrResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> NewOrderResponseCode, body |-> ZeroNewOrderResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> NewsBroadcastCode, body |-> ZeroNewsBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> OrderExecNotificationCode, body |-> ZeroOrderExecNotification]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> OrderExecReportBroadcastCode, body |-> ZeroOrderExecReportBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> OrderExecResponseCode, body |-> ZeroOrderExecResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> PartyActionReportCode, body |-> ZeroPartyActionReport]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> PartyEntitlementsUpdateReportCode, body |-> ZeroPartyEntitlementsUpdateReport]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> QuoteActivationNotificationCode, body |-> ZeroQuoteActivationNotification]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> QuoteActivationResponseCode, body |-> ZeroQuoteActivationResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> QuoteExecutionReportCode, body |-> ZeroQuoteExecutionReport]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> RfqResponseCode, body |-> ZeroRfqResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> RejectCode, body |-> ZeroReject]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> RetransmitMeMessageResponseCode, body |-> ZeroRetransmitMeMessageResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> RetransmitResponseCode, body |-> ZeroRetransmitResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> RiskNotificationBroadcastCode, body |-> ZeroRiskNotificationBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> ServiceAvailabilityBroadcastCode, body |-> ZeroServiceAvailabilityBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> SubscribeResponseCode, body |-> ZeroSubscribeResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> TesApproveBroadcastCode, body |-> ZeroTesApproveBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> TesBroadcastCode, body |-> ZeroTesBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> TesDeleteBroadcastCode, body |-> ZeroTesDeleteBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> TesExecutionBroadcastCode, body |-> ZeroTesExecutionBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> TesResponseCode, body |-> ZeroTesResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> TesTradeBroadcastCode, body |-> ZeroTesTradeBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> TesTradingSessionStatusBroadcastCode, body |-> ZeroTesTradingSessionStatusBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> TesUploadBroadcastCode, body |-> ZeroTesUploadBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> TmTradingSessionStatusBroadcastCode, body |-> ZeroTmTradingSessionStatusBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> ThrottleUpdateNotificationCode, body |-> ZeroThrottleUpdateNotification]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> TradeBroadcastCode, body |-> ZeroTradeBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> TradingSessionStatusBroadcastCode, body |-> ZeroTradingSessionStatusBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> UnsubscribeResponseCode, body |-> ZeroUnsubscribeResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> UserLoginResponseCode, body |-> ZeroUserLoginResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> UserLogoutResponseCode, body |-> ZeroUserLogoutResponse]] }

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

(* Every Nr Response Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNrResponseHeaderMeComp ==
    \A message \in CheckedNrResponseHeaderMeComp :
        LET read == DecodeNrResponseHeaderMeComp(EncodeNrResponseHeaderMeComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrmt Leg Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrmtLegGrpComp ==
    \A message \in CheckedInstrmtLegGrpComp :
        LET read == DecodeInstrmtLegGrpComp(EncodeInstrmtLegGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Complex Instrument Response decodes back to what was encoded, and leaves nothing over *)
RoundTripAddComplexInstrumentResponse ==
    \A message \in CheckedAddComplexInstrumentResponse :
        LET read == DecodeAddComplexInstrumentResponse(EncodeAddComplexInstrumentResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Nr Response Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNrResponseHeaderMeComp2 ==
    \A message \in CheckedNrResponseHeaderMeComp2 :
        LET read == DecodeNrResponseHeaderMeComp2(EncodeNrResponseHeaderMeComp2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Flexible Instrument Response decodes back to what was encoded, and leaves nothing over *)
RoundTripAddFlexibleInstrumentResponse ==
    \A message \in CheckedAddFlexibleInstrumentResponse :
        LET read == DecodeAddFlexibleInstrumentResponse(EncodeAddFlexibleInstrumentResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Notif Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNotifHeaderComp ==
    \A message \in CheckedNotifHeaderComp :
        LET read == DecodeNotifHeaderComp(EncodeNotifHeaderComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Broadcast Error Notification decodes back to what was encoded, and leaves nothing over *)
RoundTripBroadcastErrorNotification ==
    \A message \in CheckedBroadcastErrorNotification :
        LET read == DecodeBroadcastErrorNotification(EncodeBroadcastErrorNotification(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Nr Response Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNrResponseHeaderMeComp3 ==
    \A message \in CheckedNrResponseHeaderMeComp3 :
        LET read == DecodeNrResponseHeaderMeComp3(EncodeNrResponseHeaderMeComp3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cross Request Response decodes back to what was encoded, and leaves nothing over *)
RoundTripCrossRequestResponse ==
    \A message \in CheckedCrossRequestResponse :
        LET read == DecodeCrossRequestResponse(EncodeCrossRequestResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderMeComp ==
    \A message \in CheckedRbcHeaderMeComp :
        LET read == DecodeRbcHeaderMeComp(EncodeRbcHeaderMeComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Not Affected Orders Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNotAffectedOrdersGrpComp ==
    \A message \in CheckedNotAffectedOrdersGrpComp :
        LET read == DecodeNotAffectedOrdersGrpComp(EncodeNotAffectedOrdersGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Delete All Order Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripDeleteAllOrderBroadcast ==
    \A message \in CheckedDeleteAllOrderBroadcast :
        LET read == DecodeDeleteAllOrderBroadcast(EncodeDeleteAllOrderBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Nr Response Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNrResponseHeaderMeComp4 ==
    \A message \in CheckedNrResponseHeaderMeComp4 :
        LET read == DecodeNrResponseHeaderMeComp4(EncodeNrResponseHeaderMeComp4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Delete All Order Nr Response decodes back to what was encoded, and leaves nothing over *)
RoundTripDeleteAllOrderNrResponse ==
    \A message \in CheckedDeleteAllOrderNrResponse :
        LET read == DecodeDeleteAllOrderNrResponse(EncodeDeleteAllOrderNrResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderMeComp2 ==
    \A message \in CheckedRbcHeaderMeComp2 :
        LET read == DecodeRbcHeaderMeComp2(EncodeRbcHeaderMeComp2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Delete All Order Quote Event Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripDeleteAllOrderQuoteEventBroadcast ==
    \A message \in CheckedDeleteAllOrderQuoteEventBroadcast :
        LET read == DecodeDeleteAllOrderQuoteEventBroadcast(EncodeDeleteAllOrderQuoteEventBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderMeComp ==
    \A message \in CheckedResponseHeaderMeComp :
        LET read == DecodeResponseHeaderMeComp(EncodeResponseHeaderMeComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Not Affected Orders Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNotAffectedOrdersGrpComp2 ==
    \A message \in CheckedNotAffectedOrdersGrpComp2 :
        LET read == DecodeNotAffectedOrdersGrpComp2(EncodeNotAffectedOrdersGrpComp2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Delete All Order Response decodes back to what was encoded, and leaves nothing over *)
RoundTripDeleteAllOrderResponse ==
    \A message \in CheckedDeleteAllOrderResponse :
        LET read == DecodeDeleteAllOrderResponse(EncodeDeleteAllOrderResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderMeComp3 ==
    \A message \in CheckedRbcHeaderMeComp3 :
        LET read == DecodeRbcHeaderMeComp3(EncodeRbcHeaderMeComp3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Not Affected Securities Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNotAffectedSecuritiesGrpComp ==
    \A message \in CheckedNotAffectedSecuritiesGrpComp :
        LET read == DecodeNotAffectedSecuritiesGrpComp(EncodeNotAffectedSecuritiesGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Delete All Quote Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripDeleteAllQuoteBroadcast ==
    \A message \in CheckedDeleteAllQuoteBroadcast :
        LET read == DecodeDeleteAllQuoteBroadcast(EncodeDeleteAllQuoteBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Nr Response Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNrResponseHeaderMeComp5 ==
    \A message \in CheckedNrResponseHeaderMeComp5 :
        LET read == DecodeNrResponseHeaderMeComp5(EncodeNrResponseHeaderMeComp5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Not Affected Securities Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNotAffectedSecuritiesGrpComp2 ==
    \A message \in CheckedNotAffectedSecuritiesGrpComp2 :
        LET read == DecodeNotAffectedSecuritiesGrpComp2(EncodeNotAffectedSecuritiesGrpComp2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Delete All Quote Response decodes back to what was encoded, and leaves nothing over *)
RoundTripDeleteAllQuoteResponse ==
    \A message \in CheckedDeleteAllQuoteResponse :
        LET read == DecodeDeleteAllQuoteResponse(EncodeDeleteAllQuoteResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderMeComp4 ==
    \A message \in CheckedRbcHeaderMeComp4 :
        LET read == DecodeRbcHeaderMeComp4(EncodeRbcHeaderMeComp4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Delete Order Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripDeleteOrderBroadcast ==
    \A message \in CheckedDeleteOrderBroadcast :
        LET read == DecodeDeleteOrderBroadcast(EncodeDeleteOrderBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Nr Response Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNrResponseHeaderMeComp6 ==
    \A message \in CheckedNrResponseHeaderMeComp6 :
        LET read == DecodeNrResponseHeaderMeComp6(EncodeNrResponseHeaderMeComp6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Delete Order Nr Response decodes back to what was encoded, and leaves nothing over *)
RoundTripDeleteOrderNrResponse ==
    \A message \in CheckedDeleteOrderNrResponse :
        LET read == DecodeDeleteOrderNrResponse(EncodeDeleteOrderNrResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderMeComp2 ==
    \A message \in CheckedResponseHeaderMeComp2 :
        LET read == DecodeResponseHeaderMeComp2(EncodeResponseHeaderMeComp2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Delete Order Response decodes back to what was encoded, and leaves nothing over *)
RoundTripDeleteOrderResponse ==
    \A message \in CheckedDeleteOrderResponse :
        LET read == DecodeDeleteOrderResponse(EncodeDeleteOrderResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Notif Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNotifHeaderComp2 ==
    \A message \in CheckedNotifHeaderComp2 :
        LET read == DecodeNotifHeaderComp2(EncodeNotifHeaderComp2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Forced Logout Notification decodes back to what was encoded, and leaves nothing over *)
RoundTripForcedLogoutNotification ==
    \A message \in CheckedForcedLogoutNotification :
        LET read == DecodeForcedLogoutNotification(EncodeForcedLogoutNotification(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Notif Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNotifHeaderComp3 ==
    \A message \in CheckedNotifHeaderComp3 :
        LET read == DecodeNotifHeaderComp3(EncodeNotifHeaderComp3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Forced User Logout Notification decodes back to what was encoded, and leaves nothing over *)
RoundTripForcedUserLogoutNotification ==
    \A message \in CheckedForcedUserLogoutNotification :
        LET read == DecodeForcedUserLogoutNotification(EncodeForcedUserLogoutNotification(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderComp ==
    \A message \in CheckedResponseHeaderComp :
        LET read == DecodeResponseHeaderComp(EncodeResponseHeaderComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Gateway Response decodes back to what was encoded, and leaves nothing over *)
RoundTripGatewayResponse ==
    \A message \in CheckedGatewayResponse :
        LET read == DecodeGatewayResponse(EncodeGatewayResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Notif Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNotifHeaderComp4 ==
    \A message \in CheckedNotifHeaderComp4 :
        LET read == DecodeNotifHeaderComp4(EncodeNotifHeaderComp4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Heartbeat Notification decodes back to what was encoded, and leaves nothing over *)
RoundTripHeartbeatNotification ==
    \A message \in CheckedHeartbeatNotification :
        LET read == DecodeHeartbeatNotification(EncodeHeartbeatNotification(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderComp2 ==
    \A message \in CheckedResponseHeaderComp2 :
        LET read == DecodeResponseHeaderComp2(EncodeResponseHeaderComp2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Enrichment Rules Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripEnrichmentRulesGrpComp ==
    \A message \in CheckedEnrichmentRulesGrpComp :
        LET read == DecodeEnrichmentRulesGrpComp(EncodeEnrichmentRulesGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inquire Enrichment Rule Id List Response decodes back to what was encoded, and leaves nothing over *)
RoundTripInquireEnrichmentRuleIdListResponse ==
    \A message \in CheckedInquireEnrichmentRuleIdListResponse :
        LET read == DecodeInquireEnrichmentRuleIdListResponse(EncodeInquireEnrichmentRuleIdListResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Nr Response Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNrResponseHeaderMeComp7 ==
    \A message \in CheckedNrResponseHeaderMeComp7 :
        LET read == DecodeNrResponseHeaderMeComp7(EncodeNrResponseHeaderMeComp7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mm Parameter Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripMmParameterGrpComp ==
    \A message \in CheckedMmParameterGrpComp :
        LET read == DecodeMmParameterGrpComp(EncodeMmParameterGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inquire Mm Parameter Response decodes back to what was encoded, and leaves nothing over *)
RoundTripInquireMmParameterResponse ==
    \A message \in CheckedInquireMmParameterResponse :
        LET read == DecodeInquireMmParameterResponse(EncodeInquireMmParameterResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderComp3 ==
    \A message \in CheckedResponseHeaderComp3 :
        LET read == DecodeResponseHeaderComp3(EncodeResponseHeaderComp3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sessions Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripSessionsGrpComp ==
    \A message \in CheckedSessionsGrpComp :
        LET read == DecodeSessionsGrpComp(EncodeSessionsGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inquire Session List Response decodes back to what was encoded, and leaves nothing over *)
RoundTripInquireSessionListResponse ==
    \A message \in CheckedInquireSessionListResponse :
        LET read == DecodeInquireSessionListResponse(EncodeInquireSessionListResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderComp4 ==
    \A message \in CheckedResponseHeaderComp4 :
        LET read == DecodeResponseHeaderComp4(EncodeResponseHeaderComp4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Party Details Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripPartyDetailsGrpComp ==
    \A message \in CheckedPartyDetailsGrpComp :
        LET read == DecodePartyDetailsGrpComp(EncodePartyDetailsGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inquire User Response decodes back to what was encoded, and leaves nothing over *)
RoundTripInquireUserResponse ==
    \A message \in CheckedInquireUserResponse :
        LET read == DecodeInquireUserResponse(EncodeInquireUserResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp ==
    \A message \in CheckedRbcHeaderComp :
        LET read == DecodeRbcHeaderComp(EncodeRbcHeaderComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Legal Notification Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripLegalNotificationBroadcast ==
    \A message \in CheckedLegalNotificationBroadcast :
        LET read == DecodeLegalNotificationBroadcast(EncodeLegalNotificationBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderComp5 ==
    \A message \in CheckedResponseHeaderComp5 :
        LET read == DecodeResponseHeaderComp5(EncodeResponseHeaderComp5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logon Response decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonResponse ==
    \A message \in CheckedLogonResponse :
        LET read == DecodeLogonResponse(EncodeLogonResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderComp6 ==
    \A message \in CheckedResponseHeaderComp6 :
        LET read == DecodeResponseHeaderComp6(EncodeResponseHeaderComp6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logout Response decodes back to what was encoded, and leaves nothing over *)
RoundTripLogoutResponse ==
    \A message \in CheckedLogoutResponse :
        LET read == DecodeLogoutResponse(EncodeLogoutResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Nr Response Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNrResponseHeaderMeComp8 ==
    \A message \in CheckedNrResponseHeaderMeComp8 :
        LET read == DecodeNrResponseHeaderMeComp8(EncodeNrResponseHeaderMeComp8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mm Parameter Definition Response decodes back to what was encoded, and leaves nothing over *)
RoundTripMmParameterDefinitionResponse ==
    \A message \in CheckedMmParameterDefinitionResponse :
        LET read == DecodeMmParameterDefinitionResponse(EncodeMmParameterDefinitionResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Nr Response Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNrResponseHeaderMeComp9 ==
    \A message \in CheckedNrResponseHeaderMeComp9 :
        LET read == DecodeNrResponseHeaderMeComp9(EncodeNrResponseHeaderMeComp9(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Entry Ack Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteEntryAckGrpComp ==
    \A message \in CheckedQuoteEntryAckGrpComp :
        LET read == DecodeQuoteEntryAckGrpComp(EncodeQuoteEntryAckGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Quote Response decodes back to what was encoded, and leaves nothing over *)
RoundTripMassQuoteResponse ==
    \A message \in CheckedMassQuoteResponse :
        LET read == DecodeMassQuoteResponse(EncodeMassQuoteResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Nr Response Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNrResponseHeaderMeComp10 ==
    \A message \in CheckedNrResponseHeaderMeComp10 :
        LET read == DecodeNrResponseHeaderMeComp10(EncodeNrResponseHeaderMeComp10(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modify Order Nr Response decodes back to what was encoded, and leaves nothing over *)
RoundTripModifyOrderNrResponse ==
    \A message \in CheckedModifyOrderNrResponse :
        LET read == DecodeModifyOrderNrResponse(EncodeModifyOrderNrResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderMeComp3 ==
    \A message \in CheckedResponseHeaderMeComp3 :
        LET read == DecodeResponseHeaderMeComp3(EncodeResponseHeaderMeComp3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modify Order Response decodes back to what was encoded, and leaves nothing over *)
RoundTripModifyOrderResponse ==
    \A message \in CheckedModifyOrderResponse :
        LET read == DecodeModifyOrderResponse(EncodeModifyOrderResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Nr Response Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNrResponseHeaderMeComp11 ==
    \A message \in CheckedNrResponseHeaderMeComp11 :
        LET read == DecodeNrResponseHeaderMeComp11(EncodeNrResponseHeaderMeComp11(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Nr Response decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderNrResponse ==
    \A message \in CheckedNewOrderNrResponse :
        LET read == DecodeNewOrderNrResponse(EncodeNewOrderNrResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderMeComp4 ==
    \A message \in CheckedResponseHeaderMeComp4 :
        LET read == DecodeResponseHeaderMeComp4(EncodeResponseHeaderMeComp4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Response decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderResponse ==
    \A message \in CheckedNewOrderResponse :
        LET read == DecodeNewOrderResponse(EncodeNewOrderResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp2 ==
    \A message \in CheckedRbcHeaderComp2 :
        LET read == DecodeRbcHeaderComp2(EncodeRbcHeaderComp2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every News Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripNewsBroadcast ==
    \A message \in CheckedNewsBroadcast :
        LET read == DecodeNewsBroadcast(EncodeNewsBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderMeComp5 ==
    \A message \in CheckedRbcHeaderMeComp5 :
        LET read == DecodeRbcHeaderMeComp5(EncodeRbcHeaderMeComp5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGrpComp ==
    \A message \in CheckedFillsGrpComp :
        LET read == DecodeFillsGrpComp(EncodeFillsGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrmnt Leg Exec Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrmntLegExecGrpComp ==
    \A message \in CheckedInstrmntLegExecGrpComp :
        LET read == DecodeInstrmntLegExecGrpComp(EncodeInstrmntLegExecGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Exec Notification decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderExecNotification ==
    \A message \in CheckedOrderExecNotification :
        LET read == DecodeOrderExecNotification(EncodeOrderExecNotification(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderMeComp6 ==
    \A message \in CheckedRbcHeaderMeComp6 :
        LET read == DecodeRbcHeaderMeComp6(EncodeRbcHeaderMeComp6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Leg Ord Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripLegOrdGrpComp ==
    \A message \in CheckedLegOrdGrpComp :
        LET read == DecodeLegOrdGrpComp(EncodeLegOrdGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGrpComp2 ==
    \A message \in CheckedFillsGrpComp2 :
        LET read == DecodeFillsGrpComp2(EncodeFillsGrpComp2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrmnt Leg Exec Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrmntLegExecGrpComp2 ==
    \A message \in CheckedInstrmntLegExecGrpComp2 :
        LET read == DecodeInstrmntLegExecGrpComp2(EncodeInstrmntLegExecGrpComp2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Exec Report Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderExecReportBroadcast ==
    \A message \in CheckedOrderExecReportBroadcast :
        LET read == DecodeOrderExecReportBroadcast(EncodeOrderExecReportBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderMeComp5 ==
    \A message \in CheckedResponseHeaderMeComp5 :
        LET read == DecodeResponseHeaderMeComp5(EncodeResponseHeaderMeComp5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGrpComp3 ==
    \A message \in CheckedFillsGrpComp3 :
        LET read == DecodeFillsGrpComp3(EncodeFillsGrpComp3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrmnt Leg Exec Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrmntLegExecGrpComp3 ==
    \A message \in CheckedInstrmntLegExecGrpComp3 :
        LET read == DecodeInstrmntLegExecGrpComp3(EncodeInstrmntLegExecGrpComp3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Exec Response decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderExecResponse ==
    \A message \in CheckedOrderExecResponse :
        LET read == DecodeOrderExecResponse(EncodeOrderExecResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp3 ==
    \A message \in CheckedRbcHeaderComp3 :
        LET read == DecodeRbcHeaderComp3(EncodeRbcHeaderComp3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Party Action Report decodes back to what was encoded, and leaves nothing over *)
RoundTripPartyActionReport ==
    \A message \in CheckedPartyActionReport :
        LET read == DecodePartyActionReport(EncodePartyActionReport(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp4 ==
    \A message \in CheckedRbcHeaderComp4 :
        LET read == DecodeRbcHeaderComp4(EncodeRbcHeaderComp4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Party Entitlements Update Report decodes back to what was encoded, and leaves nothing over *)
RoundTripPartyEntitlementsUpdateReport ==
    \A message \in CheckedPartyEntitlementsUpdateReport :
        LET read == DecodePartyEntitlementsUpdateReport(EncodePartyEntitlementsUpdateReport(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderMeComp7 ==
    \A message \in CheckedRbcHeaderMeComp7 :
        LET read == DecodeRbcHeaderMeComp7(EncodeRbcHeaderMeComp7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Not Affected Securities Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNotAffectedSecuritiesGrpComp3 ==
    \A message \in CheckedNotAffectedSecuritiesGrpComp3 :
        LET read == DecodeNotAffectedSecuritiesGrpComp3(EncodeNotAffectedSecuritiesGrpComp3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Activation Notification decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteActivationNotification ==
    \A message \in CheckedQuoteActivationNotification :
        LET read == DecodeQuoteActivationNotification(EncodeQuoteActivationNotification(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Nr Response Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNrResponseHeaderMeComp12 ==
    \A message \in CheckedNrResponseHeaderMeComp12 :
        LET read == DecodeNrResponseHeaderMeComp12(EncodeNrResponseHeaderMeComp12(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Not Affected Securities Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNotAffectedSecuritiesGrpComp4 ==
    \A message \in CheckedNotAffectedSecuritiesGrpComp4 :
        LET read == DecodeNotAffectedSecuritiesGrpComp4(EncodeNotAffectedSecuritiesGrpComp4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Activation Response decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteActivationResponse ==
    \A message \in CheckedQuoteActivationResponse :
        LET read == DecodeQuoteActivationResponse(EncodeQuoteActivationResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderMeComp8 ==
    \A message \in CheckedRbcHeaderMeComp8 :
        LET read == DecodeRbcHeaderMeComp8(EncodeRbcHeaderMeComp8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Event Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteEventGrpComp ==
    \A message \in CheckedQuoteEventGrpComp :
        LET read == DecodeQuoteEventGrpComp(EncodeQuoteEventGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Leg Exec Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteLegExecGrpComp ==
    \A message \in CheckedQuoteLegExecGrpComp :
        LET read == DecodeQuoteLegExecGrpComp(EncodeQuoteLegExecGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Execution Report decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteExecutionReport ==
    \A message \in CheckedQuoteExecutionReport :
        LET read == DecodeQuoteExecutionReport(EncodeQuoteExecutionReport(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Nr Response Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNrResponseHeaderMeComp13 ==
    \A message \in CheckedNrResponseHeaderMeComp13 :
        LET read == DecodeNrResponseHeaderMeComp13(EncodeNrResponseHeaderMeComp13(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rfq Response decodes back to what was encoded, and leaves nothing over *)
RoundTripRfqResponse ==
    \A message \in CheckedRfqResponse :
        LET read == DecodeRfqResponse(EncodeRfqResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Nr Response Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNrResponseHeaderMeComp14 ==
    \A message \in CheckedNrResponseHeaderMeComp14 :
        LET read == DecodeNrResponseHeaderMeComp14(EncodeNrResponseHeaderMeComp14(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reject decodes back to what was encoded, and leaves nothing over *)
RoundTripReject ==
    \A message \in CheckedReject :
        LET read == DecodeReject(EncodeReject(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderComp7 ==
    \A message \in CheckedResponseHeaderComp7 :
        LET read == DecodeResponseHeaderComp7(EncodeResponseHeaderComp7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retransmit Me Message Response decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmitMeMessageResponse ==
    \A message \in CheckedRetransmitMeMessageResponse :
        LET read == DecodeRetransmitMeMessageResponse(EncodeRetransmitMeMessageResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderComp8 ==
    \A message \in CheckedResponseHeaderComp8 :
        LET read == DecodeResponseHeaderComp8(EncodeResponseHeaderComp8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retransmit Response decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmitResponse ==
    \A message \in CheckedRetransmitResponse :
        LET read == DecodeRetransmitResponse(EncodeRetransmitResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp5 ==
    \A message \in CheckedRbcHeaderComp5 :
        LET read == DecodeRbcHeaderComp5(EncodeRbcHeaderComp5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Risk Notification Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripRiskNotificationBroadcast ==
    \A message \in CheckedRiskNotificationBroadcast :
        LET read == DecodeRiskNotificationBroadcast(EncodeRiskNotificationBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Nrbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNrbcHeaderComp ==
    \A message \in CheckedNrbcHeaderComp :
        LET read == DecodeNrbcHeaderComp(EncodeNrbcHeaderComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Service Availability Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripServiceAvailabilityBroadcast ==
    \A message \in CheckedServiceAvailabilityBroadcast :
        LET read == DecodeServiceAvailabilityBroadcast(EncodeServiceAvailabilityBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderComp9 ==
    \A message \in CheckedResponseHeaderComp9 :
        LET read == DecodeResponseHeaderComp9(EncodeResponseHeaderComp9(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Subscribe Response decodes back to what was encoded, and leaves nothing over *)
RoundTripSubscribeResponse ==
    \A message \in CheckedSubscribeResponse :
        LET read == DecodeSubscribeResponse(EncodeSubscribeResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp6 ==
    \A message \in CheckedRbcHeaderComp6 :
        LET read == DecodeRbcHeaderComp6(EncodeRbcHeaderComp6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Event Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentEventGrpComp ==
    \A message \in CheckedInstrumentEventGrpComp :
        LET read == DecodeInstrumentEventGrpComp(EncodeInstrumentEventGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Attribute Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentAttributeGrpComp ==
    \A message \in CheckedInstrumentAttributeGrpComp :
        LET read == DecodeInstrumentAttributeGrpComp(EncodeInstrumentAttributeGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Underlying Stip Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripUnderlyingStipGrpComp ==
    \A message \in CheckedUnderlyingStipGrpComp :
        LET read == DecodeUnderlyingStipGrpComp(EncodeUnderlyingStipGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Tes Approve Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripTesApproveBroadcast ==
    \A message \in CheckedTesApproveBroadcast :
        LET read == DecodeTesApproveBroadcast(EncodeTesApproveBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp7 ==
    \A message \in CheckedRbcHeaderComp7 :
        LET read == DecodeRbcHeaderComp7(EncodeRbcHeaderComp7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Side Alloc Grp Bc Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripSideAllocGrpBcComp ==
    \A message \in CheckedSideAllocGrpBcComp :
        LET read == DecodeSideAllocGrpBcComp(EncodeSideAllocGrpBcComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Event Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentEventGrpComp2 ==
    \A message \in CheckedInstrumentEventGrpComp2 :
        LET read == DecodeInstrumentEventGrpComp2(EncodeInstrumentEventGrpComp2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Attribute Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentAttributeGrpComp2 ==
    \A message \in CheckedInstrumentAttributeGrpComp2 :
        LET read == DecodeInstrumentAttributeGrpComp2(EncodeInstrumentAttributeGrpComp2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Underlying Stip Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripUnderlyingStipGrpComp2 ==
    \A message \in CheckedUnderlyingStipGrpComp2 :
        LET read == DecodeUnderlyingStipGrpComp2(EncodeUnderlyingStipGrpComp2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Tes Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripTesBroadcast ==
    \A message \in CheckedTesBroadcast :
        LET read == DecodeTesBroadcast(EncodeTesBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp8 ==
    \A message \in CheckedRbcHeaderComp8 :
        LET read == DecodeRbcHeaderComp8(EncodeRbcHeaderComp8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Tes Delete Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripTesDeleteBroadcast ==
    \A message \in CheckedTesDeleteBroadcast :
        LET read == DecodeTesDeleteBroadcast(EncodeTesDeleteBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp9 ==
    \A message \in CheckedRbcHeaderComp9 :
        LET read == DecodeRbcHeaderComp9(EncodeRbcHeaderComp9(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Tes Execution Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripTesExecutionBroadcast ==
    \A message \in CheckedTesExecutionBroadcast :
        LET read == DecodeTesExecutionBroadcast(EncodeTesExecutionBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderComp10 ==
    \A message \in CheckedResponseHeaderComp10 :
        LET read == DecodeResponseHeaderComp10(EncodeResponseHeaderComp10(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Tes Response decodes back to what was encoded, and leaves nothing over *)
RoundTripTesResponse ==
    \A message \in CheckedTesResponse :
        LET read == DecodeTesResponse(EncodeTesResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp10 ==
    \A message \in CheckedRbcHeaderComp10 :
        LET read == DecodeRbcHeaderComp10(EncodeRbcHeaderComp10(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Tes Trade Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripTesTradeBroadcast ==
    \A message \in CheckedTesTradeBroadcast :
        LET read == DecodeTesTradeBroadcast(EncodeTesTradeBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp11 ==
    \A message \in CheckedRbcHeaderComp11 :
        LET read == DecodeRbcHeaderComp11(EncodeRbcHeaderComp11(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Tes Trading Session Status Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripTesTradingSessionStatusBroadcast ==
    \A message \in CheckedTesTradingSessionStatusBroadcast :
        LET read == DecodeTesTradingSessionStatusBroadcast(EncodeTesTradingSessionStatusBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp12 ==
    \A message \in CheckedRbcHeaderComp12 :
        LET read == DecodeRbcHeaderComp12(EncodeRbcHeaderComp12(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Side Alloc Ext Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripSideAllocExtGrpComp ==
    \A message \in CheckedSideAllocExtGrpComp :
        LET read == DecodeSideAllocExtGrpComp(EncodeSideAllocExtGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Event Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentEventGrpComp3 ==
    \A message \in CheckedInstrumentEventGrpComp3 :
        LET read == DecodeInstrumentEventGrpComp3(EncodeInstrumentEventGrpComp3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Attribute Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentAttributeGrpComp3 ==
    \A message \in CheckedInstrumentAttributeGrpComp3 :
        LET read == DecodeInstrumentAttributeGrpComp3(EncodeInstrumentAttributeGrpComp3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Underlying Stip Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripUnderlyingStipGrpComp3 ==
    \A message \in CheckedUnderlyingStipGrpComp3 :
        LET read == DecodeUnderlyingStipGrpComp3(EncodeUnderlyingStipGrpComp3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Tes Upload Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripTesUploadBroadcast ==
    \A message \in CheckedTesUploadBroadcast :
        LET read == DecodeTesUploadBroadcast(EncodeTesUploadBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp13 ==
    \A message \in CheckedRbcHeaderComp13 :
        LET read == DecodeRbcHeaderComp13(EncodeRbcHeaderComp13(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Tm Trading Session Status Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripTmTradingSessionStatusBroadcast ==
    \A message \in CheckedTmTradingSessionStatusBroadcast :
        LET read == DecodeTmTradingSessionStatusBroadcast(EncodeTmTradingSessionStatusBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Notif Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNotifHeaderComp5 ==
    \A message \in CheckedNotifHeaderComp5 :
        LET read == DecodeNotifHeaderComp5(EncodeNotifHeaderComp5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Throttle Update Notification decodes back to what was encoded, and leaves nothing over *)
RoundTripThrottleUpdateNotification ==
    \A message \in CheckedThrottleUpdateNotification :
        LET read == DecodeThrottleUpdateNotification(EncodeThrottleUpdateNotification(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp14 ==
    \A message \in CheckedRbcHeaderComp14 :
        LET read == DecodeRbcHeaderComp14(EncodeRbcHeaderComp14(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBroadcast ==
    \A message \in CheckedTradeBroadcast :
        LET read == DecodeTradeBroadcast(EncodeTradeBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Me Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderMeComp9 ==
    \A message \in CheckedRbcHeaderMeComp9 :
        LET read == DecodeRbcHeaderMeComp9(EncodeRbcHeaderMeComp9(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Session Status Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingSessionStatusBroadcast ==
    \A message \in CheckedTradingSessionStatusBroadcast :
        LET read == DecodeTradingSessionStatusBroadcast(EncodeTradingSessionStatusBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderComp11 ==
    \A message \in CheckedResponseHeaderComp11 :
        LET read == DecodeResponseHeaderComp11(EncodeResponseHeaderComp11(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Unsubscribe Response decodes back to what was encoded, and leaves nothing over *)
RoundTripUnsubscribeResponse ==
    \A message \in CheckedUnsubscribeResponse :
        LET read == DecodeUnsubscribeResponse(EncodeUnsubscribeResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderComp12 ==
    \A message \in CheckedResponseHeaderComp12 :
        LET read == DecodeResponseHeaderComp12(EncodeResponseHeaderComp12(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Login Response decodes back to what was encoded, and leaves nothing over *)
RoundTripUserLoginResponse ==
    \A message \in CheckedUserLoginResponse :
        LET read == DecodeUserLoginResponse(EncodeUserLoginResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderComp13 ==
    \A message \in CheckedResponseHeaderComp13 :
        LET read == DecodeResponseHeaderComp13(EncodeResponseHeaderComp13(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Logout Response decodes back to what was encoded, and leaves nothing over *)
RoundTripUserLogoutResponse ==
    \A message \in CheckedUserLogoutResponse :
        LET read == DecodeUserLogoutResponse(EncodeUserLogoutResponse(message))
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

(* Body Len is written from the bytes it frames *)
FramesServerMessage ==
    \A message \in CheckedServerMessage :
        LET bytes == EncodeServerMessage(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 4)) = Len(bytes) - 0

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

(* Nr Response Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNrResponseHeaderMeComp ==
    << [ value |-> [ requestTime     |-> Placed(1, 8),
                     requestOut      |-> Placed(9, 8),
                     trdRegTsTimeIn  |-> Placed(17, 8),
                     trdRegTsTimeOut |-> Placed(25, 8),
                     responseIn      |-> Placed(33, 8),
                     sendingTime     |-> Placed(41, 8),
                     msgSeqNum       |-> Placed(49, 4),
                     lastFragment    |-> Placed(53, 1),
                     pad3            |-> Placed(54, 3) ],
         sent  |-> Placed(1, 56) ] >>

(* Nr Response Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutNrResponseHeaderMeComp ==
    \A at \in DOMAIN LaidNrResponseHeaderMeComp :
        LET laid == LaidNrResponseHeaderMeComp[at]
            read == DecodeNrResponseHeaderMeComp(laid.sent)
        IN  /\ EncodeNrResponseHeaderMeComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrmt Leg Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrmtLegGrpComp ==
    << [ value |-> [ legSecurityId   |-> Placed(1, 8),
                     legPrice        |-> Placed(9, 8),
                     legSymbol       |-> Placed(17, 4),
                     legRatioQty     |-> Placed(21, 4),
                     legSide         |-> Placed(25, 1),
                     legSecurityType |-> Placed(26, 1),
                     pad6            |-> Placed(27, 6) ],
         sent  |-> Placed(1, 32) ] >>

(* Instrmt Leg Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutInstrmtLegGrpComp ==
    \A at \in DOMAIN LaidInstrmtLegGrpComp :
        LET laid == LaidInstrmtLegGrpComp[at]
            read == DecodeInstrmtLegGrpComp(laid.sent)
        IN  /\ EncodeInstrmtLegGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Complex Instrument Response laid out: what each field holds, and the bytes the model sends it as *)
LaidAddComplexInstrumentResponse ==
    << [ value |-> [ pad2                   |-> Placed(1, 2),
                     nrResponseHeaderMeComp |-> LaidNrResponseHeaderMeComp[1].value,
                     lowLimitPrice          |-> Placed(59, 8),
                     highLimitPrice         |-> Placed(67, 8),
                     securityId             |-> Placed(75, 8),
                     lastUpdateTime         |-> Placed(83, 8),
                     securityResponseId     |-> Placed(91, 8),
                     marketSegmentId        |-> Placed(99, 4),
                     numberOfSecurities     |-> Placed(103, 4),
                     securitySubType        |-> Placed(107, 4),
                     multilegModel          |-> Placed(111, 1),
                     impliedMarketIndicator |-> Placed(112, 1),
                     productComplex         |-> Placed(113, 1),
                     instrmtLegGrpComp      |-> <<LaidInstrmtLegGrpComp[1].value, LaidInstrmtLegGrpComp[1].value>> ],
         sent  |-> Placed(1, 2) \o LaidNrResponseHeaderMeComp[1].sent \o Placed(59, 55) \o <<2>> \o LaidInstrmtLegGrpComp[1].sent \o LaidInstrmtLegGrpComp[1].sent ] >>

(* Add Complex Instrument Response writes every byte where the model places it, and reads it from there *)
LayoutAddComplexInstrumentResponse ==
    \A at \in DOMAIN LaidAddComplexInstrumentResponse :
        LET laid == LaidAddComplexInstrumentResponse[at]
            read == DecodeAddComplexInstrumentResponse(laid.sent)
        IN  /\ EncodeAddComplexInstrumentResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Nr Response Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNrResponseHeaderMeComp2 ==
    << [ value |-> [ requestTime     |-> Placed(1, 8),
                     requestOut      |-> Placed(9, 8),
                     trdRegTsTimeIn  |-> Placed(17, 8),
                     trdRegTsTimeOut |-> Placed(25, 8),
                     responseIn      |-> Placed(33, 8),
                     sendingTime     |-> Placed(41, 8),
                     msgSeqNum       |-> Placed(49, 4),
                     lastFragment    |-> Placed(53, 1),
                     pad3            |-> Placed(54, 3) ],
         sent  |-> Placed(1, 56) ] >>

(* Nr Response Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutNrResponseHeaderMeComp2 ==
    \A at \in DOMAIN LaidNrResponseHeaderMeComp2 :
        LET laid == LaidNrResponseHeaderMeComp2[at]
            read == DecodeNrResponseHeaderMeComp2(laid.sent)
        IN  /\ EncodeNrResponseHeaderMeComp2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Flexible Instrument Response laid out: what each field holds, and the bytes the model sends it as *)
LaidAddFlexibleInstrumentResponse ==
    << [ value |-> [ pad2                   |-> Placed(1, 2),
                     nrResponseHeaderMeComp |-> LaidNrResponseHeaderMeComp2[1].value,
                     securityResponseId     |-> Placed(59, 8),
                     securityId             |-> Placed(67, 8),
                     strikePrice            |-> Placed(75, 8),
                     marketSegmentId        |-> Placed(83, 4),
                     maturityDate           |-> Placed(87, 4),
                     productComplex         |-> Placed(91, 1),
                     settlMethod            |-> Placed(92, 1),
                     optAttribute           |-> Placed(93, 1),
                     putOrCall              |-> Placed(94, 1),
                     exerciseStyle          |-> Placed(95, 1),
                     symbol                 |-> Placed(96, 4),
                     pad7                   |-> Placed(100, 7) ],
         sent  |-> Placed(1, 2) \o LaidNrResponseHeaderMeComp2[1].sent \o Placed(59, 48) ] >>

(* Add Flexible Instrument Response writes every byte where the model places it, and reads it from there *)
LayoutAddFlexibleInstrumentResponse ==
    \A at \in DOMAIN LaidAddFlexibleInstrumentResponse :
        LET laid == LaidAddFlexibleInstrumentResponse[at]
            read == DecodeAddFlexibleInstrumentResponse(laid.sent)
        IN  /\ EncodeAddFlexibleInstrumentResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Notif Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNotifHeaderComp ==
    << [ value |-> [ sendingTime |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Notif Header Comp writes every byte where the model places it, and reads it from there *)
LayoutNotifHeaderComp ==
    \A at \in DOMAIN LaidNotifHeaderComp :
        LET laid == LaidNotifHeaderComp[at]
            read == DecodeNotifHeaderComp(laid.sent)
        IN  /\ EncodeNotifHeaderComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Broadcast Error Notification laid out: what each field holds, and the bytes the model sends it as *)
LaidBroadcastErrorNotification ==
    << [ value |-> [ pad2             |-> Placed(1, 2),
                     notifHeaderComp  |-> LaidNotifHeaderComp[1].value,
                     applIdStatus     |-> Placed(11, 4),
                     refApplSubId     |-> Placed(15, 4),
                     refApplId        |-> Placed(21, 1),
                     sessionStatus    |-> Placed(22, 1),
                     pad4             |-> Placed(23, 4),
                     varText          |-> Placed(27, 3),
                     alignmentPadding |-> Placed(30, 3) ],
         sent  |-> Placed(1, 2) \o LaidNotifHeaderComp[1].sent \o Placed(11, 8) \o <<3, 0>> \o Placed(21, 12) ] >>

(* Broadcast Error Notification writes every byte where the model places it, and reads it from there *)
LayoutBroadcastErrorNotification ==
    \A at \in DOMAIN LaidBroadcastErrorNotification :
        LET laid == LaidBroadcastErrorNotification[at]
            read == DecodeBroadcastErrorNotification(laid.sent)
        IN  /\ EncodeBroadcastErrorNotification(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Nr Response Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNrResponseHeaderMeComp3 ==
    << [ value |-> [ requestTime     |-> Placed(1, 8),
                     requestOut      |-> Placed(9, 8),
                     trdRegTsTimeIn  |-> Placed(17, 8),
                     trdRegTsTimeOut |-> Placed(25, 8),
                     responseIn      |-> Placed(33, 8),
                     sendingTime     |-> Placed(41, 8),
                     msgSeqNum       |-> Placed(49, 4),
                     lastFragment    |-> Placed(53, 1),
                     pad3            |-> Placed(54, 3) ],
         sent  |-> Placed(1, 56) ] >>

(* Nr Response Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutNrResponseHeaderMeComp3 ==
    \A at \in DOMAIN LaidNrResponseHeaderMeComp3 :
        LET laid == LaidNrResponseHeaderMeComp3[at]
            read == DecodeNrResponseHeaderMeComp3(laid.sent)
        IN  /\ EncodeNrResponseHeaderMeComp3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cross Request Response laid out: what each field holds, and the bytes the model sends it as *)
LaidCrossRequestResponse ==
    << [ value |-> [ pad2                   |-> Placed(1, 2),
                     nrResponseHeaderMeComp |-> LaidNrResponseHeaderMeComp3[1].value,
                     execId                 |-> Placed(59, 8) ],
         sent  |-> Placed(1, 2) \o LaidNrResponseHeaderMeComp3[1].sent \o Placed(59, 8) ] >>

(* Cross Request Response writes every byte where the model places it, and reads it from there *)
LayoutCrossRequestResponse ==
    \A at \in DOMAIN LaidCrossRequestResponse :
        LET laid == LaidCrossRequestResponse[at]
            read == DecodeCrossRequestResponse(laid.sent)
        IN  /\ EncodeCrossRequestResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderMeComp ==
    << [ value |-> [ trdRegTsTimeOut |-> Placed(1, 8),
                     notificationIn  |-> Placed(9, 8),
                     sendingTime     |-> Placed(17, 8),
                     applSubId       |-> Placed(25, 4),
                     partitionId     |-> Placed(29, 2),
                     applMsgId       |-> Placed(31, 16),
                     applId          |-> Placed(47, 1),
                     applResendFlag  |-> Placed(48, 1),
                     lastFragment    |-> Placed(49, 1),
                     pad7            |-> Placed(50, 7) ],
         sent  |-> Placed(1, 56) ] >>

(* Rbc Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderMeComp ==
    \A at \in DOMAIN LaidRbcHeaderMeComp :
        LET laid == LaidRbcHeaderMeComp[at]
            read == DecodeRbcHeaderMeComp(laid.sent)
        IN  /\ EncodeRbcHeaderMeComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Not Affected Orders Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNotAffectedOrdersGrpComp ==
    << [ value |-> [ notAffectedOrderId |-> Placed(1, 8),
                     notAffOrigClOrdId  |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Not Affected Orders Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutNotAffectedOrdersGrpComp ==
    \A at \in DOMAIN LaidNotAffectedOrdersGrpComp :
        LET laid == LaidNotAffectedOrdersGrpComp[at]
            read == DecodeNotAffectedOrdersGrpComp(laid.sent)
        IN  /\ EncodeNotAffectedOrdersGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete All Order Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteAllOrderBroadcast ==
    << [ value |-> [ pad2                         |-> Placed(1, 2),
                     rbcHeaderMeComp              |-> LaidRbcHeaderMeComp[1].value,
                     massActionReportId           |-> Placed(59, 8),
                     securityId                   |-> Placed(67, 8),
                     price                        |-> Placed(75, 8),
                     marketSegmentId              |-> Placed(83, 4),
                     targetPartyIdSessionId       |-> Placed(87, 4),
                     targetPartyIdExecutingTrader |-> Placed(91, 4),
                     partyIdEnteringTrader        |-> Placed(95, 4),
                     partyIdEnteringFirm          |-> Placed(101, 1),
                     massActionReason             |-> Placed(102, 1),
                     execInst                     |-> Placed(103, 1),
                     side                         |-> Placed(104, 1),
                     pad2v2                       |-> Placed(105, 2),
                     notAffectedOrdersGrpComp     |-> <<LaidNotAffectedOrdersGrpComp[1].value, LaidNotAffectedOrdersGrpComp[1].value>> ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderMeComp[1].sent \o Placed(59, 40) \o <<2, 0>> \o Placed(101, 6) \o LaidNotAffectedOrdersGrpComp[1].sent \o LaidNotAffectedOrdersGrpComp[1].sent ] >>

(* Delete All Order Broadcast writes every byte where the model places it, and reads it from there *)
LayoutDeleteAllOrderBroadcast ==
    \A at \in DOMAIN LaidDeleteAllOrderBroadcast :
        LET laid == LaidDeleteAllOrderBroadcast[at]
            read == DecodeDeleteAllOrderBroadcast(laid.sent)
        IN  /\ EncodeDeleteAllOrderBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Nr Response Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNrResponseHeaderMeComp4 ==
    << [ value |-> [ requestTime     |-> Placed(1, 8),
                     requestOut      |-> Placed(9, 8),
                     trdRegTsTimeIn  |-> Placed(17, 8),
                     trdRegTsTimeOut |-> Placed(25, 8),
                     responseIn      |-> Placed(33, 8),
                     sendingTime     |-> Placed(41, 8),
                     msgSeqNum       |-> Placed(49, 4),
                     lastFragment    |-> Placed(53, 1),
                     pad3            |-> Placed(54, 3) ],
         sent  |-> Placed(1, 56) ] >>

(* Nr Response Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutNrResponseHeaderMeComp4 ==
    \A at \in DOMAIN LaidNrResponseHeaderMeComp4 :
        LET laid == LaidNrResponseHeaderMeComp4[at]
            read == DecodeNrResponseHeaderMeComp4(laid.sent)
        IN  /\ EncodeNrResponseHeaderMeComp4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete All Order Nr Response laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteAllOrderNrResponse ==
    << [ value |-> [ pad2                   |-> Placed(1, 2),
                     nrResponseHeaderMeComp |-> LaidNrResponseHeaderMeComp4[1].value,
                     massActionReportId     |-> Placed(59, 8) ],
         sent  |-> Placed(1, 2) \o LaidNrResponseHeaderMeComp4[1].sent \o Placed(59, 8) ] >>

(* Delete All Order Nr Response writes every byte where the model places it, and reads it from there *)
LayoutDeleteAllOrderNrResponse ==
    \A at \in DOMAIN LaidDeleteAllOrderNrResponse :
        LET laid == LaidDeleteAllOrderNrResponse[at]
            read == DecodeDeleteAllOrderNrResponse(laid.sent)
        IN  /\ EncodeDeleteAllOrderNrResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderMeComp2 ==
    << [ value |-> [ trdRegTsTimeOut |-> Placed(1, 8),
                     notificationIn  |-> Placed(9, 8),
                     sendingTime     |-> Placed(17, 8),
                     applSubId       |-> Placed(25, 4),
                     partitionId     |-> Placed(29, 2),
                     applMsgId       |-> Placed(31, 16),
                     applId          |-> Placed(47, 1),
                     applResendFlag  |-> Placed(48, 1),
                     lastFragment    |-> Placed(49, 1),
                     pad7            |-> Placed(50, 7) ],
         sent  |-> Placed(1, 56) ] >>

(* Rbc Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderMeComp2 ==
    \A at \in DOMAIN LaidRbcHeaderMeComp2 :
        LET laid == LaidRbcHeaderMeComp2[at]
            read == DecodeRbcHeaderMeComp2(laid.sent)
        IN  /\ EncodeRbcHeaderMeComp2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete All Order Quote Event Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteAllOrderQuoteEventBroadcast ==
    << [ value |-> [ pad2               |-> Placed(1, 2),
                     rbcHeaderMeComp    |-> LaidRbcHeaderMeComp2[1].value,
                     massActionReportId |-> Placed(59, 8),
                     securityId         |-> Placed(67, 8),
                     marketSegmentId    |-> Placed(75, 4),
                     massActionReason   |-> Placed(79, 1),
                     execInst           |-> Placed(80, 1),
                     pad2v2             |-> Placed(81, 2) ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderMeComp2[1].sent \o Placed(59, 24) ] >>

(* Delete All Order Quote Event Broadcast writes every byte where the model places it, and reads it from there *)
LayoutDeleteAllOrderQuoteEventBroadcast ==
    \A at \in DOMAIN LaidDeleteAllOrderQuoteEventBroadcast :
        LET laid == LaidDeleteAllOrderQuoteEventBroadcast[at]
            read == DecodeDeleteAllOrderQuoteEventBroadcast(laid.sent)
        IN  /\ EncodeDeleteAllOrderQuoteEventBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderMeComp ==
    << [ value |-> [ requestTime     |-> Placed(1, 8),
                     requestOut      |-> Placed(9, 8),
                     trdRegTsTimeIn  |-> Placed(17, 8),
                     trdRegTsTimeOut |-> Placed(25, 8),
                     responseIn      |-> Placed(33, 8),
                     sendingTime     |-> Placed(41, 8),
                     msgSeqNum       |-> Placed(49, 4),
                     partitionId     |-> Placed(53, 2),
                     applId          |-> Placed(55, 1),
                     applMsgId       |-> Placed(56, 16),
                     lastFragment    |-> Placed(72, 1) ],
         sent  |-> Placed(1, 72) ] >>

(* Response Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderMeComp ==
    \A at \in DOMAIN LaidResponseHeaderMeComp :
        LET laid == LaidResponseHeaderMeComp[at]
            read == DecodeResponseHeaderMeComp(laid.sent)
        IN  /\ EncodeResponseHeaderMeComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Not Affected Orders Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNotAffectedOrdersGrpComp2 ==
    << [ value |-> [ notAffectedOrderId |-> Placed(1, 8),
                     notAffOrigClOrdId  |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Not Affected Orders Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutNotAffectedOrdersGrpComp2 ==
    \A at \in DOMAIN LaidNotAffectedOrdersGrpComp2 :
        LET laid == LaidNotAffectedOrdersGrpComp2[at]
            read == DecodeNotAffectedOrdersGrpComp2(laid.sent)
        IN  /\ EncodeNotAffectedOrdersGrpComp2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete All Order Response laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteAllOrderResponse ==
    << [ value |-> [ pad2                     |-> Placed(1, 2),
                     responseHeaderMeComp     |-> LaidResponseHeaderMeComp[1].value,
                     massActionReportId       |-> Placed(75, 8),
                     pad6                     |-> Placed(85, 6),
                     notAffectedOrdersGrpComp |-> <<LaidNotAffectedOrdersGrpComp2[1].value, LaidNotAffectedOrdersGrpComp2[1].value>> ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderMeComp[1].sent \o Placed(75, 8) \o <<2, 0>> \o Placed(85, 6) \o LaidNotAffectedOrdersGrpComp2[1].sent \o LaidNotAffectedOrdersGrpComp2[1].sent ] >>

(* Delete All Order Response writes every byte where the model places it, and reads it from there *)
LayoutDeleteAllOrderResponse ==
    \A at \in DOMAIN LaidDeleteAllOrderResponse :
        LET laid == LaidDeleteAllOrderResponse[at]
            read == DecodeDeleteAllOrderResponse(laid.sent)
        IN  /\ EncodeDeleteAllOrderResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderMeComp3 ==
    << [ value |-> [ trdRegTsTimeOut |-> Placed(1, 8),
                     notificationIn  |-> Placed(9, 8),
                     sendingTime     |-> Placed(17, 8),
                     applSubId       |-> Placed(25, 4),
                     partitionId     |-> Placed(29, 2),
                     applMsgId       |-> Placed(31, 16),
                     applId          |-> Placed(47, 1),
                     applResendFlag  |-> Placed(48, 1),
                     lastFragment    |-> Placed(49, 1),
                     pad7            |-> Placed(50, 7) ],
         sent  |-> Placed(1, 56) ] >>

(* Rbc Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderMeComp3 ==
    \A at \in DOMAIN LaidRbcHeaderMeComp3 :
        LET laid == LaidRbcHeaderMeComp3[at]
            read == DecodeRbcHeaderMeComp3(laid.sent)
        IN  /\ EncodeRbcHeaderMeComp3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Not Affected Securities Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNotAffectedSecuritiesGrpComp ==
    << [ value |-> [ notAffectedSecurityId |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Not Affected Securities Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutNotAffectedSecuritiesGrpComp ==
    \A at \in DOMAIN LaidNotAffectedSecuritiesGrpComp :
        LET laid == LaidNotAffectedSecuritiesGrpComp[at]
            read == DecodeNotAffectedSecuritiesGrpComp(laid.sent)
        IN  /\ EncodeNotAffectedSecuritiesGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete All Quote Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteAllQuoteBroadcast ==
    << [ value |-> [ pad2                         |-> Placed(1, 2),
                     rbcHeaderMeComp              |-> LaidRbcHeaderMeComp3[1].value,
                     massActionReportId           |-> Placed(59, 8),
                     securityId                   |-> Placed(67, 8),
                     marketSegmentId              |-> Placed(75, 4),
                     targetPartyIdSessionId       |-> Placed(79, 4),
                     partyIdEnteringTrader        |-> Placed(83, 4),
                     targetPartyIdExecutingTrader |-> Placed(87, 4),
                     massActionReason             |-> Placed(93, 1),
                     partyIdEnteringFirm          |-> Placed(94, 1),
                     targetPartyIdDeskId          |-> Placed(95, 3),
                     pad1                         |-> Placed(98, 1),
                     notAffectedSecuritiesGrpComp |-> <<LaidNotAffectedSecuritiesGrpComp[1].value, LaidNotAffectedSecuritiesGrpComp[1].value>> ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderMeComp3[1].sent \o Placed(59, 32) \o <<2, 0>> \o Placed(93, 6) \o LaidNotAffectedSecuritiesGrpComp[1].sent \o LaidNotAffectedSecuritiesGrpComp[1].sent ] >>

(* Delete All Quote Broadcast writes every byte where the model places it, and reads it from there *)
LayoutDeleteAllQuoteBroadcast ==
    \A at \in DOMAIN LaidDeleteAllQuoteBroadcast :
        LET laid == LaidDeleteAllQuoteBroadcast[at]
            read == DecodeDeleteAllQuoteBroadcast(laid.sent)
        IN  /\ EncodeDeleteAllQuoteBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Nr Response Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNrResponseHeaderMeComp5 ==
    << [ value |-> [ requestTime     |-> Placed(1, 8),
                     requestOut      |-> Placed(9, 8),
                     trdRegTsTimeIn  |-> Placed(17, 8),
                     trdRegTsTimeOut |-> Placed(25, 8),
                     responseIn      |-> Placed(33, 8),
                     sendingTime     |-> Placed(41, 8),
                     msgSeqNum       |-> Placed(49, 4),
                     lastFragment    |-> Placed(53, 1),
                     pad3            |-> Placed(54, 3) ],
         sent  |-> Placed(1, 56) ] >>

(* Nr Response Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutNrResponseHeaderMeComp5 ==
    \A at \in DOMAIN LaidNrResponseHeaderMeComp5 :
        LET laid == LaidNrResponseHeaderMeComp5[at]
            read == DecodeNrResponseHeaderMeComp5(laid.sent)
        IN  /\ EncodeNrResponseHeaderMeComp5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Not Affected Securities Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNotAffectedSecuritiesGrpComp2 ==
    << [ value |-> [ notAffectedSecurityId |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Not Affected Securities Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutNotAffectedSecuritiesGrpComp2 ==
    \A at \in DOMAIN LaidNotAffectedSecuritiesGrpComp2 :
        LET laid == LaidNotAffectedSecuritiesGrpComp2[at]
            read == DecodeNotAffectedSecuritiesGrpComp2(laid.sent)
        IN  /\ EncodeNotAffectedSecuritiesGrpComp2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete All Quote Response laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteAllQuoteResponse ==
    << [ value |-> [ pad2                         |-> Placed(1, 2),
                     nrResponseHeaderMeComp       |-> LaidNrResponseHeaderMeComp5[1].value,
                     massActionReportId           |-> Placed(59, 8),
                     pad6                         |-> Placed(69, 6),
                     notAffectedSecuritiesGrpComp |-> <<LaidNotAffectedSecuritiesGrpComp2[1].value, LaidNotAffectedSecuritiesGrpComp2[1].value>> ],
         sent  |-> Placed(1, 2) \o LaidNrResponseHeaderMeComp5[1].sent \o Placed(59, 8) \o <<2, 0>> \o Placed(69, 6) \o LaidNotAffectedSecuritiesGrpComp2[1].sent \o LaidNotAffectedSecuritiesGrpComp2[1].sent ] >>

(* Delete All Quote Response writes every byte where the model places it, and reads it from there *)
LayoutDeleteAllQuoteResponse ==
    \A at \in DOMAIN LaidDeleteAllQuoteResponse :
        LET laid == LaidDeleteAllQuoteResponse[at]
            read == DecodeDeleteAllQuoteResponse(laid.sent)
        IN  /\ EncodeDeleteAllQuoteResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderMeComp4 ==
    << [ value |-> [ trdRegTsTimeOut |-> Placed(1, 8),
                     notificationIn  |-> Placed(9, 8),
                     sendingTime     |-> Placed(17, 8),
                     applSubId       |-> Placed(25, 4),
                     partitionId     |-> Placed(29, 2),
                     applMsgId       |-> Placed(31, 16),
                     applId          |-> Placed(47, 1),
                     applResendFlag  |-> Placed(48, 1),
                     lastFragment    |-> Placed(49, 1),
                     pad7            |-> Placed(50, 7) ],
         sent  |-> Placed(1, 56) ] >>

(* Rbc Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderMeComp4 ==
    \A at \in DOMAIN LaidRbcHeaderMeComp4 :
        LET laid == LaidRbcHeaderMeComp4[at]
            read == DecodeRbcHeaderMeComp4(laid.sent)
        IN  /\ EncodeRbcHeaderMeComp4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete Order Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteOrderBroadcast ==
    << [ value |-> [ pad2                  |-> Placed(1, 2),
                     rbcHeaderMeComp       |-> LaidRbcHeaderMeComp4[1].value,
                     orderId               |-> Placed(59, 8),
                     clOrdId               |-> Placed(67, 8),
                     origClOrdId           |-> Placed(75, 8),
                     securityId            |-> Placed(83, 8),
                     execId                |-> Placed(91, 8),
                     cumQty                |-> Placed(99, 4),
                     cxlQty                |-> Placed(103, 4),
                     marketSegmentId       |-> Placed(107, 4),
                     partyIdEnteringTrader |-> Placed(111, 4),
                     execRestatementReason |-> Placed(115, 2),
                     partyIdEnteringFirm   |-> Placed(117, 1),
                     ordStatus             |-> Placed(118, 1),
                     execType              |-> Placed(119, 1),
                     productComplex        |-> Placed(120, 1),
                     side                  |-> Placed(121, 1),
                     pad1                  |-> Placed(122, 1) ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderMeComp4[1].sent \o Placed(59, 64) ] >>

(* Delete Order Broadcast writes every byte where the model places it, and reads it from there *)
LayoutDeleteOrderBroadcast ==
    \A at \in DOMAIN LaidDeleteOrderBroadcast :
        LET laid == LaidDeleteOrderBroadcast[at]
            read == DecodeDeleteOrderBroadcast(laid.sent)
        IN  /\ EncodeDeleteOrderBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Nr Response Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNrResponseHeaderMeComp6 ==
    << [ value |-> [ requestTime     |-> Placed(1, 8),
                     requestOut      |-> Placed(9, 8),
                     trdRegTsTimeIn  |-> Placed(17, 8),
                     trdRegTsTimeOut |-> Placed(25, 8),
                     responseIn      |-> Placed(33, 8),
                     sendingTime     |-> Placed(41, 8),
                     msgSeqNum       |-> Placed(49, 4),
                     lastFragment    |-> Placed(53, 1),
                     pad3            |-> Placed(54, 3) ],
         sent  |-> Placed(1, 56) ] >>

(* Nr Response Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutNrResponseHeaderMeComp6 ==
    \A at \in DOMAIN LaidNrResponseHeaderMeComp6 :
        LET laid == LaidNrResponseHeaderMeComp6[at]
            read == DecodeNrResponseHeaderMeComp6(laid.sent)
        IN  /\ EncodeNrResponseHeaderMeComp6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete Order Nr Response laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteOrderNrResponse ==
    << [ value |-> [ pad2                   |-> Placed(1, 2),
                     nrResponseHeaderMeComp |-> LaidNrResponseHeaderMeComp6[1].value,
                     orderId                |-> Placed(59, 8),
                     clOrdId                |-> Placed(67, 8),
                     origClOrdId            |-> Placed(75, 8),
                     securityId             |-> Placed(83, 8),
                     execId                 |-> Placed(91, 8),
                     cumQty                 |-> Placed(99, 4),
                     cxlQty                 |-> Placed(103, 4),
                     ordStatus              |-> Placed(107, 1),
                     execType               |-> Placed(108, 1),
                     execRestatementReason  |-> Placed(109, 2),
                     productComplex         |-> Placed(111, 1),
                     pad3                   |-> Placed(112, 3) ],
         sent  |-> Placed(1, 2) \o LaidNrResponseHeaderMeComp6[1].sent \o Placed(59, 56) ] >>

(* Delete Order Nr Response writes every byte where the model places it, and reads it from there *)
LayoutDeleteOrderNrResponse ==
    \A at \in DOMAIN LaidDeleteOrderNrResponse :
        LET laid == LaidDeleteOrderNrResponse[at]
            read == DecodeDeleteOrderNrResponse(laid.sent)
        IN  /\ EncodeDeleteOrderNrResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderMeComp2 ==
    << [ value |-> [ requestTime     |-> Placed(1, 8),
                     requestOut      |-> Placed(9, 8),
                     trdRegTsTimeIn  |-> Placed(17, 8),
                     trdRegTsTimeOut |-> Placed(25, 8),
                     responseIn      |-> Placed(33, 8),
                     sendingTime     |-> Placed(41, 8),
                     msgSeqNum       |-> Placed(49, 4),
                     partitionId     |-> Placed(53, 2),
                     applId          |-> Placed(55, 1),
                     applMsgId       |-> Placed(56, 16),
                     lastFragment    |-> Placed(72, 1) ],
         sent  |-> Placed(1, 72) ] >>

(* Response Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderMeComp2 ==
    \A at \in DOMAIN LaidResponseHeaderMeComp2 :
        LET laid == LaidResponseHeaderMeComp2[at]
            read == DecodeResponseHeaderMeComp2(laid.sent)
        IN  /\ EncodeResponseHeaderMeComp2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete Order Response laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteOrderResponse ==
    << [ value |-> [ pad2                  |-> Placed(1, 2),
                     responseHeaderMeComp  |-> LaidResponseHeaderMeComp2[1].value,
                     orderId               |-> Placed(75, 8),
                     clOrdId               |-> Placed(83, 8),
                     origClOrdId           |-> Placed(91, 8),
                     securityId            |-> Placed(99, 8),
                     execId                |-> Placed(107, 8),
                     cumQty                |-> Placed(115, 4),
                     cxlQty                |-> Placed(119, 4),
                     ordStatus             |-> Placed(123, 1),
                     execType              |-> Placed(124, 1),
                     execRestatementReason |-> Placed(125, 2),
                     productComplex        |-> Placed(127, 1),
                     pad3                  |-> Placed(128, 3) ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderMeComp2[1].sent \o Placed(75, 56) ] >>

(* Delete Order Response writes every byte where the model places it, and reads it from there *)
LayoutDeleteOrderResponse ==
    \A at \in DOMAIN LaidDeleteOrderResponse :
        LET laid == LaidDeleteOrderResponse[at]
            read == DecodeDeleteOrderResponse(laid.sent)
        IN  /\ EncodeDeleteOrderResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Notif Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNotifHeaderComp2 ==
    << [ value |-> [ sendingTime |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Notif Header Comp writes every byte where the model places it, and reads it from there *)
LayoutNotifHeaderComp2 ==
    \A at \in DOMAIN LaidNotifHeaderComp2 :
        LET laid == LaidNotifHeaderComp2[at]
            read == DecodeNotifHeaderComp2(laid.sent)
        IN  /\ EncodeNotifHeaderComp2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Forced Logout Notification laid out: what each field holds, and the bytes the model sends it as *)
LaidForcedLogoutNotification ==
    << [ value |-> [ pad2             |-> Placed(1, 2),
                     notifHeaderComp  |-> LaidNotifHeaderComp2[1].value,
                     pad6             |-> Placed(13, 6),
                     varText          |-> Placed(19, 3),
                     alignmentPadding |-> Placed(22, 3) ],
         sent  |-> Placed(1, 2) \o LaidNotifHeaderComp2[1].sent \o <<3, 0>> \o Placed(13, 12) ] >>

(* Forced Logout Notification writes every byte where the model places it, and reads it from there *)
LayoutForcedLogoutNotification ==
    \A at \in DOMAIN LaidForcedLogoutNotification :
        LET laid == LaidForcedLogoutNotification[at]
            read == DecodeForcedLogoutNotification(laid.sent)
        IN  /\ EncodeForcedLogoutNotification(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Notif Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNotifHeaderComp3 ==
    << [ value |-> [ sendingTime |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Notif Header Comp writes every byte where the model places it, and reads it from there *)
LayoutNotifHeaderComp3 ==
    \A at \in DOMAIN LaidNotifHeaderComp3 :
        LET laid == LaidNotifHeaderComp3[at]
            read == DecodeNotifHeaderComp3(laid.sent)
        IN  /\ EncodeNotifHeaderComp3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Forced User Logout Notification laid out: what each field holds, and the bytes the model sends it as *)
LaidForcedUserLogoutNotification ==
    << [ value |-> [ pad2             |-> Placed(1, 2),
                     notifHeaderComp  |-> LaidNotifHeaderComp3[1].value,
                     userStatus       |-> Placed(11, 1),
                     pad3             |-> Placed(12, 3),
                     username         |-> Placed(15, 4),
                     pad6             |-> Placed(21, 6),
                     varText          |-> Placed(27, 3),
                     alignmentPadding |-> Placed(30, 3) ],
         sent  |-> Placed(1, 2) \o LaidNotifHeaderComp3[1].sent \o Placed(11, 8) \o <<3, 0>> \o Placed(21, 12) ] >>

(* Forced User Logout Notification writes every byte where the model places it, and reads it from there *)
LayoutForcedUserLogoutNotification ==
    \A at \in DOMAIN LaidForcedUserLogoutNotification :
        LET laid == LaidForcedUserLogoutNotification[at]
            read == DecodeForcedUserLogoutNotification(laid.sent)
        IN  /\ EncodeForcedUserLogoutNotification(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderComp ==
    << [ value |-> [ requestTime |-> Placed(1, 8),
                     sendingTime |-> Placed(9, 8),
                     msgSeqNum   |-> Placed(17, 4),
                     pad4        |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Response Header Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderComp ==
    \A at \in DOMAIN LaidResponseHeaderComp :
        LET laid == LaidResponseHeaderComp[at]
            read == DecodeResponseHeaderComp(laid.sent)
        IN  /\ EncodeResponseHeaderComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Gateway Response laid out: what each field holds, and the bytes the model sends it as *)
LaidGatewayResponse ==
    << [ value |-> [ pad2                  |-> Placed(1, 2),
                     responseHeaderComp    |-> LaidResponseHeaderComp[1].value,
                     gatewayId             |-> Placed(27, 4),
                     gatewaySubId          |-> Placed(31, 4),
                     secondaryGatewayId    |-> Placed(35, 4),
                     secondaryGatewaySubId |-> Placed(39, 4),
                     sessionMode           |-> Placed(43, 1),
                     tradSesMode           |-> Placed(44, 1),
                     pad6                  |-> Placed(45, 6) ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderComp[1].sent \o Placed(27, 24) ] >>

(* Gateway Response writes every byte where the model places it, and reads it from there *)
LayoutGatewayResponse ==
    \A at \in DOMAIN LaidGatewayResponse :
        LET laid == LaidGatewayResponse[at]
            read == DecodeGatewayResponse(laid.sent)
        IN  /\ EncodeGatewayResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Notif Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNotifHeaderComp4 ==
    << [ value |-> [ sendingTime |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Notif Header Comp writes every byte where the model places it, and reads it from there *)
LayoutNotifHeaderComp4 ==
    \A at \in DOMAIN LaidNotifHeaderComp4 :
        LET laid == LaidNotifHeaderComp4[at]
            read == DecodeNotifHeaderComp4(laid.sent)
        IN  /\ EncodeNotifHeaderComp4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Heartbeat Notification laid out: what each field holds, and the bytes the model sends it as *)
LaidHeartbeatNotification ==
    << [ value |-> [ pad2            |-> Placed(1, 2),
                     notifHeaderComp |-> LaidNotifHeaderComp4[1].value ],
         sent  |-> Placed(1, 2) \o LaidNotifHeaderComp4[1].sent ] >>

(* Heartbeat Notification writes every byte where the model places it, and reads it from there *)
LayoutHeartbeatNotification ==
    \A at \in DOMAIN LaidHeartbeatNotification :
        LET laid == LaidHeartbeatNotification[at]
            read == DecodeHeartbeatNotification(laid.sent)
        IN  /\ EncodeHeartbeatNotification(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderComp2 ==
    << [ value |-> [ requestTime |-> Placed(1, 8),
                     sendingTime |-> Placed(9, 8),
                     msgSeqNum   |-> Placed(17, 4),
                     pad4        |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Response Header Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderComp2 ==
    \A at \in DOMAIN LaidResponseHeaderComp2 :
        LET laid == LaidResponseHeaderComp2[at]
            read == DecodeResponseHeaderComp2(laid.sent)
        IN  /\ EncodeResponseHeaderComp2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Enrichment Rules Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidEnrichmentRulesGrpComp ==
    << [ value |-> [ enrichmentRuleId            |-> Placed(1, 2),
                     partyIdOriginationMarket    |-> Placed(3, 1),
                     account                     |-> Placed(4, 2),
                     positionEffect              |-> Placed(6, 1),
                     partyIdTakeUpTradingFirm    |-> Placed(7, 5),
                     partyIdOrderOriginationFirm |-> Placed(12, 7),
                     partyIdBeneficiary          |-> Placed(19, 9),
                     freeText1                   |-> Placed(28, 12),
                     freeText2                   |-> Placed(40, 12),
                     freeText3                   |-> Placed(52, 12),
                     pad1                        |-> Placed(64, 1) ],
         sent  |-> Placed(1, 64) ] >>

(* Enrichment Rules Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutEnrichmentRulesGrpComp ==
    \A at \in DOMAIN LaidEnrichmentRulesGrpComp :
        LET laid == LaidEnrichmentRulesGrpComp[at]
            read == DecodeEnrichmentRulesGrpComp(laid.sent)
        IN  /\ EncodeEnrichmentRulesGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inquire Enrichment Rule Id List Response laid out: what each field holds, and the bytes the model sends it as *)
LaidInquireEnrichmentRuleIdListResponse ==
    << [ value |-> [ pad2                   |-> Placed(1, 2),
                     responseHeaderComp     |-> LaidResponseHeaderComp2[1].value,
                     lastEntityProcessed    |-> Placed(27, 16),
                     pad6                   |-> Placed(45, 6),
                     enrichmentRulesGrpComp |-> <<LaidEnrichmentRulesGrpComp[1].value, LaidEnrichmentRulesGrpComp[1].value>> ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderComp2[1].sent \o Placed(27, 16) \o <<2, 0>> \o Placed(45, 6) \o LaidEnrichmentRulesGrpComp[1].sent \o LaidEnrichmentRulesGrpComp[1].sent ] >>

(* Inquire Enrichment Rule Id List Response writes every byte where the model places it, and reads it from there *)
LayoutInquireEnrichmentRuleIdListResponse ==
    \A at \in DOMAIN LaidInquireEnrichmentRuleIdListResponse :
        LET laid == LaidInquireEnrichmentRuleIdListResponse[at]
            read == DecodeInquireEnrichmentRuleIdListResponse(laid.sent)
        IN  /\ EncodeInquireEnrichmentRuleIdListResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Nr Response Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNrResponseHeaderMeComp7 ==
    << [ value |-> [ requestTime     |-> Placed(1, 8),
                     requestOut      |-> Placed(9, 8),
                     trdRegTsTimeIn  |-> Placed(17, 8),
                     trdRegTsTimeOut |-> Placed(25, 8),
                     responseIn      |-> Placed(33, 8),
                     sendingTime     |-> Placed(41, 8),
                     msgSeqNum       |-> Placed(49, 4),
                     lastFragment    |-> Placed(53, 1),
                     pad3            |-> Placed(54, 3) ],
         sent  |-> Placed(1, 56) ] >>

(* Nr Response Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutNrResponseHeaderMeComp7 ==
    \A at \in DOMAIN LaidNrResponseHeaderMeComp7 :
        LET laid == LaidNrResponseHeaderMeComp7[at]
            read == DecodeNrResponseHeaderMeComp7(laid.sent)
        IN  /\ EncodeNrResponseHeaderMeComp7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mm Parameter Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidMmParameterGrpComp ==
    << [ value |-> [ exposureDuration |-> Placed(1, 8),
                     cumQty           |-> Placed(9, 4),
                     pctCount         |-> Placed(13, 4),
                     delta            |-> Placed(17, 4),
                     vega             |-> Placed(21, 4),
                     productComplex   |-> Placed(25, 1),
                     pad7             |-> Placed(26, 7) ],
         sent  |-> Placed(1, 32) ] >>

(* Mm Parameter Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutMmParameterGrpComp ==
    \A at \in DOMAIN LaidMmParameterGrpComp :
        LET laid == LaidMmParameterGrpComp[at]
            read == DecodeMmParameterGrpComp(laid.sent)
        IN  /\ EncodeMmParameterGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inquire Mm Parameter Response laid out: what each field holds, and the bytes the model sends it as *)
LaidInquireMmParameterResponse ==
    << [ value |-> [ pad2                   |-> Placed(1, 2),
                     nrResponseHeaderMeComp |-> LaidNrResponseHeaderMeComp7[1].value,
                     mmParameterReportId    |-> Placed(59, 8),
                     marketSegmentId        |-> Placed(67, 4),
                     pad3                   |-> Placed(72, 3),
                     mmParameterGrpComp     |-> <<LaidMmParameterGrpComp[1].value, LaidMmParameterGrpComp[1].value>> ],
         sent  |-> Placed(1, 2) \o LaidNrResponseHeaderMeComp7[1].sent \o Placed(59, 12) \o <<2>> \o Placed(72, 3) \o LaidMmParameterGrpComp[1].sent \o LaidMmParameterGrpComp[1].sent ] >>

(* Inquire Mm Parameter Response writes every byte where the model places it, and reads it from there *)
LayoutInquireMmParameterResponse ==
    \A at \in DOMAIN LaidInquireMmParameterResponse :
        LET laid == LaidInquireMmParameterResponse[at]
            read == DecodeInquireMmParameterResponse(laid.sent)
        IN  /\ EncodeInquireMmParameterResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderComp3 ==
    << [ value |-> [ requestTime |-> Placed(1, 8),
                     sendingTime |-> Placed(9, 8),
                     msgSeqNum   |-> Placed(17, 4),
                     pad4        |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Response Header Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderComp3 ==
    \A at \in DOMAIN LaidResponseHeaderComp3 :
        LET laid == LaidResponseHeaderComp3[at]
            read == DecodeResponseHeaderComp3(laid.sent)
        IN  /\ EncodeResponseHeaderComp3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sessions Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidSessionsGrpComp ==
    << [ value |-> [ partyIdSessionId |-> Placed(1, 4),
                     sessionMode      |-> Placed(5, 1),
                     sessionSubMode   |-> Placed(6, 1),
                     pad2             |-> Placed(7, 2) ],
         sent  |-> Placed(1, 8) ] >>

(* Sessions Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutSessionsGrpComp ==
    \A at \in DOMAIN LaidSessionsGrpComp :
        LET laid == LaidSessionsGrpComp[at]
            read == DecodeSessionsGrpComp(laid.sent)
        IN  /\ EncodeSessionsGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inquire Session List Response laid out: what each field holds, and the bytes the model sends it as *)
LaidInquireSessionListResponse ==
    << [ value |-> [ pad2               |-> Placed(1, 2),
                     responseHeaderComp |-> LaidResponseHeaderComp3[1].value,
                     pad6               |-> Placed(29, 6),
                     sessionsGrpComp    |-> <<LaidSessionsGrpComp[1].value, LaidSessionsGrpComp[1].value>> ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderComp3[1].sent \o <<2, 0>> \o Placed(29, 6) \o LaidSessionsGrpComp[1].sent \o LaidSessionsGrpComp[1].sent ] >>

(* Inquire Session List Response writes every byte where the model places it, and reads it from there *)
LayoutInquireSessionListResponse ==
    \A at \in DOMAIN LaidInquireSessionListResponse :
        LET laid == LaidInquireSessionListResponse[at]
            read == DecodeInquireSessionListResponse(laid.sent)
        IN  /\ EncodeInquireSessionListResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderComp4 ==
    << [ value |-> [ requestTime |-> Placed(1, 8),
                     sendingTime |-> Placed(9, 8),
                     msgSeqNum   |-> Placed(17, 4),
                     pad4        |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Response Header Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderComp4 ==
    \A at \in DOMAIN LaidResponseHeaderComp4 :
        LET laid == LaidResponseHeaderComp4[at]
            read == DecodeResponseHeaderComp4(laid.sent)
        IN  /\ EncodeResponseHeaderComp4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Party Details Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidPartyDetailsGrpComp ==
    << [ value |-> [ partyDetailIdExecutingTrader |-> Placed(1, 4),
                     partyDetailExecutingTrader   |-> Placed(5, 6),
                     partyDetailRoleQualifier     |-> Placed(11, 1),
                     partyDetailStatus            |-> Placed(12, 1),
                     partyDetailDeskId            |-> Placed(13, 3),
                     pad1                         |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Party Details Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutPartyDetailsGrpComp ==
    \A at \in DOMAIN LaidPartyDetailsGrpComp :
        LET laid == LaidPartyDetailsGrpComp[at]
            read == DecodePartyDetailsGrpComp(laid.sent)
        IN  /\ EncodePartyDetailsGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inquire User Response laid out: what each field holds, and the bytes the model sends it as *)
LaidInquireUserResponse ==
    << [ value |-> [ pad2                |-> Placed(1, 2),
                     responseHeaderComp  |-> LaidResponseHeaderComp4[1].value,
                     lastEntityProcessed |-> Placed(27, 16),
                     pad6                |-> Placed(45, 6),
                     partyDetailsGrpComp |-> <<LaidPartyDetailsGrpComp[1].value, LaidPartyDetailsGrpComp[1].value>> ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderComp4[1].sent \o Placed(27, 16) \o <<2, 0>> \o Placed(45, 6) \o LaidPartyDetailsGrpComp[1].sent \o LaidPartyDetailsGrpComp[1].sent ] >>

(* Inquire User Response writes every byte where the model places it, and reads it from there *)
LayoutInquireUserResponse ==
    \A at \in DOMAIN LaidInquireUserResponse :
        LET laid == LaidInquireUserResponse[at]
            read == DecodeInquireUserResponse(laid.sent)
        IN  /\ EncodeInquireUserResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp ==
    << [ value |-> [ sendingTime    |-> Placed(1, 8),
                     applSeqNum     |-> Placed(9, 8),
                     applSubId      |-> Placed(17, 4),
                     partitionId    |-> Placed(21, 2),
                     applResendFlag |-> Placed(23, 1),
                     applId         |-> Placed(24, 1),
                     lastFragment   |-> Placed(25, 1),
                     pad7           |-> Placed(26, 7) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp ==
    \A at \in DOMAIN LaidRbcHeaderComp :
        LET laid == LaidRbcHeaderComp[at]
            read == DecodeRbcHeaderComp(laid.sent)
        IN  /\ EncodeRbcHeaderComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Legal Notification Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidLegalNotificationBroadcast ==
    << [ value |-> [ pad2             |-> Placed(1, 2),
                     rbcHeaderComp    |-> LaidRbcHeaderComp[1].value,
                     transactTime     |-> Placed(35, 8),
                     userStatus       |-> Placed(45, 1),
                     pad5             |-> Placed(46, 5),
                     varText          |-> Placed(51, 3),
                     alignmentPadding |-> Placed(54, 3) ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp[1].sent \o Placed(35, 8) \o <<3, 0>> \o Placed(45, 12) ] >>

(* Legal Notification Broadcast writes every byte where the model places it, and reads it from there *)
LayoutLegalNotificationBroadcast ==
    \A at \in DOMAIN LaidLegalNotificationBroadcast :
        LET laid == LaidLegalNotificationBroadcast[at]
            read == DecodeLegalNotificationBroadcast(laid.sent)
        IN  /\ EncodeLegalNotificationBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderComp5 ==
    << [ value |-> [ requestTime |-> Placed(1, 8),
                     sendingTime |-> Placed(9, 8),
                     msgSeqNum   |-> Placed(17, 4),
                     pad4        |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Response Header Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderComp5 ==
    \A at \in DOMAIN LaidResponseHeaderComp5 :
        LET laid == LaidResponseHeaderComp5[at]
            read == DecodeResponseHeaderComp5(laid.sent)
        IN  /\ EncodeResponseHeaderComp5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logon Response laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonResponse ==
    << [ value |-> [ pad2                    |-> Placed(1, 2),
                     responseHeaderComp      |-> LaidResponseHeaderComp5[1].value,
                     throttleTimeInterval    |-> Placed(27, 8),
                     throttleNoMsgs          |-> Placed(35, 4),
                     throttleDisconnectLimit |-> Placed(39, 4),
                     heartBtInt              |-> Placed(43, 4),
                     sessionInstanceId       |-> Placed(47, 4),
                     marketId                |-> Placed(51, 2),
                     tradSesMode             |-> Placed(53, 1),
                     defaultCstmApplVerId    |-> Placed(54, 30),
                     pad7                    |-> Placed(84, 7) ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderComp5[1].sent \o Placed(27, 64) ] >>

(* Logon Response writes every byte where the model places it, and reads it from there *)
LayoutLogonResponse ==
    \A at \in DOMAIN LaidLogonResponse :
        LET laid == LaidLogonResponse[at]
            read == DecodeLogonResponse(laid.sent)
        IN  /\ EncodeLogonResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderComp6 ==
    << [ value |-> [ requestTime |-> Placed(1, 8),
                     sendingTime |-> Placed(9, 8),
                     msgSeqNum   |-> Placed(17, 4),
                     pad4        |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Response Header Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderComp6 ==
    \A at \in DOMAIN LaidResponseHeaderComp6 :
        LET laid == LaidResponseHeaderComp6[at]
            read == DecodeResponseHeaderComp6(laid.sent)
        IN  /\ EncodeResponseHeaderComp6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logout Response laid out: what each field holds, and the bytes the model sends it as *)
LaidLogoutResponse ==
    << [ value |-> [ pad2               |-> Placed(1, 2),
                     responseHeaderComp |-> LaidResponseHeaderComp6[1].value ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderComp6[1].sent ] >>

(* Logout Response writes every byte where the model places it, and reads it from there *)
LayoutLogoutResponse ==
    \A at \in DOMAIN LaidLogoutResponse :
        LET laid == LaidLogoutResponse[at]
            read == DecodeLogoutResponse(laid.sent)
        IN  /\ EncodeLogoutResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Nr Response Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNrResponseHeaderMeComp8 ==
    << [ value |-> [ requestTime     |-> Placed(1, 8),
                     requestOut      |-> Placed(9, 8),
                     trdRegTsTimeIn  |-> Placed(17, 8),
                     trdRegTsTimeOut |-> Placed(25, 8),
                     responseIn      |-> Placed(33, 8),
                     sendingTime     |-> Placed(41, 8),
                     msgSeqNum       |-> Placed(49, 4),
                     lastFragment    |-> Placed(53, 1),
                     pad3            |-> Placed(54, 3) ],
         sent  |-> Placed(1, 56) ] >>

(* Nr Response Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutNrResponseHeaderMeComp8 ==
    \A at \in DOMAIN LaidNrResponseHeaderMeComp8 :
        LET laid == LaidNrResponseHeaderMeComp8[at]
            read == DecodeNrResponseHeaderMeComp8(laid.sent)
        IN  /\ EncodeNrResponseHeaderMeComp8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mm Parameter Definition Response laid out: what each field holds, and the bytes the model sends it as *)
LaidMmParameterDefinitionResponse ==
    << [ value |-> [ pad2                   |-> Placed(1, 2),
                     nrResponseHeaderMeComp |-> LaidNrResponseHeaderMeComp8[1].value,
                     execId                 |-> Placed(59, 8) ],
         sent  |-> Placed(1, 2) \o LaidNrResponseHeaderMeComp8[1].sent \o Placed(59, 8) ] >>

(* Mm Parameter Definition Response writes every byte where the model places it, and reads it from there *)
LayoutMmParameterDefinitionResponse ==
    \A at \in DOMAIN LaidMmParameterDefinitionResponse :
        LET laid == LaidMmParameterDefinitionResponse[at]
            read == DecodeMmParameterDefinitionResponse(laid.sent)
        IN  /\ EncodeMmParameterDefinitionResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Nr Response Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNrResponseHeaderMeComp9 ==
    << [ value |-> [ requestTime     |-> Placed(1, 8),
                     requestOut      |-> Placed(9, 8),
                     trdRegTsTimeIn  |-> Placed(17, 8),
                     trdRegTsTimeOut |-> Placed(25, 8),
                     responseIn      |-> Placed(33, 8),
                     sendingTime     |-> Placed(41, 8),
                     msgSeqNum       |-> Placed(49, 4),
                     lastFragment    |-> Placed(53, 1),
                     pad3            |-> Placed(54, 3) ],
         sent  |-> Placed(1, 56) ] >>

(* Nr Response Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutNrResponseHeaderMeComp9 ==
    \A at \in DOMAIN LaidNrResponseHeaderMeComp9 :
        LET laid == LaidNrResponseHeaderMeComp9[at]
            read == DecodeNrResponseHeaderMeComp9(laid.sent)
        IN  /\ EncodeNrResponseHeaderMeComp9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Entry Ack Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteEntryAckGrpComp ==
    << [ value |-> [ securityId             |-> Placed(1, 8),
                     bidCxlSize             |-> Placed(9, 4),
                     offerCxlSize           |-> Placed(13, 4),
                     quoteEntryRejectReason |-> Placed(17, 4),
                     quoteEntryStatus       |-> Placed(21, 1),
                     pad3                   |-> Placed(22, 3) ],
         sent  |-> Placed(1, 24) ] >>

(* Quote Entry Ack Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutQuoteEntryAckGrpComp ==
    \A at \in DOMAIN LaidQuoteEntryAckGrpComp :
        LET laid == LaidQuoteEntryAckGrpComp[at]
            read == DecodeQuoteEntryAckGrpComp(laid.sent)
        IN  /\ EncodeQuoteEntryAckGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Quote Response laid out: what each field holds, and the bytes the model sends it as *)
LaidMassQuoteResponse ==
    << [ value |-> [ pad2                   |-> Placed(1, 2),
                     nrResponseHeaderMeComp |-> LaidNrResponseHeaderMeComp9[1].value,
                     quoteId                |-> Placed(59, 8),
                     quoteResponseId        |-> Placed(67, 8),
                     marketSegmentId        |-> Placed(75, 4),
                     pad3                   |-> Placed(80, 3),
                     quoteEntryAckGrpComp   |-> <<LaidQuoteEntryAckGrpComp[1].value, LaidQuoteEntryAckGrpComp[1].value>> ],
         sent  |-> Placed(1, 2) \o LaidNrResponseHeaderMeComp9[1].sent \o Placed(59, 20) \o <<2>> \o Placed(80, 3) \o LaidQuoteEntryAckGrpComp[1].sent \o LaidQuoteEntryAckGrpComp[1].sent ] >>

(* Mass Quote Response writes every byte where the model places it, and reads it from there *)
LayoutMassQuoteResponse ==
    \A at \in DOMAIN LaidMassQuoteResponse :
        LET laid == LaidMassQuoteResponse[at]
            read == DecodeMassQuoteResponse(laid.sent)
        IN  /\ EncodeMassQuoteResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Nr Response Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNrResponseHeaderMeComp10 ==
    << [ value |-> [ requestTime     |-> Placed(1, 8),
                     requestOut      |-> Placed(9, 8),
                     trdRegTsTimeIn  |-> Placed(17, 8),
                     trdRegTsTimeOut |-> Placed(25, 8),
                     responseIn      |-> Placed(33, 8),
                     sendingTime     |-> Placed(41, 8),
                     msgSeqNum       |-> Placed(49, 4),
                     lastFragment    |-> Placed(53, 1),
                     pad3            |-> Placed(54, 3) ],
         sent  |-> Placed(1, 56) ] >>

(* Nr Response Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutNrResponseHeaderMeComp10 ==
    \A at \in DOMAIN LaidNrResponseHeaderMeComp10 :
        LET laid == LaidNrResponseHeaderMeComp10[at]
            read == DecodeNrResponseHeaderMeComp10(laid.sent)
        IN  /\ EncodeNrResponseHeaderMeComp10(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Order Nr Response laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyOrderNrResponse ==
    << [ value |-> [ pad2                   |-> Placed(1, 2),
                     nrResponseHeaderMeComp |-> LaidNrResponseHeaderMeComp10[1].value,
                     orderId                |-> Placed(59, 8),
                     clOrdId                |-> Placed(67, 8),
                     origClOrdId            |-> Placed(75, 8),
                     securityId             |-> Placed(83, 8),
                     execId                 |-> Placed(91, 8),
                     leavesQty              |-> Placed(99, 4),
                     cumQty                 |-> Placed(103, 4),
                     cxlQty                 |-> Placed(107, 4),
                     ordStatus              |-> Placed(111, 1),
                     execType               |-> Placed(112, 1),
                     execRestatementReason  |-> Placed(113, 2),
                     crossed                |-> Placed(115, 1),
                     productComplex         |-> Placed(116, 1),
                     triggered              |-> Placed(117, 1),
                     pad5                   |-> Placed(118, 5) ],
         sent  |-> Placed(1, 2) \o LaidNrResponseHeaderMeComp10[1].sent \o Placed(59, 64) ] >>

(* Modify Order Nr Response writes every byte where the model places it, and reads it from there *)
LayoutModifyOrderNrResponse ==
    \A at \in DOMAIN LaidModifyOrderNrResponse :
        LET laid == LaidModifyOrderNrResponse[at]
            read == DecodeModifyOrderNrResponse(laid.sent)
        IN  /\ EncodeModifyOrderNrResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderMeComp3 ==
    << [ value |-> [ requestTime     |-> Placed(1, 8),
                     requestOut      |-> Placed(9, 8),
                     trdRegTsTimeIn  |-> Placed(17, 8),
                     trdRegTsTimeOut |-> Placed(25, 8),
                     responseIn      |-> Placed(33, 8),
                     sendingTime     |-> Placed(41, 8),
                     msgSeqNum       |-> Placed(49, 4),
                     partitionId     |-> Placed(53, 2),
                     applId          |-> Placed(55, 1),
                     applMsgId       |-> Placed(56, 16),
                     lastFragment    |-> Placed(72, 1) ],
         sent  |-> Placed(1, 72) ] >>

(* Response Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderMeComp3 ==
    \A at \in DOMAIN LaidResponseHeaderMeComp3 :
        LET laid == LaidResponseHeaderMeComp3[at]
            read == DecodeResponseHeaderMeComp3(laid.sent)
        IN  /\ EncodeResponseHeaderMeComp3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Order Response laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyOrderResponse ==
    << [ value |-> [ pad2                  |-> Placed(1, 2),
                     responseHeaderMeComp  |-> LaidResponseHeaderMeComp3[1].value,
                     orderId               |-> Placed(75, 8),
                     clOrdId               |-> Placed(83, 8),
                     origClOrdId           |-> Placed(91, 8),
                     securityId            |-> Placed(99, 8),
                     execId                |-> Placed(107, 8),
                     trdRegTsTimePriority  |-> Placed(115, 8),
                     leavesQty             |-> Placed(123, 4),
                     cumQty                |-> Placed(127, 4),
                     cxlQty                |-> Placed(131, 4),
                     ordStatus             |-> Placed(135, 1),
                     execType              |-> Placed(136, 1),
                     execRestatementReason |-> Placed(137, 2),
                     crossed               |-> Placed(139, 1),
                     productComplex        |-> Placed(140, 1),
                     triggered             |-> Placed(141, 1),
                     pad5                  |-> Placed(142, 5) ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderMeComp3[1].sent \o Placed(75, 72) ] >>

(* Modify Order Response writes every byte where the model places it, and reads it from there *)
LayoutModifyOrderResponse ==
    \A at \in DOMAIN LaidModifyOrderResponse :
        LET laid == LaidModifyOrderResponse[at]
            read == DecodeModifyOrderResponse(laid.sent)
        IN  /\ EncodeModifyOrderResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Nr Response Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNrResponseHeaderMeComp11 ==
    << [ value |-> [ requestTime     |-> Placed(1, 8),
                     requestOut      |-> Placed(9, 8),
                     trdRegTsTimeIn  |-> Placed(17, 8),
                     trdRegTsTimeOut |-> Placed(25, 8),
                     responseIn      |-> Placed(33, 8),
                     sendingTime     |-> Placed(41, 8),
                     msgSeqNum       |-> Placed(49, 4),
                     lastFragment    |-> Placed(53, 1),
                     pad3            |-> Placed(54, 3) ],
         sent  |-> Placed(1, 56) ] >>

(* Nr Response Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutNrResponseHeaderMeComp11 ==
    \A at \in DOMAIN LaidNrResponseHeaderMeComp11 :
        LET laid == LaidNrResponseHeaderMeComp11[at]
            read == DecodeNrResponseHeaderMeComp11(laid.sent)
        IN  /\ EncodeNrResponseHeaderMeComp11(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Nr Response laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderNrResponse ==
    << [ value |-> [ pad2                   |-> Placed(1, 2),
                     nrResponseHeaderMeComp |-> LaidNrResponseHeaderMeComp11[1].value,
                     orderId                |-> Placed(59, 8),
                     clOrdId                |-> Placed(67, 8),
                     securityId             |-> Placed(75, 8),
                     execId                 |-> Placed(83, 8),
                     ordStatus              |-> Placed(91, 1),
                     execType               |-> Placed(92, 1),
                     execRestatementReason  |-> Placed(93, 2),
                     crossed                |-> Placed(95, 1),
                     productComplex         |-> Placed(96, 1),
                     triggered              |-> Placed(97, 1),
                     pad1                   |-> Placed(98, 1) ],
         sent  |-> Placed(1, 2) \o LaidNrResponseHeaderMeComp11[1].sent \o Placed(59, 40) ] >>

(* New Order Nr Response writes every byte where the model places it, and reads it from there *)
LayoutNewOrderNrResponse ==
    \A at \in DOMAIN LaidNewOrderNrResponse :
        LET laid == LaidNewOrderNrResponse[at]
            read == DecodeNewOrderNrResponse(laid.sent)
        IN  /\ EncodeNewOrderNrResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderMeComp4 ==
    << [ value |-> [ requestTime     |-> Placed(1, 8),
                     requestOut      |-> Placed(9, 8),
                     trdRegTsTimeIn  |-> Placed(17, 8),
                     trdRegTsTimeOut |-> Placed(25, 8),
                     responseIn      |-> Placed(33, 8),
                     sendingTime     |-> Placed(41, 8),
                     msgSeqNum       |-> Placed(49, 4),
                     partitionId     |-> Placed(53, 2),
                     applId          |-> Placed(55, 1),
                     applMsgId       |-> Placed(56, 16),
                     lastFragment    |-> Placed(72, 1) ],
         sent  |-> Placed(1, 72) ] >>

(* Response Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderMeComp4 ==
    \A at \in DOMAIN LaidResponseHeaderMeComp4 :
        LET laid == LaidResponseHeaderMeComp4[at]
            read == DecodeResponseHeaderMeComp4(laid.sent)
        IN  /\ EncodeResponseHeaderMeComp4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Response laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderResponse ==
    << [ value |-> [ pad2                  |-> Placed(1, 2),
                     responseHeaderMeComp  |-> LaidResponseHeaderMeComp4[1].value,
                     orderId               |-> Placed(75, 8),
                     clOrdId               |-> Placed(83, 8),
                     securityId            |-> Placed(91, 8),
                     execId                |-> Placed(99, 8),
                     trdRegTsEntryTime     |-> Placed(107, 8),
                     trdRegTsTimePriority  |-> Placed(115, 8),
                     ordStatus             |-> Placed(123, 1),
                     execType              |-> Placed(124, 1),
                     execRestatementReason |-> Placed(125, 2),
                     crossed               |-> Placed(127, 1),
                     productComplex        |-> Placed(128, 1),
                     triggered             |-> Placed(129, 1),
                     pad1                  |-> Placed(130, 1) ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderMeComp4[1].sent \o Placed(75, 56) ] >>

(* New Order Response writes every byte where the model places it, and reads it from there *)
LayoutNewOrderResponse ==
    \A at \in DOMAIN LaidNewOrderResponse :
        LET laid == LaidNewOrderResponse[at]
            read == DecodeNewOrderResponse(laid.sent)
        IN  /\ EncodeNewOrderResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp2 ==
    << [ value |-> [ sendingTime    |-> Placed(1, 8),
                     applSeqNum     |-> Placed(9, 8),
                     applSubId      |-> Placed(17, 4),
                     partitionId    |-> Placed(21, 2),
                     applResendFlag |-> Placed(23, 1),
                     applId         |-> Placed(24, 1),
                     lastFragment   |-> Placed(25, 1),
                     pad7           |-> Placed(26, 7) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp2 ==
    \A at \in DOMAIN LaidRbcHeaderComp2 :
        LET laid == LaidRbcHeaderComp2[at]
            read == DecodeRbcHeaderComp2(laid.sent)
        IN  /\ EncodeRbcHeaderComp2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* News Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidNewsBroadcast ==
    LET first ==
            [ pad2             |-> Placed(1, 2),
              rbcHeaderComp    |-> LaidRbcHeaderComp2[1].value,
              origTime         |-> Placed(35, 8),
              headline         |-> Placed(45, 256),
              pad6             |-> Placed(301, 6),
              varText          |-> Placed(307, 3),
              alignmentPadding |-> Placed(310, 3) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp2[1].sent \o Placed(35, 8) \o <<3, 0>> \o Placed(45, 268) ],
       [ value |-> [first EXCEPT !.pad2 = Paged(1, 2), !.origTime = Paged(35, 8), !.headline = Paged(45, 256), !.pad6 = Paged(301, 6), !.varText = Paged(307, 3), !.alignmentPadding = Paged(310, 3)],
         sent  |-> Paged(1, 2) \o LaidRbcHeaderComp2[1].sent \o Paged(35, 8) \o <<3, 0>> \o Paged(45, 268) ] >>

(* News Broadcast writes every byte where the model places it, and reads it from there *)
LayoutNewsBroadcast ==
    \A at \in DOMAIN LaidNewsBroadcast :
        LET laid == LaidNewsBroadcast[at]
            read == DecodeNewsBroadcast(laid.sent)
        IN  /\ EncodeNewsBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderMeComp5 ==
    << [ value |-> [ trdRegTsTimeOut |-> Placed(1, 8),
                     notificationIn  |-> Placed(9, 8),
                     sendingTime     |-> Placed(17, 8),
                     applSubId       |-> Placed(25, 4),
                     partitionId     |-> Placed(29, 2),
                     applMsgId       |-> Placed(31, 16),
                     applId          |-> Placed(47, 1),
                     applResendFlag  |-> Placed(48, 1),
                     lastFragment    |-> Placed(49, 1),
                     pad7            |-> Placed(50, 7) ],
         sent  |-> Placed(1, 56) ] >>

(* Rbc Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderMeComp5 ==
    \A at \in DOMAIN LaidRbcHeaderMeComp5 :
        LET laid == LaidRbcHeaderMeComp5[at]
            read == DecodeRbcHeaderMeComp5(laid.sent)
        IN  /\ EncodeRbcHeaderMeComp5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGrpComp ==
    << [ value |-> [ fillPx           |-> Placed(1, 8),
                     fillQty          |-> Placed(9, 4),
                     fillMatchId      |-> Placed(13, 4),
                     fillExecId       |-> Placed(17, 4),
                     fillLiquidityInd |-> Placed(21, 1),
                     pad3             |-> Placed(22, 3) ],
         sent  |-> Placed(1, 24) ] >>

(* Fills Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutFillsGrpComp ==
    \A at \in DOMAIN LaidFillsGrpComp :
        LET laid == LaidFillsGrpComp[at]
            read == DecodeFillsGrpComp(laid.sent)
        IN  /\ EncodeFillsGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrmnt Leg Exec Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrmntLegExecGrpComp ==
    << [ value |-> [ legSecurityId |-> Placed(1, 8),
                     legLastPx     |-> Placed(9, 8),
                     legLastQty    |-> Placed(17, 4),
                     legExecId     |-> Placed(21, 4),
                     legSide       |-> Placed(25, 1),
                     fillRefId     |-> Placed(26, 1),
                     pad6          |-> Placed(27, 6) ],
         sent  |-> Placed(1, 32) ] >>

(* Instrmnt Leg Exec Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutInstrmntLegExecGrpComp ==
    \A at \in DOMAIN LaidInstrmntLegExecGrpComp :
        LET laid == LaidInstrmntLegExecGrpComp[at]
            read == DecodeInstrmntLegExecGrpComp(laid.sent)
        IN  /\ EncodeInstrmntLegExecGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Exec Notification laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecNotification ==
    << [ value |-> [ pad2                   |-> Placed(1, 2),
                     rbcHeaderMeComp        |-> LaidRbcHeaderMeComp5[1].value,
                     orderId                |-> Placed(59, 8),
                     clOrdId                |-> Placed(67, 8),
                     origClOrdId            |-> Placed(75, 8),
                     securityId             |-> Placed(83, 8),
                     execId                 |-> Placed(91, 8),
                     marketSegmentId        |-> Placed(99, 4),
                     leavesQty              |-> Placed(103, 4),
                     cumQty                 |-> Placed(107, 4),
                     cxlQty                 |-> Placed(111, 4),
                     execRestatementReason  |-> Placed(117, 2),
                     side                   |-> Placed(119, 1),
                     productComplex         |-> Placed(120, 1),
                     ordStatus              |-> Placed(121, 1),
                     execType               |-> Placed(122, 1),
                     triggered              |-> Placed(123, 1),
                     crossed                |-> Placed(124, 1),
                     pad5                   |-> Placed(126, 5),
                     fillsGrpComp           |-> <<LaidFillsGrpComp[1].value, LaidFillsGrpComp[1].value>>,
                     instrmntLegExecGrpComp |-> <<LaidInstrmntLegExecGrpComp[1].value, LaidInstrmntLegExecGrpComp[1].value>> ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderMeComp5[1].sent \o Placed(59, 56) \o <<2, 0>> \o Placed(117, 8) \o <<2>> \o Placed(126, 5) \o LaidFillsGrpComp[1].sent \o LaidFillsGrpComp[1].sent \o LaidInstrmntLegExecGrpComp[1].sent \o LaidInstrmntLegExecGrpComp[1].sent ] >>

(* Order Exec Notification writes every byte where the model places it, and reads it from there *)
LayoutOrderExecNotification ==
    \A at \in DOMAIN LaidOrderExecNotification :
        LET laid == LaidOrderExecNotification[at]
            read == DecodeOrderExecNotification(laid.sent)
        IN  /\ EncodeOrderExecNotification(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderMeComp6 ==
    << [ value |-> [ trdRegTsTimeOut |-> Placed(1, 8),
                     notificationIn  |-> Placed(9, 8),
                     sendingTime     |-> Placed(17, 8),
                     applSubId       |-> Placed(25, 4),
                     partitionId     |-> Placed(29, 2),
                     applMsgId       |-> Placed(31, 16),
                     applId          |-> Placed(47, 1),
                     applResendFlag  |-> Placed(48, 1),
                     lastFragment    |-> Placed(49, 1),
                     pad7            |-> Placed(50, 7) ],
         sent  |-> Placed(1, 56) ] >>

(* Rbc Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderMeComp6 ==
    \A at \in DOMAIN LaidRbcHeaderMeComp6 :
        LET laid == LaidRbcHeaderMeComp6[at]
            read == DecodeRbcHeaderMeComp6(laid.sent)
        IN  /\ EncodeRbcHeaderMeComp6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Leg Ord Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidLegOrdGrpComp ==
    << [ value |-> [ legAccount        |-> Placed(1, 2),
                     legPositionEffect |-> Placed(3, 1),
                     pad5              |-> Placed(4, 5) ],
         sent  |-> Placed(1, 8) ] >>

(* Leg Ord Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutLegOrdGrpComp ==
    \A at \in DOMAIN LaidLegOrdGrpComp :
        LET laid == LaidLegOrdGrpComp[at]
            read == DecodeLegOrdGrpComp(laid.sent)
        IN  /\ EncodeLegOrdGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGrpComp2 ==
    << [ value |-> [ fillPx           |-> Placed(1, 8),
                     fillQty          |-> Placed(9, 4),
                     fillMatchId      |-> Placed(13, 4),
                     fillExecId       |-> Placed(17, 4),
                     fillLiquidityInd |-> Placed(21, 1),
                     pad3             |-> Placed(22, 3) ],
         sent  |-> Placed(1, 24) ] >>

(* Fills Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutFillsGrpComp2 ==
    \A at \in DOMAIN LaidFillsGrpComp2 :
        LET laid == LaidFillsGrpComp2[at]
            read == DecodeFillsGrpComp2(laid.sent)
        IN  /\ EncodeFillsGrpComp2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrmnt Leg Exec Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrmntLegExecGrpComp2 ==
    << [ value |-> [ legSecurityId |-> Placed(1, 8),
                     legLastPx     |-> Placed(9, 8),
                     legLastQty    |-> Placed(17, 4),
                     legExecId     |-> Placed(21, 4),
                     legSide       |-> Placed(25, 1),
                     fillRefId     |-> Placed(26, 1),
                     pad6          |-> Placed(27, 6) ],
         sent  |-> Placed(1, 32) ] >>

(* Instrmnt Leg Exec Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutInstrmntLegExecGrpComp2 ==
    \A at \in DOMAIN LaidInstrmntLegExecGrpComp2 :
        LET laid == LaidInstrmntLegExecGrpComp2[at]
            read == DecodeInstrmntLegExecGrpComp2(laid.sent)
        IN  /\ EncodeInstrmntLegExecGrpComp2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Exec Report Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecReportBroadcast ==
    LET first ==
            [ pad2                        |-> Placed(1, 2),
              rbcHeaderMeComp             |-> LaidRbcHeaderMeComp6[1].value,
              orderId                     |-> Placed(59, 8),
              clOrdId                     |-> Placed(67, 8),
              origClOrdId                 |-> Placed(75, 8),
              securityId                  |-> Placed(83, 8),
              execId                      |-> Placed(91, 8),
              trdRegTsEntryTime           |-> Placed(99, 8),
              trdRegTsTimePriority        |-> Placed(107, 8),
              price                       |-> Placed(115, 8),
              stopPx                      |-> Placed(123, 8),
              marketSegmentId             |-> Placed(131, 4),
              leavesQty                   |-> Placed(135, 4),
              cumQty                      |-> Placed(139, 4),
              cxlQty                      |-> Placed(143, 4),
              orderQty                    |-> Placed(147, 4),
              expireDate                  |-> Placed(151, 4),
              matchInstCrossId            |-> Placed(155, 4),
              partyIdExecutingUnit        |-> Placed(159, 4),
              partyIdSessionId            |-> Placed(163, 4),
              partyIdExecutingTrader      |-> Placed(167, 4),
              partyIdEnteringTrader       |-> Placed(171, 4),
              execRestatementReason       |-> Placed(177, 2),
              partyIdEnteringFirm         |-> Placed(179, 1),
              productComplex              |-> Placed(180, 1),
              ordStatus                   |-> Placed(181, 1),
              execType                    |-> Placed(182, 1),
              side                        |-> Placed(183, 1),
              ordType                     |-> Placed(184, 1),
              tradingCapacity             |-> Placed(185, 1),
              timeInForce                 |-> Placed(186, 1),
              execInst                    |-> Placed(187, 1),
              tradingSessionSubId         |-> Placed(188, 1),
              applSeqIndicator            |-> Placed(189, 1),
              account                     |-> Placed(190, 2),
              partyIdPositionAccount      |-> Placed(192, 32),
              positionEffect              |-> Placed(224, 1),
              partyIdTakeUpTradingFirm    |-> Placed(225, 5),
              partyIdOrderOriginationFirm |-> Placed(230, 7),
              partyIdBeneficiary          |-> Placed(237, 9),
              partyIdLocationId           |-> Placed(246, 2),
              custOrderHandlingInst       |-> Placed(248, 1),
              complianceText              |-> Placed(249, 20),
              freeText1                   |-> Placed(269, 12),
              freeText2                   |-> Placed(281, 12),
              freeText3                   |-> Placed(293, 12),
              triggered                   |-> Placed(307, 1),
              crossed                     |-> Placed(308, 1),
              pad6                        |-> Placed(309, 6),
              legOrdGrpComp               |-> <<LaidLegOrdGrpComp[1].value, LaidLegOrdGrpComp[1].value>>,
              fillsGrpComp                |-> <<LaidFillsGrpComp2[1].value, LaidFillsGrpComp2[1].value>>,
              instrmntLegExecGrpComp      |-> <<LaidInstrmntLegExecGrpComp2[1].value, LaidInstrmntLegExecGrpComp2[1].value>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 2) \o LaidRbcHeaderMeComp6[1].sent \o Placed(59, 116) \o <<2, 0>> \o Placed(177, 128) \o <<2, 2>> \o Placed(307, 8) \o LaidLegOrdGrpComp[1].sent \o LaidLegOrdGrpComp[1].sent \o LaidFillsGrpComp2[1].sent \o LaidFillsGrpComp2[1].sent \o LaidInstrmntLegExecGrpComp2[1].sent \o LaidInstrmntLegExecGrpComp2[1].sent ],
       [ value |-> [first EXCEPT !.pad2 = Paged(1, 2), !.orderId = Paged(59, 8), !.clOrdId = Paged(67, 8), !.origClOrdId = Paged(75, 8), !.securityId = Paged(83, 8), !.execId = Paged(91, 8), !.trdRegTsEntryTime = Paged(99, 8), !.trdRegTsTimePriority = Paged(107, 8), !.price = Paged(115, 8), !.stopPx = Paged(123, 8), !.marketSegmentId = Paged(131, 4), !.leavesQty = Paged(135, 4), !.cumQty = Paged(139, 4), !.cxlQty = Paged(143, 4), !.orderQty = Paged(147, 4), !.expireDate = Paged(151, 4), !.matchInstCrossId = Paged(155, 4), !.partyIdExecutingUnit = Paged(159, 4), !.partyIdSessionId = Paged(163, 4), !.partyIdExecutingTrader = Paged(167, 4), !.partyIdEnteringTrader = Paged(171, 4), !.execRestatementReason = Paged(177, 2), !.partyIdEnteringFirm = Paged(179, 1), !.productComplex = Paged(180, 1), !.ordStatus = Paged(181, 1), !.execType = Paged(182, 1), !.side = Paged(183, 1), !.ordType = Paged(184, 1), !.tradingCapacity = Paged(185, 1), !.timeInForce = Paged(186, 1), !.execInst = Paged(187, 1), !.tradingSessionSubId = Paged(188, 1), !.applSeqIndicator = Paged(189, 1), !.account = Paged(190, 2), !.partyIdPositionAccount = Paged(192, 32), !.positionEffect = Paged(224, 1), !.partyIdTakeUpTradingFirm = Paged(225, 5), !.partyIdOrderOriginationFirm = Paged(230, 7), !.partyIdBeneficiary = Paged(237, 9), !.partyIdLocationId = Paged(246, 2), !.custOrderHandlingInst = Paged(248, 1), !.complianceText = Paged(249, 20), !.freeText1 = Paged(269, 12), !.freeText2 = Paged(281, 12), !.freeText3 = Paged(293, 12), !.triggered = Paged(307, 1), !.crossed = Paged(308, 1), !.pad6 = Paged(309, 6)],
         sent  |-> Paged(1, 2) \o LaidRbcHeaderMeComp6[1].sent \o Paged(59, 116) \o <<2, 0>> \o Paged(177, 128) \o <<2, 2>> \o Paged(307, 8) \o LaidLegOrdGrpComp[1].sent \o LaidLegOrdGrpComp[1].sent \o LaidFillsGrpComp2[1].sent \o LaidFillsGrpComp2[1].sent \o LaidInstrmntLegExecGrpComp2[1].sent \o LaidInstrmntLegExecGrpComp2[1].sent ] >>

(* Order Exec Report Broadcast writes every byte where the model places it, and reads it from there *)
LayoutOrderExecReportBroadcast ==
    \A at \in DOMAIN LaidOrderExecReportBroadcast :
        LET laid == LaidOrderExecReportBroadcast[at]
            read == DecodeOrderExecReportBroadcast(laid.sent)
        IN  /\ EncodeOrderExecReportBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderMeComp5 ==
    << [ value |-> [ requestTime     |-> Placed(1, 8),
                     requestOut      |-> Placed(9, 8),
                     trdRegTsTimeIn  |-> Placed(17, 8),
                     trdRegTsTimeOut |-> Placed(25, 8),
                     responseIn      |-> Placed(33, 8),
                     sendingTime     |-> Placed(41, 8),
                     msgSeqNum       |-> Placed(49, 4),
                     partitionId     |-> Placed(53, 2),
                     applId          |-> Placed(55, 1),
                     applMsgId       |-> Placed(56, 16),
                     lastFragment    |-> Placed(72, 1) ],
         sent  |-> Placed(1, 72) ] >>

(* Response Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderMeComp5 ==
    \A at \in DOMAIN LaidResponseHeaderMeComp5 :
        LET laid == LaidResponseHeaderMeComp5[at]
            read == DecodeResponseHeaderMeComp5(laid.sent)
        IN  /\ EncodeResponseHeaderMeComp5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGrpComp3 ==
    << [ value |-> [ fillPx           |-> Placed(1, 8),
                     fillQty          |-> Placed(9, 4),
                     fillMatchId      |-> Placed(13, 4),
                     fillExecId       |-> Placed(17, 4),
                     fillLiquidityInd |-> Placed(21, 1),
                     pad3             |-> Placed(22, 3) ],
         sent  |-> Placed(1, 24) ] >>

(* Fills Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutFillsGrpComp3 ==
    \A at \in DOMAIN LaidFillsGrpComp3 :
        LET laid == LaidFillsGrpComp3[at]
            read == DecodeFillsGrpComp3(laid.sent)
        IN  /\ EncodeFillsGrpComp3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrmnt Leg Exec Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrmntLegExecGrpComp3 ==
    << [ value |-> [ legSecurityId |-> Placed(1, 8),
                     legLastPx     |-> Placed(9, 8),
                     legLastQty    |-> Placed(17, 4),
                     legExecId     |-> Placed(21, 4),
                     legSide       |-> Placed(25, 1),
                     fillRefId     |-> Placed(26, 1),
                     pad6          |-> Placed(27, 6) ],
         sent  |-> Placed(1, 32) ] >>

(* Instrmnt Leg Exec Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutInstrmntLegExecGrpComp3 ==
    \A at \in DOMAIN LaidInstrmntLegExecGrpComp3 :
        LET laid == LaidInstrmntLegExecGrpComp3[at]
            read == DecodeInstrmntLegExecGrpComp3(laid.sent)
        IN  /\ EncodeInstrmntLegExecGrpComp3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Exec Response laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecResponse ==
    << [ value |-> [ pad2                   |-> Placed(1, 2),
                     responseHeaderMeComp   |-> LaidResponseHeaderMeComp5[1].value,
                     orderId                |-> Placed(75, 8),
                     clOrdId                |-> Placed(83, 8),
                     origClOrdId            |-> Placed(91, 8),
                     securityId             |-> Placed(99, 8),
                     execId                 |-> Placed(107, 8),
                     trdRegTsEntryTime      |-> Placed(115, 8),
                     trdRegTsTimePriority   |-> Placed(123, 8),
                     marketSegmentId        |-> Placed(131, 4),
                     leavesQty              |-> Placed(135, 4),
                     cumQty                 |-> Placed(139, 4),
                     cxlQty                 |-> Placed(143, 4),
                     execRestatementReason  |-> Placed(149, 2),
                     side                   |-> Placed(151, 1),
                     productComplex         |-> Placed(152, 1),
                     ordStatus              |-> Placed(153, 1),
                     execType               |-> Placed(154, 1),
                     triggered              |-> Placed(155, 1),
                     crossed                |-> Placed(156, 1),
                     pad5                   |-> Placed(158, 5),
                     fillsGrpComp           |-> <<LaidFillsGrpComp3[1].value, LaidFillsGrpComp3[1].value>>,
                     instrmntLegExecGrpComp |-> <<LaidInstrmntLegExecGrpComp3[1].value, LaidInstrmntLegExecGrpComp3[1].value>> ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderMeComp5[1].sent \o Placed(75, 72) \o <<2, 0>> \o Placed(149, 8) \o <<2>> \o Placed(158, 5) \o LaidFillsGrpComp3[1].sent \o LaidFillsGrpComp3[1].sent \o LaidInstrmntLegExecGrpComp3[1].sent \o LaidInstrmntLegExecGrpComp3[1].sent ] >>

(* Order Exec Response writes every byte where the model places it, and reads it from there *)
LayoutOrderExecResponse ==
    \A at \in DOMAIN LaidOrderExecResponse :
        LET laid == LaidOrderExecResponse[at]
            read == DecodeOrderExecResponse(laid.sent)
        IN  /\ EncodeOrderExecResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp3 ==
    << [ value |-> [ sendingTime    |-> Placed(1, 8),
                     applSeqNum     |-> Placed(9, 8),
                     applSubId      |-> Placed(17, 4),
                     partitionId    |-> Placed(21, 2),
                     applResendFlag |-> Placed(23, 1),
                     applId         |-> Placed(24, 1),
                     lastFragment   |-> Placed(25, 1),
                     pad7           |-> Placed(26, 7) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp3 ==
    \A at \in DOMAIN LaidRbcHeaderComp3 :
        LET laid == LaidRbcHeaderComp3[at]
            read == DecodeRbcHeaderComp3(laid.sent)
        IN  /\ EncodeRbcHeaderComp3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Party Action Report laid out: what each field holds, and the bytes the model sends it as *)
LaidPartyActionReport ==
    << [ value |-> [ pad2                             |-> Placed(1, 2),
                     rbcHeaderComp                    |-> LaidRbcHeaderComp3[1].value,
                     transactTime                     |-> Placed(35, 8),
                     tradeDate                        |-> Placed(43, 4),
                     requestingPartyIdExecutingTrader |-> Placed(47, 4),
                     partyIdExecutingUnit             |-> Placed(51, 4),
                     partyIdExecutingTrader           |-> Placed(55, 4),
                     requestingPartyIdExecutingSystem |-> Placed(59, 4),
                     marketId                         |-> Placed(63, 2),
                     partyActionType                  |-> Placed(65, 1),
                     requestingPartyIdEnteringFirm    |-> Placed(66, 1) ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp3[1].sent \o Placed(35, 32) ] >>

(* Party Action Report writes every byte where the model places it, and reads it from there *)
LayoutPartyActionReport ==
    \A at \in DOMAIN LaidPartyActionReport :
        LET laid == LaidPartyActionReport[at]
            read == DecodePartyActionReport(laid.sent)
        IN  /\ EncodePartyActionReport(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp4 ==
    << [ value |-> [ sendingTime    |-> Placed(1, 8),
                     applSeqNum     |-> Placed(9, 8),
                     applSubId      |-> Placed(17, 4),
                     partitionId    |-> Placed(21, 2),
                     applResendFlag |-> Placed(23, 1),
                     applId         |-> Placed(24, 1),
                     lastFragment   |-> Placed(25, 1),
                     pad7           |-> Placed(26, 7) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp4 ==
    \A at \in DOMAIN LaidRbcHeaderComp4 :
        LET laid == LaidRbcHeaderComp4[at]
            read == DecodeRbcHeaderComp4(laid.sent)
        IN  /\ EncodeRbcHeaderComp4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Party Entitlements Update Report laid out: what each field holds, and the bytes the model sends it as *)
LaidPartyEntitlementsUpdateReport ==
    << [ value |-> [ pad2                             |-> Placed(1, 2),
                     rbcHeaderComp                    |-> LaidRbcHeaderComp4[1].value,
                     transactTime                     |-> Placed(35, 8),
                     tradeDate                        |-> Placed(43, 4),
                     partyDetailIdExecutingUnit       |-> Placed(47, 4),
                     requestingPartyIdExecutingSystem |-> Placed(51, 4),
                     marketId                         |-> Placed(55, 2),
                     listUpdateAction                 |-> Placed(57, 1),
                     requestingPartyEnteringFirm      |-> Placed(58, 9),
                     requestingPartyClearingFirm      |-> Placed(67, 9),
                     partyDetailStatus                |-> Placed(76, 1),
                     pad6                             |-> Placed(77, 6) ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp4[1].sent \o Placed(35, 48) ] >>

(* Party Entitlements Update Report writes every byte where the model places it, and reads it from there *)
LayoutPartyEntitlementsUpdateReport ==
    \A at \in DOMAIN LaidPartyEntitlementsUpdateReport :
        LET laid == LaidPartyEntitlementsUpdateReport[at]
            read == DecodePartyEntitlementsUpdateReport(laid.sent)
        IN  /\ EncodePartyEntitlementsUpdateReport(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderMeComp7 ==
    << [ value |-> [ trdRegTsTimeOut |-> Placed(1, 8),
                     notificationIn  |-> Placed(9, 8),
                     sendingTime     |-> Placed(17, 8),
                     applSubId       |-> Placed(25, 4),
                     partitionId     |-> Placed(29, 2),
                     applMsgId       |-> Placed(31, 16),
                     applId          |-> Placed(47, 1),
                     applResendFlag  |-> Placed(48, 1),
                     lastFragment    |-> Placed(49, 1),
                     pad7            |-> Placed(50, 7) ],
         sent  |-> Placed(1, 56) ] >>

(* Rbc Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderMeComp7 ==
    \A at \in DOMAIN LaidRbcHeaderMeComp7 :
        LET laid == LaidRbcHeaderMeComp7[at]
            read == DecodeRbcHeaderMeComp7(laid.sent)
        IN  /\ EncodeRbcHeaderMeComp7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Not Affected Securities Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNotAffectedSecuritiesGrpComp3 ==
    << [ value |-> [ notAffectedSecurityId |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Not Affected Securities Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutNotAffectedSecuritiesGrpComp3 ==
    \A at \in DOMAIN LaidNotAffectedSecuritiesGrpComp3 :
        LET laid == LaidNotAffectedSecuritiesGrpComp3[at]
            read == DecodeNotAffectedSecuritiesGrpComp3(laid.sent)
        IN  /\ EncodeNotAffectedSecuritiesGrpComp3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Activation Notification laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteActivationNotification ==
    << [ value |-> [ pad2                         |-> Placed(1, 2),
                     rbcHeaderMeComp              |-> LaidRbcHeaderMeComp7[1].value,
                     massActionReportId           |-> Placed(59, 8),
                     marketSegmentId              |-> Placed(67, 4),
                     partyIdEnteringTrader        |-> Placed(71, 4),
                     partyIdEnteringFirm          |-> Placed(77, 1),
                     productComplex               |-> Placed(78, 1),
                     massActionType               |-> Placed(79, 1),
                     massActionReason             |-> Placed(80, 1),
                     pad2v2                       |-> Placed(81, 2),
                     notAffectedSecuritiesGrpComp |-> <<LaidNotAffectedSecuritiesGrpComp3[1].value, LaidNotAffectedSecuritiesGrpComp3[1].value>> ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderMeComp7[1].sent \o Placed(59, 16) \o <<2, 0>> \o Placed(77, 6) \o LaidNotAffectedSecuritiesGrpComp3[1].sent \o LaidNotAffectedSecuritiesGrpComp3[1].sent ] >>

(* Quote Activation Notification writes every byte where the model places it, and reads it from there *)
LayoutQuoteActivationNotification ==
    \A at \in DOMAIN LaidQuoteActivationNotification :
        LET laid == LaidQuoteActivationNotification[at]
            read == DecodeQuoteActivationNotification(laid.sent)
        IN  /\ EncodeQuoteActivationNotification(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Nr Response Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNrResponseHeaderMeComp12 ==
    << [ value |-> [ requestTime     |-> Placed(1, 8),
                     requestOut      |-> Placed(9, 8),
                     trdRegTsTimeIn  |-> Placed(17, 8),
                     trdRegTsTimeOut |-> Placed(25, 8),
                     responseIn      |-> Placed(33, 8),
                     sendingTime     |-> Placed(41, 8),
                     msgSeqNum       |-> Placed(49, 4),
                     lastFragment    |-> Placed(53, 1),
                     pad3            |-> Placed(54, 3) ],
         sent  |-> Placed(1, 56) ] >>

(* Nr Response Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutNrResponseHeaderMeComp12 ==
    \A at \in DOMAIN LaidNrResponseHeaderMeComp12 :
        LET laid == LaidNrResponseHeaderMeComp12[at]
            read == DecodeNrResponseHeaderMeComp12(laid.sent)
        IN  /\ EncodeNrResponseHeaderMeComp12(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Not Affected Securities Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNotAffectedSecuritiesGrpComp4 ==
    << [ value |-> [ notAffectedSecurityId |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Not Affected Securities Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutNotAffectedSecuritiesGrpComp4 ==
    \A at \in DOMAIN LaidNotAffectedSecuritiesGrpComp4 :
        LET laid == LaidNotAffectedSecuritiesGrpComp4[at]
            read == DecodeNotAffectedSecuritiesGrpComp4(laid.sent)
        IN  /\ EncodeNotAffectedSecuritiesGrpComp4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Activation Response laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteActivationResponse ==
    << [ value |-> [ pad2                         |-> Placed(1, 2),
                     nrResponseHeaderMeComp       |-> LaidNrResponseHeaderMeComp12[1].value,
                     massActionReportId           |-> Placed(59, 8),
                     pad6                         |-> Placed(69, 6),
                     notAffectedSecuritiesGrpComp |-> <<LaidNotAffectedSecuritiesGrpComp4[1].value, LaidNotAffectedSecuritiesGrpComp4[1].value>> ],
         sent  |-> Placed(1, 2) \o LaidNrResponseHeaderMeComp12[1].sent \o Placed(59, 8) \o <<2, 0>> \o Placed(69, 6) \o LaidNotAffectedSecuritiesGrpComp4[1].sent \o LaidNotAffectedSecuritiesGrpComp4[1].sent ] >>

(* Quote Activation Response writes every byte where the model places it, and reads it from there *)
LayoutQuoteActivationResponse ==
    \A at \in DOMAIN LaidQuoteActivationResponse :
        LET laid == LaidQuoteActivationResponse[at]
            read == DecodeQuoteActivationResponse(laid.sent)
        IN  /\ EncodeQuoteActivationResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderMeComp8 ==
    << [ value |-> [ trdRegTsTimeOut |-> Placed(1, 8),
                     notificationIn  |-> Placed(9, 8),
                     sendingTime     |-> Placed(17, 8),
                     applSubId       |-> Placed(25, 4),
                     partitionId     |-> Placed(29, 2),
                     applMsgId       |-> Placed(31, 16),
                     applId          |-> Placed(47, 1),
                     applResendFlag  |-> Placed(48, 1),
                     lastFragment    |-> Placed(49, 1),
                     pad7            |-> Placed(50, 7) ],
         sent  |-> Placed(1, 56) ] >>

(* Rbc Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderMeComp8 ==
    \A at \in DOMAIN LaidRbcHeaderMeComp8 :
        LET laid == LaidRbcHeaderMeComp8[at]
            read == DecodeRbcHeaderMeComp8(laid.sent)
        IN  /\ EncodeRbcHeaderMeComp8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Event Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteEventGrpComp ==
    << [ value |-> [ securityId             |-> Placed(1, 8),
                     quoteEventPx           |-> Placed(9, 8),
                     quoteMsgId             |-> Placed(17, 8),
                     quoteEventMatchId      |-> Placed(25, 4),
                     quoteEventExecId       |-> Placed(29, 4),
                     quoteEventQty          |-> Placed(33, 4),
                     quoteEventType         |-> Placed(37, 1),
                     quoteEventSide         |-> Placed(38, 1),
                     quoteEventLiquidityInd |-> Placed(39, 1),
                     quoteEventReason       |-> Placed(40, 1) ],
         sent  |-> Placed(1, 40) ] >>

(* Quote Event Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutQuoteEventGrpComp ==
    \A at \in DOMAIN LaidQuoteEventGrpComp :
        LET laid == LaidQuoteEventGrpComp[at]
            read == DecodeQuoteEventGrpComp(laid.sent)
        IN  /\ EncodeQuoteEventGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Leg Exec Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteLegExecGrpComp ==
    << [ value |-> [ legSecurityId      |-> Placed(1, 8),
                     legLastPx          |-> Placed(9, 8),
                     legLastQty         |-> Placed(17, 4),
                     legExecId          |-> Placed(21, 4),
                     legSide            |-> Placed(25, 1),
                     noQuoteEventsIndex |-> Placed(26, 1),
                     pad6               |-> Placed(27, 6) ],
         sent  |-> Placed(1, 32) ] >>

(* Quote Leg Exec Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutQuoteLegExecGrpComp ==
    \A at \in DOMAIN LaidQuoteLegExecGrpComp :
        LET laid == LaidQuoteLegExecGrpComp[at]
            read == DecodeQuoteLegExecGrpComp(laid.sent)
        IN  /\ EncodeQuoteLegExecGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Execution Report laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteExecutionReport ==
    << [ value |-> [ pad2                |-> Placed(1, 2),
                     rbcHeaderMeComp     |-> LaidRbcHeaderMeComp8[1].value,
                     execId              |-> Placed(59, 8),
                     marketSegmentId     |-> Placed(67, 4),
                     pad1                |-> Placed(74, 1),
                     quoteEventGrpComp   |-> <<LaidQuoteEventGrpComp[1].value, LaidQuoteEventGrpComp[1].value>>,
                     quoteLegExecGrpComp |-> <<LaidQuoteLegExecGrpComp[1].value, LaidQuoteLegExecGrpComp[1].value>> ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderMeComp8[1].sent \o Placed(59, 12) \o <<2, 0, 2>> \o Placed(74, 1) \o LaidQuoteEventGrpComp[1].sent \o LaidQuoteEventGrpComp[1].sent \o LaidQuoteLegExecGrpComp[1].sent \o LaidQuoteLegExecGrpComp[1].sent ] >>

(* Quote Execution Report writes every byte where the model places it, and reads it from there *)
LayoutQuoteExecutionReport ==
    \A at \in DOMAIN LaidQuoteExecutionReport :
        LET laid == LaidQuoteExecutionReport[at]
            read == DecodeQuoteExecutionReport(laid.sent)
        IN  /\ EncodeQuoteExecutionReport(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Nr Response Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNrResponseHeaderMeComp13 ==
    << [ value |-> [ requestTime     |-> Placed(1, 8),
                     requestOut      |-> Placed(9, 8),
                     trdRegTsTimeIn  |-> Placed(17, 8),
                     trdRegTsTimeOut |-> Placed(25, 8),
                     responseIn      |-> Placed(33, 8),
                     sendingTime     |-> Placed(41, 8),
                     msgSeqNum       |-> Placed(49, 4),
                     lastFragment    |-> Placed(53, 1),
                     pad3            |-> Placed(54, 3) ],
         sent  |-> Placed(1, 56) ] >>

(* Nr Response Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutNrResponseHeaderMeComp13 ==
    \A at \in DOMAIN LaidNrResponseHeaderMeComp13 :
        LET laid == LaidNrResponseHeaderMeComp13[at]
            read == DecodeNrResponseHeaderMeComp13(laid.sent)
        IN  /\ EncodeNrResponseHeaderMeComp13(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rfq Response laid out: what each field holds, and the bytes the model sends it as *)
LaidRfqResponse ==
    << [ value |-> [ pad2                   |-> Placed(1, 2),
                     nrResponseHeaderMeComp |-> LaidNrResponseHeaderMeComp13[1].value,
                     execId                 |-> Placed(59, 8) ],
         sent  |-> Placed(1, 2) \o LaidNrResponseHeaderMeComp13[1].sent \o Placed(59, 8) ] >>

(* Rfq Response writes every byte where the model places it, and reads it from there *)
LayoutRfqResponse ==
    \A at \in DOMAIN LaidRfqResponse :
        LET laid == LaidRfqResponse[at]
            read == DecodeRfqResponse(laid.sent)
        IN  /\ EncodeRfqResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Nr Response Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNrResponseHeaderMeComp14 ==
    << [ value |-> [ requestTime     |-> Placed(1, 8),
                     requestOut      |-> Placed(9, 8),
                     trdRegTsTimeIn  |-> Placed(17, 8),
                     trdRegTsTimeOut |-> Placed(25, 8),
                     responseIn      |-> Placed(33, 8),
                     sendingTime     |-> Placed(41, 8),
                     msgSeqNum       |-> Placed(49, 4),
                     lastFragment    |-> Placed(53, 1),
                     pad3            |-> Placed(54, 3) ],
         sent  |-> Placed(1, 56) ] >>

(* Nr Response Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutNrResponseHeaderMeComp14 ==
    \A at \in DOMAIN LaidNrResponseHeaderMeComp14 :
        LET laid == LaidNrResponseHeaderMeComp14[at]
            read == DecodeNrResponseHeaderMeComp14(laid.sent)
        IN  /\ EncodeNrResponseHeaderMeComp14(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reject laid out: what each field holds, and the bytes the model sends it as *)
LaidReject ==
    << [ value |-> [ pad2                   |-> Placed(1, 2),
                     nrResponseHeaderMeComp |-> LaidNrResponseHeaderMeComp14[1].value,
                     sessionRejectReason    |-> Placed(59, 4),
                     sessionStatus          |-> Placed(65, 1),
                     pad1                   |-> Placed(66, 1),
                     varText                |-> Placed(67, 3),
                     alignmentPadding       |-> Placed(70, 3) ],
         sent  |-> Placed(1, 2) \o LaidNrResponseHeaderMeComp14[1].sent \o Placed(59, 4) \o <<3, 0>> \o Placed(65, 8) ] >>

(* Reject writes every byte where the model places it, and reads it from there *)
LayoutReject ==
    \A at \in DOMAIN LaidReject :
        LET laid == LaidReject[at]
            read == DecodeReject(laid.sent)
        IN  /\ EncodeReject(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderComp7 ==
    << [ value |-> [ requestTime |-> Placed(1, 8),
                     sendingTime |-> Placed(9, 8),
                     msgSeqNum   |-> Placed(17, 4),
                     pad4        |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Response Header Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderComp7 ==
    \A at \in DOMAIN LaidResponseHeaderComp7 :
        LET laid == LaidResponseHeaderComp7[at]
            read == DecodeResponseHeaderComp7(laid.sent)
        IN  /\ EncodeResponseHeaderComp7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmit Me Message Response laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmitMeMessageResponse ==
    << [ value |-> [ pad2                  |-> Placed(1, 2),
                     responseHeaderComp    |-> LaidResponseHeaderComp7[1].value,
                     applTotalMessageCount |-> Placed(27, 2),
                     applEndMsgId          |-> Placed(29, 16),
                     refApplLastMsgId      |-> Placed(45, 16),
                     pad6                  |-> Placed(61, 6) ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderComp7[1].sent \o Placed(27, 40) ] >>

(* Retransmit Me Message Response writes every byte where the model places it, and reads it from there *)
LayoutRetransmitMeMessageResponse ==
    \A at \in DOMAIN LaidRetransmitMeMessageResponse :
        LET laid == LaidRetransmitMeMessageResponse[at]
            read == DecodeRetransmitMeMessageResponse(laid.sent)
        IN  /\ EncodeRetransmitMeMessageResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderComp8 ==
    << [ value |-> [ requestTime |-> Placed(1, 8),
                     sendingTime |-> Placed(9, 8),
                     msgSeqNum   |-> Placed(17, 4),
                     pad4        |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Response Header Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderComp8 ==
    \A at \in DOMAIN LaidResponseHeaderComp8 :
        LET laid == LaidResponseHeaderComp8[at]
            read == DecodeResponseHeaderComp8(laid.sent)
        IN  /\ EncodeResponseHeaderComp8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmit Response laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmitResponse ==
    << [ value |-> [ pad2                  |-> Placed(1, 2),
                     responseHeaderComp    |-> LaidResponseHeaderComp8[1].value,
                     applEndSeqNum         |-> Placed(27, 8),
                     refApplLastSeqNum     |-> Placed(35, 8),
                     applTotalMessageCount |-> Placed(43, 2),
                     pad6                  |-> Placed(45, 6) ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderComp8[1].sent \o Placed(27, 24) ] >>

(* Retransmit Response writes every byte where the model places it, and reads it from there *)
LayoutRetransmitResponse ==
    \A at \in DOMAIN LaidRetransmitResponse :
        LET laid == LaidRetransmitResponse[at]
            read == DecodeRetransmitResponse(laid.sent)
        IN  /\ EncodeRetransmitResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp5 ==
    << [ value |-> [ sendingTime    |-> Placed(1, 8),
                     applSeqNum     |-> Placed(9, 8),
                     applSubId      |-> Placed(17, 4),
                     partitionId    |-> Placed(21, 2),
                     applResendFlag |-> Placed(23, 1),
                     applId         |-> Placed(24, 1),
                     lastFragment   |-> Placed(25, 1),
                     pad7           |-> Placed(26, 7) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp5 ==
    \A at \in DOMAIN LaidRbcHeaderComp5 :
        LET laid == LaidRbcHeaderComp5[at]
            read == DecodeRbcHeaderComp5(laid.sent)
        IN  /\ EncodeRbcHeaderComp5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Risk Notification Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidRiskNotificationBroadcast ==
    << [ value |-> [ pad2                             |-> Placed(1, 2),
                     rbcHeaderComp                    |-> LaidRbcHeaderComp5[1].value,
                     transactTime                     |-> Placed(35, 8),
                     tradeDate                        |-> Placed(43, 4),
                     partyDetailIdExecutingUnit       |-> Placed(47, 4),
                     requestingPartyIdExecutingSystem |-> Placed(51, 4),
                     marketId                         |-> Placed(55, 2),
                     listUpdateAction                 |-> Placed(57, 1),
                     riskLimitAction                  |-> Placed(58, 1),
                     requestingPartyEnteringFirm      |-> Placed(59, 9),
                     requestingPartyClearingFirm      |-> Placed(68, 9),
                     pad6                             |-> Placed(77, 6) ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp5[1].sent \o Placed(35, 48) ] >>

(* Risk Notification Broadcast writes every byte where the model places it, and reads it from there *)
LayoutRiskNotificationBroadcast ==
    \A at \in DOMAIN LaidRiskNotificationBroadcast :
        LET laid == LaidRiskNotificationBroadcast[at]
            read == DecodeRiskNotificationBroadcast(laid.sent)
        IN  /\ EncodeRiskNotificationBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Nrbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNrbcHeaderComp ==
    << [ value |-> [ sendingTime  |-> Placed(1, 8),
                     applSubId    |-> Placed(9, 4),
                     applId       |-> Placed(13, 1),
                     lastFragment |-> Placed(14, 1),
                     pad2         |-> Placed(15, 2) ],
         sent  |-> Placed(1, 16) ] >>

(* Nrbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutNrbcHeaderComp ==
    \A at \in DOMAIN LaidNrbcHeaderComp :
        LET laid == LaidNrbcHeaderComp[at]
            read == DecodeNrbcHeaderComp(laid.sent)
        IN  /\ EncodeNrbcHeaderComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Service Availability Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidServiceAvailabilityBroadcast ==
    << [ value |-> [ pad2                       |-> Placed(1, 2),
                     nrbcHeaderComp             |-> LaidNrbcHeaderComp[1].value,
                     matchingEngineTradeDate    |-> Placed(19, 4),
                     tradeManagerTradeDate      |-> Placed(23, 4),
                     applSeqTradeDate           |-> Placed(27, 4),
                     t7EntryServiceTradeDate    |-> Placed(31, 4),
                     t7EntryServiceRtmTradeDate |-> Placed(35, 4),
                     partitionId                |-> Placed(39, 2),
                     matchingEngineStatus       |-> Placed(41, 1),
                     tradeManagerStatus         |-> Placed(42, 1),
                     applSeqStatus              |-> Placed(43, 1),
                     t7EntryServiceStatus       |-> Placed(44, 1),
                     t7EntryServiceRtmStatus    |-> Placed(45, 1),
                     pad5                       |-> Placed(46, 5) ],
         sent  |-> Placed(1, 2) \o LaidNrbcHeaderComp[1].sent \o Placed(19, 32) ] >>

(* Service Availability Broadcast writes every byte where the model places it, and reads it from there *)
LayoutServiceAvailabilityBroadcast ==
    \A at \in DOMAIN LaidServiceAvailabilityBroadcast :
        LET laid == LaidServiceAvailabilityBroadcast[at]
            read == DecodeServiceAvailabilityBroadcast(laid.sent)
        IN  /\ EncodeServiceAvailabilityBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderComp9 ==
    << [ value |-> [ requestTime |-> Placed(1, 8),
                     sendingTime |-> Placed(9, 8),
                     msgSeqNum   |-> Placed(17, 4),
                     pad4        |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Response Header Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderComp9 ==
    \A at \in DOMAIN LaidResponseHeaderComp9 :
        LET laid == LaidResponseHeaderComp9[at]
            read == DecodeResponseHeaderComp9(laid.sent)
        IN  /\ EncodeResponseHeaderComp9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Subscribe Response laid out: what each field holds, and the bytes the model sends it as *)
LaidSubscribeResponse ==
    << [ value |-> [ pad2               |-> Placed(1, 2),
                     responseHeaderComp |-> LaidResponseHeaderComp9[1].value,
                     applSubId          |-> Placed(27, 4),
                     pad4               |-> Placed(31, 4) ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderComp9[1].sent \o Placed(27, 8) ] >>

(* Subscribe Response writes every byte where the model places it, and reads it from there *)
LayoutSubscribeResponse ==
    \A at \in DOMAIN LaidSubscribeResponse :
        LET laid == LaidSubscribeResponse[at]
            read == DecodeSubscribeResponse(laid.sent)
        IN  /\ EncodeSubscribeResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp6 ==
    << [ value |-> [ sendingTime    |-> Placed(1, 8),
                     applSeqNum     |-> Placed(9, 8),
                     applSubId      |-> Placed(17, 4),
                     partitionId    |-> Placed(21, 2),
                     applResendFlag |-> Placed(23, 1),
                     applId         |-> Placed(24, 1),
                     lastFragment   |-> Placed(25, 1),
                     pad7           |-> Placed(26, 7) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp6 ==
    \A at \in DOMAIN LaidRbcHeaderComp6 :
        LET laid == LaidRbcHeaderComp6[at]
            read == DecodeRbcHeaderComp6(laid.sent)
        IN  /\ EncodeRbcHeaderComp6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Event Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentEventGrpComp ==
    << [ value |-> [ eventDate |-> Placed(1, 4),
                     eventType |-> Placed(5, 1),
                     pad3      |-> Placed(6, 3) ],
         sent  |-> Placed(1, 8) ] >>

(* Instrument Event Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutInstrumentEventGrpComp ==
    \A at \in DOMAIN LaidInstrumentEventGrpComp :
        LET laid == LaidInstrumentEventGrpComp[at]
            read == DecodeInstrumentEventGrpComp(laid.sent)
        IN  /\ EncodeInstrumentEventGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Attribute Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentAttributeGrpComp ==
    << [ value |-> [ instrAttribType  |-> Placed(1, 1),
                     instrAttribValue |-> Placed(2, 32),
                     pad7             |-> Placed(34, 7) ],
         sent  |-> Placed(1, 40) ] >>

(* Instrument Attribute Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutInstrumentAttributeGrpComp ==
    \A at \in DOMAIN LaidInstrumentAttributeGrpComp :
        LET laid == LaidInstrumentAttributeGrpComp[at]
            read == DecodeInstrumentAttributeGrpComp(laid.sent)
        IN  /\ EncodeInstrumentAttributeGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Underlying Stip Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidUnderlyingStipGrpComp ==
    << [ value |-> [ underlyingStipValue |-> Placed(1, 32),
                     underlyingStipType  |-> Placed(33, 7),
                     pad1                |-> Placed(40, 1) ],
         sent  |-> Placed(1, 40) ] >>

(* Underlying Stip Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutUnderlyingStipGrpComp ==
    \A at \in DOMAIN LaidUnderlyingStipGrpComp :
        LET laid == LaidUnderlyingStipGrpComp[at]
            read == DecodeUnderlyingStipGrpComp(laid.sent)
        IN  /\ EncodeUnderlyingStipGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Tes Approve Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidTesApproveBroadcast ==
    LET first ==
            [ pad2                        |-> Placed(1, 2),
              rbcHeaderComp               |-> LaidRbcHeaderComp6[1].value,
              securityId                  |-> Placed(35, 8),
              lastPx                      |-> Placed(43, 8),
              transactTime                |-> Placed(51, 8),
              underlyingPx                |-> Placed(59, 8),
              underlyingQty               |-> Placed(67, 8),
              transBkdTime                |-> Placed(75, 8),
              relatedClosePrice           |-> Placed(83, 8),
              marketSegmentId             |-> Placed(91, 4),
              packageId                   |-> Placed(95, 4),
              tesExecId                   |-> Placed(99, 4),
              allocQty                    |-> Placed(103, 4),
              allocId                     |-> Placed(107, 4),
              underlyingSettlementDate    |-> Placed(111, 4),
              underlyingMaturityDate      |-> Placed(115, 4),
              relatedTradeId              |-> Placed(119, 4),
              relatedMarketSegmentId      |-> Placed(123, 4),
              relatedTradeQuantity        |-> Placed(127, 4),
              trdType                     |-> Placed(131, 2),
              side                        |-> Placed(133, 1),
              tradePublishIndicator       |-> Placed(134, 1),
              productComplex              |-> Placed(135, 1),
              tradeReportType             |-> Placed(136, 1),
              tradingCapacity             |-> Placed(137, 1),
              partyIdSettlementLocation   |-> Placed(138, 1),
              tradeAllocStatus            |-> Placed(139, 1),
              hedgeType                   |-> Placed(140, 1),
              messageEventSource          |-> Placed(144, 1),
              tradeReportId               |-> Placed(145, 20),
              partyExecutingFirm          |-> Placed(165, 5),
              partyExecutingTrader        |-> Placed(170, 6),
              partyIdEnteringFirm         |-> Placed(176, 1),
              partyEnteringTrader         |-> Placed(177, 6),
              positionEffect              |-> Placed(183, 1),
              rootPartyExecutingFirm      |-> Placed(184, 5),
              rootPartyExecutingTrader    |-> Placed(189, 6),
              freeText1                   |-> Placed(195, 12),
              freeText2                   |-> Placed(207, 12),
              freeText3                   |-> Placed(219, 12),
              partyIdTakeUpTradingFirm    |-> Placed(231, 5),
              account                     |-> Placed(236, 2),
              partyIdPositionAccount      |-> Placed(238, 32),
              partyIdOrderOriginationFirm |-> Placed(270, 7),
              partyIdBeneficiary          |-> Placed(277, 9),
              partyIdLocationId           |-> Placed(286, 2),
              custOrderHandlingInst       |-> Placed(288, 1),
              complianceText              |-> Placed(289, 20),
              underlyingSecurityId        |-> Placed(309, 12),
              underlyingSecurityDesc      |-> Placed(321, 30),
              underlyingCurrency          |-> Placed(351, 3),
              underlyingIssuer            |-> Placed(354, 30),
              pad3                        |-> Placed(384, 3),
              instrumentEventGrpComp      |-> <<LaidInstrumentEventGrpComp[1].value, LaidInstrumentEventGrpComp[1].value>>,
              instrumentAttributeGrpComp  |-> <<LaidInstrumentAttributeGrpComp[1].value, LaidInstrumentAttributeGrpComp[1].value>>,
              underlyingStipGrpComp       |-> <<LaidUnderlyingStipGrpComp[1].value, LaidUnderlyingStipGrpComp[1].value>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp6[1].sent \o Placed(35, 106) \o <<2, 2, 2>> \o Placed(144, 243) \o LaidInstrumentEventGrpComp[1].sent \o LaidInstrumentEventGrpComp[1].sent \o LaidInstrumentAttributeGrpComp[1].sent \o LaidInstrumentAttributeGrpComp[1].sent \o LaidUnderlyingStipGrpComp[1].sent \o LaidUnderlyingStipGrpComp[1].sent ],
       [ value |-> [first EXCEPT !.pad2 = Paged(1, 2), !.securityId = Paged(35, 8), !.lastPx = Paged(43, 8), !.transactTime = Paged(51, 8), !.underlyingPx = Paged(59, 8), !.underlyingQty = Paged(67, 8), !.transBkdTime = Paged(75, 8), !.relatedClosePrice = Paged(83, 8), !.marketSegmentId = Paged(91, 4), !.packageId = Paged(95, 4), !.tesExecId = Paged(99, 4), !.allocQty = Paged(103, 4), !.allocId = Paged(107, 4), !.underlyingSettlementDate = Paged(111, 4), !.underlyingMaturityDate = Paged(115, 4), !.relatedTradeId = Paged(119, 4), !.relatedMarketSegmentId = Paged(123, 4), !.relatedTradeQuantity = Paged(127, 4), !.trdType = Paged(131, 2), !.side = Paged(133, 1), !.tradePublishIndicator = Paged(134, 1), !.productComplex = Paged(135, 1), !.tradeReportType = Paged(136, 1), !.tradingCapacity = Paged(137, 1), !.partyIdSettlementLocation = Paged(138, 1), !.tradeAllocStatus = Paged(139, 1), !.hedgeType = Paged(140, 1), !.messageEventSource = Paged(144, 1), !.tradeReportId = Paged(145, 20), !.partyExecutingFirm = Paged(165, 5), !.partyExecutingTrader = Paged(170, 6), !.partyIdEnteringFirm = Paged(176, 1), !.partyEnteringTrader = Paged(177, 6), !.positionEffect = Paged(183, 1), !.rootPartyExecutingFirm = Paged(184, 5), !.rootPartyExecutingTrader = Paged(189, 6), !.freeText1 = Paged(195, 12), !.freeText2 = Paged(207, 12), !.freeText3 = Paged(219, 12), !.partyIdTakeUpTradingFirm = Paged(231, 5), !.account = Paged(236, 2), !.partyIdPositionAccount = Paged(238, 32), !.partyIdOrderOriginationFirm = Paged(270, 7), !.partyIdBeneficiary = Paged(277, 9), !.partyIdLocationId = Paged(286, 2), !.custOrderHandlingInst = Paged(288, 1), !.complianceText = Paged(289, 20), !.underlyingSecurityId = Paged(309, 12), !.underlyingSecurityDesc = Paged(321, 30), !.underlyingCurrency = Paged(351, 3), !.underlyingIssuer = Paged(354, 30), !.pad3 = Paged(384, 3)],
         sent  |-> Paged(1, 2) \o LaidRbcHeaderComp6[1].sent \o Paged(35, 106) \o <<2, 2, 2>> \o Paged(144, 243) \o LaidInstrumentEventGrpComp[1].sent \o LaidInstrumentEventGrpComp[1].sent \o LaidInstrumentAttributeGrpComp[1].sent \o LaidInstrumentAttributeGrpComp[1].sent \o LaidUnderlyingStipGrpComp[1].sent \o LaidUnderlyingStipGrpComp[1].sent ] >>

(* Tes Approve Broadcast writes every byte where the model places it, and reads it from there *)
LayoutTesApproveBroadcast ==
    \A at \in DOMAIN LaidTesApproveBroadcast :
        LET laid == LaidTesApproveBroadcast[at]
            read == DecodeTesApproveBroadcast(laid.sent)
        IN  /\ EncodeTesApproveBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp7 ==
    << [ value |-> [ sendingTime    |-> Placed(1, 8),
                     applSeqNum     |-> Placed(9, 8),
                     applSubId      |-> Placed(17, 4),
                     partitionId    |-> Placed(21, 2),
                     applResendFlag |-> Placed(23, 1),
                     applId         |-> Placed(24, 1),
                     lastFragment   |-> Placed(25, 1),
                     pad7           |-> Placed(26, 7) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp7 ==
    \A at \in DOMAIN LaidRbcHeaderComp7 :
        LET laid == LaidRbcHeaderComp7[at]
            read == DecodeRbcHeaderComp7(laid.sent)
        IN  /\ EncodeRbcHeaderComp7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Side Alloc Grp Bc Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidSideAllocGrpBcComp ==
    << [ value |-> [ individualAllocId    |-> Placed(1, 4),
                     allocQty             |-> Placed(5, 4),
                     partyExecutingFirm   |-> Placed(9, 5),
                     partyExecutingTrader |-> Placed(14, 6),
                     side                 |-> Placed(20, 1),
                     tradeAllocStatus     |-> Placed(21, 1),
                     pad3                 |-> Placed(22, 3) ],
         sent  |-> Placed(1, 24) ] >>

(* Side Alloc Grp Bc Comp writes every byte where the model places it, and reads it from there *)
LayoutSideAllocGrpBcComp ==
    \A at \in DOMAIN LaidSideAllocGrpBcComp :
        LET laid == LaidSideAllocGrpBcComp[at]
            read == DecodeSideAllocGrpBcComp(laid.sent)
        IN  /\ EncodeSideAllocGrpBcComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Event Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentEventGrpComp2 ==
    << [ value |-> [ eventDate |-> Placed(1, 4),
                     eventType |-> Placed(5, 1),
                     pad3      |-> Placed(6, 3) ],
         sent  |-> Placed(1, 8) ] >>

(* Instrument Event Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutInstrumentEventGrpComp2 ==
    \A at \in DOMAIN LaidInstrumentEventGrpComp2 :
        LET laid == LaidInstrumentEventGrpComp2[at]
            read == DecodeInstrumentEventGrpComp2(laid.sent)
        IN  /\ EncodeInstrumentEventGrpComp2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Attribute Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentAttributeGrpComp2 ==
    << [ value |-> [ instrAttribType  |-> Placed(1, 1),
                     instrAttribValue |-> Placed(2, 32),
                     pad7             |-> Placed(34, 7) ],
         sent  |-> Placed(1, 40) ] >>

(* Instrument Attribute Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutInstrumentAttributeGrpComp2 ==
    \A at \in DOMAIN LaidInstrumentAttributeGrpComp2 :
        LET laid == LaidInstrumentAttributeGrpComp2[at]
            read == DecodeInstrumentAttributeGrpComp2(laid.sent)
        IN  /\ EncodeInstrumentAttributeGrpComp2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Underlying Stip Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidUnderlyingStipGrpComp2 ==
    << [ value |-> [ underlyingStipValue |-> Placed(1, 32),
                     underlyingStipType  |-> Placed(33, 7),
                     pad1                |-> Placed(40, 1) ],
         sent  |-> Placed(1, 40) ] >>

(* Underlying Stip Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutUnderlyingStipGrpComp2 ==
    \A at \in DOMAIN LaidUnderlyingStipGrpComp2 :
        LET laid == LaidUnderlyingStipGrpComp2[at]
            read == DecodeUnderlyingStipGrpComp2(laid.sent)
        IN  /\ EncodeUnderlyingStipGrpComp2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Tes Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidTesBroadcast ==
    LET first ==
            [ pad2                       |-> Placed(1, 2),
              rbcHeaderComp              |-> LaidRbcHeaderComp7[1].value,
              securityId                 |-> Placed(35, 8),
              lastPx                     |-> Placed(43, 8),
              transactTime               |-> Placed(51, 8),
              underlyingPx               |-> Placed(59, 8),
              underlyingQty              |-> Placed(67, 8),
              transBkdTime               |-> Placed(75, 8),
              relatedClosePrice          |-> Placed(83, 8),
              marketSegmentId            |-> Placed(91, 4),
              packageId                  |-> Placed(95, 4),
              tesExecId                  |-> Placed(99, 4),
              underlyingSettlementDate   |-> Placed(103, 4),
              underlyingMaturityDate     |-> Placed(107, 4),
              relatedTradeId             |-> Placed(111, 4),
              relatedMarketSegmentId     |-> Placed(115, 4),
              relatedTradeQuantity       |-> Placed(119, 4),
              trdType                    |-> Placed(123, 2),
              tradeReportType            |-> Placed(125, 1),
              productComplex             |-> Placed(126, 1),
              tradePublishIndicator      |-> Placed(127, 1),
              partyIdSettlementLocation  |-> Placed(132, 1),
              hedgeType                  |-> Placed(133, 1),
              messageEventSource         |-> Placed(134, 1),
              tradeReportText            |-> Placed(135, 20),
              tradeReportId              |-> Placed(155, 20),
              rootPartyExecutingFirm     |-> Placed(175, 5),
              rootPartyExecutingTrader   |-> Placed(180, 6),
              underlyingSecurityId       |-> Placed(186, 12),
              underlyingSecurityDesc     |-> Placed(198, 30),
              underlyingCurrency         |-> Placed(228, 3),
              underlyingIssuer           |-> Placed(231, 30),
              pad6                       |-> Placed(261, 6),
              sideAllocGrpBcComp         |-> <<LaidSideAllocGrpBcComp[1].value, LaidSideAllocGrpBcComp[1].value>>,
              instrumentEventGrpComp     |-> <<LaidInstrumentEventGrpComp2[1].value, LaidInstrumentEventGrpComp2[1].value>>,
              instrumentAttributeGrpComp |-> <<LaidInstrumentAttributeGrpComp2[1].value, LaidInstrumentAttributeGrpComp2[1].value>>,
              underlyingStipGrpComp      |-> <<LaidUnderlyingStipGrpComp2[1].value, LaidUnderlyingStipGrpComp2[1].value>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp7[1].sent \o Placed(35, 93) \o <<2, 2, 2, 2>> \o Placed(132, 135) \o LaidSideAllocGrpBcComp[1].sent \o LaidSideAllocGrpBcComp[1].sent \o LaidInstrumentEventGrpComp2[1].sent \o LaidInstrumentEventGrpComp2[1].sent \o LaidInstrumentAttributeGrpComp2[1].sent \o LaidInstrumentAttributeGrpComp2[1].sent \o LaidUnderlyingStipGrpComp2[1].sent \o LaidUnderlyingStipGrpComp2[1].sent ],
       [ value |-> [first EXCEPT !.pad2 = Paged(1, 2), !.securityId = Paged(35, 8), !.lastPx = Paged(43, 8), !.transactTime = Paged(51, 8), !.underlyingPx = Paged(59, 8), !.underlyingQty = Paged(67, 8), !.transBkdTime = Paged(75, 8), !.relatedClosePrice = Paged(83, 8), !.marketSegmentId = Paged(91, 4), !.packageId = Paged(95, 4), !.tesExecId = Paged(99, 4), !.underlyingSettlementDate = Paged(103, 4), !.underlyingMaturityDate = Paged(107, 4), !.relatedTradeId = Paged(111, 4), !.relatedMarketSegmentId = Paged(115, 4), !.relatedTradeQuantity = Paged(119, 4), !.trdType = Paged(123, 2), !.tradeReportType = Paged(125, 1), !.productComplex = Paged(126, 1), !.tradePublishIndicator = Paged(127, 1), !.partyIdSettlementLocation = Paged(132, 1), !.hedgeType = Paged(133, 1), !.messageEventSource = Paged(134, 1), !.tradeReportText = Paged(135, 20), !.tradeReportId = Paged(155, 20), !.rootPartyExecutingFirm = Paged(175, 5), !.rootPartyExecutingTrader = Paged(180, 6), !.underlyingSecurityId = Paged(186, 12), !.underlyingSecurityDesc = Paged(198, 30), !.underlyingCurrency = Paged(228, 3), !.underlyingIssuer = Paged(231, 30), !.pad6 = Paged(261, 6)],
         sent  |-> Paged(1, 2) \o LaidRbcHeaderComp7[1].sent \o Paged(35, 93) \o <<2, 2, 2, 2>> \o Paged(132, 135) \o LaidSideAllocGrpBcComp[1].sent \o LaidSideAllocGrpBcComp[1].sent \o LaidInstrumentEventGrpComp2[1].sent \o LaidInstrumentEventGrpComp2[1].sent \o LaidInstrumentAttributeGrpComp2[1].sent \o LaidInstrumentAttributeGrpComp2[1].sent \o LaidUnderlyingStipGrpComp2[1].sent \o LaidUnderlyingStipGrpComp2[1].sent ] >>

(* Tes Broadcast writes every byte where the model places it, and reads it from there *)
LayoutTesBroadcast ==
    \A at \in DOMAIN LaidTesBroadcast :
        LET laid == LaidTesBroadcast[at]
            read == DecodeTesBroadcast(laid.sent)
        IN  /\ EncodeTesBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp8 ==
    << [ value |-> [ sendingTime    |-> Placed(1, 8),
                     applSeqNum     |-> Placed(9, 8),
                     applSubId      |-> Placed(17, 4),
                     partitionId    |-> Placed(21, 2),
                     applResendFlag |-> Placed(23, 1),
                     applId         |-> Placed(24, 1),
                     lastFragment   |-> Placed(25, 1),
                     pad7           |-> Placed(26, 7) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp8 ==
    \A at \in DOMAIN LaidRbcHeaderComp8 :
        LET laid == LaidRbcHeaderComp8[at]
            read == DecodeRbcHeaderComp8(laid.sent)
        IN  /\ EncodeRbcHeaderComp8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Tes Delete Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidTesDeleteBroadcast ==
    << [ value |-> [ pad2               |-> Placed(1, 2),
                     rbcHeaderComp      |-> LaidRbcHeaderComp8[1].value,
                     transactTime       |-> Placed(35, 8),
                     marketSegmentId    |-> Placed(43, 4),
                     packageId          |-> Placed(47, 4),
                     tesExecId          |-> Placed(51, 4),
                     trdType            |-> Placed(55, 2),
                     deleteReason       |-> Placed(57, 1),
                     tradeReportType    |-> Placed(58, 1),
                     messageEventSource |-> Placed(59, 1),
                     tradeReportId      |-> Placed(60, 20),
                     pad3               |-> Placed(80, 3) ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp8[1].sent \o Placed(35, 48) ] >>

(* Tes Delete Broadcast writes every byte where the model places it, and reads it from there *)
LayoutTesDeleteBroadcast ==
    \A at \in DOMAIN LaidTesDeleteBroadcast :
        LET laid == LaidTesDeleteBroadcast[at]
            read == DecodeTesDeleteBroadcast(laid.sent)
        IN  /\ EncodeTesDeleteBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp9 ==
    << [ value |-> [ sendingTime    |-> Placed(1, 8),
                     applSeqNum     |-> Placed(9, 8),
                     applSubId      |-> Placed(17, 4),
                     partitionId    |-> Placed(21, 2),
                     applResendFlag |-> Placed(23, 1),
                     applId         |-> Placed(24, 1),
                     lastFragment   |-> Placed(25, 1),
                     pad7           |-> Placed(26, 7) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp9 ==
    \A at \in DOMAIN LaidRbcHeaderComp9 :
        LET laid == LaidRbcHeaderComp9[at]
            read == DecodeRbcHeaderComp9(laid.sent)
        IN  /\ EncodeRbcHeaderComp9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Tes Execution Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidTesExecutionBroadcast ==
    << [ value |-> [ pad2               |-> Placed(1, 2),
                     rbcHeaderComp      |-> LaidRbcHeaderComp9[1].value,
                     transactTime       |-> Placed(35, 8),
                     marketSegmentId    |-> Placed(43, 4),
                     packageId          |-> Placed(47, 4),
                     tesExecId          |-> Placed(51, 4),
                     allocId            |-> Placed(55, 4),
                     trdType            |-> Placed(59, 2),
                     tradeReportType    |-> Placed(61, 1),
                     messageEventSource |-> Placed(62, 1),
                     pad4               |-> Placed(63, 4) ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp9[1].sent \o Placed(35, 32) ] >>

(* Tes Execution Broadcast writes every byte where the model places it, and reads it from there *)
LayoutTesExecutionBroadcast ==
    \A at \in DOMAIN LaidTesExecutionBroadcast :
        LET laid == LaidTesExecutionBroadcast[at]
            read == DecodeTesExecutionBroadcast(laid.sent)
        IN  /\ EncodeTesExecutionBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderComp10 ==
    << [ value |-> [ requestTime |-> Placed(1, 8),
                     sendingTime |-> Placed(9, 8),
                     msgSeqNum   |-> Placed(17, 4),
                     pad4        |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Response Header Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderComp10 ==
    \A at \in DOMAIN LaidResponseHeaderComp10 :
        LET laid == LaidResponseHeaderComp10[at]
            read == DecodeResponseHeaderComp10(laid.sent)
        IN  /\ EncodeResponseHeaderComp10(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Tes Response laid out: what each field holds, and the bytes the model sends it as *)
LaidTesResponse ==
    << [ value |-> [ pad2               |-> Placed(1, 2),
                     responseHeaderComp |-> LaidResponseHeaderComp10[1].value,
                     tesExecId          |-> Placed(27, 4),
                     tradeReportId      |-> Placed(31, 20) ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderComp10[1].sent \o Placed(27, 24) ] >>

(* Tes Response writes every byte where the model places it, and reads it from there *)
LayoutTesResponse ==
    \A at \in DOMAIN LaidTesResponse :
        LET laid == LaidTesResponse[at]
            read == DecodeTesResponse(laid.sent)
        IN  /\ EncodeTesResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp10 ==
    << [ value |-> [ sendingTime    |-> Placed(1, 8),
                     applSeqNum     |-> Placed(9, 8),
                     applSubId      |-> Placed(17, 4),
                     partitionId    |-> Placed(21, 2),
                     applResendFlag |-> Placed(23, 1),
                     applId         |-> Placed(24, 1),
                     lastFragment   |-> Placed(25, 1),
                     pad7           |-> Placed(26, 7) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp10 ==
    \A at \in DOMAIN LaidRbcHeaderComp10 :
        LET laid == LaidRbcHeaderComp10[at]
            read == DecodeRbcHeaderComp10(laid.sent)
        IN  /\ EncodeRbcHeaderComp10(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Tes Trade Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidTesTradeBroadcast ==
    LET first ==
            [ pad2                            |-> Placed(1, 2),
              rbcHeaderComp                   |-> LaidRbcHeaderComp10[1].value,
              securityId                      |-> Placed(35, 8),
              lastPx                          |-> Placed(43, 8),
              clearingTradePrice              |-> Placed(51, 8),
              transactTime                    |-> Placed(59, 8),
              relatedSecurityId               |-> Placed(67, 8),
              packageId                       |-> Placed(75, 4),
              lastQty                         |-> Placed(79, 4),
              marketSegmentId                 |-> Placed(83, 4),
              tradeId                         |-> Placed(87, 4),
              tradeDate                       |-> Placed(91, 4),
              sideTradeId                     |-> Placed(95, 4),
              rootPartyIdSessionId            |-> Placed(99, 4),
              origTradeId                     |-> Placed(103, 4),
              clearingTradeQty                |-> Placed(107, 4),
              rootPartyIdExecutingUnit        |-> Placed(111, 4),
              rootPartyIdExecutingTrader      |-> Placed(115, 4),
              rootPartyIdClearingUnit         |-> Placed(119, 4),
              strategyLinkId                  |-> Placed(123, 4),
              relatedSymbol                   |-> Placed(127, 4),
              totNumTradeReports              |-> Placed(131, 4),
              trdType                         |-> Placed(135, 2),
              productComplex                  |-> Placed(137, 1),
              relatedProductComplex           |-> Placed(138, 1),
              side                            |-> Placed(139, 1),
              tradingCapacity                 |-> Placed(140, 1),
              tradeReportType                 |-> Placed(141, 1),
              transferReason                  |-> Placed(142, 1),
              multiLegReportingType           |-> Placed(143, 1),
              positionEffect                  |-> Placed(144, 1),
              account                         |-> Placed(145, 2),
              rootPartyIdPositionAccount      |-> Placed(147, 32),
              custOrderHandlingInst           |-> Placed(179, 1),
              freeText1                       |-> Placed(180, 12),
              freeText2                       |-> Placed(192, 12),
              freeText3                       |-> Placed(204, 12),
              rootPartyExecutingFirm          |-> Placed(216, 5),
              rootPartyExecutingTrader        |-> Placed(221, 6),
              rootPartyClearingFirm           |-> Placed(227, 5),
              rootPartyClearingOrganization   |-> Placed(232, 4),
              rootPartyIdBeneficiary          |-> Placed(236, 9),
              rootPartyIdTakeUpTradingFirm    |-> Placed(245, 5),
              rootPartyIdOrderOriginationFirm |-> Placed(250, 7),
              pad2v2                          |-> Placed(257, 2) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp10[1].sent \o Placed(35, 224) ],
       [ value |-> [first EXCEPT !.pad2 = Paged(1, 2), !.securityId = Paged(35, 8), !.lastPx = Paged(43, 8), !.clearingTradePrice = Paged(51, 8), !.transactTime = Paged(59, 8), !.relatedSecurityId = Paged(67, 8), !.packageId = Paged(75, 4), !.lastQty = Paged(79, 4), !.marketSegmentId = Paged(83, 4), !.tradeId = Paged(87, 4), !.tradeDate = Paged(91, 4), !.sideTradeId = Paged(95, 4), !.rootPartyIdSessionId = Paged(99, 4), !.origTradeId = Paged(103, 4), !.clearingTradeQty = Paged(107, 4), !.rootPartyIdExecutingUnit = Paged(111, 4), !.rootPartyIdExecutingTrader = Paged(115, 4), !.rootPartyIdClearingUnit = Paged(119, 4), !.strategyLinkId = Paged(123, 4), !.relatedSymbol = Paged(127, 4), !.totNumTradeReports = Paged(131, 4), !.trdType = Paged(135, 2), !.productComplex = Paged(137, 1), !.relatedProductComplex = Paged(138, 1), !.side = Paged(139, 1), !.tradingCapacity = Paged(140, 1), !.tradeReportType = Paged(141, 1), !.transferReason = Paged(142, 1), !.multiLegReportingType = Paged(143, 1), !.positionEffect = Paged(144, 1), !.account = Paged(145, 2), !.rootPartyIdPositionAccount = Paged(147, 32), !.custOrderHandlingInst = Paged(179, 1), !.freeText1 = Paged(180, 12), !.freeText2 = Paged(192, 12), !.freeText3 = Paged(204, 12), !.rootPartyExecutingFirm = Paged(216, 5), !.rootPartyExecutingTrader = Paged(221, 6), !.rootPartyClearingFirm = Paged(227, 5), !.rootPartyClearingOrganization = Paged(232, 4), !.rootPartyIdBeneficiary = Paged(236, 9), !.rootPartyIdTakeUpTradingFirm = Paged(245, 5), !.rootPartyIdOrderOriginationFirm = Paged(250, 7), !.pad2v2 = Paged(257, 2)],
         sent  |-> Paged(1, 2) \o LaidRbcHeaderComp10[1].sent \o Paged(35, 224) ] >>

(* Tes Trade Broadcast writes every byte where the model places it, and reads it from there *)
LayoutTesTradeBroadcast ==
    \A at \in DOMAIN LaidTesTradeBroadcast :
        LET laid == LaidTesTradeBroadcast[at]
            read == DecodeTesTradeBroadcast(laid.sent)
        IN  /\ EncodeTesTradeBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp11 ==
    << [ value |-> [ sendingTime    |-> Placed(1, 8),
                     applSeqNum     |-> Placed(9, 8),
                     applSubId      |-> Placed(17, 4),
                     partitionId    |-> Placed(21, 2),
                     applResendFlag |-> Placed(23, 1),
                     applId         |-> Placed(24, 1),
                     lastFragment   |-> Placed(25, 1),
                     pad7           |-> Placed(26, 7) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp11 ==
    \A at \in DOMAIN LaidRbcHeaderComp11 :
        LET laid == LaidRbcHeaderComp11[at]
            read == DecodeRbcHeaderComp11(laid.sent)
        IN  /\ EncodeRbcHeaderComp11(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Tes Trading Session Status Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidTesTradingSessionStatusBroadcast ==
    << [ value |-> [ pad2          |-> Placed(1, 2),
                     rbcHeaderComp |-> LaidRbcHeaderComp11[1].value,
                     tradeDate     |-> Placed(35, 4),
                     tradSesEvent  |-> Placed(39, 1),
                     pad3          |-> Placed(40, 3) ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp11[1].sent \o Placed(35, 8) ] >>

(* Tes Trading Session Status Broadcast writes every byte where the model places it, and reads it from there *)
LayoutTesTradingSessionStatusBroadcast ==
    \A at \in DOMAIN LaidTesTradingSessionStatusBroadcast :
        LET laid == LaidTesTradingSessionStatusBroadcast[at]
            read == DecodeTesTradingSessionStatusBroadcast(laid.sent)
        IN  /\ EncodeTesTradingSessionStatusBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp12 ==
    << [ value |-> [ sendingTime    |-> Placed(1, 8),
                     applSeqNum     |-> Placed(9, 8),
                     applSubId      |-> Placed(17, 4),
                     partitionId    |-> Placed(21, 2),
                     applResendFlag |-> Placed(23, 1),
                     applId         |-> Placed(24, 1),
                     lastFragment   |-> Placed(25, 1),
                     pad7           |-> Placed(26, 7) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp12 ==
    \A at \in DOMAIN LaidRbcHeaderComp12 :
        LET laid == LaidRbcHeaderComp12[at]
            read == DecodeRbcHeaderComp12(laid.sent)
        IN  /\ EncodeRbcHeaderComp12(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Side Alloc Ext Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidSideAllocExtGrpComp ==
    << [ value |-> [ complianceId                |-> Placed(1, 8),
                     individualAllocId           |-> Placed(9, 4),
                     allocQty                    |-> Placed(13, 4),
                     partyExecutingFirm          |-> Placed(17, 5),
                     partyExecutingTrader        |-> Placed(22, 6),
                     side                        |-> Placed(28, 1),
                     tradeAllocStatus            |-> Placed(29, 1),
                     tradingCapacity             |-> Placed(30, 1),
                     positionEffect              |-> Placed(31, 1),
                     account                     |-> Placed(32, 2),
                     partyIdPositionAccount      |-> Placed(34, 32),
                     partyIdTakeUpTradingFirm    |-> Placed(66, 5),
                     freeText1                   |-> Placed(71, 12),
                     freeText2                   |-> Placed(83, 12),
                     freeText3                   |-> Placed(95, 12),
                     partyIdOrderOriginationFirm |-> Placed(107, 7),
                     partyIdBeneficiary          |-> Placed(114, 9),
                     partyIdLocationId           |-> Placed(123, 2),
                     custOrderHandlingInst       |-> Placed(125, 1),
                     complianceText              |-> Placed(126, 20),
                     pad7                        |-> Placed(146, 7) ],
         sent  |-> Placed(1, 152) ] >>

(* Side Alloc Ext Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutSideAllocExtGrpComp ==
    \A at \in DOMAIN LaidSideAllocExtGrpComp :
        LET laid == LaidSideAllocExtGrpComp[at]
            read == DecodeSideAllocExtGrpComp(laid.sent)
        IN  /\ EncodeSideAllocExtGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Event Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentEventGrpComp3 ==
    << [ value |-> [ eventDate |-> Placed(1, 4),
                     eventType |-> Placed(5, 1),
                     pad3      |-> Placed(6, 3) ],
         sent  |-> Placed(1, 8) ] >>

(* Instrument Event Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutInstrumentEventGrpComp3 ==
    \A at \in DOMAIN LaidInstrumentEventGrpComp3 :
        LET laid == LaidInstrumentEventGrpComp3[at]
            read == DecodeInstrumentEventGrpComp3(laid.sent)
        IN  /\ EncodeInstrumentEventGrpComp3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Attribute Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentAttributeGrpComp3 ==
    << [ value |-> [ instrAttribType  |-> Placed(1, 1),
                     instrAttribValue |-> Placed(2, 32),
                     pad7             |-> Placed(34, 7) ],
         sent  |-> Placed(1, 40) ] >>

(* Instrument Attribute Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutInstrumentAttributeGrpComp3 ==
    \A at \in DOMAIN LaidInstrumentAttributeGrpComp3 :
        LET laid == LaidInstrumentAttributeGrpComp3[at]
            read == DecodeInstrumentAttributeGrpComp3(laid.sent)
        IN  /\ EncodeInstrumentAttributeGrpComp3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Underlying Stip Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidUnderlyingStipGrpComp3 ==
    << [ value |-> [ underlyingStipValue |-> Placed(1, 32),
                     underlyingStipType  |-> Placed(33, 7),
                     pad1                |-> Placed(40, 1) ],
         sent  |-> Placed(1, 40) ] >>

(* Underlying Stip Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutUnderlyingStipGrpComp3 ==
    \A at \in DOMAIN LaidUnderlyingStipGrpComp3 :
        LET laid == LaidUnderlyingStipGrpComp3[at]
            read == DecodeUnderlyingStipGrpComp3(laid.sent)
        IN  /\ EncodeUnderlyingStipGrpComp3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Tes Upload Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidTesUploadBroadcast ==
    << [ value |-> [ pad2                       |-> Placed(1, 2),
                     rbcHeaderComp              |-> LaidRbcHeaderComp12[1].value,
                     securityId                 |-> Placed(35, 8),
                     lastPx                     |-> Placed(43, 8),
                     transBkdTime               |-> Placed(51, 8),
                     transactTime               |-> Placed(59, 8),
                     underlyingPx               |-> Placed(67, 8),
                     underlyingQty              |-> Placed(75, 8),
                     relatedClosePrice          |-> Placed(83, 8),
                     marketSegmentId            |-> Placed(91, 4),
                     packageId                  |-> Placed(95, 4),
                     tesExecId                  |-> Placed(99, 4),
                     underlyingSettlementDate   |-> Placed(103, 4),
                     underlyingMaturityDate     |-> Placed(107, 4),
                     relatedTradeId             |-> Placed(111, 4),
                     relatedMarketSegmentId     |-> Placed(115, 4),
                     relatedTradeQuantity       |-> Placed(119, 4),
                     trdType                    |-> Placed(123, 2),
                     productComplex             |-> Placed(125, 1),
                     tradeReportType            |-> Placed(126, 1),
                     tradePublishIndicator      |-> Placed(127, 1),
                     hedgeType                  |-> Placed(132, 1),
                     partyIdSettlementLocation  |-> Placed(133, 1),
                     messageEventSource         |-> Placed(134, 1),
                     tradeReportId              |-> Placed(135, 20),
                     rootPartyExecutingFirm     |-> Placed(155, 5),
                     rootPartyExecutingTrader   |-> Placed(160, 6),
                     underlyingSecurityId       |-> Placed(166, 12),
                     underlyingSecurityDesc     |-> Placed(178, 30),
                     underlyingCurrency         |-> Placed(208, 3),
                     underlyingIssuer           |-> Placed(211, 30),
                     pad2v2                     |-> Placed(241, 2),
                     sideAllocExtGrpComp        |-> <<LaidSideAllocExtGrpComp[1].value, LaidSideAllocExtGrpComp[1].value>>,
                     instrumentEventGrpComp     |-> <<LaidInstrumentEventGrpComp3[1].value, LaidInstrumentEventGrpComp3[1].value>>,
                     instrumentAttributeGrpComp |-> <<LaidInstrumentAttributeGrpComp3[1].value, LaidInstrumentAttributeGrpComp3[1].value>>,
                     underlyingStipGrpComp      |-> <<LaidUnderlyingStipGrpComp3[1].value, LaidUnderlyingStipGrpComp3[1].value>> ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp12[1].sent \o Placed(35, 93) \o <<2, 2, 2, 2>> \o Placed(132, 111) \o LaidSideAllocExtGrpComp[1].sent \o LaidSideAllocExtGrpComp[1].sent \o LaidInstrumentEventGrpComp3[1].sent \o LaidInstrumentEventGrpComp3[1].sent \o LaidInstrumentAttributeGrpComp3[1].sent \o LaidInstrumentAttributeGrpComp3[1].sent \o LaidUnderlyingStipGrpComp3[1].sent \o LaidUnderlyingStipGrpComp3[1].sent ] >>

(* Tes Upload Broadcast writes every byte where the model places it, and reads it from there *)
LayoutTesUploadBroadcast ==
    \A at \in DOMAIN LaidTesUploadBroadcast :
        LET laid == LaidTesUploadBroadcast[at]
            read == DecodeTesUploadBroadcast(laid.sent)
        IN  /\ EncodeTesUploadBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp13 ==
    << [ value |-> [ sendingTime    |-> Placed(1, 8),
                     applSeqNum     |-> Placed(9, 8),
                     applSubId      |-> Placed(17, 4),
                     partitionId    |-> Placed(21, 2),
                     applResendFlag |-> Placed(23, 1),
                     applId         |-> Placed(24, 1),
                     lastFragment   |-> Placed(25, 1),
                     pad7           |-> Placed(26, 7) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp13 ==
    \A at \in DOMAIN LaidRbcHeaderComp13 :
        LET laid == LaidRbcHeaderComp13[at]
            read == DecodeRbcHeaderComp13(laid.sent)
        IN  /\ EncodeRbcHeaderComp13(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Tm Trading Session Status Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidTmTradingSessionStatusBroadcast ==
    << [ value |-> [ pad2          |-> Placed(1, 2),
                     rbcHeaderComp |-> LaidRbcHeaderComp13[1].value,
                     tradSesEvent  |-> Placed(35, 1),
                     pad7          |-> Placed(36, 7) ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp13[1].sent \o Placed(35, 8) ] >>

(* Tm Trading Session Status Broadcast writes every byte where the model places it, and reads it from there *)
LayoutTmTradingSessionStatusBroadcast ==
    \A at \in DOMAIN LaidTmTradingSessionStatusBroadcast :
        LET laid == LaidTmTradingSessionStatusBroadcast[at]
            read == DecodeTmTradingSessionStatusBroadcast(laid.sent)
        IN  /\ EncodeTmTradingSessionStatusBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Notif Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNotifHeaderComp5 ==
    << [ value |-> [ sendingTime |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Notif Header Comp writes every byte where the model places it, and reads it from there *)
LayoutNotifHeaderComp5 ==
    \A at \in DOMAIN LaidNotifHeaderComp5 :
        LET laid == LaidNotifHeaderComp5[at]
            read == DecodeNotifHeaderComp5(laid.sent)
        IN  /\ EncodeNotifHeaderComp5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Throttle Update Notification laid out: what each field holds, and the bytes the model sends it as *)
LaidThrottleUpdateNotification ==
    << [ value |-> [ pad2                    |-> Placed(1, 2),
                     notifHeaderComp         |-> LaidNotifHeaderComp5[1].value,
                     throttleTimeInterval    |-> Placed(11, 8),
                     throttleNoMsgs          |-> Placed(19, 4),
                     throttleDisconnectLimit |-> Placed(23, 4) ],
         sent  |-> Placed(1, 2) \o LaidNotifHeaderComp5[1].sent \o Placed(11, 16) ] >>

(* Throttle Update Notification writes every byte where the model places it, and reads it from there *)
LayoutThrottleUpdateNotification ==
    \A at \in DOMAIN LaidThrottleUpdateNotification :
        LET laid == LaidThrottleUpdateNotification[at]
            read == DecodeThrottleUpdateNotification(laid.sent)
        IN  /\ EncodeThrottleUpdateNotification(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp14 ==
    << [ value |-> [ sendingTime    |-> Placed(1, 8),
                     applSeqNum     |-> Placed(9, 8),
                     applSubId      |-> Placed(17, 4),
                     partitionId    |-> Placed(21, 2),
                     applResendFlag |-> Placed(23, 1),
                     applId         |-> Placed(24, 1),
                     lastFragment   |-> Placed(25, 1),
                     pad7           |-> Placed(26, 7) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp14 ==
    \A at \in DOMAIN LaidRbcHeaderComp14 :
        LET laid == LaidRbcHeaderComp14[at]
            read == DecodeRbcHeaderComp14(laid.sent)
        IN  /\ EncodeRbcHeaderComp14(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBroadcast ==
    LET first ==
            [ pad2                            |-> Placed(1, 2),
              rbcHeaderComp                   |-> LaidRbcHeaderComp14[1].value,
              securityId                      |-> Placed(35, 8),
              relatedSecurityId               |-> Placed(43, 8),
              price                           |-> Placed(51, 8),
              lastPx                          |-> Placed(59, 8),
              sideLastPx                      |-> Placed(67, 8),
              clearingTradePrice              |-> Placed(75, 8),
              transactTime                    |-> Placed(83, 8),
              orderId                         |-> Placed(91, 8),
              clOrdId                         |-> Placed(99, 8),
              tradeId                         |-> Placed(107, 4),
              origTradeId                     |-> Placed(111, 4),
              rootPartyIdExecutingUnit        |-> Placed(115, 4),
              rootPartyIdSessionId            |-> Placed(119, 4),
              rootPartyIdExecutingTrader      |-> Placed(123, 4),
              rootPartyIdClearingUnit         |-> Placed(127, 4),
              cumQty                          |-> Placed(131, 4),
              leavesQty                       |-> Placed(135, 4),
              marketSegmentId                 |-> Placed(139, 4),
              relatedSymbol                   |-> Placed(143, 4),
              lastQty                         |-> Placed(147, 4),
              sideLastQty                     |-> Placed(151, 4),
              clearingTradeQty                |-> Placed(155, 4),
              sideTradeId                     |-> Placed(159, 4),
              matchDate                       |-> Placed(163, 4),
              trdMatchId                      |-> Placed(167, 4),
              strategyLinkId                  |-> Placed(171, 4),
              totNumTradeReports              |-> Placed(175, 4),
              multiLegReportingType           |-> Placed(179, 1),
              tradeReportType                 |-> Placed(180, 1),
              transferReason                  |-> Placed(181, 1),
              rootPartyIdBeneficiary          |-> Placed(182, 9),
              rootPartyIdTakeUpTradingFirm    |-> Placed(191, 5),
              rootPartyIdOrderOriginationFirm |-> Placed(196, 7),
              matchType                       |-> Placed(203, 1),
              matchSubType                    |-> Placed(204, 1),
              side                            |-> Placed(205, 1),
              sideLiquidityInd                |-> Placed(206, 1),
              tradingCapacity                 |-> Placed(207, 1),
              account                         |-> Placed(208, 2),
              rootPartyIdPositionAccount      |-> Placed(210, 32),
              positionEffect                  |-> Placed(242, 1),
              custOrderHandlingInst           |-> Placed(243, 1),
              freeText1                       |-> Placed(244, 12),
              freeText2                       |-> Placed(256, 12),
              freeText3                       |-> Placed(268, 12),
              orderCategory                   |-> Placed(280, 1),
              ordType                         |-> Placed(281, 1),
              relatedProductComplex           |-> Placed(282, 1),
              orderSide                       |-> Placed(283, 1),
              rootPartyClearingOrganization   |-> Placed(284, 4),
              rootPartyExecutingFirm          |-> Placed(288, 5),
              rootPartyExecutingTrader        |-> Placed(293, 6),
              rootPartyClearingFirm           |-> Placed(299, 5),
              pad3                            |-> Placed(304, 3) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp14[1].sent \o Placed(35, 272) ],
       [ value |-> [first EXCEPT !.pad2 = Paged(1, 2), !.securityId = Paged(35, 8), !.relatedSecurityId = Paged(43, 8), !.price = Paged(51, 8), !.lastPx = Paged(59, 8), !.sideLastPx = Paged(67, 8), !.clearingTradePrice = Paged(75, 8), !.transactTime = Paged(83, 8), !.orderId = Paged(91, 8), !.clOrdId = Paged(99, 8), !.tradeId = Paged(107, 4), !.origTradeId = Paged(111, 4), !.rootPartyIdExecutingUnit = Paged(115, 4), !.rootPartyIdSessionId = Paged(119, 4), !.rootPartyIdExecutingTrader = Paged(123, 4), !.rootPartyIdClearingUnit = Paged(127, 4), !.cumQty = Paged(131, 4), !.leavesQty = Paged(135, 4), !.marketSegmentId = Paged(139, 4), !.relatedSymbol = Paged(143, 4), !.lastQty = Paged(147, 4), !.sideLastQty = Paged(151, 4), !.clearingTradeQty = Paged(155, 4), !.sideTradeId = Paged(159, 4), !.matchDate = Paged(163, 4), !.trdMatchId = Paged(167, 4), !.strategyLinkId = Paged(171, 4), !.totNumTradeReports = Paged(175, 4), !.multiLegReportingType = Paged(179, 1), !.tradeReportType = Paged(180, 1), !.transferReason = Paged(181, 1), !.rootPartyIdBeneficiary = Paged(182, 9), !.rootPartyIdTakeUpTradingFirm = Paged(191, 5), !.rootPartyIdOrderOriginationFirm = Paged(196, 7), !.matchType = Paged(203, 1), !.matchSubType = Paged(204, 1), !.side = Paged(205, 1), !.sideLiquidityInd = Paged(206, 1), !.tradingCapacity = Paged(207, 1), !.account = Paged(208, 2), !.rootPartyIdPositionAccount = Paged(210, 32), !.positionEffect = Paged(242, 1), !.custOrderHandlingInst = Paged(243, 1), !.freeText1 = Paged(244, 12), !.freeText2 = Paged(256, 12), !.freeText3 = Paged(268, 12), !.orderCategory = Paged(280, 1), !.ordType = Paged(281, 1), !.relatedProductComplex = Paged(282, 1), !.orderSide = Paged(283, 1), !.rootPartyClearingOrganization = Paged(284, 4), !.rootPartyExecutingFirm = Paged(288, 5), !.rootPartyExecutingTrader = Paged(293, 6), !.rootPartyClearingFirm = Paged(299, 5), !.pad3 = Paged(304, 3)],
         sent  |-> Paged(1, 2) \o LaidRbcHeaderComp14[1].sent \o Paged(35, 272) ] >>

(* Trade Broadcast writes every byte where the model places it, and reads it from there *)
LayoutTradeBroadcast ==
    \A at \in DOMAIN LaidTradeBroadcast :
        LET laid == LaidTradeBroadcast[at]
            read == DecodeTradeBroadcast(laid.sent)
        IN  /\ EncodeTradeBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Me Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderMeComp9 ==
    << [ value |-> [ trdRegTsTimeOut |-> Placed(1, 8),
                     notificationIn  |-> Placed(9, 8),
                     sendingTime     |-> Placed(17, 8),
                     applSubId       |-> Placed(25, 4),
                     partitionId     |-> Placed(29, 2),
                     applMsgId       |-> Placed(31, 16),
                     applId          |-> Placed(47, 1),
                     applResendFlag  |-> Placed(48, 1),
                     lastFragment    |-> Placed(49, 1),
                     pad7            |-> Placed(50, 7) ],
         sent  |-> Placed(1, 56) ] >>

(* Rbc Header Me Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderMeComp9 ==
    \A at \in DOMAIN LaidRbcHeaderMeComp9 :
        LET laid == LaidRbcHeaderMeComp9[at]
            read == DecodeRbcHeaderMeComp9(laid.sent)
        IN  /\ EncodeRbcHeaderMeComp9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Session Status Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingSessionStatusBroadcast ==
    << [ value |-> [ pad2             |-> Placed(1, 2),
                     rbcHeaderMeComp  |-> LaidRbcHeaderMeComp9[1].value,
                     marketSegmentId  |-> Placed(59, 4),
                     tradeDate        |-> Placed(63, 4),
                     tradSesEvent     |-> Placed(67, 1),
                     refApplLastMsgId |-> Placed(68, 16),
                     pad7             |-> Placed(84, 7) ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderMeComp9[1].sent \o Placed(59, 32) ] >>

(* Trading Session Status Broadcast writes every byte where the model places it, and reads it from there *)
LayoutTradingSessionStatusBroadcast ==
    \A at \in DOMAIN LaidTradingSessionStatusBroadcast :
        LET laid == LaidTradingSessionStatusBroadcast[at]
            read == DecodeTradingSessionStatusBroadcast(laid.sent)
        IN  /\ EncodeTradingSessionStatusBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderComp11 ==
    << [ value |-> [ requestTime |-> Placed(1, 8),
                     sendingTime |-> Placed(9, 8),
                     msgSeqNum   |-> Placed(17, 4),
                     pad4        |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Response Header Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderComp11 ==
    \A at \in DOMAIN LaidResponseHeaderComp11 :
        LET laid == LaidResponseHeaderComp11[at]
            read == DecodeResponseHeaderComp11(laid.sent)
        IN  /\ EncodeResponseHeaderComp11(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Unsubscribe Response laid out: what each field holds, and the bytes the model sends it as *)
LaidUnsubscribeResponse ==
    << [ value |-> [ pad2               |-> Placed(1, 2),
                     responseHeaderComp |-> LaidResponseHeaderComp11[1].value ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderComp11[1].sent ] >>

(* Unsubscribe Response writes every byte where the model places it, and reads it from there *)
LayoutUnsubscribeResponse ==
    \A at \in DOMAIN LaidUnsubscribeResponse :
        LET laid == LaidUnsubscribeResponse[at]
            read == DecodeUnsubscribeResponse(laid.sent)
        IN  /\ EncodeUnsubscribeResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderComp12 ==
    << [ value |-> [ requestTime |-> Placed(1, 8),
                     sendingTime |-> Placed(9, 8),
                     msgSeqNum   |-> Placed(17, 4),
                     pad4        |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Response Header Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderComp12 ==
    \A at \in DOMAIN LaidResponseHeaderComp12 :
        LET laid == LaidResponseHeaderComp12[at]
            read == DecodeResponseHeaderComp12(laid.sent)
        IN  /\ EncodeResponseHeaderComp12(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Login Response laid out: what each field holds, and the bytes the model sends it as *)
LaidUserLoginResponse ==
    << [ value |-> [ pad2               |-> Placed(1, 2),
                     responseHeaderComp |-> LaidResponseHeaderComp12[1].value ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderComp12[1].sent ] >>

(* User Login Response writes every byte where the model places it, and reads it from there *)
LayoutUserLoginResponse ==
    \A at \in DOMAIN LaidUserLoginResponse :
        LET laid == LaidUserLoginResponse[at]
            read == DecodeUserLoginResponse(laid.sent)
        IN  /\ EncodeUserLoginResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderComp13 ==
    << [ value |-> [ requestTime |-> Placed(1, 8),
                     sendingTime |-> Placed(9, 8),
                     msgSeqNum   |-> Placed(17, 4),
                     pad4        |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Response Header Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderComp13 ==
    \A at \in DOMAIN LaidResponseHeaderComp13 :
        LET laid == LaidResponseHeaderComp13[at]
            read == DecodeResponseHeaderComp13(laid.sent)
        IN  /\ EncodeResponseHeaderComp13(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Logout Response laid out: what each field holds, and the bytes the model sends it as *)
LaidUserLogoutResponse ==
    << [ value |-> [ pad2               |-> Placed(1, 2),
                     responseHeaderComp |-> LaidResponseHeaderComp13[1].value ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderComp13[1].sent ] >>

(* User Logout Response writes every byte where the model places it, and reads it from there *)
LayoutUserLogoutResponse ==
    \A at \in DOMAIN LaidUserLogoutResponse :
        LET laid == LaidUserLogoutResponse[at]
            read == DecodeUserLogoutResponse(laid.sent)
        IN  /\ EncodeUserLogoutResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Message laid out: what each field holds, and the bytes the model sends it as *)
LaidServerMessage ==
    << [ value |-> [ serverPayload |-> [tag |-> AddComplexInstrumentResponseCode, body |-> LaidAddComplexInstrumentResponse[1].value] ],
         sent  |-> <<184, 0, 0, 0, 62, 40>> \o LaidAddComplexInstrumentResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> AddFlexibleInstrumentResponseCode, body |-> LaidAddFlexibleInstrumentResponse[1].value] ],
         sent  |-> <<112, 0, 0, 0, 70, 40>> \o LaidAddFlexibleInstrumentResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> BroadcastErrorNotificationCode, body |-> LaidBroadcastErrorNotification[1].value] ],
         sent  |-> <<38, 0, 0, 0, 48, 39>> \o LaidBroadcastErrorNotification[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> CrossRequestResponseCode, body |-> LaidCrossRequestResponse[1].value] ],
         sent  |-> <<72, 0, 0, 0, 135, 39>> \o LaidCrossRequestResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> DeleteAllOrderBroadcastCode, body |-> LaidDeleteAllOrderBroadcast[1].value] ],
         sent  |-> <<144, 0, 0, 0, 138, 39>> \o LaidDeleteAllOrderBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> DeleteAllOrderNrResponseCode, body |-> LaidDeleteAllOrderNrResponse[1].value] ],
         sent  |-> <<72, 0, 0, 0, 140, 39>> \o LaidDeleteAllOrderNrResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> DeleteAllOrderQuoteEventBroadcastCode, body |-> LaidDeleteAllOrderQuoteEventBroadcast[1].value] ],
         sent  |-> <<88, 0, 0, 0, 68, 40>> \o LaidDeleteAllOrderQuoteEventBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> DeleteAllOrderResponseCode, body |-> LaidDeleteAllOrderResponse[1].value] ],
         sent  |-> <<128, 0, 0, 0, 137, 39>> \o LaidDeleteAllOrderResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> DeleteAllQuoteBroadcastCode, body |-> LaidDeleteAllQuoteBroadcast[1].value] ],
         sent  |-> <<120, 0, 0, 0, 170, 40>> \o LaidDeleteAllQuoteBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> DeleteAllQuoteResponseCode, body |-> LaidDeleteAllQuoteResponse[1].value] ],
         sent  |-> <<96, 0, 0, 0, 169, 40>> \o LaidDeleteAllQuoteResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> DeleteOrderBroadcastCode, body |-> LaidDeleteOrderBroadcast[1].value] ],
         sent  |-> <<128, 0, 0, 0, 128, 39>> \o LaidDeleteOrderBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> DeleteOrderNrResponseCode, body |-> LaidDeleteOrderNrResponse[1].value] ],
         sent  |-> <<120, 0, 0, 0, 127, 39>> \o LaidDeleteOrderNrResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> DeleteOrderResponseCode, body |-> LaidDeleteOrderResponse[1].value] ],
         sent  |-> <<136, 0, 0, 0, 126, 39>> \o LaidDeleteOrderResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> ForcedLogoutNotificationCode, body |-> LaidForcedLogoutNotification[1].value] ],
         sent  |-> <<30, 0, 0, 0, 28, 39>> \o LaidForcedLogoutNotification[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> ForcedUserLogoutNotificationCode, body |-> LaidForcedUserLogoutNotification[1].value] ],
         sent  |-> <<38, 0, 0, 0, 59, 39>> \o LaidForcedUserLogoutNotification[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> GatewayResponseCode, body |-> LaidGatewayResponse[1].value] ],
         sent  |-> <<56, 0, 0, 0, 37, 39>> \o LaidGatewayResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> HeartbeatNotificationCode, body |-> LaidHeartbeatNotification[1].value] ],
         sent  |-> <<16, 0, 0, 0, 39, 39>> \o LaidHeartbeatNotification[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> InquireEnrichmentRuleIdListResponseCode, body |-> LaidInquireEnrichmentRuleIdListResponse[1].value] ],
         sent  |-> <<184, 0, 0, 0, 57, 39>> \o LaidInquireEnrichmentRuleIdListResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> InquireMmParameterResponseCode, body |-> LaidInquireMmParameterResponse[1].value] ],
         sent  |-> <<144, 0, 0, 0, 66, 40>> \o LaidInquireMmParameterResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> InquireSessionListResponseCode, body |-> LaidInquireSessionListResponse[1].value] ],
         sent  |-> <<56, 0, 0, 0, 52, 39>> \o LaidInquireSessionListResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> InquireUserResponseCode, body |-> LaidInquireUserResponse[1].value] ],
         sent  |-> <<88, 0, 0, 0, 55, 39>> \o LaidInquireUserResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> LegalNotificationBroadcastCode, body |-> LaidLegalNotificationBroadcast[1].value] ],
         sent  |-> <<62, 0, 0, 0, 53, 39>> \o LaidLegalNotificationBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> LogonResponseCode, body |-> LaidLogonResponse[1].value] ],
         sent  |-> <<96, 0, 0, 0, 17, 39>> \o LaidLogonResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> LogoutResponseCode, body |-> LaidLogoutResponse[1].value] ],
         sent  |-> <<32, 0, 0, 0, 19, 39>> \o LaidLogoutResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> MmParameterDefinitionResponseCode, body |-> LaidMmParameterDefinitionResponse[1].value] ],
         sent  |-> <<72, 0, 0, 0, 64, 40>> \o LaidMmParameterDefinitionResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> MassQuoteResponseCode, body |-> LaidMassQuoteResponse[1].value] ],
         sent  |-> <<136, 0, 0, 0, 166, 40>> \o LaidMassQuoteResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> ModifyOrderNrResponseCode, body |-> LaidModifyOrderNrResponse[1].value] ],
         sent  |-> <<128, 0, 0, 0, 124, 39>> \o LaidModifyOrderNrResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> ModifyOrderResponseCode, body |-> LaidModifyOrderResponse[1].value] ],
         sent  |-> <<152, 0, 0, 0, 123, 39>> \o LaidModifyOrderResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> NewOrderNrResponseCode, body |-> LaidNewOrderNrResponse[1].value] ],
         sent  |-> <<104, 0, 0, 0, 118, 39>> \o LaidNewOrderNrResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> NewOrderResponseCode, body |-> LaidNewOrderResponse[1].value] ],
         sent  |-> <<136, 0, 0, 0, 117, 39>> \o LaidNewOrderResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> NewsBroadcastCode, body |-> LaidNewsBroadcast[1].value] ],
         sent  |-> <<62, 1, 0, 0, 47, 39>> \o LaidNewsBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> OrderExecNotificationCode, body |-> LaidOrderExecNotification[1].value] ],
         sent  |-> <<248, 0, 0, 0, 120, 39>> \o LaidOrderExecNotification[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> OrderExecReportBroadcastCode, body |-> LaidOrderExecReportBroadcast[1].value] ],
         sent  |-> <<192, 1, 0, 0, 133, 39>> \o LaidOrderExecReportBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> OrderExecResponseCode, body |-> LaidOrderExecResponse[1].value] ],
         sent  |-> <<24, 1, 0, 0, 119, 39>> \o LaidOrderExecResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> PartyActionReportCode, body |-> LaidPartyActionReport[1].value] ],
         sent  |-> <<72, 0, 0, 0, 58, 39>> \o LaidPartyActionReport[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> PartyEntitlementsUpdateReportCode, body |-> LaidPartyEntitlementsUpdateReport[1].value] ],
         sent  |-> <<88, 0, 0, 0, 50, 39>> \o LaidPartyEntitlementsUpdateReport[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> QuoteActivationNotificationCode, body |-> LaidQuoteActivationNotification[1].value] ],
         sent  |-> <<104, 0, 0, 0, 171, 40>> \o LaidQuoteActivationNotification[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> QuoteActivationResponseCode, body |-> LaidQuoteActivationResponse[1].value] ],
         sent  |-> <<96, 0, 0, 0, 164, 40>> \o LaidQuoteActivationResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> QuoteExecutionReportCode, body |-> LaidQuoteExecutionReport[1].value] ],
         sent  |-> <<224, 0, 0, 0, 167, 40>> \o LaidQuoteExecutionReport[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> RfqResponseCode, body |-> LaidRfqResponse[1].value] ],
         sent  |-> <<72, 0, 0, 0, 162, 40>> \o LaidRfqResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> RejectCode, body |-> LaidReject[1].value] ],
         sent  |-> <<78, 0, 0, 0, 26, 39>> \o LaidReject[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> RetransmitMeMessageResponseCode, body |-> LaidRetransmitMeMessageResponse[1].value] ],
         sent  |-> <<72, 0, 0, 0, 43, 39>> \o LaidRetransmitMeMessageResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> RetransmitResponseCode, body |-> LaidRetransmitResponse[1].value] ],
         sent  |-> <<56, 0, 0, 0, 25, 39>> \o LaidRetransmitResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> RiskNotificationBroadcastCode, body |-> LaidRiskNotificationBroadcast[1].value] ],
         sent  |-> <<88, 0, 0, 0, 49, 39>> \o LaidRiskNotificationBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> ServiceAvailabilityBroadcastCode, body |-> LaidServiceAvailabilityBroadcast[1].value] ],
         sent  |-> <<56, 0, 0, 0, 46, 39>> \o LaidServiceAvailabilityBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> SubscribeResponseCode, body |-> LaidSubscribeResponse[1].value] ],
         sent  |-> <<40, 0, 0, 0, 21, 39>> \o LaidSubscribeResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> TesApproveBroadcastCode, body |-> LaidTesApproveBroadcast[1].value] ],
         sent  |-> <<56, 2, 0, 0, 111, 41>> \o LaidTesApproveBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> TesBroadcastCode, body |-> LaidTesBroadcast[1].value] ],
         sent  |-> <<240, 1, 0, 0, 108, 41>> \o LaidTesBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> TesDeleteBroadcastCode, body |-> LaidTesDeleteBroadcast[1].value] ],
         sent  |-> <<88, 0, 0, 0, 110, 41>> \o LaidTesDeleteBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> TesExecutionBroadcastCode, body |-> LaidTesExecutionBroadcast[1].value] ],
         sent  |-> <<72, 0, 0, 0, 114, 41>> \o LaidTesExecutionBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> TesResponseCode, body |-> LaidTesResponse[1].value] ],
         sent  |-> <<56, 0, 0, 0, 115, 41>> \o LaidTesResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> TesTradeBroadcastCode, body |-> LaidTesTradeBroadcast[1].value] ],
         sent  |-> <<8, 1, 0, 0, 118, 41>> \o LaidTesTradeBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> TesTradingSessionStatusBroadcastCode, body |-> LaidTesTradingSessionStatusBroadcast[1].value] ],
         sent  |-> <<48, 0, 0, 0, 119, 41>> \o LaidTesTradingSessionStatusBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> TesUploadBroadcastCode, body |-> LaidTesUploadBroadcast[1].value] ],
         sent  |-> <<216, 2, 0, 0, 117, 41>> \o LaidTesUploadBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> TmTradingSessionStatusBroadcastCode, body |-> LaidTmTradingSessionStatusBroadcast[1].value] ],
         sent  |-> <<48, 0, 0, 0, 5, 41>> \o LaidTmTradingSessionStatusBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> ThrottleUpdateNotificationCode, body |-> LaidThrottleUpdateNotification[1].value] ],
         sent  |-> <<32, 0, 0, 0, 44, 39>> \o LaidThrottleUpdateNotification[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> TradeBroadcastCode, body |-> LaidTradeBroadcast[1].value] ],
         sent  |-> <<56, 1, 0, 0, 4, 41>> \o LaidTradeBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> TradingSessionStatusBroadcastCode, body |-> LaidTradingSessionStatusBroadcast[1].value] ],
         sent  |-> <<96, 0, 0, 0, 67, 40>> \o LaidTradingSessionStatusBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> UnsubscribeResponseCode, body |-> LaidUnsubscribeResponse[1].value] ],
         sent  |-> <<32, 0, 0, 0, 23, 39>> \o LaidUnsubscribeResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> UserLoginResponseCode, body |-> LaidUserLoginResponse[1].value] ],
         sent  |-> <<32, 0, 0, 0, 35, 39>> \o LaidUserLoginResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> UserLogoutResponseCode, body |-> LaidUserLogoutResponse[1].value] ],
         sent  |-> <<32, 0, 0, 0, 40, 39>> \o LaidUserLogoutResponse[1].sent ] >>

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

------------- MODULE IexOptions_BinaryOrderEntry_v1_03_Client --------------
(***************************************************************************)
(* Investors Exchange Binary Order Entry v1.03                             *)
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
(* Login Request Message: 48 bytes                                         *)
(***************************************************************************)

LoginRequestMessage ==
    [ logonId : Sample(16),
      token   : Sample(32) ]

EncodeLoginRequestMessage(message) ==
    message.logonId
        \o message.token

DecodeLoginRequestMessage(bytes) ==
    LET logonId == ReadBytes(bytes, 16) IN IF ~logonId.ok THEN Fail ELSE
    LET token == ReadBytes(logonId.rest, 32) IN IF ~token.ok THEN Fail ELSE
    Ok([ logonId |-> logonId.value,
         token   |-> token.value ], token.rest)

ZeroLoginRequestMessage ==
    [ logonId |-> [i \in 1 .. 16 |-> 0],
      token   |-> [i \in 1 .. 32 |-> 0] ]

(* Login Request Message at zero, then each field in turn at the values it is checked at *)
CheckedLoginRequestMessage ==
    { ZeroLoginRequestMessage }
        \cup { [ZeroLoginRequestMessage EXCEPT !.logonId = one] : one \in Sample(16) }
        \cup { [ZeroLoginRequestMessage EXCEPT !.token = one] : one \in Sample(32) }

(***************************************************************************)
(* Sequenced Message Header Message: 20 bytes                              *)
(***************************************************************************)

SequencedMessageHeaderMessage ==
    [ subsessionId : Sample(8),
      sequence     : Sample(4),
      timestamp    : Sample(8) ]

EncodeSequencedMessageHeaderMessage(message) ==
    message.subsessionId
        \o message.sequence
        \o message.timestamp

DecodeSequencedMessageHeaderMessage(bytes) ==
    LET subsessionId == ReadBytes(bytes, 8) IN IF ~subsessionId.ok THEN Fail ELSE
    LET sequence == ReadBytes(subsessionId.rest, 4) IN IF ~sequence.ok THEN Fail ELSE
    LET timestamp == ReadBytes(sequence.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    Ok([ subsessionId |-> subsessionId.value,
         sequence     |-> sequence.value,
         timestamp    |-> timestamp.value ], timestamp.rest)

ZeroSequencedMessageHeaderMessage ==
    [ subsessionId |-> [i \in 1 .. 8 |-> 0],
      sequence     |-> [i \in 1 .. 4 |-> 0],
      timestamp    |-> [i \in 1 .. 8 |-> 0] ]

(* Sequenced Message Header Message at zero, then each field in turn at the values it is checked at *)
CheckedSequencedMessageHeaderMessage ==
    { ZeroSequencedMessageHeaderMessage }
        \cup { [ZeroSequencedMessageHeaderMessage EXCEPT !.subsessionId = one] : one \in Sample(8) }
        \cup { [ZeroSequencedMessageHeaderMessage EXCEPT !.sequence = one] : one \in Sample(4) }
        \cup { [ZeroSequencedMessageHeaderMessage EXCEPT !.timestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Subsession Join Message: 16 bytes                                       *)
(***************************************************************************)

SubsessionJoinMessage ==
    [ subsessionId  : Sample(8),
      startSequence : Sample(4),
      endSequence   : Sample(4) ]

EncodeSubsessionJoinMessage(message) ==
    message.subsessionId
        \o message.startSequence
        \o message.endSequence

DecodeSubsessionJoinMessage(bytes) ==
    LET subsessionId == ReadBytes(bytes, 8) IN IF ~subsessionId.ok THEN Fail ELSE
    LET startSequence == ReadBytes(subsessionId.rest, 4) IN IF ~startSequence.ok THEN Fail ELSE
    LET endSequence == ReadBytes(startSequence.rest, 4) IN IF ~endSequence.ok THEN Fail ELSE
    Ok([ subsessionId  |-> subsessionId.value,
         startSequence |-> startSequence.value,
         endSequence   |-> endSequence.value ], endSequence.rest)

ZeroSubsessionJoinMessage ==
    [ subsessionId  |-> [i \in 1 .. 8 |-> 0],
      startSequence |-> [i \in 1 .. 4 |-> 0],
      endSequence   |-> [i \in 1 .. 4 |-> 0] ]

(* Subsession Join Message at zero, then each field in turn at the values it is checked at *)
CheckedSubsessionJoinMessage ==
    { ZeroSubsessionJoinMessage }
        \cup { [ZeroSubsessionJoinMessage EXCEPT !.subsessionId = one] : one \in Sample(8) }
        \cup { [ZeroSubsessionJoinMessage EXCEPT !.startSequence = one] : one \in Sample(4) }
        \cup { [ZeroSubsessionJoinMessage EXCEPT !.endSequence = one] : one \in Sample(4) }

(***************************************************************************)
(* Subsession Leave Message: 8 bytes                                       *)
(***************************************************************************)

SubsessionLeaveMessage ==
    [ subsessionId : Sample(8) ]

EncodeSubsessionLeaveMessage(message) ==
    message.subsessionId

DecodeSubsessionLeaveMessage(bytes) ==
    LET subsessionId == ReadBytes(bytes, 8) IN IF ~subsessionId.ok THEN Fail ELSE
    Ok([ subsessionId |-> subsessionId.value ], subsessionId.rest)

ZeroSubsessionLeaveMessage ==
    [ subsessionId |-> [i \in 1 .. 8 |-> 0] ]

(* Subsession Leave Message at zero, then each field in turn at the values it is checked at *)
CheckedSubsessionLeaveMessage ==
    { ZeroSubsessionLeaveMessage }
        \cup { [ZeroSubsessionLeaveMessage EXCEPT !.subsessionId = one] : one \in Sample(8) }

(***************************************************************************)
(* New Order Single Message: 92 bytes                                      *)
(***************************************************************************)

NewOrderSingleMessage ==
    [ accountAccountOptional       : Sample(16),
      instrumentId                 : Sample(4),
      marketParticipantIdOptional  : Sample(4),
      clOrdId                      : Sample(8),
      clearingAccountOptional      : Sample(4),
      customerOrFirm               : Sample(1),
      openClose                    : Sample(1),
      attributedQuoteOptional      : Sample(1),
      timeInForce                  : Sample(1),
      cancelInsteadOfSlideOptional : Sample(1),
      displayInst                  : Sample(1),
      execInst                     : Sample(1),
      ordType                      : Sample(1),
      targetPartyId                : Sample(4),
      auctionId                    : Sample(4),
      clearingFirm                 : Sample(4),
      optionalData                 : Sample(16),
      routingFirmId                : Sample(4),
      aiq                          : Sample(3),
      side                         : Sample(1),
      pricePrice8Optional          : Sample(8),
      orderQty                     : Sample(4) ]

EncodeNewOrderSingleMessage(message) ==
    message.accountAccountOptional
        \o message.instrumentId
        \o message.marketParticipantIdOptional
        \o message.clOrdId
        \o message.clearingAccountOptional
        \o message.customerOrFirm
        \o message.openClose
        \o message.attributedQuoteOptional
        \o message.timeInForce
        \o message.cancelInsteadOfSlideOptional
        \o message.displayInst
        \o message.execInst
        \o message.ordType
        \o message.targetPartyId
        \o message.auctionId
        \o message.clearingFirm
        \o message.optionalData
        \o message.routingFirmId
        \o message.aiq
        \o message.side
        \o message.pricePrice8Optional
        \o message.orderQty

DecodeNewOrderSingleMessage(bytes) ==
    LET accountAccountOptional == ReadBytes(bytes, 16) IN IF ~accountAccountOptional.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(accountAccountOptional.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET marketParticipantIdOptional == ReadBytes(instrumentId.rest, 4) IN IF ~marketParticipantIdOptional.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(marketParticipantIdOptional.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET clearingAccountOptional == ReadBytes(clOrdId.rest, 4) IN IF ~clearingAccountOptional.ok THEN Fail ELSE
    LET customerOrFirm == ReadBytes(clearingAccountOptional.rest, 1) IN IF ~customerOrFirm.ok THEN Fail ELSE
    LET openClose == ReadBytes(customerOrFirm.rest, 1) IN IF ~openClose.ok THEN Fail ELSE
    LET attributedQuoteOptional == ReadBytes(openClose.rest, 1) IN IF ~attributedQuoteOptional.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(attributedQuoteOptional.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET cancelInsteadOfSlideOptional == ReadBytes(timeInForce.rest, 1) IN IF ~cancelInsteadOfSlideOptional.ok THEN Fail ELSE
    LET displayInst == ReadBytes(cancelInsteadOfSlideOptional.rest, 1) IN IF ~displayInst.ok THEN Fail ELSE
    LET execInst == ReadBytes(displayInst.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET ordType == ReadBytes(execInst.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET targetPartyId == ReadBytes(ordType.rest, 4) IN IF ~targetPartyId.ok THEN Fail ELSE
    LET auctionId == ReadBytes(targetPartyId.rest, 4) IN IF ~auctionId.ok THEN Fail ELSE
    LET clearingFirm == ReadBytes(auctionId.rest, 4) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET optionalData == ReadBytes(clearingFirm.rest, 16) IN IF ~optionalData.ok THEN Fail ELSE
    LET routingFirmId == ReadBytes(optionalData.rest, 4) IN IF ~routingFirmId.ok THEN Fail ELSE
    LET aiq == ReadBytes(routingFirmId.rest, 3) IN IF ~aiq.ok THEN Fail ELSE
    LET side == ReadBytes(aiq.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET pricePrice8Optional == ReadBytes(side.rest, 8) IN IF ~pricePrice8Optional.ok THEN Fail ELSE
    LET orderQty == ReadBytes(pricePrice8Optional.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    Ok([ accountAccountOptional       |-> accountAccountOptional.value,
         instrumentId                 |-> instrumentId.value,
         marketParticipantIdOptional  |-> marketParticipantIdOptional.value,
         clOrdId                      |-> clOrdId.value,
         clearingAccountOptional      |-> clearingAccountOptional.value,
         customerOrFirm               |-> customerOrFirm.value,
         openClose                    |-> openClose.value,
         attributedQuoteOptional      |-> attributedQuoteOptional.value,
         timeInForce                  |-> timeInForce.value,
         cancelInsteadOfSlideOptional |-> cancelInsteadOfSlideOptional.value,
         displayInst                  |-> displayInst.value,
         execInst                     |-> execInst.value,
         ordType                      |-> ordType.value,
         targetPartyId                |-> targetPartyId.value,
         auctionId                    |-> auctionId.value,
         clearingFirm                 |-> clearingFirm.value,
         optionalData                 |-> optionalData.value,
         routingFirmId                |-> routingFirmId.value,
         aiq                          |-> aiq.value,
         side                         |-> side.value,
         pricePrice8Optional          |-> pricePrice8Optional.value,
         orderQty                     |-> orderQty.value ], orderQty.rest)

ZeroNewOrderSingleMessage ==
    [ accountAccountOptional       |-> [i \in 1 .. 16 |-> 0],
      instrumentId                 |-> [i \in 1 .. 4 |-> 0],
      marketParticipantIdOptional  |-> [i \in 1 .. 4 |-> 0],
      clOrdId                      |-> [i \in 1 .. 8 |-> 0],
      clearingAccountOptional      |-> [i \in 1 .. 4 |-> 0],
      customerOrFirm               |-> [i \in 1 .. 1 |-> 0],
      openClose                    |-> [i \in 1 .. 1 |-> 0],
      attributedQuoteOptional      |-> [i \in 1 .. 1 |-> 0],
      timeInForce                  |-> [i \in 1 .. 1 |-> 0],
      cancelInsteadOfSlideOptional |-> [i \in 1 .. 1 |-> 0],
      displayInst                  |-> [i \in 1 .. 1 |-> 0],
      execInst                     |-> [i \in 1 .. 1 |-> 0],
      ordType                      |-> [i \in 1 .. 1 |-> 0],
      targetPartyId                |-> [i \in 1 .. 4 |-> 0],
      auctionId                    |-> [i \in 1 .. 4 |-> 0],
      clearingFirm                 |-> [i \in 1 .. 4 |-> 0],
      optionalData                 |-> [i \in 1 .. 16 |-> 0],
      routingFirmId                |-> [i \in 1 .. 4 |-> 0],
      aiq                          |-> [i \in 1 .. 3 |-> 0],
      side                         |-> [i \in 1 .. 1 |-> 0],
      pricePrice8Optional          |-> [i \in 1 .. 8 |-> 0],
      orderQty                     |-> [i \in 1 .. 4 |-> 0] ]

(* New Order Single Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderSingleMessage ==
    { ZeroNewOrderSingleMessage }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.accountAccountOptional = one] : one \in Sample(16) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.marketParticipantIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.clearingAccountOptional = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.customerOrFirm = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.openClose = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.attributedQuoteOptional = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.cancelInsteadOfSlideOptional = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.displayInst = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.targetPartyId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.auctionId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.clearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.optionalData = one] : one \in Sample(16) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.routingFirmId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.aiq = one] : one \in Sample(3) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.pricePrice8Optional = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.orderQty = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Cancel Replace Request Message: 100 bytes                         *)
(***************************************************************************)

OrderCancelReplaceRequestMessage ==
    [ accountAccountOptional       : Sample(16),
      instrumentId                 : Sample(4),
      marketParticipantIdOptional  : Sample(4),
      clOrdId                      : Sample(8),
      clearingAccountOptional      : Sample(4),
      origClOrdId                  : Sample(8),
      customerOrFirmOptional       : Sample(1),
      openCloseOptional            : Sample(1),
      attributedQuoteOptional      : Sample(1),
      timeInForceOptional          : Sample(1),
      cancelInsteadOfSlideOptional : Sample(1),
      displayInst                  : Sample(1),
      execInst                     : Sample(1),
      ordTypeOptional              : Sample(1),
      targetPartyId                : Sample(4),
      auctionId                    : Sample(4),
      clearingFirm                 : Sample(4),
      optionalData                 : Sample(16),
      routingFirmId                : Sample(4),
      aiq                          : Sample(3),
      sideOptional                 : Sample(1),
      pricePrice8Optional          : Sample(8),
      orderQty                     : Sample(4) ]

EncodeOrderCancelReplaceRequestMessage(message) ==
    message.accountAccountOptional
        \o message.instrumentId
        \o message.marketParticipantIdOptional
        \o message.clOrdId
        \o message.clearingAccountOptional
        \o message.origClOrdId
        \o message.customerOrFirmOptional
        \o message.openCloseOptional
        \o message.attributedQuoteOptional
        \o message.timeInForceOptional
        \o message.cancelInsteadOfSlideOptional
        \o message.displayInst
        \o message.execInst
        \o message.ordTypeOptional
        \o message.targetPartyId
        \o message.auctionId
        \o message.clearingFirm
        \o message.optionalData
        \o message.routingFirmId
        \o message.aiq
        \o message.sideOptional
        \o message.pricePrice8Optional
        \o message.orderQty

DecodeOrderCancelReplaceRequestMessage(bytes) ==
    LET accountAccountOptional == ReadBytes(bytes, 16) IN IF ~accountAccountOptional.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(accountAccountOptional.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET marketParticipantIdOptional == ReadBytes(instrumentId.rest, 4) IN IF ~marketParticipantIdOptional.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(marketParticipantIdOptional.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET clearingAccountOptional == ReadBytes(clOrdId.rest, 4) IN IF ~clearingAccountOptional.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clearingAccountOptional.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET customerOrFirmOptional == ReadBytes(origClOrdId.rest, 1) IN IF ~customerOrFirmOptional.ok THEN Fail ELSE
    LET openCloseOptional == ReadBytes(customerOrFirmOptional.rest, 1) IN IF ~openCloseOptional.ok THEN Fail ELSE
    LET attributedQuoteOptional == ReadBytes(openCloseOptional.rest, 1) IN IF ~attributedQuoteOptional.ok THEN Fail ELSE
    LET timeInForceOptional == ReadBytes(attributedQuoteOptional.rest, 1) IN IF ~timeInForceOptional.ok THEN Fail ELSE
    LET cancelInsteadOfSlideOptional == ReadBytes(timeInForceOptional.rest, 1) IN IF ~cancelInsteadOfSlideOptional.ok THEN Fail ELSE
    LET displayInst == ReadBytes(cancelInsteadOfSlideOptional.rest, 1) IN IF ~displayInst.ok THEN Fail ELSE
    LET execInst == ReadBytes(displayInst.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET ordTypeOptional == ReadBytes(execInst.rest, 1) IN IF ~ordTypeOptional.ok THEN Fail ELSE
    LET targetPartyId == ReadBytes(ordTypeOptional.rest, 4) IN IF ~targetPartyId.ok THEN Fail ELSE
    LET auctionId == ReadBytes(targetPartyId.rest, 4) IN IF ~auctionId.ok THEN Fail ELSE
    LET clearingFirm == ReadBytes(auctionId.rest, 4) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET optionalData == ReadBytes(clearingFirm.rest, 16) IN IF ~optionalData.ok THEN Fail ELSE
    LET routingFirmId == ReadBytes(optionalData.rest, 4) IN IF ~routingFirmId.ok THEN Fail ELSE
    LET aiq == ReadBytes(routingFirmId.rest, 3) IN IF ~aiq.ok THEN Fail ELSE
    LET sideOptional == ReadBytes(aiq.rest, 1) IN IF ~sideOptional.ok THEN Fail ELSE
    LET pricePrice8Optional == ReadBytes(sideOptional.rest, 8) IN IF ~pricePrice8Optional.ok THEN Fail ELSE
    LET orderQty == ReadBytes(pricePrice8Optional.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    Ok([ accountAccountOptional       |-> accountAccountOptional.value,
         instrumentId                 |-> instrumentId.value,
         marketParticipantIdOptional  |-> marketParticipantIdOptional.value,
         clOrdId                      |-> clOrdId.value,
         clearingAccountOptional      |-> clearingAccountOptional.value,
         origClOrdId                  |-> origClOrdId.value,
         customerOrFirmOptional       |-> customerOrFirmOptional.value,
         openCloseOptional            |-> openCloseOptional.value,
         attributedQuoteOptional      |-> attributedQuoteOptional.value,
         timeInForceOptional          |-> timeInForceOptional.value,
         cancelInsteadOfSlideOptional |-> cancelInsteadOfSlideOptional.value,
         displayInst                  |-> displayInst.value,
         execInst                     |-> execInst.value,
         ordTypeOptional              |-> ordTypeOptional.value,
         targetPartyId                |-> targetPartyId.value,
         auctionId                    |-> auctionId.value,
         clearingFirm                 |-> clearingFirm.value,
         optionalData                 |-> optionalData.value,
         routingFirmId                |-> routingFirmId.value,
         aiq                          |-> aiq.value,
         sideOptional                 |-> sideOptional.value,
         pricePrice8Optional          |-> pricePrice8Optional.value,
         orderQty                     |-> orderQty.value ], orderQty.rest)

ZeroOrderCancelReplaceRequestMessage ==
    [ accountAccountOptional       |-> [i \in 1 .. 16 |-> 0],
      instrumentId                 |-> [i \in 1 .. 4 |-> 0],
      marketParticipantIdOptional  |-> [i \in 1 .. 4 |-> 0],
      clOrdId                      |-> [i \in 1 .. 8 |-> 0],
      clearingAccountOptional      |-> [i \in 1 .. 4 |-> 0],
      origClOrdId                  |-> [i \in 1 .. 8 |-> 0],
      customerOrFirmOptional       |-> [i \in 1 .. 1 |-> 0],
      openCloseOptional            |-> [i \in 1 .. 1 |-> 0],
      attributedQuoteOptional      |-> [i \in 1 .. 1 |-> 0],
      timeInForceOptional          |-> [i \in 1 .. 1 |-> 0],
      cancelInsteadOfSlideOptional |-> [i \in 1 .. 1 |-> 0],
      displayInst                  |-> [i \in 1 .. 1 |-> 0],
      execInst                     |-> [i \in 1 .. 1 |-> 0],
      ordTypeOptional              |-> [i \in 1 .. 1 |-> 0],
      targetPartyId                |-> [i \in 1 .. 4 |-> 0],
      auctionId                    |-> [i \in 1 .. 4 |-> 0],
      clearingFirm                 |-> [i \in 1 .. 4 |-> 0],
      optionalData                 |-> [i \in 1 .. 16 |-> 0],
      routingFirmId                |-> [i \in 1 .. 4 |-> 0],
      aiq                          |-> [i \in 1 .. 3 |-> 0],
      sideOptional                 |-> [i \in 1 .. 1 |-> 0],
      pricePrice8Optional          |-> [i \in 1 .. 8 |-> 0],
      orderQty                     |-> [i \in 1 .. 4 |-> 0] ]

(* Order Cancel Replace Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelReplaceRequestMessage ==
    { ZeroOrderCancelReplaceRequestMessage }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.accountAccountOptional = one] : one \in Sample(16) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.marketParticipantIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.clearingAccountOptional = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.customerOrFirmOptional = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.openCloseOptional = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.attributedQuoteOptional = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.timeInForceOptional = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.cancelInsteadOfSlideOptional = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.displayInst = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.ordTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.targetPartyId = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.auctionId = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.clearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.optionalData = one] : one \in Sample(16) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.routingFirmId = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.aiq = one] : one \in Sample(3) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.sideOptional = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.pricePrice8Optional = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.orderQty = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Cancel Request Message: 24 bytes                                  *)
(***************************************************************************)

OrderCancelRequestMessage ==
    [ instrumentId                : Sample(4),
      marketParticipantIdOptional : Sample(4),
      clOrdId                     : Sample(8),
      origClOrdId                 : Sample(8) ]

EncodeOrderCancelRequestMessage(message) ==
    message.instrumentId
        \o message.marketParticipantIdOptional
        \o message.clOrdId
        \o message.origClOrdId

DecodeOrderCancelRequestMessage(bytes) ==
    LET instrumentId == ReadBytes(bytes, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET marketParticipantIdOptional == ReadBytes(instrumentId.rest, 4) IN IF ~marketParticipantIdOptional.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(marketParticipantIdOptional.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    Ok([ instrumentId                |-> instrumentId.value,
         marketParticipantIdOptional |-> marketParticipantIdOptional.value,
         clOrdId                     |-> clOrdId.value,
         origClOrdId                 |-> origClOrdId.value ], origClOrdId.rest)

ZeroOrderCancelRequestMessage ==
    [ instrumentId                |-> [i \in 1 .. 4 |-> 0],
      marketParticipantIdOptional |-> [i \in 1 .. 4 |-> 0],
      clOrdId                     |-> [i \in 1 .. 8 |-> 0],
      origClOrdId                 |-> [i \in 1 .. 8 |-> 0] ]

(* Order Cancel Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelRequestMessage ==
    { ZeroOrderCancelRequestMessage }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.marketParticipantIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.origClOrdId = one] : one \in Sample(8) }

(***************************************************************************)
(* Quote Updates Group: 15 bytes                                           *)
(***************************************************************************)

QuoteUpdatesGroup ==
    [ instrumentId        : Sample(4),
      side                : Sample(1),
      pricePrice4Optional : Sample(4),
      orderQtyOptional    : Sample(4),
      quoteType           : Sample(1),
      reserved            : Sample(1) ]

EncodeQuoteUpdatesGroup(message) ==
    message.instrumentId
        \o message.side
        \o message.pricePrice4Optional
        \o message.orderQtyOptional
        \o message.quoteType
        \o message.reserved

DecodeQuoteUpdatesGroup(bytes) ==
    LET instrumentId == ReadBytes(bytes, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET side == ReadBytes(instrumentId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET pricePrice4Optional == ReadBytes(side.rest, 4) IN IF ~pricePrice4Optional.ok THEN Fail ELSE
    LET orderQtyOptional == ReadBytes(pricePrice4Optional.rest, 4) IN IF ~orderQtyOptional.ok THEN Fail ELSE
    LET quoteType == ReadBytes(orderQtyOptional.rest, 1) IN IF ~quoteType.ok THEN Fail ELSE
    LET reserved == ReadBytes(quoteType.rest, 1) IN IF ~reserved.ok THEN Fail ELSE
    Ok([ instrumentId        |-> instrumentId.value,
         side                |-> side.value,
         pricePrice4Optional |-> pricePrice4Optional.value,
         orderQtyOptional    |-> orderQtyOptional.value,
         quoteType           |-> quoteType.value,
         reserved            |-> reserved.value ], reserved.rest)

ZeroQuoteUpdatesGroup ==
    [ instrumentId        |-> [i \in 1 .. 4 |-> 0],
      side                |-> [i \in 1 .. 1 |-> 0],
      pricePrice4Optional |-> [i \in 1 .. 4 |-> 0],
      orderQtyOptional    |-> [i \in 1 .. 4 |-> 0],
      quoteType           |-> [i \in 1 .. 1 |-> 0],
      reserved            |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Updates Group at zero, then each field in turn at the values it is checked at *)
CheckedQuoteUpdatesGroup ==
    { ZeroQuoteUpdatesGroup }
        \cup { [ZeroQuoteUpdatesGroup EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteUpdatesGroup EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroQuoteUpdatesGroup EXCEPT !.pricePrice4Optional = one] : one \in Sample(4) }
        \cup { [ZeroQuoteUpdatesGroup EXCEPT !.orderQtyOptional = one] : one \in Sample(4) }
        \cup { [ZeroQuoteUpdatesGroup EXCEPT !.quoteType = one] : one \in Sample(1) }
        \cup { [ZeroQuoteUpdatesGroup EXCEPT !.reserved = one] : one \in Sample(1) }

(* A run of Quote Updates Group, written one after another *)
RECURSIVE EncodeQuoteUpdatesGroupList(_)
EncodeQuoteUpdatesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeQuoteUpdatesGroup(Head(messages)) \o EncodeQuoteUpdatesGroupList(Tail(messages))

(* As many Quote Updates Group as the field that counts them says *)
RECURSIVE ReadQuoteUpdatesGroupList(_, _)
ReadQuoteUpdatesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeQuoteUpdatesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadQuoteUpdatesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Quote Updates Group of each kind, for the lists that carry them *)
OneQuoteUpdatesGroup == { ZeroQuoteUpdatesGroup }

(***************************************************************************)
(* Quote Updates Groups                                                    *)
(***************************************************************************)

QuoteUpdatesGroups ==
    [ blockLengthShort  : Sample(1),
      quoteUpdatesGroup : SampleLists(OneQuoteUpdatesGroup) ]

EncodeQuoteUpdatesGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.quoteUpdatesGroup), 1)
        \o EncodeQuoteUpdatesGroupList(message.quoteUpdatesGroup)

DecodeQuoteUpdatesGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET quoteUpdatesGroup == ReadQuoteUpdatesGroupList(numInGroup.rest, numInGroup.value) IN IF ~quoteUpdatesGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort  |-> blockLengthShort.value,
         quoteUpdatesGroup |-> quoteUpdatesGroup.value ], quoteUpdatesGroup.rest)

ZeroQuoteUpdatesGroups ==
    [ blockLengthShort  |-> [i \in 1 .. 1 |-> 0],
      quoteUpdatesGroup |-> << >> ]

(* Quote Updates Groups at zero, then each field in turn at the values it is checked at *)
CheckedQuoteUpdatesGroups ==
    { ZeroQuoteUpdatesGroups }
        \cup { [ZeroQuoteUpdatesGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroQuoteUpdatesGroups EXCEPT !.quoteUpdatesGroup = one] : one \in SampleLists(OneQuoteUpdatesGroup) }

(***************************************************************************)
(* New Bulk Quote Message                                                  *)
(***************************************************************************)

NewBulkQuoteMessage ==
    [ marketParticipantIdOptional  : Sample(4),
      customGroupIdOptional        : Sample(2),
      clOrdId                      : Sample(8),
      clearingAccountOptional      : Sample(4),
      cancelInsteadOfSlideOptional : Sample(1),
      sendTime                     : Sample(8),
      aiq                          : Sample(3),
      timeInForce                  : Sample(1),
      quoteUpdatesGroups           : QuoteUpdatesGroups ]

EncodeNewBulkQuoteMessage(message) ==
    message.marketParticipantIdOptional
        \o message.customGroupIdOptional
        \o message.clOrdId
        \o message.clearingAccountOptional
        \o message.cancelInsteadOfSlideOptional
        \o message.sendTime
        \o message.aiq
        \o message.timeInForce
        \o EncodeQuoteUpdatesGroups(message.quoteUpdatesGroups)

DecodeNewBulkQuoteMessage(bytes) ==
    LET marketParticipantIdOptional == ReadBytes(bytes, 4) IN IF ~marketParticipantIdOptional.ok THEN Fail ELSE
    LET customGroupIdOptional == ReadBytes(marketParticipantIdOptional.rest, 2) IN IF ~customGroupIdOptional.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(customGroupIdOptional.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET clearingAccountOptional == ReadBytes(clOrdId.rest, 4) IN IF ~clearingAccountOptional.ok THEN Fail ELSE
    LET cancelInsteadOfSlideOptional == ReadBytes(clearingAccountOptional.rest, 1) IN IF ~cancelInsteadOfSlideOptional.ok THEN Fail ELSE
    LET sendTime == ReadBytes(cancelInsteadOfSlideOptional.rest, 8) IN IF ~sendTime.ok THEN Fail ELSE
    LET aiq == ReadBytes(sendTime.rest, 3) IN IF ~aiq.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(aiq.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET quoteUpdatesGroups == DecodeQuoteUpdatesGroups(timeInForce.rest) IN IF ~quoteUpdatesGroups.ok THEN Fail ELSE
    Ok([ marketParticipantIdOptional  |-> marketParticipantIdOptional.value,
         customGroupIdOptional        |-> customGroupIdOptional.value,
         clOrdId                      |-> clOrdId.value,
         clearingAccountOptional      |-> clearingAccountOptional.value,
         cancelInsteadOfSlideOptional |-> cancelInsteadOfSlideOptional.value,
         sendTime                     |-> sendTime.value,
         aiq                          |-> aiq.value,
         timeInForce                  |-> timeInForce.value,
         quoteUpdatesGroups           |-> quoteUpdatesGroups.value ], quoteUpdatesGroups.rest)

ZeroNewBulkQuoteMessage ==
    [ marketParticipantIdOptional  |-> [i \in 1 .. 4 |-> 0],
      customGroupIdOptional        |-> [i \in 1 .. 2 |-> 0],
      clOrdId                      |-> [i \in 1 .. 8 |-> 0],
      clearingAccountOptional      |-> [i \in 1 .. 4 |-> 0],
      cancelInsteadOfSlideOptional |-> [i \in 1 .. 1 |-> 0],
      sendTime                     |-> [i \in 1 .. 8 |-> 0],
      aiq                          |-> [i \in 1 .. 3 |-> 0],
      timeInForce                  |-> [i \in 1 .. 1 |-> 0],
      quoteUpdatesGroups           |-> ZeroQuoteUpdatesGroups ]

(* New Bulk Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedNewBulkQuoteMessage ==
    { ZeroNewBulkQuoteMessage }
        \cup { [ZeroNewBulkQuoteMessage EXCEPT !.marketParticipantIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroNewBulkQuoteMessage EXCEPT !.customGroupIdOptional = one] : one \in Sample(2) }
        \cup { [ZeroNewBulkQuoteMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroNewBulkQuoteMessage EXCEPT !.clearingAccountOptional = one] : one \in Sample(4) }
        \cup { [ZeroNewBulkQuoteMessage EXCEPT !.cancelInsteadOfSlideOptional = one] : one \in Sample(1) }
        \cup { [ZeroNewBulkQuoteMessage EXCEPT !.sendTime = one] : one \in Sample(8) }
        \cup { [ZeroNewBulkQuoteMessage EXCEPT !.aiq = one] : one \in Sample(3) }
        \cup { [ZeroNewBulkQuoteMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroNewBulkQuoteMessage EXCEPT !.quoteUpdatesGroups = one] : one \in CheckedQuoteUpdatesGroups }

(***************************************************************************)
(* Mass Cancel Request Message: 27 bytes                                   *)
(***************************************************************************)

MassCancelRequestMessage ==
    [ underlyingIdOptional        : Sample(4),
      marketParticipantIdOptional : Sample(4),
      clOrdId                     : Sample(8),
      sendTime                    : Sample(8),
      ackStyleMassCancelAckStyle  : Sample(1),
      mpidFilter                  : Sample(1),
      bulkAction                  : Sample(1) ]

EncodeMassCancelRequestMessage(message) ==
    message.underlyingIdOptional
        \o message.marketParticipantIdOptional
        \o message.clOrdId
        \o message.sendTime
        \o message.ackStyleMassCancelAckStyle
        \o message.mpidFilter
        \o message.bulkAction

DecodeMassCancelRequestMessage(bytes) ==
    LET underlyingIdOptional == ReadBytes(bytes, 4) IN IF ~underlyingIdOptional.ok THEN Fail ELSE
    LET marketParticipantIdOptional == ReadBytes(underlyingIdOptional.rest, 4) IN IF ~marketParticipantIdOptional.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(marketParticipantIdOptional.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET sendTime == ReadBytes(clOrdId.rest, 8) IN IF ~sendTime.ok THEN Fail ELSE
    LET ackStyleMassCancelAckStyle == ReadBytes(sendTime.rest, 1) IN IF ~ackStyleMassCancelAckStyle.ok THEN Fail ELSE
    LET mpidFilter == ReadBytes(ackStyleMassCancelAckStyle.rest, 1) IN IF ~mpidFilter.ok THEN Fail ELSE
    LET bulkAction == ReadBytes(mpidFilter.rest, 1) IN IF ~bulkAction.ok THEN Fail ELSE
    Ok([ underlyingIdOptional        |-> underlyingIdOptional.value,
         marketParticipantIdOptional |-> marketParticipantIdOptional.value,
         clOrdId                     |-> clOrdId.value,
         sendTime                    |-> sendTime.value,
         ackStyleMassCancelAckStyle  |-> ackStyleMassCancelAckStyle.value,
         mpidFilter                  |-> mpidFilter.value,
         bulkAction                  |-> bulkAction.value ], bulkAction.rest)

ZeroMassCancelRequestMessage ==
    [ underlyingIdOptional        |-> [i \in 1 .. 4 |-> 0],
      marketParticipantIdOptional |-> [i \in 1 .. 4 |-> 0],
      clOrdId                     |-> [i \in 1 .. 8 |-> 0],
      sendTime                    |-> [i \in 1 .. 8 |-> 0],
      ackStyleMassCancelAckStyle  |-> [i \in 1 .. 1 |-> 0],
      mpidFilter                  |-> [i \in 1 .. 1 |-> 0],
      bulkAction                  |-> [i \in 1 .. 1 |-> 0] ]

(* Mass Cancel Request Message at zero, then each field in turn at the values it is checked at *)
CheckedMassCancelRequestMessage ==
    { ZeroMassCancelRequestMessage }
        \cup { [ZeroMassCancelRequestMessage EXCEPT !.underlyingIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroMassCancelRequestMessage EXCEPT !.marketParticipantIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroMassCancelRequestMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelRequestMessage EXCEPT !.sendTime = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelRequestMessage EXCEPT !.ackStyleMassCancelAckStyle = one] : one \in Sample(1) }
        \cup { [ZeroMassCancelRequestMessage EXCEPT !.mpidFilter = one] : one \in Sample(1) }
        \cup { [ZeroMassCancelRequestMessage EXCEPT !.bulkAction = one] : one \in Sample(1) }

(***************************************************************************)
(* Custom Group Ids Group: 2 bytes                                         *)
(***************************************************************************)

CustomGroupIdsGroup ==
    [ customGroupId : Sample(2) ]

EncodeCustomGroupIdsGroup(message) ==
    message.customGroupId

DecodeCustomGroupIdsGroup(bytes) ==
    LET customGroupId == ReadBytes(bytes, 2) IN IF ~customGroupId.ok THEN Fail ELSE
    Ok([ customGroupId |-> customGroupId.value ], customGroupId.rest)

ZeroCustomGroupIdsGroup ==
    [ customGroupId |-> [i \in 1 .. 2 |-> 0] ]

(* Custom Group Ids Group at zero, then each field in turn at the values it is checked at *)
CheckedCustomGroupIdsGroup ==
    { ZeroCustomGroupIdsGroup }
        \cup { [ZeroCustomGroupIdsGroup EXCEPT !.customGroupId = one] : one \in Sample(2) }

(* A run of Custom Group Ids Group, written one after another *)
RECURSIVE EncodeCustomGroupIdsGroupList(_)
EncodeCustomGroupIdsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeCustomGroupIdsGroup(Head(messages)) \o EncodeCustomGroupIdsGroupList(Tail(messages))

(* As many Custom Group Ids Group as the field that counts them says *)
RECURSIVE ReadCustomGroupIdsGroupList(_, _)
ReadCustomGroupIdsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeCustomGroupIdsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadCustomGroupIdsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Custom Group Ids Group of each kind, for the lists that carry them *)
OneCustomGroupIdsGroup == { ZeroCustomGroupIdsGroup }

(***************************************************************************)
(* Custom Group Ids Groups                                                 *)
(***************************************************************************)

CustomGroupIdsGroups ==
    [ blockLengthShort    : Sample(1),
      customGroupIdsGroup : SampleLists(OneCustomGroupIdsGroup) ]

EncodeCustomGroupIdsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.customGroupIdsGroup), 1)
        \o EncodeCustomGroupIdsGroupList(message.customGroupIdsGroup)

DecodeCustomGroupIdsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET customGroupIdsGroup == ReadCustomGroupIdsGroupList(numInGroup.rest, numInGroup.value) IN IF ~customGroupIdsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort    |-> blockLengthShort.value,
         customGroupIdsGroup |-> customGroupIdsGroup.value ], customGroupIdsGroup.rest)

ZeroCustomGroupIdsGroups ==
    [ blockLengthShort    |-> [i \in 1 .. 1 |-> 0],
      customGroupIdsGroup |-> << >> ]

(* Custom Group Ids Groups at zero, then each field in turn at the values it is checked at *)
CheckedCustomGroupIdsGroups ==
    { ZeroCustomGroupIdsGroups }
        \cup { [ZeroCustomGroupIdsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroCustomGroupIdsGroups EXCEPT !.customGroupIdsGroup = one] : one \in SampleLists(OneCustomGroupIdsGroup) }

(***************************************************************************)
(* Purge Request Message                                                   *)
(***************************************************************************)

PurgeRequestMessage ==
    [ underlyingIdOptional         : Sample(4),
      marketParticipantIdOptional  : Sample(4),
      clOrdId                      : Sample(8),
      sendTime                     : Sample(8),
      ackStylePurgeRequestAckStyle : Sample(1),
      bulkAction                   : Sample(1),
      customGroupIdsGroups         : CustomGroupIdsGroups ]

EncodePurgeRequestMessage(message) ==
    message.underlyingIdOptional
        \o message.marketParticipantIdOptional
        \o message.clOrdId
        \o message.sendTime
        \o message.ackStylePurgeRequestAckStyle
        \o message.bulkAction
        \o EncodeCustomGroupIdsGroups(message.customGroupIdsGroups)

DecodePurgeRequestMessage(bytes) ==
    LET underlyingIdOptional == ReadBytes(bytes, 4) IN IF ~underlyingIdOptional.ok THEN Fail ELSE
    LET marketParticipantIdOptional == ReadBytes(underlyingIdOptional.rest, 4) IN IF ~marketParticipantIdOptional.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(marketParticipantIdOptional.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET sendTime == ReadBytes(clOrdId.rest, 8) IN IF ~sendTime.ok THEN Fail ELSE
    LET ackStylePurgeRequestAckStyle == ReadBytes(sendTime.rest, 1) IN IF ~ackStylePurgeRequestAckStyle.ok THEN Fail ELSE
    LET bulkAction == ReadBytes(ackStylePurgeRequestAckStyle.rest, 1) IN IF ~bulkAction.ok THEN Fail ELSE
    LET customGroupIdsGroups == DecodeCustomGroupIdsGroups(bulkAction.rest) IN IF ~customGroupIdsGroups.ok THEN Fail ELSE
    Ok([ underlyingIdOptional         |-> underlyingIdOptional.value,
         marketParticipantIdOptional  |-> marketParticipantIdOptional.value,
         clOrdId                      |-> clOrdId.value,
         sendTime                     |-> sendTime.value,
         ackStylePurgeRequestAckStyle |-> ackStylePurgeRequestAckStyle.value,
         bulkAction                   |-> bulkAction.value,
         customGroupIdsGroups         |-> customGroupIdsGroups.value ], customGroupIdsGroups.rest)

ZeroPurgeRequestMessage ==
    [ underlyingIdOptional         |-> [i \in 1 .. 4 |-> 0],
      marketParticipantIdOptional  |-> [i \in 1 .. 4 |-> 0],
      clOrdId                      |-> [i \in 1 .. 8 |-> 0],
      sendTime                     |-> [i \in 1 .. 8 |-> 0],
      ackStylePurgeRequestAckStyle |-> [i \in 1 .. 1 |-> 0],
      bulkAction                   |-> [i \in 1 .. 1 |-> 0],
      customGroupIdsGroups         |-> ZeroCustomGroupIdsGroups ]

(* Purge Request Message at zero, then each field in turn at the values it is checked at *)
CheckedPurgeRequestMessage ==
    { ZeroPurgeRequestMessage }
        \cup { [ZeroPurgeRequestMessage EXCEPT !.underlyingIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroPurgeRequestMessage EXCEPT !.marketParticipantIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroPurgeRequestMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroPurgeRequestMessage EXCEPT !.sendTime = one] : one \in Sample(8) }
        \cup { [ZeroPurgeRequestMessage EXCEPT !.ackStylePurgeRequestAckStyle = one] : one \in Sample(1) }
        \cup { [ZeroPurgeRequestMessage EXCEPT !.bulkAction = one] : one \in Sample(1) }
        \cup { [ZeroPurgeRequestMessage EXCEPT !.customGroupIdsGroups = one] : one \in CheckedCustomGroupIdsGroups }

(***************************************************************************)
(* Risk Limit Update Request Message: 36 bytes                             *)
(***************************************************************************)

RiskLimitUpdateRequestMessage ==
    [ underlyingIdOptional        : Sample(4),
      marketParticipantIdOptional : Sample(4),
      clOrdId                     : Sample(8),
      riskControlOptional         : Sample(1),
      riskControlStatus           : Sample(1),
      timeLimit                   : Sample(8),
      percentageLimit             : Sample(4),
      countLimit                  : Sample(4),
      iocAttribution              : Sample(1),
      custCapacityWeight          : Sample(1) ]

EncodeRiskLimitUpdateRequestMessage(message) ==
    message.underlyingIdOptional
        \o message.marketParticipantIdOptional
        \o message.clOrdId
        \o message.riskControlOptional
        \o message.riskControlStatus
        \o message.timeLimit
        \o message.percentageLimit
        \o message.countLimit
        \o message.iocAttribution
        \o message.custCapacityWeight

DecodeRiskLimitUpdateRequestMessage(bytes) ==
    LET underlyingIdOptional == ReadBytes(bytes, 4) IN IF ~underlyingIdOptional.ok THEN Fail ELSE
    LET marketParticipantIdOptional == ReadBytes(underlyingIdOptional.rest, 4) IN IF ~marketParticipantIdOptional.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(marketParticipantIdOptional.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET riskControlOptional == ReadBytes(clOrdId.rest, 1) IN IF ~riskControlOptional.ok THEN Fail ELSE
    LET riskControlStatus == ReadBytes(riskControlOptional.rest, 1) IN IF ~riskControlStatus.ok THEN Fail ELSE
    LET timeLimit == ReadBytes(riskControlStatus.rest, 8) IN IF ~timeLimit.ok THEN Fail ELSE
    LET percentageLimit == ReadBytes(timeLimit.rest, 4) IN IF ~percentageLimit.ok THEN Fail ELSE
    LET countLimit == ReadBytes(percentageLimit.rest, 4) IN IF ~countLimit.ok THEN Fail ELSE
    LET iocAttribution == ReadBytes(countLimit.rest, 1) IN IF ~iocAttribution.ok THEN Fail ELSE
    LET custCapacityWeight == ReadBytes(iocAttribution.rest, 1) IN IF ~custCapacityWeight.ok THEN Fail ELSE
    Ok([ underlyingIdOptional        |-> underlyingIdOptional.value,
         marketParticipantIdOptional |-> marketParticipantIdOptional.value,
         clOrdId                     |-> clOrdId.value,
         riskControlOptional         |-> riskControlOptional.value,
         riskControlStatus           |-> riskControlStatus.value,
         timeLimit                   |-> timeLimit.value,
         percentageLimit             |-> percentageLimit.value,
         countLimit                  |-> countLimit.value,
         iocAttribution              |-> iocAttribution.value,
         custCapacityWeight          |-> custCapacityWeight.value ], custCapacityWeight.rest)

ZeroRiskLimitUpdateRequestMessage ==
    [ underlyingIdOptional        |-> [i \in 1 .. 4 |-> 0],
      marketParticipantIdOptional |-> [i \in 1 .. 4 |-> 0],
      clOrdId                     |-> [i \in 1 .. 8 |-> 0],
      riskControlOptional         |-> [i \in 1 .. 1 |-> 0],
      riskControlStatus           |-> [i \in 1 .. 1 |-> 0],
      timeLimit                   |-> [i \in 1 .. 8 |-> 0],
      percentageLimit             |-> [i \in 1 .. 4 |-> 0],
      countLimit                  |-> [i \in 1 .. 4 |-> 0],
      iocAttribution              |-> [i \in 1 .. 1 |-> 0],
      custCapacityWeight          |-> [i \in 1 .. 1 |-> 0] ]

(* Risk Limit Update Request Message at zero, then each field in turn at the values it is checked at *)
CheckedRiskLimitUpdateRequestMessage ==
    { ZeroRiskLimitUpdateRequestMessage }
        \cup { [ZeroRiskLimitUpdateRequestMessage EXCEPT !.underlyingIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroRiskLimitUpdateRequestMessage EXCEPT !.marketParticipantIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroRiskLimitUpdateRequestMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroRiskLimitUpdateRequestMessage EXCEPT !.riskControlOptional = one] : one \in Sample(1) }
        \cup { [ZeroRiskLimitUpdateRequestMessage EXCEPT !.riskControlStatus = one] : one \in Sample(1) }
        \cup { [ZeroRiskLimitUpdateRequestMessage EXCEPT !.timeLimit = one] : one \in Sample(8) }
        \cup { [ZeroRiskLimitUpdateRequestMessage EXCEPT !.percentageLimit = one] : one \in Sample(4) }
        \cup { [ZeroRiskLimitUpdateRequestMessage EXCEPT !.countLimit = one] : one \in Sample(4) }
        \cup { [ZeroRiskLimitUpdateRequestMessage EXCEPT !.iocAttribution = one] : one \in Sample(1) }
        \cup { [ZeroRiskLimitUpdateRequestMessage EXCEPT !.custCapacityWeight = one] : one \in Sample(1) }

(***************************************************************************)
(* Risk Action Request Message: 20 bytes                                   *)
(***************************************************************************)

RiskActionRequestMessage ==
    [ underlyingIdOptional        : Sample(4),
      marketParticipantIdOptional : Sample(4),
      clOrdId                     : Sample(8),
      riskControl                 : Sample(1),
      riskAction                  : Sample(1),
      customGroupIdOptional       : Sample(2) ]

EncodeRiskActionRequestMessage(message) ==
    message.underlyingIdOptional
        \o message.marketParticipantIdOptional
        \o message.clOrdId
        \o message.riskControl
        \o message.riskAction
        \o message.customGroupIdOptional

DecodeRiskActionRequestMessage(bytes) ==
    LET underlyingIdOptional == ReadBytes(bytes, 4) IN IF ~underlyingIdOptional.ok THEN Fail ELSE
    LET marketParticipantIdOptional == ReadBytes(underlyingIdOptional.rest, 4) IN IF ~marketParticipantIdOptional.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(marketParticipantIdOptional.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET riskControl == ReadBytes(clOrdId.rest, 1) IN IF ~riskControl.ok THEN Fail ELSE
    LET riskAction == ReadBytes(riskControl.rest, 1) IN IF ~riskAction.ok THEN Fail ELSE
    LET customGroupIdOptional == ReadBytes(riskAction.rest, 2) IN IF ~customGroupIdOptional.ok THEN Fail ELSE
    Ok([ underlyingIdOptional        |-> underlyingIdOptional.value,
         marketParticipantIdOptional |-> marketParticipantIdOptional.value,
         clOrdId                     |-> clOrdId.value,
         riskControl                 |-> riskControl.value,
         riskAction                  |-> riskAction.value,
         customGroupIdOptional       |-> customGroupIdOptional.value ], customGroupIdOptional.rest)

ZeroRiskActionRequestMessage ==
    [ underlyingIdOptional        |-> [i \in 1 .. 4 |-> 0],
      marketParticipantIdOptional |-> [i \in 1 .. 4 |-> 0],
      clOrdId                     |-> [i \in 1 .. 8 |-> 0],
      riskControl                 |-> [i \in 1 .. 1 |-> 0],
      riskAction                  |-> [i \in 1 .. 1 |-> 0],
      customGroupIdOptional       |-> [i \in 1 .. 2 |-> 0] ]

(* Risk Action Request Message at zero, then each field in turn at the values it is checked at *)
CheckedRiskActionRequestMessage ==
    { ZeroRiskActionRequestMessage }
        \cup { [ZeroRiskActionRequestMessage EXCEPT !.underlyingIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroRiskActionRequestMessage EXCEPT !.marketParticipantIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroRiskActionRequestMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroRiskActionRequestMessage EXCEPT !.riskControl = one] : one \in Sample(1) }
        \cup { [ZeroRiskActionRequestMessage EXCEPT !.riskAction = one] : one \in Sample(1) }
        \cup { [ZeroRiskActionRequestMessage EXCEPT !.customGroupIdOptional = one] : one \in Sample(2) }

(***************************************************************************)
(* Client Payload, selected by Schema Id and Template Id                   *)
(***************************************************************************)

LoginRequestMessageCode == <<20000, 1>>  \* 0x4e20, 0x01
ClientHeartbeatMessageCode == <<20000, 4>>  \* 0x4e20, 0x04
LogoutRequestMessageCode == <<20000, 5>>  \* 0x4e20, 0x05
SequencedMessageHeaderMessageCode == <<20000, 7>>  \* 0x4e20, 0x07
SubsessionJoinMessageCode == <<20000, 8>>  \* 0x4e20, 0x08
SubsessionLeaveMessageCode == <<20000, 10>>  \* 0x4e20, 0x0a
NewOrderSingleMessageCode == <<20001, 1>>  \* 0x4e21, 0x01
OrderCancelReplaceRequestMessageCode == <<20001, 2>>  \* 0x4e21, 0x02
OrderCancelRequestMessageCode == <<20001, 3>>  \* 0x4e21, 0x03
NewBulkQuoteMessageCode == <<20001, 4>>  \* 0x4e21, 0x04
MassCancelRequestMessageCode == <<20001, 5>>  \* 0x4e21, 0x05
PurgeRequestMessageCode == <<20001, 6>>  \* 0x4e21, 0x06
RiskLimitUpdateRequestMessageCode == <<20001, 51>>  \* 0x4e21, 0x33
RiskActionRequestMessageCode == <<20001, 52>>  \* 0x4e21, 0x34

ClientPayload ==
    [ tag : {LoginRequestMessageCode}, body : LoginRequestMessage ]
        \cup [ tag : {ClientHeartbeatMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {LogoutRequestMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {SequencedMessageHeaderMessageCode}, body : SequencedMessageHeaderMessage ]
        \cup [ tag : {SubsessionJoinMessageCode}, body : SubsessionJoinMessage ]
        \cup [ tag : {SubsessionLeaveMessageCode}, body : SubsessionLeaveMessage ]
        \cup [ tag : {NewOrderSingleMessageCode}, body : NewOrderSingleMessage ]
        \cup [ tag : {OrderCancelReplaceRequestMessageCode}, body : OrderCancelReplaceRequestMessage ]
        \cup [ tag : {OrderCancelRequestMessageCode}, body : OrderCancelRequestMessage ]
        \cup [ tag : {NewBulkQuoteMessageCode}, body : NewBulkQuoteMessage ]
        \cup [ tag : {MassCancelRequestMessageCode}, body : MassCancelRequestMessage ]
        \cup [ tag : {PurgeRequestMessageCode}, body : PurgeRequestMessage ]
        \cup [ tag : {RiskLimitUpdateRequestMessageCode}, body : RiskLimitUpdateRequestMessage ]
        \cup [ tag : {RiskActionRequestMessageCode}, body : RiskActionRequestMessage ]

EncodeClientPayload(message) ==
    CASE message.tag = LoginRequestMessageCode -> EncodeLoginRequestMessage(message.body)
      [] message.tag = ClientHeartbeatMessageCode -> << >>
      [] message.tag = LogoutRequestMessageCode -> << >>
      [] message.tag = SequencedMessageHeaderMessageCode -> EncodeSequencedMessageHeaderMessage(message.body)
      [] message.tag = SubsessionJoinMessageCode -> EncodeSubsessionJoinMessage(message.body)
      [] message.tag = SubsessionLeaveMessageCode -> EncodeSubsessionLeaveMessage(message.body)
      [] message.tag = NewOrderSingleMessageCode -> EncodeNewOrderSingleMessage(message.body)
      [] message.tag = OrderCancelReplaceRequestMessageCode -> EncodeOrderCancelReplaceRequestMessage(message.body)
      [] message.tag = OrderCancelRequestMessageCode -> EncodeOrderCancelRequestMessage(message.body)
      [] message.tag = NewBulkQuoteMessageCode -> EncodeNewBulkQuoteMessage(message.body)
      [] message.tag = MassCancelRequestMessageCode -> EncodeMassCancelRequestMessage(message.body)
      [] message.tag = PurgeRequestMessageCode -> EncodePurgeRequestMessage(message.body)
      [] message.tag = RiskLimitUpdateRequestMessageCode -> EncodeRiskLimitUpdateRequestMessage(message.body)
      [] message.tag = RiskActionRequestMessageCode -> EncodeRiskActionRequestMessage(message.body)

DecodeClientPayload(schemaId, templateId, bytes) ==
    LET read ==
            CASE <<schemaId, templateId>> = LoginRequestMessageCode -> DecodeLoginRequestMessage(bytes)
              [] <<schemaId, templateId>> = ClientHeartbeatMessageCode -> Ok([empty |-> 0], bytes)
              [] <<schemaId, templateId>> = LogoutRequestMessageCode -> Ok([empty |-> 0], bytes)
              [] <<schemaId, templateId>> = SequencedMessageHeaderMessageCode -> DecodeSequencedMessageHeaderMessage(bytes)
              [] <<schemaId, templateId>> = SubsessionJoinMessageCode -> DecodeSubsessionJoinMessage(bytes)
              [] <<schemaId, templateId>> = SubsessionLeaveMessageCode -> DecodeSubsessionLeaveMessage(bytes)
              [] <<schemaId, templateId>> = NewOrderSingleMessageCode -> DecodeNewOrderSingleMessage(bytes)
              [] <<schemaId, templateId>> = OrderCancelReplaceRequestMessageCode -> DecodeOrderCancelReplaceRequestMessage(bytes)
              [] <<schemaId, templateId>> = OrderCancelRequestMessageCode -> DecodeOrderCancelRequestMessage(bytes)
              [] <<schemaId, templateId>> = NewBulkQuoteMessageCode -> DecodeNewBulkQuoteMessage(bytes)
              [] <<schemaId, templateId>> = MassCancelRequestMessageCode -> DecodeMassCancelRequestMessage(bytes)
              [] <<schemaId, templateId>> = PurgeRequestMessageCode -> DecodePurgeRequestMessage(bytes)
              [] <<schemaId, templateId>> = RiskLimitUpdateRequestMessageCode -> DecodeRiskLimitUpdateRequestMessage(bytes)
              [] <<schemaId, templateId>> = RiskActionRequestMessageCode -> DecodeRiskActionRequestMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> <<schemaId, templateId>>, body |-> read.value], read.rest)

ZeroClientPayload == [tag |-> LoginRequestMessageCode, body |-> ZeroLoginRequestMessage]

(* Each Client Payload in turn, at the values the message it names is checked at *)
CheckedClientPayload ==
    { [tag |-> LoginRequestMessageCode, body |-> one] : one \in CheckedLoginRequestMessage }
        \cup { [tag |-> ClientHeartbeatMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> LogoutRequestMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> SequencedMessageHeaderMessageCode, body |-> one] : one \in CheckedSequencedMessageHeaderMessage }
        \cup { [tag |-> SubsessionJoinMessageCode, body |-> one] : one \in CheckedSubsessionJoinMessage }
        \cup { [tag |-> SubsessionLeaveMessageCode, body |-> one] : one \in CheckedSubsessionLeaveMessage }
        \cup { [tag |-> NewOrderSingleMessageCode, body |-> one] : one \in CheckedNewOrderSingleMessage }
        \cup { [tag |-> OrderCancelReplaceRequestMessageCode, body |-> one] : one \in CheckedOrderCancelReplaceRequestMessage }
        \cup { [tag |-> OrderCancelRequestMessageCode, body |-> one] : one \in CheckedOrderCancelRequestMessage }
        \cup { [tag |-> NewBulkQuoteMessageCode, body |-> one] : one \in CheckedNewBulkQuoteMessage }
        \cup { [tag |-> MassCancelRequestMessageCode, body |-> one] : one \in CheckedMassCancelRequestMessage }
        \cup { [tag |-> PurgeRequestMessageCode, body |-> one] : one \in CheckedPurgeRequestMessage }
        \cup { [tag |-> RiskLimitUpdateRequestMessageCode, body |-> one] : one \in CheckedRiskLimitUpdateRequestMessage }
        \cup { [tag |-> RiskActionRequestMessageCode, body |-> one] : one \in CheckedRiskActionRequestMessage }

(***************************************************************************)
(* Client Sbe Message, framed by Packet Length                             *)
(***************************************************************************)

ClientSbeMessage ==
    [ blockLength   : Sample(2),
      version       : Sample(2),
      clientPayload : ClientPayload ]

EncodeClientSbeMessageBody(message) ==
    message.blockLength
        \o EncodeUIntLE(message.clientPayload.tag[2], 2)
        \o EncodeUIntLE(message.clientPayload.tag[1], 2)
        \o message.version
        \o EncodeClientPayload(message.clientPayload)

(* Packet Length counts the bytes it frames, so it is written from them *)
EncodeClientSbeMessage(message) ==
    LET body == EncodeClientSbeMessageBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeClientSbeMessageBody(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET templateId == ReadUIntLE(blockLength.rest, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadUIntLE(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET clientPayload == DecodeClientPayload(schemaId.value, templateId.value, version.rest) IN IF ~clientPayload.ok THEN Fail ELSE
    Ok([ blockLength   |-> blockLength.value,
         version       |-> version.value,
         clientPayload |-> clientPayload.value ], clientPayload.rest)

DecodeClientSbeMessage(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeClientSbeMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroClientSbeMessage ==
    [ blockLength   |-> [i \in 1 .. 2 |-> 0],
      version       |-> [i \in 1 .. 2 |-> 0],
      clientPayload |-> ZeroClientPayload ]

(* Client Sbe Message at zero, then each field in turn at the values it is checked at *)
CheckedClientSbeMessage ==
    { ZeroClientSbeMessage }
        \cup { [ZeroClientSbeMessage EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroClientSbeMessage EXCEPT !.version = one] : one \in Sample(2) }
        \cup { [ZeroClientSbeMessage EXCEPT !.clientPayload = one] : one \in CheckedClientPayload }

(* A run of Client Sbe Message, written one after another *)
RECURSIVE EncodeClientSbeMessageList(_)
EncodeClientSbeMessageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeClientSbeMessage(Head(messages)) \o EncodeClientSbeMessageList(Tail(messages))

(* As many Client Sbe Message as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadClientSbeMessageAll(_)
ReadClientSbeMessageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeClientSbeMessage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadClientSbeMessageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Client Sbe Message of each kind, for the lists that carry them *)
OneClientSbeMessage ==
    { [ZeroClientSbeMessage EXCEPT !.clientPayload = [tag |-> LoginRequestMessageCode, body |-> ZeroLoginRequestMessage]],
      [ZeroClientSbeMessage EXCEPT !.clientPayload = [tag |-> ClientHeartbeatMessageCode, body |-> [empty |-> 0]]],
      [ZeroClientSbeMessage EXCEPT !.clientPayload = [tag |-> LogoutRequestMessageCode, body |-> [empty |-> 0]]],
      [ZeroClientSbeMessage EXCEPT !.clientPayload = [tag |-> SequencedMessageHeaderMessageCode, body |-> ZeroSequencedMessageHeaderMessage]],
      [ZeroClientSbeMessage EXCEPT !.clientPayload = [tag |-> SubsessionJoinMessageCode, body |-> ZeroSubsessionJoinMessage]],
      [ZeroClientSbeMessage EXCEPT !.clientPayload = [tag |-> SubsessionLeaveMessageCode, body |-> ZeroSubsessionLeaveMessage]],
      [ZeroClientSbeMessage EXCEPT !.clientPayload = [tag |-> NewOrderSingleMessageCode, body |-> ZeroNewOrderSingleMessage]],
      [ZeroClientSbeMessage EXCEPT !.clientPayload = [tag |-> OrderCancelReplaceRequestMessageCode, body |-> ZeroOrderCancelReplaceRequestMessage]],
      [ZeroClientSbeMessage EXCEPT !.clientPayload = [tag |-> OrderCancelRequestMessageCode, body |-> ZeroOrderCancelRequestMessage]],
      [ZeroClientSbeMessage EXCEPT !.clientPayload = [tag |-> NewBulkQuoteMessageCode, body |-> ZeroNewBulkQuoteMessage]],
      [ZeroClientSbeMessage EXCEPT !.clientPayload = [tag |-> MassCancelRequestMessageCode, body |-> ZeroMassCancelRequestMessage]],
      [ZeroClientSbeMessage EXCEPT !.clientPayload = [tag |-> PurgeRequestMessageCode, body |-> ZeroPurgeRequestMessage]],
      [ZeroClientSbeMessage EXCEPT !.clientPayload = [tag |-> RiskLimitUpdateRequestMessageCode, body |-> ZeroRiskLimitUpdateRequestMessage]],
      [ZeroClientSbeMessage EXCEPT !.clientPayload = [tag |-> RiskActionRequestMessageCode, body |-> ZeroRiskActionRequestMessage]] }

(***************************************************************************)
(* Client Packet                                                           *)
(***************************************************************************)

ClientPacket ==
    [ clientSbeMessage : SampleLists(OneClientSbeMessage) ]

EncodeClientPacket(message) ==
    EncodeClientSbeMessageList(message.clientSbeMessage)

DecodeClientPacket(bytes) ==
    LET clientSbeMessage == ReadClientSbeMessageAll(bytes) IN IF ~clientSbeMessage.ok THEN Fail ELSE
    Ok([ clientSbeMessage |-> clientSbeMessage.value ], clientSbeMessage.rest)

ZeroClientPacket ==
    [ clientSbeMessage |-> << >> ]

(* Client Packet at zero, then each field in turn at the values it is checked at *)
CheckedClientPacket ==
    { ZeroClientPacket }
        \cup { [ZeroClientPacket EXCEPT !.clientSbeMessage = one] : one \in SampleLists(OneClientSbeMessage) }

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

(* Every Login Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginRequestMessage ==
    \A message \in CheckedLoginRequestMessage :
        LET read == DecodeLoginRequestMessage(EncodeLoginRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sequenced Message Header Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSequencedMessageHeaderMessage ==
    \A message \in CheckedSequencedMessageHeaderMessage :
        LET read == DecodeSequencedMessageHeaderMessage(EncodeSequencedMessageHeaderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Subsession Join Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSubsessionJoinMessage ==
    \A message \in CheckedSubsessionJoinMessage :
        LET read == DecodeSubsessionJoinMessage(EncodeSubsessionJoinMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Subsession Leave Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSubsessionLeaveMessage ==
    \A message \in CheckedSubsessionLeaveMessage :
        LET read == DecodeSubsessionLeaveMessage(EncodeSubsessionLeaveMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Single Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderSingleMessage ==
    \A message \in CheckedNewOrderSingleMessage :
        LET read == DecodeNewOrderSingleMessage(EncodeNewOrderSingleMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancel Replace Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancelReplaceRequestMessage ==
    \A message \in CheckedOrderCancelReplaceRequestMessage :
        LET read == DecodeOrderCancelReplaceRequestMessage(EncodeOrderCancelReplaceRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancel Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancelRequestMessage ==
    \A message \in CheckedOrderCancelRequestMessage :
        LET read == DecodeOrderCancelRequestMessage(EncodeOrderCancelRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Updates Group decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteUpdatesGroup ==
    \A message \in CheckedQuoteUpdatesGroup :
        LET read == DecodeQuoteUpdatesGroup(EncodeQuoteUpdatesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Updates Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteUpdatesGroups ==
    \A message \in CheckedQuoteUpdatesGroups :
        LET read == DecodeQuoteUpdatesGroups(EncodeQuoteUpdatesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Bulk Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewBulkQuoteMessage ==
    \A message \in CheckedNewBulkQuoteMessage :
        LET read == DecodeNewBulkQuoteMessage(EncodeNewBulkQuoteMessage(message))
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

(* Every Custom Group Ids Group decodes back to what was encoded, and leaves nothing over *)
RoundTripCustomGroupIdsGroup ==
    \A message \in CheckedCustomGroupIdsGroup :
        LET read == DecodeCustomGroupIdsGroup(EncodeCustomGroupIdsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Custom Group Ids Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripCustomGroupIdsGroups ==
    \A message \in CheckedCustomGroupIdsGroups :
        LET read == DecodeCustomGroupIdsGroups(EncodeCustomGroupIdsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Purge Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPurgeRequestMessage ==
    \A message \in CheckedPurgeRequestMessage :
        LET read == DecodePurgeRequestMessage(EncodePurgeRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Risk Limit Update Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRiskLimitUpdateRequestMessage ==
    \A message \in CheckedRiskLimitUpdateRequestMessage :
        LET read == DecodeRiskLimitUpdateRequestMessage(EncodeRiskLimitUpdateRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Risk Action Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRiskActionRequestMessage ==
    \A message \in CheckedRiskActionRequestMessage :
        LET read == DecodeRiskActionRequestMessage(EncodeRiskActionRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Client Sbe Message decodes back to what was encoded, and leaves nothing over *)
RoundTripClientSbeMessage ==
    \A message \in CheckedClientSbeMessage :
        LET read == DecodeClientSbeMessage(EncodeClientSbeMessage(message))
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

(* A Client Payload is selected by the Schema Id it is written under *)
SelectsClientPayload ==
    \A message \in CheckedClientPayload :
        LET sent == EncodeClientPayload(message)
            read == DecodeClientPayload(message.tag[1], message.tag[2], sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Packet Length is written from the bytes it frames *)
FramesClientSbeMessage ==
    \A message \in CheckedClientSbeMessage :
        LET bytes == EncodeClientSbeMessage(message)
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

(* Login Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginRequestMessage ==
    << [ value |-> [ logonId |-> Placed(1, 16),
                     token   |-> Placed(17, 32) ],
         sent  |-> Placed(1, 48) ] >>

(* Login Request Message writes every byte where the model places it, and reads it from there *)
LayoutLoginRequestMessage ==
    \A at \in DOMAIN LaidLoginRequestMessage :
        LET laid == LaidLoginRequestMessage[at]
            read == DecodeLoginRequestMessage(laid.sent)
        IN  /\ EncodeLoginRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sequenced Message Header Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSequencedMessageHeaderMessage ==
    << [ value |-> [ subsessionId |-> Placed(1, 8),
                     sequence     |-> Placed(9, 4),
                     timestamp    |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Sequenced Message Header Message writes every byte where the model places it, and reads it from there *)
LayoutSequencedMessageHeaderMessage ==
    \A at \in DOMAIN LaidSequencedMessageHeaderMessage :
        LET laid == LaidSequencedMessageHeaderMessage[at]
            read == DecodeSequencedMessageHeaderMessage(laid.sent)
        IN  /\ EncodeSequencedMessageHeaderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Subsession Join Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSubsessionJoinMessage ==
    << [ value |-> [ subsessionId  |-> Placed(1, 8),
                     startSequence |-> Placed(9, 4),
                     endSequence   |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Subsession Join Message writes every byte where the model places it, and reads it from there *)
LayoutSubsessionJoinMessage ==
    \A at \in DOMAIN LaidSubsessionJoinMessage :
        LET laid == LaidSubsessionJoinMessage[at]
            read == DecodeSubsessionJoinMessage(laid.sent)
        IN  /\ EncodeSubsessionJoinMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Subsession Leave Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSubsessionLeaveMessage ==
    << [ value |-> [ subsessionId |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Subsession Leave Message writes every byte where the model places it, and reads it from there *)
LayoutSubsessionLeaveMessage ==
    \A at \in DOMAIN LaidSubsessionLeaveMessage :
        LET laid == LaidSubsessionLeaveMessage[at]
            read == DecodeSubsessionLeaveMessage(laid.sent)
        IN  /\ EncodeSubsessionLeaveMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Single Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderSingleMessage ==
    << [ value |-> [ accountAccountOptional       |-> Placed(1, 16),
                     instrumentId                 |-> Placed(17, 4),
                     marketParticipantIdOptional  |-> Placed(21, 4),
                     clOrdId                      |-> Placed(25, 8),
                     clearingAccountOptional      |-> Placed(33, 4),
                     customerOrFirm               |-> Placed(37, 1),
                     openClose                    |-> Placed(38, 1),
                     attributedQuoteOptional      |-> Placed(39, 1),
                     timeInForce                  |-> Placed(40, 1),
                     cancelInsteadOfSlideOptional |-> Placed(41, 1),
                     displayInst                  |-> Placed(42, 1),
                     execInst                     |-> Placed(43, 1),
                     ordType                      |-> Placed(44, 1),
                     targetPartyId                |-> Placed(45, 4),
                     auctionId                    |-> Placed(49, 4),
                     clearingFirm                 |-> Placed(53, 4),
                     optionalData                 |-> Placed(57, 16),
                     routingFirmId                |-> Placed(73, 4),
                     aiq                          |-> Placed(77, 3),
                     side                         |-> Placed(80, 1),
                     pricePrice8Optional          |-> Placed(81, 8),
                     orderQty                     |-> Placed(89, 4) ],
         sent  |-> Placed(1, 92) ] >>

(* New Order Single Message writes every byte where the model places it, and reads it from there *)
LayoutNewOrderSingleMessage ==
    \A at \in DOMAIN LaidNewOrderSingleMessage :
        LET laid == LaidNewOrderSingleMessage[at]
            read == DecodeNewOrderSingleMessage(laid.sent)
        IN  /\ EncodeNewOrderSingleMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel Replace Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelReplaceRequestMessage ==
    << [ value |-> [ accountAccountOptional       |-> Placed(1, 16),
                     instrumentId                 |-> Placed(17, 4),
                     marketParticipantIdOptional  |-> Placed(21, 4),
                     clOrdId                      |-> Placed(25, 8),
                     clearingAccountOptional      |-> Placed(33, 4),
                     origClOrdId                  |-> Placed(37, 8),
                     customerOrFirmOptional       |-> Placed(45, 1),
                     openCloseOptional            |-> Placed(46, 1),
                     attributedQuoteOptional      |-> Placed(47, 1),
                     timeInForceOptional          |-> Placed(48, 1),
                     cancelInsteadOfSlideOptional |-> Placed(49, 1),
                     displayInst                  |-> Placed(50, 1),
                     execInst                     |-> Placed(51, 1),
                     ordTypeOptional              |-> Placed(52, 1),
                     targetPartyId                |-> Placed(53, 4),
                     auctionId                    |-> Placed(57, 4),
                     clearingFirm                 |-> Placed(61, 4),
                     optionalData                 |-> Placed(65, 16),
                     routingFirmId                |-> Placed(81, 4),
                     aiq                          |-> Placed(85, 3),
                     sideOptional                 |-> Placed(88, 1),
                     pricePrice8Optional          |-> Placed(89, 8),
                     orderQty                     |-> Placed(97, 4) ],
         sent  |-> Placed(1, 100) ] >>

(* Order Cancel Replace Request Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelReplaceRequestMessage ==
    \A at \in DOMAIN LaidOrderCancelReplaceRequestMessage :
        LET laid == LaidOrderCancelReplaceRequestMessage[at]
            read == DecodeOrderCancelReplaceRequestMessage(laid.sent)
        IN  /\ EncodeOrderCancelReplaceRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelRequestMessage ==
    << [ value |-> [ instrumentId                |-> Placed(1, 4),
                     marketParticipantIdOptional |-> Placed(5, 4),
                     clOrdId                     |-> Placed(9, 8),
                     origClOrdId                 |-> Placed(17, 8) ],
         sent  |-> Placed(1, 24) ] >>

(* Order Cancel Request Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelRequestMessage ==
    \A at \in DOMAIN LaidOrderCancelRequestMessage :
        LET laid == LaidOrderCancelRequestMessage[at]
            read == DecodeOrderCancelRequestMessage(laid.sent)
        IN  /\ EncodeOrderCancelRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Updates Group laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteUpdatesGroup ==
    << [ value |-> [ instrumentId        |-> Placed(1, 4),
                     side                |-> Placed(5, 1),
                     pricePrice4Optional |-> Placed(6, 4),
                     orderQtyOptional    |-> Placed(10, 4),
                     quoteType           |-> Placed(14, 1),
                     reserved            |-> Placed(15, 1) ],
         sent  |-> Placed(1, 15) ] >>

(* Quote Updates Group writes every byte where the model places it, and reads it from there *)
LayoutQuoteUpdatesGroup ==
    \A at \in DOMAIN LaidQuoteUpdatesGroup :
        LET laid == LaidQuoteUpdatesGroup[at]
            read == DecodeQuoteUpdatesGroup(laid.sent)
        IN  /\ EncodeQuoteUpdatesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Updates Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteUpdatesGroups ==
    << [ value |-> [ blockLengthShort  |-> Placed(1, 1),
                     quoteUpdatesGroup |-> <<LaidQuoteUpdatesGroup[1].value, LaidQuoteUpdatesGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidQuoteUpdatesGroup[1].sent \o LaidQuoteUpdatesGroup[1].sent ] >>

(* Quote Updates Groups writes every byte where the model places it, and reads it from there *)
LayoutQuoteUpdatesGroups ==
    \A at \in DOMAIN LaidQuoteUpdatesGroups :
        LET laid == LaidQuoteUpdatesGroups[at]
            read == DecodeQuoteUpdatesGroups(laid.sent)
        IN  /\ EncodeQuoteUpdatesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Bulk Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewBulkQuoteMessage ==
    << [ value |-> [ marketParticipantIdOptional  |-> Placed(1, 4),
                     customGroupIdOptional        |-> Placed(5, 2),
                     clOrdId                      |-> Placed(7, 8),
                     clearingAccountOptional      |-> Placed(15, 4),
                     cancelInsteadOfSlideOptional |-> Placed(19, 1),
                     sendTime                     |-> Placed(20, 8),
                     aiq                          |-> Placed(28, 3),
                     timeInForce                  |-> Placed(31, 1),
                     quoteUpdatesGroups           |-> LaidQuoteUpdatesGroups[1].value ],
         sent  |-> Placed(1, 31) \o LaidQuoteUpdatesGroups[1].sent ] >>

(* New Bulk Quote Message writes every byte where the model places it, and reads it from there *)
LayoutNewBulkQuoteMessage ==
    \A at \in DOMAIN LaidNewBulkQuoteMessage :
        LET laid == LaidNewBulkQuoteMessage[at]
            read == DecodeNewBulkQuoteMessage(laid.sent)
        IN  /\ EncodeNewBulkQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Cancel Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassCancelRequestMessage ==
    << [ value |-> [ underlyingIdOptional        |-> Placed(1, 4),
                     marketParticipantIdOptional |-> Placed(5, 4),
                     clOrdId                     |-> Placed(9, 8),
                     sendTime                    |-> Placed(17, 8),
                     ackStyleMassCancelAckStyle  |-> Placed(25, 1),
                     mpidFilter                  |-> Placed(26, 1),
                     bulkAction                  |-> Placed(27, 1) ],
         sent  |-> Placed(1, 27) ] >>

(* Mass Cancel Request Message writes every byte where the model places it, and reads it from there *)
LayoutMassCancelRequestMessage ==
    \A at \in DOMAIN LaidMassCancelRequestMessage :
        LET laid == LaidMassCancelRequestMessage[at]
            read == DecodeMassCancelRequestMessage(laid.sent)
        IN  /\ EncodeMassCancelRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Custom Group Ids Group laid out: what each field holds, and the bytes the model sends it as *)
LaidCustomGroupIdsGroup ==
    << [ value |-> [ customGroupId |-> Placed(1, 2) ],
         sent  |-> Placed(1, 2) ] >>

(* Custom Group Ids Group writes every byte where the model places it, and reads it from there *)
LayoutCustomGroupIdsGroup ==
    \A at \in DOMAIN LaidCustomGroupIdsGroup :
        LET laid == LaidCustomGroupIdsGroup[at]
            read == DecodeCustomGroupIdsGroup(laid.sent)
        IN  /\ EncodeCustomGroupIdsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Custom Group Ids Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidCustomGroupIdsGroups ==
    << [ value |-> [ blockLengthShort    |-> Placed(1, 1),
                     customGroupIdsGroup |-> <<LaidCustomGroupIdsGroup[1].value, LaidCustomGroupIdsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidCustomGroupIdsGroup[1].sent \o LaidCustomGroupIdsGroup[1].sent ] >>

(* Custom Group Ids Groups writes every byte where the model places it, and reads it from there *)
LayoutCustomGroupIdsGroups ==
    \A at \in DOMAIN LaidCustomGroupIdsGroups :
        LET laid == LaidCustomGroupIdsGroups[at]
            read == DecodeCustomGroupIdsGroups(laid.sent)
        IN  /\ EncodeCustomGroupIdsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Purge Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPurgeRequestMessage ==
    << [ value |-> [ underlyingIdOptional         |-> Placed(1, 4),
                     marketParticipantIdOptional  |-> Placed(5, 4),
                     clOrdId                      |-> Placed(9, 8),
                     sendTime                     |-> Placed(17, 8),
                     ackStylePurgeRequestAckStyle |-> Placed(25, 1),
                     bulkAction                   |-> Placed(26, 1),
                     customGroupIdsGroups         |-> LaidCustomGroupIdsGroups[1].value ],
         sent  |-> Placed(1, 26) \o LaidCustomGroupIdsGroups[1].sent ] >>

(* Purge Request Message writes every byte where the model places it, and reads it from there *)
LayoutPurgeRequestMessage ==
    \A at \in DOMAIN LaidPurgeRequestMessage :
        LET laid == LaidPurgeRequestMessage[at]
            read == DecodePurgeRequestMessage(laid.sent)
        IN  /\ EncodePurgeRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Risk Limit Update Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRiskLimitUpdateRequestMessage ==
    << [ value |-> [ underlyingIdOptional        |-> Placed(1, 4),
                     marketParticipantIdOptional |-> Placed(5, 4),
                     clOrdId                     |-> Placed(9, 8),
                     riskControlOptional         |-> Placed(17, 1),
                     riskControlStatus           |-> Placed(18, 1),
                     timeLimit                   |-> Placed(19, 8),
                     percentageLimit             |-> Placed(27, 4),
                     countLimit                  |-> Placed(31, 4),
                     iocAttribution              |-> Placed(35, 1),
                     custCapacityWeight          |-> Placed(36, 1) ],
         sent  |-> Placed(1, 36) ] >>

(* Risk Limit Update Request Message writes every byte where the model places it, and reads it from there *)
LayoutRiskLimitUpdateRequestMessage ==
    \A at \in DOMAIN LaidRiskLimitUpdateRequestMessage :
        LET laid == LaidRiskLimitUpdateRequestMessage[at]
            read == DecodeRiskLimitUpdateRequestMessage(laid.sent)
        IN  /\ EncodeRiskLimitUpdateRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Risk Action Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRiskActionRequestMessage ==
    << [ value |-> [ underlyingIdOptional        |-> Placed(1, 4),
                     marketParticipantIdOptional |-> Placed(5, 4),
                     clOrdId                     |-> Placed(9, 8),
                     riskControl                 |-> Placed(17, 1),
                     riskAction                  |-> Placed(18, 1),
                     customGroupIdOptional       |-> Placed(19, 2) ],
         sent  |-> Placed(1, 20) ] >>

(* Risk Action Request Message writes every byte where the model places it, and reads it from there *)
LayoutRiskActionRequestMessage ==
    \A at \in DOMAIN LaidRiskActionRequestMessage :
        LET laid == LaidRiskActionRequestMessage[at]
            read == DecodeRiskActionRequestMessage(laid.sent)
        IN  /\ EncodeRiskActionRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Client Sbe Message laid out: what each field holds, and the bytes the model sends it as *)
LaidClientSbeMessage ==
    LET first ==
            [ blockLength   |-> Placed(3, 2),
              version       |-> Placed(9, 2),
              clientPayload |-> [tag |-> LoginRequestMessageCode, body |-> LaidLoginRequestMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<58, 0>> \o Placed(3, 2) \o <<1, 0, 32, 78>> \o Placed(9, 2) \o LaidLoginRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientPayload = [tag |-> ClientHeartbeatMessageCode, body |-> [empty |-> 0]]],
         sent  |-> <<10, 0>> \o Placed(3, 2) \o <<4, 0, 32, 78>> \o Placed(9, 2) ],
       [ value |-> [first EXCEPT !.clientPayload = [tag |-> LogoutRequestMessageCode, body |-> [empty |-> 0]]],
         sent  |-> <<10, 0>> \o Placed(3, 2) \o <<5, 0, 32, 78>> \o Placed(9, 2) ],
       [ value |-> [first EXCEPT !.clientPayload = [tag |-> SequencedMessageHeaderMessageCode, body |-> LaidSequencedMessageHeaderMessage[1].value]],
         sent  |-> <<30, 0>> \o Placed(3, 2) \o <<7, 0, 32, 78>> \o Placed(9, 2) \o LaidSequencedMessageHeaderMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientPayload = [tag |-> SubsessionJoinMessageCode, body |-> LaidSubsessionJoinMessage[1].value]],
         sent  |-> <<26, 0>> \o Placed(3, 2) \o <<8, 0, 32, 78>> \o Placed(9, 2) \o LaidSubsessionJoinMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientPayload = [tag |-> SubsessionLeaveMessageCode, body |-> LaidSubsessionLeaveMessage[1].value]],
         sent  |-> <<18, 0>> \o Placed(3, 2) \o <<10, 0, 32, 78>> \o Placed(9, 2) \o LaidSubsessionLeaveMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientPayload = [tag |-> NewOrderSingleMessageCode, body |-> LaidNewOrderSingleMessage[1].value]],
         sent  |-> <<102, 0>> \o Placed(3, 2) \o <<1, 0, 33, 78>> \o Placed(9, 2) \o LaidNewOrderSingleMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientPayload = [tag |-> OrderCancelReplaceRequestMessageCode, body |-> LaidOrderCancelReplaceRequestMessage[1].value]],
         sent  |-> <<110, 0>> \o Placed(3, 2) \o <<2, 0, 33, 78>> \o Placed(9, 2) \o LaidOrderCancelReplaceRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientPayload = [tag |-> OrderCancelRequestMessageCode, body |-> LaidOrderCancelRequestMessage[1].value]],
         sent  |-> <<34, 0>> \o Placed(3, 2) \o <<3, 0, 33, 78>> \o Placed(9, 2) \o LaidOrderCancelRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientPayload = [tag |-> NewBulkQuoteMessageCode, body |-> LaidNewBulkQuoteMessage[1].value]],
         sent  |-> <<73, 0>> \o Placed(3, 2) \o <<4, 0, 33, 78>> \o Placed(9, 2) \o LaidNewBulkQuoteMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientPayload = [tag |-> MassCancelRequestMessageCode, body |-> LaidMassCancelRequestMessage[1].value]],
         sent  |-> <<37, 0>> \o Placed(3, 2) \o <<5, 0, 33, 78>> \o Placed(9, 2) \o LaidMassCancelRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientPayload = [tag |-> PurgeRequestMessageCode, body |-> LaidPurgeRequestMessage[1].value]],
         sent  |-> <<42, 0>> \o Placed(3, 2) \o <<6, 0, 33, 78>> \o Placed(9, 2) \o LaidPurgeRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientPayload = [tag |-> RiskLimitUpdateRequestMessageCode, body |-> LaidRiskLimitUpdateRequestMessage[1].value]],
         sent  |-> <<46, 0>> \o Placed(3, 2) \o <<51, 0, 33, 78>> \o Placed(9, 2) \o LaidRiskLimitUpdateRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientPayload = [tag |-> RiskActionRequestMessageCode, body |-> LaidRiskActionRequestMessage[1].value]],
         sent  |-> <<30, 0>> \o Placed(3, 2) \o <<52, 0, 33, 78>> \o Placed(9, 2) \o LaidRiskActionRequestMessage[1].sent ] >>

(* Client Sbe Message writes every byte where the model places it, and reads it from there *)
LayoutClientSbeMessage ==
    \A at \in DOMAIN LaidClientSbeMessage :
        LET laid == LaidClientSbeMessage[at]
            read == DecodeClientSbeMessage(laid.sent)
        IN  /\ EncodeClientSbeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Client Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidClientPacket ==
    << [ value |-> [ clientSbeMessage |-> <<LaidClientSbeMessage[1].value, LaidClientSbeMessage[2].value>> ],
         sent  |-> LaidClientSbeMessage[1].sent \o LaidClientSbeMessage[2].sent ] >>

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

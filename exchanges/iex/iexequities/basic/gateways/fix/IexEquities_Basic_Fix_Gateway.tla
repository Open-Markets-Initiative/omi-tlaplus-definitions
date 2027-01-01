------------------- MODULE IexEquities_Basic_Fix_Gateway -------------------
(***************************************************************************)
(* Investors Exchange Equities Basic Fix Gateway                           *)
(*                                                                         *)
(* Generated from gateway Iex.IexEquities.Equities.Basic.Fix.Gateway, as   *)
(* its exchange's compiled model states it: the messages it takes and what *)
(* its transforms answer.                                                  *)
(*                                                                         *)
(* One client sends the gateway any request at any time. The gateway takes *)
(* each through its steps, hands the engine what is left of it, and tells  *)
(* the client what comes of it. The engine answers each request in turn,   *)
(* trades what is open whenever it likes, and refuses what it likes. An    *)
(* order that is not to rest is gone before it takes another request.      *)
(*                                                                         *)
(* A FIX gateway names no paths of its own, so the steps here are the      *)
(* generator's, written from what a FIX gateway does, and nothing checks   *)
(* that the two agree.                                                     *)
(*                                                                         *)
(* TLC checks the claims at the end of the module in every state reached   *)
(* with the few requests and quantities a configuration gives, and says    *)
(* nothing of more of them.                                                *)
(*                                                                         *)
(* Left out: the bytes of every message, the client's login and its        *)
(* session, a link or a part that fails, the time, the side, the type, the *)
(* price and the instrument of an order, the number a cancel is sent       *)
(* under, what an order's executions cost, and the reason a response       *)
(* gives. An order's number, its ClOrdID, is what later requests name it   *)
(* by.                                                                     *)
(*                                                                         *)
(* License: MIT No Attribution                                             *)
(***************************************************************************)
EXTENDS Integers, Sequences, FiniteSets, TLC

CONSTANTS
    Requests,    \* the most requests the client sends
    Quantities,  \* the quantities an order or a replace may state
    Lives,       \* the codes either may state of how long an order lives
    Rules,       \* the rules of the protocol a request may break
    Reuses       \* may the client give a request a number it has used?

VARIABLES
    gateway,   \* what the gateway holds of its orders and of the requests it has not answered
    requests,  \* the gateway's link to the engine
    events,    \* the engine's link to the gateway
    engine,    \* the orders the engine has open
    client,    \* how many requests the client has sent, and the highest number it has given one
    ledger,    \* what the client was told of each request it sent, and of each order the gateway took
    broken     \* the claims a response has broken

vars == <<gateway, requests, events, engine, client, ledger, broken>>

Empty == [key \in {} |-> 0]
Put(held, key, value) == [k \in DOMAIN held \cup {key} |-> IF k = key THEN value ELSE held[k]]
Drop(held, key) == [k \in DOMAIN held \ {key} |-> held[k]]
Less(a, b) == IF a > b THEN a - b ELSE 0

(* FIX's OrdStatus *)
New == "0"
Partial == "1"
Filled == "2"
Canceled == "4"
Rejected == "8"

(* The status of an order that stands *)
Standing(quantity, executed) == IF executed = 0 THEN New ELSE IF executed < quantity THEN Partial ELSE Filled

-----------------------------------------------------------------------------
(* What the client was told: how often each request was answered, by its place in turn, and of each order by the
   number the gateway gave it *)

Claim(state, name, holds) == IF holds THEN state ELSE [state EXCEPT !.broken = @ \cup {name}]

Answer(state, by) == Claim([state EXCEPT !.ledger.answers[by] = @ + 1], "AnsweredOnce", state.ledger.answers[by] = 0)

Expect(state, order) == [state EXCEPT !.ledger.orders = Append(@, [is |-> "Asked", quantity |-> order.quantity, executed |-> 0, status |-> "", replaces |-> order.replaces])]

(* A report of an order: it has left what it is for less what it has executed, and nothing where a replace asks for no more than that *)
Totals(state, id, executed, left) ==
    Claim(Claim(state, "NothingAfterTheEnd", state.ledger.orders[id].is # "Ended"),
          "AddsUp", executed = state.ledger.orders[id].executed /\ left = Less(state.ledger.orders[id].quantity, executed))

End(state, id, status) == [state EXCEPT !.ledger.orders[id].is = "Ended", !.ledger.orders[id].status = status]

Tell_Taken(state, id, by, executed, left) ==
    [Totals(Answer(state, by), id, executed, left) EXCEPT !.ledger.orders[id].is = "Open"]

Tell_Refused(state, id, by, status) == End(Answer(state, by), id, status)

(* One that carries on what the order it replaces executed, which ends as it opens *)
Tell_Replaced(state, replaced, id, by, executed, left) ==
    LET carried == [state EXCEPT !.ledger.orders[id].executed = state.ledger.orders[replaced].executed]
    IN  End(Tell_Taken(carried, id, by, executed, left), replaced, "")

Tell_Executed(state, id, quantity, executed, left, status) ==
    LET told == Totals([state EXCEPT !.ledger.orders[id].executed = @ + quantity], id, executed, left)
        stated == Claim(told, "StatusIsTrue", status = IF left = 0 THEN Filled ELSE Partial)
    IN  IF left = 0 THEN End(stated, id, Filled) ELSE stated

(* One that ends an order with what it has executed *)
Tell_Ended(state, id, executed, status) ==
    End(Claim(Claim(state, "NothingAfterTheEnd", state.ledger.orders[id].is # "Ended"), "AddsUp", executed = state.ledger.orders[id].executed), id, status)

(* What a client knows the status of an order to be: none of one that was replaced, nor of a replacement not yet
   answered, which a reject says to be as it was asked for, whatever has come of the order it is to replace *)
Known(state, id) ==
    LET order == state.ledger.orders[id]
    IN  IF order.is = "Ended" THEN order.status
        ELSE IF order.is = "Asked" /\ order.replaces # 0 THEN ""
        ELSE Standing(order.quantity, order.executed)

(* A reject of a request to change an order, which says what the order is as it is left *)
Tell_Unchanged(state, id, by) == Answer(state, by)
Tell_Unchanged_Standing(state, id, by, status) ==
    Claim(Answer(state, by), "StatusIsTrue", Known(state, id) \in {status, ""})

-----------------------------------------------------------------------------
(* The steps the gateway takes a request through, each of which may be the last of it *)

Over(state) == [state EXCEPT !.over = TRUE]

(* The replacements of an order the engine has not answered *)
Replacing(state, id) == {other \in DOMAIN state.orders : state.orders[other].replaces = id}

(* A request waits behind a replacement for the engine to answer it, and what a replace waiting will give its order is known *)
Behind(state, id) == IF id \in DOMAIN state.held THEN state.held[id] ELSE <<>>
Wait(state, request, id) ==
    Over([state EXCEPT !.held = Put(@, id, Append(Behind(state, id), request)),
                       !.awaiting = IF request.is = "Replace" THEN Put(@, request.reference, id) ELSE @])

(* An order is refused the number of any order before it *)
NumberCheck(state, request) ==
    IF request.reference \notin state.used THEN state
    ELSE Over(IF request.is = "Enter" THEN Answer(state, request.by) ELSE Tell_Unchanged_Standing(state, state.id, request.by, Standing(state.orders[state.id].quantity, state.orders[state.id].executed)))

(* A request that breaks a rule of its fields is refused *)
Refusing == [Enter |-> {"OrderQty", "Side", "Symbol", "Price"}, Change |-> {}, Replace |-> {"Unmatched"}]
Fields(state, request) ==
    IF request.breaks \cap Refusing[request.is] = {} THEN state
    ELSE Over(IF request.is = "Enter" THEN Answer(state, request.by) ELSE Tell_Unchanged_Standing(state, state.id, request.by, Standing(state.orders[state.id].quantity, state.orders[state.id].executed)))

NumberTake(state, request) == [state EXCEPT !.used = @ \cup {request.reference}]

(* The request is written as the engine's own message, and an order given its number *)
Translate(state, request) ==
    CASE request.is = "Enter" ->
           [state EXCEPT !.given = @ + 1, !.id = state.given + 1,
                         !.order = [reference |-> request.reference, by |-> request.by, requested |-> request.by, quantity |-> request.quantity,
                                    remaining |-> request.quantity, executed |-> 0, life |-> request.life, replaces |-> 0, was |-> 0],
                         !.message = [is |-> "new_order_message", order_id |-> state.given + 1,
                                      quantity |-> request.quantity, time_in_force |-> request.life]]
      [] request.is = "Replace" ->
           [state EXCEPT !.given = @ + 1, !.id = state.given + 1,
                         !.message = [is |-> "replace_order_message", order_id |-> state.id, replacement_id |-> state.given + 1,
                                      quantity |-> request.quantity, time_in_force |-> state.order.life]]
      [] request.is = "Change" ->
           [state EXCEPT !.message = [is |-> "cancel_order_message", order_id |-> state.id]]

Store(state, request) ==
    [Expect(state, state.order) EXCEPT !.orders = Put(@, state.id, state.order), !.names = Put(@, state.order.reference, state.id)]

Send(state, request) == [state EXCEPT !.sent = Append(@, state.message)]

(* A request may name an order that is held, one a replace that waits will give, one that has ended, or none *)
FindOrder(state, request) ==
    IF request.names \in DOMAIN state.names THEN [state EXCEPT !.id = state.names[request.names]]
    ELSE IF request.names \in DOMAIN state.awaiting THEN Wait(state, request, state.awaiting[request.names])
    ELSE IF request.names \in DOMAIN state.closed
         THEN LET gone == state.closed[request.names]
              IN  Over(IF request.is = "Change" THEN Tell_Unchanged_Standing(state, gone.id, request.by, gone.status) ELSE Tell_Unchanged_Standing(state, gone.id, request.by, gone.status))
    ELSE Over(Answer(state, request.by))

(* A replace of an order whose replace the engine has not answered is refused, and a cancel of what that replace will give waits *)
Await(state, request) ==
    IF request.is = "Replace" /\ (Replacing(state, state.id) # {} \/ state.orders[state.id].replaces # 0)
    THEN Over(Tell_Unchanged_Standing(state, state.id, request.by, Standing(state.orders[state.id].quantity, state.orders[state.id].executed)))
    ELSE IF state.orders[state.id].replaces # 0 THEN Wait(state, request, state.id)
    ELSE state

(* A cancel is kept behind its order until the engine answers it, and its order's reports are sent under it *)
MarkOrder(state, request) ==
    LET asked == IF state.id \in DOMAIN state.canceling THEN state.canceling[state.id] ELSE [by |-> <<>>, ended |-> <<>>]
    IN  [state EXCEPT !.orders[state.id].requested = request.by,
                      !.canceling = Put(@, state.id, [asked EXCEPT !.by = Append(@, request.by)])]

(* A replace for less than its order has executed is refused *)
ChangeRules(state, request) ==
    IF request.quantity < state.orders[state.id].executed THEN Over(Tell_Unchanged_Standing(state, state.id, request.by, Standing(state.orders[state.id].quantity, state.orders[state.id].executed))) ELSE state

(* A replacement is its order, but for what the replace states: it is for that in all, what its order executed included *)
Restate(state, request) ==
    LET replaced == state.orders[state.id]
    IN  [state EXCEPT !.order = [replaced EXCEPT !.reference = request.reference, !.by = request.by, !.requested = request.by,
                                                 !.quantity = request.quantity, !.remaining = Less(request.quantity, replaced.executed),
                                                 !.life = @, !.replaces = state.id, !.was = replaced.reference]]

-----------------------------------------------------------------------------
(* Each request's path, its steps in turn: one over at a step goes no further *)

Path ==
    [Enter |-> <<"NumberCheck", "Fields", "NumberTake", "Translate", "Store", "Send">>,
     Change |-> <<"FindOrder", "Await", "MarkOrder", "Translate", "Send">>,
     Replace |-> <<"FindOrder", "Await", "NumberCheck", "Fields", "ChangeRules", "NumberTake", "Restate", "Translate", "Store", "Send">>]

Taken(step, state, request) ==
    CASE step = "NumberCheck" -> NumberCheck(state, request)
      [] step = "Fields" -> Fields(state, request)
      [] step = "NumberTake" -> NumberTake(state, request)
      [] step = "Translate" -> Translate(state, request)
      [] step = "Store" -> Store(state, request)
      [] step = "Send" -> Send(state, request)
      [] step = "FindOrder" -> FindOrder(state, request)
      [] step = "Await" -> Await(state, request)
      [] step = "MarkOrder" -> MarkOrder(state, request)
      [] step = "ChangeRules" -> ChangeRules(state, request)
      [] step = "Restate" -> Restate(state, request)

RECURSIVE Through(_, _, _)
Through(state, request, steps) ==
    IF steps = <<>> \/ state.over THEN state ELSE Through(Taken(Head(steps), state, request), request, Tail(steps))

(* What waited behind a replacement is taken in turn once the engine has answered it *)
RECURSIVE Again(_, _)
Again(state, waiting) ==
    IF waiting = <<>> THEN state
    ELSE LET request == Head(waiting)
             known == IF request.is = "Replace" THEN [state EXCEPT !.awaiting = Drop(@, request.reference)] ELSE state
         IN  Again(Through([known EXCEPT !.over = FALSE], request, Path[request.is]), Tail(waiting))

Release(state, id) == Again([state EXCEPT !.held = Drop(@, id)], Behind(state, id))

-----------------------------------------------------------------------------
(* What the gateway tells its client of each of the engine's events, each response by its name in the transforms *)

Held(state, id) == id \in DOMAIN state.orders

(* An order that ends is known by its number still, and a cancel of it is still to be answered *)
Close(state, id, status) ==
    IF ~Held(state, id) THEN state
    ELSE [state EXCEPT !.orders = Drop(@, id),
                       !.names = Drop(@, state.orders[id].reference),
                       !.closed = Put(@, state.orders[id].reference, [id |-> id, status |-> status]),
                       !.canceling = IF id \in DOMAIN @ THEN [@ EXCEPT ![id].ended = <<status>>] ELSE @]

(* A quantity gone of an order, which ends with nothing left *)
Fill(state, id, quantity, status) ==
    IF ~Held(state, id) THEN state
    ELSE IF state.orders[id].remaining <= quantity THEN Close(state, id, status)
    ELSE [state EXCEPT !.orders[id].remaining = @ - quantity]

(* A fill counted on its order, and on each replacement of it the engine has not answered, which carries on what it executed *)
Counted(state, id, quantity) ==
    [state EXCEPT !.orders = [other \in DOMAIN @ |->
        IF other = id \/ (id # 0 /\ @[other].replaces = id) THEN [@[other] EXCEPT !.executed = @ + quantity] ELSE @[other]]]

(* The oldest cancel of an order the engine has not answered, which it now has *)
Asked(state, id) == id \in DOMAIN state.canceling
Oldest(state, id) == Head(state.canceling[id].by)
Settle(state, id) ==
    [state EXCEPT !.canceling = IF Len(@[id].by) = 1 THEN Drop(@, id) ELSE [@ EXCEPT ![id].by = Tail(@)]]

order_accepted_message(state, event) ==
    IF ~Held(state, event.order_id) THEN state
    ELSE LET order == state.orders[event.order_id]
             fix_order_new == Tell_Taken(state, event.order_id, order.by, order.executed, order.remaining)
         IN  fix_order_new

trade_message_resting_order_id(state, event) ==
    IF ~Held(state, event.resting_order_id) THEN state
    ELSE LET order == [state.orders[event.resting_order_id] EXCEPT !.remaining = Less(@, event.quantity), !.executed = @ + event.quantity]
             fix_filled_resting == IF order.remaining = 0 THEN Tell_Executed(state, event.resting_order_id, event.quantity, order.executed, order.remaining, "2") ELSE state
             fix_partially_filled_resting == IF order.remaining # 0 THEN Tell_Executed(fix_filled_resting, event.resting_order_id, event.quantity, order.executed, order.remaining, "1") ELSE fix_filled_resting
         IN  fix_partially_filled_resting

trade_message_aggressor_order_id(state, event) ==
    IF ~Held(state, event.aggressor_order_id) THEN state
    ELSE LET order == [state.orders[event.aggressor_order_id] EXCEPT !.remaining = Less(@, event.quantity), !.executed = @ + event.quantity]
             fix_filled_aggressor == IF order.remaining = 0 THEN Tell_Executed(state, event.aggressor_order_id, event.quantity, order.executed, order.remaining, "2") ELSE state
             fix_partially_filled_aggressor == IF order.remaining # 0 THEN Tell_Executed(fix_filled_aggressor, event.aggressor_order_id, event.quantity, order.executed, order.remaining, "1") ELSE fix_filled_aggressor
         IN  fix_partially_filled_aggressor

trade_message(state, event) ==
    LET told == trade_message_aggressor_order_id(trade_message_resting_order_id(state, event), event)
        counted == Counted(Counted(told, event.resting_order_id, event.quantity), event.aggressor_order_id, event.quantity)
    IN  Fill(Fill(counted, event.resting_order_id, event.quantity, Filled), event.aggressor_order_id, event.quantity, Filled)

order_canceled_message(state, event) ==
    LET id == event.order_id
    IN  IF ~Held(state, id) THEN state
        ELSE LET order == IF Asked(state, id) THEN [state.orders[id] EXCEPT !.requested = Oldest(state, id)] ELSE state.orders[id]
                 settled == IF Asked(state, id) THEN Settle(state, id) ELSE state
                 fix_canceled == Tell_Ended(Answer(settled, order.requested), id, order.executed, "4")
             IN  Close(fix_canceled, id, Canceled)

order_eliminated_message(state, event) ==
    IF ~Held(state, event.order_id) THEN state
    ELSE LET order == state.orders[event.order_id]
             fix_eliminated == Tell_Ended(state, event.order_id, order.executed, "4")
         IN  Fill(fix_eliminated, event.order_id, event.quantity, Canceled)

order_refused_message(state, event) ==
    LET id == event.order_id
    IN  IF ~Held(state, id) THEN state
        ELSE LET order == state.orders[id]
                 (* a replacement refused is gone, and what it was to replace stands, or has ended as it did *)
                 dropped == [state EXCEPT !.orders = Drop(@, id), !.names = Drop(@, order.reference)]
                 standing == IF Held(state, order.replaces) THEN Standing(state.orders[order.replaces].quantity, state.orders[order.replaces].executed)
                             ELSE IF order.was \in DOMAIN state.closed THEN state.closed[order.was].status
                             ELSE Standing(order.quantity, order.executed)
                 fix_replace_refused_quantity == IF event.refusal_reason = "Q" THEN Tell_Unchanged_Standing(dropped, order.replaces, order.by, standing) ELSE dropped
                 fix_replace_refused == IF event.refusal_reason # "Q" THEN Tell_Unchanged_Standing(fix_replace_refused_quantity, order.replaces, order.by, standing) ELSE fix_replace_refused_quantity
                 fix_rejected_type == IF event.refusal_reason = "T" THEN Tell_Refused(state, id, order.by, "8") ELSE state
                 fix_rejected_time_in_force == IF event.refusal_reason = "L" THEN Tell_Refused(fix_rejected_type, id, order.by, "8") ELSE fix_rejected_type
             IN  IF order.replaces # 0 THEN Release(fix_replace_refused, id) ELSE Close(fix_rejected_time_in_force, id, Rejected)

order_replaced_message(state, event) ==
    LET replaced == event.order_id
        id == event.replacement_id
    IN  IF id \notin Replacing(state, replaced) THEN state
        ELSE LET order == [state.orders[id] EXCEPT !.remaining = event.quantity, !.replaces = 0]
                 stands == [Close(state, replaced, Canceled) EXCEPT !.orders[id] = order]
                 fix_replaced == Tell_Replaced(stands, replaced, id, order.requested, order.executed, order.remaining)
             IN  Release(fix_replaced, id)

cancel_refused_message(state, event) ==
    LET id == event.order_id
    IN  IF ~Asked(state, id) THEN state
        ELSE LET order == [requested |-> Oldest(state, id)]
                 status == IF Held(state, id) THEN Standing(state.orders[id].quantity, state.orders[id].executed) ELSE state.canceling[id].ended[1]
                 settled == Settle(state, id)
                 fix_cancel_refused == Tell_Unchanged_Standing(settled, id, order.requested, status)
             IN  IF Held(state, id) /\ ~Asked(settled, id) THEN [fix_cancel_refused EXCEPT !.orders[id].requested = state.orders[id].by] ELSE fix_cancel_refused

Respond(state, event) ==
    CASE event.is = "order_accepted_message" -> order_accepted_message(state, event)
      [] event.is = "trade_message" -> trade_message(state, event)
      [] event.is = "order_canceled_message" -> order_canceled_message(state, event)
      [] event.is = "order_eliminated_message" -> order_eliminated_message(state, event)
      [] event.is = "order_refused_message" -> order_refused_message(state, event)
      [] event.is = "order_replaced_message" -> order_replaced_message(state, event)
      [] event.is = "cancel_refused_message" -> cancel_refused_message(state, event)

-----------------------------------------------------------------------------
(* The engine: any that answers each request in turn, and tells what it does with the orders it is handed *)

Rests(order) == order.time_in_force # "3"

Open(request, executed) ==
    [left |-> Less(request.quantity, executed), executed |-> executed, time_in_force |-> request.time_in_force]

Eliminated(id, order) == [is |-> "order_eliminated_message", order_id |-> id, quantity |-> order.left]

Refused(id, reason) == [is |-> "order_refused_message", order_id |-> id, refusal_reason |-> reason]

Replaced(request, quantity) ==
    [is |-> "order_replaced_message", order_id |-> request.order_id, replacement_id |-> request.replacement_id, quantity |-> quantity]

Outcome(open, raised) == [open |-> open, raised |-> raised]

(* Why the engine may refuse any order and any replace, and why it may a replace of an order not open *)
Reasons == {"T", "L"}
Gone == "P"

Entered(request) ==
    LET id == request.order_id
    IN  {Outcome(Put(engine, id, Open(request, 0)), <<[is |-> "order_accepted_message", order_id |-> id]>>)}
        \cup {Outcome(engine, <<Refused(id, reason)>>) : reason \in Reasons}

Withdrawn(request) ==
    LET id == request.order_id
    IN  {IF id \in DOMAIN engine THEN Outcome(Drop(engine, id), <<[is |-> "order_canceled_message", order_id |-> id]>>)
         ELSE Outcome(engine, <<[is |-> "cancel_refused_message", order_id |-> id]>>)}

(* A replacement that is not to rest is eliminated at once, or trades first *)
Exchanged(request) ==
    LET replaced == request.order_id
        id == request.replacement_id
        order == Open(request, engine[replaced].executed)
        others == Drop(engine, replaced)
        ended == Outcome(others, <<Replaced(request, 0), Eliminated(id, order)>>)
        stands == Outcome(Put(others, id, order), <<Replaced(request, order.left)>>)
    IN  IF replaced \notin DOMAIN engine THEN {Outcome(engine, <<Refused(id, reason)>>) : reason \in Reasons \cup {Gone} }
        ELSE {Outcome(engine, <<Refused(id, reason)>>) : reason \in Reasons}
             \cup (IF order.left = 0 THEN {Outcome(engine, <<Refused(id, "Q")>>)} ELSE IF Rests(order) THEN {stands} ELSE {ended, stands})

Outcomes(request) ==
    CASE request.is = "new_order_message" -> Entered(request)
      [] request.is = "cancel_order_message" -> Withdrawn(request)
      [] request.is = "replace_order_message" -> Exchanged(request)

Traded(open, id, quantity) ==
    IF id \notin DOMAIN open THEN open
    ELSE IF open[id].left = quantity THEN Drop(open, id)
    ELSE [open EXCEPT ![id].left = @ - quantity, ![id].executed = @ + quantity]

(* The engine takes the next request once no order is open that is not to rest, and answers it in any way it may *)
Take ==
    /\ requests # <<>>
    /\ \A id \in DOMAIN engine : Rests(engine[id])
    /\ requests' = Tail(requests)
    /\ \E outcome \in Outcomes(Head(requests)) : engine' = outcome.open /\ events' = events \o outcome.raised
    /\ UNCHANGED <<gateway, client, ledger, broken>>

(* An order open trades with another client's, which is none of the gateway's, or with another of its own client's *)
Trade ==
    \E resting, aggressor \in {0} \cup DOMAIN engine :
        LET parties == {resting, aggressor} \ {0}
        IN  /\ resting # aggressor
            /\ \E quantity \in 1..engine[CHOOSE id \in parties : \A other \in parties : engine[id].left <= engine[other].left].left :
                   /\ engine' = Traded(Traded(engine, resting, quantity), aggressor, quantity)
                   /\ events' = Append(events, [is |-> "trade_message", resting_order_id |-> resting, aggressor_order_id |-> aggressor, quantity |-> quantity])
            /\ UNCHANGED <<gateway, requests, client, ledger, broken>>

(* What is left of an order that is not to rest is eliminated *)
Eliminate ==
    \E id \in DOMAIN engine :
        /\ ~Rests(engine[id])
        /\ engine' = Drop(engine, id)
        /\ events' = Append(events, Eliminated(id, engine[id]))
        /\ UNCHANGED <<gateway, requests, client, ledger, broken>>

-----------------------------------------------------------------------------
(* The client and the gateway, each a step at a time *)

Kept == {"orders", "names", "used", "closed", "canceling", "held", "awaiting", "given"}

Opened(answers) ==
    [k \in Kept |-> gateway[k]] @@
    [ledger |-> [ledger EXCEPT !.answers = answers], broken |-> broken,
     id |-> 0, order |-> <<>>, message |-> <<>>, sent |-> <<>>, over |-> FALSE]

Settled(state) ==
    /\ gateway' = [k \in Kept |-> state[k]]
    /\ requests' = requests \o state.sent
    /\ ledger' = state.ledger
    /\ broken' = state.broken

Sent(request, highest) ==
    /\ client' = [requests |-> client.requests + 1, highest |-> highest]
    /\ Settled(Through(Opened(Append(ledger.answers, 0)), [request EXCEPT !.by = client.requests + 1], Path[request.is]))
    /\ UNCHANGED <<events, engine>>

(* A number the client has not used, and any it has where it may *)
Numbers == IF Reuses THEN 1..(client.highest + 1) ELSE {client.highest + 1}

(* One rule broken at the most: a request is refused for the first *)
Breaks == {breaks \in SUBSET Rules : Cardinality(breaks) <= 1}

Request ==
    /\ client.requests < Requests
    /\ \/ \E number \in Numbers, quantity \in Quantities, life \in Lives, breaks \in Breaks :
            LET highest == IF number > client.highest THEN number ELSE client.highest
            IN  \/ Sent([is |-> "Enter", by |-> 0, reference |-> number, quantity |-> quantity, life |-> life, breaks |-> breaks], highest)
                \/ \E names \in 1..(client.highest + 1) :
                     Sent([is |-> "Replace", by |-> 0, reference |-> number, names |-> names, quantity |-> quantity, life |-> life, breaks |-> breaks], highest)
       \/ \E names \in 1..(client.highest + 1) : Sent([is |-> "Change", by |-> 0, names |-> names, breaks |-> {}], client.highest)

Hear ==
    /\ events # <<>>
    /\ events' = Tail(events)
    /\ Settled(Respond(Opened(ledger.answers), Head(events)))
    /\ UNCHANGED <<engine, client>>

Quiet == requests = <<>> /\ events = <<>>

Init ==
    /\ gateway = [orders |-> Empty, names |-> Empty, used |-> {}, closed |-> Empty, canceling |-> Empty, held |-> Empty, awaiting |-> Empty, given |-> 0]
    /\ requests = <<>>
    /\ events = <<>>
    /\ engine = Empty
    /\ client = [requests |-> 0, highest |-> 0]
    /\ ledger = [answers |-> <<>>, orders |-> <<>>]
    /\ broken = {}

Next ==
    \/ Request
    \/ Take \/ Trade \/ Eliminate
    \/ Hear
    \/ Quiet /\ UNCHANGED vars

Spec == Init /\ [][Next]_vars

-----------------------------------------------------------------------------
(* The claims *)

(* Every order the gateway holds is found by the number its client gave it *)
FoundByItsNumber ==
    \A id \in DOMAIN gateway.orders :
        LET number == gateway.orders[id].reference
        IN  number \in DOMAIN gateway.names /\ gateway.names[number] = id

(* Once nothing is on its way, every request the client sent was answered *)
Answered == Quiet => \A by \in DOMAIN ledger.answers : ledger.answers[by] = 1

(* And the client was told of the end of every order the gateway holds no more, and of no other *)
EndsAreTold == Quiet => \A id \in DOMAIN ledger.orders : ledger.orders[id].is = "Open" <=> id \in DOMAIN gateway.orders

(* And the gateway holds the orders the engine has open, with what each has left and has executed *)
HeldAsTheEngineHasIt ==
    Quiet =>
        /\ DOMAIN gateway.orders = DOMAIN engine
        /\ \A id \in DOMAIN engine : gateway.orders[id].remaining = engine[id].left /\ gateway.orders[id].executed = engine[id].executed

(* And no request waits, nor any cancel for its answer *)
NothingWaits == Quiet => gateway.held = Empty /\ gateway.awaiting = Empty /\ gateway.canceling = Empty

(* No request is answered twice *)
AnsweredOnce == "AnsweredOnce" \notin broken

(* No report is sent of an order after its end *)
NothingAfterTheEnd == "NothingAfterTheEnd" \notin broken

(* What each report says an order has executed is what the client was told it traded, and what is left is the rest of what the order is for *)
AddsUp == "AddsUp" \notin broken

(* The status each fill and each reject states is the one the client was told of *)
StatusIsTrue == "StatusIsTrue" \notin broken
=============================================================================

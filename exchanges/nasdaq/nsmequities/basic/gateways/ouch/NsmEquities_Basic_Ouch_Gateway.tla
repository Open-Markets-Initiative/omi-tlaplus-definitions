------------------ MODULE NsmEquities_Basic_Ouch_Gateway -------------------
(***************************************************************************)
(* Nasdaq Stock Market Basic Ouch Gateway                                  *)
(*                                                                         *)
(* Generated from gateway Nasdaq.NsmEquities.Equities.Basic.Ouch.Gateway,  *)
(* as its compiled model states it: the messages it takes, the path it     *)
(* takes each through, and what its transforms answer.                     *)
(*                                                                         *)
(* One client sends the gateway any request at any time, and may give one  *)
(* a number it has used. The gateway takes each through the steps of its   *)
(* path, hands the engine what is left of it, and tells the client what    *)
(* comes of it. The engine is any that keeps to its messages: it answers   *)
(* each request in turn, trades what is open whenever it likes, and may    *)
(* refuse what it likes. Whatever holds here holds with the exchange's own *)
(* engine, where that keeps to them too.                                   *)
(*                                                                         *)
(* Steps with nothing to do at this gateway, or that are of what is left   *)
(* out: SignedOn, Shape, Channel, Backlog, Options, Remember, Answer,      *)
(* ChangeRules.                                                            *)
(*                                                                         *)
(* TLC checks the claims at the end of the module in every state reached   *)
(* with the few requests, prices and quantities a configuration gives, and *)
(* says nothing of more of them.                                           *)
(*                                                                         *)
(* Left out: the bytes of every message, the client's login and its        *)
(* session, a link or a part that fails, the time, the side and the        *)
(* instrument of an order, any price but whether there is one, and the     *)
(* reason a response gives.                                                *)
(*                                                                         *)
(* License: MIT No Attribution                                             *)
(***************************************************************************)
EXTENDS Integers, Sequences, FiniteSets, TLC

CONSTANTS
    Requests,    \* the most requests the client sends
    Quantities,  \* the quantities an order or a replace may state
    Prices,      \* the prices either may state, NoPrice for none
    Lives,       \* the codes either may state of how long an order lives
    Rules        \* the rules of the protocol a request may break

VARIABLES
    gateway,   \* the orders the gateway holds, the last number it took of its client's, and the last it gave an order
    requests,  \* the gateway's link to the engine
    events,    \* the engine's link to the gateway
    engine,    \* the orders the engine has open
    client,    \* how many requests the client has sent, and the highest number it has given one
    ledger,    \* what the client was told of each order the gateway took
    broken     \* the claims a response has broken

vars == <<gateway, requests, events, engine, client, ledger, broken>>

NoPrice == 0

Empty == [key \in {} |-> 0]
Put(held, key, value) == [k \in DOMAIN held \cup {key} |-> IF k = key THEN value ELSE held[k]]
Drop(held, key) == [k \in DOMAIN held \ {key} |-> held[k]]
Less(a, b) == IF a > b THEN a - b ELSE 0

-----------------------------------------------------------------------------
(* What the client was told of each order, by the number the gateway gave it *)

Claim(state, name, holds) == IF holds THEN state ELSE [state EXCEPT !.broken = @ \cup {name}]

Tell(state, id) == Claim(state, "NothingAfterTheEnd", state.ledger[id].open)
Answer(state, id) == Claim([Tell(state, id) EXCEPT !.ledger[id].answers = @ + 1], "AnsweredOnce", state.ledger[id].answers = 0)
End(state, id) == [state EXCEPT !.ledger[id].open = FALSE]

Tell_Taken(state, id, quantity) == [Answer(state, id) EXCEPT !.ledger[id].left = quantity]

Tell_Refused(state, id) == End(Answer(state, id), id)

Tell_Executed(state, id, quantity) ==
    LET left == state.ledger[id].left - quantity
        told == [Claim(Tell(state, id), "AddsUp", left >= 0) EXCEPT !.ledger[id].left = left]
    IN  IF left <= 0 THEN End(told, id) ELSE told

Tell_Ended(state, id, quantity) == End(Claim(Tell(state, id), "AddsUp", state.ledger[id].left = quantity), id)

-----------------------------------------------------------------------------
(* The steps the gateway takes a request through, each of which may be the last of it *)

Over(state) == [state EXCEPT !.over = TRUE]

(* What an order leaves open: what it is for in all, less what it has executed *)
Liable(order) == Less(order.quantity, order.executed)

(* A cancel of the order in hand, noted on it *)
Canceling(state) == [state EXCEPT !.orders[state.id].pending = "Change", !.ledger[state.id].canceling = TRUE]
Cancel(state) == [is |-> "cancel_order_message", order_id |-> state.id]

(* A request whose number is not above the last taken was answered when it was first heard *)
NumberCheck(state, request) == IF request.number <= state.last THEN Over(state) ELSE state

NumberTake(state, request) == [state EXCEPT !.last = request.number]

(* A request that breaks a rule of its fields is refused, and told so by its number *)
Refusing == [Enter |-> {"quantity", "price", "time_in_force", "side", "symbol"}, Change |-> {}, Replace |-> {"time_in_force"}]
Fields(state, request) == IF request.breaks \cap Refusing[request.is] # {} THEN Over(state) ELSE state

(* The request is written as the engine's own message, and a new order given its number *)
Translate(state, request) ==
    CASE request.is = "Enter" ->
           [state EXCEPT !.given = @ + 1, !.id = state.given + 1,
                         !.order = [reference |-> request.number, quantity |-> 0, remaining |-> 0, executed |-> 0, pending |-> "", replaces |-> 0],
                         !.message = [is |-> "new_order_message", order_id |-> state.given + 1,
                                      quantity |-> request.quantity, price |-> request.price, time_in_force |-> request.life]]
      [] request.is = "Replace" ->
           [state EXCEPT !.message = [is |-> "replace_order_message", order_id |-> state.order.replaces, replacement_id |-> state.id,
                                      quantity |-> request.quantity, price |-> request.price, time_in_force |-> request.life]]
      [] request.is = "Change" -> [state EXCEPT !.message = Cancel(state)]

(* An order keeps what it is for, and what of that is open as it is handed on *)
KeepTerms(state, request) ==
    [state EXCEPT !.order.quantity = request.quantity, !.order.remaining = Less(request.quantity, state.order.executed)]

Store(state, request) ==
    [state EXCEPT !.orders = Put(@, state.id, state.order),
                  !.ledger = Append(@, [answers |-> 0, left |-> 0, open |-> TRUE, canceling |-> FALSE])]

Send(state, request) == [state EXCEPT !.sent = Append(@, state.message)]

(* A cancel of part of an order is none of the requests the gateway takes *)
Select(state, request) == IF request.is = "Change" /\ request.quantity # 0 THEN Over(state) ELSE state

(* A request naming no order open is let go *)
FindOrder(state, request) ==
    LET named == {id \in DOMAIN state.orders : state.orders[id].reference = request.names}
    IN  IF named = {} THEN Over(state) ELSE [state EXCEPT !.id = CHOOSE id \in named : TRUE]

(* The request is noted on the order it acts on, and a replacement given its number *)
MarkOrder(state, request) ==
    IF request.is = "Change" THEN Canceling(state)
    ELSE [state EXCEPT !.given = @ + 1, !.id = state.given + 1, !.order.reference = request.number, !.order.pending = "Replace"]

(* A request that breaks one of these has the order it names canceled in place of an answer *)
Withdrawing == [Enter |-> {}, Change |-> {}, Replace |-> {"quantity"}]
CancelingFields(state, request) ==
    IF request.breaks \cap Withdrawing[request.is] = {} THEN state
    ELSE Over([Canceling(state) EXCEPT !.sent = Append(@, Cancel(state))])

(* A replacement is its order, but for what the replace states *)
Restate(state, request) == [state EXCEPT !.order = [state.orders[state.id] EXCEPT !.replaces = state.id]]

-----------------------------------------------------------------------------
(* Each request's path, its steps in turn: one over at a step goes no further *)

(* enter_order_message: Omi.Gateways.Binary.Enter.Path *)
(* cancel_order_message: Omi.Gateways.Binary.Change.Path *)
(* replace_order_message: Omi.Gateways.Binary.Replace.Path *)
Path ==
    [Enter |-> <<"NumberCheck", "NumberTake", "Fields", "Translate", "KeepTerms", "Store", "Send">>,
     Change |-> <<"Select", "FindOrder", "MarkOrder", "Translate", "Send">>,
     Replace |-> <<"Fields", "FindOrder", "NumberCheck", "CancelingFields", "NumberTake", "Restate", "MarkOrder", "Translate", "KeepTerms", "Store", "Send">>]

Taken(step, state, request) ==
    CASE step = "NumberCheck" -> NumberCheck(state, request)
      [] step = "NumberTake" -> NumberTake(state, request)
      [] step = "Fields" -> Fields(state, request)
      [] step = "Translate" -> Translate(state, request)
      [] step = "KeepTerms" -> KeepTerms(state, request)
      [] step = "Store" -> Store(state, request)
      [] step = "Send" -> Send(state, request)
      [] step = "Select" -> Select(state, request)
      [] step = "FindOrder" -> FindOrder(state, request)
      [] step = "MarkOrder" -> MarkOrder(state, request)
      [] step = "CancelingFields" -> CancelingFields(state, request)
      [] step = "Restate" -> Restate(state, request)

RECURSIVE Through(_, _, _)
Through(state, request, steps) ==
    IF steps = <<>> \/ state.over THEN state ELSE Through(Taken(Head(steps), state, request), request, Tail(steps))

-----------------------------------------------------------------------------
(* What the gateway tells its client of each of the engine's events, each response by its name in the transforms *)

Held(state, id) == id \in DOMAIN state.orders
Close(state, id) == IF Held(state, id) THEN [state EXCEPT !.orders = Drop(@, id)] ELSE state

(* A quantity gone of an order, which closes with nothing left *)
Fill(state, id, quantity) ==
    IF ~Held(state, id) THEN state
    ELSE IF state.orders[id].remaining <= quantity THEN Close(state, id)
    ELSE [state EXCEPT !.orders[id].remaining = @ - quantity]

Execute(state, id, quantity) ==
    IF Held(state, id) THEN Fill([state EXCEPT !.orders[id].executed = @ + quantity], id, quantity) ELSE state

(* A replacement carries on what its order executed, and has left what the engine says *)
Chain(state, replaced, id) ==
    IF Held(state, replaced) /\ Held(state, id) THEN [state EXCEPT !.orders[id].executed = state.orders[replaced].executed] ELSE state

Leave(state, id, quantity) == IF Held(state, id) THEN [state EXCEPT !.orders[id].remaining = quantity] ELSE state

order_accepted_message(state, event) ==
    LET ouch_order_accepted ==
            IF Held(state, event.order_id)
            THEN Tell_Taken(state, event.order_id, state.orders[event.order_id].quantity) ELSE state
    IN  ouch_order_accepted

trade_message(state, event) ==
    LET ouch_executed_resting ==
            IF Held(state, event.resting_order_id)
            THEN Tell_Executed(state, event.resting_order_id, event.quantity) ELSE state
        ouch_executed_aggressor ==
            IF Held(state, event.aggressor_order_id)
            THEN Tell_Executed(ouch_executed_resting, event.aggressor_order_id, event.quantity) ELSE ouch_executed_resting
    IN  Execute(Execute(ouch_executed_aggressor, event.resting_order_id, event.quantity), event.aggressor_order_id, event.quantity)

order_canceled_message(state, event) ==
    LET ouch_canceled ==
            IF Held(state, event.order_id)
            THEN Tell_Ended(state, event.order_id, state.orders[event.order_id].remaining) ELSE state
    IN  Close(ouch_canceled, event.order_id)

order_eliminated_message(state, event) ==
    LET ouch_eliminated ==
            IF Held(state, event.order_id) /\ event.time_in_force = "3"
            THEN Tell_Ended(state, event.order_id, event.quantity) ELSE state
        ouch_eliminated_market ==
            IF Held(state, event.order_id) /\ event.price = NoPrice /\ event.time_in_force # "3"
            THEN Tell_Ended(ouch_eliminated, event.order_id, event.quantity) ELSE ouch_eliminated
        ouch_eliminated_reached ==
            IF Held(state, event.order_id) /\ event.quantity = 0 /\ event.time_in_force # "3" /\ event.price # NoPrice
            THEN Tell_Ended(ouch_eliminated_market, event.order_id, event.quantity) ELSE ouch_eliminated_market
    IN  Fill(ouch_eliminated_reached, event.order_id, event.quantity)

order_refused_message(state, event) ==
    LET ouch_rejected ==
            IF Held(state, event.order_id) /\ event.refusal_reason = "O" /\ state.orders[event.order_id].replaces = 0
            THEN Tell_Refused(state, event.order_id) ELSE state
        ouch_replace_rejected ==
            IF Held(state, event.order_id) /\ state.orders[event.order_id].replaces # 0
            THEN Tell_Refused(ouch_rejected, event.order_id) ELSE ouch_rejected
    IN  Close(ouch_replace_rejected, event.order_id)

order_replaced_message(state, event) ==
    LET chained == Chain(state, event.order_id, event.replacement_id)
        ouch_replaced ==
            IF Held(state, event.replacement_id)
            THEN End(Tell_Taken(chained, event.replacement_id, Liable(chained.orders[event.replacement_id])), event.order_id) ELSE chained
    IN  Close(Leave(ouch_replaced, event.replacement_id, event.quantity), event.order_id)

Respond(state, event) ==
    CASE event.is = "order_accepted_message" -> order_accepted_message(state, event)
      [] event.is = "trade_message" -> trade_message(state, event)
      [] event.is = "order_canceled_message" -> order_canceled_message(state, event)
      [] event.is = "order_eliminated_message" -> order_eliminated_message(state, event)
      [] event.is = "order_refused_message" -> order_refused_message(state, event)
      [] event.is = "order_replaced_message" -> order_replaced_message(state, event)

-----------------------------------------------------------------------------
(* The engine: any that answers each request in turn, and tells what it does with the orders it is handed *)

Rests(order) == order.time_in_force # "3" /\ order.price # NoPrice

Open(request, executed) ==
    [left |-> Less(request.quantity, executed), executed |-> executed, price |-> request.price, time_in_force |-> request.time_in_force]

Eliminated(id, order) ==
    [is |-> "order_eliminated_message", order_id |-> id, quantity |-> order.left, price |-> order.price, time_in_force |-> order.time_in_force]

Refused(id, reason) == [is |-> "order_refused_message", order_id |-> id, refusal_reason |-> reason]

Replaced(request, quantity) ==
    [is |-> "order_replaced_message", order_id |-> request.order_id, replacement_id |-> request.replacement_id, quantity |-> quantity]

Outcome(open, raised) == [open |-> open, raised |-> raised]

(* Why the engine may refuse any order and any replace, and why it may a replace of an order not open *)
Reasons == {"O"}
Gone == "E"

Entered(request) ==
    LET id == request.order_id
    IN  {Outcome(Put(engine, id, Open(request, 0)), <<[is |-> "order_accepted_message", order_id |-> id]>>)}
        \cup {Outcome(engine, <<Refused(id, reason)>>) : reason \in Reasons}

(* A cancel of an order not open is told to no one *)
Withdrawn(request) ==
    LET id == request.order_id
    IN  {IF id \in DOMAIN engine THEN Outcome(Drop(engine, id), <<[is |-> "order_canceled_message", order_id |-> id]>>) ELSE Outcome(engine, <<>>)}

(* A replace of a total its order has executed already leaves nothing, and one that is not to rest is eliminated at once
   or trades first *)
Exchanged(request) ==
    LET replaced == request.order_id
        id == request.replacement_id
        order == Open(request, engine[replaced].executed)
        others == Drop(engine, replaced)
        ended == Outcome(others, <<Replaced(request, 0), Eliminated(id, order)>>)
        stands == Outcome(Put(others, id, order), <<Replaced(request, order.left)>>)
    IN  IF replaced \notin DOMAIN engine THEN {Outcome(engine, <<Refused(id, reason)>>) : reason \in Reasons \cup {Gone} }
        ELSE {Outcome(engine, <<Refused(id, reason)>>) : reason \in Reasons}
             \cup (IF order.left = 0 THEN {ended} ELSE IF Rests(order) THEN {stands} ELSE {ended, stands})

Outcomes(request) ==
    CASE request.is = "new_order_message" -> Entered(request)
      [] request.is = "cancel_order_message" -> Withdrawn(request)
      [] request.is = "replace_order_message" -> Exchanged(request)

Traded(open, id, quantity) ==
    IF id \notin DOMAIN open THEN open
    ELSE IF open[id].left = quantity THEN Drop(open, id)
    ELSE [open EXCEPT ![id].left = @ - quantity, ![id].executed = @ + quantity]

(* The engine takes the next request, and answers it in any way it may *)
Take ==
    /\ requests # <<>>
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

Opened ==
    [orders |-> gateway.orders, last |-> gateway.last, given |-> gateway.given, ledger |-> ledger, broken |-> broken,
     id |-> 0, order |-> <<>>, message |-> <<>>, sent |-> <<>>, over |-> FALSE]

Settled(state) ==
    /\ gateway' = [orders |-> state.orders, last |-> state.last, given |-> state.given]
    /\ requests' = requests \o state.sent
    /\ ledger' = state.ledger
    /\ broken' = state.broken

Sent(request) ==
    /\ client' = [requests |-> client.requests + 1, highest |-> IF request.number > client.highest THEN request.number ELSE client.highest]
    /\ Settled(Through(Opened, request, Path[request.is]))
    /\ UNCHANGED <<events, engine>>

(* A request is given the next number, or any the client has used: to skip one is only to call the next by another name *)
Request ==
    /\ client.requests < Requests
    /\ \/ \E number \in 1..(client.highest + 1), quantity \in Quantities, price \in Prices, life \in Lives, breaks \in SUBSET Rules :
            \/ Sent([is |-> "Enter", number |-> number, quantity |-> quantity, price |-> price, life |-> life, breaks |-> breaks])
            \/ \E names \in 1..client.highest :
                 Sent([is |-> "Replace", number |-> number, names |-> names, quantity |-> quantity, price |-> price, life |-> life, breaks |-> breaks])
       \/ \E names \in 1..client.highest, quantity \in {0} \cup Quantities :
            Sent([is |-> "Change", number |-> 0, names |-> names, quantity |-> quantity, breaks |-> {}])

Hear ==
    /\ events # <<>>
    /\ events' = Tail(events)
    /\ Settled(Respond(Opened, Head(events)))
    /\ UNCHANGED <<engine, client>>

Quiet == requests = <<>> /\ events = <<>>

Init ==
    /\ gateway = [orders |-> Empty, last |-> 0, given |-> 0]
    /\ requests = <<>>
    /\ events = <<>>
    /\ engine = Empty
    /\ client = [requests |-> 0, highest |-> 0]
    /\ ledger = <<>>
    /\ broken = {}

Next ==
    \/ Request
    \/ Take \/ Trade \/ Eliminate
    \/ Hear
    \/ Quiet /\ UNCHANGED vars

Spec == Init /\ [][Next]_vars

-----------------------------------------------------------------------------
(* The claims *)

(* No two orders the gateway holds have one reference *)
OneOrderAReference == \A a, b \in DOMAIN gateway.orders : gateway.orders[a].reference = gateway.orders[b].reference => a = b

(* Once nothing is on its way, the client was told whether every order and every replace the gateway took was taken *)
Answered == Quiet => \A id \in DOMAIN ledger : ledger[id].answers = 1

(* And of the end of every order the gateway holds no more, and of no other *)
EndsAreTold == Quiet => \A id \in DOMAIN ledger : ledger[id].open <=> id \in DOMAIN gateway.orders

(* And no order the client canceled is held *)
CanceledOrGone == Quiet => \A id \in DOMAIN ledger : ledger[id].canceling => id \notin DOMAIN gateway.orders

(* And the gateway holds the orders the engine has open, with what each has left and has executed *)
HeldAsTheEngineHasIt ==
    Quiet =>
        /\ DOMAIN gateway.orders = DOMAIN engine
        /\ \A id \in DOMAIN engine : gateway.orders[id].remaining = engine[id].left /\ gateway.orders[id].executed = engine[id].executed

(* No order and no replace is answered twice *)
AnsweredOnce == "AnsweredOnce" \notin broken

(* Nothing is told of an order after its end *)
NothingAfterTheEnd == "NothingAfterTheEnd" \notin broken

(* What an order is told to have executed and to end with is what it was told to be open for *)
AddsUp == "AddsUp" \notin broken
=============================================================================

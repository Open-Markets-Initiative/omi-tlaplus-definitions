--------------------- MODULE IexOptions_Open_Exchange ----------------------
(***************************************************************************)
(* IEX Options Open                                                        *)
(*                                                                         *)
(* Generated from exchange Iex.IexOptions.Options.Open.Exchange, as its    *)
(* compiled models state it: its internal messages, its engine, its order  *)
(* entry, its Deep feed and book Iex.IexOptions.Options, which a           *)
(* subscriber to it builds.                                                *)
(*                                                                         *)
(* Each client has a gateway of its own. A sequencer hands every gateway's *)
(* messages to one matching engine, which matches one instrument by price  *)
(* and then as Pro-Rata shares what comes, and tells each gateway and each *)
(* feed what it did. A client may ask for anything at any time, and any    *)
(* message may wait on its way for any other.                              *)
(*                                                                         *)
(* An order is of a kind: "Rests", where what does not trade rests at its  *)
(* price, "Immediate", where it is eliminated, "Market", which trades at   *)
(* any price and never rests, "Refused", which the engine does not run.    *)
(*                                                                         *)
(* An order is entered for a "Customer", whose orders at a price are       *)
(* filled first, or for any "Other".                                       *)
(*                                                                         *)
(* TLC checks the claims at the end of the module in every state reached   *)
(* with the few clients, requests, prices and quantities a configuration   *)
(* gives, and says nothing of more of them.                                *)
(*                                                                         *)
(* Left out: the bytes of every message, a client's login and its session, *)
(* a link or a part that fails, the time, and each message of a feed that  *)
(* changes nothing of the book a subscriber builds.                        *)
(*                                                                         *)
(* Left out as well, and so not checked: trading in AAPL 270115P00250000;  *)
(* a market order whose life is the Session.                               *)
(*                                                                         *)
(* License: MIT No Attribution                                             *)
(***************************************************************************)
EXTENDS Integers, Sequences, FiniteSets, TLC

CONSTANTS
    Clients,     \* the clients, each with a gateway of its own
    Requests,    \* the most requests sent, all told
    Prices,      \* the prices a limit order may state
    Quantities,  \* the quantities a request may state
    Kinds,       \* the kinds of order sent, of those named above
    Capacities   \* the capacities an order is entered in

VARIABLES
    gateways,  \* each client's gateway: its open orders, and what it waits on
    inbound,   \* each gateway's link to the sequencer
    events,    \* the engine's link to each gateway
    bids,      \* resting buys, best first and then oldest first
    asks,      \* resting sells, best first and then oldest first
    seen,      \* the book a subscriber to each feed has built
    ledger,    \* what each client asked, and what it was told of it
    broken     \* the claims a report has broken

vars == <<gateways, inbound, events, bids, asks, seen, ledger, broken>>

Buy == "B"
Sell == "S"
NoOrder == <<>>

Empty == [key \in {} |-> 0]
Put(held, key, value) == [k \in DOMAIN held \cup {key} |-> IF k = key THEN value ELSE held[k]]
Drop(held, key) == [k \in DOMAIN held \ {key} |-> held[k]]
Least(a, b) == IF a < b THEN a ELSE b

-----------------------------------------------------------------------------
(* The matching engine *)

Book == bids \o asks
Resting(id) == {i \in 1..Len(Book) : Book[i].id = id}
Order(id) == Book[CHOOSE i \in Resting(id) : TRUE]

Crosses(order, resting) ==
    \/ order.kind = "Market"
    \/ order.side = Buy /\ resting.price <= order.price
    \/ order.side = Sell /\ resting.price >= order.price

Ahead(order, resting) ==
    IF order.side = Buy THEN resting.price >= order.price ELSE resting.price <= order.price

(* Pro-Rata shares an order among those resting at one price. It is given what the order has left, the orders there, the
   earliest first, and the fills made so far *)

RECURSIVE Total(_)
Total(orders) == IF orders = <<>> THEN 0 ELSE Head(orders).quantity + Total(Tail(orders))

Shared(at, share(_)) ==
    LET fills == [i \in 1..Len(at.resting) |-> [at.resting[i] EXCEPT !.quantity = share(i)]]
        left == [i \in 1..Len(at.resting) |-> [at.resting[i] EXCEPT !.quantity = @ - share(i)]]
        some(orders) == SelectSeq(orders, LAMBDA order : order.quantity > 0)
    IN  [left |-> at.left - Total(fills), resting |-> some(left), fills |-> at.fills \o some(fills)]

(* To the orders entered for a customer, the earliest first *)
ToCustomers(at) ==
    LET customer(order) == order.capacity = "Customer"
        before(i) == Total(SelectSeq(SubSeq(at.resting, 1, i - 1), customer))
        share(i) == IF customer(at.resting[i]) THEN Least(at.resting[i].quantity, at.left - Least(before(i), at.left)) ELSE 0
    IN  Shared(at, share)

(* To each its part by size, rounded down, and none where that is less than the least *)
BySize(at, least) ==
    LET resting == Total(at.resting)
        part(i) == (at.resting[i].quantity * Least(at.left, resting)) \div resting
        share(i) == IF part(i) >= least THEN part(i) ELSE 0
    IN  Shared(at, share)

(* One at a time, to each from the largest to the smallest, the earlier of equals first, and round again while any is left *)
ToLargest(at) ==
    LET quantity(i) == at.resting[i].quantity
        given(rounds) == Total([i \in 1..Len(at.resting) |-> [at.resting[i] EXCEPT !.quantity = Least(@, rounds)]])
        whole == CHOOSE rounds \in 0..at.left : given(rounds) <= at.left /\ (given(rounds + 1) > at.left \/ given(rounds + 1) = given(rounds))
        turn(i) == Cardinality({j \in 1..Len(at.resting) : quantity(j) > quantity(i) \/ (quantity(j) = quantity(i) /\ j <= i)})
        share(i) == Least(quantity(i), whole) + (IF quantity(i) > whole /\ turn(i) <= at.left - given(whole) THEN 1 ELSE 0)
    IN  Shared(at, share)

Allocated_Residual(at) == ToLargest(at)

Allocated_Done(at) == at

Allocated_Size(at) ==
    LET taken == BySize(at, 1)
    IN  IF taken.left > 0 THEN Allocated_Residual(taken)
        ELSE IF taken.left = 0 THEN Allocated_Done(taken)
        ELSE taken

Allocated_Customers(at) ==
    LET taken == ToCustomers(at)
    IN  IF taken.left > 0 THEN Allocated_Size(taken)
        ELSE IF taken.left = 0 THEN Allocated_Done(taken)
        ELSE taken

Rested(book, order) ==
    LET place == Cardinality({i \in 1..Len(book) : Ahead(order, book[i])})
        entry == [id |-> order.id, price |-> order.price, quantity |-> order.quantity, total |-> order.total, capacity |-> order.capacity]
    IN  SubSeq(book, 1, place) \o <<entry>> \o SubSeq(book, place + 1, Len(book))

OrderReplaced(replaced, order, quantity, arrival) ==
    [is |-> "order_replaced_message", order_id |-> replaced, replacement_id |-> order.id, side |-> order.side,
     price |-> order.price, quantity |-> quantity, arrival |-> arrival]

RECURSIVE Cross(_, _, _, _)
Cross(order, book, replaced, raised) ==
    IF order.quantity = 0 \/ book = <<>> \/ ~Crosses(order, book[1])
    THEN [order |-> order, book |-> book, replaced |-> replaced, raised |-> raised]
    ELSE
        LET price == book[1].price
            shared == Allocated_Customers([left |-> order.quantity, resting |-> SelectSeq(book, LAMBDA resting : resting.price = price), fills |-> <<>>])
            trades == [i \in 1..Len(shared.fills) |->
                          [is |-> "trade_message", aggressor_order_id |-> order.id, resting_order_id |-> shared.fills[i].id,
                           price |-> price, quantity |-> shared.fills[i].quantity, replaced_order_id |-> IF i = 1 THEN replaced ELSE NoOrder]]
            told == IF replaced = NoOrder THEN trades ELSE <<OrderReplaced(replaced, order, order.quantity, "Y")>> \o trades
        IN  Cross([order EXCEPT !.quantity = shared.left], shared.resting \o SelectSeq(book, LAMBDA resting : resting.price # price), NoOrder, raised \o told)

Entered(order, replaced) ==
    LET own == SelectSeq(IF order.side = Buy THEN bids ELSE asks, LAMBDA resting : resting.id # replaced)
        accepted == IF replaced = NoOrder THEN <<[is |-> "order_accepted_message", order_id |-> order.id]>> ELSE <<>>
        crossed == Cross(order, IF order.side = Buy THEN asks ELSE bids, replaced, accepted)
        left == crossed.order
        rests == left.quantity > 0 /\ left.kind = "Rests"
        stands == IF crossed.replaced = NoOrder THEN <<>>
                  ELSE <<OrderReplaced(crossed.replaced, left, IF rests THEN left.quantity ELSE 0, "N")>>
        after ==
            IF rests THEN
                IF crossed.replaced # NoOrder THEN <<>>
                ELSE <<[is |-> "order_rested_message", order_id |-> left.id, side |-> left.side, price |-> left.price, quantity |-> left.quantity]>>
            ELSE IF left.quantity > 0 THEN <<[is |-> "order_eliminated_message", order_id |-> left.id, quantity |-> left.quantity]>>
            ELSE <<>>
        book == IF rests THEN Rested(own, left) ELSE own
    IN  [bids |-> IF order.side = Buy THEN book ELSE crossed.book,
         asks |-> IF order.side = Buy THEN crossed.book ELSE book,
         raised |-> crossed.raised \o stands \o after]

Raised(event) == [bids |-> bids, asks |-> asks, raised |-> <<event>>]
Refused(id, reason) == Raised([is |-> "order_refused_message", order_id |-> id, refusal_reason |-> reason])


NewOrder(message) ==
    IF message.order.kind = "Refused" THEN Refused(message.order.id, "L")
    ELSE Entered([message.order EXCEPT !.total = message.order.quantity], NoOrder)

CancelOrder(message) ==
    IF Resting(message.order_id) = {} THEN Raised([is |-> "cancel_refused_message", order_id |-> message.order_id])
    ELSE [bids |-> SelectSeq(bids, LAMBDA resting : resting.id # message.order_id),
          asks |-> SelectSeq(asks, LAMBDA resting : resting.id # message.order_id),
          raised |-> <<[is |-> "order_canceled_message", order_id |-> message.order_id]>>]

(* A replacement whose total its order has reached already: made with nothing left open, and ended *)
Reached(order, replaced) ==
    [bids |-> SelectSeq(bids, LAMBDA resting : resting.id # replaced),
     asks |-> SelectSeq(asks, LAMBDA resting : resting.id # replaced),
     raised |-> <<OrderReplaced(replaced, order, 0, "N"),
                  [is |-> "order_eliminated_message", order_id |-> order.id, quantity |-> 0]>>]

(* A replace states the shares liable on its order, what it has executed included *)
ReplaceOrder(message) ==
    IF message.order.kind = "Refused" THEN Refused(message.order.id, "L")
    ELSE IF Resting(message.replaced_order_id) = {} THEN Refused(message.order.id, "P")
    ELSE
        LET resting == Order(message.replaced_order_id)
            executed == resting.total - resting.quantity
            total == message.order.quantity
        IN  IF total <= executed THEN Reached(message.order, message.replaced_order_id)
            ELSE Entered([message.order EXCEPT !.quantity = total - executed, !.total = total], message.replaced_order_id)

Matched(message) ==
    CASE message.is = "new_order_message" -> NewOrder(message)
      [] message.is = "cancel_order_message" -> CancelOrder(message)
      [] message.is = "replace_order_message" -> ReplaceOrder(message)

-----------------------------------------------------------------------------
(* What a book makes of each message *)

OrderAdd(book, id, side, price, quantity) ==
    IF id \in DOMAIN book THEN book ELSE Put(book, id, [side |-> side, price |-> price, quantity |-> quantity])

OrderDelete(book, id) == Drop(book, id)

OrderExecute(book, id, quantity) ==
    IF id \notin DOMAIN book THEN book
    ELSE IF book[id].quantity <= quantity THEN Drop(book, id)
    ELSE [book EXCEPT ![id].quantity = @ - quantity]

OrderReplace(book, id, replacement, price, quantity) ==
    IF id \notin DOMAIN book THEN book
    ELSE IF quantity = 0 THEN Drop(book, id)
    ELSE Put(Drop(book, id), replacement, [side |-> book[id].side, price |-> price, quantity |-> quantity])

(* The quantity a book of orders has on a side at a price, and a side's best price, 0 for none *)
RECURSIVE Quantity(_, _)
Quantity(book, ids) ==
    IF ids = {} THEN 0 ELSE LET id == CHOOSE i \in ids : TRUE IN book[id].quantity + Quantity(book, ids \ {id})

Level(book, side, price) == Quantity(book, {id \in DOMAIN book : book[id].side = side /\ book[id].price = price})

Best(book, side) ==
    LET prices == {book[id].price : id \in {i \in DOMAIN book : book[i].side = side}}
    IN  IF prices = {} THEN 0
        ELSE CHOOSE price \in prices : \A other \in prices : IF side = Buy THEN price >= other ELSE price <= other

(* The book the feeds keep of the engine's events, Iex.IexOptions.Options.Open.Ipc.MarketByOrder, whose levels and quote they publish *)

Kept(book, event) ==
    CASE event.is = "order_rested_message" -> OrderAdd(book, event.order_id, (CASE event.side = "B" -> Buy [] event.side = "S" -> Sell), event.price, event.quantity)
      [] event.is = "trade_message" -> OrderExecute(book, event.resting_order_id, event.quantity)
      [] event.is = "order_canceled_message" -> OrderDelete(book, event.order_id)
      [] event.is = "order_replaced_message" -> (LET step1 == OrderDelete(book, event.order_id) step2 == IF event.arrival = "N" THEN OrderAdd(step1, event.replacement_id, (CASE event.side = "B" -> Buy [] event.side = "S" -> Sell), event.price, event.quantity) ELSE step1 step3 == IF event.quantity = 0 THEN OrderDelete(step2, event.replacement_id) ELSE step2 IN step3)
      [] OTHER -> book

(* The order an event is about, as the book held it before, else as it holds it after *)
Subject(before, after, id) == IF id \in DOMAIN before THEN before[id] ELSE after[id]

(* The Deep feed: each transform, the message it makes of an event *)

deep_add_order(event, before, after) ==
    IF event.is = "order_rested_message"
    THEN <<[is |-> "add_order_non_customer_message", order_id |-> event.order_id, side |-> (CASE event.side = "B" -> "1" [] event.side = "S" -> "2"), price |-> event.price, contracts |-> event.quantity]>>
    ELSE <<>>

deep_replaced_traded(event, before, after) ==
    IF event.is = "trade_message" /\ event.replaced_order_id # NoOrder
    THEN <<[is |-> "delete_order_message", order_id |-> event.replaced_order_id]>>
    ELSE <<>>

deep_order_execution(event, before, after) ==
    LET id == event.resting_order_id
        order == Subject(before, after, id)
    IN  IF event.is = "trade_message" /\ id \in DOMAIN before \cup DOMAIN after
        THEN <<[is |-> "order_execution_message", order_id |-> event.resting_order_id, executed_contracts |-> event.quantity]>>
        ELSE <<>>

deep_delete_order(event, before, after) ==
    IF event.is = "order_canceled_message"
    THEN <<[is |-> "delete_order_message", order_id |-> event.order_id]>>
    ELSE <<>>

deep_replaced_delete(event, before, after) ==
    IF event.is = "order_replaced_message" /\ event.arrival # "Y"
    THEN <<[is |-> "delete_order_message", order_id |-> event.order_id]>>
    ELSE <<>>

deep_replaced_add(event, before, after) ==
    IF event.is = "order_replaced_message" /\ event.quantity # 0 /\ event.arrival # "Y"
    THEN <<[is |-> "add_order_non_customer_message", order_id |-> event.replacement_id, side |-> (CASE event.side = "B" -> "1" [] event.side = "S" -> "2"), price |-> event.price, contracts |-> event.quantity]>>
    ELSE <<>>

Deep_Published(event, before, after) ==
    deep_add_order(event, before, after)
        \o deep_replaced_traded(event, before, after)
        \o deep_order_execution(event, before, after)
        \o deep_delete_order(event, before, after)
        \o deep_replaced_delete(event, before, after)
        \o deep_replaced_add(event, before, after)

(* What a subscriber's book, Iex.IexOptions.Options, makes of each message *)

Deep_Applied(book, message) ==
    CASE message.is = "add_order_non_customer_message" -> OrderAdd(book, message.order_id, (CASE message.side = "1" -> Buy [] message.side = "2" -> Sell), message.price, message.contracts)
      [] message.is = "delete_order_message" -> OrderDelete(book, message.order_id)
      [] message.is = "order_execution_message" -> OrderExecute(book, message.order_id, message.executed_contracts)

RECURSIVE Deep_Subscribed(_, _)
Deep_Subscribed(book, messages) ==
    IF messages = <<>> THEN book ELSE Deep_Subscribed(Deep_Applied(book, Head(messages)), Tail(messages))

(* Every subscriber's book, after what the engine raised *)

RECURSIVE Watched(_, _)
Watched(books, raised) ==
    IF raised = <<>> THEN books
    ELSE
        LET event == Head(raised)
            kept == Kept(books.Kept, event)
        IN  Watched([Kept |-> kept,
                     Deep |-> Deep_Subscribed(books.Deep, Deep_Published(event, books.Kept, kept))], Tail(raised))

-----------------------------------------------------------------------------
(* What a client was told, kept beside what it asked *)

Asked(request) ==
    [is |-> request.is, names |-> request.names, quantity |-> request.quantity, answers |-> 0, filled |-> 0, ended |-> "Open"]

Claim(state, name, holds) == IF holds THEN state ELSE [state EXCEPT !.broken = @ \cup {name}]

Answer(state, number) ==
    Claim([state EXCEPT !.ledger[number].answers = @ + 1], "AnsweredOnce", state.ledger[number].answers = 0)

Report(state, number, ended) ==
    Claim([state EXCEPT !.ledger[number].ended = ended], "NothingAfterTheEnd", state.ledger[number].ended = "Open")

(* The quantities a report states: what it says executed is the fills the client was told *)
Stated(state, number, order) ==
    Claim(state, "ExecutedAsFilled", order.executed = state.ledger[number].filled)

(* A request refused, naming an order that ended: told how it did *)
Rejected(state, number, names) ==
    LET told == Answer(Report(state, number, "Rejected"), number)
    IN  IF names \notin DOMAIN state.closed \/ state.ledger[names].ended = "Replaced" THEN told
        ELSE Claim(told, "EndedAsTold", state.closed[names] = state.ledger[names].ended)

-----------------------------------------------------------------------------
(* A gateway: its requests *)

(* An order is held by the number the engine knows it by, and named by the client's own reference *)
Named(state, reference) == {id \in DOMAIN state.orders : state.orders[id].reference = reference}
The(state, reference) == CHOOSE id \in Named(state, reference) : TRUE

Close(state, id, ended) ==
    IF id \notin DOMAIN state.orders THEN state
    ELSE [state EXCEPT !.orders = Drop(@, id), !.closed = Put(@, state.orders[id].reference, ended)]

Executed(order) == order.executed
Pending(state, id) == state.orders[id].replaces # 0
Hold(state, request, reference) == [state EXCEPT !.held = Append(@, [request |-> request, behind |-> reference])]

(* A request naming no order open is refused, but where a replace held is to give the order it names, which it waits behind too *)
Unopened(state, request) ==
    LET giving == {i \in 1..Len(state.held) : state.held[i].request.is = "Replace" /\ state.held[i].request.number = request.names}
    IN  IF giving = {} THEN Rejected(state, request.number, request.names)
        ELSE Hold(state, request, state.held[CHOOSE i \in giving : TRUE].behind)

New(client, state, request) ==
    LET order == [reference |-> request.number, side |-> request.side, price |-> request.price, kind |-> request.kind,
                  quantity |-> request.quantity, remaining |-> request.quantity, replaces |-> 0, executed |-> 0, capacity |-> request.capacity]
    IN  [state EXCEPT !.orders = Put(@, request.number, order),
                      !.sent = Append(@, [is |-> "new_order_message",
                                          order |-> [id |-> <<client, request.number>>, side |-> order.side, price |-> order.price,
                                                     kind |-> order.kind, quantity |-> order.quantity, total |-> 0, capacity |-> order.capacity]])]

Cancel(client, state, request) ==
    LET id == The(state, request.names)
    IN  IF Named(state, request.names) = {} THEN Unopened(state, request)
        ELSE IF Pending(state, id) THEN Hold(state, request, request.names)
        ELSE [state EXCEPT !.canceling = Append(@, [order |-> id, by |-> request.number]),
                           !.sent = Append(@, [is |-> "cancel_order_message", order_id |-> <<client, id>>])]

(* A replace states its order's new total, which the engine takes what it executed off, and leaves open what of it the
   gateway has not heard executed until the engine says *)
Replace(client, state, request) ==
    LET id == The(state, request.names)
    IN  IF Named(state, request.names) = {} THEN Unopened(state, request)
        ELSE IF Pending(state, id) THEN Hold(state, request, request.names)
        ELSE
            LET replaced == state.orders[id]
                order == [replaced EXCEPT !.reference = request.number, !.price = request.price, !.quantity = request.quantity,
                                          !.remaining = IF request.quantity > Executed(replaced) THEN request.quantity - Executed(replaced) ELSE 0,
                                          !.replaces = id]
            IN  [state EXCEPT !.orders = Put(@, request.number, order),
                              !.sent = Append(@, [is |-> "replace_order_message", replaced_order_id |-> <<client, id>>,
                                                  order |-> [id |-> <<client, request.number>>, side |-> order.side, price |-> order.price,
                                                             kind |-> order.kind, quantity |-> order.quantity, total |-> 0, capacity |-> order.capacity]])]

Taken(client, state, request) ==
    CASE request.is = "New" -> New(client, state, request)
      [] request.is = "Cancel" -> Cancel(client, state, request)
      [] request.is = "Replace" -> Replace(client, state, request)

RECURSIVE Retaken(_, _, _)
Retaken(client, state, requests) ==
    IF requests = <<>> THEN state ELSE Retaken(client, Taken(client, state, Head(requests)), Tail(requests))

(* The requests held behind a replace, taken in turn once it is answered *)
Released(client, state, number) ==
    LET waiting == SelectSeq(state.held, LAMBDA held : held.behind = number)
    IN  Retaken(client, [state EXCEPT !.held = SelectSeq(@, LAMBDA held : held.behind # number)], [i \in 1..Len(waiting) |-> waiting[i].request])

-----------------------------------------------------------------------------
(* A gateway: the engine's events *)

Filled(state, id, quantity) ==
    IF id \notin DOMAIN state.orders THEN state
    ELSE
        LET number == state.orders[id].reference
            order == [state.orders[id] EXCEPT !.remaining = IF @ > quantity THEN @ - quantity ELSE 0, !.executed = @ + quantity]
            ended == IF order.remaining = 0 THEN "Filled" ELSE "Open"
            told == Report([state EXCEPT !.orders[id] = order, !.ledger[number].filled = @ + quantity], number, ended)
            stated == Claim(Stated(told, number, order), "NeverOverfilled", told.ledger[number].filled <= told.ledger[number].quantity)
        IN  IF order.remaining = 0 THEN Close(stated, id, "Filled") ELSE stated

(* An order canceled, or a cancel of it refused, answers the oldest cancel of it unanswered *)
Oldest(state, id) == CHOOSE i \in 1..Len(state.canceling) :
    state.canceling[i].order = id /\ \A j \in 1..(i - 1) : state.canceling[j].order # id

Uncanceled(state, i) == [state EXCEPT !.canceling = SubSeq(@, 1, i - 1) \o SubSeq(@, i + 1, Len(@))]

trade_message(client, state, event) ==
    LET resting == IF event.resting_order_id[1] = client THEN Filled(state, event.resting_order_id[2], event.quantity) ELSE state
    IN  IF event.aggressor_order_id[1] = client THEN Filled(resting, event.aggressor_order_id[2], event.quantity) ELSE resting

order_accepted_message(client, state, event) == Answer(state, state.orders[event.order_id[2]].reference)

order_canceled_message(client, state, event) ==
    LET id == event.order_id[2]
        i == Oldest(state, id)
    IN  IF id \notin DOMAIN state.orders THEN state
        ELSE Close(Answer(Report(Uncanceled(state, i), state.orders[id].reference, "Canceled"), state.canceling[i].by), id, "Canceled")

cancel_refused_message(client, state, event) ==
    LET i == Oldest(state, event.order_id[2])
        by == state.canceling[i].by
    IN  Rejected(Uncanceled(state, i), by, state.ledger[by].names)

order_eliminated_message(client, state, event) ==
    LET id == event.order_id[2]
    IN  IF id \notin DOMAIN state.orders THEN state
        ELSE Close(Report(state, state.orders[id].reference, "Canceled"), id, "Canceled")

order_replaced_message(client, state, event) ==
    LET replaced == event.order_id[2]
        id == event.replacement_id[2]
        number == state.orders[id].reference
        names == state.ledger[number].names
        closed == Close([state EXCEPT !.ledger[number].filled = state.ledger[names].filled], replaced, "Canceled")
        ended == Report(closed, names, "Replaced")
        order == [ended.orders[id] EXCEPT !.remaining = event.quantity, !.replaces = 0, !.executed = state.orders[replaced].executed]
        told == Stated([ended EXCEPT !.orders[id] = order], number, order)
    IN  Released(client, Answer(told, number), number)


order_refused_message(client, state, event) ==
    LET id == event.order_id[2]
        number == state.orders[id].reference
    IN  IF state.orders[id].replaces = 0 THEN Close(Answer(Report(state, number, "Rejected"), number), id, "Rejected")
        ELSE Released(client, Rejected([state EXCEPT !.orders = Drop(@, id)], number, state.ledger[number].names), number)

Heard(client, state, event) ==
    CASE event.is = "trade_message" -> trade_message(client, state, event)
      [] event.is = "order_accepted_message" -> order_accepted_message(client, state, event)
      [] event.is = "order_canceled_message" -> order_canceled_message(client, state, event)
      [] event.is = "cancel_refused_message" -> cancel_refused_message(client, state, event)
      [] event.is = "order_eliminated_message" -> order_eliminated_message(client, state, event)
      [] event.is = "order_replaced_message" -> order_replaced_message(client, state, event)
      [] event.is = "order_refused_message" -> order_refused_message(client, state, event)
      [] OTHER -> state

-----------------------------------------------------------------------------
(* The parts, each a step at a time *)

Init ==
    /\ gateways = [client \in Clients |-> [orders |-> Empty, closed |-> Empty, canceling |-> <<>>, held |-> <<>>]]
    /\ inbound = [client \in Clients |-> <<>>]
    /\ events = [client \in Clients |-> <<>>]
    /\ bids = <<>>
    /\ asks = <<>>
    /\ seen = [Kept |-> Empty, Deep |-> Empty]
    /\ ledger = [client \in Clients |-> <<>>]
    /\ broken = {}

Opened(client, asked) ==
    [orders |-> gateways[client].orders, closed |-> gateways[client].closed, canceling |-> gateways[client].canceling,
     held |-> gateways[client].held, sent |-> <<>>, ledger |-> asked, broken |-> broken]

Settled(client, state) ==
    /\ gateways' = [gateways EXCEPT ![client] = [orders |-> state.orders, closed |-> state.closed, canceling |-> state.canceling, held |-> state.held]]
    /\ inbound' = [inbound EXCEPT ![client] = @ \o state.sent]
    /\ ledger' = [ledger EXCEPT ![client] = state.ledger]
    /\ broken' = state.broken

Sent(client, request) ==
    /\ Settled(client, Taken(client, Opened(client, Append(ledger[client], Asked(request))), request))
    /\ UNCHANGED <<events, bids, asks, seen>>

RECURSIVE Sum(_, _)
Sum(counted, clients) ==
    IF clients = {} THEN 0 ELSE LET client == CHOOSE c \in clients : TRUE IN Len(counted[client]) + Sum(counted, clients \ {client})

Orders(client) == {number \in 1..Len(ledger[client]) : ledger[client][number].is # "Cancel"}

(* A client sends an order, or a cancel or a replace of any order it has asked for *)
Request(client) ==
    LET number == Len(ledger[client]) + 1
    IN  /\ Sum(ledger, Clients) < Requests
        /\ \/ \E side \in {Buy, Sell}, quantity \in Quantities, kind \in Kinds, capacity \in Capacities :
                \E price \in IF kind \in {"Market", "Refused", "Invalid"} THEN {0} ELSE Prices :
                    Sent(client, [is |-> "New", number |-> number, names |-> 0, side |-> side, price |-> price, quantity |-> quantity, kind |-> kind, capacity |-> capacity])
           \/ \E names \in Orders(client) :
                Sent(client, [is |-> "Cancel", number |-> number, names |-> names, quantity |-> 0])
           \/ \E names \in Orders(client), price \in Prices, quantity \in Quantities :
                Sent(client, [is |-> "Replace", number |-> number, names |-> names, price |-> price, quantity |-> quantity])

Party(client, event) ==
    IF event.is = "trade_message" THEN client \in {event.aggressor_order_id[1], event.resting_order_id[1]}
    ELSE event.order_id[1] = client

Told(raised) == [c \in Clients |-> events[c] \o SelectSeq(raised, LAMBDA event : event.is # "order_rested_message" /\ Party(c, event))]

(* The sequencer hands on the next message of any gateway, and the engine matches it: nothing else reads the link between them *)
Match(client) ==
    LET matched == Matched(Head(inbound[client]))
    IN  /\ inbound[client] # <<>>
        /\ inbound' = [inbound EXCEPT ![client] = Tail(@)]
        /\ bids' = matched.bids
        /\ asks' = matched.asks
        /\ seen' = Watched(seen, matched.raised)
        /\ events' = Told(matched.raised)
        /\ UNCHANGED <<gateways, ledger, broken>>

Hear(client) ==
    /\ events[client] # <<>>
    /\ events' = [events EXCEPT ![client] = Tail(@)]
    /\ Settled(client, Heard(client, Opened(client, ledger[client]), Head(events[client])))
    /\ UNCHANGED <<bids, asks, seen>>

Quiet == \A client \in Clients : inbound[client] = <<>> /\ events[client] = <<>>

Next ==
    \/ \E client \in Clients : Request(client) \/ Match(client) \/ Hear(client)
    \/ Quiet /\ UNCHANGED vars

Spec == Init /\ [][Next]_vars

(* Clients differ in nothing but their names *)
Alike == Permutations(Clients)

-----------------------------------------------------------------------------
(* The claims *)

(* The best buy is below the best sell *)
NeverCrossed == bids # <<>> /\ asks # <<>> => bids[1].price < asks[1].price

(* Each side is best price first, and no order rests with nothing left of it *)
BestPriceFirst ==
    /\ \A i \in 1..(Len(bids) - 1) : bids[i].price >= bids[i + 1].price
    /\ \A i \in 1..(Len(asks) - 1) : asks[i].price <= asks[i + 1].price
    /\ \A i \in 1..Len(Book) : Book[i].quantity > 0

(* Of a client's orders at one price, one that replaced none stands behind those it sent before *)
OldestFirst ==
    \A book \in {bids, asks} : \A i, j \in 1..Len(book) :
        /\ i < j
        /\ book[i].price = book[j].price
        /\ book[i].id[1] = book[j].id[1]
        /\ ledger[book[i].id[1]][book[i].id[2]].is = "New"
        /\ ledger[book[j].id[1]][book[j].id[2]].is = "New"
        => book[i].id[2] < book[j].id[2]

(* What the next message of a gateway's has an order resting filled for *)
FilledBy(raised, id) ==
    LET trades == SelectSeq(raised, LAMBDA event : event.is = "trade_message" /\ event.resting_order_id = id)
    IN  Total([i \in 1..Len(trades) |-> [quantity |-> trades[i].quantity]])

Raising(client) == Matched(Head(inbound[client])).raised

(* No other order at a price is filled before every customer's there is, in full *)
CustomersFirst ==
    \A client \in {c \in Clients : inbound[c] # <<>>} :
        LET raised == Raising(client)
        IN  \A i, j \in 1..Len(Book) :
                Book[i].price = Book[j].price /\ Book[i].capacity = "Customer" /\ Book[j].capacity # "Customer" /\ FilledBy(raised, Book[j].id) > 0
                => FilledBy(raised, Book[i].id) = Book[i].quantity

(* Of two others at a price, the larger is never filled for less *)
LargerNoLess ==
    \A client \in {c \in Clients : inbound[c] # <<>>} :
        LET raised == Raising(client)
        IN  \A i, j \in 1..Len(Book) :
                Book[i].capacity # "Customer" /\ Book[j].capacity # "Customer" /\ Book[i].price = Book[j].price /\ Book[i].quantity > Book[j].quantity
                => FilledBy(raised, Book[i].id) >= FilledBy(raised, Book[j].id)

(* The engine's own book, as a subscriber would hold it *)
Shows ==
    [id \in {Book[i].id : i \in 1..Len(Book)} |->
        [side |-> IF \E i \in 1..Len(bids) : bids[i].id = id THEN Buy ELSE Sell,
         price |-> Order(id).price, quantity |-> Order(id).quantity]]

(* The book the feeds are published from is the engine's *)
KeptAsItIs == seen.Kept = Shows

(* A Deep subscriber's book is the engine's *)
Deep_SeenAsItIs == seen.Deep = Shows

(* Once nothing is on its way, every request was answered, and no gateway holds one back *)
Answered ==
    Quiet => \A client \in Clients :
        /\ \A number \in 1..Len(ledger[client]) : ledger[client][number].answers = 1
        /\ gateways[client].held = <<>> /\ gateways[client].canceling = <<>>

(* And each gateway's open orders are the book's, with what is left of each *)
KeptAsItRests ==
    Quiet => \A client \in Clients :
        /\ {<<client, id>> : id \in DOMAIN gateways[client].orders} = {id \in {Book[i].id : i \in 1..Len(Book)} : id[1] = client}
        /\ \A id \in DOMAIN gateways[client].orders : gateways[client].orders[id].remaining = Order(<<client, id>>).quantity

(* No request is answered twice *)
AnsweredOnce == "AnsweredOnce" \notin broken

(* Nothing is told of an order after its end *)
NothingAfterTheEnd == "NothingAfterTheEnd" \notin broken

(* No client is filled for more than it last asked *)
NeverOverfilled == "NeverOverfilled" \notin broken

(* What a report says an order executed is the fills its client was told *)
ExecutedAsFilled == "ExecutedAsFilled" \notin broken

(* A request naming an order that ended is told how it did *)
EndedAsTold == "EndedAsTold" \notin broken

(* The module of a gateway by itself holds with any engine that does no more than this: it answers each message of a
   client's first, with one of the answers there are to it, then tells what it did to each order open, and leaves
   open what it told of. This engine is one, so what holds of the gateway there holds of it here. *)

(* What a client has open in a book *)
Standing(book, client) ==
    [id \in {id \in {book[i].id : i \in 1..Len(book)} : id[1] = client} |->
        LET order == book[CHOOSE i \in 1..Len(book) : book[i].id = id] IN [left |-> order.quantity, executed |-> order.total - order.quantity]]

Wrong(state) == [state EXCEPT !.right = FALSE]

(* The order a message enters that is not to be left open: one that never rests, and a replacement for no more than is executed *)
Fleeting(message, open) ==
    IF message.is = "cancel_order_message" THEN {}
    ELSE IF message.order.kind \notin {"Rests"} THEN {message.order.id}
    ELSE IF message.is # "replace_order_message" THEN {}
    ELSE IF message.replaced_order_id \notin DOMAIN open THEN {}
    ELSE IF message.order.quantity > open[message.replaced_order_id].executed THEN {} ELSE {message.order.id}

Lost(state, client, id, quantity) ==
    IF id[1] # client THEN state
    ELSE IF id \notin DOMAIN state.open THEN Wrong(state)
    ELSE IF state.open[id].left < quantity THEN Wrong(state)
    ELSE IF state.open[id].left = quantity THEN [state EXCEPT !.open = Drop(@, id)]
    ELSE [state EXCEPT !.open[id].left = @ - quantity, !.open[id].executed = @ + quantity]

(* What is left open by all it tells a client of after its answer *)
RECURSIVE Leaves(_, _, _, _)
Leaves(state, client, raised, fleeting) ==
    IF raised = <<>> THEN state
    ELSE LET event == Head(raised)
             left ==
                 CASE event.is = "trade_message" ->
                        Lost(Lost(state, client, event.resting_order_id, event.quantity), client, event.aggressor_order_id, event.quantity)
                   [] event.is = "order_eliminated_message" ->
                        IF event.order_id \notin DOMAIN state.open \cap fleeting THEN Wrong(state)
                        ELSE IF state.open[event.order_id].left # event.quantity THEN Wrong(state)
                        ELSE [state EXCEPT !.open = Drop(@, event.order_id)]
                   [] OTHER -> Wrong(state)
         IN  Leaves(left, client, Tail(raised), fleeting)

(* Its answer to a message, and what is open once it has answered: a replacement told as left with none is eliminated next *)
Answering(message, raised, open) ==
    LET Refuses(reasons) ==
            Len(raised) = 1 /\ raised[1].is = "order_refused_message" /\ raised[1].order_id = message.order.id /\ raised[1].refusal_reason \in reasons
        Reasons == {"T", "L"}
    IN  CASE message.is = "new_order_message" ->
               IF raised = <<>> THEN [open |-> open, right |-> FALSE]
               ELSE IF raised[1].is = "order_accepted_message"
                    THEN [open |-> Put(open, message.order.id, [left |-> message.order.quantity, executed |-> 0]), right |-> raised[1].order_id = message.order.id]
                    ELSE [open |-> open, right |-> Refuses(Reasons)]
          [] message.is = "cancel_order_message" ->
               LET id == message.order_id
               IN  IF id \in DOMAIN open THEN [open |-> Drop(open, id), right |-> raised = <<[is |-> "order_canceled_message", order_id |-> id]>>]
                   ELSE [open |-> open, right |-> raised = <<[is |-> "cancel_refused_message", order_id |-> id]>>]
          [] message.is = "replace_order_message" ->
               LET replaced == message.replaced_order_id
                   id == message.order.id
               IN  IF replaced \notin DOMAIN open THEN [open |-> open, right |-> Refuses(Reasons \cup {"P"})]
                   ELSE LET executed == open[replaced].executed
                            left == IF message.order.quantity > executed THEN message.order.quantity - executed ELSE 0
                            Replaces(quantity) ==
                                /\ raised # <<>> /\ raised[1].is = "order_replaced_message" /\ raised[1].quantity = quantity
                                /\ raised[1].order_id = replaced /\ raised[1].replacement_id = id
                            right == IF left = 0 THEN Replaces(0) /\ Len(raised) > 1 /\ raised[2].is = "order_eliminated_message" ELSE Refuses(Reasons) \/ Replaces(left) \/ (id \in Fleeting(message, open) /\ Replaces(0) /\ Len(raised) > 1 /\ raised[2].is = "order_eliminated_message")
                        IN  IF raised # <<>> /\ raised[1].is = "order_replaced_message"
                            THEN [open |-> Put(Drop(open, replaced), id, [left |-> left, executed |-> executed]), right |-> right]
                            ELSE [open |-> open, right |-> right]

(* The engine does with the next message of any gateway's what an engine may *)
KeepsToItsMessages ==
    \A sender \in {client \in Clients : inbound[client] # <<>>} :
        LET message == Head(inbound[sender])
            matched == Matched(message)
        IN  \A client \in Clients :
                LET raised == SelectSeq(matched.raised, LAMBDA event : event.is # "order_rested_message" /\ Party(client, event))
                    open == Standing(Book, client)
                    fleeting == IF client = sender THEN Fleeting(message, open) ELSE {}
                    left == IF client = sender /\ raised # <<>> THEN Leaves(Answering(message, raised, open), client, Tail(raised), fleeting)
                            ELSE IF client = sender THEN Answering(message, raised, open)
                            ELSE Leaves([open |-> open, right |-> TRUE], client, raised, fleeting)
                IN  left.right /\ left.open = Standing(matched.bids \o matched.asks, client) /\ DOMAIN left.open \cap fleeting = {}
=============================================================================

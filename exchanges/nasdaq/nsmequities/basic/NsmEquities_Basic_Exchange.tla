-------------------- MODULE NsmEquities_Basic_Exchange ---------------------
(***************************************************************************)
(* Nasdaq Stock Market Basic                                               *)
(*                                                                         *)
(* Generated from exchange Nasdaq.NsmEquities.Equities.Basic.Exchange, as  *)
(* its compiled models state it: its internal messages, its engine, its    *)
(* order entry, its TotalView feed and book Nasdaq.NsmEquities.Equities,   *)
(* which a subscriber to it builds.                                        *)
(*                                                                         *)
(* Each client has a gateway of its own. A sequencer hands every gateway's *)
(* messages to one matching engine, which matches one instrument by price  *)
(* and then time, and tells each gateway and each feed what it did. A      *)
(* client may ask for anything at any time, and any message may wait on    *)
(* its way for any other.                                                  *)
(*                                                                         *)
(* An order is of a kind: "Rests", where what does not trade rests at its  *)
(* price, "Immediate", where it is eliminated, "Market", which trades at   *)
(* any price and never rests, "Refused", which the engine does not run,    *)
(* "Invalid", which states what no order may, and as a replace has the     *)
(* order it names canceled.                                                *)
(*                                                                         *)
(* TLC checks the claims at the end of the module in every state reached   *)
(* with the few clients, requests, prices and quantities a configuration   *)
(* gives, and says nothing of more of them.                                *)
(*                                                                         *)
(* Left out: the bytes of every message, a client's login and its session, *)
(* a link or a part that fails, the time, and each message of a feed that  *)
(* changes nothing of the book a subscriber builds.                        *)
(*                                                                         *)
(* License: MIT No Attribution                                             *)
(***************************************************************************)
EXTENDS Integers, Sequences, FiniteSets, TLC

CONSTANTS
    Clients,     \* the clients, each with a gateway of its own
    Requests,    \* the most requests sent, all told
    Prices,      \* the prices a limit order may state
    Quantities,  \* the quantities a request may state
    Kinds        \* the kinds of order sent, of those named above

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

Rested(book, order) ==
    LET place == Cardinality({i \in 1..Len(book) : Ahead(order, book[i])})
        entry == [id |-> order.id, price |-> order.price, quantity |-> order.quantity, total |-> order.total]
    IN  SubSeq(book, 1, place) \o <<entry>> \o SubSeq(book, place + 1, Len(book))

OrderReplaced(replaced, order, quantity, arrival) ==
    [is |-> "order_replaced_message", order_id |-> replaced, replacement_id |-> order.id, side |-> order.side,
     price |-> order.price, quantity |-> quantity, arrival |-> arrival]

RECURSIVE Cross(_, _, _, _)
Cross(order, book, replaced, raised) ==
    IF order.quantity = 0 \/ book = <<>> \/ ~Crosses(order, book[1])
    THEN [order |-> order, book |-> book, replaced |-> replaced, raised |-> raised]
    ELSE
        LET best == Head(book)
            quantity == Least(order.quantity, best.quantity)
            trade == [is |-> "trade_message", aggressor_order_id |-> order.id, resting_order_id |-> best.id,
                      price |-> best.price, quantity |-> quantity, replaced_order_id |-> replaced]
            left == IF best.quantity = quantity THEN Tail(book) ELSE <<[best EXCEPT !.quantity = @ - quantity]>> \o Tail(book)
            told == IF replaced = NoOrder THEN <<trade>> ELSE <<OrderReplaced(replaced, order, order.quantity, "Y"), trade>>
        IN  Cross([order EXCEPT !.quantity = @ - quantity], left, NoOrder, raised \o told)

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


Nothing == [bids |-> bids, asks |-> asks, raised |-> <<>>]

NewOrder(message) ==
    IF message.order.kind = "Refused" THEN Refused(message.order.id, "O")
    ELSE Entered([message.order EXCEPT !.total = message.order.quantity], NoOrder)

CancelOrder(message) ==
    IF Resting(message.order_id) = {} THEN Nothing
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
    IF Resting(message.replaced_order_id) = {} THEN Refused(message.order.id, "E")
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

(* The TotalView feed: each transform, the message it makes of an event *)

totalview_add_order(event) ==
    IF event.is = "order_rested_message"
    THEN <<[is |-> "add_order_no_mpid_attribution_message", order_reference_number |-> event.order_id, buy_sell_indicator |-> event.side, price |-> event.price, shares |-> event.quantity]>>
    ELSE <<>>

totalview_replaced_traded(event) ==
    IF event.is = "trade_message" /\ event.replaced_order_id # NoOrder
    THEN <<[is |-> "order_delete_message", order_reference_number |-> event.replaced_order_id]>>
    ELSE <<>>

totalview_order_executed(event) ==
    IF event.is = "trade_message"
    THEN <<[is |-> "order_executed_message", order_reference_number |-> event.resting_order_id, executed_shares |-> event.quantity]>>
    ELSE <<>>

totalview_order_delete(event) ==
    IF event.is = "order_canceled_message"
    THEN <<[is |-> "order_delete_message", order_reference_number |-> event.order_id]>>
    ELSE <<>>

totalview_order_replace(event) ==
    IF event.is = "order_replaced_message" /\ event.quantity # 0 /\ event.arrival # "Y"
    THEN <<[is |-> "order_replace_message", original_order_reference_number |-> event.order_id, new_order_reference_number |-> event.replacement_id, price |-> event.price, shares |-> event.quantity]>>
    ELSE <<>>

totalview_order_replaced_away(event) ==
    IF event.is = "order_replaced_message" /\ event.quantity = 0 /\ event.arrival # "Y"
    THEN <<[is |-> "order_delete_message", order_reference_number |-> event.order_id]>>
    ELSE <<>>

TotalView_Published(event) ==
    totalview_add_order(event)
        \o totalview_replaced_traded(event)
        \o totalview_order_executed(event)
        \o totalview_order_delete(event)
        \o totalview_order_replace(event)
        \o totalview_order_replaced_away(event)

(* What a subscriber's book, Nasdaq.NsmEquities.Equities, makes of each message *)

TotalView_Applied(book, message) ==
    CASE message.is = "add_order_no_mpid_attribution_message" -> OrderAdd(book, message.order_reference_number, (CASE message.buy_sell_indicator = "B" -> Buy [] message.buy_sell_indicator = "S" -> Sell), message.price, message.shares)
      [] message.is = "order_delete_message" -> OrderDelete(book, message.order_reference_number)
      [] message.is = "order_executed_message" -> OrderExecute(book, message.order_reference_number, message.executed_shares)
      [] message.is = "order_replace_message" -> OrderReplace(book, message.original_order_reference_number, message.new_order_reference_number, message.price, message.shares)

RECURSIVE TotalView_Subscribed(_, _)
TotalView_Subscribed(book, messages) ==
    IF messages = <<>> THEN book ELSE TotalView_Subscribed(TotalView_Applied(book, Head(messages)), Tail(messages))

(* Every subscriber's book, after what the engine raised *)

RECURSIVE Watched(_, _)
Watched(books, raised) ==
    IF raised = <<>> THEN books
    ELSE
        LET event == Head(raised)
        IN  Watched([TotalView |-> TotalView_Subscribed(books.TotalView, TotalView_Published(event))], Tail(raised))

-----------------------------------------------------------------------------
(* What a client was told, kept beside what it asked *)

Asked(request) ==
    [is |-> request.is, names |-> request.names, quantity |-> request.quantity, answers |-> 0, filled |-> 0, ended |-> "Open"]

Claim(state, name, holds) == IF holds THEN state ELSE [state EXCEPT !.broken = @ \cup {name}]

Answer(state, number) ==
    Claim([state EXCEPT !.ledger[number].answers = @ + 1], "AnsweredOnce", state.ledger[number].answers = 0)

Report(state, number, ended) ==
    Claim([state EXCEPT !.ledger[number].ended = ended], "NothingAfterTheEnd", state.ledger[number].ended = "Open")

(* A request refused *)
Rejected(state, number) == Answer(Report(state, number, "Rejected"), number)

-----------------------------------------------------------------------------
(* A gateway: its requests, each passed on as it comes *)

Close(state, id, ended) ==
    IF id \notin DOMAIN state.orders THEN state
    ELSE [state EXCEPT !.orders = Drop(@, id), !.closed = Put(@, id, ended)]

(* A request naming an order the gateway does not have open is not answered *)
Unheard(state, number) == [state EXCEPT !.ledger[number].ended = "Unheard"]

Order_Sent(client, request, order) ==
    [id |-> <<client, request.number>>, side |-> order.side, price |-> order.price, kind |-> order.kind,
     quantity |-> order.quantity, total |-> 0]

New(client, state, request) ==
    LET order == [side |-> request.side, price |-> request.price, kind |-> request.kind,
                  quantity |-> request.quantity, remaining |-> request.quantity, executed |-> 0, replaces |-> 0]
    IN  IF request.kind \in {"Refused", "Invalid"} THEN Rejected(state, request.number)
        ELSE [state EXCEPT !.orders = Put(@, request.number, order),
                           !.sent = Append(@, [is |-> "new_order_message", order |-> Order_Sent(client, request, order)])]

Cancel_Sent(client, id) == [is |-> "cancel_order_message", order_id |-> <<client, id>>]

Cancel(client, state, request) ==
    IF request.names \notin DOMAIN state.orders THEN Unheard(state, request.number)
    ELSE [state EXCEPT !.sent = Append(@, Cancel_Sent(client, request.names))]

(* A replace states its order's new total, which the engine takes what it executed off, and leaves open what of it the
   gateway has not heard executed until the engine says *)
Replace(client, state, request) ==
    IF request.kind = "Refused" THEN Rejected(state, request.number)
    ELSE IF request.names \notin DOMAIN state.orders THEN Unheard(state, request.number)
    ELSE IF request.kind = "Invalid" THEN [Unheard(state, request.number) EXCEPT !.sent = Append(@, Cancel_Sent(client, request.names))]
    ELSE
        LET replaced == state.orders[request.names]
            order == [replaced EXCEPT !.price = request.price, !.kind = request.kind, !.quantity = request.quantity,
                                      !.remaining = IF request.quantity > replaced.executed THEN request.quantity - replaced.executed ELSE 0,
                                      !.replaces = request.names]
        IN  [state EXCEPT !.orders = Put(@, request.number, order),
                          !.sent = Append(@, [is |-> "replace_order_message", replaced_order_id |-> <<client, request.names>>,
                                              order |-> Order_Sent(client, request, order)])]

Taken(client, state, request) ==
    CASE request.is = "New" -> New(client, state, request)
      [] request.is = "Cancel" -> Cancel(client, state, request)
      [] request.is = "Replace" -> Replace(client, state, request)

-----------------------------------------------------------------------------
(* A gateway: the engine's events *)

(* What an order is filled for, or gives up *)
Lessened(state, id, quantity, ended) ==
    IF state.orders[id].remaining <= quantity THEN Close(Report(state, id, ended), id, ended)
    ELSE [state EXCEPT !.orders[id].remaining = @ - quantity]

Filled(state, id, quantity) ==
    IF id \notin DOMAIN state.orders THEN state
    ELSE
        LET told == [state EXCEPT !.orders[id].executed = @ + quantity, !.ledger[id].filled = @ + quantity]
        IN  Lessened(Claim(told, "NeverOverfilled", told.ledger[id].filled <= told.ledger[id].quantity), id, quantity, "Filled")

trade_message(client, state, event) ==
    LET resting == IF event.resting_order_id[1] = client THEN Filled(state, event.resting_order_id[2], event.quantity) ELSE state
    IN  IF event.aggressor_order_id[1] = client THEN Filled(resting, event.aggressor_order_id[2], event.quantity) ELSE resting

order_accepted_message(client, state, event) == Answer(state, event.order_id[2])

order_canceled_message(client, state, event) ==
    LET id == event.order_id[2]
    IN  IF id \notin DOMAIN state.orders THEN state ELSE Close(Report(state, id, "Canceled"), id, "Canceled")

order_eliminated_message(client, state, event) ==
    LET id == event.order_id[2]
    IN  IF id \notin DOMAIN state.orders THEN state ELSE Lessened(state, id, event.quantity, "Canceled")

order_replaced_message(client, state, event) ==
    LET replaced == event.order_id[2]
        id == event.replacement_id[2]
        chain == [Answer(state, id) EXCEPT !.ledger[id].filled = state.ledger[replaced].filled, !.orders[id].remaining = event.quantity,
                                            !.orders[id].executed = state.orders[replaced].executed]
    IN  Close(Report(chain, replaced, "Replaced"), replaced, "Replaced")

order_refused_message(client, state, event) ==
    LET id == event.order_id[2]
    IN  Close(Rejected(state, id), id, "Rejected")

Heard(client, state, event) ==
    CASE event.is = "trade_message" -> trade_message(client, state, event)
      [] event.is = "order_accepted_message" -> order_accepted_message(client, state, event)
      [] event.is = "order_canceled_message" -> order_canceled_message(client, state, event)
      [] event.is = "order_eliminated_message" -> order_eliminated_message(client, state, event)
      [] event.is = "order_replaced_message" -> order_replaced_message(client, state, event)
      [] event.is = "order_refused_message" -> order_refused_message(client, state, event)

-----------------------------------------------------------------------------
(* The parts, each a step at a time *)

Init ==
    /\ gateways = [client \in Clients |-> [orders |-> Empty, closed |-> Empty, canceling |-> <<>>, held |-> <<>>]]
    /\ inbound = [client \in Clients |-> <<>>]
    /\ events = [client \in Clients |-> <<>>]
    /\ bids = <<>>
    /\ asks = <<>>
    /\ seen = [TotalView |-> Empty]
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
        /\ \/ \E side \in {Buy, Sell}, quantity \in Quantities, kind \in Kinds :
                \E price \in IF kind \in {"Market", "Refused", "Invalid"} THEN {0} ELSE Prices :
                    Sent(client, [is |-> "New", number |-> number, names |-> 0, side |-> side, price |-> price, quantity |-> quantity, kind |-> kind])
           \/ \E names \in Orders(client) :
                Sent(client, [is |-> "Cancel", number |-> number, names |-> names, quantity |-> 0])
           \/ \E names \in Orders(client), quantity \in Quantities, kind \in Kinds :
                \E price \in IF kind \in {"Market", "Refused", "Invalid"} THEN {0} ELSE Prices :
                    Sent(client, [is |-> "Replace", number |-> number, names |-> names, price |-> price, quantity |-> quantity, kind |-> kind])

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

(* The engine's own book, as a subscriber would hold it *)
Shows ==
    [id \in {Book[i].id : i \in 1..Len(Book)} |->
        [side |-> IF \E i \in 1..Len(bids) : bids[i].id = id THEN Buy ELSE Sell,
         price |-> Order(id).price, quantity |-> Order(id).quantity]]

(* A TotalView subscriber's book is the engine's *)
TotalView_SeenAsItIs == seen.TotalView = Shows

(* Once nothing is on its way, every order and every replace of one still open was answered *)
Answered ==
    Quiet => \A client \in Clients : \A number \in Orders(client) :
        ledger[client][number].answers = IF ledger[client][number].ended = "Unheard" THEN 0 ELSE 1

(* And no order a client canceled has anything left open *)
CanceledOrGone ==
    Quiet => \A client \in Clients : \A number \in 1..Len(ledger[client]) :
        LET id == ledger[client][number].names
        IN  ledger[client][number].is = "Cancel" /\ ledger[client][id].ended = "Open" => gateways[client].orders[id].remaining = 0

(* And each gateway's open orders are the book's, with what is left of each *)
KeptAsItRests ==
    Quiet => \A client \in Clients :
        /\ {<<client, id>> : id \in {n \in DOMAIN gateways[client].orders : gateways[client].orders[n].remaining > 0}} = {id \in {Book[i].id : i \in 1..Len(Book)} : id[1] = client}
        /\ \A id \in {n \in DOMAIN gateways[client].orders : gateways[client].orders[n].remaining > 0} : gateways[client].orders[id].remaining = Order(<<client, id>>).quantity

(* And none keeps an order open that has nothing left *)
NoneOpenEmpty ==
    Quiet => \A client \in Clients : \A id \in DOMAIN gateways[client].orders : gateways[client].orders[id].remaining > 0

(* No request is answered twice *)
AnsweredOnce == "AnsweredOnce" \notin broken

(* Nothing is told of an order after its end *)
NothingAfterTheEnd == "NothingAfterTheEnd" \notin broken

(* No client is filled for more than it last asked *)
NeverOverfilled == "NeverOverfilled" \notin broken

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
        Reasons == {"O"}
    IN  CASE message.is = "new_order_message" ->
               IF raised = <<>> THEN [open |-> open, right |-> FALSE]
               ELSE IF raised[1].is = "order_accepted_message"
                    THEN [open |-> Put(open, message.order.id, [left |-> message.order.quantity, executed |-> 0]), right |-> raised[1].order_id = message.order.id]
                    ELSE [open |-> open, right |-> Refuses(Reasons)]
          [] message.is = "cancel_order_message" ->
               LET id == message.order_id
               IN  IF id \in DOMAIN open THEN [open |-> Drop(open, id), right |-> raised = <<[is |-> "order_canceled_message", order_id |-> id]>>]
                   ELSE [open |-> open, right |-> raised = <<>>]
          [] message.is = "replace_order_message" ->
               LET replaced == message.replaced_order_id
                   id == message.order.id
               IN  IF replaced \notin DOMAIN open THEN [open |-> open, right |-> Refuses(Reasons \cup {"E"})]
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

---------------------- MODULE IexOptions_Open_Engine -----------------------
(***************************************************************************)
(* IEX Options Open Matching Engine                                        *)
(*                                                                         *)
(* Generated from the matching engine of exchange                          *)
(* Iex.IexOptions.Options.Open.Exchange, as its compiled models state it:  *)
(* its internal messages, its book and what it raises.                     *)
(*                                                                         *)
(* The engine matches one instrument by price and then as Pro-Rata shares  *)
(* what comes. It is handed any message at any time, as if every gateway   *)
(* were its own: an order, or a cancel or a replace of any order numbered  *)
(* before, whether that is still open or ended long ago. Whatever holds    *)
(* here holds with whatever gateways an exchange has, as long as they      *)
(* number each order anew and leave a replacement the side of its order.   *)
(*                                                                         *)
(* An order is of a kind: "Rests", where what does not trade rests at its  *)
(* price, "Immediate", where it is eliminated, "Market", which trades at   *)
(* any price and never rests, "Refused", which the engine does not run.    *)
(*                                                                         *)
(* An order is entered for a "Customer", whose orders at a price are       *)
(* filled first, or for any "Other".                                       *)
(*                                                                         *)
(* TLC checks the claims at the end of the module in every state reached   *)
(* with the few orders, prices and quantities a configuration gives, and   *)
(* says nothing of more of them.                                           *)
(*                                                                         *)
(* Left out: the bytes of every message, the time, who sent an order, and  *)
(* what becomes of an event once it is raised.                             *)
(*                                                                         *)
(* Left out of the exchange's own module, and so of this: trading in AAPL  *)
(* 270115P00250000; a market order whose life is the Session.              *)
(*                                                                         *)
(* License: MIT No Attribution                                             *)
(***************************************************************************)
EXTENDS Integers, Sequences, FiniteSets, TLC

CONSTANTS
    Orders,      \* the most orders and replaces handed to the engine
    Prices,      \* the prices a limit order may state
    Quantities,  \* the quantities a message may state
    Kinds,       \* the kinds of order sent, of those named above
    Capacities   \* the capacities an order is entered in

VARIABLES
    bids,      \* resting buys, best first and then oldest first
    asks,      \* resting sells, best first and then oldest first
    numbered,  \* how many orders and replaces were handed to the engine, each numbered as it came
    broken     \* the claims a message has broken

vars == <<bids, asks, numbered, broken>>

Buy == "B"
Sell == "S"
NoOrder == 0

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
(* What the engine tells of what it did, and what is known of each order open from that alone *)

Known(matched) ==
    LET entered(book, sided(_)) ==
            [id \in {book[i].id : i \in 1..Len(book)} |->
                LET order == book[CHOOSE i \in 1..Len(book) : book[i].id = id]
                IN  [side |-> sided(order), price |-> order.price, left |-> order.quantity, executed |-> order.total - order.quantity]]
        buying(order) == Buy
        selling(order) == Sell
    IN  entered(matched.bids, buying) @@ entered(matched.asks, selling)

Doubt(state, claim, holds) == IF holds THEN state ELSE [state EXCEPT !.broken = @ \cup {claim}]

Filled(state, id, quantity, price) ==
    IF id \notin DOMAIN state.open THEN Doubt(state, "NothingAfterTheEnd", FALSE)
    ELSE
        LET order == state.open[id]
            limited == order.price = 0 \/ (IF order.side = Buy THEN price <= order.price ELSE price >= order.price)
            told == Doubt(Doubt(state, "NeverOverfilled", quantity \in 1..order.left), "NoWorsePrice", limited)
        IN  IF quantity >= order.left THEN [told EXCEPT !.open = Drop(@, id)]
            ELSE [told EXCEPT !.open[id].left = @ - quantity, !.open[id].executed = @ + quantity]

Rests(state, event) ==
    LET id == event.order_id
    IN  IF id \notin DOMAIN state.open THEN Doubt(state, "NothingAfterTheEnd", FALSE)
        ELSE Doubt(state, "ToldAsItIs",
                   /\ event.quantity = state.open[id].left
                   /\ event.side = state.open[id].side
                   /\ state.open[id].price \in {0, event.price})

Ended(state, id, quantity) ==
    IF id \notin DOMAIN state.open THEN Doubt(state, "NothingAfterTheEnd", FALSE)
    ELSE [Doubt(state, "ToldAsItIs", quantity = state.open[id].left) EXCEPT !.open = Drop(@, id)]

(* What follows an answer, or the day going on: trades, and orders that rest or end *)
RECURSIVE Learnt(_, _)
Learnt(state, raised) ==
    IF raised = <<>> THEN state
    ELSE
        LET event == Head(raised)
            next ==
                CASE event.is = "trade_message" ->
                       Filled(Filled(state, event.resting_order_id, event.quantity, event.price), event.aggressor_order_id, event.quantity, event.price)
                  [] event.is = "order_rested_message" -> Rests(state, event)
                  [] event.is = "order_eliminated_message" -> Ended(state, event.order_id, event.quantity)
                  [] OTHER -> Doubt(state, "Answered", FALSE)
        IN  Learnt(next, Tail(raised))

(* An order as its message states it, with what the one it replaces has executed *)
Stated(order, executed) ==
    [side |-> order.side, price |-> IF order.kind = "Market" THEN 0 ELSE order.price,
     left |-> IF order.quantity > executed THEN order.quantity - executed ELSE 0, executed |-> executed]

Refuses(raised, id) == Len(raised) = 1 /\ raised[1].is = "order_refused_message" /\ raised[1].order_id = id

(* The answer to a message, which comes first and is the only one, and then all that follows it *)
Answered_New(state, message, raised) ==
    LET id == message.order.id
    IN  IF raised # <<>> /\ raised[1].is = "order_accepted_message"
        THEN Learnt([Doubt(state, "Answered", raised[1].order_id = id) EXCEPT !.open = Put(@, id, Stated(message.order, 0))], Tail(raised))
        ELSE Doubt(state, "Answered", Refuses(raised, id))

Answered_Cancel(state, message, raised) ==
    LET id == message.order_id
    IN  IF raised # <<>> /\ raised[1].is = "order_canceled_message"
        THEN [Doubt(state, "Answered", Len(raised) = 1 /\ raised[1].order_id = id /\ id \in DOMAIN state.open) EXCEPT !.open = Drop(@, id)]
        ELSE Doubt(state, "Answered", (id \notin DOMAIN state.open) /\ raised = <<[is |-> "cancel_refused_message", order_id |-> id]>>)

(* A replacement told as left with nothing is one that ends at once *)
Answered_Replace(state, message, raised) ==
    LET id == message.replaced_order_id
    IN  IF raised # <<>> /\ raised[1].is = "order_replaced_message" /\ id \in DOMAIN state.open
        THEN LET order == Stated(message.order, state.open[id].executed)
                 replacement == raised[1].replacement_id
                 names == raised[1].order_id = id /\ replacement \in {message.order.id}
                 learnt == Learnt([Doubt(state, "Answered", names) EXCEPT !.open = Put(Drop(@, id), replacement, order)], Tail(raised))
                 left == raised[1].quantity = order.left \/ (raised[1].quantity = 0 /\ replacement \notin DOMAIN learnt.open)
             IN  Doubt(learnt, "ToldAsItIs", left /\ raised[1].side = order.side /\ order.price \in {0, raised[1].price})
        ELSE Doubt(state, "Answered", Refuses(raised, message.order.id) /\ (raised[1].refusal_reason = "P" => id \notin DOMAIN state.open))

Now == [bids |-> bids, asks |-> asks]

(* What is known once all is told is held against the book the engine leaves *)
Compared(state, matched) == Doubt(state, "ToldAsItIs", state.open = Known(matched)).broken

(* What an order resting is filled for *)
RECURSIVE Met(_, _)
Met(raised, id) ==
    IF raised = <<>> THEN 0
    ELSE Met(Tail(raised), id) + IF Head(raised).is = "trade_message" /\ Head(raised).resting_order_id = id THEN Head(raised).quantity ELSE 0

(* The orders it meets are filled a price at a time, each in full before any at the next, and at their own prices *)
InTurn(message, raised) ==
    LET across == IF message.order.side = Buy THEN asks ELSE bids
    IN  /\ \A i, j \in 1..Len(across) : i < j /\ across[i].price # across[j].price /\ Met(raised, across[j].id) > 0 => Met(raised, across[i].id) = across[i].quantity
        /\ \A n \in {n \in 1..Len(raised) : raised[n].is = "trade_message"} :
               \E i \in 1..Len(across) : across[i].id = raised[n].resting_order_id /\ across[i].price = raised[n].price

(* What is left of an order ends only where it crosses nothing that is left *)
Spent(message, matched) ==
    (\E n \in 1..Len(matched.raised) : matched.raised[n].is = "order_eliminated_message" /\ matched.raised[n].quantity > 0)
    => LET across == IF message.order.side = Buy THEN matched.asks ELSE matched.bids
       IN  \A i \in 1..Len(across) : ~Crosses(message.order, across[i])

Matching(message, matched) ==
    IF message.is = "cancel_order_message" THEN {}
    ELSE (IF InTurn(message, matched.raised) THEN {} ELSE {"TakenInTurn"}) \cup (IF Spent(message, matched) THEN {} ELSE {"TradesAllItCan"})

(* The claims a message breaks *)
Broken(message, matched) ==
    LET state == [open |-> Known(Now), broken |-> {}]
        told ==
            CASE message.is = "new_order_message" -> Answered_New(state, message, matched.raised)
              [] message.is = "cancel_order_message" -> Answered_Cancel(state, message, matched.raised)
              [] message.is = "replace_order_message" -> Answered_Replace(state, message, matched.raised)
    IN  Compared(told, matched) \cup Matching(message, matched)

-----------------------------------------------------------------------------
(* What the engine may be handed next *)

(* The next order, numbered as it comes. Only a limit order states a price *)
Sending(side, price, kind, quantity, capacity) ==
    [id |-> numbered + 1, side |-> side, price |-> price, kind |-> kind, quantity |-> quantity, total |-> 0, capacity |-> capacity]

Stating(kind) == IF kind \in {"Market", "Refused"} THEN {0} ELSE Prices

NewOrders ==
    UNION { {[is |-> "new_order_message", order |-> Sending(side, price, kind, quantity, capacity)] :
               side \in {Buy, Sell}, price \in Stating(kind), quantity \in Quantities, capacity \in Capacities} : kind \in Kinds}

(* Any order numbered so far, open or not *)
Cancels == {[is |-> "cancel_order_message", order_id |-> id] : id \in 1..numbered}

(* A replace of one is an order as well, of the side of the order it names and of its kind. What it says of one that ended is all the same *)
SideOf(id) == IF Resting(id) = {} THEN Buy ELSE IF \E i \in 1..Len(bids) : bids[i].id = id THEN Buy ELSE Sell
KindsOf(id) == IF Resting(id) = {} THEN Kinds ELSE {"Rests"}

Replacing ==
    UNION {UNION { {[is |-> "replace_order_message", replaced_order_id |-> id, order |-> Sending(SideOf(id), price, kind, quantity, IF Resting(id) = {} THEN CHOOSE capacity \in Capacities : TRUE ELSE Order(id).capacity)] :
                      price \in Prices, quantity \in Quantities} : kind \in KindsOf(id)} : id \in 1..numbered}

Messages == Cancels \cup IF numbered < Orders THEN NewOrders \cup Replacing ELSE {}

(* The engine, a message at a time *)

Init ==
    /\ bids = <<>>
    /\ asks = <<>>
    /\ numbered = 0
    /\ broken = {}

Match ==
    \E message \in Messages :
        LET matched == Matched(message)
        IN  /\ bids' = matched.bids
            /\ asks' = matched.asks
            /\ numbered' = IF message.is = "cancel_order_message" THEN numbered ELSE numbered + 1
            /\ broken' = broken \cup Broken(message, matched)

Next == Match

Spec == Init /\ [][Next]_vars

-----------------------------------------------------------------------------
(* The claims *)

(* The best buy is below the best sell *)
NeverCrossed == bids # <<>> /\ asks # <<>> => bids[1].price < asks[1].price

(* Each side is best price first, and no order rests with nothing left of it *)
BestPriceFirst ==
    /\ \A i \in 1..(Len(bids) - 1) : bids[i].price >= bids[i + 1].price
    /\ \A i \in 1..(Len(asks) - 1) : asks[i].price <= asks[i + 1].price
    /\ \A i \in 1..Len(Book) : Book[i].quantity > 0

(* Of the orders at one price, each stands behind those that came before it *)
OldestFirst ==
    \A book \in {bids, asks} : \A i \in 1..(Len(book) - 1) :
        book[i].price = book[i + 1].price => book[i].id < book[i + 1].id

(* What the next message has an order resting filled for *)
FilledBy(raised, id) ==
    LET trades == SelectSeq(raised, LAMBDA event : event.is = "trade_message" /\ event.resting_order_id = id)
    IN  Total([i \in 1..Len(trades) |-> [quantity |-> trades[i].quantity]])

(* No other order at a price is filled before every customer's there is, in full *)
CustomersFirst ==
    \A message \in NewOrders :
        LET raised == Matched(message).raised
        IN  \A i, j \in 1..Len(Book) :
                Book[i].price = Book[j].price /\ Book[i].capacity = "Customer" /\ Book[j].capacity # "Customer" /\ FilledBy(raised, Book[j].id) > 0
                => FilledBy(raised, Book[i].id) = Book[i].quantity

(* Of two others at a price, the larger is never filled for less *)
LargerNoLess ==
    \A message \in NewOrders :
        LET raised == Matched(message).raised
        IN  \A i, j \in 1..Len(Book) :
                Book[i].capacity # "Customer" /\ Book[j].capacity # "Customer" /\ Book[i].price = Book[j].price /\ Book[i].quantity > Book[j].quantity
                => FilledBy(raised, Book[i].id) >= FilledBy(raised, Book[j].id)

(* Every message is answered once, before anything else is told of it, and a late cancel as its gateways expect *)
Answered == "Answered" \notin broken

(* What the engine tells is enough to know every order it has open, and what is left of each *)
ToldAsItIs == "ToldAsItIs" \notin broken

(* Nothing is told of an order after its end *)
NothingAfterTheEnd == "NothingAfterTheEnd" \notin broken

(* No order is filled for more than is left of it *)
NeverOverfilled == "NeverOverfilled" \notin broken

(* Nor at a worse price than it states *)
NoWorsePrice == "NoWorsePrice" \notin broken

(* An order that arrives takes nothing out of turn *)
TakenInTurn == "TakenInTurn" \notin broken

(* And none of it is ended that could have traded *)
TradesAllItCan == "TradesAllItCan" \notin broken

=============================================================================

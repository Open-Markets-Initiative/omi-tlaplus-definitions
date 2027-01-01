---------------------- MODULE IexEquities_Open_Engine ----------------------
(***************************************************************************)
(* Investors Exchange Equities Open Matching Engine                        *)
(*                                                                         *)
(* Generated from the matching engine of exchange                          *)
(* Iex.IexEquities.Equities.Open.Exchange, as its compiled models state    *)
(* it: its internal messages, its book and what it raises.                 *)
(*                                                                         *)
(* The engine matches one instrument by price and then time. It is handed  *)
(* any message at any time, as if every gateway were its own: an order, or *)
(* a cancel or a replace of any order numbered before, whether that is     *)
(* still open or ended long ago. Whatever holds here holds with whatever   *)
(* gateways an exchange has, as long as they number each order anew and    *)
(* leave a replacement the side of its order.                              *)
(*                                                                         *)
(* An order is of a kind: "Rests", where what does not trade rests at its  *)
(* price, "Hidden", where it rests as well but no feed shows it,           *)
(* "Immediate", where it is eliminated, "Market", which trades at any      *)
(* price and never rests, "Refused", which the engine does not run.        *)
(*                                                                         *)
(* TLC checks the claims at the end of the module in every state reached   *)
(* with the few orders, prices and quantities a configuration gives, and   *)
(* says nothing of more of them.                                           *)
(*                                                                         *)
(* Left out: the bytes of every message, the time, who sent an order, and  *)
(* what becomes of an event once it is raised.                             *)
(*                                                                         *)
(* Left out of the exchange's own module, and so of this: an order that    *)
(* states a ShortSale, CrossType, Peg, PegDifference, PegFixing, Expiry,   *)
(* MinQuantity, MinimumMethod, Floor, RandomReserve, PreventionGroup,      *)
(* Prevention, Posting, TradeNow; an order or a trade of any Instruction   *)
(* but Unrouted, any Auction but None; an order whose code is OrderType    *)
(* Pegged, TimeInForce Whole, TimeInForce Extended, TimeInForce Timed,     *)
(* TimeInForce Hours, TimeInForce Opening, TimeInForce Closing, Price      *)
(* OffTick; the engine's Enter.ShortSale, Enter.ShortSalePriceTest,        *)
(* Enter.PostOnlyRemoval, Enter.TradeNowLock, Enter.TradeNowCarried,       *)
(* Enter.ReplenishmentRange, Enter.ReserveUnshownPriority,                 *)
(* Enter.BeyondPriceBand, ExchangeState.ShortSaleRestriction,              *)
(* Uncross.PauseCollar, Trade.PriceBandSource, Trade.LimitState; the       *)
(* messages Heartbeat, Clock, Instrument, PhaseRequest, AdjustSchedule,    *)
(* MakeChange, ExchangeStateAsked, ExchangeStateStart,                     *)
(* ExchangeStateRestriction, ExchangeStateEnd, ImbalanceRequest,           *)
(* ImbalanceIndicated, CrossCompleted, OrderReduced, BreakTrade,           *)
(* TradeBroken, PriceTest, BookRequest, BookOrder, BookEnd; the recoveries *)
(* DeepSnap, TopsSnap, DeepPlusSnap.                                       *)
(*                                                                         *)
(* License: MIT No Attribution                                             *)
(***************************************************************************)
EXTENDS Integers, Sequences, FiniteSets, TLC

CONSTANTS
    Orders,      \* the most orders and replaces handed to the engine
    Prices,      \* the prices a limit order may state
    Quantities,  \* the quantities a message may state
    Kinds        \* the kinds of order sent, of those named above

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

(* An order hidden trades where it rests, and no feed shows it *)
Shown(order) == order.kind # "Hidden"
Display(shown) == IF shown THEN "Y" ELSE "N"

Book == bids \o asks
Resting(id) == {i \in 1..Len(Book) : Book[i].id = id}
Order(id) == Book[CHOOSE i \in Resting(id) : TRUE]

Crosses(order, resting) ==
    \/ order.kind = "Market"
    \/ order.side = Buy /\ resting.price <= order.price
    \/ order.side = Sell /\ resting.price >= order.price

(* At one price, every order shown stands ahead of every order hidden *)
Ahead(order, resting) ==
    \/ IF order.side = Buy THEN resting.price > order.price ELSE resting.price < order.price
    \/ resting.price = order.price /\ (resting.shown \/ ~Shown(order))

Rested(book, order) ==
    LET place == Cardinality({i \in 1..Len(book) : Ahead(order, book[i])})
        entry == [id |-> order.id, price |-> order.price, quantity |-> order.quantity, total |-> order.total, shown |-> Shown(order)]
    IN  SubSeq(book, 1, place) \o <<entry>> \o SubSeq(book, place + 1, Len(book))

OrderReplaced(replaced, order, quantity, arrival) ==
    [is |-> "order_replaced_message", order_id |-> replaced, replacement_id |-> order.id, side |-> order.side,
     price |-> order.price, quantity |-> quantity, arrival |-> arrival, display |-> Display(Shown(order))]

RECURSIVE Cross(_, _, _, _)
Cross(order, book, replaced, raised) ==
    IF order.quantity = 0 \/ book = <<>> \/ ~Crosses(order, book[1])
    THEN [order |-> order, book |-> book, replaced |-> replaced, raised |-> raised]
    ELSE
        LET best == Head(book)
            quantity == Least(order.quantity, best.quantity)
            trade == [is |-> "trade_message", aggressor_order_id |-> order.id, resting_order_id |-> best.id,
                      price |-> best.price, quantity |-> quantity, replaced_order_id |-> IF replaced # NoOrder /\ Order(replaced).shown THEN replaced ELSE NoOrder, resting_display |-> Display(best.shown)]
            left == IF best.quantity = quantity THEN Tail(book) ELSE <<[best EXCEPT !.quantity = @ - quantity]>> \o Tail(book)
            told == IF replaced = NoOrder THEN <<trade>> ELSE <<OrderReplaced(replaced, order, order.quantity, "Y"), trade>>
        IN  Cross([order EXCEPT !.quantity = @ - quantity], left, NoOrder, raised \o told)

Entered(order, replaced) ==
    LET own == SelectSeq(IF order.side = Buy THEN bids ELSE asks, LAMBDA resting : resting.id # replaced)
        accepted == IF replaced = NoOrder THEN <<[is |-> "order_accepted_message", order_id |-> order.id]>> ELSE <<>>
        crossed == Cross(order, IF order.side = Buy THEN asks ELSE bids, replaced, accepted)
        left == crossed.order
        rests == left.quantity > 0 /\ left.kind \in {"Rests", "Hidden"}
        stands == IF crossed.replaced = NoOrder THEN <<>>
                  ELSE <<OrderReplaced(crossed.replaced, left, IF rests THEN left.quantity ELSE 0, "N")>>
        after ==
            IF rests THEN
                IF crossed.replaced # NoOrder THEN <<>>
                ELSE <<[is |-> "order_rested_message", order_id |-> left.id, side |-> left.side, price |-> left.price, quantity |-> left.quantity, display |-> Display(Shown(left))]>>
            ELSE IF left.quantity > 0 THEN <<[is |-> "order_eliminated_message", order_id |-> left.id, quantity |-> left.quantity, display |-> Display(FALSE)]>>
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
          raised |-> <<[is |-> "order_canceled_message", order_id |-> message.order_id, display |-> Display(Order(message.order_id).shown)]>>]

(* An order whose quantity alone is lowered keeps its place, and its number *)
Lowered(order, resting, quantity) ==
    LET lower(book) == [i \in 1..Len(book) |-> IF book[i].id = resting.id THEN [book[i] EXCEPT !.quantity = quantity, !.total = order.quantity] ELSE book[i]]
    IN  [bids |-> lower(bids), asks |-> lower(asks),
         raised |-> <<OrderReplaced(resting.id, [order EXCEPT !.id = resting.id], quantity, "N")>>]

(* A replace states the order's new total, what it has executed included *)
ReplaceOrder(message) ==
    IF message.order.kind = "Refused" THEN Refused(message.order.id, "L")
    ELSE IF Resting(message.replaced_order_id) = {} THEN Refused(message.order.id, "P")
    ELSE
        LET resting == Order(message.replaced_order_id)
            executed == resting.total - resting.quantity
            total == message.order.quantity
        IN  IF total <= executed THEN Refused(message.order.id, "Q")
            ELSE IF message.order.price = resting.price /\ total - executed < resting.quantity THEN Lowered(message.order, resting, total - executed)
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
                 names == raised[1].order_id = id /\ replacement \in {id, message.order.id}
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

(* The orders it meets are filled in turn, each in full before the next, and at their own prices *)
InTurn(message, raised) ==
    LET across == IF message.order.side = Buy THEN asks ELSE bids
    IN  /\ \A i, j \in 1..Len(across) : i < j /\ Met(raised, across[j].id) > 0 => Met(raised, across[i].id) = across[i].quantity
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
Sending(side, price, kind, quantity) ==
    [id |-> numbered + 1, side |-> side, price |-> price, kind |-> kind, quantity |-> quantity, total |-> 0]

Stating(kind) == IF kind \in {"Market", "Refused"} THEN {0} ELSE Prices

NewOrders ==
    UNION { {[is |-> "new_order_message", order |-> Sending(side, price, kind, quantity)] :
               side \in {Buy, Sell}, price \in Stating(kind), quantity \in Quantities} : kind \in Kinds}

(* Any order numbered so far, open or not *)
Cancels == {[is |-> "cancel_order_message", order_id |-> id] : id \in 1..numbered}

(* A replace of one is an order as well, of the side of the order it names and of its kind. What it says of one that ended is all the same *)
SideOf(id) == IF Resting(id) = {} THEN Buy ELSE IF \E i \in 1..Len(bids) : bids[i].id = id THEN Buy ELSE Sell
KindsOf(id) == IF Resting(id) = {} THEN Kinds ELSE {IF Order(id).shown THEN "Rests" ELSE "Hidden"}

Replacing ==
    UNION {UNION { {[is |-> "replace_order_message", replaced_order_id |-> id, order |-> Sending(SideOf(id), price, kind, quantity)] :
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

(* Of the orders at one price, both shown or both hidden, each stands behind those that came before it *)
OldestFirst ==
    \A book \in {bids, asks} : \A i \in 1..(Len(book) - 1) :
        book[i].price = book[i + 1].price /\ book[i].shown = book[i + 1].shown => book[i].id < book[i + 1].id

(* No order hidden stands ahead of one shown at its price *)
ShownFirst ==
    \A book \in {bids, asks} : \A i \in 1..(Len(book) - 1) :
        book[i].price = book[i + 1].price /\ book[i + 1].shown => book[i].shown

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

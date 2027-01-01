------------------- MODULE IexEquities_Production_Engine -------------------
(***************************************************************************)
(* Investors Exchange Equities Production Matching Engine                  *)
(*                                                                         *)
(* Generated from the matching engine of exchange                          *)
(* Iex.IexEquities.Equities.Production.Exchange, as its compiled models    *)
(* state it: its internal messages, its book and what it raises.           *)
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
(* The engine's trading day is in one of its phases, Closed, PreMarket,    *)
(* Continuous, OperationallyHalted, Halted, HaltAccepting, ClosingAuction, *)
(* PostMarket, and may go on to the next at any time. Each phase crosses,  *)
(* queues or refuses an order by its kind, and an auction trades what is   *)
(* queued at one price.                                                    *)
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
(* but Unrouted; an order whose code is OrderType Pegged, TimeInForce      *)
(* Whole, TimeInForce Extended, TimeInForce Timed, TimeInForce Hours,      *)
(* TimeInForce Opening, TimeInForce Closing, Price OffTick; the engine's   *)
(* Enter.ShortSale, Enter.ShortSalePriceTest, Enter.PostOnlyRemoval,       *)
(* Enter.TradeNowLock, Enter.TradeNowCarried, Enter.ReplenishmentRange,    *)
(* Enter.ReserveUnshownPriority, Enter.BeyondPriceBand,                    *)
(* ExchangeState.ShortSaleRestriction, Uncross.PauseCollar,                *)
(* Trade.PriceBandSource, Trade.LimitState; the messages Heartbeat, Clock, *)
(* Instrument, PhaseRequest, AdjustSchedule, MakeChange,                   *)
(* ExchangeStateAsked, ExchangeStateStart, ExchangeStateRestriction,       *)
(* ExchangeStateEnd, ImbalanceRequest, ImbalanceIndicated, CrossCompleted, *)
(* OrderReduced, BreakTrade, TradeBroken, PriceTest, BookRequest,          *)
(* BookOrder, BookEnd; the recoveries DeepSnap, TopsSnap, DeepPlusSnap,    *)
(* DeepGapFill, TopsGapFill, DeepPlusGapFill; trading in ZEXIT, ZJZZT,     *)
(* ZXIET; the phases of the day OpeningLockIn, OpeningLockOut,             *)
(* PreOpenHalted, ClosingHalted, ClosingHaltAccepting, PostMarketHalted,   *)
(* Paused, ClosingLockOut; clients that share a gateway, whose messages    *)
(* wait in one line where the module's each wait in their own; the second  *)
(* line each feed is sent on.                                              *)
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
    phase,     \* the phase of the engine's trading day
    queued,    \* the orders held for an auction, oldest first
    numbered,  \* how many orders and replaces were handed to the engine, each numbered as it came
    broken     \* the claims a message has broken

vars == <<bids, asks, phase, queued, numbered, broken>>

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

Book == bids \o asks \o queued
Resting(id) == {i \in 1..Len(Book) : Book[i].id = id}
Order(id) == Book[CHOOSE i \in Resting(id) : TRUE]

(* When an order hidden came, among those hidden that rest or wait: its turn to trade once an auction that left it out is done *)
Entry(order) ==
    IF "entered" \in DOMAIN order THEN order.entered
    ELSE IF Shown(order) THEN 0
    ELSE 1 + CHOOSE last \in {0} \cup {Book[i].entered : i \in 1..Len(Book)} : \A i \in 1..Len(Book) : Book[i].entered <= last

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
        entry == [id |-> order.id, price |-> order.price, quantity |-> order.quantity, total |-> order.total, shown |-> Shown(order), entered |-> Entry(order), side |-> order.side, kind |-> order.kind]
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
                      price |-> best.price, quantity |-> quantity, replaced_order_id |-> IF replaced # NoOrder /\ Order(replaced).shown THEN replaced ELSE NoOrder, resting_display |-> Display(best.shown), auction |-> "N", aggressor_display |-> "N"]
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
         raised |-> crossed.raised \o stands \o after, queued |-> SelectSeq(queued, LAMBDA held : held.id # replaced)]

Raised(event) == [bids |-> bids, asks |-> asks, raised |-> <<event>>, queued |-> queued]
Refused(id, reason) == Raised([is |-> "order_refused_message", order_id |-> id, refusal_reason |-> reason])


(* What each phase makes of an order of each kind: crossed, queued for an auction, or refused for a reason *)

Takes ==
    [Closed |-> [Rests |-> "P", Hidden |-> "P", Immediate |-> "P", Market |-> "P"],
     PreMarket |-> [Rests |-> "Queue", Hidden |-> "Queue", Immediate |-> "Cross", Market |-> "Queue"],
     Continuous |-> [Rests |-> "Cross", Hidden |-> "Cross", Immediate |-> "Cross", Market |-> "Cross"],
     OperationallyHalted |-> [Rests |-> "H", Hidden |-> "H", Immediate |-> "H", Market |-> "H"],
     Halted |-> [Rests |-> "H", Hidden |-> "H", Immediate |-> "H", Market |-> "H"],
     HaltAccepting |-> [Rests |-> "Queue", Hidden |-> "Queue", Immediate |-> "Queue", Market |-> "Queue"],
     ClosingAuction |-> [Rests |-> "Cross", Hidden |-> "Cross", Immediate |-> "Cross", Market |-> "Cross"],
     PostMarket |-> [Rests |-> "L", Hidden |-> "L", Immediate |-> "Cross", Market |-> "T"]]

(* And of a replace of one *)

Replaces ==
    [Closed |-> [Rests |-> "P", Hidden |-> "P", Immediate |-> "P", Market |-> "P"],
     PreMarket |-> [Rests |-> "Queue", Hidden |-> "Queue", Immediate |-> "Queue", Market |-> "Queue"],
     Continuous |-> [Rests |-> "Cross", Hidden |-> "Cross", Immediate |-> "Cross", Market |-> "Cross"],
     OperationallyHalted |-> [Rests |-> "H", Hidden |-> "H", Immediate |-> "H", Market |-> "H"],
     Halted |-> [Rests |-> "H", Hidden |-> "H", Immediate |-> "H", Market |-> "H"],
     HaltAccepting |-> [Rests |-> "Queue", Hidden |-> "Queue", Immediate |-> "Queue", Market |-> "Queue"],
     ClosingAuction |-> [Rests |-> "Cross", Hidden |-> "Cross", Immediate |-> "Cross", Market |-> "Cross"],
     PostMarket |-> [Rests |-> "L", Hidden |-> "L", Immediate |-> "Cross", Market |-> "L"]]

Canceling == {"PreMarket", "Continuous", "OperationallyHalted", "Halted", "HaltAccepting", "ClosingAuction", "PostMarket"}
Holding == {"PreMarket", "HaltAccepting"}

(* Each move of the day: the auction it ends with, whether that leaves out what rested unseen, and the kinds of order eliminated after it *)

Moves ==
    {
        [from |-> "Closed", to |-> "PreMarket", auction |-> "", shown |-> FALSE, ends |-> {}],
        [from |-> "PreMarket", to |-> "Continuous", auction |-> "O", shown |-> FALSE, ends |-> {"Market"}],
        [from |-> "Continuous", to |-> "OperationallyHalted", auction |-> "", shown |-> FALSE, ends |-> {}],
        [from |-> "Continuous", to |-> "Halted", auction |-> "", shown |-> FALSE, ends |-> {}],
        [from |-> "Continuous", to |-> "ClosingAuction", auction |-> "", shown |-> FALSE, ends |-> {}],
        [from |-> "OperationallyHalted", to |-> "Continuous", auction |-> "", shown |-> FALSE, ends |-> {}],
        [from |-> "Halted", to |-> "HaltAccepting", auction |-> "", shown |-> FALSE, ends |-> {}],
        [from |-> "Halted", to |-> "Continuous", auction |-> "I", shown |-> TRUE, ends |-> {"Market"}],
        [from |-> "HaltAccepting", to |-> "Continuous", auction |-> "I", shown |-> TRUE, ends |-> {"Immediate", "Market"}],
        [from |-> "ClosingAuction", to |-> "PostMarket", auction |-> "C", shown |-> FALSE, ends |-> {"Rests", "Hidden", "Market"}],
        [from |-> "PostMarket", to |-> "Closed", auction |-> "", shown |-> FALSE, ends |-> {}]
    }

(* A market order is held ahead of every price *)
Priced(order) ==
    IF order.kind # "Market" THEN order
    ELSE [order EXCEPT !.price = IF order.side = Buy THEN 1 + CHOOSE price \in Prices : \A other \in Prices : price >= other ELSE 0]

(* An order queued is told as one that rests, and nothing trades with it until the auction *)
Queued(order, replaced) ==
    LET held == Priced(order)
        others(book) == SelectSeq(book, LAMBDA resting : resting.id # replaced)
        entry == [id |-> held.id, price |-> held.price, quantity |-> held.quantity, total |-> held.total, shown |-> Shown(held), entered |-> Entry(held), side |-> held.side, kind |-> held.kind]
        rested == [is |-> "order_rested_message", order_id |-> held.id, side |-> held.side, price |-> held.price, quantity |-> held.quantity, display |-> Display(Shown(held))]
    IN  [bids |-> others(bids), asks |-> others(asks), queued |-> Append(others(queued), entry),
         raised |-> IF replaced = NoOrder THEN <<[is |-> "order_accepted_message", order_id |-> held.id], rested>>
                    ELSE <<OrderReplaced(replaced, held, held.quantity, "N")>>]

Given(order, replaced, made) ==
    CASE made = "Cross" -> Entered(order, replaced)
      [] made = "Queue" -> Queued(order, replaced)
      [] OTHER -> Refused(order.id, made)

(* What an auction holds joins the book, each order behind those at its price that came before it *)
RECURSIVE Joined(_, _)
Joined(book, orders) == IF orders = <<>> THEN book ELSE Joined(Rested(book, Head(orders)), Tail(orders))

RECURSIVE Total(_)
Total(orders) == IF orders = <<>> THEN 0 ELSE Head(orders).quantity + Total(Tail(orders))

(* The prices an auction may cross at: those that trade the most, and of them those that leave no better order
   unfilled where any does. Which of these the exchange takes rests on a price outside the module, so each is taken *)
Fair(buys, sells) ==
    LET stated == {buys[i].price : i \in {n \in 1..Len(buys) : buys[n].kind # "Market"} } \cup {sells[i].price : i \in {n \in 1..Len(sells) : sells[n].kind # "Market"} }
        bought(price) == Total(SelectSeq(buys, LAMBDA order : order.price >= price))
        sold(price) == Total(SelectSeq(sells, LAMBDA order : order.price <= price))
        traded(price) == Least(bought(price), sold(price))
        at(orders, price) == Total(SelectSeq(orders, LAMBDA order : order.price = price))
        fits(price) == bought(price) - traded(price) <= at(buys, price) /\ sold(price) - traded(price) <= at(sells, price)
        most == {price \in stated : traded(price) > 0 /\ \A other \in stated : traded(other) <= traded(price)}
    IN  IF \E price \in most : fits(price) THEN {price \in most : fits(price)} ELSE most

(* Every trade of an auction is at its one price, best buy against best sell *)
RECURSIVE Uncrossed(_, _, _, _, _)
Uncrossed(buys, sells, price, auction, raised) ==
    IF buys = <<>> \/ sells = <<>> THEN [bids |-> buys, asks |-> sells, raised |-> raised]
    ELSE IF buys[1].price < price \/ sells[1].price > price THEN [bids |-> buys, asks |-> sells, raised |-> raised]
    ELSE
        LET buy == Head(buys)
            sell == Head(sells)
            quantity == Least(buy.quantity, sell.quantity)
            left(book) == IF book[1].quantity = quantity THEN Tail(book) ELSE <<[book[1] EXCEPT !.quantity = @ - quantity]>> \o Tail(book)
            trade == [is |-> "trade_message", aggressor_order_id |-> buy.id, resting_order_id |-> sell.id,
                      price |-> price, quantity |-> quantity, replaced_order_id |-> NoOrder, resting_display |-> Display(sell.shown),
                      auction |-> auction, aggressor_display |-> Display(buy.shown)]
        IN  Uncrossed(left(buys), left(sells), price, auction, Append(raised, trade))

(* What an auction left out rejoins the book at the place it had, ahead of what came since *)
RECURSIVE Rejoined(_, _)
Rejoined(book, orders) ==
    IF orders = <<>> THEN book
    ELSE
        LET order == Head(orders)
            after == Rejoined(book, Tail(orders))
            better(resting) == IF order.side = Buy THEN resting.price > order.price ELSE resting.price < order.price
            place == Cardinality({i \in 1..Len(after) : better(after[i]) \/ (after[i].price = order.price /\ after[i].shown)})
        IN  SubSeq(after, 1, place) \o <<order>> \o SubSeq(after, place + 1, Len(after))

(* An auction that left orders out is done, and what it ends is gone: each order hidden trades with what it crosses, as one arriving does, the earliest first *)
RECURSIVE Entering(_, _, _, _)
Entering(orders, buys, sells, raised) ==
    IF orders = {} THEN [bids |-> buys, asks |-> sells, raised |-> raised]
    ELSE
        LET order == CHOOSE first \in orders : \A other \in orders : first.entered <= other.entered
            crossed == Cross(order, IF order.side = Buy THEN sells ELSE buys, NoOrder, raised)
            stands(book) == IF crossed.order.quantity = 0 THEN book ELSE Rested(book, crossed.order)
        IN  IF order.side = Buy THEN Entering(orders \ {order}, stands(buys), crossed.book, crossed.raised)
            ELSE Entering(orders \ {order}, crossed.book, stands(sells), crossed.raised)

(* The day goes on: its auction, where the move has one, and then the orders that end with it *)
Opening(move) ==
    LET stays(book) == SelectSeq(book, LAMBDA order : ~move.shown \/ order.shown)
        of(side) == SelectSeq(queued, LAMBDA order : order.side = side)
    IN  [buys |-> Joined(stays(bids), of(Buy)), sells |-> Joined(stays(asks), of(Sell))]

At(move) == IF move.auction = "" THEN {} ELSE Fair(Opening(move).buys, Opening(move).sells)

Turned(move, price) ==
    LET aside(book) == SelectSeq(book, LAMBDA order : move.shown /\ ~order.shown)
        joined == Opening(move)
        crossed == IF price = 0 THEN [bids |-> joined.buys, asks |-> joined.sells, raised |-> <<>>]
                   ELSE Uncrossed(joined.buys, joined.sells, price, move.auction, <<>>)
        book == IF move.auction = "" THEN [bids |-> bids, asks |-> asks, queued |-> queued]
                ELSE [bids |-> Rejoined(crossed.bids, aside(bids)), asks |-> Rejoined(crossed.asks, aside(asks)), queued |-> <<>>]
        stay(orders) == SelectSeq(orders, LAMBDA order : order.kind \notin move.ends)
        gone == SelectSeq(book.bids \o book.asks \o book.queued, LAMBDA order : order.kind \in move.ends)
        displayed(orders) == SelectSeq(orders, LAMBDA order : order.shown)
        hidden == {order \in {(stay(book.bids) \o stay(book.asks))[i] : i \in 1..Len(stay(book.bids) \o stay(book.asks))} : ~order.shown}
        left == IF move.shown THEN Entering(hidden, displayed(stay(book.bids)), displayed(stay(book.asks)), <<>>)
                ELSE [bids |-> stay(book.bids), asks |-> stay(book.asks), raised |-> <<>>]
    IN  [bids |-> left.bids, asks |-> left.asks, queued |-> stay(book.queued),
         raised |-> (IF move.auction = "" THEN <<>> ELSE crossed.raised)
                    \o [i \in 1..Len(gone) |-> [is |-> "order_eliminated_message", order_id |-> gone[i].id, quantity |-> gone[i].quantity, display |-> Display(gone[i].shown)]]
                    \o left.raised]

NewOrder(message) ==
    IF message.order.kind = "Refused" THEN Refused(message.order.id, "L")
    ELSE Given([message.order EXCEPT !.total = message.order.quantity], NoOrder, Takes[phase][message.order.kind])

CancelOrder(message) ==
    IF phase \notin Canceling \/ Resting(message.order_id) = {} THEN Raised([is |-> "cancel_refused_message", order_id |-> message.order_id])
    ELSE [bids |-> SelectSeq(bids, LAMBDA resting : resting.id # message.order_id),
          asks |-> SelectSeq(asks, LAMBDA resting : resting.id # message.order_id),
          raised |-> <<[is |-> "order_canceled_message", order_id |-> message.order_id, display |-> Display(Order(message.order_id).shown)]>>, queued |-> SelectSeq(queued, LAMBDA held : held.id # message.order_id)]

(* An order whose quantity alone is lowered keeps its place, and its number *)
Lowered(order, resting, quantity) ==
    LET lower(book) == [i \in 1..Len(book) |-> IF book[i].id = resting.id THEN [book[i] EXCEPT !.quantity = quantity, !.total = order.quantity] ELSE book[i]]
    IN  [bids |-> lower(bids), asks |-> lower(asks),
         raised |-> <<OrderReplaced(resting.id, [order EXCEPT !.id = resting.id], quantity, "N")>>, queued |-> queued]

(* A replace states the order's new total, what it has executed included *)
ReplaceOrder(message) ==
    IF message.order.kind = "Refused" THEN Refused(message.order.id, "L")
    ELSE IF Replaces[phase][message.order.kind] \notin {"Cross", "Queue"} THEN Refused(message.order.id, Replaces[phase][message.order.kind])
    ELSE IF Resting(message.replaced_order_id) = {} THEN Refused(message.order.id, "P")
    ELSE
        LET resting == Order(message.replaced_order_id)
            executed == resting.total - resting.quantity
            total == message.order.quantity
        IN  IF total <= executed THEN Refused(message.order.id, "Q")
            ELSE IF message.order.price = resting.price /\ total - executed < resting.quantity /\ \A i \in 1..Len(queued) : queued[i].id # resting.id THEN Lowered(message.order, resting, total - executed)
            ELSE Given([message.order EXCEPT !.quantity = total - executed, !.total = total], message.replaced_order_id, Replaces[phase][message.order.kind])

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
                IN  [side |-> sided(order), price |-> IF order.kind = "Market" THEN 0 ELSE order.price, left |-> order.quantity, executed |-> order.total - order.quantity]]
        buying(order) == Buy
        selling(order) == Sell
        stated(order) == order.side
    IN  entered(matched.bids, buying) @@ entered(matched.asks, selling) @@ entered(matched.queued, stated)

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
        ELSE Doubt(state, "Answered", (id \notin DOMAIN state.open \/ phase \notin Canceling) /\ raised = <<[is |-> "cancel_refused_message", order_id |-> id]>>)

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

Now == [bids |-> bids, asks |-> asks, queued |-> queued]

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

(* And those the day going on does *)
Broken_Turning(turned) == Compared(Learnt([open |-> Known(Now), broken |-> {}], turned.raised), turned)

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
SideOf(id) == IF Resting(id) = {} THEN Buy ELSE Order(id).side
KindsOf(id) == (IF Resting(id) = {} THEN Kinds ELSE {Order(id).kind}) \ {"Market"}

Replacing ==
    UNION {UNION { {[is |-> "replace_order_message", replaced_order_id |-> id, order |-> Sending(SideOf(id), price, kind, quantity)] :
                      price \in Prices, quantity \in Quantities} : kind \in KindsOf(id)} : id \in 1..numbered}

Messages == Cancels \cup IF numbered < Orders THEN NewOrders \cup Replacing ELSE {}

(* The engine, a message at a time *)

Init ==
    /\ bids = <<>>
    /\ asks = <<>>
    /\ phase = "Closed"
    /\ queued = <<>>
    /\ numbered = 0
    /\ broken = {}

Match ==
    \E message \in Messages :
        LET matched == Matched(message)
        IN  /\ bids' = matched.bids
            /\ asks' = matched.asks
            /\ queued' = matched.queued
            /\ UNCHANGED phase
            /\ numbered' = IF message.is = "cancel_order_message" THEN numbered ELSE numbered + 1
            /\ broken' = broken \cup Broken(message, matched)

(* Each way the trading day may go on from here: the move, and the price of its auction, or 0 where it has none *)
Turns ==
    UNION { {[move |-> move, price |-> price] : price \in IF At(move) = {} THEN {0} ELSE At(move)} :
               move \in {next \in Moves : next.from = phase } }

Turn ==
    \E turn \in Turns :
        LET turned == Turned(turn.move, turn.price)
        IN  /\ phase' = turn.move.to
            /\ bids' = turned.bids
            /\ asks' = turned.asks
            /\ queued' = turned.queued
            /\ broken' = broken \cup Broken_Turning(turned)
            /\ UNCHANGED numbered

Next == Match \/ Turn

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

(* Outside an auction, no order rests that is never to *)
OnlyThoseThatRest == \A i \in 1..Len(bids \o asks) : (bids \o asks)[i].kind \in {"Rests", "Hidden"}

(* No order is held but in a phase that queues it for an auction, or one before that auction *)
QueuedForAnAuction == queued # <<>> => phase \in Holding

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

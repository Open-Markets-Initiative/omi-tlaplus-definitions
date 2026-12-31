------------------ MODULE IexEquities_Production_Exchange ------------------
(***************************************************************************)
(* Investors Exchange Equities Production                                  *)
(*                                                                         *)
(* Generated from exchange Iex.IexEquities.Equities.Production.Exchange,   *)
(* as its compiled models state it: its internal messages, its engine, its *)
(* order entry, its Deep feed and book                                     *)
(* Iex.IexEquities.Equities.Deep.MarketByPrice, which a subscriber to it   *)
(* builds, its Tops feed and book Iex.IexEquities.Equities.Tops, which a   *)
(* subscriber to it builds, its DeepPlus feed and book                     *)
(* Iex.IexEquities.Equities, which a subscriber to it builds.              *)
(*                                                                         *)
(* Each client has a gateway of its own. A sequencer hands every gateway's *)
(* messages to one matching engine, which matches one instrument by price  *)
(* and then time, and tells each gateway and each feed what it did. A      *)
(* client may ask for anything at any time, and any message may wait on    *)
(* its way for any other.                                                  *)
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
(* with the few clients, requests, prices and quantities a configuration   *)
(* gives, and says nothing of more of them.                                *)
(*                                                                         *)
(* Left out: the bytes of every message, a client's login and its session, *)
(* a link or a part that fails, the time, and each message of a feed that  *)
(* changes nothing of the book a subscriber builds.                        *)
(*                                                                         *)
(* Left out as well, and so not checked: an order that states a ShortSale, *)
(* CrossType, Peg, PegDifference, PegFixing, Expiry, MinQuantity,          *)
(* MinimumMethod, Floor, RandomReserve, PreventionGroup, Prevention,       *)
(* Posting, TradeNow; an order or a trade of any Instruction but Unrouted; *)
(* an order whose code is OrderType Pegged, TimeInForce Whole, TimeInForce *)
(* Extended, TimeInForce Timed, TimeInForce Hours, TimeInForce Opening,    *)
(* TimeInForce Closing, Price OffTick; the engine's Enter.ShortSale,       *)
(* Enter.ShortSalePriceTest, Enter.PostOnlyRemoval, Enter.TradeNowLock,    *)
(* Enter.TradeNowCarried, Enter.ReplenishmentRange,                        *)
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
    phase,     \* the phase of the engine's trading day
    queued,    \* the orders held for an auction, oldest first
    seen,      \* the book a subscriber to each feed has built
    ledger,    \* what each client asked, and what it was told of it
    broken     \* the claims a report has broken

vars == <<gateways, inbound, events, bids, asks, phase, queued, seen, ledger, broken>>

Buy == "B"
Sell == "S"
NoOrder == <<>>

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

OrderModify(book, id, price, quantity) ==
    IF id \notin DOMAIN book THEN book ELSE [book EXCEPT ![id].price = price, ![id].quantity = quantity]

(* The quantity a book of orders has on a side at a price, and a side's best price, 0 for none *)
RECURSIVE Quantity(_, _)
Quantity(book, ids) ==
    IF ids = {} THEN 0 ELSE LET id == CHOOSE i \in ids : TRUE IN book[id].quantity + Quantity(book, ids \ {id})

Level(book, side, price) == Quantity(book, {id \in DOMAIN book : book[id].side = side /\ book[id].price = price})

Best(book, side) ==
    LET prices == {book[id].price : id \in {i \in DOMAIN book : book[i].side = side}}
    IN  IF prices = {} THEN 0
        ELSE CHOOSE price \in prices : \A other \in prices : IF side = Buy THEN price >= other ELSE price <= other

(* A book of levels holds the quantity at each side and price *)
PriceLevelUpdate(book, side, price, quantity) ==
    IF quantity = 0 THEN Drop(book, <<side, price>>) ELSE Put(book, <<side, price>>, quantity)

QuoteClear(book) == Empty
LevelSet(book, side, price, quantity) == IF quantity = 0 THEN book ELSE Put(book, <<side, price>>, quantity)

(* The book the feeds keep of the engine's events, Iex.IexEquities.Equities.Ipc.MarketByPrice, whose levels and quote they publish *)

Kept(book, event) ==
    CASE event.is = "order_rested_message" /\ event.display = "Y" -> OrderAdd(book, event.order_id, (CASE event.side = "B" -> Buy [] event.side = "S" -> Sell), event.price, event.quantity)
      [] event.is = "trade_message" -> OrderExecute(OrderExecute(book, event.resting_order_id, event.quantity), event.aggressor_order_id, event.quantity)
      [] event.is = "order_canceled_message" -> OrderDelete(book, event.order_id)
      [] event.is = "order_replaced_message" /\ event.arrival = "N" /\ event.display = "Y" -> OrderReplace(book, event.order_id, event.replacement_id, event.price, event.quantity)
      [] event.is = "order_replaced_message" /\ event.arrival = "Y" -> OrderDelete(book, event.order_id)
      [] event.is = "order_replaced_message" /\ event.arrival = "N" /\ event.display = "N" -> OrderDelete(book, event.order_id)
      [] event.is = "order_eliminated_message" -> OrderDelete(book, event.order_id)
      [] OTHER -> book

(* The order an event is about, as the book held it before, else as it holds it after *)
Subject(before, after, id) == IF id \in DOMAIN before THEN before[id] ELSE after[id]

(* The Deep feed: each transform, the message it makes of an event *)

deep_level_rested_buy(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_rested_message" /\ id \in DOMAIN before \cup DOMAIN after /\ order.side = Buy
        THEN <<[is |-> "price_level_buy_update_message", price |-> order.price, size |-> Level(after, order.side, order.price)]>>
        ELSE <<>>

deep_level_rested_sell(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_rested_message" /\ id \in DOMAIN before \cup DOMAIN after /\ order.side = Sell
        THEN <<[is |-> "price_level_sell_update_message", price |-> order.price, size |-> Level(after, order.side, order.price)]>>
        ELSE <<>>

deep_level_traded_resting_buy(event, before, after) ==
    LET id == event.resting_order_id
        order == Subject(before, after, id)
    IN  IF event.is = "trade_message" /\ id \in DOMAIN before \cup DOMAIN after /\ order.side = Buy
        THEN <<[is |-> "price_level_buy_update_message", price |-> order.price, size |-> Level(after, order.side, order.price)]>>
        ELSE <<>>

deep_level_traded_resting_sell(event, before, after) ==
    LET id == event.resting_order_id
        order == Subject(before, after, id)
    IN  IF event.is = "trade_message" /\ id \in DOMAIN before \cup DOMAIN after /\ order.side = Sell
        THEN <<[is |-> "price_level_sell_update_message", price |-> order.price, size |-> Level(after, order.side, order.price)]>>
        ELSE <<>>

deep_level_traded_arriving_buy(event, before, after) ==
    LET id == event.aggressor_order_id
        order == Subject(before, after, id)
    IN  IF event.is = "trade_message" /\ id \in DOMAIN before \cup DOMAIN after /\ order.side = Buy
        THEN <<[is |-> "price_level_buy_update_message", price |-> order.price, size |-> Level(after, order.side, order.price)]>>
        ELSE <<>>

deep_level_traded_arriving_sell(event, before, after) ==
    LET id == event.aggressor_order_id
        order == Subject(before, after, id)
    IN  IF event.is = "trade_message" /\ id \in DOMAIN before \cup DOMAIN after /\ order.side = Sell
        THEN <<[is |-> "price_level_sell_update_message", price |-> order.price, size |-> Level(after, order.side, order.price)]>>
        ELSE <<>>

deep_level_canceled_buy(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_canceled_message" /\ id \in DOMAIN before \cup DOMAIN after /\ order.side = Buy
        THEN <<[is |-> "price_level_buy_update_message", price |-> order.price, size |-> Level(after, order.side, order.price)]>>
        ELSE <<>>

deep_level_canceled_sell(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_canceled_message" /\ id \in DOMAIN before \cup DOMAIN after /\ order.side = Sell
        THEN <<[is |-> "price_level_sell_update_message", price |-> order.price, size |-> Level(after, order.side, order.price)]>>
        ELSE <<>>

deep_level_eliminated_buy(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_eliminated_message" /\ id \in DOMAIN before \cup DOMAIN after /\ order.side = Buy
        THEN <<[is |-> "price_level_buy_update_message", price |-> order.price, size |-> Level(after, order.side, order.price)]>>
        ELSE <<>>

deep_level_eliminated_sell(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_eliminated_message" /\ id \in DOMAIN before \cup DOMAIN after /\ order.side = Sell
        THEN <<[is |-> "price_level_sell_update_message", price |-> order.price, size |-> Level(after, order.side, order.price)]>>
        ELSE <<>>

deep_level_replaced_left_buy(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_replaced_message" /\ id \in DOMAIN before \cup DOMAIN after /\ event.display = "Y" /\ event.arrival # "Y" /\ event.quantity # 0 /\ order.side = Buy /\ order.price # event.price
        THEN <<[is |-> "price_level_buy_update_message", price |-> order.price, size |-> Level(after, order.side, order.price)]>>
        ELSE <<>>

deep_level_replaced_left_sell(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_replaced_message" /\ id \in DOMAIN before \cup DOMAIN after /\ event.display = "Y" /\ event.arrival # "Y" /\ event.quantity # 0 /\ order.side = Sell /\ order.price # event.price
        THEN <<[is |-> "price_level_sell_update_message", price |-> order.price, size |-> Level(after, order.side, order.price)]>>
        ELSE <<>>

deep_level_replaced_rested_buy(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_replaced_message" /\ id \in DOMAIN before \cup DOMAIN after /\ event.display = "Y" /\ event.arrival # "Y" /\ event.quantity # 0 /\ order.side = Buy
        THEN <<[is |-> "price_level_buy_update_message", price |-> event.price, size |-> Level(after, order.side, event.price)]>>
        ELSE <<>>

deep_level_replaced_rested_sell(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_replaced_message" /\ id \in DOMAIN before \cup DOMAIN after /\ event.display = "Y" /\ event.arrival # "Y" /\ event.quantity # 0 /\ order.side = Sell
        THEN <<[is |-> "price_level_sell_update_message", price |-> event.price, size |-> Level(after, order.side, event.price)]>>
        ELSE <<>>

deep_level_replaced_emptied_buy(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_replaced_message" /\ id \in DOMAIN before \cup DOMAIN after /\ event.quantity = 0 /\ event.arrival # "Y" /\ event.display # "N" /\ order.side = Buy
        THEN <<[is |-> "price_level_buy_update_message", price |-> order.price, size |-> Level(after, order.side, order.price)]>>
        ELSE <<>>

deep_level_replaced_emptied_sell(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_replaced_message" /\ id \in DOMAIN before \cup DOMAIN after /\ event.quantity = 0 /\ event.arrival # "Y" /\ event.display # "N" /\ order.side = Sell
        THEN <<[is |-> "price_level_sell_update_message", price |-> order.price, size |-> Level(after, order.side, order.price)]>>
        ELSE <<>>

deep_level_replaced_hidden_buy(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_replaced_message" /\ id \in DOMAIN before \cup DOMAIN after /\ event.display = "N" /\ event.arrival # "Y" /\ order.side = Buy
        THEN <<[is |-> "price_level_buy_update_message", price |-> order.price, size |-> Level(after, order.side, order.price)]>>
        ELSE <<>>

deep_level_replaced_hidden_sell(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_replaced_message" /\ id \in DOMAIN before \cup DOMAIN after /\ event.display = "N" /\ event.arrival # "Y" /\ order.side = Sell
        THEN <<[is |-> "price_level_sell_update_message", price |-> order.price, size |-> Level(after, order.side, order.price)]>>
        ELSE <<>>

deep_level_replaced_traded_buy(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_replaced_message" /\ id \in DOMAIN before \cup DOMAIN after /\ event.arrival = "Y" /\ order.side = Buy
        THEN <<[is |-> "price_level_buy_update_message", price |-> order.price, size |-> Level(after, order.side, order.price)]>>
        ELSE <<>>

deep_level_replaced_traded_sell(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_replaced_message" /\ id \in DOMAIN before \cup DOMAIN after /\ event.arrival = "Y" /\ order.side = Sell
        THEN <<[is |-> "price_level_sell_update_message", price |-> order.price, size |-> Level(after, order.side, order.price)]>>
        ELSE <<>>

Deep_Published(event, before, after) ==
    deep_level_rested_buy(event, before, after)
        \o deep_level_rested_sell(event, before, after)
        \o deep_level_traded_resting_buy(event, before, after)
        \o deep_level_traded_resting_sell(event, before, after)
        \o deep_level_traded_arriving_buy(event, before, after)
        \o deep_level_traded_arriving_sell(event, before, after)
        \o deep_level_canceled_buy(event, before, after)
        \o deep_level_canceled_sell(event, before, after)
        \o deep_level_eliminated_buy(event, before, after)
        \o deep_level_eliminated_sell(event, before, after)
        \o deep_level_replaced_left_buy(event, before, after)
        \o deep_level_replaced_left_sell(event, before, after)
        \o deep_level_replaced_rested_buy(event, before, after)
        \o deep_level_replaced_rested_sell(event, before, after)
        \o deep_level_replaced_emptied_buy(event, before, after)
        \o deep_level_replaced_emptied_sell(event, before, after)
        \o deep_level_replaced_hidden_buy(event, before, after)
        \o deep_level_replaced_hidden_sell(event, before, after)
        \o deep_level_replaced_traded_buy(event, before, after)
        \o deep_level_replaced_traded_sell(event, before, after)

(* What a subscriber's book, Iex.IexEquities.Equities.Deep.MarketByPrice, makes of each message *)

Deep_Applied(book, message) ==
    CASE message.is = "price_level_buy_update_message" -> PriceLevelUpdate(book, Buy, message.price, message.size)
      [] message.is = "price_level_sell_update_message" -> PriceLevelUpdate(book, Sell, message.price, message.size)

RECURSIVE Deep_Subscribed(_, _)
Deep_Subscribed(book, messages) ==
    IF messages = <<>> THEN book ELSE Deep_Subscribed(Deep_Applied(book, Head(messages)), Tail(messages))

(* The Tops feed: each transform, the message it makes of an event *)

tops_quote_rested(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_rested_message" /\ id \in DOMAIN before \cup DOMAIN after
        THEN <<[is |-> "quote_update_message", bid_price |-> Best(after, Buy), bid_size |-> Level(after, Buy, Best(after, Buy)), ask_price |-> Best(after, Sell), ask_size |-> Level(after, Sell, Best(after, Sell))]>>
        ELSE <<>>

tops_quote_traded(event, before, after) ==
    IF event.is = "trade_message"
    THEN <<[is |-> "quote_update_message", bid_price |-> Best(after, Buy), bid_size |-> Level(after, Buy, Best(after, Buy)), ask_price |-> Best(after, Sell), ask_size |-> Level(after, Sell, Best(after, Sell))]>>
    ELSE <<>>

tops_quote_canceled(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_canceled_message" /\ id \in DOMAIN before \cup DOMAIN after
        THEN <<[is |-> "quote_update_message", bid_price |-> Best(after, Buy), bid_size |-> Level(after, Buy, Best(after, Buy)), ask_price |-> Best(after, Sell), ask_size |-> Level(after, Sell, Best(after, Sell))]>>
        ELSE <<>>

tops_quote_eliminated(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_eliminated_message" /\ id \in DOMAIN before \cup DOMAIN after
        THEN <<[is |-> "quote_update_message", bid_price |-> Best(after, Buy), bid_size |-> Level(after, Buy, Best(after, Buy)), ask_price |-> Best(after, Sell), ask_size |-> Level(after, Sell, Best(after, Sell))]>>
        ELSE <<>>

tops_quote_replaced(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_replaced_message" /\ id \in DOMAIN before \cup DOMAIN after /\ event.display = "Y" /\ event.arrival # "Y"
        THEN <<[is |-> "quote_update_message", bid_price |-> Best(after, Buy), bid_size |-> Level(after, Buy, Best(after, Buy)), ask_price |-> Best(after, Sell), ask_size |-> Level(after, Sell, Best(after, Sell))]>>
        ELSE <<>>

tops_quote_replaced_hidden(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_replaced_message" /\ id \in DOMAIN before \cup DOMAIN after /\ event.display = "N" /\ event.arrival # "Y"
        THEN <<[is |-> "quote_update_message", bid_price |-> Best(after, Buy), bid_size |-> Level(after, Buy, Best(after, Buy)), ask_price |-> Best(after, Sell), ask_size |-> Level(after, Sell, Best(after, Sell))]>>
        ELSE <<>>

tops_quote_replaced_traded(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_replaced_message" /\ id \in DOMAIN before \cup DOMAIN after /\ event.arrival = "Y"
        THEN <<[is |-> "quote_update_message", bid_price |-> Best(after, Buy), bid_size |-> Level(after, Buy, Best(after, Buy)), ask_price |-> Best(after, Sell), ask_size |-> Level(after, Sell, Best(after, Sell))]>>
        ELSE <<>>

Tops_Published(event, before, after) ==
    tops_quote_rested(event, before, after)
        \o tops_quote_traded(event, before, after)
        \o tops_quote_canceled(event, before, after)
        \o tops_quote_eliminated(event, before, after)
        \o tops_quote_replaced(event, before, after)
        \o tops_quote_replaced_hidden(event, before, after)
        \o tops_quote_replaced_traded(event, before, after)

(* What a subscriber's book, Iex.IexEquities.Equities.Tops, makes of each message *)

Tops_Applied(book, message) ==
    CASE message.is = "quote_update_message" -> LevelSet(LevelSet(QuoteClear(book), Buy, message.bid_price, message.bid_size), Sell, message.ask_price, message.ask_size)

RECURSIVE Tops_Subscribed(_, _)
Tops_Subscribed(book, messages) ==
    IF messages = <<>> THEN book ELSE Tops_Subscribed(Tops_Applied(book, Head(messages)), Tail(messages))

(* The DeepPlus feed: each transform, the message it makes of an event *)

deepplus_add_order(event, before, after) ==
    IF event.is = "order_rested_message" /\ event.display = "Y"
    THEN <<[is |-> "add_order_message", order_id |-> event.order_id, side |-> (CASE event.side = "B" -> "8" [] event.side = "S" -> "5"), price |-> event.price, size |-> event.quantity]>>
    ELSE <<>>

deepplus_order_executed(event, before, after) ==
    IF event.is = "trade_message" /\ event.auction = "N" /\ event.resting_display # "N"
    THEN <<[is |-> "order_executed_message", order_id_reference |-> event.resting_order_id, size |-> event.quantity]>>
    ELSE <<>>

deepplus_cross_executed(event, before, after) ==
    IF event.is = "trade_message" /\ event.resting_display = "Y" /\ event.auction # "N"
    THEN <<[is |-> "order_executed_message", order_id_reference |-> event.resting_order_id, size |-> event.quantity]>>
    ELSE <<>>

deepplus_cross_aggressor_executed(event, before, after) ==
    IF event.is = "trade_message" /\ event.aggressor_display = "Y" /\ event.auction # "N"
    THEN <<[is |-> "order_executed_message", order_id_reference |-> event.aggressor_order_id, size |-> event.quantity]>>
    ELSE <<>>

deepplus_order_delete(event, before, after) ==
    IF event.is = "order_canceled_message" /\ event.display = "Y"
    THEN <<[is |-> "order_delete_message", order_id_reference |-> event.order_id]>>
    ELSE <<>>

deepplus_order_eliminated(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_eliminated_message" /\ id \in DOMAIN before \cup DOMAIN after
        THEN <<[is |-> "order_delete_message", order_id_reference |-> event.order_id]>>
        ELSE <<>>

deepplus_replaced_lowered(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_replaced_message" /\ id \in DOMAIN before \cup DOMAIN after /\ event.display = "Y" /\ event.arrival # "Y" /\ event.replacement_id = event.order_id
        THEN <<[is |-> "order_modify_message", order_id_reference |-> event.order_id, price |-> event.price, size |-> event.quantity]>>
        ELSE <<>>

deepplus_replaced_traded(event, before, after) ==
    IF event.is = "trade_message" /\ event.replaced_order_id # NoOrder
    THEN <<[is |-> "order_delete_message", order_id_reference |-> event.replaced_order_id]>>
    ELSE <<>>

deepplus_replaced_delete(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_replaced_message" /\ id \in DOMAIN before \cup DOMAIN after /\ event.display = "Y" /\ event.arrival # "Y" /\ event.replacement_id # event.order_id
        THEN <<[is |-> "order_delete_message", order_id_reference |-> event.order_id]>>
        ELSE <<>>

deepplus_replaced_add(event, before, after) ==
    LET id == event.order_id
        order == Subject(before, after, id)
    IN  IF event.is = "order_replaced_message" /\ id \in DOMAIN before \cup DOMAIN after /\ event.display = "Y" /\ event.quantity # 0 /\ event.arrival # "Y" /\ event.replacement_id # event.order_id
        THEN <<[is |-> "add_order_message", order_id |-> event.replacement_id, side |-> (CASE event.side = "B" -> "8" [] event.side = "S" -> "5"), price |-> event.price, size |-> event.quantity]>>
        ELSE <<>>

DeepPlus_Published(event, before, after) ==
    deepplus_add_order(event, before, after)
        \o deepplus_order_executed(event, before, after)
        \o deepplus_cross_executed(event, before, after)
        \o deepplus_cross_aggressor_executed(event, before, after)
        \o deepplus_order_delete(event, before, after)
        \o deepplus_order_eliminated(event, before, after)
        \o deepplus_replaced_lowered(event, before, after)
        \o deepplus_replaced_traded(event, before, after)
        \o deepplus_replaced_delete(event, before, after)
        \o deepplus_replaced_add(event, before, after)

(* What a subscriber's book, Iex.IexEquities.Equities, makes of each message *)

DeepPlus_Applied(book, message) ==
    CASE message.is = "add_order_message" -> OrderAdd(book, message.order_id, (CASE message.side = "8" -> Buy [] message.side = "5" -> Sell), message.price, message.size)
      [] message.is = "order_executed_message" -> OrderExecute(book, message.order_id_reference, message.size)
      [] message.is = "order_delete_message" -> OrderDelete(book, message.order_id_reference)
      [] message.is = "order_modify_message" -> OrderModify(book, message.order_id_reference, message.price, message.size)

RECURSIVE DeepPlus_Subscribed(_, _)
DeepPlus_Subscribed(book, messages) ==
    IF messages = <<>> THEN book ELSE DeepPlus_Subscribed(DeepPlus_Applied(book, Head(messages)), Tail(messages))

(* Every subscriber's book, after what the engine raised *)

RECURSIVE Watched(_, _)
Watched(books, raised) ==
    IF raised = <<>> THEN books
    ELSE
        LET event == Head(raised)
            kept == Kept(books.Kept, event)
        IN  Watched([Kept |-> kept,
                     Deep |-> Deep_Subscribed(books.Deep, Deep_Published(event, books.Kept, kept)),
                     Tops |-> Tops_Subscribed(books.Tops, Tops_Published(event, books.Kept, kept)),
                     DeepPlus |-> DeepPlus_Subscribed(books.DeepPlus, DeepPlus_Published(event, books.Kept, kept))], Tail(raised))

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
    Claim(state, "ExecutedAsFilled", order.quantity - order.remaining = state.ledger[number].filled)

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

Executed(order) == order.quantity - order.remaining
Pending(state, id) == state.orders[id].replaces # 0
Replacing(state, id) == \E other \in DOMAIN state.orders : state.orders[other].replaces = id

New(client, state, request) ==
    LET order == [reference |-> request.number, side |-> request.side, price |-> request.price, kind |-> request.kind,
                  quantity |-> request.quantity, remaining |-> request.quantity, replaces |-> 0]
    IN  [state EXCEPT !.orders = Put(@, request.number, order),
                      !.sent = Append(@, [is |-> "new_order_message",
                                          order |-> [id |-> <<client, request.number>>, side |-> order.side, price |-> order.price,
                                                     kind |-> order.kind, quantity |-> order.quantity, total |-> 0]])]

Cancel(client, state, request) ==
    LET id == The(state, request.names)
    IN  IF Named(state, request.names) = {} THEN Rejected(state, request.number, request.names)
        ELSE IF Pending(state, id) THEN [state EXCEPT !.held = Append(@, request)]
        ELSE [state EXCEPT !.canceling = Append(@, [order |-> id, by |-> request.number]),
                           !.sent = Append(@, [is |-> "cancel_order_message", order_id |-> <<client, id>>])]

Replace(client, state, request) ==
    LET id == The(state, request.names)
    IN  IF Named(state, request.names) = {} THEN Rejected(state, request.number, request.names)
        ELSE IF Pending(state, id) \/ Replacing(state, id) THEN Rejected(state, request.number, request.names)
        ELSE IF state.orders[id].kind = "Market" \/ request.quantity < Executed(state.orders[id]) THEN Rejected(state, request.number, request.names)
        ELSE
            LET replaced == state.orders[id]
                order == [replaced EXCEPT !.reference = request.number, !.price = request.price, !.quantity = request.quantity,
                                          !.remaining = request.quantity - Executed(replaced), !.replaces = id]
            IN  [state EXCEPT !.orders = Put(@, request.number, order),
                              !.sent = Append(@, [is |-> "replace_order_message", replaced_order_id |-> <<client, id>>,
                                                  order |-> [id |-> <<client, request.number>>, side |-> order.side, price |-> order.price,
                                                             kind |-> order.kind, quantity |-> order.quantity, total |-> 0]])]

Taken(client, state, request) ==
    CASE request.is = "New" -> New(client, state, request)
      [] request.is = "Cancel" -> Cancel(client, state, request)
      [] request.is = "Replace" -> Replace(client, state, request)

RECURSIVE Retaken(_, _, _)
Retaken(client, state, requests) ==
    IF requests = <<>> THEN state ELSE Retaken(client, Taken(client, state, Head(requests)), Tail(requests))

(* The requests held behind a replace, taken once it is answered *)
Released(client, state, number) ==
    LET behind(request) == request.names = number
    IN  Retaken(client, [state EXCEPT !.held = SelectSeq(@, LAMBDA request : ~behind(request))], SelectSeq(state.held, behind))

-----------------------------------------------------------------------------
(* A gateway: the engine's events *)

Filled(state, id, quantity) ==
    IF id \notin DOMAIN state.orders THEN state
    ELSE
        LET number == state.orders[id].reference
            order == [state.orders[id] EXCEPT !.remaining = IF @ > quantity THEN @ - quantity ELSE 0]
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
        asked == IF id = replaced THEN CHOOSE other \in DOMAIN state.orders : state.orders[other].replaces = replaced ELSE id
        number == state.orders[asked].reference
        names == state.ledger[number].names
        filled == [state EXCEPT !.ledger[number].filled = state.ledger[names].filled]
        left == IF id = replaced THEN [filled EXCEPT !.orders = Drop(Drop(@, asked), replaced)]
                ELSE Close([filled EXCEPT !.orders = Drop(@, asked)], replaced, "Canceled")
        ended == Report(left, names, "Replaced")
        order == [state.orders[asked] EXCEPT !.remaining = event.quantity, !.replaces = 0]
        told == Stated([ended EXCEPT !.orders = Put(@, id, order)], number, order)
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
    /\ phase = "Closed"
    /\ queued = <<>>
    /\ seen = [Kept |-> Empty, Deep |-> Empty, Tops |-> Empty, DeepPlus |-> Empty]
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
    /\ UNCHANGED <<events, bids, asks, seen, phase, queued>>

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
        /\ queued' = matched.queued
        /\ UNCHANGED phase

(* The trading day goes on to its next phase, at any time *)
Turn ==
    \E move \in Moves :
        /\ move.from = phase
        /\ \E price \in IF At(move) = {} THEN {0} ELSE At(move) :
            LET turned == Turned(move, price)
            IN  /\ phase' = move.to
                /\ bids' = turned.bids
                /\ asks' = turned.asks
                /\ queued' = turned.queued
                /\ seen' = Watched(seen, turned.raised)
                /\ events' = Told(turned.raised)
                /\ UNCHANGED <<gateways, inbound, ledger, broken>>


Hear(client) ==
    /\ events[client] # <<>>
    /\ events' = [events EXCEPT ![client] = Tail(@)]
    /\ Settled(client, Heard(client, Opened(client, ledger[client]), Head(events[client])))
    /\ UNCHANGED <<bids, asks, seen, phase, queued>>

Quiet == \A client \in Clients : inbound[client] = <<>> /\ events[client] = <<>>

Next ==
    \/ \E client \in Clients : Request(client) \/ Match(client) \/ Hear(client)
    \/ Turn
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

(* Of a client's orders at one price, both shown or both hidden, one that replaced none stands behind those it sent before *)
OldestFirst ==
    \A book \in {bids, asks} : \A i, j \in 1..Len(book) :
        /\ i < j
        /\ book[i].price = book[j].price
        /\ book[i].shown = book[j].shown
        /\ book[i].id[1] = book[j].id[1]
        /\ ledger[book[i].id[1]][book[i].id[2]].is = "New"
        /\ ledger[book[j].id[1]][book[j].id[2]].is = "New"
        => book[i].id[2] < book[j].id[2]

(* No order hidden stands ahead of one shown at its price *)
ShownFirst ==
    \A book \in {bids, asks} : \A i \in 1..(Len(book) - 1) :
        book[i].price = book[i + 1].price /\ book[i + 1].shown => book[i].shown

(* Outside an auction, no order rests that is never to *)
OnlyThoseThatRest == \A i \in 1..Len(bids \o asks) : (bids \o asks)[i].kind \in {"Rests", "Hidden"}

(* No order is held but in a phase that queues it for an auction, or one before that auction *)
QueuedForAnAuction == queued # <<>> => phase \in Holding

(* The engine's own book, less the orders it hides, as a subscriber would hold it *)
Shows ==
    [id \in {Book[i].id : i \in {n \in 1..Len(Book) : Book[n].shown}} |->
        [side |-> Order(id).side,
         price |-> Order(id).price, quantity |-> Order(id).quantity]]

(* The book the feeds are published from is the engine's *)
KeptAsItIs == seen.Kept = Shows

(* A Deep subscriber has the engine's quantity at every price, and no other price *)
Deep_SeenAsItIs == seen.Deep = [level \in {<<Shows[id].side, Shows[id].price>> : id \in DOMAIN Shows} |-> Level(Shows, level[1], level[2])]

(* A Tops subscriber has the engine's best price and its quantity, of each side with one *)
Tops_SeenAsItIs == seen.Tops = [best \in {<<side, Best(Shows, side)>> : side \in {Shows[id].side : id \in DOMAIN Shows}} |-> Level(Shows, best[1], best[2])]

(* A DeepPlus subscriber's book is the engine's *)
DeepPlus_SeenAsItIs == seen.DeepPlus = Shows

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
=============================================================================

------------------ MODULE NsmEquities_Production_Exchange ------------------
(***************************************************************************)
(* Nasdaq Stock Market Production                                          *)
(*                                                                         *)
(* Generated from exchange                                                 *)
(* Nasdaq.NsmEquities.Equities.Production.Exchange, as its compiled models *)
(* state it: its internal messages, its engine, its order entry, its       *)
(* TotalView feed and book Nasdaq.NsmEquities.Equities, which a subscriber *)
(* to it builds.                                                           *)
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
(* price and never rests, "Invalid", which states what no order may, and   *)
(* as a replace has the order it names canceled.                           *)
(*                                                                         *)
(* The engine's trading day is in one of its phases, Closed, PreOpen,      *)
(* Continuous, Halted, PreClose, PostMarket, and may go on to the next at  *)
(* any time. Each phase crosses, queues or refuses an order by its kind,   *)
(* and an auction trades what is queued at one price.                      *)
(*                                                                         *)
(* TLC checks the claims at the end of the module in every state reached   *)
(* with the few clients, requests, prices and quantities a configuration   *)
(* gives, and says nothing of more of them.                                *)
(*                                                                         *)
(* Left out: the bytes of every message, a client's login and its session, *)
(* a link or a part that fails, the time, and each message of a feed that  *)
(* changes nothing of the book a subscriber builds.                        *)
(*                                                                         *)
(* Left out as well, and so not checked: an order that states a            *)
(* Attribution, Peg, MinQuantity, PegDifference, Posting, TradeNow,        *)
(* ShortSale, Instruction, Floor, RandomReserve, Discretion,               *)
(* DiscretionType, PreventionGroup, PreventionLevel, PreventionMpid,       *)
(* PreventionOrganization, PreventionAffiliate, Prevention,                *)
(* PreventionCode, Expiry, ImbalanceOnly, Aggressive, ProtectionPercent,   *)
(* ProtectionAmount, ExtendedClose, ExtendedLifeBook; an order or a trade  *)
(* of any Repriced but Standing, any CrossType but Continuous; an order    *)
(* whose code is TimeInForce Extended, TimeInForce Timed, Display          *)
(* Attributed, Price OffTick, Price NoMidpoint, Price Floored; the         *)
(* engine's Enter.ShortSale, Amend.ShortSaleRemarked,                      *)
(* Enter.ShortSalePriceTest, Enter.ShortSaleSweep, Enter.BeyondPriceBand,  *)
(* ContinuousMatch.ShortSaleFollowsBid,                                    *)
(* ContinuousMatch.UndisplayedShortSaleRises,                              *)
(* ExchangeState.ShortSaleRestriction, Uncross.ShortSale,                  *)
(* Uncross.ImbalanceOnlyPrice, Uncross.ImbalanceOnlyOffsets,               *)
(* Trade.PriceBandSource; orders entered by Fix; a client's                *)
(* ouch_reduce_order, ouch_modify_order, ouch_mass_cancel; the messages    *)
(* Heartbeat, PhaseRequest, CrossCompleted, ImbalanceRequest,              *)
(* ImbalanceIndicated, ReduceOrder, OrderReduced, CancelPending,           *)
(* ReduceRefused, Clock, BookRequest, BookOrder, BookEnd, BreakTrade,      *)
(* TradeBroken, PriceTest, Instrument, EngineBreakTrade, AdjustSchedule,   *)
(* WithdrawOrders, SwitchOver, MakeChange, ExchangeStateAsked,             *)
(* ExchangeStateStart, ExchangeStateRestriction, ExchangeStateEnd; the     *)
(* recoveries Glimpse, TotalViewTcp, TotalViewRerequest; trading in ZWZZT, *)
(* ZXZZT; the phases of the day Night, NightHalted, OpeningLockIn,         *)
(* OpeningLockOut, OpeningLate, Quoting, ClosingLockOut, ClosingFreeze,    *)
(* HaltedPreClose, HaltedClosingLockOut, HaltedClosingFreeze; clients that *)
(* share a gateway, whose messages wait in one line where the module's     *)
(* each wait in their own; the second line each feed is sent on.           *)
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

(* What the book showed of a replace: the order it takes out, against what rests in its place, on the same side *)
Showing(replaced, shows) ==
    IF Order(replaced).shown THEN IF shows THEN "C" ELSE "W"
    ELSE IF shows THEN "A" ELSE "U"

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
        entry == [id |-> order.id, price |-> order.price, quantity |-> order.quantity, total |-> order.total, shown |-> Shown(order), side |-> order.side, kind |-> order.kind]
    IN  SubSeq(book, 1, place) \o <<entry>> \o SubSeq(book, place + 1, Len(book))

OrderReplaced(replaced, order, quantity, arrival) ==
    [is |-> "order_replaced_message", order_id |-> replaced, replacement_id |-> order.id, side |-> order.side,
     price |-> order.price, quantity |-> quantity, arrival |-> arrival, display |-> Display(Shown(order)), showing |-> Showing(replaced, Shown(order) /\ quantity > 0 /\ arrival = "N")]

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
    [Closed |-> [Rests |-> "E", Hidden |-> "E", Immediate |-> "E", Market |-> "E"],
     PreOpen |-> [Rests |-> "Queue", Hidden |-> "Queue", Immediate |-> "Cross", Market |-> "T"],
     Continuous |-> [Rests |-> "Cross", Hidden |-> "Cross", Immediate |-> "Cross", Market |-> "T"],
     Halted |-> [Rests |-> "Queue", Hidden |-> "Queue", Immediate |-> "Queue", Market |-> "T"],
     PreClose |-> [Rests |-> "Cross", Hidden |-> "Cross", Immediate |-> "Cross", Market |-> "T"],
     PostMarket |-> [Rests |-> "E", Hidden |-> "E", Immediate |-> "Cross", Market |-> "T"]]

(* And of a replace of one *)

Replaces ==
    [Closed |-> [Rests |-> "E", Hidden |-> "E", Immediate |-> "E", Market |-> "E"],
     PreOpen |-> [Rests |-> "Queue", Hidden |-> "Queue", Immediate |-> "Queue", Market |-> "T"],
     Continuous |-> [Rests |-> "Cross", Hidden |-> "Cross", Immediate |-> "Cross", Market |-> "T"],
     Halted |-> [Rests |-> "Queue", Hidden |-> "Queue", Immediate |-> "Queue", Market |-> "T"],
     PreClose |-> [Rests |-> "Cross", Hidden |-> "Cross", Immediate |-> "Cross", Market |-> "T"],
     PostMarket |-> [Rests |-> "E", Hidden |-> "E", Immediate |-> "Cross", Market |-> "T"]]

Canceling == {"PreOpen", "Continuous", "Halted", "PreClose", "PostMarket"}
Holding == {"PreOpen", "Halted", "PreClose"}

(* Each move of the day: the auction it ends with, whether that leaves out what rested unseen, and the kinds of order eliminated after it *)

Moves ==
    {
        [from |-> "Closed", to |-> "PreOpen", auction |-> "", shown |-> FALSE, ends |-> {}],
        [from |-> "PreOpen", to |-> "Halted", auction |-> "", shown |-> FALSE, ends |-> {}],
        [from |-> "PreOpen", to |-> "Continuous", auction |-> "O", shown |-> FALSE, ends |-> {"Immediate"}],
        [from |-> "Continuous", to |-> "Halted", auction |-> "", shown |-> FALSE, ends |-> {}],
        [from |-> "Continuous", to |-> "PreClose", auction |-> "", shown |-> FALSE, ends |-> {}],
        [from |-> "Halted", to |-> "Halted", auction |-> "", shown |-> FALSE, ends |-> {}],
        [from |-> "Halted", to |-> "Continuous", auction |-> "I", shown |-> FALSE, ends |-> {"Immediate"}],
        [from |-> "Halted", to |-> "PreClose", auction |-> "", shown |-> FALSE, ends |-> {"Immediate"}],
        [from |-> "PreClose", to |-> "PostMarket", auction |-> "C", shown |-> FALSE, ends |-> {"Rests", "Hidden", "Market"}],
        [from |-> "PostMarket", to |-> "PostMarket", auction |-> "", shown |-> FALSE, ends |-> {}],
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
        entry == [id |-> held.id, price |-> held.price, quantity |-> held.quantity, total |-> held.total, shown |-> Shown(held), side |-> held.side, kind |-> held.kind]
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
    IN  [bids |-> stay(book.bids), asks |-> stay(book.asks), queued |-> stay(book.queued),
         raised |-> (IF move.auction = "" THEN <<>> ELSE crossed.raised)
                    \o [i \in 1..Len(gone) |-> [is |-> "order_eliminated_message", order_id |-> gone[i].id, quantity |-> gone[i].quantity, display |-> Display(gone[i].shown)]]]

Nothing == [bids |-> bids, asks |-> asks, raised |-> <<>>, queued |-> queued]

NewOrder(message) ==
    IF message.order.kind = "Refused" THEN Refused(message.order.id, "O")
    ELSE Given([message.order EXCEPT !.total = message.order.quantity], NoOrder, Takes[phase][message.order.kind])

CancelOrder(message) ==
    IF phase \notin Canceling \/ Resting(message.order_id) = {} THEN Nothing
    ELSE [bids |-> SelectSeq(bids, LAMBDA resting : resting.id # message.order_id),
          asks |-> SelectSeq(asks, LAMBDA resting : resting.id # message.order_id),
          raised |-> <<[is |-> "order_canceled_message", order_id |-> message.order_id, display |-> Display(Order(message.order_id).shown)]>>, queued |-> SelectSeq(queued, LAMBDA held : held.id # message.order_id)]

(* A replacement whose total its order has reached already: made with nothing left open, and ended *)
Reached(order, replaced) ==
    [bids |-> SelectSeq(bids, LAMBDA resting : resting.id # replaced),
     asks |-> SelectSeq(asks, LAMBDA resting : resting.id # replaced),
     raised |-> <<OrderReplaced(replaced, order, 0, "N"),
                  [is |-> "order_eliminated_message", order_id |-> order.id, quantity |-> 0, display |-> Display(FALSE)]>>, queued |-> SelectSeq(queued, LAMBDA held : held.id # replaced)]

(* A replace states the shares liable on its order, what it has executed included *)
ReplaceOrder(message) ==
    IF Replaces[phase][message.order.kind] \notin {"Cross", "Queue"} THEN Refused(message.order.id, Replaces[phase][message.order.kind])
    ELSE IF Resting(message.replaced_order_id) = {} THEN Refused(message.order.id, "E")
    ELSE
        LET resting == Order(message.replaced_order_id)
            executed == resting.total - resting.quantity
            total == message.order.quantity
        IN  IF total <= executed THEN Reached(message.order, message.replaced_order_id)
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

(* The TotalView feed: each transform, the message it makes of an event *)

totalview_add_order(event) ==
    IF event.is = "order_rested_message" /\ event.display = "Y"
    THEN <<[is |-> "add_order_no_mpid_attribution_message", order_reference_number |-> event.order_id, buy_sell_indicator |-> event.side, price |-> event.price, shares |-> event.quantity]>>
    ELSE <<>>

totalview_add_order_attributed(event) ==
    IF event.is = "order_rested_message" /\ event.display = "A"
    THEN <<[is |-> "add_order_with_mpid_attribution_message", order_reference_number |-> event.order_id, buy_sell_indicator |-> event.side, price |-> event.price, shares |-> event.quantity]>>
    ELSE <<>>

totalview_replaced_traded(event) ==
    IF event.is = "trade_message" /\ event.replaced_order_id # NoOrder
    THEN <<[is |-> "order_delete_message", order_reference_number |-> event.replaced_order_id]>>
    ELSE <<>>

totalview_order_executed(event) ==
    IF event.is = "trade_message" /\ event.auction = "N" /\ event.resting_display # "N"
    THEN <<[is |-> "order_executed_message", order_reference_number |-> event.resting_order_id, executed_shares |-> event.quantity]>>
    ELSE <<>>

totalview_crossed_resting(event) ==
    IF event.is = "trade_message" /\ event.resting_display = "Y" /\ event.auction # "N"
    THEN <<[is |-> "order_executed_with_price_message", order_reference_number |-> event.resting_order_id, executed_shares |-> event.quantity]>>
    ELSE <<>>

totalview_crossed_aggressor(event) ==
    IF event.is = "trade_message" /\ event.aggressor_display = "Y" /\ event.auction # "N"
    THEN <<[is |-> "order_executed_with_price_message", order_reference_number |-> event.aggressor_order_id, executed_shares |-> event.quantity]>>
    ELSE <<>>

totalview_discretion_taken(event) ==
    IF event.is = "trade_message" /\ event.auction = "N" /\ event.aggressor_display # "N"
    THEN <<[is |-> "order_cancel_message", order_reference_number |-> event.aggressor_order_id, cancelled_shares |-> event.quantity]>>
    ELSE <<>>

totalview_order_delete(event) ==
    IF event.is = "order_canceled_message" /\ event.display = "Y"
    THEN <<[is |-> "order_delete_message", order_reference_number |-> event.order_id]>>
    ELSE <<>>

totalview_order_replace(event) ==
    IF event.is = "order_replaced_message" /\ event.showing = "C" /\ event.arrival # "Y"
    THEN <<[is |-> "order_replace_message", original_order_reference_number |-> event.order_id, new_order_reference_number |-> event.replacement_id, price |-> event.price, shares |-> event.quantity]>>
    ELSE <<>>

totalview_order_replaced_away(event) ==
    IF event.is = "order_replaced_message" /\ event.showing = "W" /\ event.arrival # "Y"
    THEN <<[is |-> "order_delete_message", order_reference_number |-> event.order_id]>>
    ELSE <<>>

totalview_order_replaced_moved(event) ==
    IF event.is = "order_replaced_message" /\ event.showing = "M" /\ event.arrival # "Y"
    THEN <<[is |-> "order_delete_message", order_reference_number |-> event.order_id]>>
    ELSE <<>>

totalview_order_replaced_moved_add(event) ==
    IF event.is = "order_replaced_message" /\ event.showing = "M" /\ event.display # "A" /\ event.arrival # "Y"
    THEN <<[is |-> "add_order_no_mpid_attribution_message", order_reference_number |-> event.replacement_id, buy_sell_indicator |-> event.side, price |-> event.price, shares |-> event.quantity]>>
    ELSE <<>>

totalview_order_replaced_added(event) ==
    IF event.is = "order_replaced_message" /\ event.showing = "A" /\ event.display # "A" /\ event.arrival # "Y"
    THEN <<[is |-> "add_order_no_mpid_attribution_message", order_reference_number |-> event.replacement_id, buy_sell_indicator |-> event.side, price |-> event.price, shares |-> event.quantity]>>
    ELSE <<>>

totalview_order_replaced_moved_add_attributed(event) ==
    IF event.is = "order_replaced_message" /\ event.showing = "M" /\ event.display # "Y" /\ event.arrival # "Y"
    THEN <<[is |-> "add_order_with_mpid_attribution_message", order_reference_number |-> event.replacement_id, buy_sell_indicator |-> event.side, price |-> event.price, shares |-> event.quantity]>>
    ELSE <<>>

totalview_order_replaced_added_attributed(event) ==
    IF event.is = "order_replaced_message" /\ event.showing = "A" /\ event.display # "Y" /\ event.arrival # "Y"
    THEN <<[is |-> "add_order_with_mpid_attribution_message", order_reference_number |-> event.replacement_id, buy_sell_indicator |-> event.side, price |-> event.price, shares |-> event.quantity]>>
    ELSE <<>>

totalview_order_expired(event) ==
    IF event.is = "order_eliminated_message" /\ event.display = "Y"
    THEN <<[is |-> "order_delete_message", order_reference_number |-> event.order_id]>>
    ELSE <<>>

TotalView_Published(event) ==
    totalview_add_order(event)
        \o totalview_add_order_attributed(event)
        \o totalview_replaced_traded(event)
        \o totalview_order_executed(event)
        \o totalview_crossed_resting(event)
        \o totalview_crossed_aggressor(event)
        \o totalview_discretion_taken(event)
        \o totalview_order_delete(event)
        \o totalview_order_replace(event)
        \o totalview_order_replaced_away(event)
        \o totalview_order_replaced_moved(event)
        \o totalview_order_replaced_moved_add(event)
        \o totalview_order_replaced_added(event)
        \o totalview_order_replaced_moved_add_attributed(event)
        \o totalview_order_replaced_added_attributed(event)
        \o totalview_order_expired(event)

(* What a subscriber's book, Nasdaq.NsmEquities.Equities, makes of each message *)

TotalView_Applied(book, message) ==
    CASE message.is = "add_order_no_mpid_attribution_message" -> OrderAdd(book, message.order_reference_number, (CASE message.buy_sell_indicator = "B" -> Buy [] message.buy_sell_indicator = "S" -> Sell), message.price, message.shares)
      [] message.is = "add_order_with_mpid_attribution_message" -> OrderAdd(book, message.order_reference_number, (CASE message.buy_sell_indicator = "B" -> Buy [] message.buy_sell_indicator = "S" -> Sell), message.price, message.shares)
      [] message.is = "order_delete_message" -> OrderDelete(book, message.order_reference_number)
      [] message.is = "order_executed_message" -> OrderExecute(book, message.order_reference_number, message.executed_shares)
      [] message.is = "order_executed_with_price_message" -> OrderExecute(book, message.order_reference_number, message.executed_shares)
      [] message.is = "order_cancel_message" -> OrderExecute(book, message.order_reference_number, message.cancelled_shares)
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
    /\ phase = "Closed"
    /\ queued = <<>>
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
=============================================================================

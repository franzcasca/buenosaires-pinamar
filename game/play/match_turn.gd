## What happened in one turn, for the screen to show it.
class_name MatchTurn
extends RefCounted

## Index of the player who moved (for a hand card, whose car it was played
## on)
var player: int
## Hand card played, used up, when this is what a card did and not a roll;
## or null
var played: HandCard
## Index of the player who played that card
var by := -1
## The die
var roll: int
## What traffic and gravel changed the die in the end, already counted in
## the tiles moved (the car always moves at least one)
var change: int
## What traffic added to the die
var traffic: int
## Traffic of the car before a stop rolled it again on this turn, and the
## one after; both empty when no stop did
var traffic_from := ""
var traffic_to := ""
## What gravel added to the die
var gravel: int
## What the urge to pee added to the die
var urge: int
## Urge to pee the card gave (Player.urge), or null
var urged: HandCard
## Whether the card came from a bathroom and took the urge away
var relieved: bool
## Whether the urge card was played: a pit stop that spent the turn
var pit_stop: bool
## Tiles the car went through, in order; the last is where it stopped
var path: Array[int] = []
## Whether a mandatory stop, a toll or the fork held the car with steps left
var held: bool
## Value of the toll the car started the turn at, 0 when it was at none
var toll_pay: int
## What the player rolled to pay that toll; below toll_pay the car stayed
var toll_roll: int
## Whether the car stopped at the fork and its player has to pick a route
var at_fork: bool
## Card drawn where the car stopped, or null
var card: TileCard
## Its text as shown, with the names in it
var card_text: String
## Its prompt as shown, with the same names; empty when it has none
var card_prompt: String
## Tiles the card moved the car through, in order, after path
var card_path: Array[int] = []
## Whether the card lets the player roll again
var roll_again: bool
## Whether the card made the player lose their next turn
var lost_turn: bool
## Hand card that saved the lost turn, used up; or null
var guarded: HandCard
## Hand card the card gave, or null
var gained: HandCard
## Whether the card given went over Player.HAND_SIZE: the player whose car
## it is drops one (Match.drop_card)
var hand_full: bool
## Second card drawn at the same stop (the bathroom at a gas station), or
## null; it never moves the car, and its card fields say what it did
var extra: MatchTurn
## Deck a second card came from, like "baño", for its title
var deck: String
## Why the toll could not be paid, when stuck_at_toll()
var toll_fail: String
## Hand card that paid the toll without rolling, used up; or null
var toll_card: HandCard
## Whether this turn reached the house and won
var won: bool
## Route picked at the fork, when this is that choice and not a roll; or
## empty
var route_picked := ""
## Round it happened in (Match.rounds)
var at_round := 0
## Tile the car was on before the turn
var from_tile := 0
## Route of the car when the turn started, empty before the fork
var route_id := ""
## Whether the car found the ghost road where it stopped
var ghost_found: bool
## Tile of the ghost road this turn moved the car to, from 1 to its tiles;
## one more when it came out; 0 when the turn was off the ghost road
var ghost_step := 0
## Whether the engine died on the middle tile of the ghost road
var engine_off: bool


## Whether the car started at a toll and could not pay it
func stuck_at_toll() -> bool:
	return toll_pay > 0 and toll_card == null and toll_roll < toll_pay


## Tile where the car ended, after the card moved it; -1 when it did not move
func last_tile() -> int:
	if not card_path.is_empty():
		return card_path[card_path.size() - 1]
	return path[path.size() - 1] if not path.is_empty() else -1

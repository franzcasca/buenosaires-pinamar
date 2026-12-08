## What happened in one turn, for the screen to show it.
class_name MatchTurn
extends RefCounted

## Index of the player who moved
var player: int
## The die
var roll: int
## What traffic and gravel changed the die in the end, already counted in
## the tiles moved (the car always moves at least one)
var change: int
## What traffic added to the die
var traffic: int
## What gravel added to the die
var gravel: int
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
## Whether this turn reached the house and won
var won: bool


## Whether the car started at a toll and could not pay it
func stuck_at_toll() -> bool:
	return toll_pay > 0 and toll_roll < toll_pay


## Tile where the car ended
func last_tile() -> int:
	return path[path.size() - 1] if not path.is_empty() else -1

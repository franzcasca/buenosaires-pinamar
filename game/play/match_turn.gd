## What happened in one turn, for the screen to show it.
class_name MatchTurn
extends RefCounted

## Index of the player who moved
var player: int
## The die
var roll: int
## What traffic added to the die, already counted in the tiles moved
var change: int
## Tiles the car went through, in order; the last is where it stopped
var path: Array[int] = []
## Whether a mandatory stop held the car with steps left
var held: bool
## Whether this turn reached the house and won
var won: bool


## Tile where the car ended
func last_tile() -> int:
	return path[path.size() - 1] if not path.is_empty() else -1

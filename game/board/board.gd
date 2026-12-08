## The board of one route: its tiles in order, from the start to the house.
class_name Board
extends RefCounted

## The real road the tiles sit on
var route: RoutePath
## Tiles in playing order
var tiles: Array[BoardTile] = []
## What the route is like, shown when picking it at the fork
var description: String


## Number of tiles
func size() -> int:
	return tiles.size()


## The tile where a stop is anchored, or null
func find_tile(stop_id: String) -> BoardTile:
	for tile in tiles:
		if tile.stop_id == stop_id:
			return tile
	return null


## Tiles of one type
func tiles_of_type(type: String) -> Array[BoardTile]:
	var found: Array[BoardTile] = []
	for tile in tiles:
		if tile.type == type:
			found.append(tile)
	return found


## The fork tile, where the trunk ends, or null
func fork_tile() -> BoardTile:
	var found := tiles_of_type(BoardTile.FORK)
	return found[0] if not found.is_empty() else null


## Km of the stretch only this route has: from the fork to the first tile of
## the shared tail. The whole road when the board has no fork.
func own_km() -> Vector2:
	var fork := fork_tile()
	if fork == null:
		return Vector2(0.0, route.total_km)
	var tail := tail_tile()
	return Vector2(fork.km, tail.km if tail != null else route.total_km)


## The first tile of the tail shared to the house, or null
func tail_tile() -> BoardTile:
	for tile in tiles:
		if tile.segment == BoardBuilder.TAIL:
			return tile
	return null

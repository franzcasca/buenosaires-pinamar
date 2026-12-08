## The board of one route: its tiles in order, from the start to the house.
class_name Board
extends RefCounted

## The real road the tiles sit on
var route: RoutePath
## Tiles in playing order
var tiles: Array[BoardTile] = []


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

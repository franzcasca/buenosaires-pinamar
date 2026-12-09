## One family in the race: who they are and where their car is.
class_name Player
extends RefCounted

## Most cards in a hand
const HAND_SIZE := 3

## Name shown on the turn sign
var name: String
## Id of who they are in content/personajes.json, empty without one
var character_id := ""
## Whether the words that name them take the feminine form, from their
## character (masculine without one)
var feminine := false
## Who rides with them; they only show in texts and faces
var companions: Array[Character] = []
## Path of their face photo, empty to use the color
var face: String
## Id of their car piece in Cars, empty to show the face bubble only
var car := ""
## Token color, also behind the photo
var color := Color.WHITE
## Where they leave from, an id of content/routes/partidas.json
var start_id := "martinez"
## Their route, like "ruta2", empty until they pick one at the fork
var route_id := ""
## The board of their route; before picking one, the shortest board (the
## trunk is the same on every board)
var board: Board
## Index of the tile their car is on
var tile := 0
## How they left home, or null for normal traffic
var departure: Departure
## Their traffic now, one of DepartureRules.LEVELS; empty while it is
## still the one of their departure
var level := ""
## Index of the car they bet arrives first, -1 without a bet
var bet := -1
## Cards they keep, up to Player.HAND_SIZE (one more until they drop one)
var hand: Array[HandCard] = []
## Turns they still have to skip
var lost_turns := 0
## Someone in the car needs to pee (HandCard.URGE, named after them), or
## null. It takes from the die until it is played (a pit stop) or the car
## stops at a bathroom. It is not one of the hand: it can't be dropped.
var urge: HandCard
## Turns of theirs that started with the urge, the one it came in not counted
var urge_turns := 0
## Turns of theirs left without the urge, after a bathroom
var relief_turns := 0


## Puts them on the board of a route, on the same tile
func take_route(p_board: Board) -> void:
	board = p_board
	route_id = p_board.route.id


## Whether they picked their route
func has_route() -> bool:
	return not route_id.is_empty()


## Their traffic level, one of DepartureRules.LEVELS: the one of their
## departure until it is rolled again on the way
func traffic() -> String:
	if not level.is_empty():
		return level
	return departure.level if departure != null else DepartureRules.NORMAL


## Tiles left to the house
func tiles_left() -> int:
	return board.size() - 1 - tile


## Whether they reached the house
func arrived() -> bool:
	return tile >= board.size() - 1


## Keeps a card in the hand; false when that makes one too many and one has
## to be dropped
func take_card(card: HandCard) -> bool:
	hand.append(card)
	return hand.size() <= HAND_SIZE


## Uses up a held card that guards against losing a turn for this cause,
## like "wait"; null when there is none
func take_guard(cause: String) -> HandCard:
	for card in hand:
		if card.effect == HandCard.GUARD and card.cause == cause and not cause.is_empty():
			hand.erase(card)
			return card
	return null

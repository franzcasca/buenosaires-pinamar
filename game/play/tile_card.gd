## A card drawn when a car lands on a luck, misfortune or stop tile: what
## happens and what it does, from content/tarjetas.json.
class_name TileCard
extends RefCounted

## Nothing happens
const NONE := "none"
## Moves value tiles; negative is back
const MOVE := "move"
## Loses the next turn, unless a guard card of the same cause saves it
const LOSE_TURN := "lose_turn"
## Rolls again in the same turn
const ROLL_AGAIN := "roll_again"
## Gains a hand card: card, or a random one when empty
const CARD := "card"
## What a tile card may do
const EFFECTS: Array[String] = [NONE, MOVE, LOSE_TURN, ROLL_AGAIN, CARD]
## Good for whoever draws it: weighs more for the players behind
const GOOD := "good"
## Neither good nor bad
const NEUTRAL := "neutral"
## Bad for whoever draws it: weighs more for the leader
const BAD := "bad"
## Kinds of card
const KINDS: Array[String] = [GOOD, NEUTRAL, BAD]

## Text shown; may say {jugador} or {acompañante}
var text: String
## One of KINDS
var kind := NEUTRAL
## One of EFFECTS
var effect := NONE
## Tiles to move for MOVE
var value: int
## What the lost turn is, like "wait" or "flat", for the guard cards
var cause: String
## Id of the hand card it gives for CARD; empty is a random one
var card: String
## Relative chance among the cards of its deck
var weight := 1.0


## A card from one entry of a deck, or null (with the reason in problem[0])
## when it is wrong
static func from_entry(entry: Variant, problem: Array[String] = []) -> TileCard:
	if not entry is Dictionary or str((entry as Dictionary).get("text", "")).strip_edges().is_empty():
		problem.append("needs a 'text'")
		return null
	var data := entry as Dictionary
	var tile_card := TileCard.new()
	tile_card.text = str(data["text"]).strip_edges()
	tile_card.kind = str(data.get("kind", NEUTRAL))
	tile_card.effect = str(data.get("effect", NONE))
	tile_card.value = int(data.get("value", 0))
	tile_card.cause = str(data.get("cause", ""))
	tile_card.card = str(data.get("card", ""))
	tile_card.weight = maxf(float(data.get("weight", 1.0)), 0.0)
	if not tile_card.kind in KINDS:
		problem.append("unknown kind '%s'" % tile_card.kind)
		return null
	if not tile_card.effect in EFFECTS:
		problem.append("unknown effect '%s'" % tile_card.effect)
		return null
	if tile_card.effect == MOVE and tile_card.value == 0:
		problem.append("'move' needs a 'value'")
		return null
	return tile_card

## A card drawn when a car lands on a luck, misfortune or stop tile: what
## happens and what it does, from content/tarjetas.csv.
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
## Someone in the car needs to pee (Player.urge); never drawn by a car that
## already has the urge
const URGE := "urge"
## Moves the traffic of the car value levels: negative is lighter, positive
## heavier, kept between light and jammed
const TRAFFIC := "traffic"
## What a tile card may do
const EFFECTS: Array[String] = [NONE, MOVE, LOSE_TURN, ROLL_AGAIN, CARD, URGE, TRAFFIC]
## Good for whoever draws it: weighs more for the players behind
const GOOD := "good"
## Neither good nor bad
const NEUTRAL := "neutral"
## Bad for whoever draws it: weighs more for the leader
const BAD := "bad"
## Kinds of card
const KINDS: Array[String] = [GOOD, NEUTRAL, BAD]
## Words of 'tipo' in the cards files to KINDS
const KIND_WORDS: Dictionary[String, String] = {"buena": GOOD, "neutra": NEUTRAL, "mala": BAD}
## Words of 'efecto' in content/tarjetas.csv to EFFECTS ("volver" is MOVE
## backwards)
const EFFECT_WORDS: Dictionary[String, String] = {
	"nada": NONE, "avanzar": MOVE, "volver": MOVE, "perder_turno": LOSE_TURN,
	"tirar_de_nuevo": ROLL_AGAIN, "carta": CARD, "ganas": URGE,
	"tráfico": TRAFFIC, "trafico": TRAFFIC,
}
## Words of 'una_vez' in content/tarjetas.csv; empty is no
const ONCE_WORDS: Dictionary[String, bool] = {"si": true, "sí": true, "no": false}

## Text shown; may say {jugador} or {acompañante}
var text: String
## The situation shown before text, so the outcome stays a surprise until
## the player asks for it; empty shows text at once. Same names as text
var prompt: String
## One of KINDS
var kind := NEUTRAL
## One of EFFECTS
var effect := NONE
## Tiles to move for MOVE; levels of traffic for TRAFFIC
var value: int
## The other end of the range for MOVE ("valor" 1-3: value 1, value_to 3),
## with the same sign as value; equal to value when it is a fixed number
var value_to: int
## What the lost turn is, like "wait" or "flat", for the guard cards
var cause: String
## Id of the hand card it gives for CARD; empty is a random one
var card: String
## Relative chance among the cards of its deck
var weight := 1.0
## Comes out at most once in a match, for everyone (the odd or eerie ones)
var once := false


## A card from a row of content/tarjetas.csv (consigna, texto, tipo, efecto,
## valor, causa, carta, peso, una_vez), or null (with the reason in problem[0]) when it is
## wrong
static func from_row(row: Dictionary, problem: Array[String] = []) -> TileCard:
	var entry := {"text": str(row.get("texto", "")), "prompt": str(row.get("consigna", ""))}
	var row_kind := CsvTable.to_word(str(row.get("tipo", "")))
	if not row_kind.is_empty():
		entry["kind"] = KIND_WORDS.get(row_kind, row_kind)
	var row_effect := CsvTable.to_word(str(row.get("efecto", "")))
	if not row_effect.is_empty():
		entry["effect"] = EFFECT_WORDS.get(row_effect, row_effect)
	var row_text := str(row.get("valor", "")).strip_edges()
	var row_range := row_text.replace("–", "-").split("-")
	var row_value := CsvTable.to_number(row_text)
	var row_value_to := NAN
	if row_range.size() == 2 and row_range[0].strip_edges().is_valid_int() and row_range[1].strip_edges().is_valid_int():
		row_value = int(row_range[0])
		row_value_to = int(row_range[1])
	var row_weight := CsvTable.to_number(str(row.get("peso", "")), 1.0)
	if is_nan(row_value) or is_nan(row_weight):
		problem.append("'valor' and 'peso' must be numbers (or 'valor' a range like 1-3)")
		return null
	var direction := -1.0 if row_effect == "volver" else 1.0
	entry["value"] = -absf(row_value) if row_effect == "volver" else row_value
	if not is_nan(row_value_to):
		entry["value"] = direction * minf(absf(row_value), absf(row_value_to))
		entry["value_to"] = direction * maxf(absf(row_value), absf(row_value_to))
	entry["weight"] = row_weight
	entry["cause"] = CsvTable.to_word(str(row.get("causa", "")))
	entry["card"] = CsvTable.to_word(str(row.get("carta", "")))
	var row_once := CsvTable.to_word(str(row.get("una_vez", "")))
	if not row_once.is_empty() and not ONCE_WORDS.has(row_once):
		problem.append("'una_vez' must be 'si', 'no' or empty")
		return null
	entry["once"] = ONCE_WORDS.get(row_once, false)
	return from_entry(entry, problem)


## A card from one entry of a deck, or null (with the reason in problem[0])
## when it is wrong
static func from_entry(entry: Variant, problem: Array[String] = []) -> TileCard:
	if not entry is Dictionary or str((entry as Dictionary).get("text", "")).strip_edges().is_empty():
		problem.append("needs a 'text'")
		return null
	var data := entry as Dictionary
	var tile_card := TileCard.new()
	tile_card.text = str(data["text"]).strip_edges()
	tile_card.prompt = str(data.get("prompt", "")).strip_edges()
	tile_card.kind = str(data.get("kind", NEUTRAL))
	tile_card.effect = str(data.get("effect", NONE))
	tile_card.value = int(data.get("value", 0))
	tile_card.value_to = int(data.get("value_to", tile_card.value))
	tile_card.cause = str(data.get("cause", ""))
	tile_card.card = str(data.get("card", ""))
	tile_card.weight = maxf(float(data.get("weight", 1.0)), 0.0)
	tile_card.once = bool(data.get("once", false))
	if not tile_card.kind in KINDS:
		problem.append("unknown kind '%s'" % tile_card.kind)
		return null
	if not tile_card.effect in EFFECTS:
		problem.append("unknown effect '%s'" % tile_card.effect)
		return null
	if tile_card.effect == TRAFFIC and tile_card.value == 0:
		problem.append("'traffic' needs a 'value'")
		return null
	if tile_card.effect == MOVE and tile_card.value == 0:
		problem.append("'move' needs a 'value'")
		return null
	if tile_card.value_to != tile_card.value and tile_card.effect != MOVE:
		problem.append("only 'avanzar' and 'volver' take a range in 'valor'")
		return null
	return tile_card


## How many tiles it moves this time: value, or one at random of its range
func roll_value(rng: RandomNumberGenerator) -> int:
	return rng.randi_range(mini(value, value_to), maxi(value, value_to))

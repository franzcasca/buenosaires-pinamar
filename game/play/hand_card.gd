## A card a player keeps in their hand (up to 3) and plays for themselves,
## against another car, or that works by itself when needed. From
## content/cartas.csv.
class_name HandCard
extends RefCounted

## Played on the player's own car
const SELF := "self"
## Played against another car
const OTHER := "other"
## Not played: it works by itself when needed
const HELD := "held"
## Who a card is for
const TARGETS: Array[String] = [SELF, OTHER, HELD]
## Moves value tiles
const MOVE := "move"
## The other car loses its next turn (unless it guards against the cause)
const LOSE_TURN := "lose_turn"
## The other car goes to the closest stop ahead and draws its card
const TO_STOP := "to_stop"
## Pays a toll without rolling
const PAY_TOLL := "pay_toll"
## Saves a lost turn of its cause
const GUARD := "guard"
## Someone needs to pee: takes from the die until played, as a pit stop that
## spends the turn (Player.urge, never one of the hand)
const URGE := "urge"
## Another car gets the urge to pee
const GIVE_URGE := "give_urge"
## What a hand card may do
const EFFECTS: Array[String] = [MOVE, LOSE_TURN, TO_STOP, PAY_TOLL, GUARD, URGE, GIVE_URGE]
## Words of 'para' in content/cartas.csv to TARGETS
const TARGET_WORDS: Dictionary[String, String] = {"uno": SELF, "otro": OTHER, "sola": HELD}
## Words of 'efecto' in content/cartas.csv to EFFECTS
const EFFECT_WORDS: Dictionary[String, String] = {
	"avanzar": MOVE, "perder_turno": LOSE_TURN, "a_la_parada": TO_STOP,
	"pagar_peaje": PAY_TOLL, "salva": GUARD, "ganas": URGE, "dar_ganas": GIVE_URGE,
}

## Id in content/cartas.csv, like "atajo"
var id: String
## Name shown; may say {jugador} or {acompañante} until it is dealt
var name: String
## What it does, for the player
var text: String
## One of TARGETS
var target := SELF
## TileCard.GOOD for the strong cards (more of them for the players behind),
## TileCard.NEUTRAL for the others
var kind := TileCard.NEUTRAL
## One of EFFECTS
var effect := MOVE
## Tiles to move for MOVE
var value: int
## Cause of the lost turn it causes or guards against, like "wait"
var cause: String
## Relative chance when a random card is dealt
var weight := 1.0


## A card from a row of content/cartas.csv (id, nombre, texto, para, tipo,
## efecto, valor, causa, peso), or null (with the reason in problem[0])
## when it is wrong
static func from_row(row: Dictionary, problem: Array[String] = []) -> HandCard:
	var card_id := CsvTable.to_word(str(row.get("id", "")))
	if card_id.is_empty():
		problem.append("needs an 'id'")
		return null
	var entry := {"name": str(row.get("nombre", "")), "text": str(row.get("texto", "")).strip_edges()}
	var words: Dictionary[String, Dictionary] = {"para": TARGET_WORDS, "tipo": TileCard.KIND_WORDS, "efecto": EFFECT_WORDS}
	var keys: Dictionary[String, String] = {"para": "target", "tipo": "kind", "efecto": "effect"}
	for column in keys:
		var word := CsvTable.to_word(str(row.get(column, "")))
		if not word.is_empty():
			entry[keys[column]] = words[column].get(word, word)
	var row_value := CsvTable.to_number(str(row.get("valor", "")))
	var row_weight := CsvTable.to_number(str(row.get("peso", "")), 1.0)
	if is_nan(row_value) or is_nan(row_weight):
		problem.append("'valor' and 'peso' must be numbers")
		return null
	entry["value"] = row_value
	entry["weight"] = row_weight
	entry["cause"] = CsvTable.to_word(str(row.get("causa", "")))
	return from_entry(card_id, entry, problem)


## A card from its id and entry, or null (with the reason in problem[0])
## when it is wrong
static func from_entry(p_id: String, entry: Variant, problem: Array[String] = []) -> HandCard:
	if not entry is Dictionary or str((entry as Dictionary).get("name", "")).strip_edges().is_empty():
		problem.append("needs a 'name'")
		return null
	var data := entry as Dictionary
	var hand_card := HandCard.new()
	hand_card.id = p_id
	hand_card.name = str(data["name"]).strip_edges()
	hand_card.text = str(data.get("text", ""))
	hand_card.target = str(data.get("target", SELF))
	hand_card.kind = str(data.get("kind", TileCard.NEUTRAL))
	hand_card.effect = str(data.get("effect", MOVE))
	hand_card.value = int(data.get("value", 0))
	hand_card.cause = str(data.get("cause", ""))
	hand_card.weight = maxf(float(data.get("weight", 1.0)), 0.0)
	if not hand_card.target in TARGETS:
		problem.append("unknown target '%s'" % hand_card.target)
		return null
	if not hand_card.effect in EFFECTS:
		problem.append("unknown effect '%s'" % hand_card.effect)
		return null
	if not hand_card.kind in TileCard.KINDS:
		problem.append("unknown kind '%s'" % hand_card.kind)
		return null
	return hand_card


## A copy with its name as dealt, like "Plata de Tomi"
func dealt(p_name: String) -> HandCard:
	var copy := HandCard.new()
	copy.id = id
	copy.name = p_name
	copy.text = text
	copy.target = target
	copy.kind = kind
	copy.effect = effect
	copy.value = value
	copy.cause = cause
	copy.weight = weight
	return copy

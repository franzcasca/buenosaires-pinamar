## The cards of the game (GDD, "Casilleros" and "Cartas"), from CSV files
## of content/: the deck of each luck, misfortune and stop tile
## (tarjetas.csv), the hand cards (cartas.csv) and why a toll could not be
## paid (peaje.csv), and the road-work signs of the gravel (ripio.csv),
## which promise paving that never comes. Each file is read from the last folder of the list
## that has it, so one in content/private replaces the generic one and the
## last one downloaded from the family's sheet replaces both. A card
## is not drawn in advance: it is picked when a car lands, for whoever
## lands, with the hidden catch-up in its weight. A wrong card is warned
## about and skipped.
class_name CardRules
extends RefCounted

## The cards last downloaded from the family's sheet (CardsDownload)
const DOWNLOADED := "user://contenido"
## Folders the game carries: the generic cards and the family's ones
const BUILT: Array[String] = ["res://content", "res://content/private"]
## Folders read by default; a file in a later one replaces the earlier one,
## so the last download wins over what the game carries
const DIRS: Array[String] = ["res://content", "res://content/private", DOWNLOADED]
## Only the generic folder, for the tests: they must not depend on the
## family's cards
const GENERIC: Array[String] = ["res://content"]
## Tile cards: lista, texto, tipo, efecto, valor, causa, carta, peso,
## consigna, una_vez
const TILE_FILE := "tarjetas.csv"
## Hand cards: id, nombre, texto, para, tipo, efecto, valor, causa, peso
const HAND_FILE := "cartas.csv"
## Why a toll could not be paid: motivo
const TOLL_FILE := "peaje.csv"
## Road-work signs on the gravel: frase
const GRAVEL_FILE := "ripio.csv"
## Deck of the luck tiles
const LUCK := BoardTile.LUCK_DECK
## Deck of the misfortune tiles
const MISFORTUNE := BoardTile.MISFORTUNE_DECK
## Deck added to misfortune for a player who left in a jam
const JAMMED := "atascado"
## Placeholder for the player's name in a text
const PLAYER_TAG := "{jugador}"
## Placeholder for someone riding with the player, or the player alone
const COMPANION_TAG := "{acompañante}"
## Key of the hand cards among the cards drawn lately
const _HAND := ""

## Deck name to its cards (TileCard)
var decks: Dictionary[String, Array] = {}
## Hand card id to the card, in file order
var hand: Dictionary[String, HandCard] = {}
## Why a toll could not be paid, one picked each time
var toll_fails: Array[String] = []
## Road-work signs on the gravel, one picked each time
var gravel_signs: Array[String] = []
## How many draws of its deck a card rests before it can come out again
## (at most the deck size minus one), from content/reglas.json; 0 lets it
## come out every time
var rest := 0
## Rows of the files that were skipped, each as "Card skipped (file,
## line N): why"
var skipped: Array[String] = []

## Deck name (_HAND for the hand cards) to its cards drawn lately, the
## newest last
var _recent: Dictionary[String, Array] = {}
## The cards of once that already came out: they never come out again
## (the rules are loaded again for each match)
var _spent: Array[TileCard] = []

## Finds the words with two forms, like {nuevo|nueva}; made on first use
static var _forms: RegEx


## Reads the cards files, each from the last of these folders that has it
static func load_rules(dirs: Array[String] = DIRS) -> CardRules:
	return from_tables(CsvTable.load_last(dirs, HAND_FILE), CsvTable.load_last(dirs, TILE_FILE),
		CsvTable.load_last(dirs, TOLL_FILE), CsvTable.load_last(dirs, GRAVEL_FILE))


## The cards of these tables: hand cards (cartas.csv), tile cards
## (tarjetas.csv), why a toll could not be paid (peaje.csv) and the gravel
## signs (ripio.csv); a null table gives none of its kind
static func from_tables(hand_table: CsvTable, tile_table: CsvTable, toll_table: CsvTable = null, gravel_table: CsvTable = null) -> CardRules:
	var rules := CardRules.new()
	var table := hand_table if hand_table != null else CsvTable.new()
	for index in table.rows.size():
		var problem: Array[String] = []
		var hand_card := HandCard.from_row(table.rows[index], problem)
		if hand_card != null and (is_broken(hand_card.name) or is_broken(hand_card.text)):
			hand_card = null
			problem.insert(0, "broken {a|b}")
		if hand_card == null:
			rules._skip("Hand card skipped (%s): %s" % [table.place(index), problem[0]])
		elif rules.hand.has(hand_card.id):
			rules._skip("Hand card skipped (%s): id '%s' twice" % [table.place(index), hand_card.id])
		else:
			rules.hand[hand_card.id] = hand_card
	table = tile_table if tile_table != null else CsvTable.new()
	for index in table.rows.size():
		var deck_name := CsvTable.to_word(str(table.rows[index].get("lista", "")))
		var problem: Array[String] = []
		var tile_card := TileCard.from_row(table.rows[index], problem)
		if deck_name.is_empty():
			problem.insert(0, "needs a 'lista'")
		elif tile_card != null and tile_card.effect == TileCard.CARD and not tile_card.card.is_empty() and not rules.hand.has(tile_card.card):
			problem.append("no hand card '%s'" % tile_card.card)
		elif tile_card != null and (is_broken(tile_card.text) or is_broken(tile_card.prompt)):
			problem.append("broken {a|b}")
		if not problem.is_empty():
			rules._skip("Card skipped (%s): %s" % [table.place(index), problem[0]])
			continue
		if not rules.decks.has(deck_name):
			var cards: Array[TileCard] = []
			rules.decks[deck_name] = cards
		rules.decks[deck_name].append(tile_card)
	table = toll_table if toll_table != null else CsvTable.new()
	for row in table.rows:
		var text := str(row.get("motivo", ""))
		if not text.is_empty():
			rules.toll_fails.append(text)
	table = gravel_table if gravel_table != null else CsvTable.new()
	for row in table.rows:
		var text := str(row.get("frase", "")).strip_edges()
		if not text.is_empty():
			rules.gravel_signs.append(text)
	return rules


## What is wrong in the cards read: the skipped rows (a row with a broken
## {a|b} among them), and the texts of cards added by hand that still show
## "{", "}" or "|" once said. Empty when all is right.
func problems() -> Array[String]:
	var found: Array[String] = skipped.duplicate()
	var texts: Array[String] = []
	for deck_name in decks:
		for tile_card: TileCard in decks[deck_name]:
			texts.append_array([tile_card.text, tile_card.prompt])
	for hand_card: HandCard in hand.values():
		texts.append_array([hand_card.name, hand_card.text])
	for text in texts:
		if is_broken(text):
			found.append("Text with a broken {a|b}: %s" % text)
	return found


## Whether a text still shows "{", "}" or "|" once said for a man or for a
## woman, like "{nuevo|nueva" without its "}"
static func is_broken(text: String) -> bool:
	for feminine: bool in [false, true]:
		var said := agree(text, feminine).replace(PLAYER_TAG, "").replace(COMPANION_TAG, "")
		if said.contains("{") or said.contains("}") or said.contains("|"):
			return true
	return false


## Whether there are cards to draw in this deck
func has_deck(deck_name: String) -> bool:
	return not decks.get(deck_name, []).is_empty()


## Picks a card from these decks together for a player at this catch-up
## tilt: good cards weigh more for the players behind, bad ones for the
## leader. Cards with an effect in skip are left out, and so are the cards
## of once that already came out, and the resting ones unless only those
## are left. Null when the decks have no card to draw.
func draw(deck_names: Array[String], rng: RandomNumberGenerator, catch_up: CatchUp, p_tilt: float, skip: Array[String] = []) -> TileCard:
	var cards: Array[TileCard] = []
	var from: Array[String] = []
	var weights := PackedFloat32Array()
	for leave_resting: bool in [true, false]:
		for deck_name in deck_names:
			for tile_card: TileCard in decks.get(deck_name, []):
				if tile_card.effect in skip or tile_card in _spent \
						or (leave_resting and _is_resting(deck_name, tile_card)):
					continue
				cards.append(tile_card)
				from.append(deck_name)
				weights.append(tile_card.weight * catch_up.kind_weight(tile_card.kind, p_tilt))
		if not cards.is_empty():
			break
	var picked := rng.rand_weighted(weights) if not cards.is_empty() else -1
	if picked < 0:
		return null
	_put_to_rest(from[picked], cards[picked], decks[from[picked]].size())
	if cards[picked].once:
		_spent.append(cards[picked])
	return cards[picked]


## Picks a hand card for a player at this catch-up tilt, with the strong
## ones weighing more for the players behind and the resting ones left out
## unless only those are left; id picks that one. Null without hand cards
## (or without that id).
func deal(rng: RandomNumberGenerator, catch_up: CatchUp, p_tilt: float, id: String = "") -> HandCard:
	if not id.is_empty():
		var chosen := hand.get(id) as HandCard
		if chosen != null:
			_put_to_rest(_HAND, chosen, hand.size())
		return chosen
	var cards: Array[HandCard] = []
	var weights := PackedFloat32Array()
	for leave_resting: bool in [true, false]:
		for key in hand:
			if leave_resting and _is_resting(_HAND, hand[key]):
				continue
			cards.append(hand[key])
			weights.append(hand[key].weight * catch_up.kind_weight(hand[key].kind, p_tilt))
		if not cards.is_empty():
			break
	var picked := rng.rand_weighted(weights) if not cards.is_empty() else -1
	if picked < 0:
		return null
	_put_to_rest(_HAND, cards[picked], hand.size())
	return cards[picked]


## Warns about a skipped row and keeps it in skipped
func _skip(message: String) -> void:
	push_warning(message)
	skipped.append(message)


## Whether this card of this deck came out in its last draws
func _is_resting(deck_name: String, card: Object) -> bool:
	return card in _recent.get(deck_name, [])


## Keeps this card of a deck of deck_size cards resting for its next draws
func _put_to_rest(deck_name: String, card: Object, deck_size: int) -> void:
	var recent: Array = _recent.get_or_add(deck_name, [])
	recent.erase(card)
	recent.append(card)
	while recent.size() > mini(rest, deck_size - 1):
		recent.pop_front()


## A text with the player's name and, for {acompañante}, the same one of
## their companions in all of it (the player when they travel alone);
## companion, when given, is that one. A word with two forms, like
## {nuevo|nueva}, takes the one of that companion's gender.
static func say(text: String, player: Player, rng: RandomNumberGenerator, companion: Character = null) -> String:
	if companion == null:
		companion = pick_companion(player, rng)
	return agree(text, companion.feminine).replace(PLAYER_TAG, player.name).replace(COMPANION_TAG, companion.name)


## The text with each word of two forms, like {nuevo|nueva} or {lo|la},
## in its masculine (first) or feminine (second) form
static func agree(text: String, feminine: bool) -> String:
	if not text.contains("|"):
		return text
	if _forms == null:
		_forms = RegEx.create_from_string("\\{([^{}|]*)\\|([^{}|]*)\\}")
	return _forms.sub(text, "$2" if feminine else "$1", true)


## One of the player's companions, or the player as one when they travel
## alone
static func pick_companion(player: Player, rng: RandomNumberGenerator) -> Character:
	if player.companions.is_empty():
		var alone := Character.new()
		alone.id = player.character_id
		alone.name = player.name
		alone.feminine = player.feminine
		return alone
	return player.companions[rng.randi_range(0, player.companions.size() - 1)]


## Why a toll could not be paid, a different one each time it can
func toll_fail(rng: RandomNumberGenerator) -> String:
	if toll_fails.is_empty():
		return "No le alcanza."
	return toll_fails[rng.randi_range(0, toll_fails.size() - 1)]


## A road-work sign of the gravel, a different one each time it can;
## empty without signs
func gravel_sign(rng: RandomNumberGenerator) -> String:
	if gravel_signs.is_empty():
		return ""
	return gravel_signs[rng.randi_range(0, gravel_signs.size() - 1)]

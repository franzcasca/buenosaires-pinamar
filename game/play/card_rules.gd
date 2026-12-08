## The cards of the game (GDD, "Casilleros" and "Cartas"), from CSV files
## of content/: the deck of each luck, misfortune and stop tile
## (tarjetas.csv), the hand cards (cartas.csv) and why a toll could not be
## paid (peaje.csv), and the road-work signs of the gravel (ripio.csv),
## which promise paving that never comes. Each file is read from the last folder of the list
## that has it, so one in content/private replaces the generic one. A card
## is not drawn in advance: it is picked when a car lands, for whoever
## lands, with the hidden catch-up in its weight. A wrong card is warned
## about and skipped.
class_name CardRules
extends RefCounted

## Folders read by default; a file in a later one replaces the earlier one
const DIRS: Array[String] = ["res://content", "res://content/private"]
## Tile cards: lista, texto, tipo, efecto, valor, causa, carta, peso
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

## Deck name to its cards (TileCard)
var decks: Dictionary[String, Array] = {}
## Hand card id to the card, in file order
var hand: Dictionary[String, HandCard] = {}
## Why a toll could not be paid, one picked each time
var toll_fails: Array[String] = []
## Road-work signs on the gravel, one picked each time
var gravel_signs: Array[String] = []


## Reads the cards files, each from the last of these folders that has it
static func load_rules(dirs: Array[String] = DIRS) -> CardRules:
	var rules := CardRules.new()
	var table := CsvTable.load_last(dirs, HAND_FILE)
	for index in table.rows.size():
		var problem: Array[String] = []
		var hand_card := HandCard.from_row(table.rows[index], problem)
		if hand_card == null:
			push_warning("Hand card skipped (%s): %s" % [table.place(index), problem[0]])
		elif rules.hand.has(hand_card.id):
			push_warning("Hand card skipped (%s): id '%s' twice" % [table.place(index), hand_card.id])
		else:
			rules.hand[hand_card.id] = hand_card
	table = CsvTable.load_last(dirs, TILE_FILE)
	for index in table.rows.size():
		var deck_name := CsvTable.to_word(str(table.rows[index].get("lista", "")))
		var problem: Array[String] = []
		var tile_card := TileCard.from_row(table.rows[index], problem)
		if deck_name.is_empty():
			problem.insert(0, "needs a 'lista'")
		elif tile_card != null and tile_card.effect == TileCard.CARD and not tile_card.card.is_empty() and not rules.hand.has(tile_card.card):
			problem.append("no hand card '%s'" % tile_card.card)
		if not problem.is_empty():
			push_warning("Card skipped (%s): %s" % [table.place(index), problem[0]])
			continue
		if not rules.decks.has(deck_name):
			var cards: Array[TileCard] = []
			rules.decks[deck_name] = cards
		rules.decks[deck_name].append(tile_card)
	table = CsvTable.load_last(dirs, TOLL_FILE)
	for row in table.rows:
		var text := str(row.get("motivo", ""))
		if not text.is_empty():
			rules.toll_fails.append(text)
	table = CsvTable.load_last(dirs, GRAVEL_FILE)
	for row in table.rows:
		var text := str(row.get("frase", "")).strip_edges()
		if not text.is_empty():
			rules.gravel_signs.append(text)
	return rules



## Whether there are cards to draw in this deck
func has_deck(deck_name: String) -> bool:
	return not decks.get(deck_name, []).is_empty()


## Picks a card from these decks together for a player at this catch-up
## tilt: good cards weigh more for the players behind, bad ones for the
## leader. Cards with an effect in skip are left out. Null when the decks
## have no cards.
func draw(deck_names: Array[String], rng: RandomNumberGenerator, catch_up: CatchUp, p_tilt: float, skip: Array[String] = []) -> TileCard:
	var cards: Array[TileCard] = []
	var weights := PackedFloat32Array()
	for deck_name in deck_names:
		for tile_card: TileCard in decks.get(deck_name, []):
			if tile_card.effect in skip:
				continue
			cards.append(tile_card)
			weights.append(tile_card.weight * catch_up.kind_weight(tile_card.kind, p_tilt))
	var picked := rng.rand_weighted(weights) if not cards.is_empty() else -1
	return cards[picked] if picked >= 0 else null


## Picks a hand card for a player at this catch-up tilt, with the strong
## ones weighing more for the players behind; id picks that one. Null
## without hand cards (or without that id).
func deal(rng: RandomNumberGenerator, catch_up: CatchUp, p_tilt: float, id: String = "") -> HandCard:
	if not id.is_empty():
		return hand.get(id) as HandCard
	var cards: Array[HandCard] = []
	var weights := PackedFloat32Array()
	for key in hand:
		cards.append(hand[key])
		weights.append(hand[key].weight * catch_up.kind_weight(hand[key].kind, p_tilt))
	var picked := rng.rand_weighted(weights) if not cards.is_empty() else -1
	return cards[picked] if picked >= 0 else null


## A text with the player's name and, for {acompañante}, the same one of
## their companions in all of it (the player when they travel alone);
## companion, when given, is that one
static func say(text: String, player: Player, rng: RandomNumberGenerator, companion: String = "") -> String:
	if companion.is_empty():
		companion = pick_companion(player, rng)
	return text.replace(PLAYER_TAG, player.name).replace(COMPANION_TAG, companion)


## The name of one of the player's companions, or the player's when they
## travel alone
static func pick_companion(player: Player, rng: RandomNumberGenerator) -> String:
	if player.companions.is_empty():
		return player.name
	return player.companions[rng.randi_range(0, player.companions.size() - 1)].name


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

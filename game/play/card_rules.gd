## The cards of the game (GDD, "Casilleros" and "Cartas"), from
## content/tarjetas.json: the deck of each luck, misfortune and stop tile,
## the hand cards and why a toll could not be paid. A card is not drawn in
## advance: it is picked when a car lands, for whoever lands, with the hidden
## catch-up in its weight. A wrong card is warned about and skipped.
class_name CardRules
extends RefCounted

## Cards file
const PATH := "res://content/tarjetas.json"
## Deck of the luck tiles
const LUCK := "luck"
## Deck of the misfortune tiles
const MISFORTUNE := "misfortune"
## Deck added to misfortune for a player who left in a jam
const JAMMED := "jammed"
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


## Reads the cards file
static func load_rules(path: String = PATH) -> CardRules:
	var rules := CardRules.new()
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		push_warning("Can't read %s: no cards" % path)
		return rules
	var data := parsed as Dictionary
	var hand_data: Variant = data.get("hand", {})
	if hand_data is Dictionary:
		for id: Variant in hand_data:
			var problem: Array[String] = []
			var hand_card := HandCard.from_entry(str(id), (hand_data as Dictionary)[id], problem)
			if hand_card == null:
				push_warning("Hand card '%s' skipped in %s: %s" % [id, path, problem[0]])
				continue
			rules.hand[hand_card.id] = hand_card
	var deck_data: Variant = data.get("decks", {})
	if deck_data is Dictionary:
		for deck_name: Variant in deck_data:
			var cards: Array[TileCard] = []
			var entries: Variant = (deck_data as Dictionary)[deck_name]
			if not entries is Array:
				push_warning("Deck '%s' skipped in %s: not a list" % [deck_name, path])
				continue
			for entry: Variant in entries as Array:
				var problem: Array[String] = []
				var tile_card := TileCard.from_entry(entry, problem)
				if tile_card != null and tile_card.effect == TileCard.CARD and not tile_card.card.is_empty() and not rules.hand.has(tile_card.card):
					problem.append("no hand card '%s'" % tile_card.card)
					tile_card = null
				if tile_card == null:
					push_warning("Card skipped in deck '%s' of %s: %s" % [deck_name, path, problem[0]])
					continue
				cards.append(tile_card)
			rules.decks[str(deck_name)] = cards
	for text: Variant in data.get("toll_fails", []):
		if not str(text).strip_edges().is_empty():
			rules.toll_fails.append(str(text).strip_edges())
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
## their companions in all of it (the player when they travel alone)
static func say(text: String, player: Player, rng: RandomNumberGenerator) -> String:
	var companion := player.name
	if not player.companions.is_empty():
		companion = player.companions[rng.randi_range(0, player.companions.size() - 1)].name
	return text.replace(PLAYER_TAG, player.name).replace(COMPANION_TAG, companion)


## Why a toll could not be paid, a different one each time it can
func toll_fail(rng: RandomNumberGenerator) -> String:
	if toll_fails.is_empty():
		return "No le alcanza."
	return toll_fails[rng.randi_range(0, toll_fails.size() - 1)]

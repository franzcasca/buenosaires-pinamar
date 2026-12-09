## The travel diary of one car, for the end of the race (GDD, "Diario de
## viaje"): when and with whom it left, then the milestones of the trip in
## order, each with its km and place, up to the house or where it stayed.
## Plain rolls with nothing to tell are left out.
class_name TravelDiary
extends RefCounted

## Said where the car found the ghost road
const GHOST_FOUND := "Al costado de la ruta encontró un camino de tierra que antes no estaba."
## Said where the car came out of the ghost road
const GHOST_OUT := "Salió del camino de tierra, que ya no aparece en ningún mapa. Las fotos de ese tramo salieron todas borrosas, corridas, y no se entiende nada."


## The lines of the diary of player who
static func lines(race: Match, who: int, starts: Array[StartPlace] = []) -> Array[String]:
	var player := race.players[who]
	var said: Array[String] = [departure_text(race, player, starts)]
	for turn in race.history:
		if turn.player != who and turn.by != who:
			continue
		# Up to the fork every board has the same tiles, so before it the
		# car's board now tells every place it went through; after it, the
		# board of the route it was on (the ghost road may cross over)
		var board: Board = race.boards.get(turn.route_id, race.players[turn.player].board)
		said.append_array(turn_lines(race, who, turn, board))
	if not player.arrived():
		var left := player.tiles_left()
		said.append("%s: se quedó a %d %s de la casa." % [place_text(player.board, player.tile), left, "casillero" if left == 1 else "casilleros"])
	var bet := bet_text(race, who)
	if not bet.is_empty():
		said.append(bet)
	return said


## The bet of player who at the departure and whether it came true, like
## "Apostó que llegaba primero Beto: acertó."; empty without a bet
static func bet_text(race: Match, who: int) -> String:
	var bet := race.players[who].bet
	if bet < 0 or bet >= race.players.size():
		return ""
	var text := "Apostó que llegaba primero su auto" if bet == who else "Apostó que llegaba primero %s" % race.players[bet].name
	if race.winners.is_empty():
		return text + "."
	return text + (": acertó." if bet in race.winners else ": no acertó.")


## When, from where and with whom the car left, and how the plan went, like
## "Salió de Martínez el sábado 6 a las 14 h con Ana y Beto. Tráfico
## cargado."
static func departure_text(race: Match, player: Player, starts: Array[StartPlace] = []) -> String:
	var text := "Salió"
	var start := StartPlace.find(starts, player.start_id)
	if start != null:
		text += " de %s" % start.name
	var departure := player.departure
	if departure != null and race.departures != null:
		text += " el %s a las %d h" % [race.departures.day_text(departure.day), departure.hour]
	var names: Array[String] = []
	for companion in player.companions:
		names.append(companion.name)
	text += (" con %s." % GameView.and_list(names)) if not names.is_empty() else ", sin acompañantes."
	if departure == null or race.departures == null:
		return text
	if not departure.on_time():
		text += " Iba a salir el %s a las %d h." % [race.departures.day_text(departure.planned_day), departure.planned_hour]
		for card in [departure.day_card, departure.hour_card]:
			if card != null and card.shift != 0 and not card.text.is_empty():
				text += " " + card.text
	return "%s Tráfico %s." % [text, race.departures.level_name(departure.level)]


## The lines of one turn in the diary of player who, on the board their
## car rode then, one per place; none when nothing worth telling happened
static func turn_lines(race: Match, who: int, turn: MatchTurn, board: Board) -> Array[String]:
	var at := place_text(board, turn.from_tile)
	var said: Array[String] = []
	if not turn.route_picked.is_empty():
		var route: Board = race.boards.get(turn.route_picked)
		said.append("%s: siguió por la %s." % [at, route.route.name if route != null else turn.route_picked])
		return said
	if turn.played != null:
		said.append(_played_text(race, who, turn, board))
		return said
	if turn.stuck_at_toll():
		var why := (" " + turn.toll_fail) if not turn.toll_fail.is_empty() else ""
		said.append("%s: sacó %d y pedía %d.%s No pasó." % [at, turn.toll_roll, turn.toll_pay, why])
		return said
	if turn.toll_card != null:
		said.append("%s: pasó con la %s." % [at, _lower_first(turn.toll_card.name)])
	elif turn.toll_pay > 0:
		said.append("%s: pasó con un %d." % [at, turn.toll_roll])
	if turn.path.is_empty():
		return said
	if turn.ghost_step > 0:
		said.append(_ghost_line(race, turn, board))
		return said
	var stop := turn.path[-1]
	var what: Array[String] = []
	if board.tiles[stop].type == BoardTile.MANDATORY_STOP:
		what.append("Parada obligatoria.")
	var card := _card_text(turn)
	if not card.is_empty():
		what.append(card)
	if turn.ghost_found:
		what.append(GHOST_FOUND)
	if not what.is_empty():
		said.append("%s: %s" % [place_text(board, stop), " ".join(what)])
	if turn.traffic_to != turn.traffic_from:
		said.append("%s: %s" % [place_text(board, traffic_tile(turn, board)), traffic_news(race, turn)])
	if turn.won:
		said.append("%s: ¡llegó a la casa, en la ronda %d!" % [place_text(board, turn.last_tile()), turn.at_round])
	return said


## What a stop that rolled the traffic again did to it this turn, like "El
## tráfico se largó: ahora liviano."; empty when no stop did
static func traffic_news(race: Match, turn: MatchTurn) -> String:
	if turn.traffic_to.is_empty():
		return ""
	var now := race.departures.level_name(turn.traffic_to)
	var change := DepartureRules.LEVELS.find(turn.traffic_to) - DepartureRules.LEVELS.find(turn.traffic_from)
	if change < 0:
		return "El tráfico se largó: ahora %s." % now
	if change > 0:
		return "Se cargó el tráfico: ahora %s." % now
	return "El tráfico sigue %s." % now


## Where the traffic of a turn changed: the last stop that rolled it again,
## on its path or the path of its card; or where the car stopped, for a
## card that moved it
static func traffic_tile(turn: MatchTurn, board: Board) -> int:
	var found := turn.path[-1] if not turn.path.is_empty() else turn.from_tile
	for tile in turn.path + turn.card_path:
		if tile < board.size() and board.tiles[tile].resort:
			found = tile
	return found


## A turn on the ghost road: its card, the engine dying, or the way out
static func _ghost_line(race: Match, turn: MatchTurn, board: Board) -> String:
	if race.ghost != null and turn.ghost_step > race.ghost.tiles:
		var out: Board = race.boards.get(race.ghost.exit_route, board)
		return "%s: %s" % [place_text(out, turn.path[-1]), GHOST_OUT]
	var said := "Camino de tierra, en la niebla: %s" % _card_text(turn)
	if turn.engine_off:
		said += " El motor se apagó solo y tardó un turno en arrancar."
	return said.strip_edges()


## Where a tile is, like "km 128, Magdalena" or "km 37" without a name
static func place_text(board: Board, tile_index: int) -> String:
	var tile := board.tiles[clampi(tile_index, 0, board.size() - 1)]
	var km := "km %d" % roundi(tile.km)
	return "%s, %s" % [km, tile.name] if not tile.name.is_empty() else km


## A hand card in the diary of player who: one they played, on their car or
## on another, or one played on their car
static func _played_text(race: Match, who: int, turn: MatchTurn, board: Board) -> String:
	var name := turn.played.name
	var at := place_text(board, turn.from_tile)
	if turn.pit_stop:
		return "%s: parada técnica (%s). Se fueron las ganas." % [at, name]
	var effect := _played_effect(turn, board)
	if turn.by == who and turn.player == who:
		return ("%s: jugó %s. %s" % [at, name, effect]).strip_edges()
	if turn.by == who:
		return "Le jugó %s a %s." % [name, race.players[turn.player].name]
	return ("%s: %s le jugó %s. %s" % [at, race.players[turn.by].name, name, effect]).strip_edges()


## What a hand card did to the car it was played on, in a short line
static func _played_effect(turn: MatchTurn, board: Board) -> String:
	match turn.played.effect:
		HandCard.MOVE:
			if turn.path.is_empty():
				return "No se movió."
			return ("Avanzó %d." if turn.played.value > 0 else "Volvió %d.") % turn.path.size()
		HandCard.LOSE_TURN:
			if turn.guarded != null:
				return "%s: no perdió el turno." % turn.guarded.name
			return "Perdió un turno."
		HandCard.TO_STOP:
			var stop := place_text(board, turn.path[-1] if not turn.path.is_empty() else turn.from_tile)
			var card := _card_text(turn)
			return ("Fue a parar a %s. %s" % [stop, card]).strip_edges()
		HandCard.GIVE_URGE:
			return "Le agarraron ganas de hacer pis." if turn.urged != null else ""
	return ""


## The card drawn in a turn, as it was read, with what its text does not
## say; and the second card, at the bathroom
static func _card_text(turn: MatchTurn) -> String:
	if turn.card == null:
		return ""
	var text := _one_card(turn)
	if turn.extra != null and turn.extra.card != null:
		text += " En el baño: %s" % _one_card(turn.extra)
	return text


## One card with its prompt first, when it has one
static func _one_card(turn: MatchTurn) -> String:
	return ("%s %s %s" % [turn.card_prompt, turn.card_text, _unsaid(turn)]).strip_edges().replace("  ", " ")


## What a card did that its own text does not tell: the hand card it gave,
## who got the urge to pee, the card that saved the lost turn, the urge
## gone. Moves, lost turns and rolling again are in the text already.
static func _unsaid(turn: MatchTurn) -> String:
	var effect := turn.card.effect
	if effect == TileCard.CARD or effect == TileCard.URGE or (effect == TileCard.LOSE_TURN and turn.guarded != null):
		return GameView.card_effect_text(turn)
	return "Se fueron las ganas de hacer pis." if turn.relieved else ""


static func _lower_first(text: String) -> String:
	return text.left(1).to_lower() + text.substr(1)

## The departure and its traffic (GDD, "Salida y tráfico"): the generic
## month, the cards of the day and hour rolls, which traffic each day and hour
## finds and how it changes the die in each region. The cards come from
## content/salidas.csv (one in content/private replaces it), the rest from
## content/salidas.json.
class_name DepartureRules
extends RefCounted

## Rules file
const PATH := "res://content/salidas.json"
## Cards file: tirada (día or hora), texto, corre, peso
const CARD_FILE := "salidas.csv"
## Folders the cards file is read from; a later one replaces an earlier one
const DIRS: Array[String] = ["res://content", "res://content/private"]
## Words of 'tirada' for the day roll
const DAY_WORDS: Array[String] = ["día", "dia"]
## Words of 'tirada' for the hour roll
const HOUR_WORDS: Array[String] = ["hora"]
## Traffic levels, from best to worst
const LIGHT := "light"
const NORMAL := "normal"
const HEAVY := "heavy"
const JAMMED := "jammed"
const LEVELS: Array[String] = [LIGHT, NORMAL, HEAVY, JAMMED]

## Name of the month
var month_name := "diciembre"
## Days in the month
var days := 31
## Weekday of the 1st, 0 is Monday
var first_weekday := 0
## Weekday names, from Monday
var weekdays: Array[String] = []
## Kind of each weekday, from Monday
var weekday_kinds: Array[String] = []
## Days with their own kind: day to kind
var special_kinds: Dictionary[int, String] = {}
## Days with their own kind: day to name, like "Navidad"
var special_names: Dictionary[int, String] = {}
## Cards of the day roll
var day_cards: Array[DepartureCard] = []
## Cards of the hour roll
var hour_cards: Array[DepartureCard] = []
## Traffic rules in order, each {level, days, from, to}; the first that fits wins
var traffic_rules: Array[Dictionary] = []
## Level to its name, like "cargado"
var level_names: Dictionary[String, String] = {}
## Level to its change to the die
var level_die: Dictionary[String, int] = {}
## Level to the regions where it acts
var level_regions: Dictionary[String, Array] = {}
## Route id to the regions where its traffic is one level lighter
var lighter: Dictionary[String, Array] = {}
## Weights of a resort: one level lighter, the same, one level heavier
var resort_weights: Array[float] = [0.3, 0.5, 0.2]


## Reads the rules file and the cards file. A wrong card or rule is
## warned about and skipped.
static func load_rules(path: String = PATH, card_dirs: Array[String] = DIRS) -> DepartureRules:
	var rules := DepartureRules.new()
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		push_warning("Can't read %s: no departures" % path)
		return rules
	var data := parsed as Dictionary
	var month: Variant = data.get("month", {})
	if month is Dictionary:
		var m := month as Dictionary
		rules.month_name = str(m.get("name", rules.month_name))
		rules.days = maxi(int(m.get("days", rules.days)), 1)
		rules.first_weekday = posmod(int(m.get("first_weekday", 0)), 7)
		for name: Variant in m.get("weekdays", []):
			rules.weekdays.append(str(name))
		for kind: Variant in m.get("weekday_kinds", []):
			rules.weekday_kinds.append(str(kind))
		for entry: Variant in m.get("special", []):
			if entry is Dictionary and (entry as Dictionary).has("day"):
				var day := int((entry as Dictionary)["day"])
				rules.special_kinds[day] = str((entry as Dictionary).get("kind", ""))
				rules.special_names[day] = str((entry as Dictionary).get("name", ""))
	rules._read_cards(CsvTable.load_last(card_dirs, CARD_FILE))
	for entry: Variant in data.get("traffic", []):
		if entry is Dictionary and str((entry as Dictionary).get("level", "")) in LEVELS:
			rules.traffic_rules.append(entry as Dictionary)
		else:
			push_warning("Wrong traffic rule in %s: %s" % [path, entry])
	var levels: Variant = data.get("levels", {})
	if levels is Dictionary:
		for level: Variant in levels:
			var entry: Variant = (levels as Dictionary)[level]
			if str(level) in LEVELS and entry is Dictionary:
				rules.level_names[str(level)] = str((entry as Dictionary).get("name", level))
				rules.level_die[str(level)] = int((entry as Dictionary).get("die", 0))
				rules.level_regions[str(level)] = _ints((entry as Dictionary).get("regions", []))
	var resort_data: Variant = data.get("resort", {})
	if resort_data is Dictionary:
		var r := resort_data as Dictionary
		rules.resort_weights.clear()
		for key: String in ["lighter", "same", "heavier"]:
			rules.resort_weights.append(maxf(float(r.get(key, 0.0)), 0.0))
	for entry: Variant in data.get("lighter", []):
		if entry is Dictionary:
			rules.lighter[str((entry as Dictionary).get("route", ""))] = _ints((entry as Dictionary).get("regions", []))
	return rules


## Weekday of a day of the month, 0 is Monday
func weekday(day: int) -> int:
	return posmod(first_weekday + day - 1, 7)


## Kind of a day: its special kind, or the kind of its weekday
func day_kind(day: int) -> String:
	if special_kinds.has(day):
		return special_kinds[day]
	var w := weekday(day)
	return weekday_kinds[w] if w < weekday_kinds.size() else ""


## A day as the players read it, like "lunes 8 (feriado)"
func day_text(day: int) -> String:
	var w := weekday(day)
	var text := "%s %d" % [weekdays[w] if w < weekdays.size() else "", day]
	if special_names.has(day) and not special_names[day].is_empty():
		text += " (%s)" % special_names[day]
	return text.strip_edges()


## Traffic found leaving on this day at this hour
func traffic(day: int, hour: int) -> String:
	var kind := day_kind(day)
	for rule in traffic_rules:
		var kinds: Variant = rule.get("days", [])
		if kinds is Array and kind in (kinds as Array) \
				and hour >= int(rule.get("from", 0)) and hour < int(rule.get("to", 24)):
			return str(rule["level"])
	return NORMAL


## Name of a level, like "cargado"
func level_name(level: String) -> String:
	return level_names.get(level, level)


## Change to the die of someone with this traffic, on this route, in this region
func die_change(level: String, route_id: String, region: int) -> int:
	if lighter.has(route_id) and region in lighter[route_id]:
		level = LEVELS[maxi(LEVELS.find(level) - 1, 0)]
	if not level_regions.has(level) or not region in level_regions[level]:
		return 0
	return level_die.get(level, 0)


## The level by steps lighter (negative) or heavier (positive), kept
## between light and jammed
func shift(level: String, by: int) -> String:
	var at := maxi(LEVELS.find(level), 0)
	return LEVELS[clampi(at + by, 0, LEVELS.size() - 1)]


## The traffic of someone with this level, rolled again at a stop marked
## "traffic" in the board: one level lighter, the same or one level heavier
func resort(level: String, rng: RandomNumberGenerator) -> String:
	var picked := rng.rand_weighted(PackedFloat32Array(resort_weights))
	return shift(level, picked - 1 if picked >= 0 else 0)


## The departure with these cards: the day moves first (inside the month),
## then the hour, which may cross midnight
func apply(planned_day: int, planned_hour: int, day_card: DepartureCard, hour_card: DepartureCard) -> Departure:
	var departure := Departure.new()
	departure.planned_day = planned_day
	departure.planned_hour = planned_hour
	departure.day_card = day_card
	departure.hour_card = hour_card
	var day := clampi(planned_day + (day_card.shift if day_card != null else 0), 1, days)
	var hour := planned_hour + (hour_card.shift if hour_card != null else 0)
	day = clampi(day + floori(hour / 24.0), 1, days)
	departure.day = day
	departure.hour = posmod(hour, 24)
	departure.level = traffic(departure.day, departure.hour)
	return departure


## Rolls the day card, then the hour card, for this plan
func roll(rng: RandomNumberGenerator, planned_day: int, planned_hour: int) -> Departure:
	return apply(planned_day, planned_hour, _pick(rng, day_cards), _pick(rng, hour_cards))


static func _pick(rng: RandomNumberGenerator, cards: Array[DepartureCard]) -> DepartureCard:
	if cards.is_empty():
		return null
	var weights := PackedFloat32Array()
	for card in cards:
		weights.append(card.weight)
	var picked := rng.rand_weighted(weights)
	return cards[picked] if picked >= 0 else cards[0]


## Adds the cards of the table to the day and hour rolls
func _read_cards(table: CsvTable) -> void:
	for index in table.rows.size():
		var row_roll := CsvTable.to_word(str(table.rows[index].get("tirada", "")))
		var problem: Array[String] = []
		var card := DepartureCard.from_row(table.rows[index], problem)
		if problem.is_empty() and not row_roll in DAY_WORDS and not row_roll in HOUR_WORDS:
			problem.append("'tirada' must be día or hora")
		if not problem.is_empty():
			push_warning("Departure card skipped (%s): %s" % [table.place(index), problem[0]])
		elif row_roll in DAY_WORDS:
			day_cards.append(card)
		else:
			hour_cards.append(card)


static func _ints(values: Variant) -> Array[int]:
	var result: Array[int] = []
	if values is Array:
		for value: Variant in values:
			result.append(int(value))
	return result

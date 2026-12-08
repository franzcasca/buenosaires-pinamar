## The hidden catch-up of the die (GDD, "Remontada"): the die still shows 1
## to 6, but the leader rolls low a bit more often and whoever is far behind
## rolls high. Distance is the part of the trip still to go, counted in tiles
## of the shortest board in the race, so both routes compare from the start.
## The numbers come from content/reglas.json.
class_name CatchUp
extends RefCounted

## Rules file
const RULES_PATH := "res://content/reglas.json"
## Steepest weight slope: keeps every face's chance above zero
const MAX_SLOPE := 0.38

## Multiplies the whole effect: 0 turns it off, 1 is normal
var strength := 1.0
## Leader's average roll at a full lead
var leader_mean := 3.2
## Tiles ahead of the second for the leader's full effect
var leader_full_lead := 4.0
## Average roll of someone far behind
var trailing_mean := 3.9
## Tiles behind the leader where the help starts
var trailing_start_gap := 2.0
## Tiles behind the leader for the full help
var trailing_full_gap := 8.0
## How much the tilt changes the weight of good and bad cards: at a full
## tilt a good card weighs 1 + cards for the player far behind and 1 - cards
## for the leader (the other way round for bad cards)
var cards := 0.6


## Reads the rules file; missing values keep their defaults
static func load_rules(path: String = RULES_PATH) -> CatchUp:
	var catch_up := CatchUp.new()
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary or not (data as Dictionary).get("catch_up") is Dictionary:
		push_warning("No 'catch_up' in %s: using the defaults" % path)
		return catch_up
	var values := (data as Dictionary)["catch_up"] as Dictionary
	catch_up.strength = maxf(float(values.get("strength", catch_up.strength)), 0.0)
	catch_up.leader_mean = float(values.get("leader_mean", catch_up.leader_mean))
	catch_up.leader_full_lead = maxf(float(values.get("leader_full_lead", catch_up.leader_full_lead)), 1.0)
	catch_up.trailing_mean = float(values.get("trailing_mean", catch_up.trailing_mean))
	catch_up.trailing_start_gap = maxf(float(values.get("trailing_start_gap", catch_up.trailing_start_gap)), 0.0)
	catch_up.trailing_full_gap = maxf(float(values.get("trailing_full_gap", catch_up.trailing_full_gap)), catch_up.trailing_start_gap + 1.0)
	catch_up.cards = clampf(float(values.get("cards", catch_up.cards)), 0.0, 0.9)
	return catch_up


## How much one player's die is tilted, from -1 (full leader) to 1 (far
## behind), given how many tiles every player has left. 0 with one player.
func tilt(player: int, tiles_left: Array[float]) -> float:
	if tiles_left.size() < 2 or strength <= 0.0:
		return 0.0
	var mine := tiles_left[player]
	var best_other := INF
	for i in tiles_left.size():
		if i != player:
			best_other = minf(best_other, tiles_left[i])
	if mine <= best_other:
		# Leader, or tied for the lead: the lead over the second counts
		return -clampf((best_other - mine) / leader_full_lead, 0.0, 1.0)
	var gap := mine - best_other
	return clampf((gap - trailing_start_gap) / (trailing_full_gap - trailing_start_gap), 0.0, 1.0)


## Average roll at this tilt
func mean(p_tilt: float) -> float:
	var shift := (3.5 - leader_mean) if p_tilt < 0.0 else (trailing_mean - 3.5)
	return 3.5 + p_tilt * shift * strength


## Chance weights of the faces 1 to 6 at this tilt: a straight slope that
## gives the average of mean()
func weights(p_tilt: float) -> PackedFloat32Array:
	# With w(k) = 1 + s (k - 3.5), the average is 3.5 + s * 35 / 12
	var slope := clampf((mean(p_tilt) - 3.5) * 12.0 / 35.0, -MAX_SLOPE, MAX_SLOPE)
	var result := PackedFloat32Array()
	for face in range(1, 7):
		result.append(1.0 + slope * (face - 3.5))
	return result


## What the weight of a card of this kind (TileCard.KINDS) is multiplied by
## at this tilt: good cards weigh more behind, bad ones more for the leader
func kind_weight(kind: String, p_tilt: float) -> float:
	var shift := p_tilt * cards * strength
	match kind:
		TileCard.GOOD:
			return maxf(1.0 + shift, 0.05)
		TileCard.BAD:
			return maxf(1.0 - shift, 0.05)
	return 1.0


## Rolls the die at this tilt
func roll(rng: RandomNumberGenerator, p_tilt: float) -> int:
	return rng.rand_weighted(weights(p_tilt)) + 1

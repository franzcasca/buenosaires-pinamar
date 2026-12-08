extends GdUnitTestSuite

const ROLLS := 20000


func _average(catch_up: CatchUp, tilt: float, seed_value: int) -> float:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var total := 0
	for _i in ROLLS:
		total += catch_up.roll(rng, tilt)
	return float(total) / ROLLS


func test_rules_load_from_content() -> void:
	var catch_up := CatchUp.load_rules()
	assert_float(catch_up.strength).is_equal(1.0)
	assert_float(catch_up.leader_mean).is_equal(3.2)
	assert_float(catch_up.trailing_mean).is_equal(3.9)


func test_nobody_leads_at_the_start() -> void:
	var catch_up := CatchUp.new()
	var left: Array[float] = [39.0, 39.0, 39.0]
	for i in left.size():
		assert_float(catch_up.tilt(i, left)).is_equal(0.0)


func test_one_player_has_a_plain_die() -> void:
	var left: Array[float] = [10.0]
	assert_float(CatchUp.new().tilt(0, left)).is_equal(0.0)


func test_tilt_grows_with_the_distance() -> void:
	var catch_up := CatchUp.new()
	var left: Array[float] = [10.0, 12.0, 15.0, 30.0]
	assert_float(catch_up.tilt(0, left)).is_equal(-0.5)
	assert_float(catch_up.tilt(1, left)).is_equal(0.0)
	assert_float(catch_up.tilt(2, left)).is_equal_approx(0.5, 0.001)
	assert_float(catch_up.tilt(3, left)).is_equal(1.0)


func test_strength_zero_turns_it_off() -> void:
	var catch_up := CatchUp.new()
	catch_up.strength = 0.0
	var left: Array[float] = [1.0, 30.0]
	assert_float(catch_up.tilt(0, left)).is_equal(0.0)
	assert_float(catch_up.tilt(1, left)).is_equal(0.0)


func test_weights_give_the_wanted_averages() -> void:
	var catch_up := CatchUp.new()
	for tilt: float in [-1.0, 0.0, 1.0]:
		var weights := catch_up.weights(tilt)
		var total := 0.0
		var sum := 0.0
		for face in 6:
			assert_float(weights[face]).is_greater(0.0)
			total += weights[face]
			sum += weights[face] * (face + 1)
		assert_float(sum / total).is_equal_approx(catch_up.mean(tilt), 0.001)
	assert_float(catch_up.mean(-1.0)).is_equal_approx(3.2, 0.001)
	assert_float(catch_up.mean(1.0)).is_equal_approx(3.9, 0.001)


func test_seeded_rolls_favor_the_ones_behind() -> void:
	var catch_up := CatchUp.new()
	var leader := _average(catch_up, -1.0, 7)
	var even := _average(catch_up, 0.0, 7)
	var behind := _average(catch_up, 1.0, 7)
	assert_float(leader).is_between(3.1, 3.3)
	assert_float(even).is_between(3.4, 3.6)
	assert_float(behind).is_between(3.8, 4.0)


func test_every_face_still_comes_up() -> void:
	var catch_up := CatchUp.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for tilt: float in [-1.0, 1.0]:
		var seen: Dictionary[int, bool] = {}
		for _i in 500:
			seen[catch_up.roll(rng, tilt)] = true
		assert_int(seen.size()).is_equal(6)

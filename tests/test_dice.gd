extends RefCounted
## The tests of R1 to R10 in hub/specs/dice-and-boosts.md. Of R6, only what Dice
## reports about paying. Numbers are written out, and never read from Balance.

const FindSeed := preload("res://tests/find_seed.gd")
const TOLERANCE := 0.000001
const ROLLS := 10000

var _wrong := PackedStringArray()


# --- R1 ---

func test_r1_pool() -> String:
	# Trait value, modifiers, boosts, dice.
	for row in [
		[3, [], 0, 3],
		[3, [1, -1, 2], 0, 5],
		[3, [1], 2, 6],
		[2, [-1], 0, 1],
		[1, [-1], 0, 1],
		[1, [-3], 0, 1],
		[1, [-3, 1], 0, 1],
		[1, [-3], 2, 3],
	]:
		var modifiers := []
		for amount in row[1]:
			modifiers.append({"source": "test", "amount": amount})
		var made := Dice.preview({"trait_id": "charisma", "base": row[0],
				"modifiers": modifiers, "difficulty": 1, "held": 2})
		_same("dice of %s" % [row], made["options"][row[2]]["dice"], row[3])
		_same("faces of %s" % [row], Dice.roll(made, row[2], _rng(1))["dice"].size(), row[3])
		# The opponent's pool is built in the same way, without boosts.
		var opposed := Dice.preview({"base": 4, "opponent":
				{"trait_id": "foresight", "base": row[0], "modifiers": modifiers}})
		_same("opponent of %s" % [row], opposed["opponent_dice"], row[3] - row[2])
	return _result()


# --- R2 and R3 ---

func test_r2_ordinary() -> String:
	# Dice, difficulty, successes, success.
	for row in [
		[[4, 5, 6], 3, 3, true],
		[[1, 2, 3], 1, 0, false],
		[[3, 4, 6], 2, 2, true],
		[[3, 4, 2], 2, 1, false],
		[[6, 6], 3, 2, false],
		[[1], 0, 0, true],
	]:
		var result := Dice.resolve(_ordinary("charisma", row[0].size(), row[1]), 0, row[0], [])
		_same("successes of %s" % [row], result["successes"], row[2])
		_same("success of %s" % [row], result["success"], row[3])
		_same("difficulty of %s" % [row], result["difficulty"], row[1])
	return _result()


func test_r3_opposed() -> String:
	# Roller, opponent, successes of each, success.
	for row in [
		[[4, 5, 1], [6, 2, 1, 1], 2, 1, true],
		[[4, 5, 1], [6, 4, 1, 1], 2, 2, true],
		[[4, 1, 1], [6, 4, 1, 1], 1, 2, false],
		[[1, 2, 3], [1, 1, 2, 3], 0, 0, true],
		[[1, 2, 3], [4, 1, 2, 3], 0, 1, false],
	]:
		# Once with the player as the roller, and once with a rival.
		for request in [
			{"trait_id": "charisma", "base": 3, "opponent": {"base": 4}},
			{"base": 3, "opponent": {"trait_id": "foresight", "base": 4}},
		]:
			var result := Dice.resolve(Dice.preview(request), 0, row[0], row[1])
			_same("successes of %s" % [row], result["successes"], row[2])
			_same("difficulty of %s" % [row], result["difficulty"], row[3])
			_same("success of %s" % [row], result["success"], row[4])
	return _result()


# --- R4 and R5 ---

func test_r4_background() -> String:
	var backgrounds := {"charisma": "allies", "magery": "aether",
			"potence": "resources", "foresight": "apprenti"}
	for trait_id in backgrounds:
		var made := Dice.preview({"trait_id": trait_id, "base": 3, "difficulty": 2, "held": 5})
		_same("background of " + trait_id, made["boost_background"], backgrounds[trait_id])
		_same("boosts of " + trait_id, made["boosts_available"], 2)
	var rival := Dice.preview({"base": 4, "difficulty": 2, "held": 5})
	_same("background of a rival", rival["boost_background"], "")
	_same("boosts of a rival", rival["boosts_available"], 0)
	_same("reason of a rival", rival["boost_blocked"], "not_allowed")
	return _result()


func test_r5_available() -> String:
	# Trait, held, busy, price, limit given (-1 for none), available, reason.
	for row in [
		["charisma", 5, 0, {}, -1, 2, ""],
		["charisma", 1, 0, {}, -1, 1, ""],
		["magery", 5, 0, {"aether": 1}, 3, 3, ""],
		["magery", 3, 0, {"aether": 1}, 3, 2, ""],
		["charisma", 7, 0, {}, 5, 5, ""],
		["charisma", 4, 0, {}, 5, 4, ""],
		["charisma", 1, 0, {"resources": 1}, -1, 1, ""],
		["potence", 0, 0, {}, -1, 0, "none_held"],
		["magery", 1, 0, {"aether": 1}, -1, 0, "needed_for_price"],
		["foresight", 3, 1, {}, -1, 2, ""],
		["foresight", 3, 2, {}, -1, 1, ""],
		["foresight", 2, 2, {}, -1, 0, "all_busy"],
		["charisma", 5, 0, {}, 0, 0, "not_allowed"],
		# Not in the spec's table: the first reason that is true is given, and a
		# price that cannot be paid leaves 0.
		["potence", 0, 0, {"resources": 1}, 0, 0, "not_allowed"],
		["foresight", 0, 0, {"apprenti": 1}, -1, 0, "none_held"],
		["foresight", 2, 2, {"apprenti": 1}, -1, 0, "all_busy"],
		["magery", 1, 0, {"aether": 3}, -1, 0, "needed_for_price"],
	]:
		var request := {"trait_id": row[0], "base": 3, "difficulty": 2,
				"held": row[1], "busy": row[2], "price": row[3]}
		if row[4] >= 0:
			request["boost_limit"] = row[4]
		var made := Dice.preview(request)
		_same("available of %s" % [row], made["boosts_available"], row[5])
		_same("reason of %s" % [row], made["boost_blocked"], row[6])
		_same("limit of %s" % [row], made["boost_limit"], row[4] if row[4] >= 0 else 2)
		_same("options of %s" % [row], made["options"].size(), row[5] + 1)
	return _result()


# --- R6: what Dice reports ---

func test_r6_reports_what_to_pay() -> String:
	# Trait, held, busy, price, boosts, spent, made busy.
	for row in [
		["magery", 3, 0, {"aether": 1}, 2, 2, 0],
		["charisma", 2, 0, {}, 0, 0, 0],
		["potence", 3, 0, {}, 1, 1, 0],
		["foresight", 3, 1, {}, 2, 0, 2],
		["magery", 10, 0, {"aether": 1}, 2, 2, 0],
	]:
		var made := Dice.preview({"trait_id": row[0], "base": 3, "difficulty": 2,
				"held": row[1], "busy": row[2], "price": row[3]})
		for face in [1, 6]:
			var faces := []
			faces.resize(3 + row[4])
			faces.fill(face)
			var result := Dice.resolve(made, row[4], faces, [])
			_same("success of %s" % [row], result["success"], face == 6)
			_same("spent of %s" % [row], result["spent"], row[5])
			_same("made_busy of %s" % [row], result["made_busy"], row[6])
	return _result()


func test_r6_refuses_boosts_that_are_not_available() -> String:
	var made := Dice.preview({"trait_id": "charisma", "base": 3, "difficulty": 2, "held": 1})
	var rng := _rng(1)
	var state := rng.state
	for boosts in [2, -1]:
		_same("roll with %d boosts" % boosts, Dice.roll(made, boosts, rng), {})
	_same("state", rng.state, state)
	_same("resolve with 2 boosts", Dice.resolve(made, 2, [4, 4, 4, 4, 4], []), {})
	_same("resolve with -1 boosts", Dice.resolve(made, -1, [4, 4], []), {})
	return _result()


# --- R7 ---

func test_r7_ordinary_chances() -> String:
	# Dice, difficulty, chance, shown.
	for row in [
		[2, 2, 1.0 / 4, "25%"],
		[3, 2, 4.0 / 8, "50%"],
		[3, 3, 1.0 / 8, "13%"],
		[4, 2, 11.0 / 16, "69%"],
		[5, 2, 26.0 / 32, "81%"],
		[5, 3, 16.0 / 32, "50%"],
		[8, 4, 163.0 / 256, "64%"],
		[8, 5, 93.0 / 256, "36%"],
		[3, 5, 0.0, "0%"],
		[3, 0, 1.0, "100%"],
	]:
		_near("chance of %s" % [row], Dice.chance(row[0], row[1]), row[2])
		_same("text of %s" % [row], Dice.percent_text(Dice.chance(row[0], row[1])), row[3])
	return _result()


func test_r7_opposed_chances() -> String:
	# Roller, opponent, chance, shown.
	for row in [
		[2, 4, 22.0 / 64, "34%"],
		[3, 4, 64.0 / 128, "50%"],
		[4, 4, 163.0 / 256, "64%"],
		[5, 4, 382.0 / 512, "75%"],
		[4, 5, 256.0 / 512, "50%"],
	]:
		_near("chance of %s" % [row], Dice.opposed_chance(row[0], row[1]), row[2])
		_same("text of %s" % [row], Dice.percent_text(Dice.opposed_chance(row[0], row[1])), row[3])
	return _result()


func test_r7_backlash_chances() -> String:
	# Dice, chance.
	for row in [
		[1, 0.0],
		[2, 1.0 / 36],
		[3, 2.0 / 27],
		[4, 19.0 / 144],
		[5, 763.0 / 3888],
		[8, 663991.0 / 1679616],
	]:
		_near("backlash of %s" % [row], Dice.backlash_chance(row[0]), row[1])
	_same("backlash of 1 die is exactly 0", Dice.backlash_chance(1), 0.0)
	return _result()


func test_r7_opposed_shortcut() -> String:
	for n in range(1, 11):
		for m in range(1, 11):
			_near("%d against %d" % [n, m], Dice.opposed_chance(n, m), Dice.chance(n + m, m))
	return _result()


## What is worked out beforehand is exactly what would be worked out now, up to the edge.
func test_r7_the_tables_change_no_chance() -> String:
	for dice in range(-1, Dice.TABLE_SIZE + 2):
		for other in range(-1, Dice.TABLE_SIZE + 2):
			var what := " of %d dice and %d" % [dice, other]
			_same("chance" + what, Dice.chance(dice, other),
					Dice._at_least(dice, other, Dice._success_share()))
			_same("opposed chance" + what, Dice.opposed_chance(dice, other),
					Dice._opposed(dice, other))
	return _result()


func test_r7_thirty_dice() -> String:
	# Out of 2^30 = 1073741824. C(30, 15) = 155117520.
	_near("30 dice, difficulty 30", Dice.chance(30, 30) * 1073741824.0, 1.0)
	_near("30 dice, difficulty 1", (1.0 - Dice.chance(30, 1)) * 1073741824.0, 1.0)
	_near("30 dice, difficulty 15", Dice.chance(30, 15),
			(1073741824.0 + 155117520.0) / 2.0 / 1073741824.0)
	_near("15 against 15", Dice.opposed_chance(15, 15), Dice.chance(30, 15))
	_near("backlash of 30", Dice.backlash_chance(30),
			1.0 - pow(5.0 / 6, 30) - 30 * (1.0 / 6) * pow(5.0 / 6, 29))
	return _result()


func test_r7_ten_thousand_rolls() -> String:
	# Request, field counted, lowest, highest.
	for row in [
		[{"trait_id": "charisma", "base": 3, "difficulty": 2}, "success", 4800, 5200],
		[{"trait_id": "charisma", "base": 5, "difficulty": 2}, "success", 7925, 8325],
		[{"trait_id": "charisma", "base": 8, "difficulty": 4}, "success", 6168, 6567],
		[{"trait_id": "charisma", "base": 8, "difficulty": 5}, "success", 3433, 3832],
		[{"trait_id": "charisma", "base": 3, "opponent": {"base": 4}}, "success", 4800, 5200],
		[{"trait_id": "charisma", "base": 5, "opponent": {"base": 4}}, "success", 7261, 7660],
		[{"trait_id": "magery", "base": 4, "difficulty": 2}, "backlash", 1120, 1519],
	]:
		var made := Dice.preview(row[0])
		var rng := _rng(1)
		var count := 0
		for i in range(ROLLS):
			if Dice.roll(made, 0, rng)[row[1]]:
				count += 1
		if count < row[2] or count > row[3]:
			_wrong.append("%s: %d is not in the range" % [row, count])
	return _result()


# --- R8 ---

func test_r8_preview() -> String:
	var request := {
		"trait_id": "charisma", "base": 3, "difficulty": 3, "held": 2,
		"modifiers": [{"source": "stance:aggressive", "amount": -1},
				{"source": "arena:roth", "amount": 0}],
		"price": {"resources": 1},
		"on_success": {"invest": 4, "allies": 1},
		"on_failure": {"prestige": -1},
	}
	var made := Dice.preview(request)
	_same("whole preview", made, {
		"kind": "ordinary",
		"trait_id": "charisma",
		"parts": [{"source": "charisma", "amount": 3},
				{"source": "stance:aggressive", "amount": -1}],
		"base_dice": 2,
		"difficulty": 3,
		"boost_background": "allies",
		"boost_limit": 2,
		"boosts_available": 2,
		"boost_blocked": "",
		"options": [
			{"boosts": 0, "dice": 2, "chance": 0.0, "backlash_chance": 0.0},
			{"boosts": 1, "dice": 3, "chance": 0.125, "backlash_chance": 0.0},
			{"boosts": 2, "dice": 4, "chance": 0.3125, "backlash_chance": 0.0},
		],
		"price": {"resources": 1},
		"on_success": {"invest": 4, "allies": 1},
		"on_failure": {"prestige": -1},
	})
	return _result()


func test_r8_minimum() -> String:
	var made := Dice.preview({"trait_id": "charisma", "base": 1, "difficulty": 1,
			"modifiers": [{"source": "stance:studious", "amount": -3}]})
	_same("parts", made["parts"], [{"source": "charisma", "amount": 1},
			{"source": "stance:studious", "amount": -3}, {"source": "minimum", "amount": 3}])
	_same("base_dice", made["base_dice"], 1)
	_same("options", made["options"].size(), 1)
	_near("chance", made["options"][0]["chance"], 0.5)
	_same("boost_blocked", made["boost_blocked"], "none_held")
	return _result()


func test_r8_magery() -> String:
	var made := Dice.preview({"trait_id": "magery", "base": 3, "difficulty": 2, "held": 2})
	_options(made, [0.5, 0.6875, 0.8125], [2.0 / 27, 19.0 / 144, 763.0 / 3888])
	return _result()


func test_r8_opposed() -> String:
	var made := Dice.preview({"trait_id": "charisma", "base": 3, "held": 2,
			"opponent": {"trait_id": "", "base": 4, "modifiers": []}})
	_same("kind", made["kind"], "opposed")
	_same("opponent_dice", made["opponent_dice"], 4)
	_same("opponent_parts", made["opponent_parts"], [{"source": "rival", "amount": 4}])
	_options(made, [0.5, 0.63671875, 0.74609375], [0.0, 0.0, 0.0])
	return _result()


func test_r8_preview_changes_nothing() -> String:
	var request := {
		"trait_id": "foresight", "base": 3, "held": 3, "busy": 1,
		"modifiers": [{"source": "arena:koinon", "amount": 1}],
		"opponent": {"trait_id": "", "base": 1, "modifiers": [{"source": "test", "amount": -3}]},
		"price": {"apprenti": 1}, "on_success": {"allies": 1}, "on_failure": {"prestige": -1},
	}
	var before := request.duplicate(true)
	var rng := _rng(1)
	var state := rng.state
	# The preview is not given a generator, so it could only use the global one.
	seed(1)
	var expected := randi()
	seed(1)
	var made := Dice.preview(request)
	_same("global generator", randi(), expected)
	_same("state", rng.state, state)
	_same("request", request, before)
	# What the preview holds is a copy, so changing it does not reach the caller.
	made["price"]["apprenti"] = 9
	made["on_success"].clear()
	made["on_failure"].clear()
	made["parts"][1]["amount"] = 9
	_same("request after changing the preview", request, before)
	return _result()


func test_r8_written_chances() -> String:
	# Chance, text.
	for row in [
		[0.0, "0%"], [1.0 / 128, "<1%"], [0.01, "1%"], [0.125, "13%"], [0.145, "15%"],
		[0.6875, "69%"], [0.99, "99%"], [255.0 / 256, ">99%"], [1.0, "100%"],
	]:
		_same("text of %s" % row[0], Dice.percent_text(row[0]), row[1])
	return _result()


# --- R9 ---

func test_r9_order_of_the_dice() -> String:
	var made := Dice.preview({"trait_id": "charisma", "base": 3, "opponent": {"base": 4}})
	var rng := _rng(1)
	var result := Dice.roll(made, 0, rng)
	var second := _rng(1)
	var faces := []
	for i in range(7):
		faces.append(second.randi_range(1, 6))
	_same("roller", result["dice"], faces.slice(0, 3))
	_same("opponent", result["opponent_dice"], faces.slice(3))
	_same("state", rng.state, second.state)
	return _result()


func test_r9_boost_dice_come_last() -> String:
	var made := Dice.preview({"trait_id": "charisma", "base": 3, "difficulty": 2, "held": 2})
	var plain := Dice.roll(made, 0, _rng(1))
	var boosted := Dice.roll(made, 2, _rng(1))
	_same("number of faces", boosted["dice"].size(), 5)
	_same("first three faces", boosted["dice"].slice(0, 3), plain["dice"])
	return _result()


func test_r9_every_die_is_drawn() -> String:
	# Dice, difficulty.
	for row in [[1, 3], [3, 0]]:
		var rng := _rng(1)
		var result := Dice.roll(_ordinary("charisma", row[0], row[1]), 0, rng)
		var second := _rng(1)
		_same("faces of %s" % [row], result["dice"], Dice.draw(row[0], second))
		_same("number of faces of %s" % [row], result["dice"].size(), row[0])
		_same("state of %s" % [row], rng.state, second.state)
	return _result()


func test_r9_same_seed_same_results() -> String:
	var runs := [[], []]
	for run in runs:
		var rng := _rng(7)
		for i in range(100):
			run.append(Dice.roll(Dice.preview({"trait_id": "magery", "base": 1 + i % 5,
					"difficulty": i % 4, "held": 2}), i % 3, rng))
			run.append(Dice.roll(Dice.preview({"base": 4,
					"opponent": {"trait_id": "foresight", "base": 1 + i % 3}}), 0, rng))
	_same("second run", runs[1], runs[0])
	return _result()


func test_r9_mistakes() -> String:
	_same("difficulty -1", Dice.preview({"trait_id": "charisma", "base": 3, "difficulty": -1}), {})
	_same("both", Dice.preview({"base": 3, "difficulty": 2, "opponent": {"base": 4}}), {})
	_same("neither", Dice.preview({"trait_id": "charisma", "base": 3}), {})
	_same("2 faces for 3 dice", Dice.resolve(_ordinary("charisma", 3, 2), 0, [4, 5], []), {})
	var opposed := Dice.preview({"base": 3, "opponent": {"base": 4}})
	_same("3 faces for 4 opponent's dice", Dice.resolve(opposed, 0, [4, 5, 6], [4, 5, 6]), {})
	_same("opponent's faces in an ordinary roll",
			Dice.resolve(_ordinary("charisma", 3, 2), 0, [4, 5, 6], [4]), {})
	var rng := _rng(1)
	var state := rng.state
	_same("roll of an empty preview", Dice.roll({}, 0, rng), {})
	_same("state", rng.state, state)
	return _result()


func test_r9_only_the_given_generator() -> String:
	var source := FileAccess.get_file_as_string("res://scripts/sim/dice.gd")
	_same("source was read", source.contains("static func roll("), true)
	for word in ["randi()", "randf()", "randomize", ".shuffle(", ".pick_random(",
			"RandomNumberGenerator.new", ".seed"]:
		_same("dice.gd contains " + word, source.contains(word), false)
	return _result()


func test_r9_find_seed() -> String:
	var made := Dice.preview({"trait_id": "magery", "base": 3, "held": 1,
			"opponent": {"base": 4}})
	for wanted in [{"success": true}, {"success": false}, {"success": true, "backlash": true}]:
		var found: int = FindSeed.find(made, 1, wanted)
		_same("found %s" % wanted, found > 0, true)
		# It is the first such seed, and a real roll with it gives the outcome.
		for seed_value in range(1, found + 1):
			var result := Dice.roll(made, 1, _rng(seed_value))
			var matches := true
			for field in wanted:
				matches = matches and result[field] == wanted[field]
			_same("seed %d for %s" % [seed_value, wanted], matches, seed_value == found)

	var draw_before := func(rng: RandomNumberGenerator) -> void: rng.randi_range(0, 11)
	for success in [true, false]:
		var rng := _rng(FindSeed.find(made, 0, {"success": success}, draw_before))
		rng.randi_range(0, 11)
		_same("after another draw", Dice.roll(made, 0, rng)["success"], success)

	_same("impossible", FindSeed.find(_ordinary("charisma", 1, 2), 0, {"success": true}), 0)
	return _result()


# --- R10 ---

func test_r10_results() -> String:
	# Request, boosts, dice, opponent's dice, expected fields.
	for row in [
		[{"trait_id": "magery", "base": 4, "difficulty": 2}, 0, [1, 1, 5, 6], [],
				{"success": true, "ones": 2, "backlash": true}],
		[{"trait_id": "magery", "base": 3, "difficulty": 2}, 0, [1, 1, 1], [],
				{"success": false, "ones": 3, "backlash": true}],
		[{"trait_id": "magery", "base": 3, "difficulty": 2}, 0, [1, 3, 5], [],
				{"success": false, "ones": 1, "backlash": false}],
		[{"trait_id": "magery", "base": 2, "difficulty": 1, "held": 2}, 2, [1, 4, 1, 2], [],
				{"success": true, "backlash": true, "spent": 2, "made_busy": 0}],
		[{"trait_id": "charisma", "base": 3, "difficulty": 2}, 0, [1, 1, 5], [],
				{"success": false, "ones": 2, "backlash": false}],
		[{"trait_id": "foresight", "base": 2, "difficulty": 2, "held": 1}, 1, [4, 2, 6], [],
				{"success": true, "spent": 0, "made_busy": 1, "chance": 0.5}],
		[{"trait_id": "charisma", "base": 3, "opponent": {"base": 4}}, 0, [4, 5, 2], [1, 1, 6, 2],
				{"success": true, "successes": 2, "difficulty": 1, "ones": 0, "backlash": false}],
		[{"base": 4, "difficulty": 2}, 0, [1, 1, 4, 4], [],
				{"success": true, "ones": 2, "backlash": false}],
	]:
		var result := Dice.resolve(Dice.preview(row[0]), row[1], row[2], row[3])
		for field in row[4]:
			_same("%s of %s" % [field, row], result[field], row[4][field])
	return _result()


func test_r10_every_field() -> String:
	var made := Dice.preview({"trait_id": "foresight", "base": 2, "held": 1,
			"opponent": {"base": 1}})
	_same("whole result", Dice.resolve(made, 1, [4, 1, 6], [5]), {
		"kind": "opposed",
		"trait_id": "foresight",
		"success": true,
		"dice": [4, 1, 6],
		"successes": 2,
		"difficulty": 1,
		"opponent_dice": [5],
		"ones": 1,
		"backlash": false,
		"chance": 0.9375,
		"boosts": 1,
		"boost_background": "apprenti",
		"spent": 0,
		"made_busy": 1,
	})
	return _result()


# --- Helpers ---

func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func _ordinary(trait_id: String, base: int, difficulty: int) -> Dictionary:
	return Dice.preview({"trait_id": trait_id, "base": base, "difficulty": difficulty})


func _options(made: Dictionary, chances: Array, backlash_chances: Array) -> void:
	_same("number of options", made["options"].size(), chances.size())
	for i in range(chances.size()):
		_same("boosts of option %d" % i, made["options"][i]["boosts"], i)
		_near("chance of option %d" % i, made["options"][i]["chance"], chances[i])
		_near("backlash of option %d" % i, made["options"][i]["backlash_chance"], backlash_chances[i])


func _same(what: String, got: Variant, expected: Variant) -> void:
	if got != expected:
		_wrong.append("%s: expected %s, got %s" % [what, expected, got])


func _near(what: String, got: float, expected: float) -> void:
	if absf(got - expected) > TOLERANCE:
		_wrong.append("%s: expected %f, got %f" % [what, expected, got])


## The runner uses one instance for the whole file, so each test starts clean.
func _result() -> String:
	var message := "; ".join(_wrong)
	_wrong.clear()
	return message

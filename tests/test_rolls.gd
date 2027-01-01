extends RefCounted
## Every roll by the player: R6 of hub/specs/dice-and-boosts.md; T1g to T1k of
## season-and-stances.md; B1a to B1j, B2a to B2c, B3a, B4a and B4b of
## scrutiny-and-tribunals.md; Q7 of rules-code.md.

const TRAITS: Array[String] = ["potence", "charisma", "foresight", "magery"]


# --- R6 of dice-and-boosts.md ---

func test_r6_paying_for_boosts() -> String:
	var rows := []
	# The change to F, the trait, the price, the boosts, a face for every die, what is
	# given on a success, and then the numbers expected.
	for row: Array in [
		[{"aether": 3}, "magery", {"aether": 1}, 2, 4, {}, {"aether": 0}],
		[{"allies": 2}, "charisma", {}, 0, 4, {}, {"allies": 2}],
		[{"resources": 3}, "potence", {}, 1, 1, {}, {"resources": 2}],
		[{"apprenti": 3, "busy": 1}, "foresight", {}, 2, 4, {}, {"apprenti": 3, "busy": 3}],
		[{"aether": 10}, "magery", {"aether": 1}, 2, 4, {"aether": 5}, {"aether": 10}],
	]:
		var state := Fixtures.state("F", row[0])
		var preview := Rolls.preview(state, row[1], {"difficulty": 2}, {"price": row[2]})
		if not Rolls.boosts_ok(preview, row[3]):
			return "%s: the boosts are not available" % [row]
		var result := Fixtures.all_of(preview, row[3], row[4])
		state.pay(row[2], "test")
		Rolls.settle(state, result, "test", "test")
		if result["success"]:
			Effects.apply(state, Effects.steps(row[5]), "test")
		for id: String in row[6]:
			rows.append(["%s: %s" % [row, id], state.value("player", id, ""), row[6][id]])
		if row[1] == "foresight":
			var next := Rolls.preview(state, "foresight", {"difficulty": 2})
			rows.append(["the next preview", [next["boosts_available"], next["boost_blocked"]],
					[0, "all_busy"]])
	return _compare(rows)


func test_r6_losing_apprenti() -> String:
	var rows := []
	for row: Array in [[2, 2, 1, 1], [3, 1, 2, 1]]:
		var state := Fixtures.state("F", {"apprenti": row[0], "busy": row[1]})
		state.change_background("apprenti", -1, "test")
		rows.append([str(row), [state.wizard.apprenti, state.wizard.busy], [row[2], row[3]]])
	return _compare(rows)


func test_r6_too_many_boosts() -> String:
	var state := Fixtures.state("F", {"allies": 1})
	var before := state.snapshot()
	var preview := Rolls.preview(state, "charisma", {"difficulty": 2})
	return _compare([
		["2 boosts", Rolls.boosts_ok(preview, 2), false],
		["-1 boost", Rolls.boosts_ok(preview, -1), false],
		["1 boost", Rolls.boosts_ok(preview, 1), true],
		["the roll", Rolls.roll(state, preview, 2), {}],
		["the state", state.snapshot(), before],
	])


func test_boosts_without_a_roll() -> String:
	return _compare([["0", Rolls.boosts_ok({}, 0), true], ["1", Rolls.boosts_ok({}, 1), false]])


func test_settle_logs_boosts_then_the_roll_then_backlash() -> String:
	var state := Fixtures.state("F")
	var preview := Rolls.preview(state, "magery", {"difficulty": 2})
	var result := Fixtures.given(preview, 1, [1, 1, 5, 6])
	Rolls.settle(state, result, "sealed_granary", "challenge:sealed_granary", {"opponent": "vendex"})
	var roll: Dictionary = state.game_log.public_entries()[1]
	return _compare([
		["log", Fixtures.entries(state), [
			"aether 3 to 2 boost:sealed_granary",
			"roll challenge:sealed_granary",
			"scrutiny 2 to 3 backlash",
		]],
		["roll", roll, {
			"kind": "roll", "season": 2, "step": "income", "who": "player",
			"why": "challenge:sealed_granary", "result": result, "opponent": "vendex",
		}],
	])


func test_settle_makes_apprenti_busy() -> String:
	var state := Fixtures.state("F")
	var preview := Rolls.preview(state, "foresight", {"difficulty": 2})
	Rolls.settle(state, Fixtures.all_of(preview, 1, 4), "assess", "action:assess")
	return _compare([["log", Fixtures.entries(state),
			["busy 0 to 1 boost:assess", "roll action:assess"]]])


func test_settle_without_a_roll() -> String:
	var state := Fixtures.state("F")
	var before := state.snapshot()
	Rolls.settle(state, {}, "test", "test")
	return _compare([["state", state.snapshot(), before]])


func test_roll_uses_the_generator_of_the_game() -> String:
	var state := Fixtures.state("F", {"seed": 7})
	var preview := Rolls.preview(state, "charisma", {"difficulty": 1})
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var expected := Dice.roll(preview, 1, rng)
	return _compare([
		["result", Rolls.roll(state, preview, 1), expected],
		["generator", state.rng.state, rng.state],
	])


# --- T1 of season-and-stances.md ---

func test_t1g_to_t1k_dice_of_each_stance() -> String:
	var rows := []
	# Potence, Charisma, Foresight, Magery, Assess, against a scheme.
	for row: Array in [
		["respite", [3, 3, 3, 3, 3, 3]],
		["studious", [3, 2, 3, 4, 3, 3]],
		["guarded", [2, 3, 3, 2, 3, 5]],
		["wary", [3, 3, 3, 3, 5, 3]],
		["aggressive", [4, 2, 3, 3, 3, 3]],
	]:
		var state := Fixtures.state("F", {"stance": row[0]})
		var found := []
		for trait_id in TRAITS:
			found.append(Rolls.preview(state, trait_id, {"difficulty": 2})["base_dice"])
		for purpose: String in ["assess", "scheme"]:
			found.append(Rolls.preview(state, "foresight", {"difficulty": 2},
					{"purpose": purpose})["base_dice"])
		rows.append([row[0], found, row[1]])
	return _compare(rows)


func test_modifiers_in_order_and_without_zeros() -> String:
	var indago := Fixtures.state("F", {"order": "indago", "stance": "studious"})
	var guarded := Fixtures.state("F", {"stance": "guarded", "koinon": [3, 0, 0, 0]})
	var aggressive := Fixtures.state("F", {"stance": "aggressive", "ocelots": [3, 0, 0, 0]})
	return _compare([
		["Magery", Rolls.modifiers(indago, "magery"), [
			{"source": "order:indago", "amount": 1}, {"source": "stance:studious", "amount": 1}]],
		["a scheme", Rolls.modifiers(guarded, "foresight", "scheme"), [
			{"source": "stance:guarded", "amount": 2}, {"source": "arena:koinon", "amount": 1}]],
		["Foresight", Rolls.modifiers(guarded, "foresight"),
			[{"source": "arena:koinon", "amount": 1}]],
		["Potence", Rolls.modifiers(aggressive, "potence"), [
			{"source": "stance:aggressive", "amount": 1}, {"source": "arena:ocelots", "amount": 1}]],
		["none", Rolls.modifiers(indago, "foresight"), []],
	])


func test_preview_passes_on_what_it_is_given() -> String:
	var state := Fixtures.state("F", {"allies": 7})
	var before := state.snapshot()
	var extra := {
		"boost_limit": 5, "price": {"allies": 3}, "on_success": {"invest": 4},
		"on_failure": {"prestige": -1},
	}
	var made := Rolls.preview(state, "charisma", {"difficulty": 5}, extra)
	var opposed := Rolls.preview(state, "charisma", {"opponent": {"base": 4}})
	return _compare([
		["boosts", [made["boost_limit"], made["boosts_available"]], [5, 4]],
		["difficulty", made["difficulty"], 5],
		["price", made["price"], {"allies": 3}],
		["success", made["on_success"], {"invest": 4}],
		["failure", made["on_failure"], {"prestige": -1}],
		["opposed", [opposed["kind"], opposed["opponent_dice"]], ["opposed", 4]],
		["a mistake", Rolls.preview(state, "charisma", {}), {}],
		["state", state.snapshot(), before],
	])


# --- Backlash ---

func test_b1_b2_b3a_backlash() -> String:
	var rows := []
	# The change to T, the trait, the difficulty, the boosts, the faces, and then
	# success, Backlash and Scrutiny.
	for row: Array in [
		["B1a", {"aether": 1}, "magery", 2, 1, [1, 1, 5, 6], true, true, 3],
		["B1b", {}, "magery", 2, 0, [1, 1, 5], false, true, 3],
		["B1c", {}, "magery", 2, 0, [1, 4, 5], true, false, 2],
		["B1d", {}, "magery", 2, 0, [1, 2, 3], false, false, 2],
		["B1e", {}, "magery", 2, 2, [1, 1, 1, 1, 1], false, true, 3],
		["B1f", {}, "charisma", 2, 1, [1, 1, 5, 6], true, false, 2],
		["B1g", {}, "foresight", 2, 0, [1, 1, 1], false, false, 2],
		["B2a", {"order": "indago"}, "magery", 2, 0, [1, 4, 5, 1], true, true, 3],
		["B2b", {}, "magery", 2, 2, [4, 5, 6, 1, 1], true, true, 3],
		["B2c", {"potence": 1, "charisma": 1, "foresight": 1}, "magery", 1, 0, [1], false, false, 2],
		["B3a", {"scrutiny": 6}, "magery", 2, 1, [1, 1, 5, 6], true, true, 6],
	]:
		var state := Fixtures.state("T", {"scrutiny": 2}.merged(row[1], true))
		var preview := Rolls.preview(state, row[2], {"difficulty": row[3]})
		var result := Fixtures.given(preview, row[4], row[5])
		Rolls.settle(state, result, "test", "test")
		var last: Dictionary = state.game_log.public_entries()[-1]
		rows.append([row[0], [result["success"], result["backlash"], state.scrutiny.value],
				[row[6], row[7], row[8]]])
		rows.append([row[0] + " last entry", last["why"], "backlash" if row[7] else "test"])
		if row[0] == "B3a":
			rows.append(["B3a entry", [last["due"], last["amount"]], [1, 0]])
	return _compare(rows)


func test_b1h_dice_of_a_rival() -> String:
	var preview := Dice.preview({"base": 4, "difficulty": 2})
	var result := Fixtures.given(preview, 0, [1, 1, 4, 4])
	return _compare([["result", [result["success"], result["backlash"]], [true, false]]])


func test_b1i_dice_of_an_opponent() -> String:
	var state := Fixtures.state("T", {"scrutiny": 2})
	var preview := Rolls.preview(state, "charisma", {"opponent": {"base": Balance.RIVAL_DICE}})
	var result := Fixtures.given(preview, 0, [4, 5, 2], [1, 1, 6, 2])
	Rolls.settle(state, result, "test", "test")
	return _compare([
		["result", [result["success"], result["backlash"]], [true, false]],
		["Scrutiny", state.scrutiny.value, 2],
	])


func test_b1j_two_rolls_are_not_added_together() -> String:
	var state := Fixtures.state("T", {"scrutiny": 2})
	for i in 2:
		var preview := Rolls.preview(state, "magery", {"difficulty": 2})
		var result := Fixtures.given(preview, 0, [1, 4, 5])
		if not result["success"] or result["backlash"]:
			return "roll %d: %s" % [i + 1, result]
		Rolls.settle(state, result, "test", "test")
	return _compare([["Scrutiny", state.scrutiny.value, 2]])


func test_b4a_chance_of_backlash() -> String:
	var expected := [0.0, 1.0 / 36, 2.0 / 27, 19.0 / 144, 763.0 / 3888, 12281.0 / 46656,
			7703.0 / 23328, 663991.0 / 1679616]
	for dice in range(1, 9):
		var preview := Dice.preview({"trait_id": "magery", "base": dice, "difficulty": 2})
		for chance: float in [Dice.backlash_chance(dice), preview["options"][0]["backlash_chance"]]:
			if absf(chance - expected[dice - 1]) > 0.000001:
				return "%d dice: %f, expected %f" % [dice, chance, expected[dice - 1]]
	return ""


func test_b4b_every_possible_roll() -> String:
	var expected := [0, 1, 16, 171, 1526, 12281]
	for count in range(1, 7):
		var preview := Dice.preview({"trait_id": "magery", "base": count, "difficulty": 2})
		var found := 0
		for number in int(pow(6, count)):
			var faces := []
			var rest := number
			for i in count:
				faces.append(rest % 6 + 1)
				@warning_ignore("integer_division")
				rest = rest / 6
			if Dice.resolve(preview, 0, faces)["backlash"]:
				found += 1
		if found != expected[count - 1]:
			return "%d dice: %d, expected %d" % [count, found, expected[count - 1]]
	return ""


func test_q7_scrutiny_after_a_backlash() -> String:
	var rows := []
	for row: Array in [
		[2, {}, 2, 3], [5, {}, 5, 6], [6, {}, 6, 6],
		[1, {"scrutiny": 2}, 3, 4], [5, {"scrutiny": 2}, 6, 6],
	]:
		var state := Fixtures.state("T", {"scrutiny": row[0]})
		var preview := Rolls.preview(state, "magery", {"difficulty": 2}, {"price": row[1]})
		rows.append([str(row), preview["backlash_scrutiny"], {"before": row[2], "after": row[3]}])
	var charisma := Rolls.preview(Fixtures.state("T"), "charisma", {"difficulty": 2})
	rows.append(["Charisma", charisma["backlash_scrutiny"], {}])
	return _compare(rows)


## Each row is what it is about, what was found and what was expected.
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: %s, expected %s" % row
	return ""

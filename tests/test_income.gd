extends RefCounted
## Income: S3a to S3i and T1a to T1f of hub/specs/season-and-stances.md; R7a to R7d,
## R7j to R7m, R8d and R11d of arenas-and-influence.md.

const TRAITS: Array[String] = ["potence", "charisma", "foresight", "magery"]
const RESPITE_ALLIES := {"stance": "respite", "gift": "allies"}
const RESPITE_RESOURCES := {"stance": "respite", "gift": "resources"}


# --- S3 of season-and-stances.md ---

func test_s3a_busy_apprenti_return() -> String:
	var state := _after_income("F", {"apprenti": 3, "busy": 2})
	return _compare([
		["numbers", _numbers(state, ["apprenti", "busy"]), [3, 0]],
		["entry", Fixtures.entries(state)[0], "busy 2 to 0 apprenti_return"],
	])


func test_s3b_aether_at_its_limit() -> String:
	var state := _after_income("F", {"aether": 10})
	return _compare([
		["numbers", _numbers(state, ["aether", "actions", "influence"]), [10, 3, 3]],
		["aether", _gains(state, "aether"), [["stance:wary", 1, 0]]],
	])


func test_s3c_part_of_a_gain_is_lost() -> String:
	var state := _after_income("F", {"aether": 9, "stance": "studious"})
	return _compare([
		["aether", state.wizard.aether, 10],
		["entry", _gains(state, "aether"), [["stance:studious", 3, 1]]],
	])


func test_s3d_a_gift_that_does_not_fit() -> String:
	var state := _after_income("F", _with(RESPITE_RESOURCES, {"resources": 10, "scrutiny": 0}))
	return _compare([["numbers", _numbers(state, ["resources", "allies", "scrutiny"]), [10, 1, 0]]])


func test_s3e_two_arenas_and_room_for_one() -> String:
	var state := _after_income("F",
			{"kem": [3, 0, 0, 0], "alisei": [3, 0, 0, 0], "resources": 9})
	return _compare([
		["resources", state.wizard.resources, 10],
		["entries", _gains(state, "resources"), [["arena:kem", 1, 1], ["arena:alisei", 1, 0]]],
	])


func test_s3f_roth_adds_to_the_stance() -> String:
	var state := _after_income("F", _with(RESPITE_ALLIES, {"roth": [3, 0, 0, 0]}))
	return _compare([
		["influence", state.influence, 3],
		["entries", _gains(state, "influence"), [["stance:respite", 2, 2], ["arena:roth", 1, 1]]],
	])


func test_s3g_ithgar_after_the_stance() -> String:
	var state := _after_income("F",
			_with(RESPITE_ALLIES, {"ithgar": [3, 0, 0, 0], "scrutiny": 1}))
	return _compare([
		["scrutiny", state.scrutiny.value, 0],
		["entries", _gains(state, "scrutiny"),
				[["stance:respite", -1, -1], ["arena:ithgar", -1, 0]]],
	])


func test_s3h_lasting_income_comes_last() -> String:
	var state := _after_income("F", {"aether": 8, "aether_income": 1})
	return _compare([["log", Fixtures.entries(state), [
		"actions 0 to 3 stance:wary",
		"influence 0 to 3 stance:wary",
		"aether 8 to 9 stance:wary",
		"aether 9 to 10 aether_income",
	]]])


func test_s3i_every_source_at_once() -> String:
	var led := [3, 0, 0, 0]
	var state := _after_income("F", _with(RESPITE_RESOURCES, {
		"kem": led, "roth": led, "ithgar": led, "alisei": led, "aether_income": 1, "busy": 1,
	}))
	return _compare([
		["log", Fixtures.entries(state), [
			"busy 1 to 0 apprenti_return",
			"actions 0 to 2 stance:respite",
			"influence 0 to 2 stance:respite",
			"aether 3 to 5 stance:respite",
			"resources 2 to 3 stance:respite",
			"scrutiny 2 to 1 stance:respite",
			"resources 3 to 4 arena:kem",
			"influence 2 to 3 arena:roth",
			"scrutiny 1 to 0 arena:ithgar",
			"resources 4 to 5 arena:alisei",
			"aether 5 to 6 aether_income",
		]],
		["secret log", state.game_log.secret_entries(), []],
	])


func test_s3_ends_the_step_and_draws_nothing() -> String:
	var state := Fixtures.state("F")
	var generator := state.rng.state
	Income.run(state)
	return _compare([
		["step", state.step, "income"],
		["over", state.step_over, true],
		["next", Fixtures.at(state, "council"), true],
		["generator", state.rng.state, generator],
	])


# --- T1 of season-and-stances.md ---

func test_t1a_to_t1f_each_stance() -> String:
	var rows := []
	for row: Array in [
		["T1a", "respite", "allies", [2, 2, 5, 2, 2, 1]],
		["T1b", "respite", "resources", [2, 2, 5, 1, 3, 1]],
		["T1c", "studious", "", [3, 2, 6, 1, 2, 2]],
		["T1d", "guarded", "", [3, 3, 4, 1, 2, 2]],
		["T1e", "wary", "", [3, 3, 4, 1, 2, 2]],
		["T1f", "aggressive", "", [4, 2, 4, 1, 2, 2]],
	]:
		var state := _after_income("F", {"stance": row[1], "gift": row[2]})
		rows.append([row[0], _numbers(state,
				["actions", "influence", "aether", "allies", "resources", "scrutiny"]), row[3]])
	return _compare(rows)


# --- R7, R8 and R11 of arenas-and-influence.md ---

func test_r7a_to_r7d_led_and_not_led() -> String:
	var rows := []
	for row: Array in [
		["R7a", "kem", "resources", 3, 2],
		["R7b", "alisei", "resources", 3, 2],
		["R7c", "roth", "influence", 4, 3],
		["R7d", "ithgar", "scrutiny", 1, 2],
	]:
		var led := _after_g({row[1]: [3, 0, 0, 0]})
		var not_led := _after_g({row[1]: [2, 0, 0, 0]})
		rows.append([row[0] + " led", _numbers(led, [row[2]]), [row[3]]])
		rows.append([row[0] + " not led", _numbers(not_led, [row[2]]), [row[4]]])
	return _compare(rows)


func test_r7j_two_arenas_add_up() -> String:
	var state := _after_g({"kem": [3, 0, 0, 0], "alisei": [3, 0, 0, 0]})
	return _compare([["resources", state.wizard.resources, 4]])


func test_r7k_more_influence_gives_no_more() -> String:
	return _compare([["resources", _after_g({"kem": [10, 0, 0, 0]}).wizard.resources, 3]])


func test_r7l_benefits_at_the_limits() -> String:
	var kem := _after_g({"kem": [3, 0, 0, 0], "resources": 10})
	var ithgar := _after_g({"ithgar": [3, 0, 0, 0], "scrutiny": 0})
	return _compare([
		["resources", kem.wizard.resources, 10],
		["kem", _gains(kem, "resources"), [["arena:kem", 1, 0]]],
		["scrutiny", ithgar.scrutiny.value, 0],
		["ithgar", _gains(ithgar, "scrutiny"), [["arena:ithgar", -1, 0]]],
	])


func test_r7m_orders_give_nothing() -> String:
	var rows := []
	for order: String in ["indago", "verum", "ars", "vendex", "aedilis", "rutilis"]:
		var led := _after_g({order: [5, 0, 0, 0]})
		var without := _after_g({order: [0, 0, 0, 0]})
		rows.append([order + " leader", led.arenas.leader(order), "player"])
		var found := led.snapshot()
		var expected := without.snapshot()
		found.erase("arenas")
		expected.erase("arenas")
		rows.append([order + " numbers", found, expected])
		for trait_id in TRAITS:
			rows.append(["%s %s" % [order, trait_id],
					Rolls.preview(led, trait_id, {"difficulty": 2}),
					Rolls.preview(without, trait_id, {"difficulty": 2})])
	return _compare(rows)


func test_r8d_income_is_kept_when_the_lead_is_lost() -> String:
	var state := _after_g({"roth": [3, 0, 0, 0]})
	state.change_arena("player", "roth", -1, "test")
	return _compare([
		["leader", state.arenas.leader("roth"), ""],
		["influence", state.influence, 4],
	])


func test_r11d_the_log_of_roth() -> String:
	var state := _after_g({"roth": [3, 0, 0, 0]})
	var lines := Fixtures.entries(state).filter(
			func(line: String) -> bool: return line.begins_with("influence"))
	return _compare([["log", lines,
			["influence 0 to 3 stance:wary", "influence 3 to 4 arena:roth"]]])


# --- Helpers ---

func _after_income(fixture: String, changes: Dictionary) -> GameState:
	var state := Fixtures.state(fixture, changes)
	Income.run(state)
	return state


## Fixture G at the end of its season, and then one Income.
func _after_g(changes: Dictionary) -> GameState:
	return _after_income("G", _with({"step": "income", "actions": 0, "influence": 0}, changes))


func _with(first: Dictionary, second: Dictionary) -> Dictionary:
	return first.merged(second, true)


func _numbers(state: GameState, ids: Array) -> Array:
	return ids.map(func(id: String) -> int: return state.value("player", id, ""))


## Each entry for a number of the player, as [why, due, amount].
func _gains(state: GameState, what: String) -> Array:
	var found := []
	for entry: Dictionary in state.game_log.public_entries():
		if entry.get("what", "") == what:
			found.append([entry["why"], entry["due"], entry["amount"]])
	return found


## Each row is what it is about, what was found and what was expected.
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: %s, expected %s" % row
	return ""

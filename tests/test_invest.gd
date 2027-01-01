extends RefCounted
## The action Invest: R2b, R3a to R3j, R4a to R4j, R8e, R9a to R9e and R11a to R11c of
## hub/specs/arenas-and-influence.md.

const FindSeed := preload("res://tests/find_seed.gd")

const ARENA_IDS: Array[String] = [
	"kem", "roth", "ithgar", "koinon", "ocelots", "alisei",
	"indago", "verum", "ars", "vendex", "aedilis", "rutilis",
]
const W3 := {"verum": [0, 2, 0, 0]}
const W4 := {"roth": [1, 0, 0, 2]}
const W9 := {"aedilis": [9, 0, 5, 0]}
const W10 := {"ars": [8, 8, 0, 0]}

## The worked investments: arena, numbers before, amount, who contests, Regard of that
## rival after, then [player after, wasted, leader] for a win and for a loss.
const WORKED := {
	"W1": ["kem", [0, 0, 0, 0], 2, "", 0, [2, 0, ""], []],
	"W2": ["indago", [3, 2, 0, 0], 1, "", 0, [4, 0, "player"], []],
	"W3": ["verum", [0, 2, 0, 0], 1, "verum", 0, [1, 0, ""], [0, 1, ""]],
	"W4": ["roth", [1, 0, 0, 2], 3, "rutilis", -1, [4, 0, "player"], [2, 2, ""]],
	"W5": ["indago", [2, 2, 0, 0], 2, "verum", 0, [4, 0, "player"], [3, 1, "player"]],
	"W6": ["ithgar", [1, 2, 0, 2], 2, "verum", 0, [3, 0, "player"], [2, 1, ""]],
	"W7": ["koinon", [1, 1, 3, 0], 3, "vendex", -2, [4, 0, "player"], [2, 2, "vendex"]],
	"W8": ["ocelots", [0, 0, 0, 4], 3, "rutilis", -1, [3, 0, "rutilis"], [1, 2, "rutilis"]],
	"W9": ["aedilis", [9, 0, 5, 0], 3, "", 0, [10, 2, "player"], []],
	"W10": ["ars", [8, 8, 0, 0], 3, "verum", 0, [10, 1, "player"], [9, 2, "player"]],
	"W11": ["ars", [9, 9, 0, 0], 3, "verum", 0, [10, 2, "player"], [10, 2, "player"]],
	"W12": ["ars", [9, 10, 0, 0], 1, "verum", 0, [10, 0, ""], [9, 1, "verum"]],
}


# --- R2 and R3 ---

func test_r2b_invested_influence_cannot_pay() -> String:
	var state := Fixtures.state("G", {"kem": [5, 0, 0, 0], "influence": 0})
	var problem := _refused(state, "roth:1", 0, "no_influence")
	return problem if problem != "" else _compare([["Kem", state.arenas.of("player", "kem"), 5]])


func test_r3_list() -> String:
	var expected := []
	for arena in ARENA_IDS:
		for amount: int in [1, 2, 3]:
			expected.append("%s:%d" % [arena, amount])
	var list := Invest.entries(Fixtures.state("G"))
	var rows := [["choices", list.map(func(entry: Dictionary) -> String: return entry["choice"]), expected]]
	for entry in list:
		rows.append([entry["choice"], [entry["id"], entry["available"], entry["reason"]], ["invest", true, ""]])
	return _compare(rows)


func test_r3a_uncontested() -> String:
	var state := Fixtures.state("G")
	var generator := state.rng.state
	return _compare([
		["answer", Invest.act(state, "invest", "kem:2", 0), {"ok": true, "reason": ""}],
		["Kem", state.arenas.of("player", "kem"), 2],
		["unused, actions", [state.influence, state.actions_left], [1, 2]],
		["generator", state.rng.state, generator],
		["Regard", _regards(state), [1, -1, 0]],
		["the step goes on", state.step_over, false],
	])


func test_r3b_three_times() -> String:
	var state := Fixtures.state("G")
	for i in 3:
		if not Invest.act(state, "invest", "kem:1", 0)["ok"]:
			return "investment %d was refused" % (i + 1)
	return _compare([
		["Kem", state.arenas.of("player", "kem"), 3],
		["unused, actions", [state.influence, state.actions_left], [0, 0]],
	])


func test_r3c_past_ten_is_wasted() -> String:
	var state := Fixtures.state("G", W9)
	Invest.act(state, "invest", "aedilis:3", 0)
	return _compare([
		["Aedilis", state.arenas.of("player", "aedilis"), 10],
		["unused", state.influence, 0],
		["wasted", _logged(state, "invest")["wasted"], 2],
	])


func test_r3d_to_r3i_refused() -> String:
	for row: Array in [
		["R3d", {"kem": [10, 0, 0, 0]}, "kem:1", 0, "at_limit"],
		["R3e", {"influence": 2}, "kem:3", 0, "not_enough"],
		["R3f", {"influence": 0}, "kem:1", 0, "no_influence"],
		["R3g", {"influence": 5}, "kem:4", 0, "unknown"],
		["R3g", {"influence": 5}, "kem:0", 0, "unknown"],
		["R3g", {"influence": 5}, "kem:-1", 0, "unknown"],
		["R3g", {"influence": 5}, "solei:1", 0, "unknown"],
		["R3g", {"influence": 5}, "kem:01", 0, "unknown"],
		["R3g", {"influence": 5}, "kem:1:1", 0, "unknown"],
		["R3g", {"influence": 5}, "kem", 0, "unknown"],
		["R3h", {"actions": 0}, "kem:1", 0, "no_actions"],
		["R3i", {}, "kem:1", 1, "bad_boosts"],
	]:
		var problem := _refused(Fixtures.state("G", row[1]), row[2], row[3], row[4])
		if problem != "":
			return "%s: %s" % [row[0], problem]
	return ""


func test_r3j_own_order() -> String:
	var state := Fixtures.state("G")
	Invest.act(state, "invest", "ars:2", 0)
	return _compare([
		["Ars", state.arenas.of("player", "ars"), 4],
		["roll", _logged(state, "roll"), {}],
	])


## Each refusal that no row of R3 has, and the order of the reasons.
func test_every_other_refusal_changes_nothing() -> String:
	for row: Array in [
		[{"step": "stance", "actions": 0}, "nowhere:1", 0, "wrong_step"],
		[{"actions": 0, "influence": 0}, "kem:4", 0, "unknown"],
		[{"actions": 0, "influence": 0}, "kem:1", 0, "no_actions"],
		[{"influence": 0, "kem": [10, 0, 0, 0]}, "kem:1", 0, "no_influence"],
		[{"influence": 1, "kem": [10, 0, 0, 0]}, "kem:2", 5, "not_enough"],
		[{"kem": [10, 0, 0, 0]}, "kem:2", 5, "at_limit"],
		[{}, "", 0, "unknown"], [{}, "kem", 0, "unknown"], [{}, "kem:", 0, "unknown"],
		[{}, "kem:01", 0, "unknown"], [{}, "kem:1:1", 0, "unknown"], [{}, "kem:x", 0, "unknown"],
		[W4, "roth:3", 3, "bad_boosts"], [W4, "roth:3", -1, "bad_boosts"],
		[{"roth": [1, 0, 0, 2], "allies": 1}, "roth:3", 2, "bad_boosts"],
		[{"roth": [1, 0, 0, 2], "allies": 0}, "roth:3", 1, "bad_boosts"],
		[{}, "kem:1", -1, "bad_boosts"],
	]:
		var problem := _refused(Fixtures.state("G", row[0]), row[1], row[2], row[3])
		if problem != "":
			return "%s: %s" % [row, problem]
	var over := Fixtures.state("G", W4)
	over.step_over = true
	var ended := Fixtures.state("G", W4)
	ended.finish("expelled")
	var other := Fixtures.state("G")
	var before := other.snapshot()
	return _first([
		_refused(over, "roth:3", 0, "wrong_step"),
		_refused(ended, "nowhere:1", 9, "game_over"),
		_compare([
			["another action", Invest.act(other, "gather", "kem:1", 0), {"ok": false, "reason": "unknown"}],
			["its state", other.snapshot(), before],
		]),
	])


func test_entry_and_command_give_the_same_reason() -> String:
	for changes: Dictionary in [
		{}, {"influence": 0}, {"influence": 1}, {"influence": 2}, {"actions": 0},
		{"step": "council"}, {"kem": [10, 0, 0, 0], "roth": [10, 10, 0, 0], "influence": 2},
	]:
		for entry in Invest.entries(Fixtures.state("G", changes)):
			var answer := Invest.act(Fixtures.state("G", changes), "invest", entry["choice"], 0)
			var problem := _compare([
				["reason", answer["reason"], entry["reason"]],
				["available", answer["ok"], entry["available"]],
			])
			if problem != "":
				return "%s %s: %s" % [changes, entry["choice"], problem]
	return ""


# --- R4 ---

func test_r4a_worked_investments() -> String:
	for id: String in WORKED:
		var row: Array = WORKED[id]
		for won: bool in ([true] if row[3] == "" else [true, false]):
			var problem := _worked(row, won)
			if problem != "":
				return "%s, %s: %s" % [id, "win" if won else "loss", problem]
	return ""


func _worked(row: Array, won: bool) -> String:
	var arena: String = row[0]
	var rival: String = row[3]
	var state := Fixtures.state("G", {arena: row[1]})
	var arenas: Dictionary = state.arenas.influence.duplicate(true)
	var regards := {"verum": 1, "vendex": -1, "rutilis": 0}
	if rival != "":
		regards[rival] = row[4]
	var expected: Array = row[5] if won else row[6]
	arenas[arena]["player"] = expected[0]
	var rows := [["contested by", Invest.contested_by(state, arena), rival]]
	var problem := _invest(state, "%s:%d" % [arena, row[2]], 0, won)
	if problem != "":
		return problem
	rows.append_array([
		["arenas", state.arenas.influence, arenas],
		["wasted", _logged(state, "invest")["wasted"], expected[1]],
		["leader", state.arenas.leader(arena), expected[2]],
		["unused, actions", [state.influence, state.actions_left], [3 - row[2], 2]],
		["Regard", _regards(state), regards.values()],
		["rolled", not _logged(state, "roll").is_empty(), rival != ""],
		["Allies", state.wizard.allies, 2],
	])
	return _compare(rows)


func test_r4b_preview() -> String:
	var preview: Dictionary = _entry(Fixtures.state("G", W4), "roth:3")["preview"]
	var chances: Array = preview["options"].map(
			func(option: Dictionary) -> float: return option["chance"])
	return _compare([
		["kind, trait", [preview["kind"], preview["trait_id"]], ["opposed", "charisma"]],
		["dice", [preview["base_dice"], preview["opponent_dice"]], [3, 4]],
		["boosts", [preview["boosts_available"], preview["boost_background"]], [2, "allies"]],
		["chances", chances, [0.5, 163.0 / 256.0, 382.0 / 512.0]],
		["written", chances.map(Dice.percent_text), ["50%", "64%", "75%"]],
	])


func test_r4c_stances() -> String:
	var rows := []
	for stance: String in ["aggressive", "studious"]:
		var state := Fixtures.state("G", {"roth": [1, 0, 0, 2], "stance": stance})
		var preview: Dictionary = _entry(state, "roth:3")["preview"]
		rows.append([stance, [preview["base_dice"], preview["opponent_dice"],
				preview["options"][0]["chance"]], [2, 4, 22.0 / 64.0]])
	return _compare(rows)


func test_r4d_no_allies() -> String:
	var state := Fixtures.state("G", {"roth": [1, 0, 0, 2], "allies": 0})
	var preview: Dictionary = _entry(state, "roth:3")["preview"]
	return _compare([
		["options", preview["options"].size(), 1],
		["chance", preview["options"][0]["chance"], 0.5],
		["blocked", preview["boost_blocked"], "none_held"],
		["committed", Invest.act(state, "invest", "roth:3", 0)["ok"], true],
	])


func test_r4e_boosted_loss() -> String:
	var state := Fixtures.state("G", W4)
	var problem := _invest(state, "roth:3", 2, false)
	return problem if problem != "" else _compare([
		["Allies", state.wizard.allies, 0],
		["Roth", state.arenas.of("player", "roth"), 2],
		["Regard", _regards(state), [1, -1, -1]],
	])


func test_r4f_given_dice() -> String:
	var rows := []
	for row: Array in [
		[[4, 5, 1], [6, 4, 1, 1], true, 2, 2, 4],
		[[4, 1, 1], [6, 4, 1, 1], false, 1, 2, 2],
		[[1, 2, 3], [1, 1, 2, 3], true, 0, 0, 4],
	]:
		var state := Fixtures.state("G", W4)
		var generator := state.rng.state
		var result := Fixtures.given(_entry(state, "roth:3")["preview"], 0, row[0], row[1])
		Invest.apply(state, "invest", "roth:3", result)
		rows.append_array([
			["%s: successes" % [row], [result["successes"], result["difficulty"]], [row[3], row[4]]],
			["%s: won" % [row], _logged(state, "invest")["won"], row[2]],
			["%s: Roth" % [row], state.arenas.of("player", "roth"), row[5]],
			["%s: generator" % [row], state.rng.state, generator],
		])
	return _compare(rows)


func test_r4g_regard_at_its_lowest() -> String:
	var state := Fixtures.state("G", {"roth": [1, 0, 0, 2], "regard": [1, -1, -3]})
	var shown: int = _entry(state, "roth:3")["outcomes"]["success"]["regard_after"]
	var problem := _invest(state, "roth:3", 0, true)
	return problem if problem != "" else _compare([
		["shown", shown, -3],
		["Roth", state.arenas.of("player", "roth"), 4],
		["Regard", _regards(state), [1, -1, -3]],
	])


func test_r4h_contested_again() -> String:
	var state := Fixtures.state("G", {"roth": [0, 0, 0, 1]})
	for regard: int in [-1, -2]:
		var problem := _compare([["contested by", Invest.contested_by(state, "roth"), "rutilis"]])
		if problem == "":
			problem = _invest(state, "roth:1", 0, true)
		if problem == "":
			problem = _compare([["Regard", _regards(state), [1, -1, regard]]])
		if problem != "":
			return problem
	return _compare([
		["Roth", state.arenas.of("player", "roth"), 2],
		["unused", state.influence, 1],
		["contested now", Invest.contested_by(state, "roth"), ""],
	])


func test_r4i_finished_rival() -> String:
	var state := Fixtures.state("G", {"roth": [1, 0, 0, 2], "finished": [false, false, true]})
	return _compare([
		["contested by", Invest.contested_by(state, "roth"), "rutilis"],
		["entry", _entry(state, "roth:3"), _entry(Fixtures.state("G", W4), "roth:3")],
	])


## Also that what is given is a copy.
func test_r4j_reading_changes_nothing() -> String:
	for changes: Dictionary in [W4, W9, {"step": "stance"}]:
		var state := Fixtures.state("G", changes)
		var before := state.snapshot()
		var generator := state.rng.state
		var list := Invest.entries(state)
		var kept := list.duplicate(true)
		for arena in ARENA_IDS:
			Invest.contested_by(state, arena)
		_spoil(list)
		var problem := _compare([
			["state", state.snapshot(), before],
			["generator", state.rng.state, generator],
			["log", state.game_log.public_count(), 0],
			["read again", Invest.entries(state), kept],
		])
		if problem != "":
			return "%s: %s" % [changes, problem]
	return ""


## The list can be read at any time, also before there is a wizard to roll.
func test_read_before_the_wizard_is_made() -> String:
	var state := GameState.make(Fixtures.data(), RandomNumberGenerator.new())
	var entry := _entry(state, "verum:1")
	return _compare([
		["entries", Invest.entries(state).size(), 36],
		["reason", entry["reason"], "wrong_step"],
		["preview", entry["preview"], {}],
	])


# --- R8e and R9 ---

func test_r8e_lead_gives_a_die_at_once() -> String:
	var state := Fixtures.state("G", {"koinon": [2, 0, 0, 0]})
	var dice := [_foresight_dice(state)]
	Invest.act(state, "invest", "koinon:1", 0)
	dice.append(_foresight_dice(state))
	state.change_arena("player", "koinon", -1, "test")
	dice.append(_foresight_dice(state))
	return _compare([["dice", dice, [3, 4, 3]]])


func test_r9a_contested_entry() -> String:
	var entry := _entry(Fixtures.state("G", W4), "roth:3")
	var preview: Dictionary = entry["preview"]
	return _compare([
		["contested by", entry["contested_by"], "rutilis"],
		["price", preview["price"], {"influence": 3}],
		["on success", preview["on_success"], {"invest": 3, "regard": -1}],
		["on failure", preview["on_failure"], {"invest": 1, "regard": -1}],
		["outcomes", entry["outcomes"], {
			"success": {"goes_in": 3, "wasted": 0, "arena_after": 4, "leader_after": "player",
					"regard_after": -1},
			"failure": {"goes_in": 1, "wasted": 2, "arena_after": 2, "leader_after": "",
					"regard_after": -1},
		}],
		["no gives or after", entry.has("gives") or entry.has("after"), false],
	])


func test_r9b_half_of_one() -> String:
	var entry := _entry(Fixtures.state("G", W3), "verum:1")
	var failure: Dictionary = entry["outcomes"]["failure"]
	return _compare([
		["on failure", entry["preview"]["on_failure"], {"invest": 0, "regard": -1}],
		["failure", [failure["goes_in"], failure["wasted"], failure["arena_after"]], [0, 1, 0]],
	])


func test_r9c_uncontested_entry() -> String:
	var entry := _entry(Fixtures.state("G", W9), "aedilis:3")
	return _compare([
		["contested by", entry["contested_by"], ""],
		["preview", entry.has("preview"), false],
		["gives", entry["gives"], {"invest": 3}],
		["after", entry["after"], {"invest": 10, "influence": 0}],
		["outcomes", entry["outcomes"], {
			"success": {"goes_in": 1, "wasted": 2, "arena_after": 10, "leader_after": "player"},
		}],
	])


func test_r9d_near_ten() -> String:
	var outcomes: Dictionary = _entry(Fixtures.state("G", W10), "ars:3")["outcomes"]
	var found := []
	for outcome: String in ["success", "failure"]:
		for field: String in ["goes_in", "wasted", "arena_after"]:
			found.append(outcomes[outcome][field])
	return _compare([["success, failure", found, [2, 1, 10, 1, 2, 9]]])


func test_r9e_entry_is_what_happens() -> String:
	for id: String in WORKED:
		var row: Array = WORKED[id]
		for won: bool in ([true] if row[3] == "" else [true, false]):
			var problem := _foretold(row, won)
			if problem != "":
				return "%s, %s: %s" % [id, "win" if won else "loss", problem]
	return ""


func _foretold(row: Array, won: bool) -> String:
	var arena: String = row[0]
	var state := Fixtures.state("G", {arena: row[1]})
	var choice := "%s:%d" % [arena, row[2]]
	var entry := _entry(state, choice)
	var shown: Dictionary = entry["outcomes"]["success" if won else "failure"]
	var problem := _invest(state, choice, 0, won)
	if problem != "":
		return problem
	var happened := _logged(state, "invest")
	var now: int = state.arenas.of("player", arena)
	var rows := [
		["contested by", happened["contested_by"], entry["contested_by"]],
		["goes in", [happened["goes_in"], now - row[1][0]], [shown["goes_in"], shown["goes_in"]]],
		["wasted", happened["wasted"], shown["wasted"]],
		["the amount", shown["goes_in"] + shown["wasted"], row[2]],
		["arena", now, shown["arena_after"]],
		["leader", state.arenas.leader(arena), shown["leader_after"]],
	]
	if entry["contested_by"] != "":
		var given: Dictionary = entry["preview"]["on_success" if won else "on_failure"]
		rows.append(["Regard", state.value(entry["contested_by"], "regard", ""), shown["regard_after"]])
		for change in _changes(state, arena):
			rows.append(["due", change["due"], given["invest"]])
	else:
		rows.append(["after", {"invest": now, "influence": state.influence}, entry["after"]])
	return _compare(rows)


# --- R11 ---

func test_r11a_boosted_loss() -> String:
	var state := Fixtures.state("G", W4)
	var problem := _invest(state, "roth:3", 1, false)
	if problem != "":
		return problem
	var roll := _logged(state, "roll")
	return _compare([
		["entries", Fixtures.entries(state), [
			"actions 3 to 2 action:invest",
			"influence 3 to 0 action:invest",
			"allies 2 to 1 boost:invest",
			"roll action:invest",
			"invest action:invest",
			"influence roth 1 to 2 action:invest",
			"rutilis regard 0 to -1 action:invest",
		]],
		["roll", [roll["who"], roll["opponent"], roll["result"]["success"], roll["result"]["boosts"]],
				["player", "rutilis", false, 1]],
		["invest", _logged(state, "invest"), {
			"kind": "invest", "season": 2, "step": "actions", "who": "player",
			"why": "action:invest", "arena": "roth", "amount": 3, "contested_by": "rutilis",
			"won": false, "goes_in": 1, "wasted": 2,
		}],
	])


func test_r11b_nothing_goes_in() -> String:
	var state := Fixtures.state("G", W3)
	var problem := _invest(state, "verum:1", 0, false)
	if problem != "":
		return problem
	var invest := _logged(state, "invest")
	return _compare([
		["entries", Fixtures.entries(state), [
			"actions 3 to 2 action:invest",
			"influence 3 to 2 action:invest",
			"roll action:invest",
			"invest action:invest",
			"verum regard 1 to 0 action:invest",
		]],
		["goes in, wasted", [invest["goes_in"], invest["wasted"]], [0, 1]],
	])


func test_r11c_uncontested() -> String:
	var state := Fixtures.state("G", W9)
	Invest.act(state, "invest", "aedilis:3", 0)
	var invest := _logged(state, "invest")
	var changes := _changes(state, "aedilis")
	return _compare([
		["entries", Fixtures.entries(state), [
			"actions 3 to 2 action:invest",
			"influence 3 to 0 action:invest",
			"invest action:invest",
			"influence aedilis 9 to 10 action:invest",
		]],
		["invest", [invest["contested_by"], invest["won"], invest["goes_in"], invest["wasted"]],
				["", true, 1, 2]],
		["amount, due", [changes[0]["amount"], changes[0]["due"]], [1, 3]],
	])


# --- Helpers ---

func _entry(state: GameState, choice: String) -> Dictionary:
	for entry in Invest.entries(state):
		if entry["choice"] == choice:
			return entry
	return {}


## Invests with the first seed that gives the wanted outcome of a contest.
func _invest(state: GameState, choice: String, boosts: int, won: bool) -> String:
	var entry := _entry(state, choice)
	if entry.has("preview"):
		var found: int = FindSeed.find(entry["preview"], boosts, {"success": won})
		if found == 0:
			return "no seed for %s" % choice
		state.rng.seed = found
	var answer := Invest.act(state, "invest", choice, boosts)
	return _compare([
		["answer", answer, {"ok": true, "reason": ""}],
		["won", _logged(state, "invest").get("won"), won],
	])


func _refused(state: GameState, choice: String, boosts: int, reason: String) -> String:
	var before := state.snapshot()
	var generator := state.rng.state
	var public := state.game_log.public_entries()
	var secret := state.game_log.secret_entries()
	return _compare([
		["answer", Invest.act(state, "invest", choice, boosts), {"ok": false, "reason": reason}],
		["state", state.snapshot(), before],
		["generator", state.rng.state, generator],
		["log", state.game_log.public_entries(), public],
		["secret log", state.game_log.secret_entries(), secret],
	])


## The last public entry of a kind, or {}.
func _logged(state: GameState, kind: String) -> Dictionary:
	var found := {}
	for entry: Dictionary in state.game_log.public_entries():
		if entry["kind"] == kind:
			found = entry
	return found


## The logged changes in an arena.
func _changes(state: GameState, arena: String) -> Array:
	return state.game_log.public_entries().filter(func(entry: Dictionary) -> bool:
		return entry["kind"] == "change" and entry["where"] == arena)


func _regards(state: GameState) -> Array:
	return state.rivals.records.map(func(record: Dictionary) -> int: return record["regard"])


func _foresight_dice(state: GameState) -> int:
	return Rolls.preview(state, "foresight", {"difficulty": 2})["base_dice"]


## Empties everything in it, from the inside out.
func _spoil(value: Variant) -> void:
	if value is Dictionary:
		for key: Variant in value:
			_spoil(value[key])
		value.clear()
	elif value is Array:
		for item: Variant in value:
			_spoil(item)
		value.clear()


func _first(problems: Array) -> String:
	for problem: String in problems:
		if problem != "":
			return problem
	return ""


## Each row is [what, found, expected].
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: expected %s, got %s" % [row[0], row[2], row[1]]
	return ""

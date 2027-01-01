extends RefCounted
## Assess and Court: A1a to A1i, A2a to A2h, K3a, K3b and D3c of hub/specs/rivals.md;
## R7f of hub/specs/arenas-and-influence.md.

const FindSeed := preload("res://tests/find_seed.gd")
const OK := {"ok": true, "reason": ""}
const SUCCESS := 4
const FAILURE := 2


func test_entries_in_order() -> String:
	var state := _state()
	var before := state.snapshot()
	var entries := RivalActions.entries(state)
	var rows := [
		["ids", entries.map(func(entry: Dictionary) -> Array: return [entry["id"], entry["choice"]]), [
			["assess", "verum"], ["assess", "vendex"], ["assess", "rutilis"],
			["court", "verum"], ["court", "vendex"], ["court", "rutilis"],
		]],
		["state", state.snapshot(), before],
	]
	for entry in entries:
		var preview: Dictionary = entry["preview"]
		rows.append(["fields", entry.keys(), ["id", "choice", "available", "reason", "preview"]])
		rows.append(["available", [entry["available"], entry["reason"]], [true, ""]])
		rows.append(["given", [preview["price"], preview["on_success"], preview["on_failure"]],
				[{}, {"clue": 1} if entry["id"] == "assess" else {"regard": 1}, {}]])
	return _compare(rows)


## The screen reads the list at any time, before there is a wizard too.
func test_entries_before_the_wizard() -> String:
	var entries := RivalActions.entries(
			GameState.make(Fixtures.data(), RandomNumberGenerator.new()))
	var rows := [["count", entries.size(), 6]]
	for entry in entries:
		rows.append(["entry", [entry["reason"], entry["preview"]], ["wrong_step", {}]])
	return _compare(rows)


## The first reason in the order of A2 in season-and-stances.md, each on a state where
## later ones are true.
func test_refused_commands_change_nothing() -> String:
	var all := [true, true, true]
	var over := _state({"actions": 0, "finished": all})
	over.finish("expelled")
	var step_over := _state()
	step_over.step_over = true
	for row: Array in [
		[over, "assess", "vendex", 9, "game_over"],
		[_state({"step": "stance", "actions": 0}), "court", "indago", 9, "wrong_step"],
		[step_over, "court", "vendex", 0, "wrong_step"],
		[_state({"actions": 0}), "court", "indago", 9, "unknown"],
		[_state(), "assess", "", 0, "unknown"],
		[_state(), "assess", "player", 0, "unknown"],
		[_state(), "dance", "vendex", 0, "unknown"],
		[_state({"actions": 0, "regard": [3, 3, 3]}), "court", "vendex", 9, "no_actions"],
		[_state({"finished": all}), "assess", "vendex", 9, "finished"],
		[_state({"regard": [3, 3, 3]}), "court", "vendex", 9, "at_limit"],
		[_state(), "assess", "vendex", 2, "bad_boosts"],
		[_state({"busy": 1}), "assess", "vendex", 1, "bad_boosts"],
		[_state({"allies": 5}), "court", "vendex", 3, "bad_boosts"],
		[_state(), "court", "vendex", -1, "bad_boosts"],
	]:
		var problem := _refused(row[0], row[1], row[2], row[3], row[4])
		if problem != "":
			return problem
	return ""


## The command draws its dice and nothing else, and then does what apply() does.
func test_act_is_a_roll_and_apply() -> String:
	var rows := []
	for id: String in ["assess", "court"]:
		for success: bool in [true, false]:
			var preview := _preview(_state(), id, "vendex")
			var seed_value := FindSeed.find(preview, 1, {"success": success})
			var played := _state({"seed": seed_value})
			var by_hand := _state({"seed": seed_value})
			rows.append(["answer", RivalActions.act(played, id, "vendex", 1), OK])
			RivalActions.apply(by_hand, id, "vendex", Dice.roll(preview, 1, by_hand.rng))
			rows.append(["%s, success %s" % [id, success], played.snapshot(), by_hand.snapshot()])
	return _compare(rows)


# --- A1 ---

func test_a1a_the_preview_in_guarded() -> String:
	var preview := _preview(_state({"stance": "guarded"}), "assess", "vendex")
	return _compare([
		["A1a", [preview["base_dice"], preview["difficulty"], preview["boosts_available"]], [3, 2, 1]],
		["options", _options(preview), [[3, 1.0 / 2], [4, 11.0 / 16]]],
	])


func test_a1b_the_preview_in_wary() -> String:
	var preview := _preview(_state(), "assess", "vendex")
	return _compare([
		["parts", preview["parts"],
				[{"source": "foresight", "amount": 3}, {"source": "stance:wary", "amount": 2}]],
		["options", _options(preview), [[5, 26.0 / 32], [6, 57.0 / 64]]],
	])


func test_a1c_a_success() -> String:
	var state := _acted("assess", "vendex", 0, true)
	return _compare([
		["Evidence", _records(state, "evidence"), [0, 1, 0]],
		["actions", state.actions_left, 2],
		["Regard", _records(state, "regard"), [1, -1, 0]],
	])


func test_a1d_a_failure_with_an_apprenti() -> String:
	var state := _acted("assess", "vendex", 1, false)
	return _compare([
		["Evidence", _records(state, "evidence"), [0, 0, 0]],
		["Apprenti, busy, actions", [state.wizard.apprenti, state.wizard.busy, state.actions_left],
				[1, 1, 2]],
		["log", Fixtures.entries(state), [
			"actions 3 to 2 action:assess", "busy 0 to 1 boost:assess", "roll action:assess",
		]],
	])


func test_a1e_a_finished_rival() -> String:
	var state := _state({"finished": [false, true, false]})
	var problem := _refused(state, "assess", "vendex", 0, "finished")
	if problem != "":
		return problem
	return _compare([["verum", RivalActions.act(state, "assess", "verum", 0), OK]])


func test_a1f_more_evidence_than_needed() -> String:
	var state := _state({"evidence": [0, 2, 0], "known": [0, 2, 0]})
	_apply(state, "assess", "vendex", 0, SUCCESS)
	return _compare([["Evidence", _records(state, "evidence"), [0, 3, 0]]])


func test_a1g_three_times() -> String:
	var state := _state()
	for i in 3:
		_apply(state, "assess", "vendex", 0, SUCCESS)
	return _compare([
		["Evidence", _records(state, "evidence"), [0, 3, 0]],
		["actions", state.actions_left, 0],
	])


func test_a1h_not_a_rival() -> String:
	return _refused(_state(), "assess", "indago", 0, "unknown")


func test_a1i_no_actions_comes_first() -> String:
	return _refused(_state({"finished": [false, true, false], "actions": 0}),
			"assess", "vendex", 0, "no_actions")


func test_r7f_the_koinon() -> String:
	var wary := [{"source": "foresight", "amount": 3}, {"source": "stance:wary", "amount": 2}]
	var rows := []
	for row: Array in [
		["led", 3, wary + [{"source": "arena:koinon", "amount": 1}], [6, 57.0 / 64]],
		["not led", 2, wary, [5, 26.0 / 32]],
	]:
		var preview := _preview(Fixtures.state("G", {"koinon": [row[1], 0, 0, 0]}), "assess", "vendex")
		rows.append([row[0] + " parts", preview["parts"], row[2]])
		rows.append([row[0], _options(preview)[0], row[3]])
	return _compare(rows)


# --- A2 ---

func test_a2a_the_preview() -> String:
	return _compare([["options", _options(_preview(_state(), "court", "vendex")),
			[[3, 1.0 / 2], [4, 11.0 / 16], [5, 26.0 / 32]]]])


func test_a2b_stances_that_hurt() -> String:
	var rows := []
	for stance: String in ["aggressive", "studious"]:
		var preview := _preview(_state({"stance": stance}), "court", "vendex")
		rows.append([stance, _options(preview)[0], [2, 1.0 / 4]])
	return _compare(rows)


func test_a2c_a_success_stops_the_scheme() -> String:
	var state := _acted("court", "vendex", 0, true)
	var rows := [
		["Regard", _records(state, "regard"), [1, 0, 0]],
		["actions", state.actions_left, 2],
	]
	var from := state.game_log.public_count()
	state.enter(3, "rivals")
	RivalTurn.run(state)
	for entry: Dictionary in state.game_log.public_entries().slice(from):
		rows.append(["nobody schemes", entry["why"].begins_with("rival:"), true])
	return _compare(rows)


func test_a2d_a_failure_with_allies() -> String:
	var state := _acted("court", "vendex", 2, false)
	return _compare([
		["Regard", _records(state, "regard"), [1, -1, 0]],
		["Allies", state.wizard.allies, 0],
	])


func test_a2e_regard_at_the_limit() -> String:
	var state := _state({"regard": [3, -1, 0]})
	var problem := _refused(state, "court", "verum", 0, "at_limit")
	return problem if problem != "" else _compare([["actions", state.actions_left, 3]])


func test_a2f_up_to_the_limit() -> String:
	var state := _state({"regard": [2, -1, 0]})
	_apply(state, "court", "verum", 0, SUCCESS)
	var problem := _refused(state, "court", "verum", 0, "at_limit")
	return problem if problem != "" else _compare([["Regard", _records(state, "regard"), [3, -1, 0]]])


func test_a2g_a_finished_rival() -> String:
	var state := _acted("court", "vendex", 0, true, {"finished": [false, true, false]})
	return _compare([["Regard", _records(state, "regard"), [1, 0, 0]]])


func test_a2h_twice() -> String:
	var state := _state()
	for i in 2:
		_apply(state, "court", "vendex", 0, SUCCESS)
	return _compare([
		["Regard", _records(state, "regard"), [1, 1, 0]],
		["actions", state.actions_left, 1],
	])


# --- K3 and D3 ---

func test_k3a_the_log_of_assess() -> String:
	var state := _acted("assess", "vendex", 0, true)
	var learned: Dictionary = state.game_log.public_entries().back()
	return _compare([
		["log", Fixtures.entries(state), [
			"actions 3 to 2 action:assess",
			"roll action:assess",
			"vendex evidence 0 to 1 action:assess",
			"learned vendex action:assess",
		]],
		["learned", [learned["what"], learned["value"]], ["agenda_kind", "actuative"]],
	])


func test_k3b_the_log_of_court() -> String:
	return _compare([["log", Fixtures.entries(_acted("court", "vendex", 1, true)), [
		"actions 3 to 2 action:court",
		"allies 2 to 1 boost:court",
		"roll action:court",
		"vendex regard -1 to 0 action:court",
	]]])


func test_d3c_the_line_changes_at_once() -> String:
	var state := _state()
	var before := state.snapshot()
	var first := _line(state, "vendex")
	var unchanged := state.snapshot()
	_apply(state, "court", "vendex", 0, SUCCESS)
	return _compare([
		["before", first, "You need not speak up. I heard you the first time."],
		["reading", unchanged, before],
		["after", _line(state, "vendex"), "The lower vault is shut. Was there something else?"],
	])


# --- Helpers ---

func _state(changes: Dictionary = {}) -> GameState:
	return Fixtures.state("V", changes)


func _entry(state: GameState, id: String, choice: String) -> Dictionary:
	for entry in RivalActions.entries(state):
		if entry["id"] == id and entry["choice"] == choice:
			return entry
	return {}


func _preview(state: GameState, id: String, choice: String) -> Dictionary:
	return _entry(state, id, choice)["preview"]


## The dice and the chance for each number of boosts.
func _options(preview: Dictionary) -> Array:
	return preview["options"].map(
			func(option: Dictionary) -> Array: return [option["dice"], option["chance"]])


## V with the changes after the whole command, with a seed that gives the outcome.
func _acted(id: String, choice: String, boosts: int, success: bool,
		changes: Dictionary = {}) -> GameState:
	var found := FindSeed.find(_preview(_state(changes), id, choice), boosts, {"success": success})
	var state := _state(changes.merged({"seed": found}))
	var answer := RivalActions.act(state, id, choice, boosts)
	if answer != OK:
		push_error("%s %s: %s" % [id, choice, answer])
	return state


## The action on a given state, with every die showing one face.
func _apply(state: GameState, id: String, choice: String, boosts: int, face: int) -> void:
	RivalActions.apply(state, id, choice,
			Fixtures.all_of(_preview(state, id, choice), boosts, face))


## "" if the command is refused with that reason, its entry says the same unless the
## boosts are at fault, and nothing has changed: the snapshot holds the generator's
## state and both logs.
func _refused(state: GameState, id: String, choice: String, boosts: int, reason: String) -> String:
	var before := state.snapshot()
	var over := state.step_over
	var entry := _entry(state, id, choice)
	var shown := "" if reason == "bad_boosts" else reason
	if not entry.is_empty() and (entry["reason"] != shown or entry["available"] != (shown == "")):
		return "the entry for %s: %s, expected '%s'" % [id, entry, shown]
	return _compare([
		["%s %s" % [id, choice], RivalActions.act(state, id, choice, boosts),
				{"ok": false, "reason": reason}],
		["state after " + reason, state.snapshot(), before],
		["over after " + reason, state.step_over, over],
	])


## One field of all three rivals.
func _records(state: GameState, field: String) -> Array:
	return state.rivals.records.map(func(record: Dictionary) -> Variant: return record[field])


## The text of the line a rival says now.
func _line(state: GameState, id: String) -> String:
	for entry: Dictionary in state.data.rivals["rivals"]:
		if entry["id"] == id:
			return entry["lines"][state.rivals.band(id)][state.rivals.line(state, id)]
	return ""


## Each row is what it is about, what was found and what was expected.
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: %s, expected %s" % row
	return ""

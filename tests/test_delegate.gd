extends RefCounted
## Delegate: S4a to S4g and L1d of hub/specs/season-and-stances.md.

const OK := {"ok": true, "reason": ""}


func test_s4a_aether() -> String:
	var state := _state()
	var answer := Delegate.run(state, "aether")
	return _compare([
		["answer", answer, OK],
		["numbers", _numbers(state, ["aether", "apprenti", "busy", "actions"]), [4, 1, 1, 3]],
		["step", Fixtures.at(state, "actions"), true],
	])


func test_s4b_resources() -> String:
	var state := _state()
	var answer := Delegate.run(state, "resources")
	return _compare([
		["answer", answer, OK],
		["numbers", _numbers(state, ["resources", "busy"]), [3, 1]],
	])


func test_s4c_all_busy() -> String:
	var state := _state({"apprenti": 2, "busy": 2})
	var problem := _refused(state, "aether", "all_busy")
	if problem != "":
		return problem
	return _compare([
		["aether", state.wizard.aether, 3],
		["step", Fixtures.at(state, "delegate"), true],
		["skip", Delegate.skip(state), OK],
		["step after", Fixtures.at(state, "actions"), true],
	])


func test_s4d_none_held() -> String:
	return _refused(_state({"apprenti": 0}), "aether", "none_held")


func test_s4e_at_limit() -> String:
	var state := _state({"aether": 10})
	var problem := _refused(state, "aether", "at_limit")
	if problem != "":
		return problem
	return _compare([
		["resources", Delegate.run(state, "resources"), OK],
		["number", state.wizard.resources, 3],
	])


func test_s4f_once_a_season() -> String:
	var state := _state({"apprenti": 3})
	Delegate.run(state, "aether")
	var problem := _refused(state, "aether", "wrong_step")
	if problem != "":
		return problem
	return _compare([["numbers", _numbers(state, ["aether", "busy"]), [4, 1]]])


func test_s4g_skip() -> String:
	var state := _state()
	var before := state.snapshot()
	var answer := Delegate.skip(state)
	return _compare([
		["answer", answer, OK],
		["state", state.snapshot(), before],
		["step", Fixtures.at(state, "actions"), true],
	])


func test_l1d_the_log() -> String:
	var state := _state()
	Delegate.run(state, "resources")
	return _compare([["log", Fixtures.entries(state),
			["resources 2 to 3 delegate", "busy 0 to 1 delegate"]]])


## The first reason in the order of A2 and S4, each on a state where the later ones
## are true as well.
func test_refused_commands_change_nothing() -> String:
	var over := _state({"apprenti": 0, "aether": 10})
	over.finish("expelled")
	for row: Array in [
		[over, "dance", "game_over"],
		[_state({"step": "actions", "apprenti": 0}), "dance", "wrong_step"],
		[_state({"apprenti": 0}), "prestige", "unknown"],
		[_state({"apprenti": 0}), "", "unknown"],
		[_state({"apprenti": 0, "aether": 10}), "aether", "none_held"],
		[_state({"busy": 1, "aether": 10}), "aether", "all_busy"],
		[_state({"resources": 10}), "resources", "at_limit"],
	]:
		var problem := _refused(row[0], row[1], row[2])
		if problem != "":
			return problem
	for row: Array in [[over, "game_over"], [_state({"step": "actions"}), "wrong_step"]]:
		var state: GameState = row[0]
		var before := state.snapshot()
		var problem := _compare([
			["skip", Delegate.skip(state), {"ok": false, "reason": row[1]}],
			["state after skip", state.snapshot(), before],
			["over after skip", state.step_over, false],
		])
		if problem != "":
			return problem
	return ""


func test_entries() -> String:
	var state := _state({"resources": 10})
	var before := state.snapshot()
	var entries := Delegate.entries(state)
	return _compare([
		["entries", entries, [
			{"id": "delegate", "choice": "aether", "available": true, "reason": "",
					"gives": {"aether": 1}, "after": {"aether": 4}},
			{"id": "delegate", "choice": "resources", "available": false, "reason": "at_limit",
					"gives": {"resources": 1}, "after": {"resources": 10}},
		]],
		["state", state.snapshot(), before],
	])


## The screen reads the entries at any time, before there is a wizard too.
func test_entries_before_the_wizard() -> String:
	var state := GameState.make(Fixtures.data(), RandomNumberGenerator.new())
	for entry in Delegate.entries(state):
		if entry["reason"] != "wrong_step" or entry["after"] != {}:
			return str(entry)
	return ""


# --- Helpers ---

func _state(changes: Dictionary = {}) -> GameState:
	return Fixtures.state("F", {"step": "delegate"}.merged(changes, true))


## "" if the command is refused with that reason, its entry says the same, and nothing
## has changed: the snapshot holds the generator's state and both logs.
func _refused(state: GameState, what: String, reason: String) -> String:
	var before := state.snapshot()
	var over := state.step_over
	for entry in Delegate.entries(state):
		if entry["choice"] == what and (entry["reason"] != reason or entry["available"]):
			return "the entry for %s: %s, expected %s" % [what, entry, reason]
	return _compare([
		[what, Delegate.run(state, what), {"ok": false, "reason": reason}],
		["state after " + reason, state.snapshot(), before],
		["over after " + reason, state.step_over, over],
	])


func _numbers(state: GameState, ids: Array) -> Array:
	return ids.map(func(id: String) -> int: return state.value("player", id, ""))


## Each row is what it is about, what was found and what was expected.
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: %s, expected %s" % row
	return ""

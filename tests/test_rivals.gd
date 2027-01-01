extends RefCounted
## V2a to V2h, S4a to S4f, K1a to K1j, D3a and D3b of hub/specs/rivals.md, and the
## table of K2. `view()` is read through Rivals.public_part.

const IDS: Array[String] = ["verum", "vendex", "rutilis"]


func test_v2a_to_v2f_least_and_most() -> String:
	var rows := []
	for row: Array in [
		["V2a", [1, -1, 0], "vendex", "verum"],
		["V2b", [0, 0, 0], "verum", "verum"],
		["V2c", [1, -2, -2], "vendex", "verum"],
		["V2d", [-1, 2, 2], "verum", "vendex"],
		["V2e", [-1, 0, -1], "verum", "vendex"],
		["V2f", [-3, 3, 0], "verum", "vendex"],
	]:
		var rivals := Fixtures.state("V", {
			"regard": row[1], "finished": [row[0] == "V2f", row[0] == "V2f", false],
		}).rivals
		rows.append([row[0] + " least", rivals.least(), row[2]])
		rows.append([row[0] + " most", rivals.most(), row[3]])
	return _compare(rows)


func test_v2g_v2h_limits_of_regard() -> String:
	var rows := []
	# The Regard before, what is due, and the Regard and amount after.
	for row: Array in [["V2g", 2, 2, 3, 1], ["V2h", -2, -2, -3, -1]]:
		var state := Fixtures.state("V", {"regard": [1, row[1], 0]})
		var changed := state.change_regard("vendex", row[2], "test")
		var entry: Dictionary = state.game_log.public_entries()[0]
		rows.append([row[0], [state.rivals.of("vendex")["regard"], changed], [row[3], row[4]]])
		rows.append([row[0] + " entry", [entry["who"], entry["due"], entry["amount"]],
				["vendex", row[2], row[4]]])
	return _compare(rows)


func test_s4a_to_s4f_schemer() -> String:
	var rows := []
	for row: Array in [
		["S4a", [1, -1, 0], "vendex"],
		["S4b", [0, 0, 0], ""],
		["S4c", [-1, -1, -1], "verum"],
		["S4d", [0, -2, -2], "vendex"],
		["S4e", [-1, -3, -2], "vendex"],
		["S4f", [-1, 0, 1], "verum"],
	]:
		var state := Fixtures.state("V", {
			"regard": row[1], "finished": [row[0] == "S4f", false, false],
		})
		rows.append([row[0], state.rivals.schemer(), row[2]])
	return _compare(rows)


func test_k1a_the_kind_is_learned() -> String:
	var state := Fixtures.state("V")
	var before := state.rivals.public_part(state)
	state.change_evidence("vendex", 1, "test")
	var after := state.rivals.public_part(state)
	return _compare([
		["numbers", _numbers(state, "vendex"), [1, 1]],
		["vendex", _agenda(state, "vendex"), ["actuative", ""]],
		["before", [before[1]["agenda_kind"], before[1]["agenda"]], ["", ""]],
		["verum", after[0], before[0]],
		["rutilis", after[2], before[2]],
		["log", Fixtures.entries(state), ["vendex evidence 0 to 1 test", "learned vendex test"]],
	])


func test_k1b_scholarly() -> String:
	var state := Fixtures.state("V")
	state.change_evidence("verum", 1, "test")
	return _compare([["verum", _agenda(state, "verum"), ["scholarly", ""]]])


func test_k1c_k1d_k1e_never_forgotten() -> String:
	var state := Fixtures.state("V")
	state.change_evidence("vendex", 1, "test")
	state.change_evidence("vendex", 1, "test")
	var rows := [
		["K1c numbers", _numbers(state, "vendex"), [2, 2]],
		["K1c view", _agenda(state, "vendex"), ["actuative", "grand_councilor"]],
	]
	state.change_evidence("vendex", -2, "motion:censure")
	rows.append(["K1d numbers", _numbers(state, "vendex"), [0, 2]])
	rows.append(["K1d view", _agenda(state, "vendex"), ["actuative", "grand_councilor"]])
	var logged := state.game_log.public_count()
	state.change_evidence("vendex", 1, "test")
	rows.append(["K1e numbers", _numbers(state, "vendex"), [1, 2]])
	rows.append(["K1e log", Fixtures.entries(state, logged), ["vendex evidence 0 to 1 test"]])
	return _compare(rows)


func test_k1f_both_at_once() -> String:
	var state := Fixtures.state("V")
	state.change_evidence("vendex", 2, "action:assess")
	var entries := state.game_log.public_entries()
	if entries.size() != 3:
		return "%d entries" % entries.size()
	var common := {
		"kind": "learned", "season": 3, "step": "actions", "who": "vendex", "why": "action:assess",
	}
	return _compare([
		["numbers", _numbers(state, "vendex"), [2, 2]],
		["the kind", entries[1], common.merged({"what": "agenda_kind", "value": "actuative"})],
		["the Agenda", entries[2], common.merged({"what": "agenda", "value": "grand_councilor"})],
	])


func test_k1g_no_maximum() -> String:
	var state := Fixtures.state("V")
	for i in 12:
		state.change_evidence("vendex", 1, "test")
	return _compare([["numbers", _numbers(state, "vendex"), [12, 2]]])


func test_k1h_the_plan_is_not_shown() -> String:
	var state := Fixtures.state("V", {"plan": [0, 3, 0]})
	state.change_evidence("vendex", 2, "test")
	var shown := state.rivals.public_part(state)
	var without_plan := Fixtures.state("V")
	without_plan.change_evidence("vendex", 2, "test")
	return _compare([
		["the field", shown.any(func(rival: Dictionary) -> bool: return rival.has("plan")), false],
		["the same as with plan 0", shown, without_plan.rivals.public_part(without_plan)],
	])


func test_k1i_no_conclusions() -> String:
	var state := Fixtures.state("V")
	state.change_evidence("vendex", 2, "test")
	state.change_evidence("verum", 2, "test")
	return _compare([["rutilis", _agenda(state, "rutilis"), ["", ""]]])


func test_k1j_finished_rival() -> String:
	var state := Fixtures.state("V", {"finished": [false, true, false], "evidence": [0, 1, 0]})
	state.change_evidence("vendex", 1, "test")
	return _compare([
		["Evidence", state.rivals.of("vendex")["evidence"], 2],
		["log", Fixtures.entries(state), ["vendex evidence 1 to 2 test"]],
	])


func test_k2_what_can_be_read() -> String:
	var hidden := Fixtures.state("V")
	var finished := Fixtures.state("V", {"finished": [true, false, false]})
	var over := Fixtures.state("V", {"plan": [1, 2, 3]})
	over.finish("time_up_seated")
	var plans := over.rivals.public_part(over).map(
			func(rival: Dictionary) -> int: return rival["plan"])
	return _compare([
		["verum", hidden.rivals.public_part(hidden)[0], {
			"id": "verum", "regard": 1, "evidence": 0, "known": 0, "finished": false, "votes": 1,
			"band": "middling", "line": 0, "agenda_kind": "", "agenda": "",
		}],
		["finished", finished.rivals.public_part(finished)[0], {
			"id": "verum", "regard": 1, "evidence": 0, "known": 0, "finished": true, "votes": 2,
			"band": "middling", "line": 0, "agenda_kind": "scholarly", "agenda": "canto_magica",
		}],
		["the others", _agenda(finished, "vendex") + _agenda(finished, "rutilis"), ["", "", "", ""]],
		["over, verum", _agenda(over, "verum"), ["scholarly", "canto_magica"]],
		["over, vendex", _agenda(over, "vendex"), ["actuative", "grand_councilor"]],
		["over, rutilis", _agenda(over, "rutilis"), ["scholarly", "forbidden_arts"]],
		["over, plans", plans, [1, 2, 3]],
	])


func test_public_part_is_a_copy() -> String:
	var state := Fixtures.state("V")
	var before := state.snapshot()
	for rival: Dictionary in state.rivals.public_part(state):
		rival["regard"] = 3
	return _compare([["state", state.snapshot(), before]])


func test_d3a_bands() -> String:
	var found := []
	for regard in range(-3, 4):
		found.append(Fixtures.state("V", {"regard": [0, regard, 0]}).rivals.band("vendex"))
	return _compare([["bands", found,
			["low", "low", "low", "middling", "middling", "high", "high"]]])


func test_d3b_lines() -> String:
	var found := []
	var texts := []
	for season in [1, 2, 3]:
		var state := Fixtures.state("V", {"season": season})
		var place := state.rivals.line(state, "vendex")
		found.append(place)
		texts.append(state.data.rivals["rivals"][1]["lines"]["low"][place])
	var first := "You need not speak up. I heard you the first time."
	var second := "I have counted the keys again. I do that when you visit."
	return _compare([["places", found, [0, 1, 0]], ["lines", texts, [first, second, first]]])


func test_ids_and_unknown_id() -> String:
	var rivals := Rivals.new()
	rivals.ids().clear()
	return _compare([
		["ids", rivals.ids(), IDS],
		["unknown", rivals.of("indago"), {}],
		["refused", rivals.change_regard("indago", 1), {"ok": false, "amount": 0}],
		["refused Evidence", rivals.change_evidence("indago", 1), {"ok": false, "amount": 0}],
	])


## Evidence and known.
func _numbers(state: GameState, id: String) -> Array:
	return [state.rivals.of(id)["evidence"], state.rivals.of(id)["known"]]


## The kind and the Agenda, as they may be read.
func _agenda(state: GameState, id: String) -> Array:
	var shown := state.rivals.public_part(state)[IDS.find(id)]
	return [shown["agenda_kind"], shown["agenda"]]


## Each row is what it is about, what was found and what was expected.
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: %s, expected %s" % row
	return ""

extends RefCounted
## S1a to S1h, S2b, V1a to V1d, V1f and V1g of hub/specs/scrutiny-and-tribunals.md.
## Backlash is in test_rolls.gd.


func test_s1a_starts_at_zero() -> String:
	var state := GameState.make(Fixtures.data(), RandomNumberGenerator.new())
	return _compare([["new game", state.scrutiny.value, 0]])


func test_s1b_to_s1h_limits() -> String:
	var rows := []
	# The number before, the changes, the number after each, the amount of each.
	for row: Array in [
		["S1b", 2, [1], [3], [1]],
		["S1c", 5, [2], [6], [1]],
		["S1d", 6, [1], [6], [0]],
		["S1e", 1, [-2], [0], [-1]],
		["S1f", 0, [-1], [0], [0]],
		["S1g", 6, [2, -1], [6, 5], [0, -1]],
		["S1h", 0, [-1, 1], [0, 1], [0, 1]],
	]:
		var state := Fixtures.state("T", {"scrutiny": row[1]})
		for i in row[2].size():
			var changed := state.change_scrutiny(row[2][i], "test")
			rows.append([row[0], [state.scrutiny.value, changed], [row[3][i], row[4][i]]])
		var amounts := state.game_log.public_entries().map(
				func(entry: Dictionary) -> int: return entry["amount"])
		rows.append([row[0] + " log", amounts, row[4]])
	return _compare(rows)


## The approaches count from 1 in the spec and from 0 here (rules-code.md, row 24).
func test_s2b_challenges_that_change_scrutiny() -> String:
	var expected := {
		"ithgar_restrictions:1": ["magery", 0, 1],
		"device_of_ars:2": ["potence", 0, 2],
		"sealed_granary:0": ["magery", 0, 1],
		"legions_unpaid:2": ["potence", 1, 1],
		"child_from_lothren:0": ["magery", 0, 1],
		"vault_of_vendex:1": ["foresight", 0, 1],
		"vault_of_vendex:2": ["magery", 1, 2],
		"reality_snaps_back:0": ["magery", 0, 1],
		"reality_snaps_back:1": ["none", -1, 0],
	}
	var found := {}
	for challenge: Dictionary in Fixtures.data().challenges:
		for i in challenge["approaches"].size():
			var approach: Dictionary = challenge["approaches"][i]
			if approach["success"].has("scrutiny") or approach["failure"].has("scrutiny"):
				found["%s:%d" % [challenge["id"], i]] = [approach["trait"],
						approach["success"].get("scrutiny", 0), approach["failure"].get("scrutiny", 0)]
	return _compare([["approaches", found, expected]])


func test_v1_warning() -> String:
	var rows := []
	for row: Array in [
		["V1a", {"scrutiny": 3}, "", 0],
		["V1b", {"scrutiny": 4}, "near", 0],
		["V1c", {}, "due", 1],
		["V1d", {"scrutiny": 6}, "due", 2],
		["V1f", {"season": 8}, "", 0],
		["V1g", {"step": "council", "sitting": true}, "", 0],
		["before season 1", {"season": 0, "step": "setup"}, "", 0],
	]:
		var state := Fixtures.state("T", {"step": "actions"}.merged(row[1], true))
		rows.append([row[0], state.scrutiny.warning(state), {"level": row[2], "to_lose": row[3]}])
	var over := Fixtures.state("T", {"step": "actions"})
	over.finish("agenda_completed")
	rows.append(["game over", over.scrutiny.warning(over), {"level": "", "to_lose": 0}])
	return _compare(rows)


## T1, as far as it is a question to Scrutiny.
func test_is_due() -> String:
	var found := []
	for number in range(0, 7):
		found.append(Fixtures.state("T", {"scrutiny": number}).scrutiny.is_due())
	return _compare([["from 0 to 6", found, [false, false, false, false, false, true, true]]])


## Each row is what it is about, what was found and what was expected.
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: %s, expected %s" % row
	return ""

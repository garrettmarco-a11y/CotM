extends RefCounted
## C7a to C7o of hub/specs/council-and-motions.md.


func test_c7a_to_c7h_count() -> String:
	var rows := []
	for row: Array in [
		["C7a", 1, 0, 0, true], ["C7b", 0, 0, 0, false], ["C7c", 2, 2, 0, false],
		["C7d", 3, 2, 0, true], ["C7e", 3, 0, 4, false], ["C7f", 4, 0, 4, true],
		["C7g", 4, 4, 4, false],
	]:
		var ballots := []
		for i: int in row[1]:
			ballots.append({"who": "a", "side": "for", "votes": 1})
		for i: int in row[2]:
			ballots.append({"who": "b", "side": "against", "votes": 1})
		rows.append([row[0], Votes.count(ballots, row[3]),
				{"votes_for": row[1], "votes_against": row[2], "passes": row[4]}])
	rows.append(["C7h", Votes.count([
		{"who": "a", "side": "for", "votes": 2},
		{"who": "b", "side": "abstain", "votes": 2},
		{"who": "c", "side": "against", "votes": 1},
		{"who": "d", "side": "against", "votes": 1},
	]), {"votes_for": 2, "votes_against": 2, "passes": false}])
	return _compare(rows)


func test_c7i_to_c7n_follows() -> String:
	var rows := []
	for row: Array in [
		["C7i", [2, 0, 0, 0], true], ["C7j", [2, 0, 1, 0], true], ["C7k", [2, 0, 2, 0], false],
		["C7l", [1, 0, 0, 0], false], ["C7m", [3, 2, 2, 2], true], ["C7n", [4, 0, 5, 0], false],
	]:
		var state := Fixtures.state("C", {"aedilis": row[1]})
		rows.append([row[0], Votes.follows_player(state, "aedilis"), row[2]])
		rows.append([row[0] + " role", Votes.role(state, "aedilis"), "follows" if row[2] else "unled"])
	return _compare(rows)


func test_c7o_led_orders_do_not_follow() -> String:
	var state := Fixtures.state("C", {"verum": [10, 2, 0, 0], "ars": [10, 0, 0, 0]})
	return _compare([
		["verum", Votes.follows_player(state, "verum"), false],
		["ars", Votes.follows_player(state, "ars"), false],
		["role of verum", Votes.role(state, "verum"), "rival"],
		["role of ars", Votes.role(state, "ars"), "player"],
	])


func test_only_an_order_follows() -> String:
	var state := Fixtures.state("C", {"kem": [10, 0, 0, 0]})
	var early := GameState.make(Fixtures.data(), RandomNumberGenerator.new())
	return _compare([
		["a region", Votes.follows_player(state, "kem"), false],
		["before the wizard", Votes.follows_player(early, "indago"), false],
		["its role", Votes.role(early, "indago"), "unled"],
	])


func test_votes_of_a_rival() -> String:
	var state := Fixtures.state("C", {"finished": [false, true, false]})
	return _compare([
		["verum", Votes.rival_votes(state, "verum"), 1],
		["vendex", Votes.rival_votes(state, "vendex"), 2],
	])


## Each row is what it is about, what was found and what was expected.
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: %s, expected %s" % row
	return ""

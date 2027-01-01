extends RefCounted
## Q3 of hub/specs/rules-code.md: what is foreseen is what then happens. And the form
## of the steps, H8 of challenges.md and C9 of council-and-motions.md.

const FIELDS: Array[String] = ["who", "what", "where", "before", "after", "amount", "due"]


func test_steps() -> String:
	var found := Effects.steps({"invest": 2, "clue": 1, "regard": -1, "aether": 3}, "kem", "vendex")
	return _compare([["steps", found, [
		{"what": "influence", "amount": 2, "where": "kem", "who": "player"},
		{"what": "evidence", "amount": 1, "where": "", "who": "vendex"},
		{"what": "regard", "amount": -1, "where": "", "who": "vendex"},
		{"what": "aether", "amount": 3, "where": "", "who": "player"},
	]]])


func test_motion_steps() -> String:
	var found := Effects.motion_steps([
		{"what": "influence", "where": "roth", "who": "most", "amount": 1},
		{"what": "scrutiny", "amount": 1, "at_least": 2},
		{"what": "regard", "who": "highest", "amount": 1},
	])
	return _compare([["steps", found, [
		{"what": "influence", "amount": 1, "where": "roth", "who": "most"},
		{"what": "scrutiny", "amount": 1, "where": "", "who": "player", "at_least": 2},
		{"what": "regard", "amount": 1, "where": "", "who": "highest"},
	]]])


## The changes of C9 that depend on whom a word means, and on `at_least`.
func test_whom_a_motion_concerns() -> String:
	var rows := []
	for row: Array in [
		["envoys", {"ithgar": [1, 0, 3, 10]}, [
			"influence ithgar 1 to 2 test", "vendex influence ithgar 3 to 4 test",
			"rutilis influence ithgar 10 to 10 test"]],
		["envoys", {}, []],
		["inquiry", {"scrutiny": 1}, []],
		["inquiry", {"scrutiny": 2}, ["scrutiny 2 to 3 test"]],
		["roads", {"roth": [3, 1, 0, 3]}, [
			"influence roth 3 to 4 test", "rutilis influence roth 3 to 4 test"]],
		["roads", {"roth": [1, 0, 4, 0]}, ["vendex influence roth 4 to 5 test"]],
		["roads", {}, []],
		["honour", {"regard": [-1, 2, 2]}, ["vendex regard 2 to 3 test", "prestige 2 to 3 test"]],
		["honour", {"regard": [3, 2, 2]}, ["verum regard 3 to 3 test", "prestige 2 to 3 test"]],
	]:
		var state := Fixtures.state("C", row[1])
		Effects.apply(state, Effects.motion_steps(_motion(row[0])["effects"]), "test")
		rows.append(["%s with %s" % [row[0], row[1]], Fixtures.entries(state), row[2]])
	return _compare(rows)


func test_q3_every_approach() -> String:
	var tried := 0
	for name: String in ["K", "C"]:
		for level in _levels():
			for challenge: Dictionary in Fixtures.data().challenges:
				var place: String = challenge["arena"]
				if place in ["own_order", "rival"]:
					place = "ars"
				for approach: Dictionary in challenge["approaches"]:
					for outcome: String in ["success", "failure"]:
						var state := Fixtures.state(name, level)
						var list := Effects.steps(approach[outcome], place, state.rivals.least())
						var fault := _foreseen_is_done(state, list)
						if fault != "":
							return "%s, %s, %s: %s" % [name, challenge["id"], outcome, fault]
						tried += 1
	return "" if tried == 2 * _levels().size() * 30 * 2 else "%d tried" % tried


func test_q3_every_motion() -> String:
	var levels := _levels()
	levels.append({"ithgar": [1, 0, 3, 10], "roth": [3, 1, 3, 2], "regard": [1, 2, 2]})
	for name: String in ["K", "C"]:
		for level in levels:
			for motion: Dictionary in Fixtures.data().motions["motions"]:
				var state := Fixtures.state(name, level)
				var fault := _foreseen_is_done(state, Effects.motion_steps(motion["effects"]))
				if fault != "":
					return "%s, %s: %s" % [name, motion["id"], fault]
	return ""


## Each step is judged by the numbers that those before it leave.
func test_q3_steps_that_depend_on_earlier_ones() -> String:
	var lists := [
		[{"what": "scrutiny", "amount": 1}, {"what": "scrutiny", "amount": 1, "at_least": 3}],
		[{"what": "scrutiny", "amount": -1}, {"what": "scrutiny", "amount": 1, "at_least": 2}],
		[{"what": "influence", "where": "kem", "who": "present", "amount": -1},
			{"what": "influence", "where": "kem", "who": "most", "amount": 2},
			{"what": "influence", "where": "kem", "who": "present", "amount": 1}],
		[{"what": "regard", "who": "highest", "amount": -2},
			{"what": "regard", "who": "highest", "amount": 1}],
	]
	for list: Array in lists:
		var state := Fixtures.state("C", {"kem": [1, 2, 2, 0]})
		var fault := _foreseen_is_done(state, Effects.motion_steps(list))
		if fault != "":
			return "%s: %s" % [list, fault]
	return ""


func test_foresee_after_a_price() -> String:
	var state := Fixtures.state("K", {"aether": 9})
	var before := state.snapshot()
	var list := Effects.steps({"aether": 5, "scrutiny": 1, "apprenti": 1})
	var price := {"influence": 2, "aether": 1, "scrutiny": 2}
	var foreseen := Effects.foresee(state, list, price)
	var unchanged := state.snapshot() == before
	state.pay(price, "price")
	var logged := state.game_log.public_count()
	Effects.apply(state, list, "test")
	return _compare([
		["the state is unchanged", unchanged, true],
		["as applied", foreseen, _changes(state, logged)],
		["aether", [foreseen[0]["before"], foreseen[0]["after"]], [8, 10]],
		["what is missing leaves 0", Effects.foresee(Fixtures.state("K", {"aether": 0}),
				Effects.steps({"aether": 2}), {"aether": 1})[0]["before"], 0],
		["Apprenti only become busy", Effects.foresee(Fixtures.state("K"),
				Effects.steps({"apprenti": 1}), {"apprenti": 1})[0]["before"], 1],
	])


func test_lasting_income_and_agenda_steps() -> String:
	var state := Fixtures.state("K", {"aether_income": 2})
	var fault := _foreseen_is_done(state, Effects.steps({"aether_income": 1, "agenda_steps": 1}))
	return fault if fault != "" else _compare([
		["log", Fixtures.entries(state), ["aether_income 2 to 3 test", "agenda_steps 0 to 1 test"]],
	])


## As they are, every number at its highest, and every number at its lowest.
func _levels() -> Array[Dictionary]:
	var highest := {"scrutiny": 6, "regard": [3, 3, 3], "evidence": [9, 9, 9], "busy": 10}
	var lowest := {"scrutiny": 0, "regard": [-3, -3, -3], "busy": 0}
	for id in Wizard.BACKGROUNDS:
		highest[id] = 10
		lowest[id] = 0
	for arena in Balance.ARENAS:
		highest[arena] = [10, 10, 10, 10]
		lowest[arena] = [0, 0, 0, 0]
	return [{}, highest, lowest]


func _foreseen_is_done(state: GameState, list: Array) -> String:
	var before := state.snapshot()
	var foreseen := Effects.foresee(state, list)
	if state.snapshot() != before:
		return "foreseeing changed the state"
	Effects.apply(state, list, "test")
	var done := _changes(state, 0)
	return "" if foreseen == done else "foreseen %s, done %s" % [foreseen, done]


## The changes logged, without those of `busy`, as foresee() gives them.
func _changes(state: GameState, from: int) -> Array:
	var changes := []
	for entry: Dictionary in state.game_log.public_entries().slice(from):
		if entry["kind"] == "change" and entry["what"] != "busy":
			var change := {}
			for field in FIELDS:
				change[field] = entry[field]
			changes.append(change)
	return changes


func _motion(id: String) -> Dictionary:
	for motion: Dictionary in Fixtures.data().motions["motions"]:
		if motion["id"] == id:
			return motion
	return {}


## Each row is what it is about, what was found and what was expected.
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: %s, expected %s" % row
	return ""

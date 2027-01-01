extends RefCounted
## R1a to R1e, R2a, R6 and R7i of hub/specs/arenas-and-influence.md.

const KINDS := {
	"kem": "region", "roth": "region", "ithgar": "region",
	"koinon": "affiliation", "ocelots": "affiliation", "alisei": "affiliation",
	"indago": "order", "verum": "order", "ars": "order",
	"vendex": "order", "aedilis": "order", "rutilis": "order",
}
const MAGI: Array[String] = ["player", "verum", "vendex", "rutilis"]


func test_r1a_start() -> String:
	var rows := []
	for order: String in ["indago", "ars", "aedilis"]:
		var state := GameState.make(Fixtures.data(), RandomNumberGenerator.new())
		state.wizard = Wizard.new()
		state.take_order(order)
		for arena: String in KINDS:
			for who in MAGI:
				var expected := 2 if arena == (order if who == "player" else who) else 0
				rows.append(["%s: %s in %s" % [order, who, arena], state.arenas.of(who, arena), expected])
	return _compare(rows)


func test_r1b_arenas_and_kinds() -> String:
	var state := Fixtures.state("G")
	var rows := [["arenas", state.arenas.influence.keys(), KINDS.keys()]]
	for kind: String in ["region", "affiliation", "order"]:
		var expected := KINDS.keys().filter(func(id: String) -> bool: return KINDS[id] == kind)
		rows.append([kind, state.arenas.ids_of_kind(state, kind), expected])
	for id: String in KINDS:
		rows.append(["%s in names.json" % id, state.data.names[id]["kind"], KINDS[id]])
	return _compare(rows)


func test_r1c_stops_at_ten() -> String:
	return _direct({"kem": [9, 0, 0, 0]}, "player", "kem", 3, 10, 1)


func test_r1d_stops_at_zero() -> String:
	return _direct({"ithgar": [2, 0, 0, 0]}, "player", "ithgar", -4, 0, -2)


func test_r1e_rival_at_ten() -> String:
	return _direct({"ocelots": [0, 0, 10, 0]}, "vendex", "ocelots", 1, 10, 0)


func test_r2a_unused_influence_does_not_lead() -> String:
	var state := Fixtures.state("G", {"kem": [2, 0, 0, 0]})
	return _compare([["unused", state.influence, 3], ["leader", state.arenas.leader("kem"), ""]])


func test_r6_leading() -> String:
	var rows := []
	for row: Array in [
		[[0, 0, 0, 0], ""], [[2, 0, 0, 0], ""], [[3, 0, 0, 0], "player"],
		[[3, 2, 2, 2], "player"], [[3, 0, 3, 0], ""], [[4, 0, 3, 0], "player"],
		[[2, 0, 0, 3], "rutilis"], [[1, 4, 4, 0], ""], [[10, 10, 0, 0], ""],
	]:
		var arenas := Fixtures.state("G", {"roth": row[0]}).arenas
		rows.append([str(row[0]), arenas.leader("roth"), row[1]])
		# From a table given, whatever the numbers are now.
		rows.append(["%s in a table" % [row[0]], Arenas.new().leader("roth", arenas.influence), row[1]])
	return _compare(rows)


func test_r7i_no_dice_for_magery_and_charisma() -> String:
	var state := Fixtures.state("G", {"koinon": [3, 0, 0, 0], "ocelots": [3, 0, 0, 0]})
	var magery := Rolls.preview(state, "magery", {"difficulty": 2})
	var charisma := Rolls.preview(state, "charisma", {"difficulty": 2})
	return _compare([
		["Magery", state.wizard.magery(), 3],
		["Magery parts", magery["parts"], [{"source": "magery", "amount": 3}]],
		["Magery dice", magery["base_dice"], 3],
		["Charisma parts", charisma["parts"], [{"source": "charisma", "amount": 3}]],
		["Charisma dice", charisma["base_dice"], 3],
		["Foresight", state.arenas.dice("foresight"), [{"source": "arena:koinon", "amount": 1}]],
		["Potence", state.arenas.dice("potence"), [{"source": "arena:ocelots", "amount": 1}]],
	])


## The order of S3 in season-and-stances.md, and only where the player leads.
func test_benefits_due() -> String:
	var led := [3, 0, 0, 0]
	var every := {}
	for arena: String in KINDS:
		every[arena] = led
	return _compare([
		["all led", Fixtures.state("G", every).arenas.benefits_due(), [
			{"arena": "kem", "what": "resources", "amount": 1},
			{"arena": "roth", "what": "influence", "amount": 1},
			{"arena": "ithgar", "what": "scrutiny", "amount": -1},
			{"arena": "alisei", "what": "resources", "amount": 1},
		]],
		["a rival leads", Fixtures.state("G", {"kem": [0, 0, 0, 3]}).arenas.benefits_due(), []],
	])


func test_strongest() -> String:
	var arenas := Fixtures.state("G", {
		"roth": [5, 2, 3, 3], "ithgar": [5, 0, 0, 0], "kem": [1, 0, 0, 0],
	}).arenas
	return _compare([
		["rival in roth, a tie", arenas.strongest_rival("roth"), "vendex"],
		["rival in ithgar", arenas.strongest_rival("ithgar"), ""],
		["arena of the player, a tie", arenas.strongest_arena("player"), "roth"],
		["arena of rutilis", arenas.strongest_arena("rutilis"), "roth"],
		["nobody anywhere", Arenas.new().strongest_arena("player"), ""],
	])


func test_unknown_arena_or_magus_is_refused() -> String:
	var arenas := Arenas.new()
	var before := arenas.snapshot()
	var refused := {"ok": false, "amount": 0}
	return _compare([
		["arena", arenas.change("player", "solei", 1), refused],
		["magus", arenas.change("nobody", "kem", 1), refused],
		["numbers", arenas.snapshot(), before],
	])


func test_q17_begin_season() -> String:
	var state := GameState.make(Fixtures.data(), RandomNumberGenerator.new())
	state.wizard = Wizard.new()
	state.take_order("ars")
	state.arenas.begin_season()
	var first := state.arenas.snapshot()
	state.change_arena("player", "kem", 1, "test")
	state.arenas.begin_season()
	var second := state.arenas.snapshot()
	var rows := [
		["this_start at first", first["this_start"], first["influence"]],
		["last_start at first", first["last_start"], first["influence"]],
		["player in ars", first["influence"]["ars"]["player"], 2],
		["kem in this_start", second["this_start"]["kem"]["player"], 1],
		["kem in last_start", second["last_start"]["kem"]["player"], 0],
	]
	second["last_start"]["kem"]["player"] = 1
	rows.append(["everywhere else", second["last_start"], second["this_start"]])
	return _compare(rows)


func _direct(changes: Dictionary, who: String, arena: String, due: int, after: int,
		amount: int) -> String:
	var state := Fixtures.state("G", changes)
	var changed := state.change_arena(who, arena, due, "test")
	var entry: Dictionary = state.game_log.public_entries()[0]
	return _compare([
		["after", state.arenas.of(who, arena), after],
		["given", changed, amount],
		["logged", [entry["amount"], entry["due"]], [amount, due]],
	])


## Each row is what it is about, what was found and what was expected.
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: %s, expected %s" % row
	return ""

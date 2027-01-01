extends RefCounted
## What can be read of a game, and that it is a copy without secrets: L2b to L2d of
## hub/specs/season-and-stances.md; R10a of arenas-and-influence.md; V1a of rivals.md;
## G2c and G10f of agendas.md; V2d of scrutiny-and-tribunals.md; Q13 and Q14 of
## rules-code.md.

const KEYS: Array[String] = [
	"season", "step", "stance", "next_stance", "gift", "next_gift", "actions_left", "influence",
	"done_this_season", "ending", "ending_season", "ending_step", "setup", "log", "wizard",
	"arenas", "council", "scrutiny", "challenges", "agenda", "rivals", "schemer",
	"tribunal_warning",
]
const WIZARD_KEYS: Array[String] = [
	"name", "people", "order", "potence", "charisma", "foresight", "magery", "aether", "allies",
	"apprenti", "prestige", "resources", "busy", "free", "modifiers",
]
## Everything in 5.2 that can be read, but snapshot().
const READINGS: Array[String] = [
	"setup", "view", "arenas", "meeting", "tribunal", "event", "table", "delegate_options",
	"stances", "actions", "log_from",
]
const DATA_FILES: Array[String] = [
	"names", "origins", "motions", "rivals", "agendas", "tribunal", "challenges",
]


func test_l2b_a_plan_is_secret() -> String:
	var play := func(seed_value: int) -> Game:
		var made := GameFixtures.game("F", {"step": "stance", "seed": seed_value})
		made.choose_stance("wary")
		return made
	var found := Fixtures.seed_where(func(seed_value: int) -> bool:
		return play.call(seed_value)._state.rivals.of("verum")["plan"] == 1)
	if found == 0:
		return "no seed"
	var game: Game = play.call(found)
	var secret: Array = game.snapshot()["secret_log"].filter(
			func(entry: Dictionary) -> bool: return entry["who"] == "verum")
	var public: Array = game.view()["log"].filter(
			func(entry: Dictionary) -> bool: return entry["who"] == "verum")
	return _compare([
		["secret kinds", secret.map(func(entry: Dictionary) -> String: return entry["kind"]),
				["roll", "change"]],
		["plan", [secret[1]["what"], secret[1]["before"], secret[1]["after"]], ["plan", 0, 1]],
		["public", public.map(func(entry: Dictionary) -> Array:
				return [entry["kind"], entry.get("what"), entry.get("amount"), entry["why"]]),
				[["change", "influence", 1, "rival:verum"]]],
		["in an arena", public[0]["where"] in ["indago", "ars"], true],
	])


func test_l2c_nothing_secret_is_there() -> String:
	var view := GameFixtures.game("F").view()
	return _compare([
		["secret log", view.has("secret_log"), false],
		["generator", view.has("rng_state"), false],
		["Agendas", view["rivals"].map(
				func(rival: Dictionary) -> String: return rival["agenda"]), ["", "", ""]],
		["plans", view["rivals"].any(
				func(rival: Dictionary) -> bool: return rival.has("plan")), false],
	])


func test_l2d_after_the_end() -> String:
	var game := GameFixtures.game("F", {"season": 8, "step": "actions"})
	game.end_actions()
	var view := game.view()
	var snapshot := game.snapshot()
	return _compare([
		["ending", view["ending"], "time_up_seated"],
		["secret log", view["secret_log"], snapshot["secret_log"]],
		["something in it", view["secret_log"].is_empty(), false],
		["Agendas", view["rivals"].map(func(rival: Dictionary) -> String: return rival["agenda"]),
				["canto_magica", "grand_councilor", "forbidden_arts"]],
		["plans", view["rivals"].map(func(rival: Dictionary) -> int: return rival["plan"]),
				snapshot["rivals"].map(func(record: Dictionary) -> int: return record["plan"])],
		["schemer", view["schemer"], ""],
	])


func test_without_the_log() -> String:
	var rows := []
	for over: bool in [false, true]:
		var game := GameFixtures.game("F", {"season": 8, "step": "actions"})
		game.act("gather", "aether")
		if over:
			game.end_actions()
		var view := game.view()
		rows.append(["something in the log", view["log"].is_empty(), false])
		rows.append(["secret log", view.has("secret_log"), over])
		view.erase("log")
		view.erase("secret_log")
		rows.append(["the rest", game.view(false), view])
	return _compare(rows)


func test_arenas_r10a_at_the_first_choice() -> String:
	var reports := _new_game().arenas()
	var nobody := {"player": 0, "verum": 0, "vendex": 0, "rutilis": 0}
	var rows := [["how many", reports.size(), 12]]
	for report in reports:
		var id: String = report["id"]
		var expected := nobody.duplicate()
		if id == "ars":
			expected["player"] = 2
		elif expected.has(id):
			expected[id] = 2
		rows.append([id, report["influence"], expected])
		rows.append([id + " leaders", [report["leader"], report["leader_from"], report["leader_to"]],
				["", "", ""]])
		rows.append([id + " last season", report["last_season"], nobody])
	return _compare(rows)


func test_rivals_v1a_at_the_start() -> String:
	var records: Array = _new_game().snapshot()["rivals"]
	var rows := [
		["Regard", records.map(func(record: Dictionary) -> Array:
				return [record["id"], record["regard"]]),
				[["verum", 1], ["vendex", -1], ["rutilis", 0]]],
	]
	for record: Dictionary in records:
		rows.append([record["id"], [record["evidence"], record["known"], record["plan"],
				record["finished"], record["agenda"] != ""], [0, 0, 0, false, true]])
	return _compare(rows)


func test_agendas_g2c_g10f_who_has_what() -> String:
	var game := _new_game()
	var view := game.view()
	var offered: Array = view["agenda"]["offered"]
	var kinds := func(log: Array) -> Array:
		return log.map(func(entry: Dictionary) -> String: return entry["kind"]).filter(
				func(kind: String) -> bool: return kind.begins_with("agenda_"))
	return _compare([
		["own", view["agenda"]["id"], offered[0]],
		["both offered", offered.size(), 2],
		["rivals", view["rivals"].map(func(rival: Dictionary) -> Array:
				return [rival["agenda"], rival["agenda_kind"]]), [["", ""], ["", ""], ["", ""]]],
		["log", kinds.call(view["log"]), ["agenda_offered", "agenda_chosen"]],
		["secret log", kinds.call(game.snapshot()["secret_log"]),
				["agenda_dealt", "agenda_dealt", "agenda_dealt"]],
	])


func test_scrutiny_v2d_the_votes_as_they_stand() -> String:
	var play := func(seed_value: int) -> Array:
		var made := GameFixtures.game("T", {"step": "actions", "seed": seed_value})
		var before := made.tribunal()
		made.act("court", "rutilis")
		return [made, before]
	var found := Fixtures.seed_where(func(seed_value: int) -> bool:
		return play.call(seed_value)[0].view()["rivals"][2]["regard"] == 1)
	if found == 0:
		return "no seed"
	var played: Array = play.call(found)
	var rows := []
	for row: Array in [[played[1], 2, 1], [played[0].tribunal(), 1, 2]]:
		rows.append(["sitting", [row[0]["sitting"], row[0]["sway_options"]], [false, []]])
		rows.append(["votes", [row[0]["votes_for"], row[0]["votes_against"]], [row[1], row[2]]])
	return _compare(rows)


func test_q13_the_keys() -> String:
	var rows := []
	var games := _positions()
	for where: String in games:
		var game: Game = games[where]
		var view := game.view()
		var over: bool = view["ending"] != ""
		var keys := KEYS.duplicate()
		if over:
			keys.append("secret_log")
		rows.append([where, _sorted(view.keys()), _sorted(keys)])
		if where in ["new", "the end"]:
			rows.append([where + ": over", over, where == "the end"])
		if where == "new":
			rows.append([where + ": wizard", view["wizard"], {}])
			rows.append([where + ": agenda", _sorted(view["agenda"].keys()),
					["completed", "id", "offered", "steps"]])
			continue
		rows.append([where + ": wizard", _sorted(view["wizard"].keys()), _sorted(WIZARD_KEYS)])
		rows.append([where + ": modifiers", view["wizard"]["modifiers"].keys(),
				["potence", "charisma", "foresight", "magery"]])
	return _compare(rows)


func test_n1_n2_what_is_worked_out() -> String:
	var view := GameFixtures.game("F", {
		"step": "actions", "order": "indago", "stance": "studious", "apprenti": 3, "busy": 1,
		"potence": 4, "koinon": [3, 0, 0, 0],
	}).view()
	return _compare([
		["magery", view["wizard"]["magery"], 3],
		["free", view["wizard"]["free"], 2],
		["modifiers", view["wizard"]["modifiers"], {
			"potence": [],
			"charisma": [{"source": "stance:studious", "amount": -1}],
			"foresight": [{"source": "arena:koinon", "amount": 1}],
			"magery": [
				{"source": "order:indago", "amount": 1}, {"source": "stance:studious", "amount": 1},
			],
		}],
		["schemer", view["schemer"], "vendex"],
		["warning", view["tribunal_warning"], {"level": "", "to_lose": 0}],
	])


func test_q14_everything_is_a_copy() -> String:
	var games := _positions()
	var data := _data_copy()
	for where: String in games:
		var game: Game = games[where]
		var before := game.snapshot()
		for reading in READINGS:
			var first: Variant = game.call(reading)
			var kept: Variant = first if first is int else first.duplicate(true)
			_spoil(first)
			if game.call(reading) != kept:
				return "%s, %s: changed what is read" % [where, reading]
			if game.snapshot() != before:
				return "%s, %s: changed the state" % [where, reading]
			if _data_copy() != data:
				return "%s, %s: changed the data" % [where, reading]
	return ""


# --- Helpers ---

func _new_game() -> Game:
	return GameFixtures.new_game(1, "urchin", ["unguarded", "haggle", "examiners"], "ars")


## A game at each step, and where more or less than usual can be read.
func _positions() -> Dictionary:
	var rng := RandomNumberGenerator.new()
	var new := Game.start(Fixtures.data(), rng)
	var scene := Game.start(Fixtures.data(), rng)
	scene.choose_origin("", "urchin")
	var tribunal := Fixtures.state("T")
	Tribunal.begin(tribunal)
	var end := GameFixtures.game("F", {"season": 8, "step": "actions"})
	end.end_actions()
	return {
		"new": new,
		"scene": scene,
		"income": GameFixtures.game("F"),
		"first council": _new_game(),
		"council": GameFixtures.game("C", {
			"motion": "archive", "evidence": [0, 2, 0], "known": [0, 2, 0], "voted_with": ["verum"],
		}),
		"censure": GameFixtures.game("C", {"motion": "censure", "target": "vendex"}),
		"tribunal": Game.from_state(tribunal),
		"diplomacy": GameFixtures.game("K", {"event": "colleague_dines"}),
		"delegate": GameFixtures.game("F", {"step": "delegate"}),
		"actions": GameFixtures.game("K", {
			"table": ["ithgar_restrictions", "legions_unpaid", "koinon_price"],
			"koinon": [3, 0, 0, 0],
		}),
		"vote": GameFixtures.game("N", {"agenda": "grand_councilor", "steps": 2}),
		"stance": GameFixtures.game("F", {"step": "stance"}),
		"rivals": GameFixtures.game("F", {"step": "rivals"}),
		"the end": end,
	}


func _data_copy() -> Array:
	return DATA_FILES.map(func(file: String) -> Variant:
		return Fixtures.data().get(file).duplicate(true))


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


func _sorted(keys: Array) -> Array:
	var sorted := []
	sorted.assign(keys)
	sorted.sort()
	return sorted


## Each row is [what, found, expected].
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: expected %s, got %s" % [row[0], row[2], row[1]]
	return ""

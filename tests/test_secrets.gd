extends RefCounted
## Nothing secret can be read: K4 of hub/specs/rivals.md, L2a of season-and-stances.md
## and Q16 of rules-code.md. What can be read is the table of section 5.2 of
## rules-code.md but for snapshot().

const WholeGames := preload("res://tests/test_whole_games.gd")
const UiRules := preload("res://tests/test_ui_rules.gd")

const UI := "res://scripts/ui"
## Every function of Game that only reads.
const READS: Array[String] = [
	"setup", "view", "arenas", "meeting", "tribunal", "event", "table", "delegate_options",
	"stances", "actions", "log_from",
]
const AGENDAS: Array[String] = [
	"canto_magica", "forbidden_arts", "imperium", "grand_councilor",
]
const KINDS: Array[String] = ["scholarly", "actuative"]
## Never there, under any name, while the game goes on.
const NEVER: Array[String] = ["secret_log", "rng_state"]
const GAMES_EACH := 100

const PLANS := [[0, 0, 0], [4, 4, 4], [1, 2, 3]]
## The ways to deal the Agendas of fixture V to verum, vendex and rutilis.
const DEALS := [
	["canto_magica", "grand_councilor", "forbidden_arts"],
	["forbidden_arts", "grand_councilor", "canto_magica"],
	["canto_magica", "forbidden_arts", "grand_councilor"],
	["grand_councilor", "forbidden_arts", "canto_magica"],
	["forbidden_arts", "canto_magica", "grand_councilor"],
	["grand_councilor", "canto_magica", "forbidden_arts"],
]
## The steps of K4a with something to read at each: what differs from V, and commands
## that teach nothing and do not reach step 7, where what a rival does depends on their
## Agenda. Some are refused.
const SITUATIONS := [
	[{"step": "council"}, []],
	[{"step": "council", "motion": "envoys", "motions_drawn": ["envoys"]},
			[["sway", "vendex", "for"], ["sway", "rutilis", "for"], ["vote", "for"]]],
	[{"step": "council", "motion": "censure", "target": "rutilis", "motions_drawn": ["envoys"]},
			[["sway", "rutilis", "for"], ["vote", "for"]]],
	[{"step": "council", "scrutiny": 5, "sitting": true},
			[["sway", "vendex", "against"], ["call_vote"]]],
	[{"step": "diplomacy", "event": "colleague_dines", "challenges_drawn": ["colleague_dines"]},
			[["answer_event", "colleague_dines:0", 3], ["answer_event", "colleague_dines:0", 1]]],
	[{"step": "delegate"}, [["delegate", "prestige"], ["delegate", "aether"]]],
	[{"step": "actions", "table": ["koinon_price"], "challenges_drawn": ["koinon_price"]},
			[["act", "court", "vendex"], ["act", "further_agenda", "charisma"],
			["act", "gather", "aether"], ["end_actions"]]],
	[{"step": "stance"}, [["choose_stance", "respite"]]],
]


# --- K4, part 1: nothing public depends on a secret ---

func test_everything_that_can_be_read_is_looked_at() -> String:
	var found := []
	for method: Dictionary in (Game as GDScript).get_script_method_list():
		var name: String = method["name"]
		if not (name.begins_with("_") or name.begins_with("@") or name in Game.COMMANDS
				or name in ["start", "from_state", "snapshot"]):
			found.append(name)
	return _compare([["functions of Game", found, READS]])


func test_k4a_nothing_known() -> String:
	return _all_equal({}, DEALS, PLANS)


func test_k4b_one_is_scholarly() -> String:
	return _all_equal(_about_vendex(1, 1), _deals_to_vendex(["canto_magica", "forbidden_arts"]), PLANS)


func test_k4c_one_is_actuative() -> String:
	var changes := _about_vendex(1, 1)
	var deals := _deals_to_vendex(["grand_councilor"])
	var problem := _all_equal(changes, deals, PLANS)
	if problem != "":
		return problem
	for situation: Array in SITUATIONS:
		var scholarly := everything_public(_copy(changes, situation, DEALS[2], PLANS[0]))
		var actuative := everything_public(_copy(changes, situation, deals[0], PLANS[0]))
		var kinds := [scholarly["view"]["rivals"][1]["agenda_kind"],
				actuative["view"]["rivals"][1]["agenda_kind"]]
		scholarly["view"]["rivals"][1]["agenda_kind"] = "actuative"
		problem = _compare([
			["kinds", kinds, KINDS],
			["what else differs from K4b at %s" % [situation[0]], _differs(scholarly, actuative), ""],
		])
		if problem != "":
			return problem
	return ""


func test_k4d_one_is_known() -> String:
	return _all_equal(_about_vendex(2, 0), _deals_to_vendex(["canto_magica"]), PLANS)


func test_k4e_one_is_finished() -> String:
	var plans := []
	for verum: int in [0, 4]:
		for rutilis: int in [0, 4]:
			plans.append([verum, 5, rutilis])
	return _all_equal({"finished": [false, true, false]}, _deals_to_vendex(["canto_magica"]), plans)


# --- K4, part 2, and L2a: nothing is logged early ---

func test_k4_100_games_for_each_agenda() -> String:
	var seen := {"learned": 0, "finished": 0, "hidden": 0}
	var games := 0
	for found: Dictionary in WholeGames.in_parallel(AGENDAS.size() * GAMES_EACH, _play_looking):
		if found["problem"] != "":
			return found["problem"]
		games += 1
		for what: String in seen:
			seen[what] += found[what]
	return _compare([
		["games", games, 400],
		["Agendas learned, finished and still hidden at the end: none of %s" % seen,
				seen.values().has(0), false],
	])


func test_season_l2a_the_game_of_r2a() -> String:
	var game := Game.start(Fixtures.data(), WholeGames.seeded(WholeGames.R2A_SEED))
	return WholeGames.play_out(game, WholeGames.r2a_command, _look.bind(_memory()))


## The check itself: it finds a secret wherever one is put, and nothing where there is
## none.
func test_the_check_finds_a_secret() -> String:
	# vendex is known to be Actuative. canto_magica, which verum has, was turned down.
	var changes := _about_vendex(1, 1)
	changes["step"] = "council"
	changes["motion"] = "censure"
	changes["target"] = "vendex"
	var game := GameFixtures.game("V", changes)
	game._state.game_log.add("agenda_offered", "player", "agenda:offer",
			{"offered": ["canto_magica", "imperium"]})
	var clean := everything_public(game)
	var records := game._state.rivals.snapshot()
	var entry := {"kind": "change", "who": "", "why": "", "what": "", "season": 3, "step": "rivals"}
	# Where in what can be read, what is put there.
	var rows := [
		[["view", "rivals", 0, "agenda"], "canto_magica"],
		[["view", "rivals", 1, "agenda"], "grand_councilor"],
		[["view", "rivals", 0, "agenda_kind"], "scholarly"],
		[["view", "rivals", 0, "plan"], 0],
		[["view", "rivals", 2, "note"], "wants forbidden_arts"],
		[["view", "rivals", 2, "note"], ["imperium"]],
		[["view", "rivals", 2, "note"], {"actuative": false}],
		[["view", "dealt"], {"a": [{"b": "forbidden_arts"}]}],
		[["view", "turned_down_by"], "canto_magica"],
		[["view", "agenda", "offered"], ["canto_magica", "imperium", "forbidden_arts"]],
		[["view", "secret_log"], []],
		[["view", "council", "rng_state"], 1],
		[["view", "log", 0], entry.merged({"who": "verum", "agenda": "canto_magica"}, true)],
		[["view", "log", 0], entry.merged({"why": "rival:verum", "for": "imperium"}, true)],
		[["view", "log", 0], entry.merged({"who": "rutilis", "value": "scholarly"}, true)],
		[["view", "log", 0], entry.merged({"who": "vendex", "what": "plan"}, true)],
		[["view", "log", 0], entry.merged({"who": "vendex", "kind": "roll", "why": "rival:vendex"}, true)],
		[["view", "log", 0], entry.merged({"who": "player", "why": "action:forbidden_arts"}, true)],
		[["actions", 0, "reason"], "grand_councilor"],
		[["meeting", "changes", 0, "before"], 4],
		[["arenas", 0, "used_by"], {"forbidden_arts": 1}],
	]
	var problem := secret_in(clean, records)
	if problem != "":
		return "found in a clean one: " + problem
	for row: Array in rows:
		var spoiled: Dictionary = clean.duplicate(true)
		var inner: Variant = spoiled
		for key: Variant in row[0].slice(0, -1):
			inner = inner[key]
		inner[row[0][-1]] = row[1]
		if secret_in(spoiled, records) == "":
			return "not found: %s at %s" % [row[1], row[0]]
	return ""


## Of a game while a random player plays it: `problem`, and how often each of the three
## things that K4 counts was met.
static func _play_looking(index: int) -> Dictionary:
	var agenda := AGENDAS[index / GAMES_EACH]
	var seed_value := index % GAMES_EACH + 1
	var rng := WholeGames.seeded(seed_value)
	_draw_until_offered(rng, agenda)
	var picker := WholeGames.seeded(WholeGames.PICKER_SEED + index)
	var game := Game.start(Fixtures.data(), rng)
	var next := func(played: Game) -> Dictionary:
		if played._state.agenda.offered.is_empty() or played._state.agenda.id != "":
			return GameFixtures.random_command(played, picker)
		return {"command": "choose_agenda", "args": [agenda]}
	var problem := WholeGames.play_out(game, next, _look.bind(_memory()))
	var found := {"problem": "", "learned": 0, "finished": 0, "hidden": 0}
	if problem != "":
		found["problem"] = "%s, %s" % [agenda, problem]
	for record in game._state.rivals.records:
		if record["finished"]:
			found["finished"] += 1
		elif record["known"] == 2:
			found["learned"] += 1
		else:
			found["hidden"] += 1
	return found


## The Agenda is offered for about half of all seeds. For the others the generator is
## moved on, before the game is given it, until the two picks of the offer (G1 in
## agendas.md), which are the first thing drawn in a game, have the Agenda.
static func _draw_until_offered(rng: RandomNumberGenerator, agenda: String) -> void:
	while true:
		var at := rng.state
		var offered := [
			["canto_magica", "forbidden_arts"][rng.randi_range(0, 1)],
			["imperium", "grand_councilor"][rng.randi_range(0, 1)],
		]
		rng.state = at
		if agenda in offered:
			return
		rng.randi()


## What _look() remembers of a game from one command to the next: the season, which
## rivals were finished, and how much of the log has been looked at.
static func _memory() -> Dictionary:
	return {"season": 0, "finished": [], "looked_at": 0}


## Looks for secrets after a command. Of the log it takes what is new, and the whole of it
## again in each new season.
static func _look(game: Game, wanted: Dictionary, memory: Dictionary) -> String:
	var public := everything_public(game)
	var view: Dictionary = public["view"]
	var problem := _look_at_investments(game, view["log"], wanted, memory)
	if problem == "" and view["ending"] == "":
		var from: int = memory["looked_at"] if view["season"] == memory["season"] else 0
		problem = secret_in(public, game._state.rivals.records, from)
	memory["season"] = view["season"]
	memory["looked_at"] = view["log"].size()
	memory["finished"] = game._state.rivals.records.filter(
			func(record: Dictionary) -> bool: return record["finished"]).map(
					func(record: Dictionary) -> String: return record["id"])
	return problem


## In each step 7 every rival who began it unfinished invests once, and at no other time.
static func _look_at_investments(game: Game, entries: Array, wanted: Dictionary,
		memory: Dictionary) -> String:
	var acted: bool = (wanted["command"] == "choose_stance"
			or (wanted["command"] == "end_actions" and memory["season"] == 8))
	var added := entries.slice(game.log_from())
	for rival in Balance.RIVALS:
		var expected := 1 if acted and rival not in memory["finished"] else 0
		var found := added.filter(func(entry: Dictionary) -> bool:
			return entry["why"] == "rival:" + rival and entry.get("what") == "influence").size()
		if found != expected:
			return "%d investments by %s, not %d" % [found, rival, expected]
	return ""


# --- K4, part 3: the reveal happens when it should ---

func test_k4f_evidence() -> String:
	var game := GameFixtures.game("V")
	var seen := [_known_of(game, "vendex")]
	for i in 2:
		game._state.change_evidence("vendex", 1, "test")
		seen.append(_known_of(game, "vendex"))
	return _compare([
		["kind and Agenda of vendex", seen,
				[["", "", 0, 1], ["actuative", "", 1, 1], ["actuative", "grand_councilor", 2, 1]]],
		["verum", _known_of(game, "verum"), ["", "", 0, 1]],
		["rutilis", _known_of(game, "rutilis"), ["", "", 0, 1]],
	])


func test_k4g_a_rival_finishes() -> String:
	var game := GameFixtures.game("V", {"step": "rivals", "plan": [4, 0, 0]})
	var before := _known_of(game, "verum")
	RivalTurn.act(game._state, "verum", "indago", [4, 4, 1, 1])
	return _compare([
		["before", before, ["", "", 0, 1]],
		["after", _known_of(game, "verum"), ["scholarly", "canto_magica", 0, 2]],
		["vendex", _known_of(game, "vendex"), ["", "", 0, 1]],
		["rutilis", _known_of(game, "rutilis"), ["", "", 0, 1]],
	])


func test_k4h_the_end_shows_everything() -> String:
	var last_actions := {"season": 8, "step": "actions"}
	# Ending, what differs from V with plans at 1, 2 and 3, the last command.
	for row: Array in [
		["agenda_completed", {"steps": 4, "kem": [4, 0, 0, 0]}, ["act", "further_agenda", "potence", 2]],
		["expelled", {"step": "council", "sitting": true, "scrutiny": 5, "regard": [0, -1, 0]},
				["call_vote"]],
		["time_up_seated", last_actions, ["end_actions"]],
		["time_up_rival", last_actions.merged({"finished": [false, false, true]}), ["end_actions"]],
	]:
		var problem := _ends(row[0], row[1], row[2])
		if problem != "":
			return "%s: %s" % [row[0], problem]
	return ""


func test_k4i_influence_is_no_secret() -> String:
	for seed_value in range(1, 21):
		var game := GameFixtures.game("V", {"step": "stance", "seed": seed_value})
		var rows := []
		for rival in Balance.RIVALS:
			for arena in Balance.ARENAS:
				rows.append(["%s in %s" % [rival, arena],
						game.view()["arenas"]["influence"][arena][rival], 2 if rival == arena else 0])
		rows.append(["the command", game.choose_stance("wary"), WholeGames.OK])
		var gained := 0
		for rival in Balance.RIVALS:
			for arena in Balance.ARENAS:
				var shown: int = game.view()["arenas"]["influence"][arena][rival]
				gained += shown - (2 if rival == arena else 0)
				rows.append(["%s in %s after step 7" % [rival, arena], shown,
						game._state.arenas.of(rival, arena)])
		rows.append(["what the three put in", gained, 3])
		var problem := _compare(rows)
		if problem != "":
			return WholeGames.located(game, "choose_stance", problem)
	return ""


## K4h for one ending, with the first seed that gives it.
func _ends(ending: String, changes: Dictionary, command: Array) -> String:
	var found: Array[Game] = [null]
	var rows := []
	Fixtures.seed_where(func(seed_value: int) -> bool:
		var game := GameFixtures.game("V", {"plan": [1, 2, 3], "seed": seed_value}.merged(changes))
		game._state.game_log.add("agenda_dealt", "verum", "agenda:offer", {"agenda": "canto_magica"}, true)
		rows = [["a secret before the end",
				secret_in(everything_public(game), game._state.rivals.records), ""]]
		rows.append(["the command", game.callv(command[0], command.slice(1)), WholeGames.OK])
		if game._state.ending == ending:
			found[0] = game
		return found[0] != null)
	if found[0] == null:
		return "no seed"
	var view := found[0].view()
	var snapshot := found[0].snapshot()
	var deal: Array = DEALS[0]
	var kinds := ["scholarly", "actuative", "scholarly"]
	for i in Balance.RIVALS.size():
		var shown: Dictionary = view["rivals"][i]
		rows.append([shown["id"], [shown["agenda"], shown["agenda_kind"], shown["plan"]],
				[deal[i], kinds[i], snapshot["rivals"][i]["plan"]]])
	if ending in ["agenda_completed", "expelled"]:
		rows.append(["plans", view["rivals"].map(
				func(rival: Dictionary) -> int: return rival["plan"]), [1, 2, 3]])
	if ending == "time_up_rival":
		rows.append(["the plan that is complete", view["rivals"][2]["plan"], 5])
	rows.append(["secret_log", view["secret_log"], snapshot["secret_log"]])
	rows.append(["something in it", view["secret_log"].is_empty(), false])
	return WholeGames.located(found[0], command, _compare(rows))


## [kind, Agenda, known, votes] in view().
func _known_of(game: Game, rival: String) -> Array:
	var shown: Dictionary = game.view()["rivals"][Balance.RIVALS.find(rival)]
	return [shown["agenda_kind"], shown["agenda"], shown["known"], shown["votes"]]


# --- K4, part 4, and Q16: the interface has no other way in ---

func test_k4_q16_the_screen_has_no_other_way_in() -> String:
	return _ways_in_of(UI)


func test_q16_without_the_folder() -> String:
	return _ways_in_of("res://scripts/no_such_folder")


func test_k4_q16_the_search_finds_a_way_in() -> String:
	return _compare([
		["the state", ways_in("var x = game._state.season"), ["_state"]],
		["its class", ways_in("func f(x: GameState) -> void:"), ["GameState"]],
		["the secret log", ways_in("log.secret_entries()"), ["secret_entries"]],
		["the snapshot", ways_in("print(game.snapshot())"), ["snapshot("]],
		["the rivals", ways_in("var all := Rivals.new()"), ["Rivals"]],
		["nothing", ways_in("var title := \"Rivals\" # Rivals\nvar button_state := RivalsPage"), []],
	])


func _ways_in_of(folder: String) -> String:
	if not DirAccess.dir_exists_absolute(folder):
		return ""
	for path: String in UiRules.scripts_in(folder):
		var found := ways_in(FileAccess.get_file_as_string(path))
		if not found.is_empty():
			return "%s has %s" % [path, ", ".join(found)]
	return ""


## The names in the text of a script that would let it past Game. `Rivals`, the class
## that holds them, is also a word for the player, so it is looked for only in code.
static func ways_in(text: String) -> Array[String]:
	var found: Array[String] = []
	for name: String in ["_state", "GameState", "secret_entries"]:
		if RegEx.create_from_string("\\b%s\\b" % name).search(text) != null:
			found.append(name)
	if text.contains("snapshot("):
		found.append("snapshot(")
	if "Rivals" in UiRules.forbidden_in("", text, ["Rivals"] as Array[String]):
		found.append("Rivals")
	return found


# --- The check for secrets ---

## All that the interface can read now, by the name of the function.
static func everything_public(game: Game) -> Dictionary:
	var all := {}
	for read in READS:
		# Before the wizard is made there is no roll to show.
		if read != "actions" or game._state.wizard != null:
			all[read] = game.call(read)
	return all


## The first secret in what everything_public() gave while a game goes on, or "".
## `records` are those of the rivals in the state. Entries of the log before `from` are
## left out.
static func secret_in(public: Dictionary, records: Array, from: int = 0) -> String:
	var view: Dictionary = public["view"]
	var entries: Array = view["log"].slice(from)
	var own: String = view["agenda"]["id"]
	var hidden: Array[String] = NEVER.duplicate()
	for record: Dictionary in records:
		if record["agenda"] != "" and not _is_known(record, 2):
			hidden.append(record["agenda"])
	for read: String in public:
		var part: Variant = public[read]
		if read == "view":
			part = view.duplicate()
			part["log"] = entries
		var place := _place_of(part, hidden, own)
		if place != "":
			return "%s%s" % [read, place]

	for i in records.size():
		var problem := _secret_of(records[i], view["rivals"][i], entries)
		if problem != "":
			return "%s: %s" % [records[i]["id"], problem]
	for entry: Dictionary in entries:
		if entry.get("what") == "plan":
			return "a plan in the log: %s" % entry
	for change: Dictionary in public["meeting"].get("changes", []):
		if change["what"] == "plan" and change.keys() != ["who", "what", "where", "due"]:
			return "how far a plan is, in meeting: %s" % change
	return ""


## What one rival's part of view(), and the entries about them, give away.
static func _secret_of(record: Dictionary, shown: Dictionary, entries: Array) -> String:
	var id: String = record["id"]
	var unknown: Array[String] = []
	if not _is_known(record, 2):
		unknown.append_array(AGENDAS)
	if not _is_known(record, 1):
		unknown.append_array(KINDS)
	if shown["id"] != id or shown.has("plan"):
		return "%s" % shown
	var place := _place_of(shown, unknown)
	if place != "":
		return "view().rivals has %s" % place
	for entry: Dictionary in entries:
		if entry["kind"] == "roll" and entry["why"] == "rival:" + id:
			return "a roll for a plan: %s" % entry
		if entry["who"] == id or entry["why"].get_slice(":", 1) == id:
			if _place_of(entry, unknown) != "":
				return "in the log: %s" % entry
	return ""


static func _is_known(record: Dictionary, level: int) -> bool:
	return record["finished"] or record["known"] >= level


## Where in a value one of the texts is, within any string or key, such as
## "/rivals/0/agenda = canto_magica". "" if nowhere. The Agendas offered to the player are
## no secret: a list `offered` of two with their own in it is passed over.
static func _place_of(value: Variant, texts: Array[String], own: String = "") -> String:
	if value is String:
		return " = " + value if _has_any(value, texts) else ""
	if not (value is Dictionary or value is Array):
		return ""
	# Far quicker than going through all of it, and nearly always enough.
	if not _has_any(JSON.stringify(value, "", false), texts):
		return ""
	for key: Variant in (value if value is Dictionary else range(value.size())):
		if _has_any(str(key), texts):
			return "/%s" % key
		if key is String and key == "offered" and own != "" and value[key].size() == 2 and own in value[key]:
			continue
		var place := _place_of(value[key], texts, own)
		if place != "":
			return "/%s%s" % [key, place]
	return ""


static func _has_any(text: String, texts: Array[String]) -> bool:
	for each in texts:
		if text.contains(each):
			return true
	return false


# --- Helpers for part 1 ---

## Whether everything public is equal for every deal with every set of plans, in every
## situation, and again after each of its commands.
func _all_equal(changes: Dictionary, deals: Array, plans: Array) -> String:
	for situation: Array in SITUATIONS:
		# Of the first copy: what was public at the start and after each command.
		var first: Array[Dictionary] = []
		for deal: Array in deals:
			for plan: Array in plans:
				var game := _copy(changes, situation, deal, plan)
				for i: int in situation[1].size() + 1:
					var command: Array = situation[1][i - 1] if i > 0 else []
					var answer := {} if i == 0 else game.callv(command[0], command.slice(1)) as Dictionary
					var seen := {"answer": answer}.merged(everything_public(game))
					if first.size() == i:
						first.append(seen)
					var differs := _differs(first[i], seen)
					if differs != "":
						return WholeGames.located(game, command, "%s, Agendas %s, plans %s: %s" % [
							situation[0], deal, plan, differs])
	return ""


func _copy(changes: Dictionary, situation: Array, deal: Array, plan: Array) -> Game:
	return GameFixtures.game("V", {"agendas": deal, "plan": plan}.merged(changes).merged(situation[0]))


## The first part that is not equal, or "".
func _differs(one: Dictionary, other: Dictionary) -> String:
	for read: String in one:
		if one[read] != other[read]:
			return "%s is %s and %s" % [read, one[read], other[read]]
	return "" if one == other else "not the same parts"


func _about_vendex(known: int, evidence: int) -> Dictionary:
	return {"known": [0, known, 0], "evidence": [0, evidence, 0]}


func _deals_to_vendex(agendas: Array) -> Array:
	return DEALS.filter(func(deal: Array) -> bool: return deal[1] in agendas)


func _compare(rows: Array) -> String:
	return WholeGames.compare(rows)

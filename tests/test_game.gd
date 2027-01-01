extends RefCounted
## Whole games through Game: the commands, chance, and the same game twice. R1a to R1c
## and R2a to R2c of hub/specs/season-and-stances.md; S1a and S1b of rivals.md; Q8, Q10
## to Q12 and Q15 of rules-code.md.

const OK := {"ok": true, "reason": ""}
const SEED := 12345
const MANY_GAMES := 200
## More commands than any game takes.
const ENOUGH := 1000
const SIM := "res://scripts/sim/"
## Every command with arguments that could be right.
const EVERY_COMMAND := {
	"choose_origin": ["", "urchin"], "choose": ["unguarded"], "continue_origin": [],
	"choose_order": ["ars"], "choose_agenda": ["canto_magica"],
	"bring_censure": ["vendex"], "sway": ["vendex", "for"], "vote": ["for"], "call_vote": [],
	"answer_event": ["sealed_granary:0"], "decline_event": [],
	"delegate": ["aether"], "skip_delegate": [],
	"act": ["gather", "aether"], "end_actions": [], "choose_stance": ["wary"],
}
## The arenas of each Agenda in fixture V, in the order of the data.
const ARENAS_USED := {
	"verum": ["indago", "ars"], "vendex": ["aedilis", "koinon"], "rutilis": ["vendex", "ocelots"],
}


# --- R1: chance ---

func test_r1a_nothing_else_draws() -> String:
	var game := GameFixtures.game("F", {"step": "actions"})
	var chance := game._state.rng.state
	for read: String in ["actions", "view", "arenas", "stances", "table", "tribunal", "meeting"]:
		game.call(read)
	return _compare([
		["refused", game.act("dance")["ok"], false],
		["gather", game.act("gather", "aether"), OK],
		["end", game.end_actions(), OK],
		["generator", game._state.rng.state, chance],
	])


func test_r1b_the_order_of_the_draws() -> String:
	return _step_7_by_hand({"season": 8, "regard": [1, 0, 0]}, ["verum", "vendex", "rutilis"])


func test_rivals_s1a_s1b_the_order_of_the_draws() -> String:
	var all := _step_7_by_hand({"season": 8}, ["verum", "vendex", "rutilis"])
	if all != "":
		return all
	return _step_7_by_hand({"season": 8, "finished": [false, true, false]}, ["verum", "rutilis"])


func test_r1c_no_other_source_of_chance() -> String:
	var found := []
	for file in DirAccess.get_files_at(SIM):
		if not file.ends_with(".gd"):
			continue
		var text := FileAccess.get_file_as_string(SIM + file)
		for word: String in [
			"randi()", "randf()", "randomize", ".shuffle(", ".pick_random(",
			"RandomNumberGenerator.new",
		]:
			if text.contains(word):
				found.append([file, word])
	return _compare([["found", found, []]])


# --- R2: the same game twice ---

func test_r2a_r2b_the_same_seed_and_commands() -> String:
	var first := _unplayed(SEED)
	var second := _unplayed(SEED)
	var sent: Array[Dictionary] = []
	while first.view()["ending"] == "" and sent.size() < ENOUGH:
		var wanted := _r2a_command(first)
		if _r2a_command(second) != wanted:
			return "command %d differs" % sent.size()
		sent.append(wanted)
		for game: Game in [first, second]:
			var answer: Dictionary = game.callv(wanted["command"], wanted["args"])
			if not answer["ok"]:
				return "%s: %s" % [wanted, answer["reason"]]
		if first.snapshot() != second.snapshot():
			return "the games differ after command %d, %s" % [sent.size(), wanted]
	var third := _unplayed(SEED)
	for wanted in sent:
		var answer: Dictionary = third.callv(wanted["command"], wanted["args"])
		if not answer["ok"]:
			return "third game, %s: %s" % [wanted, answer["reason"]]
	return _compare([
		["over", first.view()["ending"] != "", true],
		["R2b", third.snapshot() == first.snapshot(), true],
	])


func test_r2c_another_seed() -> String:
	var states := []
	for seed_value: int in [SEED, SEED + 1]:
		var game := _unplayed(seed_value)
		for i in ENOUGH:
			if game.view()["season"] > 1:
				break
			var wanted := _r2a_command(game)
			game.callv(wanted["command"], wanted["args"])
		states.append([game.view()["season"], game.snapshot()["rng_state"]])
	return _compare([
		["seasons", [states[0][0], states[1][0]], [2, 2]],
		["differ", states[0][1] != states[1][1], true],
	])


## Random commands reach places that the first ones do not. Each must be accepted.
func test_random_commands_are_accepted_to_the_end() -> String:
	var used := {}
	for seed_value in range(1, 11):
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		var game := _unplayed(seed_value)
		for i in ENOUGH:
			var wanted := GameFixtures.random_command(game, rng)
			if wanted.is_empty():
				break
			used[wanted["command"]] = true
			var answer: Dictionary = game.callv(wanted["command"], wanted["args"])
			if not answer["ok"]:
				return "seed %d, %s: %s" % [seed_value, wanted, answer["reason"]]
		if game.view()["ending"] == "":
			return "seed %d: no ending" % seed_value
	return _compare([["never used", Game.COMMANDS.filter(
			func(command: String) -> bool: return not used.has(command)), []]])


func test_new_game_takes_the_agenda_asked_for() -> String:
	var choices := ["voices", "ask", "missed"]
	var offered: Array = GameFixtures.new_game(5, "devotee", choices, "indago").view()["agenda"]["offered"]
	var game := GameFixtures.new_game(5, "devotee", choices, "indago", offered[1])
	return _compare([
		["Agenda", game.view()["agenda"]["id"], offered[1]],
		["when", [game.view()["season"], game.view()["step"]], [1, "council"]],
		["traits", [game.view()["wizard"]["potence"], game.view()["wizard"]["charisma"],
				game.view()["wizard"]["foresight"]], [3, 3, 3]],
	])


# --- Q8, Q10 and Q11: commands ---

func test_q8_the_names() -> String:
	var game := GameFixtures.game("F")
	return _compare([
		["names", Game.COMMANDS, EVERY_COMMAND.keys()],
		["how many", Game.COMMANDS.size(), 16],
		["not functions", Game.COMMANDS.filter(
				func(command: String) -> bool: return not game.has_method(command)), []],
	])


func test_q8_wrong_step() -> String:
	var new := _unplayed(1)
	var problem := _only(new, "origin", ["choose_origin"])
	new.choose_origin("", "devotee")
	problem += _only(new, "scene", ["choose"])
	new.choose("voices")
	new.choose("ask")
	problem += _only(new, "after a scene", ["continue_origin"])
	new.continue_origin()
	new.choose("missed")
	new.continue_origin()
	problem += _only(new, "order", ["choose_order"])
	new.choose_order("ars")
	problem += _only(new, "Agenda", ["choose_agenda"])
	new.choose_agenda(new.view()["agenda"]["offered"][0])
	var council := ["bring_censure", "sway", "vote", "call_vote"]
	problem += _only(new, "council", council)
	problem += _only(GameFixtures.game("T", {"sitting": true}), "tribunal", council)
	for row: Array in [
		["diplomacy", ["answer_event", "decline_event"]],
		["delegate", ["delegate", "skip_delegate"]],
		["actions", ["act", "end_actions"]],
		["stance", ["choose_stance"]],
	]:
		var changes := {"step": row[0], "event": "sealed_granary" if row[0] == "diplomacy" else ""}
		problem += _only(GameFixtures.game("F", changes), row[0], row[1])
	return problem


func test_q10_log_from() -> String:
	var new := _unplayed(1)
	var at_start := new.log_from()
	var game := GameFixtures.game("F", {"step": "actions"})
	game.act("gather", "aether")
	var first := game.log_from()
	game.act("gather", "resources")
	var second := game.log_from()
	game.act("gather", "prestige")
	return _compare([
		["at the start", at_start, 0],
		["first", first, 0],
		["second", second, 2],
		["refused", game.log_from(), 2],
		["what is new", Fixtures.entries(game._state, game.log_from()),
				["actions 2 to 1 action:gather", "resources 2 to 4 action:gather"]],
	])


func test_q11_no_game_with_a_fault() -> String:
	var faulty := Fixtures.data({"motions": "{}"})
	return _compare([
		["faults", faulty.faults.is_empty(), false],
		["game", Game.start(faulty, RandomNumberGenerator.new()), null],
		["without", Game.start(Fixtures.data(), RandomNumberGenerator.new()) != null, true],
	])


# --- Q12: the two paths of section 8 ---

func test_q12_a_boosted_answer_with_backlash() -> String:
	var wanted := [
		"actions 3 to 2 challenge:sealed_granary",
		"aether 4 to 3 challenge:sealed_granary",
		"aether 3 to 2 boost:sealed_granary",
		"roll challenge:sealed_granary",
		"scrutiny 2 to 3 backlash",
		"prestige 2 to 3 challenge:sealed_granary",
		"influence kem 0 to 2 challenge:sealed_granary",
		"challenge_done challenge:sealed_granary",
	]
	var play := func(seed_value: int) -> Game:
		var made := GameFixtures.game("T", {
			"step": "diplomacy", "scrutiny": 2, "event": "sealed_granary", "seed": seed_value,
		})
		made.answer_event("sealed_granary:0", 1)
		return made
	var found := Fixtures.seed_where(func(seed_value: int) -> bool:
		var result: Dictionary = play.call(seed_value).view()["log"][3]["result"]
		return result["success"] and result["backlash"])
	if found == 0:
		return "no seed"
	var game: Game = play.call(found)
	return _compare([
		["log", Fixtures.entries(game._state), wanted],
		["when", game.view()["log"].filter(func(entry: Dictionary) -> bool:
				return entry["season"] != 4 or entry["step"] != "diplomacy"), []],
		["step", [game.view()["season"], game.view()["step"]], [4, "delegate"]],
		["log_from", game.log_from(), 0],
		["secret log", game.snapshot()["secret_log"], []],
	])


func test_q12_from_a_stance_to_the_next_council() -> String:
	var wanted := [
		"verum influence ocelots 3 to 4 rival:verum",
		"agenda_finished verum rival:verum",
		"prestige 3 to 2 rival:verum",
		"vendex influence kem 1 to 2 rival:vendex",
		"rutilis influence indago 2 to 3 rival:rutilis",
		"roll verum scheme:verum",
		"influence kem 3 to 2 scheme:verum",
		"scrutiny 2 to 3 scheme:verum",
		"influence 1 to 0 season_end",
		"stance stance:respite",
		"busy 1 to 0 apprenti_return",
		"actions 0 to 2 stance:respite",
		"influence 0 to 2 stance:respite",
		"aether 4 to 6 stance:respite",
		"allies 1 to 2 stance:respite",
		"scrutiny 3 to 2 stance:respite",
		"motion motion:archive",
	]
	var motions: Array = Fixtures.data().motions["motions"].map(
			func(motion: Dictionary) -> String: return motion["id"])
	motions.erase("archive")
	var play := func(seed_value: int) -> Game:
		var made := GameFixtures.game("V", {
			"season": 5, "step": "stance", "stance": "guarded", "agenda": "grand_councilor",
			"agendas": ["forbidden_arts", "imperium", "canto_magica"],
			"plan": [4, 2, 3], "regard": [-1, -1, 1],
			"kem": [3, 0, 1, 0], "roth": [0, 0, 2, 0], "ithgar": [0, 0, 1, 0],
			"koinon": [2, 0, 0, 0], "ocelots": [0, 3, 0, 0],
			"indago": [0, 0, 0, 2], "ars": [3, 0, 0, 2], "vendex": [0, 1, 2, 0],
			"actions": 0, "influence": 1, "aether": 4, "allies": 1, "apprenti": 1, "busy": 1,
			"resources": 2, "prestige": 3, "scrutiny": 2, "motions_drawn": motions,
			"seed": seed_value,
		})
		made.choose_stance("respite", "allies")
		return made
	# Told from the state and not from the log, which is what is tested.
	var found := Fixtures.seed_where(func(seed_value: int) -> bool:
		var state: GameState = play.call(seed_value)._state
		return (state.arenas.of("verum", "ocelots") == 4 and state.arenas.of("vendex", "kem") == 2
				and state.arenas.of("rutilis", "indago") == 3
				and state.rivals.records.map(func(record: Dictionary) -> int: return record["plan"])
						== [5, 2, 4]
				and state.arenas.of("player", "kem") == 2))
	if found == 0:
		return "no seed"
	var game: Game = play.call(found)
	return _compare([
		["log", Fixtures.entries(game._state), wanted],
		["when", game.view()["log"].map(func(entry: Dictionary) -> String:
				return "%d %s" % [entry["season"], entry["step"]]),
				_times("5 rivals", 9) + _times("6 income", 7) + ["6 council"]],
		["secret log", game.snapshot()["secret_log"].map(func(entry: Dictionary) -> String:
				return "%s %s" % [entry["who"], entry.get("what", entry["kind"])]),
				["verum roll", "verum plan", "vendex roll", "rutilis roll", "rutilis plan"]],
		["step", [game.view()["season"], game.view()["step"]], [6, "council"]],
		["Agendas", game.view()["rivals"].map(
				func(rival: Dictionary) -> String: return rival["agenda"]),
				["forbidden_arts", "", ""]],
	])


# --- Q15 ---

func test_q15_games_are_let_go() -> String:
	# What is kept from the first game on, such as the data, is there before the count.
	_play_out(1)
	var before := Performance.get_monitor(Performance.OBJECT_COUNT)
	for seed_value in range(1, MANY_GAMES + 1):
		if _play_out(seed_value) == "":
			return "seed %d: no ending" % seed_value
	return _compare([["objects", Performance.get_monitor(Performance.OBJECT_COUNT), before]])


# --- Helpers ---

func _unplayed(seed_value: int) -> Game:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return Game.start(Fixtures.data(), rng)


## first_available(), but for the scenes, where R2a names the choices.
func _r2a_command(game: Game) -> Dictionary:
	for choice: Dictionary in game.setup()["choices"]:
		if choice["id"] in ["unguarded", "haggle", "examiners"]:
			return {"command": "choose", "args": [choice["id"]]}
	return GameFixtures.first_available(game)


## The ending of a whole game by first_available(), or "".
func _play_out(seed_value: int) -> String:
	var game := _unplayed(seed_value)
	for i in ENOUGH:
		var wanted := GameFixtures.first_available(game)
		if wanted.is_empty():
			break
		game.callv(wanted["command"], wanted["args"])
	return game._state.ending


## Every command but those that belong here is refused, and leaves everything as it was.
func _only(game: Game, where: String, belong: Array) -> String:
	var before := game.snapshot()
	var log_from := game.log_from()
	for command: String in EVERY_COMMAND:
		if command in belong:
			continue
		var answer: Dictionary = game.callv(command, EVERY_COMMAND[command])
		if answer != {"ok": false, "reason": "wrong_step"}:
			return "%s, %s: %s. " % [where, command, answer]
		if game.snapshot() != before or game.log_from() != log_from:
			return "%s, %s: something changed. " % [where, command]
	return ""


## Fixture V with the actions ended, and the same draws by hand on a second generator
## for the rivals who act.
func _step_7_by_hand(changes: Dictionary, acting: Array) -> String:
	var game := GameFixtures.game("V", changes)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	rng.state = game._state.rng.state
	var influence: Dictionary = game.snapshot()["arenas"]["influence"]
	var plans := {"verum": 0, "vendex": 0, "rutilis": 0}
	for rival: String in plans:
		plans[rival] = game._state.rivals.of(rival)["plan"]
	for rival: String in acting:
		influence[ARENAS_USED[rival][rng.randi_range(0, 1)]][rival] += 1
		if _successes(rng, 4) >= 2:
			plans[rival] += 1
	var schemes: bool = game._state.rivals.of("vendex")["regard"] < 0
	var works := schemes and _successes(rng, 4) >= _successes(rng, 3)
	if works:
		influence["ars"]["player"] -= 1
	game.end_actions()
	var after := game.snapshot()
	var found := {}
	for record: Dictionary in after["rivals"]:
		found[record["id"]] = record["plan"]
	return _compare([
		["over", after["ending"] != "", true],
		["arenas", after["arenas"]["influence"], influence],
		["plans", found, plans],
		["schemes", after["log"].filter(func(entry: Dictionary) -> bool:
				return entry["kind"] == "roll" and entry["why"] == "scheme:vendex").map(
						func(entry: Dictionary) -> bool: return entry["result"]["success"]),
				[works] if schemes else []],
		["scrutiny", after["scrutiny"]["value"], 3 if works else 2],
		["generator", after["rng_state"], rng.state],
	])


func _successes(rng: RandomNumberGenerator, dice: int) -> int:
	var successes := 0
	for i in dice:
		if rng.randi_range(1, 6) >= 4:
			successes += 1
	return successes


func _times(text: String, count: int) -> Array:
	var list := []
	list.resize(count)
	list.fill(text)
	return list


## Each row is [what, found, expected].
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: expected %s, got %s" % [row[0], row[2], row[1]]
	return ""

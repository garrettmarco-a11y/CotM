extends RefCounted
## Q1, Q2, Q4 and Q5 of hub/specs/rules-code.md and R2d of season-and-stances.md. Also
## prices, actions and the ending, Answers (A2), and the fixtures of section 10.4.

const SIM_PATH := "res://scripts/sim"
## The fields of 2.5.
const SNAPSHOT_KEYS: Array[String] = [
	"season", "step", "stance", "next_stance", "next_gift", "gift", "actions_left", "influence",
	"done_this_season", "ending", "ending_season", "ending_step", "setup", "rng_state", "log",
	"secret_log", "wizard", "arenas", "council", "rivals", "agenda", "scrutiny", "challenges",
]
const PART_KEYS := {
	"wizard": ["name", "people", "order", "potence", "charisma", "foresight", "aether", "allies",
		"apprenti", "prestige", "resources", "busy"],
	"arenas": ["influence", "this_start", "last_start"],
	"council": ["drawn", "motion", "target", "sways", "sways_used", "voted_with"],
	"agenda": ["offered", "id", "steps", "completed"],
	"scrutiny": ["value", "survived", "sitting"],
	"challenges": ["drawn", "event", "table", "aether_income"],
	"setup": ["step", "origin", "scene"],
}
const FIXTURES: Array[String] = ["F", "G", "C", "V", "N", "T", "K"]


# --- Q1 ---

func test_q1_numbers_with_an_amount() -> String:
	# The change to V, the name of the function, what stands before the amount, the
	# amount, then `who`, `what`, `where`, `before` and `after`.
	var faults := []
	for row: Array in [
		[{}, "change_trait", ["potence"], 2, "player", "potence", "", 3, 5],
		[{"potence": 9}, "change_trait", ["potence"], 3, "player", "potence", "", 9, 10],
		[{"foresight": 2}, "change_trait", ["foresight"], -4, "player", "foresight", "", 2, 1],
		[{}, "change_background", ["aether"], 2, "player", "aether", "", 3, 5],
		[{"allies": 9}, "change_background", ["allies"], 3, "player", "allies", "", 9, 10],
		[{}, "change_background", ["prestige"], -4, "player", "prestige", "", 2, 0],
		[{}, "change_background", ["resources"], -1, "player", "resources", "", 2, 1],
		[{"apprenti": 10}, "change_background", ["apprenti"], 1, "player", "apprenti", "", 10, 10],
		[{"apprenti": 3}, "make_busy", [], 2, "player", "busy", "", 0, 2],
		[{}, "change_scrutiny", [], 1, "player", "scrutiny", "", 2, 3],
		[{}, "change_scrutiny", [], 5, "player", "scrutiny", "", 2, 6],
		[{}, "change_scrutiny", [], -3, "player", "scrutiny", "", 2, 0],
		[{}, "change_regard", ["verum"], 1, "verum", "regard", "", 1, 2],
		[{}, "change_regard", ["verum"], 4, "verum", "regard", "", 1, 3],
		[{}, "change_regard", ["vendex"], -4, "vendex", "regard", "", -1, -3],
		[{"evidence": [0, 3, 0], "known": [0, 2, 0]}, "change_evidence", ["vendex"], 40,
			"vendex", "evidence", "", 3, 43],
		[{"evidence": [0, 3, 0]}, "change_evidence", ["vendex"], -4, "vendex", "evidence", "", 3, 0],
		[{}, "change_arena", ["player", "kem"], 2, "player", "influence", "kem", 0, 2],
		[{}, "change_arena", ["rutilis", "rutilis"], 9, "rutilis", "influence", "rutilis", 2, 10],
		[{}, "change_arena", ["player", "ars"], -3, "player", "influence", "ars", 2, 0],
		[{}, "change_influence", [], 20, "player", "influence", "", 3, 23],
		[{}, "change_influence", [], -5, "player", "influence", "", 3, 0],
		[{}, "change_agenda_steps", [], 1, "player", "agenda_steps", "", 0, 1],
		[{"steps": 1}, "change_agenda_steps", [], -2, "player", "agenda_steps", "", 1, 0],
		[{}, "change_aether_income", [], 1, "player", "aether_income", "", 0, 1],
		[{"aether_income": 1}, "change_aether_income", [], -2, "player", "aether_income", "", 1, 0],
	]:
		var state := Fixtures.state("V", row[0])
		var changed: int = state.callv(row[1], row[2] + [row[3], "test:why"])
		faults.append(_logged_as(state, row, changed, row[3], state.game_log.public_entries()))
		if not state.game_log.secret_entries().is_empty():
			faults.append("%s: a secret entry" % [row])
		faults.append(_nothing_for_zero(row[1], row[2] + [0, "test:why"]))
	return _first(faults)


func test_q1_numbers_that_are_set() -> String:
	var faults := []
	for row: Array in [
		[{}, "set_influence", [], 5, "player", "influence", "", 3, 5],
		[{}, "set_influence", [], 0, "player", "influence", "", 3, 0],
		[{}, "set_influence", [], -1, "player", "influence", "", 3, 0],
		[{}, "set_actions", [], 4, "player", "actions", "", 3, 4],
		[{}, "set_actions", [], 0, "player", "actions", "", 3, 0],
		[{}, "set_actions", [], -1, "player", "actions", "", 3, 0],
	]:
		var state := Fixtures.state("V")
		var changed: int = state.callv(row[1], [row[3], "test:why"])
		faults.append(_logged_as(state, row, changed, row[3] - 3, state.game_log.public_entries()))
		faults.append(_nothing_for_zero(row[1], [3, "test:why"]))
	return _first(faults)


func test_q1_a_plan_is_always_secret() -> String:
	var faults := []
	for row: Array in [
		[{"plan": [0, 3, 0]}, "change_plan", ["vendex"], 1, "vendex", "plan", "", 3, 4],
		[{"plan": [0, 4, 0]}, "change_plan", ["vendex"], 3, "vendex", "plan", "", 4, 5],
		[{"plan": [0, 1, 0]}, "change_plan", ["vendex"], -2, "vendex", "plan", "", 1, 0],
	]:
		var state := Fixtures.state("V", row[0])
		var changed := state.change_plan("vendex", row[3], "test:why")
		faults.append(_logged_as(state, row, changed, row[3], state.game_log.secret_entries()))
		if state.game_log.public_count() != 0:
			faults.append("%s: a public entry" % [row])
	faults.append(_nothing_for_zero("change_plan", ["vendex", 0, "test:why"]))
	return _first(faults)


func test_q1_apprenti_return() -> String:
	var state := Fixtures.state("V", {"apprenti": 3, "busy": 2})
	var changed := state.return_apprenti("apprenti_return")
	var again := state.return_apprenti("apprenti_return")
	return _compare([
		["given", [changed, again], [-2, 0]],
		["log", Fixtures.entries(state), ["busy 2 to 0 apprenti_return"]],
		["due", state.game_log.public_entries()[0]["due"], -2],
	])


func test_q1_too_few_apprenti_are_free() -> String:
	var state := Fixtures.state("V", {"apprenti": 3, "busy": 2})
	var before := state.snapshot()
	return _compare([
		["given", state.make_busy(2, "test"), 0],
		["state", state.snapshot(), before],
	])


## W5, and row 20 of section 11 of rules-code.md.
func test_losing_busy_apprenti_is_logged_twice() -> String:
	var state := Fixtures.state("V", {"apprenti": 3, "busy": 2})
	var changed := state.change_background("apprenti", -2, "test")
	return _compare([
		["given", changed, -2],
		["log", Fixtures.entries(state), ["apprenti 3 to 1 test", "busy 2 to 1 test"]],
	])


func test_numbers_that_do_not_exist_are_refused() -> String:
	var state := Fixtures.state("V")
	var before := state.snapshot()
	return _compare([
		["Magery", state.change_trait("magery", 1, "test"), 0],
		["a rival", state.change_regard("indago", 1, "test"), 0],
		["an arena", state.change_arena("player", "solei", 1, "test"), 0],
		["state", state.snapshot(), before],
	])


# --- Q2 ---

func test_q2_only_game_state_writes_changes() -> String:
	var found := []
	for file in DirAccess.get_files_at(SIM_PATH):
		if file.ends_with(".gd") and FileAccess.get_file_as_string(
				SIM_PATH + "/" + file).contains("game_log." + "change("):
			found.append(file)
	return _compare([["files", found, ["game_state.gd"]]])


# --- Q4 ---

func test_q4_games_are_freed() -> String:
	Fixtures.data()
	var before := Performance.get_monitor(Performance.OBJECT_COUNT)
	_make_and_let_go(1)
	var after_one := Performance.get_monitor(Performance.OBJECT_COUNT)
	_make_and_let_go(1000)
	var after_all := Performance.get_monitor(Performance.OBJECT_COUNT)
	return _compare([["after one", after_one, before], ["after 1,000", after_all, before]])


# --- Q5 and R2d ---

func test_q5_snapshot() -> String:
	var faults := []
	for name in ["new"] + FIXTURES:
		var first := _state(name).snapshot()
		var keys := first.keys()
		keys.sort()
		var expected := SNAPSHOT_KEYS.duplicate()
		expected.sort()
		if keys != expected:
			faults.append("%s: the keys %s" % [name, keys])
		for part: String in PART_KEYS:
			var part_keys: Array = [] if name == "new" and part == "wizard" else PART_KEYS[part]
			if first[part].keys() != part_keys:
				faults.append("%s, %s: the keys %s" % [name, part, first[part].keys()])
		faults.append(_not_plain(first, name))
		if first != _state(name).snapshot():
			faults.append("%s: two made alike differ" % name)
	return _first(faults)


func test_r2d_a_snapshot_is_a_copy() -> String:
	var state := Fixtures.state("K", {"table": ["legions_unpaid"], "motions_drawn": ["levy"]})
	state.change_scrutiny(1, "test")
	state.change_plan("verum", 1, "test")
	var before := state.snapshot()
	_spoil(state.snapshot())
	return _compare([["state", state.snapshot(), before]])


# --- The other functions of 2.4 ---

func test_make() -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var drawn_before := rng.state
	var state := GameState.make(Fixtures.data(), rng)
	return _compare([
		["when", [state.season, state.step, state.step_over], [0, "setup", false]],
		["setup", state.setup, {"step": "choose_origin", "origin": "", "scene": 0}],
		["wizard", state.wizard, null],
		["numbers", [state.actions_left, state.influence, state.challenges.aether_income], [0, 0, 0]],
		["generator", state.rng.state, drawn_before],
		["log", state.game_log.public_count(), 0],
		["regard", [state.rivals.of("verum")["regard"], state.rivals.of("vendex")["regard"],
				state.rivals.of("rutilis")["regard"]], [1, -1, 0]],
		["steps", GameState.STEPS, ["income", "council", "diplomacy", "delegate", "actions",
				"stance", "rivals"]],
	])


func test_enter() -> String:
	var state := Fixtures.state("F")
	state.step_over = true
	state.enter(3, "delegate")
	return _compare([
		["state", [state.season, state.step, state.step_over], [3, "delegate", false]],
		["log", [state.game_log.season, state.game_log.step], [3, "delegate"]],
	])


func test_missing() -> String:
	var state := Fixtures.state("K", {"influence": 1, "aether": 0, "allies": 1})
	return _compare([
		["some", state.missing({"influence": 3, "allies": 1, "aether": 1}),
				{"influence": 2, "aether": 1}],
		["none", state.missing({"influence": 1, "allies": 1}), {}],
		["nothing asked", state.missing({}), {}],
		["Scrutiny", state.missing({"scrutiny": 9}), {}],
	])


func test_pay() -> String:
	var state := Fixtures.state("K")
	var paid := state.pay({"influence": 2, "aether": 3, "scrutiny": 2}, "test")
	var logged := Fixtures.entries(state)
	var before := state.snapshot()
	return _compare([
		["paid", paid, true],
		["log", logged, ["influence 3 to 1 test", "aether 3 to 0 test", "scrutiny 2 to 4 test"]],
		["too little", state.pay({"influence": 1, "aether": 1}, "test"), false],
		["a negative price", state.pay({"influence": -1}, "test"), false],
		["Apprenti", state.pay({"apprenti": 1}, "test"), false],
		["state", state.snapshot(), before],
		["nothing", state.pay({}, "test"), true],
	])


func test_spend_action() -> String:
	var state := Fixtures.state("K")
	state.spend_action(1, "action:gather")
	state.spend_action(1, "action:further_agenda", "further_agenda")
	return _compare([
		["log", Fixtures.entries(state),
				["actions 3 to 2 action:gather", "actions 2 to 1 action:further_agenda"]],
		["done", state.done_this_season, ["further_agenda"]],
	])


func test_hold_and_value() -> String:
	var state := Fixtures.state("V", {"kem": [4, 0, 1, 0], "busy": 1, "steps": 2, "aether_income": 3})
	var rows := []
	for row: Array in [
		["potence", "", 0, 1], ["potence", "", 11, 10], ["aether", "", -1, 0], ["aether", "", 11, 10],
		["scrutiny", "", 7, 6], ["scrutiny", "", -1, 0], ["regard", "", -4, -3], ["regard", "", 4, 3],
		["plan", "", 6, 5], ["influence", "kem", 11, 10], ["influence", "", 11, 11],
		["influence", "", -1, 0], ["evidence", "", 40, 40], ["actions", "", -1, 0],
	]:
		rows.append(["hold %s" % [row], GameState.hold(row[0], row[1], row[2]), row[3]])
	for row: Array in [
		["player", "magery", "", 3], ["player", "allies", "", 2], ["player", "busy", "", 1],
		["player", "scrutiny", "", 2], ["player", "actions", "", 3], ["player", "influence", "", 3],
		["player", "influence", "kem", 4], ["vendex", "influence", "kem", 1],
		["vendex", "regard", "", -1], ["player", "agenda_steps", "", 2],
		["player", "aether_income", "", 3],
	]:
		rows.append(["value %s" % [row], state.value(row[0], row[1], row[2]), row[3]])
	return _compare(rows)


func test_finish() -> String:
	var state := Fixtures.state("N")
	state.step_over = true
	state.finish("agenda_completed")
	return _compare([
		["state", [state.ending, state.ending_season, state.ending_step, state.step_over],
				["agenda_completed", 4, "actions", false]],
		["entry", state.game_log.public_entries(), [{
			"kind": "ending", "season": 4, "step": "actions", "who": "player",
			"why": "ending:agenda_completed", "ending": "agenda_completed",
		}]],
	])


func test_clear_meeting() -> String:
	var council := Fixtures.state("C", {
		"motions_drawn": ["levy"], "motion": "levy", "target": "verum", "voted_with": ["verum"],
	}).council
	council.sways["verum"] = 1
	council.sways_used = 1
	council.clear_meeting()
	return _compare([["council", council.snapshot(), {
		"drawn": ["levy"], "motion": "", "target": "",
		"sways": {"verum": 0, "vendex": 0, "rutilis": 0}, "sways_used": 0, "voted_with": ["verum"],
	}]])


# --- Answers ---

func test_answers() -> String:
	return _compare([
		["ok", Answers.ok(), {"ok": true, "reason": ""}],
		["refuse", Answers.refuse("at_limit"), {"ok": false, "reason": "at_limit"}],
		["available", Answers.entry("gather", "aether", ""),
				{"id": "gather", "choice": "aether", "available": true, "reason": ""}],
		["unavailable", Answers.entry("gather", "aether", "at_limit"),
				{"id": "gather", "choice": "aether", "available": false, "reason": "at_limit"}],
	])


## A2 of season-and-stances.md: each reason comes before those below it.
func test_general_reasons_in_order() -> String:
	var state := Fixtures.state("V", {"actions": 0, "done": ["further_agenda"]})
	var rows := [
		["nothing wrong", Answers.general(state, "actions", true), ""],
		["already_done", Answers.general(state, "actions", true, 0, "further_agenda"), "already_done"],
		["another", Answers.general(state, "actions", true, 0, "gather"), ""],
		["no_actions", Answers.general(state, "actions", true, 1, "further_agenda"), "no_actions"],
		["unknown", Answers.general(state, "actions", false, 1, "further_agenda"), "unknown"],
		["wrong_step", Answers.general(state, "stance", false, 1, "further_agenda"), "wrong_step"],
	]
	state.step_over = true
	rows.append(["the step is over", Answers.general(state, "actions", true), "wrong_step"])
	state.finish("expelled")
	rows.append(["game_over", Answers.general(state, "stance", false, 1), "game_over"])
	return _compare(rows)


# --- The fixtures ---

func test_fixtures_have_the_numbers_of_the_specs() -> String:
	var rows := []
	# Season, step, actions, Influence; Æther, Allies, Apprenti, Prestige, Resources;
	# Scrutiny.
	for row: Array in [
		["F", {}, [2, "income", 0, 0, 3, 1, 1, 2, 2, 2]],
		["F", {"step": "delegate"}, [2, "delegate", 3, 0, 3, 1, 1, 2, 2, 2]],
		["G", {}, [2, "actions", 3, 3, 3, 2, 1, 2, 2, 2]],
		["C", {}, [2, "council", 3, 3, 4, 1, 1, 2, 2, 2]],
		["V", {}, [3, "actions", 3, 3, 3, 2, 1, 2, 2, 2]],
		["N", {}, [4, "actions", 3, 3, 5, 5, 1, 4, 5, 1]],
		["T", {}, [4, "council", 3, 3, 4, 1, 1, 2, 2, 5]],
		["T", {"step": "income"}, [4, "income", 0, 0, 3, 1, 1, 2, 2, 5]],
		["K", {"table": ["legions_unpaid"]}, [2, "actions", 3, 3, 3, 2, 1, 2, 2, 2]],
		["K", {"event": "sealed_granary"}, [2, "diplomacy", 3, 3, 3, 2, 1, 2, 2, 2]],
	]:
		var state := Fixtures.state(row[0], row[1])
		var wizard := state.wizard
		rows.append(["%s with %s" % [row[0], row[1]], [state.season, state.step, state.actions_left,
				state.influence, wizard.aether, wizard.allies, wizard.apprenti, wizard.prestige,
				wizard.resources, state.scrutiny.value], row[2]])
		rows.append([row[0] + " wizard", [wizard.order, wizard.potence, wizard.charisma,
				wizard.foresight, wizard.busy, state.stance, wizard.people, wizard.name],
				["ars", 3, 3, 3, 0, "wary", "human", "Maren Tallis"]])
		rows.append([row[0] + " log", state.game_log.public_count(), 0])
	return _compare(rows)


func test_fixtures_deal_the_agendas() -> String:
	var rows := []
	for row: Array in [
		[{}, ["canto_magica", "imperium"], "imperium",
			["canto_magica", "grand_councilor", "forbidden_arts"]],
		[{"agenda": "imperium"}, ["canto_magica", "imperium"], "imperium",
			["canto_magica", "forbidden_arts", "grand_councilor"]],
		[{"agenda": "forbidden_arts"}, ["forbidden_arts", "imperium"], "forbidden_arts",
			["canto_magica", "imperium", "grand_councilor"]],
		[{"agendas": ["forbidden_arts", "canto_magica", "grand_councilor"]},
			["canto_magica", "imperium"], "imperium",
			["forbidden_arts", "canto_magica", "grand_councilor"]],
	]:
		var state := Fixtures.state("N", row[0])
		rows.append([str(row[0]), [state.agenda.offered, state.agenda.id,
				state.rivals.records.map(func(rival: Dictionary) -> String: return rival["agenda"])],
				[row[1], row[2], row[3]]])
	return _compare(rows)


func test_fixtures_changes() -> String:
	var state := Fixtures.state("K", {
		"order": "indago", "kem": [1, 2, 3, 4], "finished": [false, true, false],
		"table": ["koinon_price", {"id": "legions_unpaid", "seasons_left": 1}],
		"foundation": true, "done": ["further_agenda"], "seed": 9, "survived": 2,
	})
	var ten := RandomNumberGenerator.new()
	ten.seed = 9
	return _compare([
		["the Order", [state.wizard.order, state.arenas.of("player", "indago"),
				state.arenas.of("player", "ars"), state.wizard.apprenti], ["indago", 2, 0, 1]],
		["an arena", state.arenas.influence["kem"],
				{"player": 1, "verum": 2, "vendex": 3, "rutilis": 4}],
		["this_start", state.arenas.this_start, state.arenas.influence],
		["last_start", state.arenas.last_start, state.arenas.influence],
		["finished", [state.rivals.of("vendex")["finished"], state.rivals.of("vendex")["plan"]],
				[true, 5]],
		["table", state.challenges.table, [{"id": "koinon_price", "seasons_left": 3},
				{"id": "legions_unpaid", "seasons_left": 1}]],
		["drawn", state.challenges.drawn.size(), 12],
		["the foundation", Fixtures.state("N", {"foundation": true}).arenas.of("player", "kem"), 4],
		["done", state.done_this_season, ["further_agenda"]],
		["survived", state.scrutiny.survived, 2],
		["generator", state.rng.state, ten.state],
	])


func test_fixtures_at() -> String:
	var rows := []
	# Season, step, whether it is over, and the step the game is at.
	for row: Array in [
		[2, "council", false, "council"], [2, "council", true, "diplomacy"],
		[2, "actions", true, "stance"], [8, "actions", true, "rivals"],
		[2, "rivals", true, "income"], [8, "rivals", true, ""],
	]:
		var state := Fixtures.state("F", {"season": row[0], "step": row[1]})
		state.step_over = row[2]
		var found := GameState.STEPS.filter(
				func(step: String) -> bool: return Fixtures.at(state, step))
		rows.append([str(row), found, [] if row[3] == "" else [row[3]]])
	var over := Fixtures.state("F")
	over.finish("expelled")
	rows.append(["game over", Fixtures.at(over, "income"), false])
	return _compare(rows)


func test_fixtures_dice_and_seeds() -> String:
	var state := Fixtures.state("F")
	var preview := Rolls.preview(state, "charisma", {"opponent": {"base": 4}})
	var all := Fixtures.all_of(preview, 1, 4)
	return _compare([
		["all_of", [all["dice"], all["opponent_dice"]], [[4, 4, 4, 4], [4, 4, 4, 4]]],
		["seed_where", Fixtures.seed_where(func(number: int) -> bool: return number == 12), 12],
		["no seed", Fixtures.seed_where(func(_number: int) -> bool: return false), 0],
	])


# --- Helpers ---

func _state(name: String) -> GameState:
	if name != "new":
		return Fixtures.state(name)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	return GameState.make(Fixtures.data(), rng)


func _make_and_let_go(count: int) -> void:
	for i in count:
		var state := GameState.make(Fixtures.data(), RandomNumberGenerator.new())
		state.wizard = Wizard.new()
		state.take_order("aedilis")
		state.change_evidence("vendex", 2, "test")
		state.snapshot()


## `row` ends with who, what, where, before and after.
func _logged_as(state: GameState, row: Array, changed: int, due: int, entries: Array) -> String:
	var expected := {
		"kind": "change", "season": 3, "step": "actions", "who": row[4], "what": row[5],
		"where": row[6], "before": row[7], "after": row[8], "amount": row[8] - row[7], "due": due,
		"why": "test:why",
	}
	return _compare([
		["%s: entries" % [row], entries, [expected]],
		["%s: given" % [row], changed, row[8] - row[7]],
		["%s: now" % [row], state.value(row[4], row[5], row[6]), row[8]],
	])


func _nothing_for_zero(function: String, arguments: Array) -> String:
	var state := Fixtures.state("V")
	var before := state.snapshot()
	return _compare([
		[function + " with 0", state.callv(function, arguments), 0],
		[function + " with 0: state", state.snapshot(), before],
	])


## What is in a value that is not a number, string, boolean, array or dictionary.
func _not_plain(value: Variant, at: String) -> String:
	if value is Array or value is Dictionary:
		for key: Variant in (value.keys() if value is Dictionary else range(value.size())):
			if value is Dictionary and typeof(key) != TYPE_STRING:
				return "%s: the key %s" % [at, key]
			var fault := _not_plain(value[key], "%s.%s" % [at, key])
			if fault != "":
				return fault
		return ""
	if typeof(value) in [TYPE_INT, TYPE_FLOAT, TYPE_STRING, TYPE_BOOL]:
		return ""
	return "%s: %s" % [at, type_string(typeof(value))]


## Changes everything in it, at every depth.
func _spoil(value: Variant) -> void:
	for key: Variant in (value.keys() if value is Dictionary else range(value.size())):
		if value[key] is Dictionary or value[key] is Array:
			_spoil(value[key])
		elif value[key] is int:
			value[key] += 1
		elif value[key] is String:
			value[key] += "x"
		elif value[key] is bool:
			value[key] = not value[key]


func _first(faults: Array) -> String:
	for fault: String in faults:
		if fault != "":
			return fault
	return ""


## Each row is what it is about, what was found and what was expected.
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: %s, expected %s" % row
	return ""

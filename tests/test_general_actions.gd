extends RefCounted
## The four general actions: A1a, A1b, A2b, A2d, A3a to A3e, A4a to A4g, A5a to A5e,
## A6a to A6d, L1b and L1c of hub/specs/season-and-stances.md; T24 of
## wizard-and-origins.md; R7e of arenas-and-influence.md; V1e of
## scrutiny-and-tribunals.md. `outcomes` has the form of H10 of challenges.md. The static
## helpers at the end are also used by the tests of the other actions.

const FindSeed := preload("res://tests/find_seed.gd")
const OK := {"ok": true, "reason": ""}
const SUCCESS := 4
const FAILURE := 2
## The fields of a change in `outcomes`.
const CHANGE: Array[String] = ["who", "what", "where", "before", "after", "amount", "due"]


# --- A1 and A2 ---

func test_a1a_an_action_can_be_repeated() -> String:
	var state := _state()
	var rows := []
	for i in 3:
		rows.append(["time %d" % (i + 1), GeneralActions.act(state, "gather", "resources", 0), OK])
	rows.append(["numbers", _numbers(state, ["resources", "actions"]), [8, 0]])
	rows.append(["step", Fixtures.at(state, "actions"), true])
	return _compare(rows)


func test_a1b_a_failure_costs_the_action_only() -> String:
	var preview: Dictionary = _entry(_state(), "gather_allies")["preview"]
	var state := _state({"seed": FindSeed.find(preview, 0, {"success": false})})
	var expected := state.snapshot()
	var answer := GeneralActions.act(state, "gather_allies", "", 0)
	var found := state.snapshot()
	expected["actions_left"] = 2
	for changed: String in ["log", "rng_state"]:
		found.erase(changed)
		expected.erase(changed)
	return _compare([
		["answer", answer, OK],
		["allies", state.wizard.allies, 1],
		["state", found, expected],
		["log", Fixtures.entries(state),
				["actions 3 to 2 action:gather_allies", "roll action:gather_allies"]],
	])


func test_a2b_no_actions_comes_before_at_limit() -> String:
	return _refused(_state({"actions": 0, "aether": 10}), "gather", "aether", 0, "no_actions")


func test_a2d_bad_boosts() -> String:
	var state := _state()
	var problem := _refused(state, "gather_allies", "", 2, "bad_boosts")
	if problem != "":
		return problem
	return _compare([["numbers", _numbers(state, ["allies", "actions"]), [1, 3]]])


## The first reason in the order of A2, each on a state where later ones are true.
func test_refused_commands_change_nothing() -> String:
	var over := _state({"actions": 0, "aether": 10})
	over.finish("expelled")
	var finished := _state()
	finished.step_over = true
	for row: Array in [
		[over, "gather", "aether", 9, "game_over"],
		[_state({"step": "stance", "actions": 0}), "gather", "prestige", 9, "wrong_step"],
		[finished, "gather", "aether", 0, "wrong_step"],
		[_state({"actions": 0}), "gather", "prestige", 9, "unknown"],
		[_state(), "gather", "", 0, "unknown"],
		[_state(), "gather_allies", "aether", 0, "unknown"],
		[_state(), "public_service", "potence", 0, "unknown"],
		[_state(), "lie_low", "aether", 0, "unknown"],
		[_state(), "dance", "", 0, "unknown"],
		[_state({"actions": 0, "scrutiny": 0}), "lie_low", "", 9, "no_actions"],
		[_state({"aether": 10}), "gather", "aether", 9, "at_limit"],
		[_state({"allies": 10}), "gather_allies", "", 9, "at_limit"],
		[_state({"prestige": 10}), "public_service", "charisma", 9, "at_limit"],
		[_state({"scrutiny": 0}), "lie_low", "", 9, "no_scrutiny"],
		[_state(), "gather", "aether", 1, "bad_boosts"],
		[_state(), "lie_low", "", 1, "bad_boosts"],
		[_state(), "public_service", "charisma", -1, "bad_boosts"],
		[_state({"busy": 1}), "public_service", "foresight", 1, "bad_boosts"],
	]:
		var problem := _refused(row[0], row[1], row[2], row[3], row[4])
		if problem != "":
			return problem
	return ""


func test_a2_entries_in_order() -> String:
	var state := _state({"aether": 9})
	var before := state.snapshot()
	var entries := GeneralActions.entries(state)
	var ids := entries.map(func(entry: Dictionary) -> Array: return [entry["id"], entry["choice"]])
	var fields := entries.map(func(entry: Dictionary) -> Array: return entry.keys())
	var common := ["id", "choice", "available", "reason"]
	var plain := common + ["gives", "after", "outcomes"]
	var rolled := common + ["preview", "outcomes"]
	return _compare([
		["ids", ids, [
			["gather", "aether"], ["gather", "resources"], ["gather_allies", ""],
			["public_service", "charisma"], ["public_service", "foresight"], ["lie_low", ""],
		]],
		["fields", fields, [plain, plain, rolled, rolled, rolled, plain]],
		["gather aether", [entries[0]["gives"], entries[0]["after"]], [{"aether": 3}, {"aether": 10}]],
		["lie low", [entries[5]["gives"], entries[5]["after"]], [{"scrutiny": -2}, {"scrutiny": 0}]],
		["state", state.snapshot(), before],
	])


## The screen reads the list at any time, before there is a wizard too.
func test_a2_entries_before_the_wizard() -> String:
	var state := GameState.make(Fixtures.data(), RandomNumberGenerator.new())
	var entries := GeneralActions.entries(state)
	for entry in entries:
		if entry["reason"] != "wrong_step" or entry["outcomes"] != []:
			return str(entry)
	return _compare([["entries", entries.size(), 6]])


# --- outcomes ---

func test_outcomes_are_what_then_happens() -> String:
	var most_boosts := {}
	for level: Dictionary in levels():
		for entry in GeneralActions.entries(_state(level)):
			var id: String = entry["id"]
			var choice: String = entry["choice"]
			var preview: Dictionary = entry.get("preview", {})
			var problem := shown_is_done(entry["outcomes"], preview,
					_state.bind(level),
					func(state: GameState, result: Dictionary) -> void:
						GeneralActions.apply(state, id, choice, result))
			if problem != "":
				return "%s %s with %s: %s" % [id, choice, level, problem]
			var tried: int = entry["outcomes"].size() - 1
			most_boosts[[id, choice]] = maxi(tried, most_boosts.get([id, choice], 0))
	return _compare([["most boosts", most_boosts.values(), [0, 0, 2, 2, 2, 0]]])


func test_outcomes_cut_short_by_a_limit() -> String:
	var rows := []
	for row: Array in [
		["gather", "aether", {"aether": 9}, 0, ["aether", 9, 10, 1, 3]],
		["gather", "resources", {"resources": 9}, 0, ["resources", 9, 10, 1, 2]],
		["gather", "aether", {"aether": 10}, 0, ["aether", 10, 10, 0, 3]],
		["gather_allies", "", {"allies": 9}, 0, ["allies", 9, 10, 1, 2]],
		# The Ally spent is counted first, so that both fit.
		["gather_allies", "", {"allies": 9}, 1, ["allies", 8, 10, 2, 2]],
		["gather_allies", "", {"allies": 9}, 2, ["allies", 7, 9, 2, 2]],
		["public_service", "charisma", {"prestige": 10}, 0, ["prestige", 10, 10, 0, 1]],
		["lie_low", "", {"scrutiny": 1}, 0, ["scrutiny", 1, 0, -1, -2]],
		["lie_low", "", {"scrutiny": 0}, 0, ["scrutiny", 0, 0, 0, -2]],
	]:
		var outcomes: Array = _entry(_state(row[2]), row[0], row[1])["outcomes"]
		var want: Array = row[4]
		rows.append([str(row), outcomes[row[3]]["success"], [{
			"who": "player", "what": want[0], "where": "",
			"before": want[1], "after": want[2], "amount": want[3], "due": want[4],
		}]])
	return _compare(rows)


func test_outcomes_have_a_failure_only_with_a_roll() -> String:
	var rows := []
	for entry in GeneralActions.entries(_state()):
		for outcome: Dictionary in entry["outcomes"]:
			rows.append([entry["id"], outcome.keys(),
					["success", "failure"] if entry.has("preview") else ["success"]])
			rows.append([entry["id"] + " failing", outcome.get("failure", []), []])
	return _compare(rows)


# --- A3 ---

func test_a3a_to_a3d_gather() -> String:
	var rows := []
	for row: Array in [
		["A3a", {"order": "indago"}, "aether", 5],
		["A3b", {}, "aether", 6],
		["A3c", {}, "resources", 4],
		["A3d", {"resources": 9}, "resources", 10],
	]:
		var state := _state(row[1])
		var foreseen: Dictionary = _entry(state, "gather", row[2])["after"]
		rows.append([row[0] + " answer", GeneralActions.act(state, "gather", row[2], 0), OK])
		rows.append([row[0], _numbers(state, [row[2], "actions"]), [row[3], 2]])
		rows.append([row[0] + " foreseen", foreseen, {row[2]: row[3]}])
		if row[0] == "A3d":
			rows.append(["A3d log", _due_and_amount(state), [2, 1]])
	return _compare(rows)


func test_a3e_gather_at_the_limit() -> String:
	var state := _state({"aether": 10})
	var problem := _refused(state, "gather", "aether", 0, "at_limit")
	if problem != "":
		return problem
	return _compare([["resources", _entry(state, "gather", "resources")["available"], true]])


# --- A4 ---

func test_a4a_the_preview() -> String:
	var preview: Dictionary = _entry(_state(), "gather_allies")["preview"]
	var texts: Array = preview["options"].map(
			func(option: Dictionary) -> String: return Dice.percent_text(option["chance"]))
	return _compare([
		["dice", [preview["base_dice"], preview["difficulty"], preview["boosts_available"]], [3, 1, 1]],
		["chances", _chances(preview), [7.0 / 8, 15.0 / 16]],
		["texts", texts, ["88%", "94%"]],
		["given", [preview["on_success"], preview["on_failure"], preview["price"]],
				[{"allies": 2}, {}, {}]],
	])


func test_a4b_to_a4d_and_a4f_the_roll() -> String:
	var rows := []
	for row: Array in [
		["A4b", 1, 0, SUCCESS, 3],
		["A4c", 1, 1, SUCCESS, 2],
		["A4d", 1, 1, FAILURE, 0],
		["A4f", 9, 0, SUCCESS, 10],
	]:
		var state := _rolled({"allies": row[1]}, "gather_allies", "", row[2], row[3])
		rows.append([row[0], _numbers(state, ["allies", "actions"]), [row[4], 2]])
		if row[0] == "A4f":
			rows.append(["A4f log", _due_and_amount(state), [2, 1]])
	return _compare(rows)


func test_a4e_aggressive() -> String:
	var preview: Dictionary = _entry(_state({"stance": "aggressive"}), "gather_allies")["preview"]
	return _compare([
		["dice", preview["base_dice"], 2],
		["chance", preview["options"][0]["chance"], 3.0 / 4],
	])


func test_a4g_allies_at_the_limit() -> String:
	return _refused(_state({"allies": 10}), "gather_allies", "", 0, "at_limit")


# --- A5 ---

func test_a5a_both_previews() -> String:
	var state := _state({"stance": "studious"})
	var rows := []
	for row: Array in [["charisma", 2, 1.0 / 4], ["foresight", 3, 1.0 / 2]]:
		var preview: Dictionary = _entry(state, "public_service", row[0])["preview"]
		rows.append([row[0], [preview["base_dice"], preview["difficulty"]], [row[1], 2]])
		rows.append([row[0] + " chance", preview["options"][0]["chance"], row[2]])
		rows.append([row[0] + " success", preview["on_success"], {"prestige": 1}])
	return _compare(rows)


func test_a5b_a_success_with_an_apprenti() -> String:
	var state := _rolled({}, "public_service", "foresight", 1, SUCCESS)
	return _compare([["numbers", _numbers(state, ["prestige", "apprenti", "busy"]), [3, 1, 1]]])


func test_a5c_a_failure() -> String:
	var state := _rolled({}, "public_service", "charisma", 0, FAILURE)
	return _compare([["numbers", _numbers(state, ["prestige", "actions"]), [2, 2]]])


func test_a5d_wary_does_not_help() -> String:
	var preview: Dictionary = _entry(_state({"stance": "wary"}), "public_service", "foresight")["preview"]
	return _compare([["dice", preview["base_dice"], 3]])


func test_a5e_prestige_at_the_limit() -> String:
	var state := _state({"prestige": 10})
	var rows := []
	for choice: String in ["charisma", "foresight"]:
		var entry := _entry(state, "public_service", choice)
		rows.append([choice, [entry["available"], entry["reason"]], [false, "at_limit"]])
	return _compare(rows)


func test_r7e_the_koinon() -> String:
	var rows := []
	for row: Array in [
		["led", 3, [{"source": "foresight", "amount": 3}, {"source": "arena:koinon", "amount": 1}],
				4, 11.0 / 16],
		["not led", 2, [{"source": "foresight", "amount": 3}], 3, 1.0 / 2],
	]:
		var state := Fixtures.state("G", {"koinon": [row[1], 0, 0, 0]})
		var preview: Dictionary = _entry(state, "public_service", "foresight")["preview"]
		rows.append([row[0] + " parts", preview["parts"], row[2]])
		rows.append([row[0] + " dice", preview["base_dice"], row[3]])
		rows.append([row[0] + " chance", preview["options"][0]["chance"], row[4]])
	return _compare(rows)


# --- A6 ---

func test_a6a_to_a6c_lie_low() -> String:
	var rows := []
	for row: Array in [["A6a", 6, 4], ["A6b", 2, 0], ["A6c", 1, 0]]:
		var state := _state({"scrutiny": row[1]})
		rows.append([row[0] + " answer", GeneralActions.act(state, "lie_low", "", 0), OK])
		rows.append([row[0], _numbers(state, ["scrutiny", "actions"]), [row[2], 2]])
		if row[0] == "A6c":
			rows.append(["A6c log", _due_and_amount(state), [-2, -1]])
	return _compare(rows)


func test_a6d_no_scrutiny() -> String:
	return _refused(_state({"scrutiny": 0}), "lie_low", "", 0, "no_scrutiny")


func test_v1e_the_warning_after_lying_low() -> String:
	var state := Fixtures.state("T", {"step": "actions", "scrutiny": 6})
	var before := state.scrutiny.warning(state)
	GeneralActions.act(state, "lie_low", "", 0)
	return _compare([
		["before", before, {"level": "due", "to_lose": 2}],
		["after", state.scrutiny.warning(state), {"level": "near", "to_lose": 0}],
	])


# --- T24 of wizard-and-origins.md ---

func test_t24_gathering_with_and_without_ars() -> String:
	var rows := []
	for row: Array in [
		["ars", "aether", 3, 6], ["ars", "aether", 9, 10], ["ars", "resources", 2, 4],
		["indago", "aether", 3, 5],
	]:
		var state := _state({"order": row[0], row[1]: row[2]})
		GeneralActions.act(state, "gather", row[1], 0)
		rows.append([str(row), state.value("player", row[1], ""), row[3]])
	return _compare(rows)


# --- L1 ---

func test_l1b_the_log_of_gathering() -> String:
	var state := _state({"aether": 9})
	GeneralActions.act(state, "gather", "aether", 0)
	var changes := state.game_log.public_entries().map(
			func(entry: Dictionary) -> Array: return [entry["amount"], entry["due"]])
	return _compare([
		["log", Fixtures.entries(state),
				["actions 3 to 2 action:gather", "aether 9 to 10 action:gather"]],
		["amount and due", changes, [[-1, -1], [1, 3]]],
	])


func test_l1c_the_log_of_a_roll() -> String:
	var state := _rolled({}, "gather_allies", "", 1, SUCCESS)
	return _compare([["log", Fixtures.entries(state), [
		"actions 3 to 2 action:gather_allies",
		"allies 1 to 0 boost:gather_allies",
		"roll action:gather_allies",
		"allies 0 to 2 action:gather_allies",
	]]])


## The command draws its dice and nothing else, and then does what apply() does.
func test_act_is_a_roll_and_apply() -> String:
	var rows := []
	for success: bool in [true, false]:
		var preview: Dictionary = _entry(_state(), "gather_allies")["preview"]
		var seed_value := FindSeed.find(preview, 1, {"success": success})
		var played := _state({"seed": seed_value})
		var by_hand := _state({"seed": seed_value})
		rows.append(["answer", GeneralActions.act(played, "gather_allies", "", 1), OK])
		GeneralActions.apply(by_hand, "gather_allies", "", Dice.roll(preview, 1, by_hand.rng))
		rows.append(["success %s" % success, played.snapshot(), by_hand.snapshot()])
		rows.append(["allies", played.wizard.allies, 2 if success else 0])
	var plain := _state()
	var generator := plain.rng.state
	GeneralActions.act(plain, "gather", "aether", 0)
	GeneralActions.act(plain, "lie_low", "", 0)
	rows.append(["generator without a roll", plain.rng.state, generator])
	return _compare(rows)


# --- Helpers, also for the other actions ---

## Changes to a fixture: none, every number at its highest, the same with every Apprenti
## free so that they can boost, and every number at its lowest.
static func levels() -> Array[Dictionary]:
	var highest := {"scrutiny": Balance.SCRUTINY_MAX, "regard": [3, 3, 3], "evidence": [9, 9, 9],
			"busy": Balance.BACKGROUND_MAX, "influence": 9}
	var lowest := {"scrutiny": Balance.SCRUTINY_MIN, "regard": [-3, -3, -3], "busy": 0, "influence": 0}
	for id in Wizard.TRAITS:
		highest[id] = Balance.TRAIT_MAX
		lowest[id] = Balance.TRAIT_MIN
	for id in Wizard.BACKGROUNDS:
		highest[id] = Balance.BACKGROUND_MAX
		lowest[id] = Balance.BACKGROUND_MIN
	for arena in Balance.ARENAS:
		highest[arena] = [10, 10, 10, 10]
		lowest[arena] = [0, 0, 0, 0]
	return [{}, highest, highest.merged({"busy": 0}, true), lowest]


## "" if each item of `outcomes` is what is logged when the action is carried out, with a
## success and with a failure. `fresh` makes the state, and `apply` takes it and the
## result. There is no Backlash, and the completion of the Agenda is left out.
static func shown_is_done(outcomes: Array, preview: Dictionary, fresh: Callable,
		apply: Callable) -> String:
	if outcomes.size() != preview.get("boosts_available", 0) + 1:
		return "%d outcomes" % outcomes.size()
	for boosts in outcomes.size():
		for outcome: String in outcomes[boosts]:
			var state: GameState = fresh.call()
			var success := outcome == "success"
			var result := {}
			if not preview.is_empty():
				result = Fixtures.all_of(preview, boosts, SUCCESS if success else FAILURE)
				# A few dice cannot succeed, whatever they show. What follows is asked here.
				result["success"] = success
			apply.call(state, result)
			var shown: Array = outcomes[boosts][outcome].filter(
					func(change: Dictionary) -> bool: return change["what"] != "agenda_completed")
			var done := changes_logged(state)
			if shown != done:
				return "%d boosts, %s: shown %s, done %s" % [boosts, outcome, shown, done]
	return ""


## The changes of an action after its price, its boosts and its roll or vote.
static func changes_logged(state: GameState) -> Array:
	var changes := []
	for entry: Dictionary in state.game_log.public_entries():
		if entry["kind"] in ["roll", "vote"] or entry.get("what", "") == "actions":
			changes.clear()
		elif entry["kind"] == "change":
			var change := {}
			for field in CHANGE:
				change[field] = entry[field]
			changes.append(change)
	return changes


# --- Helpers ---

func _state(changes: Dictionary = {}) -> GameState:
	return Fixtures.state("F", {"step": "actions"}.merged(changes, true))


func _entry(state: GameState, id: String, choice: String = "") -> Dictionary:
	for entry in GeneralActions.entries(state):
		if entry["id"] == id and entry["choice"] == choice:
			return entry
	return {}


## F with the changes, after an action whose dice all show one face.
func _rolled(changes: Dictionary, id: String, choice: String, boosts: int, face: int) -> GameState:
	var state := _state(changes)
	var preview: Dictionary = _entry(state, id, choice)["preview"]
	GeneralActions.apply(state, id, choice, Fixtures.all_of(preview, boosts, face))
	return state


## "" if the command is refused with that reason, its entry says the same unless the
## boosts are at fault, and nothing has changed: the snapshot holds the generator's
## state and both logs.
func _refused(state: GameState, id: String, choice: String, boosts: int, reason: String) -> String:
	var before := state.snapshot()
	var over := state.step_over
	var entry := _entry(state, id, choice)
	var shown := "" if reason == "bad_boosts" else reason
	if not entry.is_empty() and (entry["reason"] != shown or entry["available"] != (shown == "")):
		return "the entry for %s: %s, expected '%s'" % [id, entry, shown]
	return _compare([
		["%s %s" % [id, choice], GeneralActions.act(state, id, choice, boosts),
				{"ok": false, "reason": reason}],
		["state after " + reason, state.snapshot(), before],
		["over after " + reason, state.step_over, over],
	])


func _numbers(state: GameState, ids: Array) -> Array:
	return ids.map(func(id: String) -> int: return state.value("player", id, ""))


## What the last entry says was due, and what was changed.
func _due_and_amount(state: GameState) -> Array:
	var last: Dictionary = state.game_log.public_entries().back()
	return [last["due"], last["amount"]]


func _chances(preview: Dictionary) -> Array:
	return preview["options"].map(func(option: Dictionary) -> float: return option["chance"])


## Each row is what it is about, what was found and what was expected.
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: %s, expected %s" % row
	return ""

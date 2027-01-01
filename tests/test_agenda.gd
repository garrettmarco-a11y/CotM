extends RefCounted
## The player's Agenda: G1a to G1e, G2a, G2b, G3a to G3l, G4a to G4c, G5a to G5p, G6a to
## G6f, G7a to G7i, G8a to G8h, G9a to G9i, G10a to G10e and G10g of hub/specs/agendas.md;
## B3g and B3h of scrutiny-and-tribunals.md. `outcomes` has the form of H10 of
## challenges.md.
##
## G2c, G7j, G7k, G8i to G8k and G10f need the rules around this one.

const FindSeed := preload("res://tests/find_seed.gd")
const General := preload("res://tests/test_general_actions.gd")
const OK := {"ok": true, "reason": ""}
const ACTION := "further_agenda"
const SCHOLARLY: Array[String] = ["canto_magica", "forbidden_arts"]
const ACTUATIVE: Array[String] = ["imperium", "grand_councilor"]
const AGENDAS: Array[String] = ["canto_magica", "forbidden_arts", "imperium", "grand_councilor"]
const RIVALS: Array[String] = ["verum", "vendex", "rutilis"]
const ORDERS: Array[String] = ["indago", "verum", "ars", "vendex", "aedilis", "rutilis"]
const LAST_SEED := 200

## What G5b and G6b call "Order indago with 2 there, and 2 in verum and in ars".
const INDAGO_STUDIOUS := {
	"order": "indago", "indago": [2, 0, 0, 0], "verum": [2, 2, 0, 0], "ars": [2, 0, 0, 0],
	"stance": "studious",
}

## The worked votes of G7: Influence in indago and aedilis, Regard, who is finished, the
## sides and votes in the order of ORDERS, votes for and against, and whether it passes.
const VOTES := {
	"G7a": [2, 2, [2, -1, 2], [], "F1 F1 F1 A1 F1 F1", 5, 1, true],
	"G7b": [2, 0, [2, 0, 0], [], "F1 F1 F1 -1 -1 -1", 3, 0, false],
	"G7c": [2, 2, [2, -1, 0], ["verum"], "F1 F2 F1 A1 F1 -1", 5, 1, true],
	"G7d": [2, 2, [2, -1, -2], ["vendex", "rutilis"], "F1 F1 F1 A2 F1 A2", 4, 4, false],
	"G7e": [2, 2, [2, -1, 2], [], "F1 F1 F1 A1 -1 F1", 4, 1, false],
	"G7f": [2, 0, [2, 3, 2], [], "F1 F1 F1 F1 -1 F1", 5, 0, true],
	"G7g": [2, 2, [1, 0, 1], ["verum"], "F1 -2 F1 -1 F1 -1", 3, 0, false],
}


# --- G1 ---

func test_g1a_one_of_each_kind() -> String:
	var pairs := {}
	for seed_value in range(1, LAST_SEED + 1):
		var offered := _offered(seed_value).agenda.offered
		if offered.size() != 2 or offered[0] not in SCHOLARLY or offered[1] not in ACTUATIVE:
			return "seed %d: %s" % [seed_value, offered]
		pairs[offered] = true
	return _compare([["pairs", pairs.size(), 4]])


func test_g1b_the_draws() -> String:
	var state := _offered(1)
	var second := _generator(1)
	var expected := [SCHOLARLY[second.randi_range(0, 1)], ACTUATIVE[second.randi_range(0, 1)]]
	return _compare([
		["offered", state.agenda.offered, expected],
		["generator", state.rng.state, second.state],
		["nothing chosen", [state.agenda.id, state.step, state.step_over], ["", "setup", false]],
		["log", state.game_log.public_entries().back(), {
			"kind": "agenda_offered", "season": 0, "step": "setup", "who": "player",
			"why": "agenda:offer", "offered": expected,
		}],
	])


func test_g1c_the_wizard_makes_no_difference() -> String:
	for seed_value in range(1, 21):
		var first := _offered(seed_value, "ars", "charisma")
		var second := _offered(seed_value, "aedilis", "potence")
		if first.agenda.offered != second.agenda.offered or first.rng.state != second.rng.state:
			return "seed %d" % seed_value
	return ""


func test_g1d_only_one_of_the_two() -> String:
	var state := _offered(_seed_offering("canto_magica", "imperium"))
	return _first([
		_choice_refused(state, "grand_councilor", "unknown"),
		_choice_refused(state, "dance", "unknown"),
		_choice_refused(state, "", "unknown"),
		_compare([["still open", Agenda.choose(state, "imperium"), OK]]),
	])


func test_g1e_no_offer_is_open() -> String:
	var season_one := _offered(1)
	season_one.enter(1, "income")
	var no_order := GameState.make(Fixtures.data(), _generator(1))
	var chosen := _offered(1)
	var other := chosen.agenda.offered[1]
	Agenda.choose(chosen, chosen.agenda.offered[0])
	var over := _offered(1)
	over.finish("expelled")
	# As if the step had been left open, so that only the choice itself is in the way.
	var reopened := _offered(1)
	Agenda.choose(reopened, reopened.agenda.offered[0])
	reopened.step_over = false
	return _first([
		_choice_refused(season_one, season_one.agenda.offered[0], "wrong_step"),
		_choice_refused(no_order, "imperium", "wrong_step"),
		_choice_refused(no_order, "dance", "wrong_step"),
		_choice_refused(chosen, other, "wrong_step"),
		_choice_refused(reopened, other, "wrong_step"),
		_choice_refused(over, "dance", "game_over"),
	])


# --- G2 ---

func test_g2a_all_four_are_in_play() -> String:
	var held := {}
	for seed_value in range(1, LAST_SEED + 1):
		var state := _offered(seed_value)
		Agenda.choose(state, state.agenda.offered[0])
		var all := [state.agenda.id] + _dealt(state)
		var sorted := all.duplicate()
		sorted.sort()
		if sorted != ["canto_magica", "forbidden_arts", "grand_councilor", "imperium"]:
			return "seed %d: %s" % [seed_value, all]
		if state.agenda.id == "canto_magica":
			for i in RIVALS.size():
				held[[RIVALS[i], all[i + 1]]] = true
	return _compare([["each rival has held each", held.size(), 9]])


func test_g2b_the_deal() -> String:
	var state := _offered(1)
	var second := _generator(1)
	second.randi_range(0, 1)
	second.randi_range(0, 1)
	var chosen := state.agenda.offered[0]
	var public_before := state.game_log.public_count()
	var left := AGENDAS.duplicate()
	left.erase(chosen)
	var expected := []
	for size: int in [3, 2, 1]:
		expected.append(left.pop_at(second.randi_range(0, size - 1)))
	var answer := Agenda.choose(state, chosen)
	var secret := []
	for i in RIVALS.size():
		secret.append({
			"kind": "agenda_dealt", "season": 0, "step": "setup", "who": RIVALS[i],
			"why": "agenda:offer", "agenda": expected[i],
		})
	return _compare([
		["answer", answer, OK],
		["own", state.agenda.id, chosen],
		["deal", _dealt(state), expected],
		["generator", state.rng.state, second.state],
		["the step is over", [state.step, state.season, state.step_over], ["setup", 0, true]],
		["public log", state.game_log.public_entries().slice(public_before), [{
			"kind": "agenda_chosen", "season": 0, "step": "setup", "who": "player",
			"why": "agenda:offer", "agenda": chosen,
		}]],
		["secret log", state.game_log.secret_entries(), secret],
	])


# --- G3 ---

func test_g3a_to_g3j_foundations() -> String:
	var rows := []
	for row: Array in [
		["G3a", "canto_magica", {"indago": [2, 0, 0, 0], "verum": [2, 2, 0, 0]},
				true, 2, 2, ["indago", "verum"]],
		["G3b", "canto_magica", {"indago": [2, 0, 0, 0], "verum": [1, 2, 0, 0]},
				false, 1, 2, ["indago"]],
		["G3c", "canto_magica", {"indago": [10, 0, 0, 0], "ars": [5, 0, 0, 0]},
				false, 1, 2, ["indago"]],
		["G3d", "canto_magica", {"rutilis": [2, 0, 0, 9], "vendex": [3, 0, 2, 0]},
				true, 2, 2, ["vendex", "rutilis"]],
		["G3e", "forbidden_arts", {"vendex": [3, 0, 6, 0]}, true, 3, 3, ["vendex"]],
		["G3f", "forbidden_arts", {"vendex": [2, 0, 2, 0]}, false, 2, 3, ["vendex"]],
		["G3g", "imperium", {"roth": [4, 0, 0, 7]}, true, 4, 4, ["roth"]],
		["G3h", "imperium", {"kem": [3, 0, 0, 0], "roth": [3, 0, 0, 0], "ithgar": [3, 0, 0, 0]},
				false, 3, 4, []],
		["G3i", "imperium", {"koinon": [6, 0, 0, 0]}, false, 0, 4, []],
		["G3j, 4", "grand_councilor", {"prestige": 4}, true, 4, 4, []],
		["G3j, 3", "grand_councilor", {"prestige": 3}, false, 3, 4, []],
	]:
		var state := _without(row[1], row[2])
		rows.append([row[0], Agenda.foundation(state),
				{"met": row[3], "have": row[4], "need": row[5], "where": row[6]}])
		for entry in Agenda.entries(state):
			rows.append([row[0] + " entry", [entry["reason"], entry["foundation"]],
					["" if row[3] else "no_foundation", Agenda.foundation(state)]])
	return _compare(rows)


func test_g3k_a_lost_foundation_keeps_the_steps() -> String:
	var state := _ready("forbidden_arts", {"steps": 2})
	state.change_arena("player", "vendex", -1, "scheme:vendex")
	var lost := _entry(state)
	var refused := _refused(state, "", 0, "no_foundation")
	var steps := state.agenda.steps
	state.change_arena("player", "vendex", 1, "test")
	return _first([refused, _compare([
		["lost", [lost["available"], lost["reason"], steps], [false, "no_foundation", 2]],
		["laid again", [_entry(state)["available"], state.agenda.steps], [true, 2]],
	])])


func test_g3l_another_region() -> String:
	var state := _ready("imperium")
	_advance(state, "charisma", 0, [4, 5, 1])
	_next_season(state)
	_set_own(state, {"kem": 3, "roth": 4})
	var available: bool = _entry(state, "charisma")["available"]
	_advance(state, "charisma", 0, [4, 5, 1])
	return _compare([["available", available, true], ["steps", state.agenda.steps, 2]])


# --- G4 ---

func test_g4a_and_g4b_once_a_season() -> String:
	var problems := []
	for row: Array in [["G4a", [4, 5, 1], 4], ["G4b", [1, 2, 3], 3]]:
		var state := _ready("canto_magica", {"steps": 3})
		_advance(state, "", 0, row[1])
		problems.append(_compare([
			[row[0], [state.agenda.steps, state.actions_left], [row[2], 2]],
			[row[0] + " done", state.done_this_season, [ACTION]],
		]))
		problems.append(_refused(state, "", 0, "already_done"))
	return _first(problems)


func test_g4c_the_choices() -> String:
	var rows := []
	for agenda in AGENDAS:
		var found := Agenda.entries(_without(agenda)).map(
				func(entry: Dictionary) -> Array: return [entry["id"], entry["choice"]])
		rows.append([agenda, found, [[ACTION, "charisma"], [ACTION, "potence"]]
				if agenda == "imperium" else [[ACTION, ""]]])
	return _compare(rows)


# --- G5, previews ---

func test_g5a_and_g5d_a_step_of_magic() -> String:
	var rows := []
	for row: Array in [
		["canto_magica", {"aether": 1}], ["forbidden_arts", {"aether": 1, "scrutiny": 2}],
	]:
		var entry := _entry(_ready(row[0]))
		var preview: Dictionary = entry["preview"]
		rows.append([row[0] + " fields", entry.keys(),
				["id", "choice", "available", "reason", "foundation", "preview", "outcomes"]])
		rows.append([row[0] + " price", preview["price"], row[1]])
		rows.append([row[0] + " dice", [preview["difficulty"], preview["boosts_available"]], [2, 2]])
		rows.append([row[0] + " parts", preview["parts"], [{"source": "magery", "amount": 3}]])
		rows.append([row[0] + " chances", _chances(preview), [4.0 / 8, 11.0 / 16, 26.0 / 32]])
		rows.append([row[0] + " effects", [preview["on_success"], preview["on_failure"]],
				[{"agenda_steps": 1}, {}]])
		for i in 3:
			rows.append(["%s Backlash %d" % [row[0], i], is_equal_approx(
					preview["options"][i]["backlash_chance"],
					[2.0 / 27, 19.0 / 144, 763.0 / 3888][i]), true])
	return _compare(rows)


func test_g5b_order_and_stance() -> String:
	var preview: Dictionary = _entry(_ready("canto_magica", INDAGO_STUDIOUS))["preview"]
	return _compare([
		["parts", preview["parts"], [
			{"source": "magery", "amount": 3},
			{"source": "order:indago", "amount": 1},
			{"source": "stance:studious", "amount": 1},
		]],
		["dice", preview["base_dice"], 5],
		["chance", _chances(preview)[0], 26.0 / 32],
	])


func test_g5c_and_g5g_the_price_comes_before_boosts() -> String:
	var poor := _entry(_ready("canto_magica", {"aether": 1}))
	var councilor := _entry(_ready("grand_councilor", {"allies": 2}))
	return _compare([
		["G5c", [poor["available"], poor["preview"]["boosts_available"],
				poor["preview"]["boost_blocked"]], [true, 0, "needed_for_price"]],
		["G5g", [councilor["preview"]["price"], councilor["preview"]["boosts_available"]],
				[{"allies": 1}, 1]],
	])


func test_g5e_and_g5f_both_traits() -> String:
	var bold := _ready("imperium", {"stance": "aggressive", "ocelots": [3, 0, 0, 0]})
	var poor := _ready("imperium", {"resources": 1})
	var rows := []
	for row: Array in [
		["charisma", 2, 1.0 / 4, "allies", 2, ""],
		["potence", 5, 26.0 / 32, "resources", 0, "needed_for_price"],
	]:
		var preview: Dictionary = _entry(bold, row[0])["preview"]
		rows.append(["G5e " + row[0], [preview["base_dice"], _chances(preview)[0],
				preview["boost_background"], preview["price"]],
				[row[1], row[2], row[3], {"resources": 1}]])
		var entry := _entry(poor, row[0])
		rows.append(["G5f " + row[0], [entry["available"], entry["preview"]["boosts_available"],
				entry["preview"]["boost_blocked"]], [true, row[4], row[5]]])
	return _compare(rows)


# --- G5, steps ---

func test_g5h_to_g5p_a_step() -> String:
	var rows := []
	for row: Array in [
		["G5h", "canto_magica", {}, "", 0, [4, 5, 1], {"agenda_steps": 1, "aether": 4, "scrutiny": 1}],
		["G5i", "canto_magica", {}, "", 1, [6, 2, 1, 3],
				{"agenda_steps": 0, "aether": 3, "scrutiny": 1}],
		["G5j", "canto_magica", {}, "", 1, [1, 1, 5, 6],
				{"agenda_steps": 1, "aether": 3, "scrutiny": 2}],
		["G5k", "forbidden_arts", {}, "", 0, [4, 5, 6],
				{"agenda_steps": 1, "aether": 4, "scrutiny": 3}],
		["G5l", "forbidden_arts", {}, "", 0, [1, 1, 4],
				{"agenda_steps": 0, "aether": 4, "scrutiny": 4}],
		["G5m", "forbidden_arts", {"scrutiny": 5}, "", 0, [4, 5, 2],
				{"agenda_steps": 1, "scrutiny": 6}],
		["G5n", "imperium", {}, "potence", 1, [4, 2, 3, 6],
				{"agenda_steps": 1, "resources": 3, "allies": 5}],
		["G5o", "imperium", {}, "charisma", 1, [1, 1, 3, 6],
				{"agenda_steps": 0, "resources": 4, "allies": 4, "scrutiny": 1}],
		["G5p", "grand_councilor", {}, "", 0, [6, 6, 6],
				{"agenda_steps": 1, "allies": 4, "prestige": 4}],
	]:
		var state := _ready(row[1], row[2])
		_advance(state, row[3], row[4], row[5])
		rows.append([row[0], _numbers(state, row[6].keys()), row[6]])
		rows.append([row[0] + " waits", [Fixtures.at(state, "actions"), state.actions_left], [true, 2]])
		if row[0] == "G5m":
			var gained: Dictionary = state.game_log.public_entries()[2]
			rows.append(["G5m entry", [gained["what"], gained["due"], gained["amount"]],
					["scrutiny", 2, 1]])
	return _compare(rows)


# --- G6 ---

func test_g6a_and_g6c_a_culmination_of_magic() -> String:
	var rows := []
	for agenda in SCHOLARLY:
		var preview: Dictionary = _entry(_ready(agenda, {"steps": 4}))["preview"]
		rows.append([agenda, [preview["difficulty"], preview["price"], preview["boosts_available"]],
				[4, {}, 3]])
		rows.append([agenda + " chances", _chances(preview), [0.0, 1.0 / 16, 6.0 / 32, 22.0 / 64]])
		rows.append([agenda + " effects", [preview["on_success"], preview["on_failure"]],
				[{"agenda_completed": 1}, {"scrutiny": 1}]])
	return _compare(rows)


func test_g6b_eight_dice() -> String:
	var state := _ready("canto_magica", INDAGO_STUDIOUS.merged({"steps": 4}))
	var option: Dictionary = _entry(state)["preview"]["options"][3]
	return _compare([
		["dice", option["dice"], 8],
		["chance", option["chance"], 163.0 / 256],
		["text", Dice.percent_text(option["chance"]), "64%"],
	])


func test_g6d_both_traits() -> String:
	var state := _ready("imperium", {"steps": 4, "allies": 0})
	var charisma: Dictionary = _entry(state, "charisma")["preview"]
	var potence: Dictionary = _entry(state, "potence")["preview"]
	return _compare([
		["charisma", [charisma["boosts_available"], _chances(charisma)], [0, [0.0]]],
		["potence", [potence["boosts_available"], _chances(potence)[3]], [3, 22.0 / 64]],
	])


func test_g6e_and_g6f_boosts() -> String:
	var poor := _entry(_ready("canto_magica", {"steps": 4, "aether": 0}))
	return _first([
		_compare([["G6e", [poor["available"], _chances(poor["preview"]),
				poor["preview"]["boost_blocked"]], [true, [0.0], "none_held"]]]),
		_refused(_ready("canto_magica", {"steps": 4}), "", 4, "bad_boosts"),
	])


# --- G7 ---

func test_g7a_to_g7g_the_vote() -> String:
	var rows := []
	for id: String in VOTES:
		var row: Array = VOTES[id]
		var state := _voting(id)
		var generator := state.rng.state
		var entry := _entry(state)
		var shown: Dictionary = entry["vote"]
		var answer := Agenda.act(state, ACTION, "", 0)
		var held := _last_of_kind(state, "vote")
		rows.append_array([
			[id + " fields", entry.keys(), ["id", "choice", "available", "reason", "foundation",
					"vote", "on_success", "on_failure", "outcomes"]],
			[id + " available", entry["available"], true],
			[id + " effects", [entry["on_success"], entry["on_failure"]],
					[{"agenda_completed": 1}, {"prestige": -1}]],
			[id + " orders", shown["ballots"].map(
					func(ballot: Dictionary) -> String: return ballot["who"]), ORDERS],
			[id + " sides", _sides(shown["ballots"]), row[4]],
			[id + " count", [shown["votes_for"], shown["votes_against"], shown["needed_for"],
					shown["passes"]], [row[5], row[6], 5, row[7]]],
			[id + " answer", answer, OK],
			[id + " held", held, {
				"kind": "vote", "season": 4, "step": "actions", "who": "",
				"why": "action:further_agenda", "motion": "grand_councilor", "target": "",
				"ballots": shown["ballots"], "votes_for": row[5], "votes_against": row[6],
				"passes": row[7],
			}],
			[id + " ending", [state.ending, state.agenda.completed],
					["agenda_completed", true] if row[7] else ["", false]],
			[id + " Prestige", state.wizard.prestige, 4 if row[7] else 3],
			[id + " the rest", [state.influence, state.rng.state, state.agenda.steps,
					state.actions_left, state.scrutiny.value], [3, generator, 4, 2, 1]],
			[id + " the Council forgets", state.council.snapshot(), _voting(id).council.snapshot()],
		])
	return _compare(rows)


func test_g7h_the_foundation_is_lost_by_failing() -> String:
	var state := _voting("G7b")
	Agenda.act(state, ACTION, "", 0)
	_next_season(state)
	var lost := _entry(state)
	var steps := state.agenda.steps
	state.change_background("prestige", 1, "test")
	return _compare([
		["at 3", [lost["reason"], steps], ["no_foundation", 4]],
		["at 4", [_entry(state)["available"], state.agenda.steps], [true, 4]],
	])


func test_g7i_a_second_vote() -> String:
	var state := _voting("G7b", {"prestige": 6})
	Agenda.act(state, ACTION, "", 0)
	var after_first := state.wizard.prestige
	_next_season(state)
	for i in RIVALS.size():
		state.rivals.of(RIVALS[i])["regard"] = [2, 2, 2][i]
	Agenda.act(state, ACTION, "", 0)
	var held := _last_of_kind(state, "vote")
	return _compare([
		["the first", after_first, 5],
		["the second", [held["votes_for"], held["votes_against"], held["passes"]], [5, 0, true]],
		["ending", state.ending, "agenda_completed"],
	])


# --- outcomes ---

## Each Agenda at a first step, at a last one and at its culmination. The vote is held once
## where it passes and once where it fails.
func test_outcomes_are_what_then_happens() -> String:
	var most_boosts := {}
	for level: Dictionary in General.levels():
		for agenda in AGENDAS:
			var needed: int = Balance.AGENDAS[agenda]["steps"]
			for steps: int in [0, needed - 1, needed]:
				if agenda == "grand_councilor" and steps == needed:
					continue
				var changes := level.merged({"steps": steps})
				for entry in Agenda.entries(_ready(agenda, changes)):
					var problem := General.shown_is_done(entry["outcomes"], entry["preview"],
							_ready.bind(agenda, changes),
							func(state: GameState, result: Dictionary) -> void:
								Agenda.apply(state, ACTION, entry["choice"], result))
					if problem != "":
						return "%s, %d steps, with %s: %s" % [agenda, steps, level, problem]
					var key := "roll" if steps == needed else "step"
					most_boosts[key] = maxi(entry["outcomes"].size() - 1, most_boosts.get(key, 0))
		# What the vote depends on is that of VOTES.
		var others := level.duplicate()
		for decides: String in ["regard", "indago", "aedilis"]:
			others.erase(decides)
		for row: Array in [["G7a", "success"], ["G7b", "failure"]]:
			var state := _voting(row[0], others)
			var outcomes: Array = _entry(state)["outcomes"]
			Agenda.apply(state, ACTION, "", {})
			var shown: Array = [] if row[1] == "success" else outcomes[0]["failure"]
			var problem := _compare([
				["items", outcomes.size(), 1],
				["passed", state.agenda.completed, row[1] == "success"],
				["changes", shown, General.changes_logged(state)],
			])
			if problem != "":
				return "the vote of %s with %s: %s" % [row[0], others, problem]
	return _compare([["most boosts", most_boosts, {"step": 2, "roll": 3}]])


func test_outcomes_of_each_advance() -> String:
	var step := [_change("agenda_steps", 0, 1, 1)]
	var done := [_change("agenda_completed", 0, 1, 1)]
	var rows := []
	for row: Array in [
		["canto_magica", {}, 3, step, []],
		# The Scrutiny of the price is no outcome. It is 6 by then, and is not in either.
		["forbidden_arts", {"scrutiny": 5}, 3, step, []],
		["canto_magica", {"steps": 4}, 4, done, [_change("scrutiny", 1, 2, 1)]],
		["forbidden_arts", {"steps": 4, "scrutiny": 5}, 4, done, [_change("scrutiny", 5, 6, 1)]],
		["forbidden_arts", {"steps": 4, "scrutiny": 6}, 4, done, [_change("scrutiny", 6, 6, 1)]],
		["grand_councilor", {"steps": 4}, 1, done, [_change("prestige", 4, 3, -1)]],
		# Without its foundation the vote cannot be held, but it can be read.
		["grand_councilor", {"steps": 4, "prestige": 0}, 1, done, [_change("prestige", 0, 0, -1)]],
	]:
		var outcomes: Array = _entry(_ready(row[0], row[1]))["outcomes"]
		rows.append([str(row) + " items", outcomes.size(), row[2]])
		for outcome: Dictionary in outcomes:
			rows.append([str(row), outcome, {"success": row[3], "failure": row[4]}])
	rows.append(["the vote with 0 Prestige",
			_entry(_ready("grand_councilor", {"steps": 4, "prestige": 0}))["reason"], "no_foundation"])
	return _compare(rows)


## The log of a step at Scrutiny 5: only 1 of the 2 in its price fits.
func test_a_step_of_forbidden_arts_at_scrutiny_5() -> String:
	var state := _ready("forbidden_arts", {"scrutiny": 5})
	var entry := _entry(state)
	_advance(state, "", 0, [4, 5, 2])
	return _compare([
		["price", entry["preview"]["price"], {"aether": 1, "scrutiny": 2}],
		["Backlash", entry["preview"]["backlash_scrutiny"], {"before": 6, "after": 6}],
		["log", Fixtures.entries(state), [
			"actions 3 to 2 action:further_agenda",
			"aether 5 to 4 action:further_agenda",
			"scrutiny 5 to 6 action:further_agenda",
			"roll action:further_agenda",
			"agenda_steps 0 to 1 action:further_agenda",
		]],
		["after the roll", General.changes_logged(state), entry["outcomes"][0]["success"]],
	])


# --- G8 ---

func test_g8a_canto_magica_to_the_end() -> String:
	var state := _ready("canto_magica", {"aether": 10})
	return _first([
		_played(state, [
			["", 0, [4, 5, 1], {"agenda_steps": 1, "aether": 9}],
			["", 0, [6, 2, 1], {"agenda_steps": 1, "aether": 8}],
			["", 0, [4, 4, 4], {"agenda_steps": 2, "aether": 7}],
			["", 0, [5, 6, 2], {"agenda_steps": 3, "aether": 6}],
			["", 0, [3, 4, 5], {"agenda_steps": 4, "aether": 5}],
			["", 3, [4, 5, 6, 4, 1, 2], {"agenda_steps": 4, "aether": 2, "scrutiny": 1}],
		]),
		_completed(state, "canto_magica", ""),
	])


func test_g8b_forbidden_arts_to_the_end() -> String:
	var state := _ready("forbidden_arts", {"aether": 8, "scrutiny": 0})
	return _first([
		_played(state, [
			["", 0, [4, 5, 2], {"agenda_steps": 1, "scrutiny": 2, "aether": 7}],
			["", 0, [4, 5, 2], {"agenda_steps": 2, "scrutiny": 4, "aether": 6}],
			["", 0, [4, 5, 2], {"agenda_steps": 3, "scrutiny": 6, "aether": 5}],
			["", 0, [4, 5, 2], {"agenda_steps": 4, "scrutiny": 6, "aether": 4}],
			["", 3, [4, 4, 5, 6, 2, 3], {"agenda_steps": 4, "scrutiny": 6, "aether": 1}],
		]),
		_completed(state, "forbidden_arts", ""),
	])


func test_g8c_imperium_to_the_end() -> String:
	var state := _ready("imperium")
	var first := _played(state, [
		["charisma", 0, [4, 5, 1], {"agenda_steps": 1, "resources": 4, "allies": 5}],
		["potence", 1, [4, 2, 3, 6], {"agenda_steps": 2, "resources": 2, "allies": 5}],
	])
	_set_own(state, {"kem": 3, "roth": 4})
	return _first([
		first,
		_played(state, [
			["charisma", 0, [5, 5, 5], {"agenda_steps": 3, "resources": 1, "allies": 5}],
			["potence", 0, [6, 4, 1], {"agenda_steps": 4, "resources": 0, "allies": 5}],
			["charisma", 3, [4, 5, 6, 4, 1, 1],
					{"agenda_steps": 4, "resources": 0, "allies": 2, "scrutiny": 1}],
		]),
		_completed(state, "imperium", "roth"),
	])


func test_g8d_grand_councilor_to_the_end() -> String:
	var state := _voting("G7a", {"steps": 0})
	var problem := _played(state, [
		["", 0, [4, 5, 1], {"agenda_steps": 1, "allies": 4}],
		["", 0, [6, 6, 2], {"agenda_steps": 2, "allies": 3}],
		["", 0, [1, 4, 4], {"agenda_steps": 3, "allies": 2}],
		["", 0, [5, 3, 6], {"agenda_steps": 4, "allies": 1}],
	])
	var answer := Agenda.act(state, ACTION, "", 0)
	var held := _last_of_kind(state, "vote")
	return _first([
		problem,
		_compare([
			["answer", answer, OK],
			["vote", [held["votes_for"], held["votes_against"]], [5, 1]],
			["Prestige", state.wizard.prestige, 4],
		]),
		_completed(state, "grand_councilor", ""),
	])


## The first of kem, roth and ithgar on a tie, and the most wherever it is.
func test_g8_the_region_gained() -> String:
	var problems := []
	for row: Array in [[4, 4, 4, "kem"], [0, 5, 5, "roth"], [4, 5, 6, "ithgar"]]:
		var state := _ready("imperium", {"steps": 4})
		_set_own(state, {"kem": row[0], "roth": row[1], "ithgar": row[2]})
		_advance(state, "potence", 3, [4, 4, 4, 4, 1, 2])
		problems.append(_completed(state, "imperium", row[3]))
	return _first(problems)


func test_g8e_to_g8g_a_culmination_fails() -> String:
	var problems := []
	for row: Array in [
		["G8e", "canto_magica", "", "", [4, 5, 6, 2, 3, 1], {"aether": 2, "scrutiny": 2}],
		["G8f", "forbidden_arts", "", "", [4, 5, 6, 1, 1, 2], {"aether": 2, "scrutiny": 3}],
		["G8g", "imperium", "potence", "charisma", [4, 4, 4, 1, 1, 2],
				{"resources": 2, "scrutiny": 2}],
	]:
		var state := _ready(row[1], {"steps": 4})
		_advance(state, row[2], 3, row[4])
		problems.append(_compare([
			[row[0], _numbers(state, row[5].keys()), row[5]],
			[row[0] + " steps and actions", [state.agenda.steps, state.actions_left], [4, 2]],
			[row[0] + " goes on", [state.ending, state.agenda.completed], ["", false]],
		]))
		problems.append(_refused(state, row[3], 0, "already_done"))
		_next_season(state)
		problems.append(_compare([
			[row[0] + " next season", _entry(state, row[3])["available"], true],
		]))
	return _first(problems)


func test_g8h_the_vote_fails() -> String:
	var state := _voting("G7b")
	Agenda.act(state, ACTION, "", 0)
	return _compare([
		["numbers", _numbers(state, ["prestige", "scrutiny", "agenda_steps", "actions"]),
				{"prestige": 3, "scrutiny": 1, "agenda_steps": 4, "actions": 2}],
		["ending", state.ending, ""],
	])


# --- B3 of scrutiny-and-tribunals.md ---

func test_b3g_backlash_comes_before_the_ending() -> String:
	var state := _ready("canto_magica", {"steps": 4, "scrutiny": 4})
	_advance(state, "", 3, [1, 1, 4, 4, 5, 6])
	return _first([
		_compare([["log", Fixtures.entries(state), [
			"actions 3 to 2 action:further_agenda",
			"aether 5 to 2 boost:further_agenda",
			"roll action:further_agenda",
			"scrutiny 4 to 5 backlash",
			"agenda_completed action:further_agenda",
			"ending ending:agenda_completed",
		]]]),
		_completed(state, "canto_magica", ""),
	])


func test_b3h_backlash_and_failure() -> String:
	var state := _ready("canto_magica", {"steps": 4, "scrutiny": 2})
	_advance(state, "", 0, [1, 1, 4])
	return _compare([["log", Fixtures.entries(state), [
		"actions 3 to 2 action:further_agenda",
		"roll action:further_agenda",
		"scrutiny 2 to 3 backlash",
		"scrutiny 3 to 4 action:further_agenda",
	]]])


# --- G9 ---

## Each also sends the command, which is G9i.
func test_g9a_to_g9i_unavailable() -> String:
	var problems := []
	for row: Array in [
		["canto_magica", {"verum": [1, 2, 0, 0], "aether": 0}, "", "no_foundation"],
		["canto_magica", {"aether": 0}, "", "no_aether"],
		["forbidden_arts", {"aether": 0}, "", "no_aether"],
		["imperium", {"resources": 0}, "charisma", "no_resources"],
		["imperium", {"resources": 0}, "potence", "no_resources"],
		["grand_councilor", {"allies": 0}, "", "no_allies"],
		["canto_magica", {"aether": 0, "actions": 0}, "", "no_actions"],
		["canto_magica", {"done": [ACTION], "verum": [1, 2, 0, 0]}, "", "already_done"],
		["canto_magica", {}, "charisma", "unknown"],
		["imperium", {}, "", "unknown"],
		["canto_magica", {"step": "council"}, "", "wrong_step"],
	]:
		# 9 boosts are never available, so every one of these comes before bad_boosts.
		problems.append(_refused(_ready(row[0], row[1]), row[2], 9, row[3]))
	problems.append(_compare([["G9d with 4 steps done",
			_entry(_ready("grand_councilor", {"allies": 0, "steps": 4}))["available"], true]]))
	return _first(problems)


func test_g9_other_refusals_change_nothing() -> String:
	var over := _ready("canto_magica", {"actions": 0})
	over.finish("expelled")
	var finished := _ready("canto_magica")
	finished.step_over = true
	var problems := [
		_refused(over, "", 0, "game_over"),
		_refused(finished, "", 0, "wrong_step"),
		_refused(_ready("canto_magica"), "", 3, "bad_boosts"),
		_refused(_ready("canto_magica"), "", -1, "bad_boosts"),
		_refused(_voting("G7a"), "", 1, "bad_boosts"),
	]
	var state := _ready("canto_magica")
	var before := state.snapshot()
	problems.append(_compare([
		["another action", Agenda.act(state, "dance", "", 0), {"ok": false, "reason": "unknown"}],
		["state", state.snapshot(), before],
	]))
	return _first(problems)


# --- G10 ---

func test_g10a_to_g10c_the_log_of_a_roll() -> String:
	var step := _ready("forbidden_arts")
	_advance(step, "", 0, [1, 1, 4])
	var boosted := _ready("imperium")
	_advance(boosted, "potence", 1, [4, 2, 3, 6])
	var failed := _ready("forbidden_arts", {"steps": 4})
	_advance(failed, "", 3, [4, 5, 6, 1, 1, 2])
	return _compare([
		["G10a", Fixtures.entries(step), [
			"actions 3 to 2 action:further_agenda",
			"aether 5 to 4 action:further_agenda",
			"scrutiny 1 to 3 action:further_agenda",
			"roll action:further_agenda",
			"scrutiny 3 to 4 backlash",
		]],
		["G10b", Fixtures.entries(boosted), [
			"actions 3 to 2 action:further_agenda",
			"resources 5 to 4 action:further_agenda",
			"resources 4 to 3 boost:further_agenda",
			"roll action:further_agenda",
			"agenda_steps 0 to 1 action:further_agenda",
		]],
		["G10c", Fixtures.entries(failed), [
			"actions 3 to 2 action:further_agenda",
			"aether 5 to 2 boost:further_agenda",
			"roll action:further_agenda",
			"scrutiny 1 to 2 backlash",
			"scrutiny 2 to 3 action:further_agenda",
		]],
		["nothing secret", failed.game_log.secret_entries(), []],
	])


func test_g10d_the_log_of_a_vote() -> String:
	var passed := _voting("G7a")
	Agenda.act(passed, ACTION, "", 0)
	var failed := _voting("G7b")
	Agenda.act(failed, ACTION, "", 0)
	return _compare([
		["passed", Fixtures.entries(passed), [
			"actions 3 to 2 action:further_agenda",
			"vote action:further_agenda",
			"agenda_completed action:further_agenda",
			"ending ending:agenda_completed",
		]],
		["failed", Fixtures.entries(failed), [
			"actions 3 to 2 action:further_agenda",
			"vote action:further_agenda",
			"prestige 4 to 3 action:further_agenda",
		]],
	])


func test_g10e_what_is_shown_of_the_foundation() -> String:
	var state := _without("canto_magica", {"verum": [2, 2, 0, 0]})
	var expected := {"met": false, "have": 1, "need": 2, "where": ["verum"]}
	return _compare([
		["foundation", Agenda.foundation(state), expected],
		["public part", Agenda.public_part(state), {
			"offered": ["canto_magica", "imperium"], "id": "canto_magica", "steps": 0,
			"completed": false, "steps_needed": 4, "next": "step", "foundation": expected,
		}],
	])


func test_g10_the_next_advance() -> String:
	var rows := []
	for row: Array in [
		["canto_magica", 3, 4, "step"], ["canto_magica", 4, 4, "roll"],
		["forbidden_arts", 4, 4, "roll"], ["imperium", 4, 4, "roll"],
		["grand_councilor", 3, 4, "step"], ["grand_councilor", 4, 4, "vote"],
	]:
		var part := Agenda.public_part(_ready(row[0], {"steps": row[1]}))
		rows.append([str(row), [part["steps_needed"], part["next"]], [row[2], row[3]]])
	return _compare(rows)


func test_g10g_reading_changes_nothing() -> String:
	var states := [GameState.make(Fixtures.data(), _generator(1)), _offered(1)]
	for agenda in AGENDAS:
		for steps in [0, Balance.AGENDAS[agenda]["steps"]]:
			states.append(_ready(agenda, {"steps": steps}))
			states.append(_without(agenda, {"steps": steps, "prestige": 1}))
	for state: GameState in states:
		var before := state.snapshot()
		var first := [Agenda.entries(state), Agenda.foundation(state), Agenda.public_part(state)]
		for i in 9:
			var again := [Agenda.entries(state), Agenda.foundation(state), Agenda.public_part(state)]
			if again != first:
				return "%s: %s, then %s" % [state.agenda.id, first, again]
		if state.snapshot() != before or state.step_over:
			return "%s changed the state" % state.agenda.id
	return ""


## What is read is a copy: changing it changes neither the game nor the numbers.
func test_g10_what_is_read_is_a_copy() -> String:
	for agenda in AGENDAS:
		for steps in [0, Balance.AGENDAS[agenda]["steps"]]:
			var state := _ready(agenda, {"steps": steps})
			var before := [state.snapshot(), Agenda.entries(state), Agenda.public_part(state)]
			for entry in Agenda.entries(state):
				entry["foundation"]["where"].append("nowhere")
				if entry.has("vote"):
					entry["vote"]["ballots"].clear()
				else:
					entry["preview"]["price"]["aether"] = 9
			Agenda.public_part(state)["offered"].clear()
			if [state.snapshot(), Agenda.entries(state), Agenda.public_part(state)] != before:
				return "%s, %d steps" % [agenda, steps]
	return ""


## The list of actions can be read at any time.
func test_g10_before_an_agenda_is_chosen() -> String:
	var rows := []
	var empty := {"met": false, "have": 0, "need": 0, "where": []}
	for state: GameState in [GameState.make(Fixtures.data(), _generator(1)), _offered(1)]:
		rows.append(["public part", Agenda.public_part(state), state.agenda.snapshot()])
		rows.append(["foundation", Agenda.foundation(state), empty])
		rows.append(["entries", Agenda.entries(state), [{
			"id": ACTION, "choice": "", "available": false, "reason": "wrong_step",
			"foundation": empty, "preview": {}, "outcomes": [],
		}]])
	return _compare(rows)


## Nothing that can be read depends on what the rivals hold or how far they are.
func test_the_secrets_of_the_rivals_do_not_show() -> String:
	for steps in [0, 4]:
		var changes := {"steps": steps}
		var one := _ready("grand_councilor", changes)
		var other := _ready("grand_councilor", changes.merged({
			"agendas": ["imperium", "canto_magica", "forbidden_arts"], "plan": [4, 2, 3],
		}))
		if (Agenda.entries(one) != Agenda.entries(other)
				or Agenda.public_part(one) != Agenda.public_part(other)):
			return "%d steps" % steps
	return ""


## The command draws its dice and nothing else, and then does what apply() does.
func test_act_is_a_roll_and_apply() -> String:
	var rows := []
	for agenda: String in ["canto_magica", "forbidden_arts", "imperium"]:
		for steps: int in [0, 4]:
			for success: bool in [true, false]:
				var choice := "potence" if agenda == "imperium" else ""
				var boosts := 2 if steps == 0 else 3
				var preview: Dictionary = _entry(_ready(agenda, {"steps": steps}), choice)["preview"]
				var changes := {
					"steps": steps, "seed": FindSeed.find(preview, boosts, {"success": success}),
				}
				var played := _ready(agenda, changes)
				var by_hand := _ready(agenda, changes)
				var name := "%s, %d steps, %s" % [agenda, steps, success]
				rows.append([name + " answer", Agenda.act(played, ACTION, choice, boosts), OK])
				Agenda.apply(by_hand, ACTION, choice, Dice.roll(preview, boosts, by_hand.rng))
				rows.append([name, played.snapshot(), by_hand.snapshot()])
				rows.append([name + " completed", played.ending == "agenda_completed",
						success and steps == 4])
	return _compare(rows)


# --- Helpers ---

func _generator(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## A new game with a finished wizard, and the offer open.
func _offered(seed_value: int, order: String = "ars", raised: String = "foresight") -> GameState:
	var state := GameState.make(Fixtures.data(), _generator(seed_value))
	state.wizard = Wizard.new()
	state.change_trait(raised, 1, "test")
	state.take_order(order)
	state.setup["step"] = "done"
	Agenda.offer(state)
	return state


func _seed_offering(scholarly: String, actuative: String) -> int:
	return Fixtures.seed_where(func(seed_value: int) -> bool:
		return _offered(seed_value).agenda.offered == [scholarly, actuative])


func _dealt(state: GameState) -> Array:
	return RIVALS.map(func(rival: String) -> String: return state.rivals.of(rival)["agenda"])


## Fixture N with that Agenda.
func _without(agenda: String, changes: Dictionary = {}) -> GameState:
	return Fixtures.state("N", {"agenda": agenda}.merged(changes))


## N with a foundation.
func _ready(agenda: String, changes: Dictionary = {}) -> GameState:
	return _without(agenda, {"foundation": true}.merged(changes))


## N in the position of one of VOTES, all steps done.
func _voting(id: String, changes: Dictionary = {}) -> GameState:
	var row: Array = VOTES[id]
	return _without("grand_councilor", {
		"steps": 4,
		"indago": [row[0], 0, 0, 0],
		"aedilis": [row[1], 0, 2 if id == "G7e" else 0, 0],
		"regard": row[2],
		"finished": RIVALS.map(func(rival: String) -> bool: return rival in row[3]),
	}.merged(changes, true))


func _entry(state: GameState, choice: String = "") -> Dictionary:
	for entry in Agenda.entries(state):
		if entry["choice"] == choice:
			return entry
	return {}


## Advances by a roll with the given faces.
func _advance(state: GameState, choice: String, boosts: int, dice: Array) -> void:
	var preview: Dictionary = _entry(state, choice)["preview"]
	Agenda.apply(state, ACTION, choice, Fixtures.given(preview, boosts, dice))


## What "next season" means in the spec for tests of these rules alone.
func _next_season(state: GameState) -> void:
	state.done_this_season.clear()
	state.actions_left = 3


func _set_own(state: GameState, numbers: Dictionary) -> void:
	for arena: String in numbers:
		state.arenas.influence[arena]["player"] = numbers[arena]


## Advances once a season. Each row is the choice, the boosts, the dice and the numbers
## afterwards. Each advance has to be available.
func _played(state: GameState, seasons: Array) -> String:
	for i in seasons.size():
		var row: Array = seasons[i]
		_next_season(state)
		var reason: String = _entry(state, row[0])["reason"]
		if reason != "":
			return "advance %d is refused with %s" % [i + 1, reason]
		_advance(state, row[0], row[1], row[2])
		var problem := _compare([["advance %d" % (i + 1), _numbers(state, row[3].keys()), row[3]]])
		if problem != "":
			return problem
	_next_season(state)
	return ""


## "" if the game has ended with that Agenda completed, and the log ends by saying so.
func _completed(state: GameState, agenda: String, region: String) -> String:
	var last := state.game_log.public_entries().slice(-2)
	return _compare([
		["ending", [state.ending, state.ending_season, state.ending_step],
				["agenda_completed", 4, "actions"]],
		["completed", state.agenda.completed, true],
		["log", last[0], {
			"kind": "agenda_completed", "season": 4, "step": "actions", "who": "player",
			"why": "action:further_agenda", "agenda": agenda, "region": region,
		}],
		["last entry", [last[1]["kind"], last[1]["ending"]], ["ending", "agenda_completed"]],
	])


## "" if the command is refused with that reason, its entry says the same unless the
## boosts are at fault, and nothing has changed: the snapshot holds the generator's state
## and both logs.
func _refused(state: GameState, choice: String, boosts: int, reason: String) -> String:
	var entry := _entry(state, choice)
	var shown := "" if reason == "bad_boosts" else reason
	if entry.is_empty() != (reason == "unknown"):
		return "the entry for '%s': %s" % [choice, entry]
	if not entry.is_empty() and (entry["reason"] != shown or entry["available"] != (shown == "")):
		return "the entry for '%s': %s, expected '%s'" % [choice, entry, shown]
	return _unchanged(state, Agenda.act.bind(ACTION, choice, boosts), reason)


func _choice_refused(state: GameState, id: String, reason: String) -> String:
	return _unchanged(state, Agenda.choose.bind(id), reason)


func _unchanged(state: GameState, command: Callable, reason: String) -> String:
	var before := state.snapshot()
	var over := state.step_over
	var answer: Dictionary = command.call(state)
	var name := "%s%s" % [command.get_method(), command.get_bound_arguments()]
	return _compare([
		["answer of " + name, answer, {"ok": false, "reason": reason}],
		["state after " + name, state.snapshot(), before],
		["step_over after " + name, state.step_over, over],
	])


func _numbers(state: GameState, ids: Array) -> Dictionary:
	var numbers := {}
	for id: String in ids:
		numbers[id] = state.value("player", id, "")
	return numbers


## A change of the player's, as in `outcomes`.
func _change(what: String, before: int, after: int, due: int) -> Dictionary:
	return {
		"who": "player", "what": what, "where": "",
		"before": before, "after": after, "amount": after - before, "due": due,
	}


func _chances(preview: Dictionary) -> Array:
	return preview["options"].map(func(option: Dictionary) -> float: return option["chance"])


## The ballots as in VOTES, such as "F1 A2 -1".
func _sides(ballots: Array) -> String:
	var letters := {"for": "F", "against": "A", "abstain": "-"}
	return " ".join(ballots.map(func(ballot: Dictionary) -> String:
		return "%s%d" % [letters[ballot["side"]], ballot["votes"]]))


func _last_of_kind(state: GameState, kind: String) -> Dictionary:
	var found := {}
	for entry: Dictionary in state.game_log.public_entries():
		if entry["kind"] == kind:
			found = entry
	return found


func _first(problems: Array) -> String:
	for problem: String in problems:
		if problem != "":
			return problem
	return ""


## Each row is what it is about, what was found and what was expected.
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: %s, expected %s" % row
	return ""

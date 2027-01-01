extends RefCounted
## How the steps follow one another, across all the rules: S1a to S1h, S2, S5a to S5e,
## S6a to S6c, L1a and L1f of hub/specs/season-and-stances.md; R1f, R7n and R8a to R8c of
## arenas-and-influence.md; C1d of council-and-motions.md; T1a to T1i, T2b, T2c and T2e
## of scrutiny-and-tribunals.md; H3a, H3b, H3g, H5d and H9a to H9c of challenges.md; Q9
## of rules-code.md. The endings are in test_endings.gd.

const OK := {"ok": true, "reason": ""}
const EVENT := "sealed_granary"
const OPPORTUNITY := "alisei_ledger"


# --- S1: the steps ---

func test_s1a_one_season() -> String:
	var game := _begin("F", {"challenges_drawn": _all_challenges_but(EVENT)})
	var steps := _steps_seen(game, 0)
	for sent: Array in [
		["vote", "abstain"], ["decline_event"], ["skip_delegate"], ["end_actions"],
		["choose_stance", "wary"],
	]:
		var from: int = game.view()["log"].size()
		var answer: Dictionary = game.callv(sent[0], sent.slice(1))
		if not answer["ok"]:
			return "%s: %s" % [sent, answer["reason"]]
		for step: String in _steps_seen(game, from):
			if step != steps[-1]:
				steps.append(step)
	return _compare([
		["steps", steps, [
			"income", "council", "diplomacy", "delegate", "actions", "stance", "rivals",
			"income", "council",
		]],
		["season", game.view()["season"], 3],
	])


func test_s1b_nothing_early() -> String:
	var game := GameFixtures.game("F", {"step": "delegate"})
	var before := game.snapshot()
	return _compare([
		["action", game.act("gather", "aether"), _refused("wrong_step")],
		["Stance", game.choose_stance("wary"), _refused("wrong_step")],
		["end", game.end_actions(), _refused("wrong_step")],
		["state", game.snapshot(), before],
	])


func test_s1c_l1f_end_the_actions() -> String:
	var game := GameFixtures.game("F", {"step": "actions"})
	var two_left := GameFixtures.game("F", {"step": "actions", "actions": 2})
	return _compare([
		["answer", game.end_actions(), OK],
		["actions", game.view()["actions_left"], 0],
		["step", game.view()["step"], "stance"],
		["L1f answer", two_left.end_actions(), OK],
		["L1f log", Fixtures.entries(two_left._state), ["actions 2 to 0 actions_ended"]],
	])


func test_s1d_the_player_ends_the_step() -> String:
	var game := GameFixtures.game("F", {"step": "actions", "actions": 1})
	return _compare([
		["last action", game.act("gather", "aether"), OK],
		["actions", game.view()["actions_left"], 0],
		["step", game.view()["step"], "actions"],
		["answer", game.end_actions(), OK],
		["step after", game.view()["step"], "stance"],
		["log", Fixtures.entries(game._state, 2), []],
	])


func test_s1e_decline_an_event() -> String:
	var game := GameFixtures.game("F", {"step": "diplomacy", "event": EVENT})
	var chance := game._state.rng.state
	return _compare([
		["answer", game.decline_event(), OK],
		["actions", game.view()["actions_left"], 3],
		["step", game.view()["step"], "delegate"],
		["generator", game._state.rng.state, chance],
	])


func test_s1f_answer_an_event() -> String:
	var game := GameFixtures.game("F", {"step": "diplomacy", "event": "reality_snaps_back"})
	return _compare([
		["answer", game.answer_event("reality_snaps_back:1"), OK],
		["numbers", _numbers(game, ["actions", "resources", "scrutiny"]), [2, 1, 1]],
		["step", game.view()["step"], "delegate"],
	])


func test_s1g_an_opportunity_asks_nothing() -> String:
	var game := GameFixtures.game("F", {
		"step": "council", "motion": "archive",
		"challenges_drawn": _all_challenges_but(OPPORTUNITY),
	})
	return _compare([
		["vote", game.vote("abstain"), OK],
		["step", game.view()["step"], "delegate"],
		["actions", game.view()["actions_left"], 3],
		["table", game.view()["challenges"]["table"], [{"id": OPPORTUNITY, "seasons_left": 3}]],
	])


func test_s1h_income_before_the_tribunal() -> String:
	var game := _begin("F", {"scrutiny": 5, "stance": "respite", "gift": "allies"})
	return _compare([
		["scrutiny", game.view()["scrutiny"]["value"], 4],
		["step", game.view()["step"], "council"],
		["sitting", game.view()["scrutiny"]["sitting"], false],
		["motion", game.view()["council"]["motion"] != "", true],
	])


# --- S2 and L1a: the first season ---

func test_s2_l1a_a_new_game() -> String:
	var game := _new_game()
	var view := game.view()
	var in_setup := []
	var in_income := []
	for entry: Dictionary in view["log"]:
		if entry["kind"] == "change" and entry["season"] == 0:
			in_setup.append([entry["what"], entry["step"], entry["why"]])
		elif entry["season"] == 1 and entry["step"] == "income":
			in_income.append([entry["kind"], entry.get("what", entry.get("stance")), entry["who"],
					entry.get("before"), entry.get("after"), entry["why"]])
	return _compare([
		["when", [view["season"], view["step"], view["stance"]], [1, "council", "wary"]],
		["numbers", _numbers(game,
				["actions", "influence", "aether", "allies", "resources", "scrutiny"]),
				[3, 3, 4, 1, 2, 0]],
		["setup", in_setup, [
			["potence", "setup", "origin:unguarded"],
			["charisma", "setup", "origin:haggle"],
			["foresight", "setup", "origin:examiners"],
		]],
		["income", in_income, [
			["stance", "wary", "player", null, null, "stance:wary"],
			["change", "actions", "player", 0, 3, "stance:wary"],
			["change", "influence", "player", 0, 3, "stance:wary"],
			["change", "aether", "player", 3, 4, "stance:wary"],
		]],
	])


# --- S5: Stances ---

func test_s5a_s5b_the_old_stance_defends() -> String:
	var rows := []
	for row: Array in [
		["guarded", "aggressive", 5, 4, [{"source": "stance:guarded", "amount": 2}]],
		["aggressive", "guarded", 3, 3, []],
	]:
		var game := GameFixtures.game("F", {"step": "stance", "stance": row[0]})
		rows.append(["answer", game.choose_stance(row[1]), OK])
		var scheme: Dictionary = _with_why(game, "scheme:vendex")[0]
		rows.append([row[0] + " dice", scheme["result"]["opponent_dice"].size(), row[2]])
		rows.append([row[0] + " parts", scheme["opponent_parts"].filter(
				func(part: Dictionary) -> bool: return part["source"].begins_with("stance:")), row[4]])
		var view := game.view()
		rows.append([row[0] + " next",
				[view["season"], view["stance"], view["actions_left"], view["next_stance"]],
				[3, row[1], row[3], ""]])
	return _compare(rows)


func test_s5c_the_same_again() -> String:
	var game := GameFixtures.game("F", {"step": "stance"})
	return _compare([
		["answer", game.choose_stance("wary"), OK],
		["Stance", [game.view()["season"], game.view()["stance"]], [3, "wary"]],
	])


func test_s5d_unknown_stances_and_gifts() -> String:
	var game := GameFixtures.game("F", {"step": "stance"})
	var before := game.snapshot()
	return _compare([
		["no gift", game.choose_stance("respite"), _refused("unknown")],
		["a gift too many", game.choose_stance("wary", "allies"), _refused("unknown")],
		["another gift", game.choose_stance("respite", "aether"), _refused("unknown")],
		["calm", game.choose_stance("calm"), _refused("unknown")],
		["state", game.snapshot(), before],
	])


func test_s5e_no_stance_in_the_last_season() -> String:
	var game := GameFixtures.game("F", {"season": 8, "step": "actions"})
	var answer := game.end_actions()
	var view := game.view()
	var asked: Array = view["log"].filter(
			func(entry: Dictionary) -> bool: return entry["step"] == "stance")
	return _compare([
		["answer", answer, OK],
		["ending", view["ending"] != "", true],
		["ending step", view["ending_step"], "rivals"],
		["asked", asked, []],
		["next", view["next_stance"], ""],
	])


func test_respite_brings_the_gift_chosen() -> String:
	var rows := []
	for gift: String in ["allies", "resources"]:
		var game := GameFixtures.game("F", {"step": "stance"})
		rows.append([gift, game.choose_stance("respite", gift), OK])
		rows.append([gift + " now", [game.view()["gift"], game.view()["next_gift"]], [gift, ""]])
		rows.append([gift + " gained", _with_why(game, "stance:respite").any(
				func(entry: Dictionary) -> bool:
					return entry.get("what", "") == gift and entry["amount"] == 1), true])
	return _compare(rows)


func test_stance_entries() -> String:
	var open := []
	for entry in GameFixtures.game("F", {"step": "stance"}).stances():
		open.append([entry["id"], entry["choice"], entry["available"], entry["reason"]])
	var early := GameFixtures.game("F", {"step": "actions"}).stances().map(
			func(entry: Dictionary) -> String: return entry["reason"])
	var expected := []
	for choice: String in [
		"respite:allies", "respite:resources", "studious", "guarded", "wary", "aggressive",
	]:
		expected.append(["choose_stance", choice, true, ""])
	var wrong := []
	wrong.resize(6)
	wrong.fill("wrong_step")
	return _compare([["open", open, expected], ["early", early, wrong]])


# --- S6: the end of a season ---

func test_s6a_unused_influence_is_lost() -> String:
	var game := GameFixtures.game("F", {"step": "stance", "influence": 2})
	game.choose_stance("wary")
	var log: Array = game.view()["log"]
	var lines := Fixtures.entries(game._state)
	var lost := lines.find("influence 2 to 0 season_end")
	if lost < 0:
		return "no entry for the loss"
	var after_it := lines.slice(lost + 1)
	return _compare([
		["when", [log[lost]["season"], log[lost]["step"]], [2, "rivals"]],
		["rivals before it", lines.slice(0, lost).any(
				func(line: String) -> bool: return line.contains("rival:")), true],
		["rivals after it", after_it.any(func(line: String) -> bool:
				return line.contains("rival:") or line.contains("scheme:")), false],
		["gained", "influence 0 to 3 stance:wary" in after_it, true],
		["season of the gain", log[lines.find("influence 0 to 3 stance:wary")]["season"], 3],
	])


func test_s6b_kept_until_then() -> String:
	var game := GameFixtures.game("F", {"step": "actions", "influence": 3})
	game.end_actions()
	return _compare([
		["step", game.view()["step"], "stance"], ["influence", game.view()["influence"], 3],
	])


func test_s6c_nothing_to_lose() -> String:
	var game := GameFixtures.game("F", {"step": "stance"})
	game.choose_stance("wary")
	return _compare([
		["season", game.view()["season"], 3], ["entries", _with_why(game, "season_end"), []],
	])


func test_once_a_season_is_cleared() -> String:
	var game := GameFixtures.game("F", {"step": "stance", "done": ["further_agenda"]})
	game.choose_stance("wary")
	return _compare([["done", game.view()["done_this_season"], []]])


# --- Q9 ---

func test_q9_every_step_that_is_over() -> String:
	var event := {"challenges_drawn": _all_challenges_but(EVENT)}
	var opportunity := {"challenges_drawn": _all_challenges_but(OPPORTUNITY)}
	var rows := []
	# The steps are those of the log and the one where the game waits.
	for row: Array in [
		[2, "income", {}, ["council"]],
		[2, "council", event, ["diplomacy"]],
		[2, "council", opportunity, ["diplomacy", "delegate"]],
		[2, "diplomacy", {}, ["delegate"]],
		[2, "delegate", {}, ["actions"]],
		[2, "actions", {}, ["stance"]],
		[2, "stance", {}, ["rivals", "income", "council"]],
		[2, "rivals", {}, ["rivals", "income", "council"]],
		[8, "income", {}, ["council"]],
		[8, "council", event, ["diplomacy"]],
		[8, "council", opportunity, ["diplomacy", "delegate"]],
		[8, "diplomacy", {}, ["delegate"]],
		[8, "delegate", {}, ["actions"]],
		[8, "actions", {}, ["rivals"]],
		[8, "stance", {}, ["rivals"]],
		[8, "rivals", {}, ["rivals"]],
	]:
		var what := "season %d, %s" % [row[0], row[1]]
		var changes: Dictionary = {
			"season": row[0], "step": row[1], "influence": 3, "next_stance": "studious",
		}.merged(row[2])
		var state := Fixtures.state("F", changes)
		state.step_over = true
		Season.run_on(state)
		var begins: bool = row[0] == 2 and row[1] in ["stance", "rivals"]
		var ends: bool = row[0] == 8 and row[1] in ["actions", "stance", "rivals"]
		rows.append([what, _steps_seen(Game.from_state(state), 0), row[3]])
		rows.append([what + ": season", state.season, 3 if begins else row[0]])
		rows.append([what + ": Stance", state.stance, "studious" if begins else "wary"])
		rows.append([what + ": ending", state.ending != "", ends])
		rows.append([what + ": over", state.step_over, false])
	return _compare(rows)


func test_q9_setup() -> String:
	var setup := {"season": 0, "step": "setup", "stance": ""}
	var without := Fixtures.state("F", setup.merged({"agenda": ""}))
	without.step_over = true
	Season.run_on(without)
	var chosen := Fixtures.state("F", setup)
	chosen.step_over = true
	Season.run_on(chosen)
	return _compare([
		["offer", without.agenda.offered.size(), 2],
		["waits", [without.season, without.step, without.step_over], [0, "setup", false]],
		["season 1", _steps_seen(Game.from_state(chosen), 0), ["income", "council"]],
		["first Stance", [chosen.season, chosen.stance], [1, "wary"]],
	])


func test_run_on_does_nothing_while_a_step_waits() -> String:
	var state := Fixtures.state("F", {"step": "actions"})
	var before := state.snapshot()
	Season.run_on(state)
	return _compare([["state", state.snapshot(), before]])


# --- arenas-and-influence.md ---

func test_arenas_r1f_influence_stays() -> String:
	var game := _found(func(seed_value: int) -> Game:
		return _play(GameFixtures.game("G", {"seed": seed_value, "roth": [2, 0, 0, 1]}),
				[["end_actions"], ["choose_stance", "wary"]]),
		_no_scheme)
	if game == null:
		return "no seed"
	return _compare([
		["season", game.view()["season"], 3],
		["roth", game.view()["arenas"]["influence"]["roth"],
				{"player": 2, "verum": 0, "vendex": 0, "rutilis": 1}],
	])


func test_arenas_r7n_a_rival_gains_nothing_from_leading() -> String:
	var game := _begin("G", {
		"step": "income", "kem": [0, 0, 0, 3], "ocelots": [0, 0, 0, 3],
	})
	var rows := [
		["leaders", [game._state.arenas.leader("kem"), game._state.arenas.leader("ocelots")],
				["rutilis", "rutilis"]],
		["resources", game.view()["wizard"]["resources"], 2],
		["modifiers", game.view()["wizard"]["modifiers"]["potence"], []],
		["entries", game.view()["log"].filter(func(entry: Dictionary) -> bool:
				return entry["why"].begins_with("arena:")), []],
	]
	game._state.enter(2, "stance")
	game.choose_stance("wary")
	rows.append(["dice", _plan_rolls(game, "rutilis").map(
			func(entry: Dictionary) -> int: return entry["result"]["dice"].size()), [4]])
	return _compare(rows)


func test_arenas_r8a_the_benefit_comes_with_income() -> String:
	var after_investing := [0]
	var game := _found(func(seed_value: int) -> Game:
		var made := _play(GameFixtures.game("G", {"seed": seed_value}), [["act", "invest", "kem:3"]])
		after_investing[0] = made.view()["wizard"]["resources"]
		return _play(made, [["end_actions"], ["choose_stance", "wary"]]),
		_no_scheme)
	if game == null:
		return "no seed"
	return _compare([
		["after investing", after_investing[0], 2],
		["leader", game._state.arenas.leader("kem"), "player"],
		["after Income", game.view()["wizard"]["resources"], 3],
	])


func test_arenas_r8b_the_lead_is_lost_before_income() -> String:
	var between := [{}]
	var game := _found(func(seed_value: int) -> Game:
		var made := _play(GameFixtures.game("G", {
			"seed": seed_value, "kem": [0, 0, 2, 0], "agenda": "grand_councilor",
			"agendas": ["canto_magica", "imperium", "forbidden_arts"],
		}), [["act", "invest", "kem:3"]])
		between[0] = made.arenas()[0]
		return _play(made, [["end_actions"], ["choose_stance", "wary"]]),
		func(made: Game) -> bool:
			return (_with_why(made, "action:invest").any(func(entry: Dictionary) -> bool:
						return entry["kind"] == "invest" and entry["won"])
					and made._state.arenas.of("vendex", "kem") == 3 and _no_scheme(made)))
	if game == null:
		return "no seed"
	return _compare([
		["contested", _with_why(game, "action:invest").filter(func(entry: Dictionary) -> bool:
				return entry["kind"] == "invest")[0]["contested_by"], "vendex"],
		["between", [between[0]["influence"]["player"], between[0]["influence"]["vendex"],
				between[0]["leader"]], [3, 2, "player"]],
		["after", [game._state.arenas.of("player", "kem"), game._state.arenas.leader("kem")],
				[3, ""]],
		["resources", game.view()["wizard"]["resources"], 2],
	])


func test_arenas_r8c_a_scheme_takes_the_lead() -> String:
	var game := _found(func(seed_value: int) -> Game:
		return _play(GameFixtures.game("G", {"seed": seed_value}),
				[["act", "invest", "ithgar:3"], ["end_actions"], ["choose_stance", "wary"]]),
		func(made: Game) -> bool: return not _no_scheme(made))
	if game == null:
		return "no seed"
	return _compare([
		["ithgar", game._state.arenas.of("player", "ithgar"), 2],
		["leader", game._state.arenas.leader("ithgar"), ""],
		["scrutiny", game.view()["scrutiny"]["value"], 3],
	])


# --- council-and-motions.md and scrutiny-and-tribunals.md ---

func test_council_c1d_no_motion_in_a_tribunal() -> String:
	var state := Fixtures.state("C", {"scrutiny": 5, "step": "income"})
	var chance := state.rng.state
	state.step_over = true
	Season.run_on(state)
	return _compare([
		["step", [state.step, state.scrutiny.sitting], ["council", true]],
		["motion", [state.council.motion, state.council.drawn], ["", []]],
		["generator", state.rng.state, chance],
	])


func test_scrutiny_t1a_to_t1g_when_a_tribunal_is_due() -> String:
	var respite := {"stance": "respite", "gift": "allies"}
	var ithgar := {"ithgar": [3, 0, 0, 0]}
	var rows := []
	for row: Array in [
		["T1a", 4, {}, 4, false],
		["T1b", 5, {}, 5, true],
		["T1c", 6, {}, 6, true],
		["T1d", 5, respite, 4, false],
		["T1e", 6, respite, 5, true],
		["T1f", 5, ithgar, 4, false],
		["T1g", 6, respite.merged(ithgar), 4, false],
	]:
		var game := _begin("T", {"scrutiny": row[1]}.merged(row[2]))
		var view := game.view()
		rows.append([row[0], [view["step"], view["scrutiny"]["value"], view["scrutiny"]["sitting"]],
				["council", row[3], row[4]]])
		rows.append([row[0] + ": motion", view["council"]["motion"] != "", not row[4]])
		rows.append([row[0] + ": drawn", view["council"]["drawn"].size(), 3 if row[4] else 4])
	return _compare(rows)


func test_scrutiny_t1h_looked_at_once() -> String:
	var game := _begin("T", {
		"scrutiny": 4, "motions_drawn": _all_motions_but("vault"),
		"challenges_drawn": _all_challenges_but(EVENT),
	})
	return _compare([
		["motion", game.view()["council"]["motion"], "vault"],
		["vote", game.vote("for"), OK],
		["scrutiny", game.view()["scrutiny"]["value"], 5],
		["step", game.view()["step"], "diplomacy"],
		["tribunals", _of_kind(game, "tribunal"), []],
	])


func test_scrutiny_t1i_none_after_the_last_season() -> String:
	var game := GameFixtures.game("T", {"season": 8, "step": "actions", "scrutiny": 6})
	game.end_actions()
	return _compare([
		["ending", game.view()["ending"], "time_up_seated"],
		["tribunals", _of_kind(game, "tribunal"), []],
	])


func test_scrutiny_t2b_t2c_it_replaces_the_motion() -> String:
	var game := _begin("T", {"evidence": [0, 2, 0], "known": [0, 2, 0]})
	var before := game.snapshot()
	return _compare([
		["sitting", game.view()["scrutiny"]["sitting"], true],
		["T2b", game.bring_censure("vendex"), _refused("tribunal")],
		["T2b numbers", [game.view()["wizard"]["prestige"], game.view()["rivals"][1]["evidence"]],
				[2, 2]],
		["T2c", game.vote("against"), _refused("tribunal")],
		["state", game.snapshot(), before],
	])


func test_scrutiny_t2e_the_next_council_has_a_motion() -> String:
	var game := _begin("T", {
		"voted_with": ["verum"], "challenges_drawn": _all_challenges_but(EVENT),
	})
	var rows := [
		["sway", game.sway("vendex", "against"), OK],
		["call", game.call_vote(), OK],
		["T2d", [game.view()["step"], game.view()["actions_left"],
				game.view()["council"]["voted_with"]], ["diplomacy", 3, []]],
	]
	_play(game, [["decline_event"], ["skip_delegate"], ["end_actions"], ["choose_stance", "wary"]])
	var council: Dictionary = game.view()["council"]
	rows.append(["when", [game.view()["season"], game.view()["step"]], [5, "council"]])
	rows.append(["drawn", council["drawn"].slice(0, 3), ["honour", "levy", "roads"]])
	rows.append(["how many", council["drawn"].size(), 4])
	rows.append(["motion", council["motion"], council["drawn"][-1]])
	rows.append(["new", council["motion"] in ["honour", "levy", "roads"], false])
	return _compare(rows)


# --- challenges.md ---

func test_challenges_h3a_h3b_three_seasons_on_the_table() -> String:
	var seen := [[]]
	var game := _found(func(seed_value: int) -> Game:
		var made := GameFixtures.game("K", {"seed": seed_value, "table": [OPPORTUNITY]})
		seen[0] = []
		for i in 3:
			_play_to_actions(made)
			# Such a game is not wanted, and a tribunal could stop it.
			if not _no_scheme(made):
				break
			var on_list := made.actions().filter(func(entry: Dictionary) -> bool:
				return entry["id"] == "take_opportunity").map(
						func(entry: Dictionary) -> String: return entry["choice"])
			seen[0].append([made.view()["season"], made.view()["challenges"]["table"], on_list])
		return made,
		_no_scheme)
	if game == null:
		return "no seed"
	var both := [OPPORTUNITY + ":0", OPPORTUNITY + ":1"]
	var season_4: Array = game.view()["log"].filter(
			func(entry: Dictionary) -> bool: return entry["season"] == 4)
	return _compare([
		["seen", seen[0], [
			[3, [{"id": OPPORTUNITY, "seasons_left": 2}], both],
			[4, [{"id": OPPORTUNITY, "seasons_left": 1}], both],
			[5, [], [""]],
		]],
		["entries", _with_why(game, "challenge:" + OPPORTUNITY).map(
				func(entry: Dictionary) -> String: return entry["kind"]), ["challenge_lost"]],
		["last of season 4", season_4[-1]["kind"], "challenge_lost"],
		["before it", season_4[-2]["why"], "season_end"],
	])


func test_challenges_h3g_taken_on_arrival() -> String:
	var state := Fixtures.state("K", {
		"step": "council", "challenges_drawn": _all_challenges_but("legions_unpaid"),
	})
	state.step_over = true
	Season.run_on(state)
	var game := Game.from_state(state)
	return _compare([
		["H3f", [game.view()["step"], game.view()["actions_left"],
				game.view()["challenges"]["table"]],
				["delegate", 3, [{"id": "legions_unpaid", "seasons_left": 3}]]],
		["skip", game.skip_delegate(), OK],
		["take", game.act("take_opportunity", "legions_unpaid:0"), OK],
		["table", game.view()["challenges"]["table"], []],
	])


func test_challenges_h5d_reading_pays_nothing() -> String:
	var game := GameFixtures.game("K", {"table": ["legions_unpaid"]})
	var read: int = game.table()[0]["entries"].size()
	game.actions()
	game.end_actions()
	return _compare([
		["approaches", read, 3],
		["step", game.view()["step"], "stance"],
		["numbers", _numbers(game, ["resources", "influence", "allies"]), [2, 3, 2]],
		["table", game.view()["challenges"]["table"], [{"id": "legions_unpaid", "seasons_left": 3}]],
		["entries", _with_why(game, "challenge:legions_unpaid"), []],
	])


func test_challenges_h9a_h9b_lasting_income() -> String:
	var rows := []
	for start: int in [3, 10]:
		var game := _device(true)
		if game == null:
			return "no seed"
		rows.append(["at once", _numbers(game, ["aether", "aether_income"]), [3, 1]])
		game._state.wizard.aether = start
		_play_to_actions(game)
		rows.append(["one Income", game.view()["wizard"]["aether"], 5 if start == 3 else 10])
		var lasting: Dictionary = _with_why(game, "aether_income")[0]
		rows.append(["entry", [lasting["due"], lasting["amount"]], [1, 1 if start == 3 else 0]])
		if start == 3:
			_play_to_actions(game)
			rows.append(["two Incomes", game.view()["wizard"]["aether"], 7])
	return _compare(rows)


func test_challenges_h9c_no_lasting_income() -> String:
	var game := _device(false)
	if game == null:
		return "no seed"
	_play_to_actions(game)
	return _compare([
		["numbers", _numbers(game, ["aether", "aether_income"]), [4, 0]],
		["entries", _with_why(game, "aether_income"), []],
	])


# --- Helpers ---

## K with the device taken by approach 0, with or without success.
func _device(success: bool) -> Game:
	return _found(func(seed_value: int) -> Game:
		return _play(GameFixtures.game("K", {"seed": seed_value, "table": ["device_of_ars"]}),
				[["act", "take_opportunity", "device_of_ars:0"]]),
		func(made: Game) -> bool: return _of_kind(made, "roll")[0]["result"]["success"] == success)


func _new_game() -> Game:
	return GameFixtures.new_game(1, "urchin", ["unguarded", "haggle", "examiners"], "ars")


## The fixture at step `income`, with Income run and the next Council begun.
func _begin(fixture: String, changes: Dictionary) -> Game:
	var state := Fixtures.state(fixture, changes.merged({"step": "income"}))
	Income.run(state)
	Season.run_on(state)
	return Game.from_state(state)


## Sends the commands, each [name, arguments...], and reports one that is refused.
func _play(game: Game, sent: Array) -> Game:
	for wanted: Array in sent:
		var answer: Dictionary = game.callv(wanted[0], wanted.slice(1))
		if not answer["ok"]:
			push_error("%s: %s" % [wanted, answer["reason"]])
	return game


## From step `actions` to that of the next season, doing nothing on the way. Nothing may
## be left to draw but motions.
func _play_to_actions(game: Game) -> void:
	_play(game, [["end_actions"], ["choose_stance", "wary"], ["vote", "abstain"]])
	if game.view()["step"] == "diplomacy":
		_play(game, [["decline_event"]])
	_play(game, [["skip_delegate"]])


## What `make` gives for the first seed for which `wanted` is true of it, or null.
func _found(make: Callable, wanted: Callable) -> Game:
	var found: Array[Game] = [null]
	Fixtures.seed_where(func(seed_value: int) -> bool:
		var made: Game = make.call(seed_value)
		if wanted.call(made):
			found[0] = made
		return found[0] != null)
	return found[0]


func _no_scheme(game: Game) -> bool:
	return not game.view()["log"].any(func(entry: Dictionary) -> bool:
		return entry["why"].begins_with("scheme:") and entry["kind"] == "change")


## The steps in the log from an entry on, and the present one, without repeats.
func _steps_seen(game: Game, from: int) -> Array:
	var steps := []
	for entry: Dictionary in game.view()["log"].slice(from):
		if steps.is_empty() or steps[-1] != entry["step"]:
			steps.append(entry["step"])
	if steps.is_empty() or steps[-1] != game.view()["step"]:
		steps.append(game.view()["step"])
	return steps


func _numbers(game: Game, names: Array) -> Array:
	return names.map(func(what: String) -> int: return game._state.value("player", what, ""))


func _with_why(game: Game, why: String) -> Array:
	return game.view()["log"].filter(func(entry: Dictionary) -> bool: return entry["why"] == why)


func _of_kind(game: Game, kind: String) -> Array:
	return game.view()["log"].filter(func(entry: Dictionary) -> bool: return entry["kind"] == kind)


func _plan_rolls(game: Game, rival: String) -> Array:
	return game.snapshot()["secret_log"].filter(func(entry: Dictionary) -> bool:
		return entry["kind"] == "roll" and entry["who"] == rival)


func _all_challenges_but(left: String) -> Array:
	return _ids_but(Fixtures.data().challenges, left)


func _all_motions_but(left: String) -> Array:
	return _ids_but(Fixtures.data().motions["motions"], left)


func _ids_but(all: Array, left: String) -> Array:
	return all.map(func(item: Dictionary) -> String: return item["id"]).filter(
			func(id: String) -> bool: return id != left)


func _refused(reason: String) -> Dictionary:
	return {"ok": false, "reason": reason}


## Each row is [what, found, expected].
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: expected %s, got %s" % [row[0], row[2], row[1]]
	return ""

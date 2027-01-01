extends RefCounted
## The four endings, and that the game stops there: E1a to E1k and E2a to E2c of
## hub/specs/season-and-stances.md; G8i of agendas.md; T5f of scrutiny-and-tribunals.md;
## S1c and S1d of rivals.md.

const OK := {"ok": true, "reason": ""}
const GAME_OVER := {"ok": false, "reason": "game_over"}
const CANTO_READY := {
	"season": 5, "step": "actions", "agenda": "canto_magica", "steps": 4,
	"indago": [2, 0, 0, 0], "aedilis": [2, 0, 0, 0], "aether": 9, "influence": 2,
}
const LAST_ACTIONS := {"season": 8, "step": "actions"}
## Every command with arguments that could be right.
const EVERY_COMMAND := [
	["choose_origin", "", "urchin"], ["choose", "unguarded"], ["continue_origin"],
	["choose_order", "ars"], ["choose_agenda", "imperium"],
	["bring_censure", "vendex"], ["sway", "vendex", "for"], ["vote", "for"], ["call_vote"],
	["answer_event", "sealed_granary:0"], ["decline_event"],
	["delegate", "aether"], ["skip_delegate"],
	["act", "gather", "aether"], ["end_actions"], ["choose_stance", "wary"],
]


func test_all_four_endings_through_game() -> String:
	var found := [
		_completed({}), _end_the_last_season({}), _rival_finishes(LAST_ACTIONS, true), _expelled({}),
	].map(func(game: Game) -> String: return game.view()["ending"])
	return _compare([["endings", found,
			["agenda_completed", "time_up_seated", "time_up_rival", "expelled"]]])


func test_e1a_e2a_the_agenda_is_completed() -> String:
	var before := Fixtures.state("F", CANTO_READY).snapshot()
	var game := _completed({})
	var after := game.snapshot()
	return _compare([
		["ending", _ending(game), ["agenda_completed", 5, "actions"]],
		["completed", after["agenda"]["completed"], true],
		["when", [after["season"], after["step"]], [5, "actions"]],
		["left", [after["actions_left"], after["influence"]], [2, 2]],
		["arenas", after["arenas"], before["arenas"]],
		["rivals", after["rivals"], before["rivals"]],
		["last entry", _last(game), ["ending", "player", "ending:agenda_completed"]],
	])


func test_e1b_time_is_up() -> String:
	var game := _end_the_last_season({})
	return _compare([
		["ending", _ending(game), ["time_up_seated", 8, "rivals"]],
		["last entry", _last(game), ["ending", "player", "ending:time_up_seated"]],
		["influence", game.view()["influence"], 0],
	])


func test_e1c_e1d_a_rival_at_the_last_moment() -> String:
	var success := _rival_finishes(LAST_ACTIONS, true)
	var failure := _rival_finishes(LAST_ACTIONS, false)
	return _compare([
		["E1c", _ending(success), ["time_up_rival", 8, "rivals"]],
		["E1c prestige", success.view()["wizard"]["prestige"], 1],
		["E1d", _ending(failure), ["time_up_seated", 8, "rivals"]],
		["E1d prestige", failure.view()["wizard"]["prestige"], 2],
		["E1d plan", failure.view()["rivals"][0]["plan"], 4],
	])


func test_e1e_a_rival_finished_before() -> String:
	var game := _end_the_last_season({"finished": [false, true, false]})
	return _compare([["ending", _ending(game), ["time_up_rival", 8, "rivals"]]])


func test_e1f_e2b_expelled() -> String:
	var game := _expelled({})
	return _compare([
		["ending", _ending(game), ["expelled", 2, "council"]],
		["left", [game.view()["actions_left"], game.view()["influence"],
				game.view()["wizard"]["aether"]], [3, 3, 4]],
		["challenges", game.view()["challenges"]["drawn"], []],
		["last entry", _last(game), ["ending", "player", "ending:expelled"]],
	])


func test_e1g_expelled_in_the_last_season() -> String:
	var game := _expelled({"season": 8, "finished": [true, false, false]})
	return _compare([["ending", _ending(game), ["expelled", 8, "council"]]])


func test_e1h_e1i_the_player_is_first() -> String:
	var near := _completed({"season": 8, "plan": [4, 0, 0]})
	var after := _completed({"season": 8, "finished": [true, false, false]})
	return _compare([
		["E1h", _ending(near), ["agenda_completed", 8, "actions"]],
		["E1h plan", near.view()["rivals"][0]["plan"], 4],
		["E1i", _ending(after), ["agenda_completed", 8, "actions"]],
	])


func test_e1j_no_last_tribunal() -> String:
	var game := _end_the_last_season({"scrutiny": 6})
	return _compare([
		["ending", _ending(game), ["time_up_seated", 8, "rivals"]],
		["tribunals", game.view()["log"].filter(func(entry: Dictionary) -> bool:
				return entry["kind"] in ["tribunal", "verdict"]), []],
	])


func test_e1k_a_rival_ends_nothing_before() -> String:
	var game := _found(func(seed_value: int) -> Game:
		var made := GameFixtures.game("F",
				{"season": 5, "step": "stance", "plan": [4, 0, 0], "seed": seed_value})
		made.choose_stance("wary")
		return made,
		func(made: Game) -> bool: return made.view()["rivals"][0]["finished"])
	return _compare([
		["ending", _ending(game), ["", 0, ""]],
		["when", [game.view()["season"], game.view()["step"]], [6, "council"]],
	])


func test_e2c_t5f_nothing_after_the_end() -> String:
	var tribunal := Fixtures.state("T", {"step": "income"})
	tribunal.step_over = true
	Season.run_on(tribunal)
	var t5a := Game.from_state(tribunal)
	t5a.call_vote()
	var rows := []
	for row: Array in [
		["E1a", _completed({}), "agenda_completed"],
		["E1b", _end_the_last_season({}), "time_up_seated"],
		["E1f", _expelled({}), "expelled"],
		["T5f", t5a, "expelled"],
	]:
		var game: Game = row[1]
		rows.append([row[0], game.view()["ending"], row[2]])
		var before := game.snapshot()
		for sent: Array in EVERY_COMMAND:
			rows.append(["%s: %s" % [row[0], sent[0]], game.callv(sent[0], sent.slice(1)), GAME_OVER])
		rows.append([row[0] + ": state", game.snapshot(), before])
	rows.append(["all commands", EVERY_COMMAND.map(func(sent: Array) -> String: return sent[0]),
			Game.COMMANDS])
	return _compare(rows)


func test_agendas_g8i_a_failed_culmination_ends_nothing() -> String:
	var game := _found(func(seed_value: int) -> Game:
		var made := GameFixtures.game("N", {
			"season": 8, "agenda": "canto_magica", "steps": 4, "foundation": true,
			"seed": seed_value,
		})
		made.act("further_agenda", "", 3)
		return made,
		func(made: Game) -> bool: return made.view()["ending"] == "")
	return _compare([
		["steps", game.view()["agenda"]["steps"], 4],
		["aether", game.view()["wizard"]["aether"], 2],
		["end", game.end_actions(), OK],
		["ending", game.view()["ending"], "time_up_seated"],
	])


func test_rivals_s1c_nobody_left_to_act() -> String:
	var game := GameFixtures.game("V", {
		"season": 8, "regard": [0, 0, 0], "finished": [true, true, true],
	})
	var before := game.snapshot()
	game.end_actions()
	var after := game.snapshot()
	return _compare([
		["generator", after["rng_state"], before["rng_state"]],
		["log", Fixtures.entries(game._state), [
			"actions 3 to 0 actions_ended", "influence 3 to 0 season_end",
			"ending ending:time_up_rival",
		]],
		["secret log", after["secret_log"], []],
		["numbers", ["wizard", "arenas", "rivals", "scrutiny", "agenda"].filter(
				func(part: String) -> bool: return after[part] != before[part]), []],
	])


func test_rivals_s1d_the_step_is_finished_first() -> String:
	var game := _found(func(seed_value: int) -> Game:
		var made := GameFixtures.game("V", {"season": 8, "plan": [4, 0, 0], "seed": seed_value})
		made.end_actions()
		return made,
		func(made: Game) -> bool: return made.view()["rivals"][0]["finished"])
	var lines := Fixtures.entries(game._state)
	return _compare([
		["finished", lines.has("agenda_finished verum rival:verum"), true],
		["scheme after it", lines.find("roll vendex scheme:vendex")
				> lines.find("agenda_finished verum rival:verum"), true],
		["ending is last", lines.find("ending ending:time_up_rival"), lines.size() - 1],
	])


# --- Helpers ---

## Canto ready, with the last roll a success.
func _completed(changes: Dictionary) -> Game:
	return _found(func(seed_value: int) -> Game:
		var made := GameFixtures.game("F",
				changes.merged(CANTO_READY).merged({"seed": seed_value}))
		made.act("further_agenda", "", 3)
		return made,
		func(made: Game) -> bool: return made.view()["ending"] != "")


func _end_the_last_season(changes: Dictionary) -> Game:
	var game := GameFixtures.game("F", changes.merged(LAST_ACTIONS))
	game.end_actions()
	return game


## The actions ended with the first rival at 4, and whether their roll is a success.
func _rival_finishes(changes: Dictionary, success: bool) -> Game:
	return _found(func(seed_value: int) -> Game:
		return _end_the_last_season(changes.merged({"plan": [4, 0, 0], "seed": seed_value})),
		func(made: Game) -> bool: return made.view()["rivals"][0]["finished"] == success)


## E1f: Income, and then a tribunal without a sway.
func _expelled(changes: Dictionary) -> Game:
	var state := Fixtures.state("F", changes.merged({"scrutiny": 5, "regard": [-1, -1, -1]}))
	Income.run(state)
	Season.run_on(state)
	var game := Game.from_state(state)
	game.call_vote()
	return game


## What `make` gives for the first seed for which `wanted` is true of it, or null.
func _found(make: Callable, wanted: Callable) -> Game:
	var found: Array[Game] = [null]
	Fixtures.seed_where(func(seed_value: int) -> bool:
		var made: Game = make.call(seed_value)
		if wanted.call(made):
			found[0] = made
		return found[0] != null)
	return found[0]


func _ending(game: Game) -> Array:
	var view := game.view()
	return [view["ending"], view["ending_season"], view["ending_step"]]


func _last(game: Game) -> Array:
	var entry: Dictionary = game.view()["log"][-1]
	return [entry["kind"], entry["who"], entry["why"]]


## Each row is [what, found, expected].
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: expected %s, got %s" % [row[0], row[2], row[1]]
	return ""

extends RefCounted
## The run of 500 games for each player and Agenda, and the tests of the run itself: H5
## and H5a to H5c of hub/specs/agendas.md. The run is in tests/players/full_run.gd.
##
## How often a player succeeds is printed for the owner to read, and no value fails.

## For each of the two players and four Agendas: 4,000 in all. Not to be lowered.
const GAMES := 500
## For the tests of the run itself.
const FEW := 5


func test_h5a_twice_the_same_lines() -> String:
	var first := FullRun.new(FEW)
	var again := FullRun.new(FEW)
	var failures := [first.play(), again.play()]
	return _compare([
		["H5a failures", failures, ["", ""]],
		["H5a heading and lines", first.lines.size(), 1 + 8],
		["H5a twice", again.lines, first.lines],
		["H5a the order", first.lines.slice(1).map(func(line: String) -> Array:
				return Array(line.split(" ", false)).slice(0, 3)), [
			["sensible", "canto_magica", "5"], ["sensible", "forbidden_arts", "5"],
			["sensible", "imperium", "5"], ["sensible", "grand_councilor", "5"],
			["random", "canto_magica", "5"], ["random", "forbidden_arts", "5"],
			["random", "imperium", "5"], ["random", "grand_councilor", "5"],
		]],
	])


func test_h5b_a_player_that_dances() -> String:
	var run := FullRun.new(FEW)
	run.make_player = func(_kind: String, _agenda: String, _seed: int) -> Object: return Dancer.new()
	return _names("H5b", run.play(), ["sensible", "canto_magica", "seed ", "season 0", "step setup",
			"dance", "no such command"])


func test_h5b_a_command_that_is_refused() -> String:
	var run := FullRun.new(FEW)
	run.make_player = func(_kind: String, _agenda: String, _seed: int) -> Object:
		return Dancer.new("act", ["dance", "", 0])
	return _names("H5b", run.play(), ["seed ", "act", "dance", "refused: wrong_step"])


func test_h5c_scrutiny_of_7() -> String:
	return _names("H5c", _disturbed(func(game: Game, commands: int, _again: bool) -> void:
			if commands == 1:
				game._state.scrutiny.value = 7),
			["sensible", "canto_magica", "seed ", "season 0", "step setup", "choose_origin",
			"Scrutiny is 7, outside 0 to 6"])


func test_h5_a_game_that_does_not_end() -> String:
	# The actions never run out, and there is always a reason to gather.
	return _names("300 commands", _disturbed(func(game: Game, _commands: int, _again: bool) -> void:
			if game._state.step == "actions":
				game._state.actions_left = 3
				game._state.influence = 0
				game._state.wizard.aether = 0),
			["sensible", "canto_magica", "seed ", "season 1", "step actions", "act",
			"not over after 300 commands"])


func test_h5_steps_that_fall() -> String:
	return _names("steps", _disturbed(func(game: Game, _commands: int, _again: bool) -> void:
			if game._state.step == "stance" and game._state.agenda.steps > 0:
				game._state.agenda.steps -= 1),
			["sensible", "canto_magica", "seed ", "season ", "step actions", "act",
			"steps done fell from 1 to 0"])


func test_h5_another_end_the_second_time() -> String:
	return _names("repeated", _disturbed(func(game: Game, _commands: int, again: bool) -> void:
			if again and game._state.ending != "":
				game._state.wizard.name = "Another"),
			["sensible", "canto_magica", "seed ", "season ", "step ", "last command ",
			"another end the second time"])


## Each of the other limits, broken once the wizard is made or, where it needs one, once
## the Agendas are dealt.
func test_h5_every_other_limit() -> String:
	var breaks := {
		"aether is 11": func(state: GameState) -> void: state.wizard.aether = 11,
		"busy Apprenti of": func(state: GameState) -> void: state.wizard.busy = 9,
		"Regard of vendex is -4": func(state: GameState) -> void: state.rivals.records[1]["regard"] = -4,
		"the plan of verum is 6": func(state: GameState) -> void: state.rivals.records[0]["plan"] = 6,
		"Influence of rutilis in kem is 11": func(state: GameState) -> void:
			state.arenas.influence["kem"]["rutilis"] = 11,
		"unused Influence is -1": func(state: GameState) -> void: state.influence = -1,
		"actions left are -1": func(state: GameState) -> void: state.actions_left = -1,
		"steps done rose by 2": func(state: GameState) -> void: state.agenda.steps = 2,
		"the offer is": func(state: GameState) -> void: state.agenda.offered.resize(1),
		"the Agendas are dealt": func(state: GameState) -> void:
			state.rivals.records[0]["agenda"] = state.agenda.id,
		"without its foundation": func(state: GameState) -> void:
			state.change_scrutiny(0, "")
			state.spend_action(1, "action:further_agenda"),
	}
	for expected: String in breaks:
		var failure := _disturbed(func(game: Game, _commands: int, _again: bool) -> void:
				if game._state.season == 1:
					breaks[expected].call(game._state))
		var problem := _names(expected, failure, ["seed ", "choose_agenda", expected])
		if problem != "":
			return problem
	return _names("twice in a season", _disturbed(
			func(game: Game, _commands: int, _again: bool) -> void:
				if game._state.done_this_season.has("further_agenda"):
					game._state.change_influence(1, "")
					game._state.actions_left += 1
					game._state.spend_action(1, "action:further_agenda")),
			["seed ", "further_agenda", "advanced twice in one season"])


## It writes one script error to the error output, which is the one asked for.
func test_h5_a_script_error() -> String:
	var run := FullRun.new(1)
	run.disturb = func(game: Game, commands: int, _again: bool) -> void:
		if commands == 2:
			game._state.data.names["no such id"]["name"] = ""
	return _names("script error", run.play(), ["sensible", "canto_magica", "seed ", "season 0",
			"step setup", "choose", "error in "])


func test_h5_too_few_seeds() -> String:
	var run := FullRun.new(FEW)
	run.last_seed = 4
	return _names("seeds", run.play(), ["canto_magica", "games found in 4 seeds"])


## The run itself.
func test_h5_full_games() -> String:
	var run := FullRun.new(GAMES)
	run.printing = true
	return run.play()


# --- Helpers ---

## The failure of a small run in which something is changed after the commands.
func _disturbed(disturb: Callable) -> String:
	var run := FullRun.new(FEW)
	run.disturb = disturb
	return run.play()


func _names(what: String, failure: String, words: Array) -> String:
	for word: String in words:
		if not failure.contains(word):
			return "%s: no '%s' in the failure '%s'" % [what, word, failure]
	return ""


func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: expected %s, got %s" % [row[0], row[2], row[1]]
	return ""


## A player that always sends the same command.
class Dancer:
	extends RefCounted

	var _wanted: Dictionary

	func _init(command: String = "dance", args: Array = []) -> void:
		_wanted = {"command": command, "args": args}

	func answer(_seen: Dictionary) -> Dictionary:
		return _wanted

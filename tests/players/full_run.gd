class_name FullRun
extends RefCounted
## The run of many full games (H5 in hub/specs/agendas.md): each player plays the same
## number of games with each Agenda, every limit is checked after every command, and one
## line is given for each player and Agenda.
##
##   var run := FullRun.new(500)
##   var failure := run.play()    # "" if nothing was wrong
##   run.lines                    # the heading and the eight lines
##
## Games do not depend on each other, so they are played in several threads. What comes
## out does not depend on the threads: each result goes to the place of its game, and of
## several failures the first in the order of the games is given.

const SENSIBLE := "sensible"
const RANDOM := "random"
const PLAYERS: Array[String] = [SENSIBLE, RANDOM]
const AGENDAS: Array[String] = ["canto_magica", "forbidden_arts", "imperium", "grand_councilor"]
const ENDINGS: Array[String] = ["agenda_completed", "time_up_seated", "time_up_rival", "expelled"]

const LAST_SEED := 3000
## Added to the seed of the game for the generator of the random player.
const RANDOM_SEED := 1000000
const MOST_COMMANDS := 300
## So many games of each set are played twice.
const REPEATED := 10
const MOST_THREADS := 8

const HEADING := ("player    agenda           games  completed  seated  rival   expelled  season  steps"
		+ "  rivals done  seeds")
const LINE := "%-9s %-15s %6d %9.1f%% %6.1f%% %5.1f%% %9.1f%% %7s %6.1f %12.1f  %d-%d"

# --- The limits of H5, written out so that a wrong number in Balance is found ---

const BACKGROUND_MAX := 10
const SCRUTINY_MAX := 6
const REGARD_MAX := 3
const ARENA_MAX := 10
const PLAN_MAX := 5
const STEPS := {"canto_magica": 4, "forbidden_arts": 4, "imperium": 4, "grand_councilor": 4}
const ADVANCE := "further_agenda"

## For tests of the run itself. Given the player's name, the Agenda and the seed, it makes
## the player.
var make_player: Callable = _make_player
## For tests of the run itself. Called after each command, before the limits are checked,
## with the game, how many commands there were and whether it is played a second time.
var disturb: Callable = Callable()
var last_seed: int = LAST_SEED
## Whether each line is also printed as soon as it is known.
var printing: bool = false
var lines: Array[String] = []

var _games: int
var _data: GameData
var _errors := Errors.new()

# The set that is being played. Each thread writes only the result of its own game.
var _kind: String
var _agenda: String
var _seeds: Array[int] = []
var _results: Array[Dictionary] = []
var _lock := Mutex.new()
## The first game of the set that failed so far. Later ones need not be played.
var _failed: int = 0


func _init(games: int) -> void:
	_games = games


func play() -> String:
	_data = Fixtures.data()
	lines = []
	OS.add_logger(_errors)
	var failure := _play_all()
	OS.remove_logger(_errors)
	return failure


static func threads() -> int:
	return clampi(OS.get_processor_count(), 1, MOST_THREADS)


func _play_all() -> String:
	var seeds := _find_seeds()
	var errors := _errors.take()
	if errors != "":
		return "while looking for seeds: " + errors
	for agenda in AGENDAS:
		if seeds[agenda].size() < _games:
			return "%s: only %d games found in %d seeds" % [agenda, seeds[agenda].size(), last_seed]
	_tell(HEADING)
	for kind in PLAYERS:
		for agenda in AGENDAS:
			_kind = kind
			_agenda = agenda
			_seeds.assign(seeds[agenda])
			var failure := _play_set()
			if failure != "":
				return failure
			_tell(_line())
	return ""


## The first seeds at which each Agenda is offered. The offer depends on nothing else, and
## comes after the wizard is made.
func _find_seeds() -> Dictionary:
	var found := {}
	for agenda in AGENDAS:
		found[agenda] = []
	var maker := SensiblePlayer.new("")
	for seed_value in range(1, last_seed + 1):
		if found.values().all(func(seeds: Array) -> bool: return seeds.size() == _games):
			break
		var game := Game.start(_data, _rng(seed_value))
		var seen := Sight.of(game)
		while seen.get("decision", Sight.AGENDA) != Sight.AGENDA:
			var wanted := maker.answer(seen)
			game.callv(wanted["command"], wanted["args"])
			seen = Sight.of(game)
		for agenda: String in game._state.agenda.offered:
			if found[agenda].size() < _games:
				found[agenda].append(seed_value)
	return found


func _play_set() -> String:
	_results.clear()
	_results.resize(_games)
	_failed = _games
	var task := WorkerThreadPool.add_group_task(_play_one, _games, threads(), true)
	WorkerThreadPool.wait_for_group_task_completion(task)
	return "" if _failed == _games else _results[_failed]["failure"]


func _play_one(index: int) -> void:
	_lock.lock()
	var needed := index < _failed
	_lock.unlock()
	if not needed:
		return
	var result := _result_of(index)
	_results[index] = result
	if result["failure"] != "":
		_lock.lock()
		_failed = mini(_failed, index)
		_lock.unlock()


## One game, and for the first ones the same game again: {failure, ending, season, steps,
## rivals}.
func _result_of(index: int) -> Dictionary:
	var seed_value := _seeds[index]
	# Where the game is, as it was when the last command was given.
	var at := {"season": 0, "step": "setup", "command": "none"}
	var repeated := index < REPEATED
	var played := _play(seed_value, repeated, false, at)
	var problem := _problem_of(played)
	if problem == "" and repeated:
		var again := _play(seed_value, true, true, at)
		problem = _problem_of(again)
		if problem == "" and again["snapshot"] != played["snapshot"]:
			problem = "another end the second time"
	if problem != "":
		return {"failure": "%s, %s, seed %d, season %d, step %s, last command %s: %s" % [
				_kind, _agenda, seed_value, at["season"], at["step"], at["command"], problem]}
	played.erase("snapshot")
	played["failure"] = ""
	return played


## A script error ends the function it is in, so a game can also come back empty.
func _problem_of(played: Dictionary) -> String:
	var errors := _errors.take()
	return errors if errors != "" else played.get("problem", "the game was broken off")


## A game from the name to its ending. `problem` is "" if nothing was wrong.
func _play(seed_value: int, with_snapshot: bool, again: bool, at: Dictionary) -> Dictionary:
	var game := Game.start(_data, _rng(seed_value))
	var state := game._state
	var player: Object = make_player.call(_kind, _agenda, seed_value)
	var limits := Limits.new(state)
	var commands := 0
	var seen := Sight.of(game)
	while not seen.is_empty():
		if commands == MOST_COMMANDS:
			return {"problem": "not over after %d commands" % MOST_COMMANDS}
		var wanted: Dictionary = player.answer(seen)
		at["season"] = state.season
		at["step"] = state.step
		at["command"] = "%s%s" % [wanted.get("command", ""), wanted.get("args", [])]
		if wanted.get("command", "") not in Game.COMMANDS:
			return {"problem": "there is no such command"}
		limits.before(wanted)
		var answer: Dictionary = game.callv(wanted["command"], wanted["args"])
		if not answer["ok"]:
			return {"problem": "refused: " + answer["reason"]}
		commands += 1
		if disturb.is_valid():
			disturb.call(game, commands, again)
		var problem := limits.broken()
		if problem == "":
			problem = _errors.take()
		if problem != "":
			return {"problem": problem}
		seen = Sight.of(game)
	if state.ending not in ENDINGS:
		return {"problem": "the ending is '%s'" % state.ending}
	if state.agenda.id != _agenda:
		return {"problem": "the Agenda was %s" % state.agenda.id}
	return {
		"problem": "",
		"ending": state.ending,
		"season": state.ending_season,
		"steps": state.agenda.steps,
		"rivals": state.rivals.records.filter(
				func(record: Dictionary) -> bool: return record["finished"]).size(),
		"snapshot": game.snapshot() if with_snapshot else {},
	}


func _make_player(kind: String, agenda: String, seed_value: int) -> Object:
	if kind == SENSIBLE:
		return SensiblePlayer.new(agenda)
	return RandomPlayer.new(agenda, _rng(seed_value + RANDOM_SEED))


static func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


# --- The lines ---

func _tell(line: String) -> void:
	lines.append(line)
	if printing:
		print(line)


func _line() -> String:
	var with_ending := {}
	for ending in ENDINGS:
		with_ending[ending] = 0
	var seasons := 0
	var steps := 0
	var rivals := 0
	for result in _results:
		with_ending[result["ending"]] += 1
		steps += result["steps"]
		rivals += result["rivals"]
		if result["ending"] == "agenda_completed":
			seasons += result["season"]
	var games := float(_games)
	var shares := ENDINGS.map(
			func(ending: String) -> float: return 100.0 * with_ending[ending] / games)
	var completed: int = with_ending["agenda_completed"]
	var season := "-" if completed == 0 else "%.1f" % (float(seasons) / completed)
	return LINE % ([_kind, _agenda, _games] + shares
			+ [season, steps / games, rivals / games, _seeds[0], _seeds[-1]])


## The limits that hold after any command of one game. They are read from the state.
class Limits:
	extends RefCounted

	var _state: GameState
	var _steps: int = 0
	var _season: int = 0
	## How far the log has been read.
	var _logged: int = 0
	var _founded: bool = false
	## By season.
	var _risen := {}
	var _advances := {}

	func _init(state: GameState) -> void:
		_state = state

	## Notes what the command may change.
	func before(wanted: Dictionary) -> void:
		_season = _state.season
		_founded = wanted["command"] == "act" and wanted["args"][0] == ADVANCE and _has_foundation()

	## What is wrong after the command, or "".
	func broken() -> String:
		for problem: String in [_numbers(), _rivals_and_arenas(), _deal(), _advance()]:
			if problem != "":
				return problem
		return ""

	func _numbers() -> String:
		if _state.influence < 0 or _state.actions_left < 0:
			return "unused Influence is %d and actions left are %d, below 0" % [
					_state.influence, _state.actions_left]
		if _state.scrutiny.value < 0 or _state.scrutiny.value > SCRUTINY_MAX:
			return "Scrutiny is %d, outside 0 to %d" % [_state.scrutiny.value, SCRUTINY_MAX]
		var wizard := _state.wizard
		if wizard == null:
			return ""
		for id in Wizard.BACKGROUNDS:
			if wizard.held(id) < 0 or wizard.held(id) > BACKGROUND_MAX:
				return "%s is %d, outside 0 to %d" % [id, wizard.held(id), BACKGROUND_MAX]
		if wizard.busy < 0 or wizard.busy > wizard.apprenti:
			return "%d busy Apprenti of %d" % [wizard.busy, wizard.apprenti]
		return ""

	func _rivals_and_arenas() -> String:
		for record in _state.rivals.records:
			if absi(record["regard"]) > REGARD_MAX:
				return "Regard of %s is %d, outside -%d to %d" % [
						record["id"], record["regard"], REGARD_MAX, REGARD_MAX]
			if record["plan"] < 0 or record["plan"] > PLAN_MAX:
				return "the plan of %s is %d, outside 0 to %d" % [record["id"], record["plan"], PLAN_MAX]
		for arena: String in _state.arenas.influence:
			var numbers: Dictionary = _state.arenas.influence[arena]
			for magus: String in numbers:
				if numbers[magus] < 0 or numbers[magus] > ARENA_MAX:
					return "Influence of %s in %s is %d, outside 0 to %d" % [
							magus, arena, numbers[magus], ARENA_MAX]
		return ""

	## The offer, and who has which Agenda.
	func _deal() -> String:
		var offered := _state.agenda.offered
		if offered.is_empty():
			return ""
		var kinds := offered.map(func(id: String) -> String: return _state.data.agenda_kind(id))
		kinds.sort()
		if kinds != ["actuative", "scholarly"]:
			return "the offer is %s" % [offered]
		if _state.agenda.id == "":
			return ""
		var held: Array[String] = [_state.agenda.id]
		for record in _state.rivals.records:
			held.append(record["agenda"])
		for id in AGENDAS:
			if held.count(id) != 1 or held.size() != AGENDAS.size():
				return "the Agendas are dealt as %s" % [held]
		return ""

	func _advance() -> String:
		var steps := _state.agenda.steps
		var rise := steps - _steps
		if rise < 0:
			return "steps done fell from %d to %d" % [_steps, steps]
		_steps = steps
		_risen[_season] = _risen.get(_season, 0) + rise
		if _risen[_season] > 1:
			return "steps done rose by %d in one season" % _risen[_season]
		if steps > STEPS.get(_state.agenda.id, 0):
			return "%d steps done, more than the Agenda has" % steps
		# Read without the copy that public_entries() makes.
		var entries := _state.game_log._public
		while _logged < entries.size():
			var entry := entries[_logged]
			_logged += 1
			# Every advance costs an action, whatever comes of it.
			if entry["why"] != "action:" + ADVANCE or entry.get("what", "") != "actions":
				continue
			if not _founded:
				return "the Agenda was advanced without its foundation"
			_advances[entry["season"]] = _advances.get(entry["season"], 0) + 1
			if _advances[entry["season"]] > 1:
				return "the Agenda was advanced twice in one season"
		return ""

	## The foundations of G3, counted apart from the code of the game.
	func _has_foundation() -> bool:
		var influence := _state.arenas.influence
		match _state.agenda.id:
			"canto_magica":
				var orders := 0
				for order: String in ["indago", "verum", "ars", "vendex", "aedilis", "rutilis"]:
					if order != _state.wizard.order and influence[order]["player"] >= 2:
						orders += 1
				return orders >= 2
			"forbidden_arts":
				return influence["vendex"]["player"] >= 3
			"imperium":
				return ["kem", "roth", "ithgar"].any(
						func(region: String) -> bool: return influence[region]["player"] >= 4)
			"grand_councilor":
				return _state.wizard.prestige >= 4
		return false


## Catches every error while the games are played, a script error as well as one that the
## code reports, and keeps those of each thread apart.
class Errors:
	extends Logger

	var _lock := Mutex.new()
	var _by_thread := {}

	func _log_error(function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, error_type: int, _backtraces: Array[ScriptBacktrace]) -> void:
		if error_type == ERROR_TYPE_WARNING:
			return
		_lock.lock()
		var text := "error in %s (%s:%d): %s" % [
				function, file, line, rationale if rationale != "" else code]
		_by_thread.get_or_add(OS.get_thread_caller_id(), []).append(text)
		_lock.unlock()

	## The first error of this thread since it last asked, or "".
	func take() -> String:
		_lock.lock()
		var texts: Array = _by_thread.get(OS.get_thread_caller_id(), [])
		_by_thread.erase(OS.get_thread_caller_id())
		_lock.unlock()
		return "" if texts.is_empty() else texts[0]

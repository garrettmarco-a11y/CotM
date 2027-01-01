extends RefCounted
## The worked example of hub/specs/season-and-stances.md: one season from start to end and
## the Income after it, through Game. The faces are drawn and need not be those of the
## spec, so each command that draws is given a seed that leads to the same outcomes.

const WholeGames := preload("res://tests/test_whole_games.gd")

const SEASON := 4

const POSITION := {
	"season": SEASON, "step": "income", "stance": "guarded", "order": "ars",
	"potence": 2, "charisma": 4, "foresight": 3,
	"agendas": ["canto_magica", "grand_councilor", "forbidden_arts"],
	"actions": 0, "influence": 0,
	"aether": 9, "allies": 2, "apprenti": 2, "busy": 1, "prestige": 3, "resources": 1,
	"scrutiny": 2, "aether_income": 1, "challenges_drawn": ["device_of_ars"],
	"ars": [4, 1, 0, 0], "kem": [3, 0, 0, 0],
	"verum": [0, 2, 0, 0], "indago": [0, 2, 0, 0],
	"vendex": [0, 0, 2, 1], "aedilis": [0, 0, 2, 0], "koinon": [0, 0, 1, 0],
	"rutilis": [0, 0, 0, 2], "ocelots": [0, 0, 0, 2],
	"regard": [1, -1, 0], "plan": [2, 1, 2],
}

## The column "Before", by the ids of WholeGames.number_id(). Every other number is 0.
const BEFORE := {
	"aether": 9, "allies": 2, "apprenti": 2, "busy": 1, "prestige": 3, "resources": 1,
	"scrutiny": 2, "aether_income": 1, "potence": 2, "charisma": 4, "foresight": 3,
	"ars": 4, "kem": 3,
	"verum verum": 2, "verum indago": 2, "verum ars": 1,
	"vendex vendex": 2, "vendex aedilis": 2, "vendex koinon": 1,
	"rutilis rutilis": 2, "rutilis vendex": 1, "rutilis ocelots": 2,
	"verum regard": 1, "vendex regard": -1,
	"verum plan": 2, "vendex plan": 1, "rutilis plan": 2,
}
## What is bold in each of the next columns. All other numbers stay as they were.
const INCOME := {"actions": 3, "influence": 3, "aether": 10, "busy": 0, "resources": 2}
const COUNCIL := {"apprenti": 3}
const DIPLOMACY := {"actions": 2, "aether": 8, "prestige": 4, "kem": 5}
const DELEGATE := {"busy": 1, "resources": 3}
const ACTIONS := {"actions": 0, "influence": 1, "allies": 4, "roth": 2}
const RIVALS := {
	"influence": 0, "verum indago": 3, "vendex koinon": 2, "rutilis ocelots": 3,
	"verum plan": 3, "rutilis plan": 3,
}
const NEXT_INCOME := {
	"busy": 0, "actions": 2, "influence": 2, "aether": 10, "resources": 5, "scrutiny": 1,
}


func test_worked_season() -> String:
	var rows := []
	var wanted := {}
	# Every number there is, all at 0, so that none is left out.
	for id: String in WholeGames.numbers_of(Fixtures.state("F", POSITION).snapshot()):
		wanted[id] = 0
	wanted.merge(BEFORE, true)
	rows.append(["before", _numbers(Fixtures.state("F", POSITION)), wanted.duplicate()])

	# Each line is a command, what has to come of it, and the numbers that change. The
	# first is no command: Income is run, and the motion is drawn.
	var sent := []
	var game: Game = null
	for line: Array in [
		[[], _drew_apprentices, INCOME],
		[["vote", "for"], _drew_the_granary, COUNCIL],
		[["answer_event", "sealed_granary:0", 1], _rolled_well, DIPLOMACY],
		[["delegate", "resources"], _anything, DELEGATE],
		[["act", "gather_allies", "", 0], _rolled_well, {"actions": 1, "allies": 4}],
		[["act", "invest", "roth:2", 0], _anything, {"actions": 0, "influence": 1, "roth": 2}],
		[["end_actions"], _anything, ACTIONS],
	]:
		game = _add(sent, line[0], line[1])
		if game == null:
			return "%s: no seed" % [line[0]]
		wanted.merge(line[2], true)
		rows.append([WholeGames.where(game, line[0]), _numbers(game._state), wanted.duplicate()])
		if line[0] == ["vote", "for"]:
			rows.append(["the votes", _sides(game), {
				"indago": "abstain", "verum": "for", "ars": "for",
				"vendex": "abstain", "aedilis": "abstain", "rutilis": "against",
			}])
	rows.append(["Stance", [game.view()["step"], game.view()["stance"]], ["stance", "guarded"]])

	# The last command goes on into season 5, so the numbers at the end of season 4 are
	# those before it with the entries of step 7 followed, in both logs.
	game = _add(sent, ["choose_stance", "respite", "resources"], _rivals_as_told)
	if game == null:
		return "step 7: no seed"
	var at_the_end := wanted.duplicate()
	for entry in _entries_at(game, SEASON, "rivals"):
		if entry["kind"] == "change":
			at_the_end[WholeGames.number_id(entry["who"], entry["what"], entry["where"])] = entry["after"]
	wanted.merge(RIVALS, true)
	rows.append(["at the end of the season", at_the_end, wanted.duplicate()])
	rows.append(["the dice against the scheme", _entries_at(game, SEASON, "rivals").filter(
			func(entry: Dictionary) -> bool: return entry["why"] == "scheme:vendex").map(
					func(entry: Dictionary) -> Array: return entry["opponent_parts"]),
			[[{"source": "foresight", "amount": 3}, {"source": "stance:guarded", "amount": 2}]]])

	wanted.merge(NEXT_INCOME, true)
	rows.append(["after the next Income", _numbers(game._state), wanted])
	rows.append(["when", [game.view()["season"], game.view()["step"]], [SEASON + 1, "council"]])
	rows.append(["the Stance in force", [game.view()["stance"], game.view()["gift"],
			game.view()["next_stance"]], ["respite", "resources", ""]])
	rows.append(["the entries of the next Income", _income_lines(game), [
		"stance stance:respite",
		"busy 1 to 0 apprenti_return",
		"actions 0 to 2 stance:respite",
		"influence 0 to 2 stance:respite",
		"aether 8 to 10 stance:respite",
		"resources 3 to 4 stance:respite",
		"scrutiny 2 to 1 stance:respite",
		"resources 4 to 5 arena:kem",
		"aether 10 to 10 aether_income",
	]])
	# The device gives 1 Æther at 10, in both Incomes.
	for season: int in [SEASON, SEASON + 1]:
		var last: Dictionary = _entries_at(game, season, "income")[-1]
		rows.append(["the device in season %d" % season,
				[last["why"], last["due"], last["amount"]], ["aether_income", 1, 0]])
	return WholeGames.located(game, "choose_stance", WholeGames.compare(rows))


# --- Playing with a seed for each command ---

## Adds the command to those sent, with the first seed for which `is_right` is true of the
## game afterwards. Gives that game, or null.
func _add(sent: Array, command: Array, is_right: Callable) -> Game:
	var found: Array[Game] = [null]
	var seed_value := Fixtures.seed_where(func(tried: int) -> bool:
		var game := _played(sent + [[tried, command]])
		if is_right.call(game):
			found[0] = game
		return found[0] != null)
	sent.append([seed_value, command])
	return found[0]


## A fresh game in the position, sent every command, each [seed, [name, arguments...]].
func _played(sent: Array) -> Game:
	var game := GameFixtures.game("F", POSITION)
	for each: Array in sent:
		game._state.rng.seed = each[0]
		var command: Array = each[1]
		if command.is_empty():
			Income.run(game._state)
			Season.run_on(game._state)
			continue
		var answer: Dictionary = game.callv(command[0], command.slice(1))
		if not answer["ok"]:
			push_error("seed %d, season %d, step %s, %s: %s" % [
				each[0], game._state.season, game._state.step, command, answer["reason"]])
	return game


# --- The outcomes ---

func _anything(_game: Game) -> bool:
	return true


func _drew_apprentices(game: Game) -> bool:
	return game._state.council.motion == "apprentices"


func _drew_the_granary(game: Game) -> bool:
	return game._state.challenges.event == "sealed_granary"


## The last roll was a success, without Backlash.
func _rolled_well(game: Game) -> bool:
	var rolls := _of_kind(game._state.game_log.public_entries(), "roll")
	return rolls[-1]["result"]["success"] and not rolls[-1]["result"]["backlash"]


## Each rival's arena and the success or failure of each plan, and the scheme, which fails.
func _rivals_as_told(game: Game) -> bool:
	var entries := _entries_at(game, SEASON, "rivals")
	var invested := {}
	var rolls := {}
	for entry in entries:
		if entry["kind"] == "roll":
			rolls[entry["why"]] = entry["result"]["success"]
		elif entry["what"] == "influence" and entry["who"] != "player":
			invested[entry["who"]] = entry["where"]
	return (invested == {"verum": "indago", "vendex": "koinon", "rutilis": "ocelots"}
			and rolls == {
				"rival:verum": true, "rival:vendex": false, "rival:rutilis": true,
				"scheme:vendex": false,
			})


# --- Reading ---

func _numbers(state: GameState) -> Dictionary:
	return WholeGames.numbers_of(state.snapshot())


## The entries of one step in both logs, the public ones first.
func _entries_at(game: Game, season: int, step: String) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for entry: Dictionary in (game._state.game_log.public_entries()
			+ game._state.game_log.secret_entries()):
		if entry["season"] == season and entry["step"] == step:
			found.append(entry)
	return found


## Those of the Income of season 5, as Fixtures.entries() writes them.
func _income_lines(game: Game) -> Array[String]:
	var lines := Fixtures.entries(game._state)
	var entries := game._state.game_log.public_entries()
	var found: Array[String] = []
	for i in entries.size():
		if entries[i]["season"] == SEASON + 1 and entries[i]["step"] == "income":
			found.append(lines[i])
	return found


## Order to side, in the only vote so far.
func _sides(game: Game) -> Dictionary:
	var sides := {}
	for ballot: Dictionary in _of_kind(game._state.game_log.public_entries(), "vote")[0]["ballots"]:
		sides[ballot["who"]] = ballot["side"]
	return sides


func _of_kind(entries: Array, kind: String) -> Array:
	return entries.filter(func(entry: Dictionary) -> bool: return entry["kind"] == kind)

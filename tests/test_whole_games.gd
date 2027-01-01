extends RefCounted
## Rules that only whole or long games show. L1e of hub/specs/season-and-stances.md; D4c
## of rivals.md; G7k, G8j and G8k of agendas.md; S2a of scrutiny-and-tribunals.md; H1e
## and H13 of challenges.md. The helpers without `_` before their name are also used by
## test_secrets.gd and test_worked_season.gd.

const FindSeed := preload("res://tests/find_seed.gd")
const ChallengeTests := preload("res://tests/test_challenges.gd")

const OK := {"ok": true, "reason": ""}
const R2A_SEED := 12345
const R2A_ORIGIN := "urchin"
const R2A_CHOICES: Array[String] = ["unguarded", "haggle", "examiners"]
const R2A_ORDER := "indago"
const RANDOM_GAMES := 100
## More commands than any game takes.
const ENOUGH := 1000
## How many games are played at a time, at most. With fewer processors it is one for each.
const THREADS := 8
## Added to the seed of a game for the generator that picks its commands, so that the
## two do not draw alike.
const PICKER_SEED := 1000000

## S2 of scrutiny-and-tribunals.md: every cause of a change to Scrutiny.
const SCRUTINY_CAUSES: Array[String] = [
	"backlash", "tribunal",
	"scheme:verum", "scheme:vendex", "scheme:rutilis",
	"motion:inquiry", "motion:vault",
	"action:further_agenda", "action:lie_low",
	"stance:respite", "arena:ithgar",
	"challenge:ithgar_restrictions", "challenge:device_of_ars", "challenge:sealed_granary",
	"challenge:legions_unpaid", "challenge:child_from_lothren", "challenge:vault_of_vendex",
	"challenge:reality_snaps_back",
]

## Agenda, and the choice of its one action.
const ADVANCES := [
	["canto_magica", ""], ["forbidden_arts", ""],
	["imperium", "charisma"], ["imperium", "potence"],
	["grand_councilor", ""],
]
const BY_VOTE := "grand_councilor"

## The one approach of H12 that cannot succeed without boosts.
const HARDEST := "ithgar_restrictions:2"
const HARDEST_BOOSTS := 2

## What S2a and H1e found in the random games. They look at the same ones.
static var _found_in_random_games: Dictionary = {}


# --- Helpers for all three files ---

static func seeded(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


static func send(game: Game, wanted: Dictionary) -> Dictionary:
	return game.callv(wanted["command"], wanted["args"])


## The next command of R2a in season-and-stances.md. {} when the game is over.
static func r2a_command(game: Game) -> Dictionary:
	var setup := game.setup()
	if R2A_ORIGIN in setup["origins"]:
		return {"command": "choose_origin", "args": ["", R2A_ORIGIN]}
	for choice: Dictionary in setup["choices"]:
		if choice["id"] in R2A_CHOICES:
			return {"command": "choose", "args": [choice["id"]]}
	if R2A_ORDER in setup["orders"]:
		return {"command": "choose_order", "args": [R2A_ORDER]}
	return GameFixtures.first_available(game)


## Where a game is, for a message: its seed, season, step and last command.
static func where(game: Game, last: Variant) -> String:
	return "seed %d, season %d, step %s, last command %s" % [
		game._state.rng.seed, game._state.season, game._state.step, last]


## "" for no problem, otherwise the problem with where() before it.
static func located(game: Game, last: Variant, problem: String) -> String:
	return "" if problem == "" else "%s: %s" % [where(game, last), problem]


## Plays to the end. `next` gives the command for a game, {} when it is over. `look` is
## called after every command as look(game, command), and gives "" or what is wrong. The
## answer is "" or that, with where it was.
static func play_out(game: Game, next: Callable, look: Callable) -> String:
	for i in ENOUGH:
		var wanted: Dictionary = next.call(game)
		if wanted.is_empty():
			return ""
		var answer := send(game, wanted)
		var problem: String = ("refused with " + str(answer["reason"]) if not answer["ok"]
				else look.call(game, wanted))
		if problem != "":
			return located(game, wanted, problem)
	return located(game, "the %dth" % ENOUGH, "no ending")


## What play(0), play(1) and so on give, in that order. Several run at a time, each in a
## thread of its own, so `play` changes nothing that another may read: one game is made,
## played and let go within it. The data is shared, since no game changes it.
static func in_parallel(count: int, play: Callable) -> Array:
	# Loaded before any thread can ask for it.
	Fixtures.data()
	var given := []
	given.resize(count)
	var lock := Mutex.new()
	var task := WorkerThreadPool.add_group_task(func(index: int) -> void:
		var result: Variant = play.call(index)
		lock.lock()
		given[index] = result
		lock.unlock(), count, THREADS, true)
	WorkerThreadPool.wait_for_group_task_completion(task)
	return given


## Every number of L1 in a snapshot, by number_id(). Those of the wizard are left out
## before it is made.
static func numbers_of(snapshot: Dictionary) -> Dictionary:
	var numbers := {
		number_id("player", "actions"): snapshot["actions_left"],
		number_id("player", "influence"): snapshot["influence"],
		number_id("player", "scrutiny"): snapshot["scrutiny"]["value"],
		number_id("player", "agenda_steps"): snapshot["agenda"]["steps"],
		number_id("player", "aether_income"): snapshot["challenges"]["aether_income"],
	}
	if not snapshot["wizard"].is_empty():
		for id: String in Wizard.TRAITS + Wizard.BACKGROUNDS + ["busy"]:
			numbers[number_id("player", id)] = snapshot["wizard"][id]
	for arena: String in snapshot["arenas"]["influence"]:
		for who: String in snapshot["arenas"]["influence"][arena]:
			numbers[number_id(who, "influence", arena)] = snapshot["arenas"]["influence"][arena][who]
	for rival: Dictionary in snapshot["rivals"]:
		for field: String in ["regard", "evidence", "plan"]:
			numbers[number_id(rival["id"], field)] = rival[field]
	return numbers


## "aether" and "kem" are the player's; "verum plan" and "verum indago" are a rival's.
## Unused Influence is "influence".
static func number_id(who: String, what: String, where: String = "") -> String:
	var name := where if where != "" else what
	return name if who == "player" else "%s %s" % [who, name]


## The numbers that differ, as they are afterwards.
static func changed(before: Dictionary, after: Dictionary) -> Dictionary:
	var found := {}
	for id: String in after:
		if after[id] != before.get(id):
			found[id] = after[id]
	return found


## Each row is [what, found, expected].
static func compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: expected %s, got %s" % [row[0], row[2], row[1]]
	return ""


# --- season-and-stances.md ---

func test_season_l1e_every_number_follows_its_entries() -> String:
	return play_out(Game.start(Fixtures.data(), seeded(R2A_SEED)), r2a_command,
			func(game: Game, _wanted: Dictionary) -> String:
				return _follow_the_entries(game) if game._state.ending != "" else "")


func _follow_the_entries(game: Game) -> String:
	var numbers := _at_the_start()
	var snapshot := game.snapshot()
	var entries: Array = (snapshot["log"] + snapshot["secret_log"]).filter(
			func(entry: Dictionary) -> bool: return entry["kind"] == "change")
	for entry: Dictionary in entries:
		var id := number_id(entry["who"], entry["what"], entry["where"])
		if numbers.get(id) != entry["before"]:
			return "%s was %s, but the entry is %s" % [id, numbers.get(id), entry]
		if entry["amount"] != entry["after"] - entry["before"]:
			return "%s: the amount is wrong in %s" % [id, entry]
		numbers[id] = entry["after"]
	return compare([
		["the secret plans moved", snapshot["secret_log"].any(
				func(entry: Dictionary) -> bool: return entry.get("what") == "plan"), true],
		["at the end", numbers, numbers_of(snapshot)],
	])


## The numbers of a new game with the Order of R2a, from the specs: what the wizard and
## the rivals start with has no entries.
func _at_the_start() -> Dictionary:
	var numbers := {
		"actions": 0, "influence": 0, "scrutiny": 0, "agenda_steps": 0, "aether_income": 0,
		"potence": 2, "charisma": 2, "foresight": 2,
		"aether": 3, "allies": 1, "apprenti": 1, "prestige": 2, "resources": 2, "busy": 0,
	}
	for arena in Balance.ARENAS:
		for who: String in Arenas.magi():
			var own := who == arena or (who == "player" and arena == R2A_ORDER)
			numbers[number_id(who, "influence", arena)] = 2 if own else 0
	for rival: Array in [["verum", 1], ["vendex", -1], ["rutilis", 0]]:
		numbers[number_id(rival[0], "regard")] = rival[1]
		numbers[number_id(rival[0], "evidence")] = 0
		numbers[number_id(rival[0], "plan")] = 0
	return numbers


# --- rivals.md ---

func test_rivals_d4c_other_names_change_no_rule() -> String:
	var file: Dictionary = JSON.parse_string(
			FileAccess.get_file_as_string("res://assets/data/rivals.json"))
	for rival: Dictionary in file["rivals"]:
		for field: String in ["name", "short_name", "description"]:
			rival[field] = "New %s of %s" % [field, rival["id"]]
	var renamed := Fixtures.data({"rivals": JSON.stringify(file)})
	if not renamed.faults.is_empty():
		return "faults: %s" % [renamed.faults]
	var library := Library.make({
		"names": renamed.names, "origins": renamed.origins, "motions": renamed.motions,
		"rivals": renamed.rivals, "agendas": renamed.agendas,
		"challenges": renamed.challenges, "tribunal": renamed.tribunal,
	})
	var rows := []
	for rival in Balance.RIVALS:
		rows.append([rival, [library.rival_name(rival), library.rival_short(rival),
				library.rival_description(rival)],
				["New name of " + rival, "New short_name of " + rival, "New description of " + rival]])

	var shipped := Game.start(Fixtures.data(), seeded(R2A_SEED))
	var other := Game.start(renamed, seeded(R2A_SEED))
	for i in ENOUGH:
		if shipped.view()["season"] > 1:
			break
		var wanted := r2a_command(shipped)
		rows.append([where(other, "the one before %s" % wanted), r2a_command(other), wanted])
		var answers := [send(other, wanted), send(shipped, wanted)]
		rows.append([where(other, wanted) + ", the answer", answers[0], answers[1]])
		rows.append([where(other, wanted) + ", the same", other.snapshot() == shipped.snapshot(), true])
	rows.append(["season", other.view()["season"], 2])
	return compare(rows)


# --- agendas.md ---

func test_agendas_g7k_the_vote_is_not_voting_together() -> String:
	var game := GameFixtures.game("N", {
		"agenda": BY_VOTE, "steps": 4, "indago": [2, 0, 0, 0], "regard": [2, 0, 0],
	})
	var rows := [["the vote", game.act("further_agenda"), OK]]
	var votes := _of_kind(game, "vote")
	if votes.size() != 1:
		return "expected one vote, got %s" % [votes]
	var verum: Array = votes[0]["ballots"].filter(
			func(ballot: Dictionary) -> bool: return ballot["who"] == "verum")
	rows.append(["the count", [votes[0]["votes_for"], votes[0]["votes_against"], votes[0]["passes"]],
			[3, 0, false]])
	rows.append(["verum voted with the player", verum[0]["side"], "for"])
	for rival: String in ["vendex", "rutilis"]:
		game._state.change_regard(rival, 1, "test")
	rows.append(["end", game.end_actions(), OK])
	rows.append(["stance", game.choose_stance("wary"), OK])
	rows.append(["when", [game.view()["season"], game.view()["step"]], [5, "council"]])
	rows.append(["Regard", game.view()["rivals"].map(
			func(rival: Dictionary) -> int: return rival["regard"]), [2, 1, 1]])
	var problem := compare(rows)
	if problem != "":
		return located(game, "choose_stance", problem)
	var added: Array = game.meeting()["leans"].map(
			func(lean: Dictionary) -> int: return lean["voted_with"])
	return located(game, "choose_stance", compare([["added for voting together", added, [0, 0, 0]]]))


func test_agendas_g8j_each_agenda_is_completed() -> String:
	for advance: Array in ADVANCES:
		var game := _culminated(advance, {"regard": [2, 0, 2]}, func(tried: Game) -> bool:
			return tried._state.agenda.completed)
		if game == null:
			return "%s: no seed" % [advance]
		var view := game.view()
		var problem := compare([
			["ending", [view["ending"], view["ending_season"], view["ending_step"]],
					["agenda_completed", 5, "actions"]],
			["Agenda", [view["agenda"]["id"], view["agenda"]["completed"], view["agenda"]["steps"]],
					[advance[0], true, _steps_of(advance[0])]],
			["the log ends with", view["log"].slice(-2).map(
					func(entry: Dictionary) -> String: return entry["kind"]),
					["agenda_completed", "ending"]],
		])
		if problem != "":
			return located(game, advance, problem)
	return ""


func test_agendas_g8k_each_agenda_fails_at_the_end() -> String:
	var changes := {"regard": [1, 0, 0], "motions_drawn": ["honour"]}
	for advance: Array in ADVANCES:
		var magic: bool = advance[0] in ["canto_magica", "forbidden_arts"]
		for backlash: bool in ([false, true] if magic else [false]):
			# Without a roll the log has only that of the last step, which was a success.
			var game := _culminated(advance, changes, func(tried: Game) -> bool:
				var last: Dictionary = _of_kind(tried, "roll")[-1]["result"]
				return advance[0] == BY_VOTE or (
						not last["success"] and last["backlash"] == backlash))
			if game == null:
				return "%s, Backlash %s: no seed" % [advance, backlash]
			var view := game.view()
			var costs: Array = Fixtures.entries(game._state, game.log_from()).filter(
					func(line: String) -> bool:
						return line.begins_with("scrutiny") or line.begins_with("prestige"))
			var scrutiny: int = view["scrutiny"]["value"]
			var prestige: int = view["wizard"]["prestige"]
			var wanted: Array[String] = []
			if advance[0] == BY_VOTE:
				wanted.append("prestige %d to %d action:further_agenda" % [prestige + 1, prestige])
			else:
				if backlash:
					wanted.append("scrutiny %d to %d backlash" % [scrutiny - 2, scrutiny - 1])
				wanted.append("scrutiny %d to %d action:further_agenda" % [scrutiny - 1, scrutiny])
			var problem := compare([
				["ending", view["ending"], ""],
				["when", [view["season"], view["step"], view["actions_left"]], [5, "actions", 2]],
				["Agenda", [view["agenda"]["id"], view["agenda"]["completed"], view["agenda"]["steps"]],
						[advance[0], false, _steps_of(advance[0])]],
				["what it cost", costs, wanted],
			])
			if problem != "":
				return located(game, advance, problem)
	return ""


## From N with a foundation and one step left: the step, a success, in season 4, and the
## culmination in season 5. The first seed for which the step succeeds and `wanted` is
## true of the game afterwards, or null.
func _culminated(advance: Array, changes: Dictionary, wanted: Callable) -> Game:
	var found: Array[Game] = [null]
	Fixtures.seed_where(func(seed_value: int) -> bool:
		var all := {
			"agenda": advance[0], "foundation": true, "steps": _steps_of(advance[0]) - 1,
			"seed": seed_value,
		}
		if advance[0] == BY_VOTE:
			all.merge({"indago": [2, 0, 0, 0], "aedilis": [2, 0, 0, 0]})
		all.merge(changes)
		var game := GameFixtures.game("N", all)
		_must(game, "act", ["further_agenda", advance[1]])
		if game._state.agenda.steps < _steps_of(advance[0]):
			return false
		_must(game, "end_actions")
		_must(game, "choose_stance", ["wary"])
		_must(game, "vote", ["abstain"])
		if game._state.step == "diplomacy":
			_must(game, "decline_event")
		_must(game, "skip_delegate")
		_must(game, "act", ["further_agenda", advance[1], 0 if advance[0] == BY_VOTE else 3])
		if wanted.call(game):
			found[0] = game
		return found[0] != null)
	return found[0]


func _steps_of(agenda: String) -> int:
	return Balance.AGENDAS[agenda]["steps"]


func _must(game: Game, command: String, args: Array = []) -> void:
	var answer: Dictionary = game.callv(command, args)
	if not answer["ok"]:
		push_error("season %d, step %s, %s %s: %s" % [
			game._state.season, game._state.step, command, args, answer["reason"]])


func _of_kind(game: Game, kind: String) -> Array:
	return game.view()["log"].filter(func(entry: Dictionary) -> bool: return entry["kind"] == kind)


# --- scrutiny-and-tribunals.md and challenges.md: 100 games at random ---

func test_scrutiny_s2a_limits_and_causes() -> String:
	var found := _random_games()
	return compare([
		["what is wrong", found["scrutiny"], ""],
		["games", found["games"], RANDOM_GAMES],
		# The limits and both ways to change are met, or the games would show little.
		["lowest and highest", [found["lowest"], found["highest"]], [0, 6]],
		["never the cause", ["backlash", "tribunal", "scheme:vendex", "action:lie_low"].filter(
				func(why: String) -> bool: return not found["causes"].has(why)), []],
	])


func test_challenges_h1e_one_new_challenge_each_season() -> String:
	var found := _random_games()
	return compare([
		["what is wrong", found["challenges"], ""],
		["games", found["games"], RANDOM_GAMES],
	])


## Plays the games once. `scrutiny` and `challenges` have the first thing wrong, or "".
static func _random_games() -> Dictionary:
	if not _found_in_random_games.is_empty():
		return _found_in_random_games
	var all := {
		"games": 0, "scrutiny": "", "challenges": "", "lowest": 6, "highest": 0, "causes": {},
	}
	for found: Dictionary in in_parallel(RANDOM_GAMES, _random_game):
		for field: String in ["scrutiny", "challenges"]:
			if all[field] == "":
				all[field] = found[field]
		all["games"] += 1
		all["lowest"] = mini(all["lowest"], found["lowest"])
		all["highest"] = maxi(all["highest"], found["highest"])
		all["causes"].merge(found["causes"])
	_found_in_random_games = all
	return all


static func _random_game(index: int) -> Dictionary:
	var found := {"scrutiny": "", "challenges": "", "lowest": 6, "highest": 0, "causes": {}}
	var seed_value := index + 1
	var game := Game.start(Fixtures.data(), seeded(seed_value))
	var picker := seeded(PICKER_SEED + seed_value)
	var problem := play_out(game,
			func(played: Game) -> Dictionary: return GameFixtures.random_command(played, picker),
			func(played: Game, wanted: Dictionary) -> String:
				if played._state.ending != "":
					found["challenges"] = located(played, wanted, _look_at_draws(played))
				return _look_at_scrutiny(played, found))
	if problem != "":
		found["scrutiny"] = problem
		if found["challenges"] == "":
			found["challenges"] = problem
	return found


static func _look_at_scrutiny(game: Game, found: Dictionary) -> String:
	var value: int = game._state.scrutiny.value
	if value < 0 or value > 6:
		return "Scrutiny is %d" % value
	found["lowest"] = mini(found["lowest"], value)
	found["highest"] = maxi(found["highest"], value)
	for entry: Dictionary in game.view()["log"].slice(game.log_from()):
		if entry.get("what") != "scrutiny":
			continue
		if entry["before"] < 0 or entry["before"] > 6 or entry["after"] < 0 or entry["after"] > 6:
			return "outside the limits: %s" % entry
		if entry["why"] not in SCRUTINY_CAUSES:
			return "no spec gives this cause: %s" % entry
		found["causes"][entry["why"]] = true
	return ""


## H1e, for a game that is over. Every season reached step 3, but for one in which the
## player was expelled.
static func _look_at_draws(game: Game) -> String:
	var view := game.view()
	var drawn := []
	var seasons := []
	for entry: Dictionary in view["log"]:
		if entry["kind"] == "challenge_drawn":
			if entry["challenge"] in drawn:
				return "%s is drawn twice" % entry["challenge"]
			drawn.append(entry["challenge"])
			seasons.append(entry["season"])
	var last: int = view["ending_season"] - (1 if view["ending"] == "expelled" else 0)
	return compare([
		["seasons with a challenge", seasons, range(1, last + 1)],
		["the state has", view["challenges"]["drawn"], drawn],
	])


# --- challenges.md: every approach ---

func test_challenges_h13_every_approach_both_ways() -> String:
	var approaches := 0
	var resolved := 0
	for challenge: Dictionary in Fixtures.data().challenges:
		for number: int in challenge["approaches"].size():
			if challenge["approaches"][number]["trait"] == "none":
				continue
			approaches += 1
			var choice := "%s:%d" % [challenge["id"], number]
			for success: bool in [true, false]:
				var problem := _resolve(challenge, choice, success)
				if problem != "":
					return "%s, success %s: %s" % [choice, success, problem]
				resolved += 1
	return compare([["approaches with a roll", approaches, 26], ["resolutions", resolved, 52]])


## One approach on fixture K through Game, compared with its row in "Every approach, both
## ways". The rows are those that H12 uses.
func _resolve(challenge: Dictionary, choice: String, success: bool) -> String:
	var is_event: bool = challenge["kind"] == "event"
	var changes := {"event": challenge["id"]} if is_event else {"table": [challenge["id"]]}
	var boosts := HARDEST_BOOSTS if choice == HARDEST else 0
	var shown := GameFixtures.game("K", changes)
	var offered: Dictionary = shown.event() if is_event else shown.table()[0]
	var entry: Dictionary = offered["entries"].filter(
			func(each: Dictionary) -> bool: return each["choice"] == choice)[0]
	# The roll is the first thing drawn.
	var seed_value: int = FindSeed.find(
			entry["preview"], boosts, {"success": success, "backlash": false})
	if seed_value == 0:
		return "no seed"
	changes["seed"] = seed_value
	var game := GameFixtures.game("K", changes)
	var before := numbers_of(game.snapshot())
	var answer := (game.answer_event(choice, boosts) if is_event
			else game.act("take_opportunity", choice, boosts))

	var wanted := {"actions": 2}
	var row: Dictionary = ChallengeTests.WORKED[choice][2 if success else 3]
	for id: String in row:
		wanted["vendex " + id if id in ["regard", "evidence"] else id] = row[id]
	var view := game.view()
	var rolls := _of_kind(game, "roll")
	return located(game, choice, compare([
		["the answer", answer, OK],
		["changed", changed(before, numbers_of(game.snapshot())), wanted],
		["rolls", rolls.map(func(each: Dictionary) -> bool: return each["result"]["success"]), [success]],
		["step", view["step"], "delegate" if is_event else "actions"],
		["gone", [view["challenges"]["event"], view["challenges"]["table"]], ["", []]],
	]))

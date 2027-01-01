class_name Fixtures
extends RefCounted
## Puts a game in a stated position, for tests. The names, the fixtures and the keys
## of `changes` are those of section 10.4 of hub/specs/rules-code.md.

const LAST_SEED := 10000
const RNG_SEED := 1
const START_INFLUENCE := 2
const FINISHED_PLAN := 5
const ACTIONS_AFTER_INCOME := 3
const SEASONS_LEFT := 3

## What every fixture has unless it says otherwise. The keys are those of `changes`.
const COMMON := {
	"season": 2, "step": "actions", "stance": "wary", "gift": "",
	"next_stance": "", "next_gift": "", "done": [], "actions": 3, "influence": 3,
	"order": "ars", "potence": 3, "charisma": 3, "foresight": 3,
	"aether": 3, "allies": 2, "apprenti": 1, "prestige": 2, "resources": 2, "busy": 0,
	"scrutiny": 2, "survived": 0, "sitting": false,
	"regard": [1, -1, 0], "evidence": [0, 0, 0], "known": [0, 0, 0], "plan": [0, 0, 0],
	"finished": [false, false, false], "steps": 0,
	"motions_drawn": [], "motion": "", "target": "", "voted_with": [],
	"challenges_drawn": [], "event": "", "table": [], "aether_income": 0,
	"seed": RNG_SEED, "foundation": false,
}

## What each fixture has that COMMON does not.
const NAMED := {
	"F": {"step": "income", "allies": 1, "actions": 0, "influence": 0},
	"G": {},
	"C": {"step": "council", "aether": 4, "allies": 1},
	"V": {"season": 3},
	"N": {"season": 4, "aether": 5, "allies": 5, "prestige": 4, "resources": 5, "scrutiny": 1},
	"T": {
		"season": 4, "step": "council", "aether": 4, "allies": 1, "scrutiny": 5,
		"motions_drawn": ["honour", "levy", "roads"],
	},
	"K": {},
}
const T_BEFORE_INCOME := {"actions": 0, "influence": 0, "aether": 3}

## The deal of fixture V. Used unless `agenda` or `agendas` is given.
const PLAYER_AGENDA := "imperium"
const TURNED_DOWN := "canto_magica"
const RIVAL_AGENDAS: Array[String] = ["canto_magica", "grand_councilor", "forbidden_arts"]

## Agenda to what the player has in arenas, in "N with a foundation".
const FOUNDATIONS := {
	"canto_magica": {"indago": 2, "verum": 2},
	"forbidden_arts": {"vendex": 3},
	"imperium": {"kem": 4},
	"grand_councilor": {},
}

static var _shipped: GameData = null


## The shipped data, loaded once. With `replaced`, a fresh one.
static func data(replaced: Dictionary = {}) -> GameData:
	if not replaced.is_empty():
		return GameData.load_all(replaced)
	if _shipped == null:
		_shipped = GameData.load_all()
	return _shipped


## A game in the fixture of that name, with the changes made. Nothing is logged.
static func state(name: String, changes: Dictionary = {}) -> GameState:
	if not NAMED.has(name):
		push_error("Fixtures: no fixture '%s'" % name)
		return null
	var used: GameData = changes["data"] if changes.has("data") else data()
	var want := COMMON.duplicate(true)
	want.merge(NAMED[name], true)
	want.merge(_implied(name, changes, used), true)
	for key: String in changes:
		if not (want.has(key) or key in ["agenda", "agendas", "data"] or key in Balance.ARENAS):
			push_error("Fixtures: no change '%s'" % key)
	want.merge(changes, true)

	var rng := RandomNumberGenerator.new()
	rng.seed = want["seed"]
	var made := GameState.make(used, rng)
	made.enter(want["season"], want["step"])
	_set_season(made, want)
	_set_wizard(made, want)
	_set_agendas(made, want)
	_set_rivals(made, want)
	_set_council_and_challenges(made, want)
	_set_arenas(made, want)
	return made


## The result for given faces.
static func given(preview: Dictionary, boosts: int, dice: Array,
		opponent_dice: Array = []) -> Dictionary:
	var result := Dice.resolve(preview, boosts, dice, opponent_dice)
	if result.is_empty():
		push_error("Fixtures: %d boosts and the faces %s, %s do not fit the preview" % [
			boosts, dice, opponent_dice])
	return result


## The result with every die, an opponent's included, showing one face.
static func all_of(preview: Dictionary, boosts: int, face: int) -> Dictionary:
	var dice := []
	dice.resize(preview.get("base_dice", 0) + boosts)
	dice.fill(face)
	var opponent_dice := []
	opponent_dice.resize(preview.get("opponent_dice", 0))
	opponent_dice.fill(face)
	return given(preview, boosts, dice, opponent_dice)


## Whether the game waits at a step, or the step before it is over, so that it holds
## both before and after Season moves the game on.
static func at(state: GameState, step: String) -> bool:
	if state.ending != "":
		return false
	return (_step_after(state) if state.step_over else state.step) == step


## The public entries from a place on, each as a line. A change is
## "[who] what [where] before to after why", such as
## "aether 4 to 3 challenge:sealed_granary" or "vendex regard 0 to 1 motion:honour".
## Any other entry is "kind [who] why", such as "roll action:court". `who` is left out
## for the player.
static func entries(state: GameState, from: int = 0) -> Array[String]:
	var lines: Array[String] = []
	for entry: Dictionary in state.game_log.public_entries().slice(from):
		var words: Array[String] = []
		if entry["kind"] != "change":
			words.append(entry["kind"])
		if entry["who"] not in ["player", ""]:
			words.append(entry["who"])
		if entry["kind"] == "change":
			words.append(entry["what"])
			if entry["where"] != "":
				words.append(entry["where"])
			words.append("%d to %d" % [entry["before"], entry["after"]])
		words.append(entry["why"])
		lines.append(" ".join(words))
	return lines


## The first seed from 1 to LAST_SEED for which `run` is true, or 0. `run` is given
## the seed and makes a fresh state each time.
static func seed_where(run: Callable) -> int:
	for seed_value in range(1, LAST_SEED + 1):
		if run.call(seed_value):
			return seed_value
	return 0


## What follows from a change but can itself be changed.
static func _implied(name: String, changes: Dictionary, used: GameData) -> Dictionary:
	if name == "F" and changes.get("step", "income") != "income":
		return {"actions": ACTIONS_AFTER_INCOME}
	if name == "T" and changes.get("step", "") == "income":
		return T_BEFORE_INCOME
	if name == "K":
		var event: bool = changes.get("event", "") != ""
		if event or not changes.get("table", []).is_empty():
			var ids := []
			for challenge: Dictionary in used.challenges:
				ids.append(challenge["id"])
			return {"challenges_drawn": ids, "step": "diplomacy" if event else "actions"}
	return {}


static func _set_season(made: GameState, want: Dictionary) -> void:
	for field: String in ["stance", "gift", "next_stance", "next_gift", "influence"]:
		made.set(field, want[field])
	made.actions_left = want["actions"]
	made.done_this_season.assign(want["done"])
	made.setup["step"] = "done"
	made.scrutiny.value = want["scrutiny"]
	made.scrutiny.survived = want["survived"]
	made.scrutiny.sitting = want["sitting"]


static func _set_wizard(made: GameState, want: Dictionary) -> void:
	made.wizard = Wizard.new()
	made.wizard.name = made.data.origins["default_name"]
	made.wizard.people = "human"
	for field: String in ["order", "busy"] + Wizard.TRAITS + Wizard.BACKGROUNDS:
		made.wizard.set(field, want[field])


static func _set_agendas(made: GameState, want: Dictionary) -> void:
	var own: String = want.get("agenda", PLAYER_AGENDA)
	var turned_down := TURNED_DOWN
	var others: Array = RIVAL_AGENDAS
	if want.has("agenda"):
		turned_down = ""
		others = []
		for entry: Dictionary in made.data.agendas["agendas"]:
			if own == "" or entry["id"] == own:
				continue
			others.append(entry["id"])
			if turned_down == "" and entry["kind"] != made.data.agenda_kind(own):
				turned_down = entry["id"]
	others = want.get("agendas", others)
	for i in others.size():
		made.rivals.records[i]["agenda"] = others[i]
	made.agenda.id = own
	made.agenda.steps = want["steps"]
	if own != "":
		made.agenda.offered.assign([own, turned_down] if made.data.agenda_kind(own) == "scholarly"
				else [turned_down, own])


static func _set_rivals(made: GameState, want: Dictionary) -> void:
	for i in made.rivals.records.size():
		for field: String in ["regard", "evidence", "known", "plan", "finished"]:
			made.rivals.records[i][field] = want[field][i]
		if want["finished"][i]:
			made.rivals.records[i]["plan"] = FINISHED_PLAN


static func _set_council_and_challenges(made: GameState, want: Dictionary) -> void:
	made.council.drawn.assign(want["motions_drawn"])
	made.council.motion = want["motion"]
	made.council.target = want["target"]
	made.council.voted_with.assign(want["voted_with"])
	made.challenges.drawn.assign(want["challenges_drawn"])
	made.challenges.event = want["event"]
	made.challenges.aether_income = want["aether_income"]
	for item: Variant in want["table"]:
		made.challenges.table.append(
				{"id": item, "seasons_left": SEASONS_LEFT} if item is String else item.duplicate())


static func _set_arenas(made: GameState, want: Dictionary) -> void:
	var influence := made.arenas.influence
	if want["order"] != "":
		influence[want["order"]]["player"] = START_INFLUENCE
	if want["foundation"]:
		for arena: String in FOUNDATIONS[made.agenda.id]:
			influence[arena]["player"] = FOUNDATIONS[made.agenda.id][arena]
	for arena in Balance.ARENAS:
		if want.has(arena):
			for i in Arenas.magi().size():
				influence[arena][Arenas.magi()[i]] = want[arena][i]
	made.arenas.this_start = influence.duplicate(true)
	made.arenas.last_start = influence.duplicate(true)


## The step that comes when the present one is over. "" if the game ends instead.
static func _step_after(state: GameState) -> String:
	if state.step == GameState.SETUP:
		return GameState.SETUP if state.agenda.id == "" else GameState.STEPS[0]
	var last_season := state.season == Balance.SEASONS
	if state.step == "actions" and last_season:
		return "rivals"
	if state.step == "rivals":
		return "" if last_season else GameState.STEPS[0]
	return GameState.STEPS[GameState.STEPS.find(state.step) + 1]

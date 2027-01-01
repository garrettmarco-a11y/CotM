class_name GameState
extends RefCounted
## One game: holds its parts, and is the one place where a number changes and is
## logged (section 2 of hub/specs/rules-code.md; R2 and L1 in season-and-stances.md).
##
## Each function that changes a number holds it to its limit, writes one `change`
## entry and gives the amount that really changed. With nothing due it does nothing.
## A change that is refused, such as one of an unknown id, is a mistake of the
## caller: it changes and logs nothing, gives 0 and is reported as an error.

## The steps of a season, in order.
const STEPS: Array[String] = [
	"income", "council", "diplomacy", "delegate", "actions", "stance", "rivals",
]
const SETUP := "setup"
const PLAYER := Arenas.PLAYER
## Numbers that cannot fall below 0 and have no fixed maximum.
const COUNTS: Array[String] = ["actions", "busy", "evidence", "agenda_steps", "aether_income"]

var data: GameData
var rng: RandomNumberGenerator
var game_log: GameLog

var season: int = 0
var step: String = SETUP
## True when the present step is finished and nobody has moved on. Set by the rule
## class of the step. Not in the snapshot.
var step_over: bool = false
var stance: String = ""
var gift: String = ""
var next_stance: String = ""
var next_gift: String = ""
var actions_left: int = 0
## Unused Influence.
var influence: int = 0
var done_this_season: Array[String] = []
var ending: String = ""
var ending_season: int = 0
var ending_step: String = ""
## Where the origin is: its step, the origin's id, and the place of the scene.
var setup: Dictionary = {"step": "choose_origin", "origin": "", "scene": 0}

## Null until an origin is chosen.
var wizard: Wizard = null
var arenas: Arenas
var rivals: Rivals
var scrutiny: Scrutiny
var council: CouncilState
var agenda: AgendaState
var challenges: ChallengeState


## A game before its wizard is made. `data` has no faults. Draws and logs nothing.
static func make(game_data: GameData, generator: RandomNumberGenerator) -> GameState:
	var state := GameState.new()
	state.data = game_data
	state.rng = generator
	state.game_log = GameLog.new()
	state.arenas = Arenas.new()
	state.rivals = Rivals.new()
	state.scrutiny = Scrutiny.new()
	state.council = CouncilState.new()
	state.agenda = AgendaState.new()
	state.challenges = ChallengeState.new()
	for rival: Dictionary in game_data.rivals["rivals"]:
		state.rivals.of(rival["id"])["regard"] = int(rival["regard"])
		state.arenas.place_start(rival["id"], rival["id"], Balance.ARENA_START)
	state.enter(0, SETUP)
	return state


## The only place where the season and the step are written.
func enter(new_season: int, new_step: String) -> void:
	season = new_season
	step = new_step
	game_log.season = new_season
	game_log.step = new_step
	step_over = false


## W7 in wizard-and-origins.md. Starting Influence is a starting value, so it has no
## entry.
func take_order(order: String) -> void:
	wizard.order = order
	arenas.place_start(PLAYER, order, Balance.ARENA_START)
	if order == "aedilis":
		change_background(Wizard.APPRENTI, Balance.AEDILIS_APPRENTI, "order:" + order)


# --- Every change to a number ---

func change_trait(id: String, amount: int, why: String) -> int:
	return _logged(PLAYER, id, "", amount,
			wizard.change_trait(id, _fitting(PLAYER, id, "", amount)), why)


## If busy Apprenti are lost, that is a second entry.
func change_background(id: String, amount: int, why: String) -> int:
	var busy_before := wizard.busy
	var fitting := _fitting(PLAYER, id, "", amount)
	var result := wizard.gain(id, fitting) if fitting >= 0 else wizard.lose(id, -fitting)
	var changed := _logged(PLAYER, id, "", amount, result, why)
	var no_longer_busy := wizard.busy - busy_before
	_logged(PLAYER, "busy", "", no_longer_busy, _accepted(no_longer_busy), why)
	return changed


## Gives 0 and changes nothing if too few are free.
func make_busy(count: int, why: String) -> int:
	var result := wizard.make_busy(count)
	return _logged(PLAYER, "busy", "", count, result, why) if result["ok"] else 0


func return_apprenti(why: String) -> int:
	return _logged(PLAYER, "busy", "", -wizard.busy, wizard.return_all(), why)


func change_scrutiny(amount: int, why: String) -> int:
	return _logged(PLAYER, "scrutiny", "", amount,
			scrutiny.change(_fitting(PLAYER, "scrutiny", "", amount)), why)


func change_regard(rival: String, amount: int, why: String) -> int:
	return _logged(rival, "regard", "", amount,
			rivals.change_regard(rival, _fitting(rival, "regard", "", amount)), why)


## K1 and K3 in rivals.md. What is learned is logged straight after the Evidence.
func change_evidence(rival: String, amount: int, why: String) -> int:
	var record := rivals.of(rival)
	var known_before: int = record.get("known", 0)
	var changed := _logged(rival, "evidence", "", amount,
			rivals.change_evidence(rival, _fitting(rival, "evidence", "", amount)), why)
	var known: int = record.get("known", 0)
	if known_before < Balance.EVIDENCE_KIND and known >= Balance.EVIDENCE_KIND:
		game_log.add("learned", rival, why, {
			"what": "agenda_kind", "value": data.agenda_kind(record["agenda"]),
		})
	if known_before < Balance.EVIDENCE_AGENDA and known >= Balance.EVIDENCE_AGENDA:
		game_log.add("learned", rival, why, {"what": "agenda", "value": record["agenda"]})
	return changed


## The entry is always secret.
func change_plan(rival: String, amount: int, why: String) -> int:
	return _logged(rival, "plan", "", amount,
			rivals.change_plan(rival, _fitting(rival, "plan", "", amount)), why, true)


func change_arena(who: String, arena: String, amount: int, why: String) -> int:
	return _logged(who, "influence", arena, amount,
			arenas.change(who, arena, _fitting(who, "influence", arena, amount)), why)


## Unused Influence.
func change_influence(amount: int, why: String) -> int:
	var fitting := _fitting(PLAYER, "influence", "", amount)
	influence += fitting
	return _logged(PLAYER, "influence", "", amount, _accepted(fitting), why)


func set_influence(number: int, why: String) -> int:
	return change_influence(number - influence, why)


func set_actions(number: int, why: String) -> int:
	return _change_actions(number - actions_left, why)


func change_agenda_steps(amount: int, why: String) -> int:
	var fitting := _fitting(PLAYER, "agenda_steps", "", amount)
	agenda.steps += fitting
	return _logged(PLAYER, "agenda_steps", "", amount, _accepted(fitting), why)


func change_aether_income(amount: int, why: String) -> int:
	var fitting := _fitting(PLAYER, "aether_income", "", amount)
	challenges.aether_income += fitting
	return _logged(PLAYER, "aether_income", "", amount, _accepted(fitting), why)


# --- Prices and actions ---

## What there is too little of to pay a price, and by how much. Scrutiny in a price is
## gained, so it is never missing.
func missing(price: Dictionary) -> Dictionary:
	var short := {}
	for id: String in price:
		if id == "scrutiny":
			continue
		var there := influence if id == "influence" else wizard.held(id)
		if id == Wizard.APPRENTI:
			there = 0
		if price[id] > there:
			short[id] = price[id] - there
	return short


## Pays all of it in the order written, or nothing.
func pay(price: Dictionary, why: String) -> bool:
	if not missing(price).is_empty() or price.values().any(func(amount: int) -> bool: return amount < 0):
		return false
	for id: String in price:
		match id:
			"influence":
				change_influence(-price[id], why)
			"scrutiny":
				change_scrutiny(price[id], why)
			_:
				_logged(PLAYER, id, "", -price[id], wizard.pay({id: price[id]}), why)
	return true


## `once` is the id of something that can be done only once a season.
func spend_action(cost: int, why: String, once: String = "") -> void:
	_change_actions(-cost, why)
	if once != "":
		done_this_season.append(once)


# --- Reading ---

## A number held to its limits. `what` and `where` are those of the log.
static func hold(what: String, where: String, number: int) -> int:
	if what in Wizard.TRAITS or what == Wizard.MAGERY:
		return clampi(number, Balance.TRAIT_MIN, Balance.TRAIT_MAX)
	if what in Wizard.BACKGROUNDS:
		return clampi(number, Balance.BACKGROUND_MIN, Balance.BACKGROUND_MAX)
	match what:
		"scrutiny":
			return clampi(number, Balance.SCRUTINY_MIN, Balance.SCRUTINY_MAX)
		"regard":
			return clampi(number, Balance.REGARD_MIN, Balance.REGARD_MAX)
		"plan":
			return clampi(number, 0, Balance.PLAN_GOAL)
		"influence":
			if where != "":
				return clampi(number, Balance.ARENA_MIN, Balance.ARENA_MAX)
			return maxi(number, 0)
	if what not in COUNTS:
		push_error("GameState: %s" % what)
	return maxi(number, 0)


## A number as it is now, named as in the log. 0 for one that does not exist.
func value(who: String, what: String, where: String) -> int:
	if where != "":
		return arenas.of(who, where)
	if who != PLAYER:
		return rivals.of(who).get(what, 0)
	match what:
		"actions":
			return actions_left
		"influence":
			return influence
		"scrutiny":
			return scrutiny.value
		"agenda_steps":
			return agenda.steps
		"aether_income":
			return challenges.aether_income
	if wizard == null:
		return 0
	if what == "busy":
		return wizard.busy
	return wizard.held(what) if what in Wizard.BACKGROUNDS else wizard.value(what)


## E2 in season-and-stances.md. Nothing may be logged after it.
func finish(ending_id: String) -> void:
	ending = ending_id
	ending_season = season
	ending_step = step
	step_over = false
	game_log.add("ending", PLAYER, "ending:" + ending_id, {"ending": ending_id})


## The whole state as plain values, all of them copies. It has secrets, and is for
## tests only.
func snapshot() -> Dictionary:
	return {
		"season": season,
		"step": step,
		"stance": stance,
		"next_stance": next_stance,
		"next_gift": next_gift,
		"gift": gift,
		"actions_left": actions_left,
		"influence": influence,
		"done_this_season": done_this_season.duplicate(),
		"ending": ending,
		"ending_season": ending_season,
		"ending_step": ending_step,
		"setup": setup.duplicate(true),
		"rng_state": rng.state,
		"log": game_log.public_entries(),
		"secret_log": game_log.secret_entries(),
		"wizard": wizard.snapshot() if wizard != null else {},
		"arenas": arenas.snapshot(),
		"council": council.snapshot(),
		"rivals": rivals.snapshot(),
		"agenda": agenda.snapshot(),
		"scrutiny": scrutiny.snapshot(),
		"challenges": challenges.snapshot(),
	}


func _change_actions(amount: int, why: String) -> int:
	var fitting := _fitting(PLAYER, "actions", "", amount)
	actions_left += fitting
	return _logged(PLAYER, "actions", "", amount, _accepted(fitting), why)


## How much of what is due fits within the limits.
func _fitting(who: String, what: String, where: String, due: int) -> int:
	var before := value(who, what, where)
	return hold(what, where, before + due) - before


static func _accepted(amount: int) -> Dictionary:
	return {"ok": true, "amount": amount}


## Writes the entry for a change that has just been made, and gives its amount.
## `result` is what the part answered.
func _logged(who: String, what: String, where: String, due: int, result: Dictionary, why: String,
		secret: bool = false) -> int:
	if not result["ok"]:
		push_error("GameState: %s %s %s %s" % [who, what, where, why])
		return 0
	var after := value(who, what, where)
	game_log.change(who, what, where, after - result["amount"], after, due, why, secret)
	return result["amount"]

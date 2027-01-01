class_name Challenges
extends RefCounted
## Events and opportunities: drawing them, what is shown of them, and resolving them
## (H1 to H7, H10 and H11 in hub/specs/challenges.md).
##
## answer() and act() draw and change nothing themselves; resolve() changes and draws
## nothing. What an entry shows and what resolve() does come from the same functions.

const TAKE := "take_opportunity"
const ANSWER := "answer_event"
const DECLINE := "decline_event"
const TAKE_STEP := "actions"
const EVENT_STEP := "diplomacy"

const EVENT := "event"
## The `arena` of a challenge that is about the rival concerned.
const ABOUT_RIVAL := "rival"


## H1. Draws one of the challenges that have not come yet. Ends the step unless an
## event waits.
static func begin(state: GameState) -> void:
	var left: Array[Dictionary] = []
	for challenge: Dictionary in state.data.challenges:
		if challenge["id"] not in state.challenges.drawn:
			left.append(challenge)
	if left.is_empty():
		state.step_over = true
		return
	var drawn := left[state.rng.randi_range(0, left.size() - 1)]
	var id: String = drawn["id"]
	state.challenges.drawn.append(id)
	_log(state, "challenge_drawn", id)
	if drawn["kind"] == EVENT:
		state.challenges.event = id
		return
	state.challenges.table.append({
		"id": id,
		"seasons_left": mini(Balance.OPPORTUNITY_SEASONS, Balance.SEASONS - state.season + 1),
	})
	state.step_over = true


## H2. Command. `choice` is "<challenge>:<approach number>", counting from 0.
static func answer(state: GameState, choice: String, boosts: int) -> Dictionary:
	var chosen := _chosen(state, [state.challenges.event], choice)
	return _commit(state, chosen, _answer_reason(state, chosen), boosts)


## H2. Command.
static func decline(state: GameState) -> Dictionary:
	var reason := _event_reason(state, true, 0)
	if reason != "":
		return Answers.refuse(reason)
	_log(state, "challenge_declined", state.challenges.event)
	state.challenges.event = ""
	state.step_over = true
	return Answers.ok()


## The entries of every opportunity on the table, or one that says there is none.
## `after` and `outcomes` are left out without `foresee`.
static func entries(state: GameState, foresee: bool = true) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for opportunity in table(state, foresee):
		list.append_array(opportunity["entries"])
	if list.is_empty():
		list.append(_bare_entry(TAKE, _take_reason(state, "", {})))
	return list


## H3. Command, for an opportunity. `choice` is as in answer().
static func act(state: GameState, id: String, choice: String, boosts: int) -> Dictionary:
	# The choice of another action is never one of these, not even "".
	if id != TAKE:
		return Answers.refuse(Answers.general(state, TAKE_STEP, false))
	var chosen := _chosen(state, _on_table(state), choice)
	return _commit(state, chosen, _take_reason(state, choice, chosen), boosts)


## Carries out what act() accepts. `result` is {} for an approach without a roll.
static func apply(state: GameState, _id: String, choice: String, result: Dictionary) -> void:
	var chosen := _chosen(state, _on_table(state), choice)
	resolve(state, chosen["challenge"]["id"], chosen["approach"], result)


## H5, from part 2 on, for an event or an opportunity that waits. `challenge` is its id
## and `approach` the number of the approach. Ends the step after an event.
static func resolve(state: GameState, challenge: String, approach: int, result: Dictionary) -> void:
	var source := _find(state, challenge)
	var option: Dictionary = source["approaches"][approach]
	var is_event: bool = source["kind"] == EVENT
	var why := _why(challenge)
	# Everything goes to the rival who is lowest now, whatever the effects change.
	var rival := state.rivals.least()

	state.spend_action(_action_cost(source), why)
	if is_event:
		state.challenges.event = ""
	else:
		state.challenges.table.remove_at(_on_table(state).find(challenge))
	state.pay(source["cost"], why)
	state.pay(option["cost"], why)
	Rolls.settle(state, result, challenge, why)
	var success: bool = result.get("success", true)
	var effects: Dictionary = option["success"] if success else option["failure"]
	Effects.apply(state, Effects.steps(effects, _place(state, source), rival), why)
	_log(state, "challenge_done", challenge, {"approach": approach, "success": success})
	if is_event:
		state.step_over = true


## H3. Counts a season off every opportunity, and removes those with none left.
static func end_season(state: GameState) -> void:
	var kept: Array[Dictionary] = []
	for item in state.challenges.table:
		item["seasons_left"] -= 1
		if item["seasons_left"] > 0:
			kept.append(item)
		else:
			_log(state, "challenge_lost", item["id"])
	state.challenges.table = kept


## H10. The event that waits, with its entries, or {}. `foresee` is as in entries().
static func event(state: GameState, foresee: bool = true) -> Dictionary:
	if state.challenges.event == "":
		return {}
	var shown := _shown(state, state.challenges.event, 0, foresee)
	shown["entries"].append(_bare_entry(DECLINE, _event_reason(state, true, 0)))
	return shown


## H10. The opportunities, with their entries, in the order of arrival. `foresee` is as
## in entries().
static func table(state: GameState, foresee: bool = true) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for item in state.challenges.table:
		list.append(_shown(state, item["id"], item["seasons_left"], foresee))
	return list


# --- Commands ---

## Refuses for the reason given or for the boosts, or else rolls and resolves.
static func _commit(state: GameState, chosen: Dictionary, reason: String, boosts: int) -> Dictionary:
	if reason != "":
		return Answers.refuse(reason)
	var challenge: Dictionary = chosen["challenge"]
	var approach: int = chosen["approach"]
	var preview := _preview(state, challenge, approach)
	if not Rolls.boosts_ok(preview, boosts):
		return Answers.refuse("bad_boosts")
	var result := {} if preview.is_empty() else Rolls.roll(state, preview, boosts)
	resolve(state, challenge["id"], approach, result)
	return Answers.ok()


## Why an event cannot be answered so, or "". `chosen` is {} for an unknown choice.
static func _answer_reason(state: GameState, chosen: Dictionary) -> String:
	var reason := _event_reason(state, not chosen.is_empty(), Balance.EVENT_ACTION_COST)
	return reason if reason != "" else _price_reason(state, chosen)


## The general reasons for an event. Without one that waits it is the wrong step.
static func _event_reason(state: GameState, known: bool, cost: int) -> String:
	if state.ending == "" and state.challenges.event == "":
		return "wrong_step"
	return Answers.general(state, EVENT_STEP, known, cost)


## Why an opportunity cannot be taken so, or "". With nothing on the table the one
## choice in the list is "".
static func _take_reason(state: GameState, choice: String, chosen: Dictionary) -> String:
	var nothing := choice == "" and state.challenges.table.is_empty()
	var reason := Answers.general(state, TAKE_STEP, nothing or not chosen.is_empty(),
			Balance.ACTION_COST)
	if reason != "":
		return reason
	return "none_on_table" if nothing else _price_reason(state, chosen)


static func _price_reason(state: GameState, chosen: Dictionary) -> String:
	var price := _price(chosen["challenge"], chosen["approach"])
	return "" if state.missing(price).is_empty() else "cannot_pay"


# --- What is shown ---

static func _shown(state: GameState, id: String, seasons_left: int, foresee: bool) -> Dictionary:
	var challenge := _find(state, id)
	var list: Array[Dictionary] = []
	for approach: int in challenge["approaches"].size():
		list.append(_entry(state, challenge, approach, foresee))
	return {
		"id": id,
		"kind": challenge["kind"],
		"place": _place(state, challenge),
		"rival": state.rivals.least() if challenge["arena"] == ABOUT_RIVAL else "",
		"seasons_left": seasons_left,
		"cost": challenge["cost"].duplicate(),
		"entries": list,
	}


static func _entry(state: GameState, challenge: Dictionary, approach: int,
		foresee: bool) -> Dictionary:
	var choice := _choice(challenge, approach)
	var chosen := {"challenge": challenge, "approach": approach}
	var entry: Dictionary
	if challenge["kind"] == EVENT:
		entry = Answers.entry(ANSWER, choice, _answer_reason(state, chosen))
	else:
		entry = Answers.entry(TAKE, choice, _take_reason(state, choice, chosen))
	var option: Dictionary = challenge["approaches"][approach]
	var price := _price(challenge, approach)
	entry["missing"] = state.missing(price)
	entry["price"] = price

	var preview := _preview(state, challenge, approach)
	if preview.is_empty():
		entry["gives"] = option["success"].duplicate()
		if foresee:
			var changes := _foresee(state, challenge, option["success"], price)
			entry["after"] = _after(state, price, option["success"], changes)
			entry["outcomes"] = [{"success": changes}]
		return entry
	entry["preview"] = preview
	if not foresee:
		return entry
	var outcomes: Array[Dictionary] = []
	for boosts: int in preview["boosts_available"] + 1:
		var paid := price.duplicate()
		var background: String = preview["boost_background"]
		paid[background] = paid.get(background, 0) + boosts
		outcomes.append({
			"success": _foresee(state, challenge, option["success"], paid),
			"failure": _foresee(state, challenge, option["failure"], paid),
		})
	entry["outcomes"] = outcomes
	return entry


## An entry that is about no approach.
static func _bare_entry(id: String, reason: String) -> Dictionary:
	var entry := Answers.entry(id, "", reason)
	entry["missing"] = {}
	entry["price"] = {}
	return entry


## {} for an approach without a roll.
static func _preview(state: GameState, challenge: Dictionary, approach: int) -> Dictionary:
	var option: Dictionary = challenge["approaches"][approach]
	if option["trait"] == ChallengeData.NO_ROLL:
		return {}
	var extra := {
		"price": _price(challenge, approach),
		"on_success": option["success"],
		"on_failure": option["failure"],
	}
	if option.has("boost_limit"):
		extra["boost_limit"] = option["boost_limit"]
	return Rolls.preview(state, option["trait"], {"difficulty": option["difficulty"]}, extra)


static func _foresee(state: GameState, challenge: Dictionary, effects: Dictionary,
		paid: Dictionary) -> Array[Dictionary]:
	var steps := Effects.steps(effects, _place(state, challenge), state.rivals.least())
	return Effects.foresee(state, steps, paid)


## What is left of each thing in the price and then in the effects, by the ids of the
## data. `changes` are those foreseen of the effects, one for each.
static func _after(state: GameState, price: Dictionary, effects: Dictionary,
		changes: Array[Dictionary]) -> Dictionary:
	var after := {}
	for id: String in price:
		after[id] = GameState.hold(id, "", state.value(Arenas.PLAYER, id, "") - price[id])
	var ids := effects.keys()
	for i in changes.size():
		after[ids[i]] = changes[i]["after"]
	return after


# --- Reading a challenge ---

## The challenge in the data, which nothing may change.
static func _find(state: GameState, id: String) -> Dictionary:
	for challenge: Dictionary in state.data.challenges:
		if challenge["id"] == id:
			return challenge
	return {}


static func _on_table(state: GameState) -> Array:
	return state.challenges.table.map(func(item: Dictionary) -> String: return item["id"])


## {challenge, approach} of a choice among the challenges with these ids, or {}.
static func _chosen(state: GameState, ids: Array, choice: String) -> Dictionary:
	for id: String in ids:
		var challenge := _find(state, id)
		for approach: int in challenge.get("approaches", []).size():
			if choice == _choice(challenge, approach):
				return {"challenge": challenge, "approach": approach}
	return {}


static func _choice(challenge: Dictionary, approach: int) -> String:
	return "%s:%d" % [challenge["id"], approach]


## H4. The shared cost and that of the approach, added together.
static func _price(challenge: Dictionary, approach: int) -> Dictionary:
	var price: Dictionary = challenge["cost"].duplicate()
	var own: Dictionary = challenge["approaches"][approach]["cost"]
	for id: String in own:
		price[id] = price.get(id, 0) + own[id]
	return price


## H7. The arena in which the challenge's Influence changes.
static func _place(state: GameState, challenge: Dictionary) -> String:
	var arena: String = challenge["arena"]
	return state.wizard.order if arena in ChallengeData.SPECIAL_ARENAS else arena


static func _action_cost(challenge: Dictionary) -> int:
	return Balance.EVENT_ACTION_COST if challenge["kind"] == EVENT else Balance.ACTION_COST


static func _why(id: String) -> String:
	return "challenge:" + id


static func _log(state: GameState, kind: String, id: String, extra: Dictionary = {}) -> void:
	var fields := {"challenge": id}
	fields.merge(extra)
	state.game_log.add(kind, Arenas.PLAYER, _why(id), fields)

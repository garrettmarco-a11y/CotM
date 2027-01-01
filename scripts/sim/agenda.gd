class_name Agenda
extends RefCounted
## The Agendas: the offer, the deal to the rivals, and how the player's own is advanced
## to its culmination (G1 to G10 in hub/specs/agendas.md). How far it is, is in
## `state.agenda`.
##
## Who was dealt what is secret. Only choose() touches the Agenda of a rival, and only
## to write it.

const STEP := "actions"
const ACTION := "further_agenda"
const WHY_OFFER := "agenda:offer"
## The Agenda whose culmination is a vote.
const BY_VOTE := "grand_councilor"

## What the next advance is.
const NEXT_STEP := "step"
const NEXT_ROLL := "roll"
const NEXT_VOTE := "vote"

const ABSTAIN := "abstain"
## A success is one step, however many dice succeed.
const STEP_DONE := 1


# --- The offer and the deal ---

## G1. Draws one Agenda of each kind, Scholarly first, and opens the offer.
static func offer(state: GameState) -> void:
	var offered: Array[String] = []
	for kind in AgendaData.KINDS:
		var of_kind := _all_ids(state).filter(
				func(id: String) -> bool: return state.data.agenda_kind(id) == kind)
		offered.append(of_kind[state.rng.randi_range(0, of_kind.size() - 1)])
	state.agenda.offered = offered
	state.game_log.add("agenda_offered", GameState.PLAYER, WHY_OFFER, {"offered": offered})


## Command. Takes one of the two offered, deals the other three to the rivals (G2) and
## ends the step.
static func choose(state: GameState, id: String) -> Dictionary:
	var reason := _choose_reason(state, id)
	if reason != "":
		return Answers.refuse(reason)
	state.agenda.id = id
	state.game_log.add("agenda_chosen", GameState.PLAYER, WHY_OFFER, {"agenda": id})
	var left := _all_ids(state)
	left.erase(id)
	for rival in state.rivals.ids():
		var dealt: String = left.pop_at(state.rng.randi_range(0, left.size() - 1))
		state.rivals.of(rival)["agenda"] = dealt
		state.game_log.add("agenda_dealt", rival, WHY_OFFER, {"agenda": dealt}, true)
	state.step_over = true
	return Answers.ok()


# --- The action ---

## One entry for each choice, each with `foundation` and `outcomes`. A roll has
## `preview`; the vote has `vote`, `on_success` and `on_failure` instead. Before an
## Agenda is chosen there is one entry, with both `preview` and `outcomes` empty.
## `outcomes` is left out without `foresee`.
static func entries(state: GameState, foresee: bool = true) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for choice in _choices(state):
		var entry := Answers.entry(ACTION, choice, _reason(state, ACTION, choice))
		entry["foundation"] = foundation(state)
		if _next(state) == NEXT_VOTE:
			entry["vote"] = _vote(state)
			entry["on_success"] = _on_success(state)
			entry["on_failure"] = _on_failure(state)
		else:
			entry["preview"] = _preview(state, choice)
		if foresee:
			entry["outcomes"] = _outcomes(state, entry.get("preview", {}))
		list.append(entry)
	return list


## Command. Draws the dice, unless a vote is next, and has apply() do the rest.
static func act(state: GameState, id: String, choice: String, boosts: int) -> Dictionary:
	var reason := _reason(state, id, choice)
	if reason != "":
		return Answers.refuse(reason)
	var preview := _preview(state, choice)
	if not Rolls.boosts_ok(preview, boosts):
		return Answers.refuse("bad_boosts")
	var result := {} if preview.is_empty() else Rolls.roll(state, preview, boosts)
	apply(state, id, choice, result)
	return Answers.ok()


## Everything that follows, for an advance that was accepted: G5 for a step, G6 for a
## culmination, G7 for the vote. Draws nothing. `result` is {} for the vote.
static func apply(state: GameState, id: String, _choice: String, result: Dictionary) -> void:
	var why := "action:" + id
	var next := _next(state)
	state.spend_action(Balance.ACTION_COST, why, id)
	var succeeded := false
	if next == NEXT_VOTE:
		var vote := _vote(state)
		succeeded = vote["passes"]
		# The log has the fields that every vote has, and no `needed_for`.
		vote.erase("needed_for")
		vote.merge({"motion": BY_VOTE, "target": ""})
		state.game_log.add("vote", "", why, vote)
	else:
		state.pay(_price(state), why)
		Rolls.settle(state, result, id, why)
		succeeded = result["success"]
	if not succeeded:
		Effects.apply(state, Effects.steps(_on_failure(state)), why)
	elif next == NEXT_STEP:
		Effects.apply(state, Effects.steps(_on_success(state)), why)
	else:
		_complete(state, why)


# --- Reading ---

## G3 and G10. Whether the foundation is in place now: {met, have, need, where}.
static func foundation(state: GameState) -> Dictionary:
	var have := 0
	var need := 0
	var where: Array[String] = []
	var wanted: Dictionary = _rules(state).get("foundation", {})
	match state.agenda.id:
		"canto_magica":
			need = wanted["orders"]
			for order in state.arenas.ids_of_kind(state, "order"):
				var own := state.wizard != null and order == state.wizard.order
				if not own and state.arenas.of(GameState.PLAYER, order) >= wanted["influence"]:
					where.append(order)
			have = where.size()
		"forbidden_arts":
			need = wanted["influence"]
			have = state.arenas.of(GameState.PLAYER, wanted["arena"])
			where.append(wanted["arena"])
		"imperium":
			need = wanted["influence"]
			for region in state.arenas.ids_of_kind(state, "region"):
				var there := state.arenas.of(GameState.PLAYER, region)
				have = maxi(have, there)
				if there >= need:
					where.append(region)
		BY_VOTE:
			need = wanted["prestige"]
			have = state.value(GameState.PLAYER, "prestige", "")
	return {
		"met": state.agenda.id != "" and have >= need,
		"have": have,
		"need": need,
		"where": where,
	}


## G10. Everything about the player's Agenda that view() has. Before one is chosen only
## the fields of the snapshot.
static func public_part(state: GameState) -> Dictionary:
	var part := state.agenda.snapshot()
	if state.agenda.id != "":
		part["steps_needed"] = _rules(state)["steps"]
		part["next"] = _next(state)
		part["foundation"] = foundation(state)
	return part


# --- Why a command is refused ---

static func _choose_reason(state: GameState, id: String) -> String:
	var reason := Answers.general(state, GameState.SETUP, true)
	if reason != "":
		return reason
	if state.agenda.offered.is_empty() or state.agenda.id != "":
		return "wrong_step"
	return Answers.general(state, GameState.SETUP, id in state.agenda.offered)


## G9. Why the Agenda cannot be advanced now, or "". For the entry and the command alike.
static func _reason(state: GameState, id: String, choice: String) -> String:
	var known := id == ACTION and state.agenda.id != "" and choice in _choices(state)
	var reason := Answers.general(state, STEP, known, Balance.ACTION_COST, ACTION)
	if reason != "":
		return reason
	if not foundation(state)["met"]:
		return "no_foundation"
	for what: String in state.missing(_price(state)):
		return "no_" + what
	return ""


# --- The next advance ---

## The numbers of the player's Agenda. {} before one is chosen.
static func _rules(state: GameState) -> Dictionary:
	return Balance.AGENDAS.get(state.agenda.id, {})


static func _next(state: GameState) -> String:
	if state.agenda.steps < _rules(state).get("steps", 1):
		return NEXT_STEP
	return NEXT_VOTE if state.agenda.id == BY_VOTE else NEXT_ROLL


## The traits to choose from, or only "" where there is nothing to choose.
static func _choices(state: GameState) -> Array[String]:
	var choices: Array[String] = []
	choices.assign(_rules(state).get("traits", []))
	return choices if choices.size() > 1 else [""] as Array[String]


## What an attempt costs, apart from boosts. Scrutiny in it is gained. Only a step has
## a price.
static func _price(state: GameState) -> Dictionary:
	if _next(state) != NEXT_STEP:
		return {}
	var rules := _rules(state)
	var price: Dictionary = rules.get("price", {}).duplicate()
	if rules.get("step_scrutiny", 0) != 0:
		price["scrutiny"] = rules["step_scrutiny"]
	return price


static func _on_success(state: GameState) -> Dictionary:
	return {"agenda_steps": STEP_DONE} if _next(state) == NEXT_STEP else {"agenda_completed": 1}


static func _on_failure(state: GameState) -> Dictionary:
	match _next(state):
		NEXT_ROLL:
			return {"scrutiny": Balance.CULMINATION_FAIL_SCRUTINY}
		NEXT_VOTE:
			return {"prestige": Balance.COUNCILOR_FAIL_PRESTIGE}
	return {}


## What an advance would really change, as in H10 of hub/specs/challenges.md. `preview`
## is {} for the vote, which has one item. Empty before there is a wizard or an Agenda.
static func _outcomes(state: GameState, preview: Dictionary) -> Array[Dictionary]:
	var outcomes: Array[Dictionary] = []
	if state.wizard == null or state.agenda.id == "":
		return outcomes
	var next := _next(state)
	if next == NEXT_STEP:
		return GeneralActions.roll_outcomes(state, preview)
	if next == NEXT_VOTE:
		outcomes.append({"failure": Effects.foresee(state, Effects.steps(_on_failure(state)))})
	else:
		# Completing the Agenda is no number of the state, so Effects does not know it.
		outcomes = GeneralActions.roll_outcomes(state, preview.merged({"on_success": {}}, true))
	for outcome in outcomes:
		var completed: Array[Dictionary] = [{
			"who": GameState.PLAYER, "what": "agenda_completed", "where": "",
			"before": 0, "after": 1, "amount": 1, "due": 1,
		}]
		outcome["success"] = completed
	return outcomes


## {} where there is no roll: for the vote, and before an Agenda is chosen.
static func _preview(state: GameState, choice: String) -> Dictionary:
	var next := _next(state)
	if state.wizard == null or state.agenda.id == "" or next == NEXT_VOTE:
		return {}
	var is_step := next == NEXT_STEP
	var trait_id: String = choice if choice != "" else _rules(state)["traits"][0]
	var difficulty := (Balance.AGENDA_STEP_DIFFICULTY if is_step
			else Balance.AGENDA_CULMINATION_DIFFICULTY)
	return Rolls.preview(state, trait_id, {"difficulty": difficulty}, {
		"boost_limit": Balance.BOOST_LIMIT if is_step else Balance.CULMINATION_BOOST_LIMIT,
		"price": _price(state),
		"on_success": _on_success(state),
		"on_failure": _on_failure(state),
	})


# --- The vote, and the end ---

## G7. How the six Orders vote as things are now, and what comes of it.
static func _vote(state: GameState) -> Dictionary:
	var ballots: Array[Dictionary] = []
	for order in state.arenas.ids_of_kind(state, "order"):
		var side := Votes.FOR
		var votes := Balance.ORDER_VOTES
		match Votes.role(state, order):
			"rival":
				side = _rival_side(state.rivals.of(order)["regard"])
				votes = Votes.rival_votes(state, order)
			"unled":
				side = ABSTAIN
		ballots.append({"who": order, "side": side, "votes": votes})
	var vote := {"ballots": ballots, "needed_for": Balance.COUNCILOR_VOTES_NEEDED}
	vote.merge(Votes.count(ballots, Balance.COUNCILOR_VOTES_NEEDED))
	return vote


static func _rival_side(regard: int) -> String:
	if regard >= Balance.COUNCILOR_REGARD_FOR:
		return Votes.FOR
	return Votes.AGAINST if regard < Balance.COUNCILOR_REGARD_AGAINST else ABSTAIN


## G8. Ends the game.
static func _complete(state: GameState, why: String) -> void:
	state.agenda.completed = true
	state.game_log.add("agenda_completed", GameState.PLAYER, why, {
		"agenda": state.agenda.id, "region": _region_gained(state),
	})
	state.finish("agenda_completed")


## The region where the player has the most, the first on a tie. "" for an Agenda that
## gains none.
static func _region_gained(state: GameState) -> String:
	if state.agenda.id != "imperium":
		return ""
	var gained := ""
	for region in state.arenas.ids_of_kind(state, "region"):
		if gained == "" or (state.arenas.of(GameState.PLAYER, region)
				> state.arenas.of(GameState.PLAYER, gained)):
			gained = region
	return gained


## Every Agenda, in the order of the file.
static func _all_ids(state: GameState) -> Array[String]:
	var ids: Array[String] = []
	for agenda: Dictionary in state.data.agendas["agendas"]:
		ids.append(agenda["id"])
	return ids

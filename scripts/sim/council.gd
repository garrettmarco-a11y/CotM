class_name Council
extends RefCounted
## An ordinary meeting of the Council, Censure included (C1 to C6 and C8 to C11 in
## hub/specs/council-and-motions.md). What the Council remembers is in `state.council`.
##
## Each command gives {ok, reason}. One that is refused changes nothing. Only begin()
## draws from the generator.

const ABSTAIN := "abstain"
const UNDECIDED := "undecided"
const SIDES: Array[String] = [Votes.FOR, Votes.AGAINST, ABSTAIN]
## The ways a rival can be swayed.
const SWAY_SIDES: Array[String] = [Votes.FOR, Votes.AGAINST]
const PLAN := "plan"


## C1. Draws one of the motions that have not been drawn in this game.
static func begin(state: GameState) -> void:
	var left: Array[String] = []
	for motion: Dictionary in state.data.motions["motions"]:
		if motion["id"] not in state.council.drawn:
			left.append(motion["id"])
	var drawn := left[state.rng.randi_range(0, left.size() - 1)]
	state.council.clear_meeting()
	state.council.drawn.append(drawn)
	state.council.motion = drawn
	_log_motion(state, "")


## C8. Puts Censure of a rival in the place of the motion, and pays for it.
static func bring_censure(state: GameState, rival: String) -> Dictionary:
	var reason := _censure_reason(state, rival)
	if reason != "":
		return Answers.refuse(reason)
	state.council.motion = MotionData.CENSURE_ID
	state.council.target = rival
	_log_motion(state, GameState.PLAYER)
	var why := _why(MotionData.CENSURE_ID)
	state.pay(_censure_price(), why)
	state.change_evidence(rival, -Balance.CENSURE_EVIDENCE, why)
	return Answers.ok()


## C5. Moves the lean of a rival one way or the other for unused Influence.
static func sway(state: GameState, rival: String, side: String) -> Dictionary:
	var reason := _sway_reason(state, rival, side)
	if reason != "":
		return Answers.refuse(reason)
	var council := state.council
	var why := "sway:" + rival
	var before := _lean_now(state, rival)
	state.change_influence(-Balance.SWAY_PRICE, why)
	council.sways[rival] += Balance.SWAY_LEAN if side == Votes.FOR else -Balance.SWAY_LEAN
	council.sways_used += 1
	state.game_log.add("sway", rival, why, {"before": before, "after": _lean_now(state, rival)})
	return Answers.ok()


## C6 and C7. Counts the votes, applies the motion if it passes, and ends the step.
static func vote(state: GameState, side: String) -> Dictionary:
	var reason := _reason(state, side in SIDES)
	if reason != "":
		return Answers.refuse(reason)
	var council := state.council
	var motion := council.motion
	var target := council.target
	# Settled before the effects, which can change the Regard that leans depend on.
	var ballots := _ballots(_orders(state, _leans_now(state)), side)
	var result := Votes.count(ballots)
	var entry := {"motion": motion, "target": target, "ballots": ballots}
	entry.merge(result)
	state.game_log.add("vote", "", _why(motion), entry)
	if result["passes"]:
		_apply(state, _effects(state, motion, target), _why(motion))
	council.voted_with = _voted_with(ballots, side)
	council.clear_meeting()
	state.step_over = true
	return Answers.ok()


## C10. Everything that is shown before the vote. {} if no ordinary meeting is open.
static func meeting(state: GameState) -> Dictionary:
	var council := state.council
	if state.step != "council" or state.scrutiny.sitting or council.motion == "":
		return {}
	var leans := _leans_now(state)
	var orders := _orders(state, leans)
	var effects := _effects(state, council.motion, council.target)
	return {
		"motion": council.motion,
		"target": council.target,
		"orders": orders,
		"leans": leans,
		"counts": _counts(orders),
		"effects": effects,
		"changes": _changes(state, effects),
		"sways_left": Balance.SWAYS_PER_COUNCIL - council.sways_used,
		"sway_options": _sway_options(state),
		"censure_options": _censure_options(state),
	}


# --- Why a command is refused ---

## The reasons that all three commands share, or "".
static func _reason(state: GameState, known: bool) -> String:
	var reason := Answers.general(state, "council", known)
	if reason != "":
		return reason
	if state.scrutiny.sitting:
		return "tribunal"
	# Not in a whole game: the step has been entered, but begin() has not been called.
	return "wrong_step" if state.council.motion == "" else ""


static func _censure_reason(state: GameState, rival: String) -> String:
	var reason := _reason(state, rival in Balance.RIVALS)
	if reason != "":
		return reason
	var record := state.rivals.of(rival)
	if state.council.motion == MotionData.CENSURE_ID:
		return "already_brought"
	if state.council.sways_used > 0:
		return "already_swayed"
	if record["finished"]:
		return "finished"
	if record["evidence"] < Balance.CENSURE_EVIDENCE:
		return "no_evidence"
	if not state.missing(_censure_price()).is_empty():
		return "no_prestige"
	return ""


static func _sway_reason(state: GameState, rival: String, side: String) -> String:
	var reason := _reason(state, rival in Balance.RIVALS and side in SWAY_SIDES)
	if reason != "":
		return reason
	if rival == state.council.target:
		return "is_target"
	if state.council.sways_used >= Balance.SWAYS_PER_COUNCIL:
		return "no_sways_left"
	if state.influence < Balance.SWAY_PRICE:
		return "no_influence"
	if _side(_lean_now(state, rival)) == side:
		return "no_effect"
	return ""


# --- Leans, sides and votes ---

## C3 and C8. The lean of each rival on a motion, with its parts.
static func _leans(state: GameState, motion: String, target: String,
		sways: Dictionary) -> Array[Dictionary]:
	var leans: Array[Dictionary] = []
	for rival in Balance.RIVALS:
		var start := 0
		var together := 0
		if motion == MotionData.CENSURE_ID:
			start = _censure_lean(state, rival, target)
		else:
			start = _motion(state, motion)["leans"][rival]
			together = _together_lean(state, rival)
		leans.append({
			"rival": rival,
			"start": start,
			"voted_with": together,
			"sway": sways[rival],
			"lean": start + together + sways[rival],
		})
	return leans


static func _leans_now(state: GameState) -> Array[Dictionary]:
	return _leans(state, state.council.motion, state.council.target, state.council.sways)


static func _lean_now(state: GameState, rival: String) -> int:
	return _leans_now(state)[Balance.RIVALS.find(rival)]["lean"]


static func _censure_lean(state: GameState, rival: String, target: String) -> int:
	if rival == target or state.rivals.of(rival)["regard"] < Balance.CENSURE_REGARD_FOR:
		return -1
	return 1


## What having voted together in the last meeting adds.
static func _together_lean(state: GameState, rival: String) -> int:
	if rival not in state.council.voted_with:
		return 0
	var liked: bool = state.rivals.of(rival)["regard"] >= Balance.VOTED_WITH_REGARD
	return Balance.VOTED_WITH_LEAN if liked else 0


## C4.
static func _side(lean: int) -> String:
	if lean > 0:
		return Votes.FOR
	return Votes.AGAINST if lean < 0 else ABSTAIN


## The six Orders and how each stands. Those that vote as the player does are
## undecided.
static func _orders(state: GameState, leans: Array[Dictionary]) -> Array[Dictionary]:
	var sides := {}
	for lean in leans:
		sides[lean["rival"]] = _side(lean["lean"])
	var orders: Array[Dictionary] = []
	for order in state.arenas.ids_of_kind(state, "order"):
		var role := Votes.role(state, order)
		var side := UNDECIDED
		var votes := Balance.ORDER_VOTES
		match role:
			"rival":
				side = sides[order]
				votes = Votes.rival_votes(state, order)
			"unled":
				side = ABSTAIN
		orders.append({"order": order, "role": role, "side": side, "votes": votes})
	return orders


## The ballots if the player votes that way.
static func _ballots(orders: Array[Dictionary], side: String) -> Array[Dictionary]:
	var ballots: Array[Dictionary] = []
	for order in orders:
		ballots.append({
			"who": order["order"],
			"side": side if order["side"] == UNDECIDED else order["side"],
			"votes": order["votes"],
		})
	return ballots


static func _counts(orders: Array[Dictionary]) -> Dictionary:
	var counts := {}
	for side in SIDES:
		counts[side] = Votes.count(_ballots(orders, side))
	return counts


## The rivals who took the side of the player. Abstaining together does not count.
static func _voted_with(ballots: Array[Dictionary], side: String) -> Array[String]:
	var together: Array[String] = []
	for ballot in ballots:
		if side != ABSTAIN and ballot["side"] == side and ballot["who"] in Balance.RIVALS:
			together.append(ballot["who"])
	return together


# --- What can be chosen ---

static func _sway_options(state: GameState) -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	for rival in Balance.RIVALS:
		for side in SWAY_SIDES:
			var reason := _sway_reason(state, rival, side)
			options.append({
				"rival": rival, "side": side, "available": reason == "", "reason": reason,
			})
	return options


static func _censure_options(state: GameState) -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	for rival in Balance.RIVALS:
		var reason := _censure_reason(state, rival)
		var option := {"rival": rival, "available": reason == "", "reason": reason}
		if reason == "":
			# Nobody has been swayed yet, or Censure would not be available.
			var leans := _leans(state, MotionData.CENSURE_ID, rival, state.council.sways)
			option["price"] = _censure_price()
			option["leans"] = leans
			option["counts"] = _counts(_orders(state, leans))
		options.append(option)
	return options


static func _censure_price() -> Dictionary:
	return {"prestige": Balance.CENSURE_PRICE}


# --- Effects ---

## What a motion does if it passes, in the form of the file. For Censure, `who` is the
## target.
static func _effects(state: GameState, motion: String, target: String) -> Array:
	if motion != MotionData.CENSURE_ID:
		return _motion(state, motion)["effects"].duplicate(true)
	return [
		{"what": PLAN, "who": target, "amount": -Balance.CENSURE_PLAN_LOSS},
		{"what": "prestige", "amount": Balance.CENSURE_PRESTIGE},
		{"what": "regard", "who": target, "amount": -Balance.CENSURE_REGARD_LOSS},
	]


## What would change now. How far a plan would go back is secret, so the plan is not
## even read: its entry is made from the rule alone.
static func _changes(state: GameState, effects: Array) -> Array[Dictionary]:
	var changes: Array[Dictionary] = []
	var others := []
	for effect: Dictionary in effects:
		if effect["what"] == PLAN:
			changes.append({
				"who": effect["who"], "what": PLAN, "where": "", "due": effect["amount"],
			})
		else:
			others.append(effect)
	changes.append_array(Effects.foresee(state, Effects.motion_steps(others)))
	return changes


## Effects has no way to change a plan, so that is done here.
static func _apply(state: GameState, effects: Array, why: String) -> void:
	for effect: Dictionary in effects:
		if effect["what"] == PLAN:
			state.change_plan(effect["who"], effect["amount"], why)
		else:
			Effects.apply(state, Effects.motion_steps([effect]), why)


# --- Data and log ---

static func _motion(state: GameState, id: String) -> Dictionary:
	for motion: Dictionary in state.data.motions["motions"]:
		if motion["id"] == id:
			return motion
	return {}


static func _log_motion(state: GameState, who: String) -> void:
	state.game_log.add("motion", who, _why(state.council.motion), {
		"motion": state.council.motion, "target": state.council.target,
	})


static func _why(motion: String) -> String:
	return "motion:" + motion

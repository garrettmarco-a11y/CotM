class_name Tribunal
extends RefCounted
## The Council votes on expelling the player, in place of a motion (T2 to T5, V2 and
## V3 in hub/specs/scrutiny-and-tribunals.md). `for` is for expulsion. Nothing here is
## drawn by chance.

const STEP := "council"
const WHY := "tribunal"
const ENDING := "expelled"
const SURVIVED := "survived"
const ABSTAIN := "abstain"
## The side of the player's own Order.
const NO_VOTE := "no_vote"


## Opens the tribunal. Nothing is used up of the motions.
static func begin(state: GameState) -> void:
	state.council.clear_meeting()
	state.scrutiny.sitting = true
	state.game_log.add("tribunal", GameState.PLAYER, WHY, {"survived": state.scrutiny.survived})


## Command. Makes a rival who would vote to expel abstain.
static func sway(state: GameState, rival: String, side: String) -> Dictionary:
	var reason := _sway_reason(state, rival, side)
	if reason != "":
		return Answers.refuse(reason)
	var why := "sway:" + rival
	var before := _lean(state, rival)
	state.change_influence(-Balance.SWAY_PRICE, why)
	state.council.sways[rival] -= Balance.SWAY_LEAN
	state.council.sways_used += 1
	state.game_log.add("sway", rival, why, {"before": before, "after": _lean(state, rival)})
	return Answers.ok()


## Command. Counts the votes. Ends the game if the player is expelled, and otherwise
## the step.
static func call_vote(state: GameState) -> Dictionary:
	var reason := _meeting_reason(state, true)
	if reason != "":
		return Answers.refuse(reason)
	var ballots := _ballots(state)
	var count := Votes.count(ballots)
	state.game_log.add("verdict", GameState.PLAYER, WHY, {
		"ballots": ballots,
		"votes_for": count["votes_for"],
		"votes_against": count["votes_against"],
		"expelled": count["passes"],
	})
	state.council.clear_meeting()
	state.council.voted_with.clear()
	state.scrutiny.sitting = false
	if count["passes"]:
		state.finish(ENDING)
		return Answers.ok()
	Effects.apply(state, _if_not_expelled(state), WHY)
	state.scrutiny.survived += 1
	state.step_over = true
	return Answers.ok()


## V2. The votes as they stand, or as they would be if a tribunal were held now.
## Empty before the player has an Order.
static func read(state: GameState) -> Dictionary:
	if state.wizard == null or state.wizard.order == "":
		return {}
	var sitting := state.scrutiny.sitting
	var rivals: Array[Dictionary] = []
	var options: Array[Dictionary] = []
	for rival in state.rivals.ids():
		rivals.append({
			"rival": rival,
			"regard": state.rivals.of(rival)["regard"],
			"lean": _lean(state, rival),
			"swayed": _is_swayed(state, rival),
		})
		if sitting:
			var reason := _sway_reason(state, rival, Votes.AGAINST)
			options.append({"rival": rival, "available": reason == "", "reason": reason})
	var count := Votes.count(_ballots(state))
	return {
		"sitting": sitting,
		"orders": _orders(state),
		"rivals": rivals,
		"survived_votes": _survived_votes(state),
		"votes_for": count["votes_for"],
		"votes_against": count["votes_against"],
		"expelled": count["passes"],
		"changes": Effects.foresee(state, _if_not_expelled(state)),
		"sways_left": Balance.SWAYS_PER_COUNCIL - state.council.sways_used if sitting else 0,
		"sway_options": options,
	}


## Why no command of a tribunal can be given now, or "".
static func _meeting_reason(state: GameState, known: bool) -> String:
	var reason := Answers.general(state, STEP, known)
	if reason == "" and not state.scrutiny.sitting:
		return "no_tribunal"
	return reason


## T4. For the option and the command alike.
static func _sway_reason(state: GameState, rival: String, side: String) -> String:
	var known := rival in Balance.RIVALS and side in [Votes.FOR, Votes.AGAINST]
	var reason := _meeting_reason(state, known)
	if reason != "":
		return reason
	if state.council.sways_used >= Balance.SWAYS_PER_COUNCIL:
		return "no_sways_left"
	if state.influence < Balance.SWAY_PRICE:
		return "no_influence"
	if side == Votes.FOR or _lean(state, rival) <= 0:
		return "no_effect"
	return ""


## The sways of an ordinary meeting say nothing about a tribunal.
static func _is_swayed(state: GameState, rival: String) -> bool:
	return state.scrutiny.sitting and state.council.sways[rival] != 0


## 1 to expel, -1 against it, 0 when swayed.
static func _lean(state: GameState, rival: String) -> int:
	if _is_swayed(state, rival):
		return 0
	return 1 if state.rivals.of(rival)["regard"] <= Balance.TRIBUNAL_EXPEL_REGARD else -1


## T3. The six Orders as {order, role, side, votes}. One that abstains has the votes
## it does not use.
static func _orders(state: GameState) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for order in state.arenas.ids_of_kind(state, "order"):
		var role := Votes.role(state, order)
		var side := ABSTAIN
		var votes := Balance.ORDER_VOTES
		match role:
			"player":
				side = NO_VOTE
				votes = 0
			"rival":
				var lean := _lean(state, order)
				if lean != 0:
					side = Votes.FOR if lean > 0 else Votes.AGAINST
				votes = Votes.rival_votes(state, order)
			"follows":
				side = Votes.AGAINST
		list.append({"order": order, "role": role, "side": side, "votes": votes})
	return list


## T5. One for each Order that may vote, then one for the tribunals survived.
static func _ballots(state: GameState) -> Array[Dictionary]:
	var ballots: Array[Dictionary] = []
	for entry in _orders(state):
		if entry["side"] != NO_VOTE:
			ballots.append({"who": entry["order"], "side": entry["side"], "votes": entry["votes"]})
	var survived_votes := _survived_votes(state)
	if survived_votes > 0:
		ballots.append({"who": SURVIVED, "side": Votes.FOR, "votes": survived_votes})
	return ballots


static func _survived_votes(state: GameState) -> int:
	return state.scrutiny.survived * Balance.TRIBUNAL_SURVIVED_VOTES


## What staying brings, as steps for Effects. Scrutiny only ever falls.
static func _if_not_expelled(state: GameState) -> Array[Dictionary]:
	return Effects.steps({
		"scrutiny": mini(Balance.TRIBUNAL_SCRUTINY_AFTER - state.scrutiny.value, 0),
		"prestige": -Balance.TRIBUNAL_PRESTIGE_LOSS,
	})

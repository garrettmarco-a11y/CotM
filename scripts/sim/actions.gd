class_name Actions
extends RefCounted
## The list of actions, and passing one on to the class that has it (A1 in
## hub/specs/season-and-stances.md).

const STEP := "actions"


## The entries of every action, in the order of A1. Without `foresee` they have no
## `outcomes` and no `after`, which takes far less time.
static func list(state: GameState, foresee: bool = true) -> Array[Dictionary]:
	var all: Array[Dictionary] = []
	all.append_array(Invest.entries(state, foresee))
	all.append_array(Challenges.entries(state, foresee))
	all.append_array(Agenda.entries(state, foresee))
	all.append_array(RivalActions.entries(state, foresee))
	all.append_array(GeneralActions.entries(state, foresee))
	return all


## Command.
static func act(state: GameState, id: String, choice: String, boosts: int) -> Dictionary:
	if id == Invest.ID:
		return Invest.act(state, id, choice, boosts)
	if id == Challenges.TAKE:
		return Challenges.act(state, id, choice, boosts)
	if id == Agenda.ACTION:
		return Agenda.act(state, id, choice, boosts)
	if id in RivalActions.IDS:
		return RivalActions.act(state, id, choice, boosts)
	if id in GeneralActions.CHOICES:
		return GeneralActions.act(state, id, choice, boosts)
	return Answers.refuse(Answers.general(state, STEP, false))

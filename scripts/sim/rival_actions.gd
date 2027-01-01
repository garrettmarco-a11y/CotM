class_name RivalActions
extends RefCounted
## The two actions that concern one rival: assess them and court them (A1 and A2 in
## hub/specs/rivals.md).
##
## act() draws and changes nothing itself; apply() changes and draws nothing.

const ASSESS := "assess"
const COURT := "court"
## In the order they are shown.
const IDS: Array[String] = [ASSESS, COURT]
const STEP := "actions"


## One entry for each action and rival, with `preview` and `outcomes`. Both are empty
## before there is a wizard. That of Assess has the Evidence, not what it teaches.
## `outcomes` is left out without `foresee`.
static func entries(state: GameState, foresee: bool = true) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for id in IDS:
		var preview := _preview(state, id) if state.wizard != null else {}
		for rival in state.rivals.ids():
			var entry := Answers.entry(id, rival, _reason(state, id, rival))
			entry["preview"] = preview.duplicate(true)
			if foresee:
				entry["outcomes"] = GeneralActions.roll_outcomes(state, entry["preview"], rival)
			list.append(entry)
	return list


## Command. `choice` is the rival. Gives {ok, reason}.
static func act(state: GameState, id: String, choice: String, boosts: int) -> Dictionary:
	var reason := _reason(state, id, choice)
	if reason != "":
		return Answers.refuse(reason)
	var preview := _preview(state, id)
	if not Rolls.boosts_ok(preview, boosts):
		return Answers.refuse("bad_boosts")
	apply(state, id, choice, Rolls.roll(state, preview, boosts))
	return Answers.ok()


## Everything that follows from the roll, for an action that act() accepts.
static func apply(state: GameState, id: String, choice: String, result: Dictionary) -> void:
	var why := "action:" + id
	state.spend_action(Balance.ACTION_COST, why)
	Rolls.settle(state, result, id, why)
	if result["success"]:
		Effects.apply(state, Effects.steps(_gives(id), "", choice), why)


## Why this cannot be done now, or "". For the entry and the command alike.
static func _reason(state: GameState, id: String, choice: String) -> String:
	var known := id in IDS and choice in state.rivals.ids()
	var reason := Answers.general(state, STEP, known, Balance.ACTION_COST)
	if reason != "":
		return reason
	var record := state.rivals.of(choice)
	if id == ASSESS and record["finished"]:
		return "finished"
	if id == COURT and record["regard"] >= Balance.REGARD_MAX:
		return "at_limit"
	return ""


## The same for every rival, so it tells nothing about one.
static func _preview(state: GameState, id: String) -> Dictionary:
	if id == ASSESS:
		return Rolls.preview(state, "foresight", {"difficulty": Balance.ASSESS_DIFFICULTY},
				{"purpose": "assess", "on_success": _gives(id)})
	return Rolls.preview(state, "charisma", {"difficulty": Balance.COURT_DIFFICULTY},
			{"on_success": _gives(id)})


## What a success gives, by id.
static func _gives(id: String) -> Dictionary:
	return {"clue": Balance.ASSESS_GAIN} if id == ASSESS else {"regard": Balance.COURT_GAIN}

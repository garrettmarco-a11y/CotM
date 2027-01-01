class_name GeneralActions
extends RefCounted
## The four actions that need nobody else: gather, gather Allies, do a public service
## and lie low (A3 to A6 in hub/specs/season-and-stances.md).

const STEP := "actions"
## Action to its choices, both in the order they are shown.
const CHOICES := {
	"gather": ["aether", "resources"],
	"gather_allies": [""],
	"public_service": ["charisma", "foresight"],
	"lie_low": [""],
}


## One entry for each action and choice: with `preview` for a roll, otherwise with
## `gives` and `after`. Before there is a wizard, `preview`, `gives` and `after` are
## empty.
static func entries(state: GameState) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for id: String in CHOICES:
		for choice: String in CHOICES[id]:
			var entry := Answers.entry(id, choice, _reason(state, id, choice))
			var ready := state.wizard != null
			if _trait_of(id, choice) != "":
				entry["preview"] = _preview(state, id, choice) if ready else {}
			else:
				entry["gives"] = _gives(state, id, choice) if ready else {}
				entry["after"] = _after(state, entry["gives"])
			list.append(entry)
	return list


## Command. Draws the dice, if there are any, and has apply() do the rest.
static func act(state: GameState, id: String, choice: String, boosts: int) -> Dictionary:
	var reason := _reason(state, id, choice)
	if reason != "":
		return Answers.refuse(reason)
	var preview := _preview(state, id, choice)
	if not Rolls.boosts_ok(preview, boosts):
		return Answers.refuse("bad_boosts")
	var result := {} if preview.is_empty() else Rolls.roll(state, preview, boosts)
	apply(state, id, choice, result)
	return Answers.ok()


## Everything that follows, for an action that was accepted. Draws nothing. `result`
## is {} for an action without a roll, which always works.
static func apply(state: GameState, id: String, choice: String, result: Dictionary) -> void:
	var why := "action:" + id
	state.spend_action(Balance.ACTION_COST, why)
	Rolls.settle(state, result, id, why)
	if result.get("success", true):
		Effects.apply(state, Effects.steps(_gives(state, id, choice)), why)


## Why this cannot be done now, or "". For the entry and the command alike.
static func _reason(state: GameState, id: String, choice: String) -> String:
	var reason := Answers.general(state, STEP, choice in CHOICES.get(id, []), Balance.ACTION_COST)
	if reason != "":
		return reason
	if id == "lie_low":
		return "no_scrutiny" if state.scrutiny.value <= Balance.SCRUTINY_MIN else ""
	for what: String in _gives(state, id, choice):
		if state.wizard.held(what) >= Balance.BACKGROUND_MAX:
			return "at_limit"
	return ""


## The trait that is rolled, or "" for an action without a roll.
static func _trait_of(id: String, choice: String) -> String:
	match id:
		"gather_allies":
			return "charisma"
		"public_service":
			return choice
	return ""


## {} for an action without a roll.
static func _preview(state: GameState, id: String, choice: String) -> Dictionary:
	var trait_id := _trait_of(id, choice)
	if trait_id == "":
		return {}
	var difficulty := (Balance.GATHER_ALLIES_DIFFICULTY if id == "gather_allies"
			else Balance.PUBLIC_SERVICE_DIFFICULTY)
	return Rolls.preview(state, trait_id, {"difficulty": difficulty},
			{"on_success": _gives(state, id, choice)})


## What the action gives when it works, by id, before any limit.
static func _gives(state: GameState, id: String, choice: String) -> Dictionary:
	match id:
		"gather":
			var bonus := state.wizard.gather_bonus() if choice == "aether" else 0
			return {choice: Balance.GATHER_GAIN + bonus}
		"gather_allies":
			return {"allies": Balance.GATHER_ALLIES_GAIN}
		"public_service":
			return {"prestige": Balance.PUBLIC_SERVICE_GAIN}
		"lie_low":
			return {"scrutiny": -Balance.LIE_LOW_SCRUTINY}
	return {}


## The numbers that would be left, by id.
static func _after(state: GameState, gives: Dictionary) -> Dictionary:
	var after := {}
	for change in Effects.foresee(state, Effects.steps(gives)):
		after[change["what"]] = change["after"]
	return after

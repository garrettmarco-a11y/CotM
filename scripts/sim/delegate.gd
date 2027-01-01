class_name Delegate
extends RefCounted
## Step 4 of a season: one free Apprenti may earn something (S4 in
## hub/specs/season-and-stances.md).

const STEP := "delegate"
const ID := "delegate"
const WHY := "delegate"
## What can be earned, in the order it is shown.
const CHOICES: Array[String] = ["aether", "resources"]


## Command. Earns one of CHOICES, makes an Apprenti busy and ends the step.
static func run(state: GameState, what: String) -> Dictionary:
	var reason := _reason(state, what)
	if reason != "":
		return Answers.refuse(reason)
	state.change_background(what, Balance.DELEGATE_GAIN, WHY)
	state.make_busy(1, WHY)
	state.step_over = true
	return Answers.ok()


## Command. Ends the step and changes nothing else.
static func skip(state: GameState) -> Dictionary:
	var reason := Answers.general(state, STEP, true)
	if reason != "":
		return Answers.refuse(reason)
	state.step_over = true
	return Answers.ok()


## One entry for each of CHOICES, with `gives` and `after`. `after` is empty before
## there is a wizard.
static func entries(state: GameState) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for what in CHOICES:
		var entry := Answers.entry(ID, what, _reason(state, what))
		entry["gives"] = {what: Balance.DELEGATE_GAIN}
		entry["after"] = {}
		if state.wizard != null:
			entry["after"][what] = GameState.hold(what, "",
					state.wizard.held(what) + Balance.DELEGATE_GAIN)
		list.append(entry)
	return list


## Why this cannot be done now, or "". For the entry and the command alike.
static func _reason(state: GameState, what: String) -> String:
	var reason := Answers.general(state, STEP, what in CHOICES)
	if reason != "":
		return reason
	if state.wizard.held(Wizard.APPRENTI) == 0:
		return "none_held"
	if state.wizard.free_apprenti() == 0:
		return "all_busy"
	if state.wizard.held(what) >= Balance.BACKGROUND_MAX:
		return "at_limit"
	return ""

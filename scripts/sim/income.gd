class_name Income
extends RefCounted
## Step 1 of a season: what arrives before anything is chosen (S3 in
## hub/specs/season-and-stances.md, H9 in challenges.md, R7 in
## arenas-and-influence.md).

const APPRENTI_RETURN := "apprenti_return"
const LASTING_INCOME := "aether_income"


## All of Income in the order of S3, each part held to its limit at once. Ends the
## step.
static func run(state: GameState) -> void:
	state.return_apprenti(APPRENTI_RETURN)
	_take_stance(state)
	for benefit in state.arenas.benefits_due():
		Effects.apply(state, Effects.steps({benefit["what"]: benefit["amount"]}),
				"arena:" + benefit["arena"])
	state.change_background("aether", state.challenges.aether_income, LASTING_INCOME)
	state.step_over = true


static func _take_stance(state: GameState) -> void:
	var stance: Dictionary = Balance.STANCES[state.stance]
	var why := "stance:" + state.stance
	state.set_actions(stance["actions"], why)
	state.set_influence(stance["influence"], why)
	state.change_background("aether", stance["aether"], why)
	if stance["gift"] > 0:
		state.change_background(state.gift, stance["gift"], why)
	state.change_scrutiny(stance["scrutiny"], why)

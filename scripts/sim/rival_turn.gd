class_name RivalTurn
extends RefCounted
## Step 7 of a season: each rival invests and works on their plan, and then one of
## them may scheme (S1 to S5 and K3 in hub/specs/rivals.md).
##
## run() draws and changes nothing itself; act() and scheme() change and draw nothing.
## What a plan rolls and how far it is goes only to the secret log.

const PLAYER_TRAIT := "foresight"


## S1. The whole step, which is over afterwards.
static func run(state: GameState) -> void:
	for rival in state.rivals.ids():
		if state.rivals.of(rival)["finished"]:
			continue
		var arenas := _arenas_used(state, rival)
		var arena: String = arenas[state.rng.randi_range(0, arenas.size() - 1)]
		act(state, rival, arena, Dice.draw(Balance.RIVAL_DICE, state.rng))
	var schemer := state.rivals.schemer()
	if schemer != "":
		var dice := Dice.draw(Balance.RIVAL_DICE, state.rng)
		var player_dice := Dice.draw(_scheme_preview(state)["opponent_dice"], state.rng)
		scheme(state, schemer, dice, player_dice)
	state.step_over = true


## S2 and S3 for one rival who is not finished. `arena` is one that their Agenda uses,
## and `dice` are the RIVAL_DICE faces for the plan.
static func act(state: GameState, rival: String, arena: String, dice: Array) -> void:
	var why := "rival:" + rival
	state.change_arena(rival, arena, Balance.RIVAL_INVEST, why)

	var preview := Dice.preview({
		"base": Balance.RIVAL_DICE,
		"difficulty": Balance.PLAN_DIFFICULTY,
	})
	var result := Dice.resolve(preview, 0, dice)
	state.game_log.add("roll", rival, why, {"result": result}, true)
	if not result["success"]:
		return
	state.change_plan(rival, Balance.PLAN_GAIN, why)
	var record := state.rivals.of(rival)
	if record["plan"] >= Balance.PLAN_GOAL:
		record["finished"] = true
		state.game_log.add("agenda_finished", rival, why, {"agenda": record["agenda"]})
		state.change_background("prestige", Balance.FINISHED_RIVAL_PRESTIGE, why)


## S4. One scheme by the given rival. `player_dice` are as many faces as the player has
## dice against it now.
static func scheme(state: GameState, rival: String, dice: Array, player_dice: Array) -> void:
	var why := "scheme:" + rival
	var preview := _scheme_preview(state)
	var result := Dice.resolve(preview, 0, dice, player_dice)
	state.game_log.add("roll", rival, why, {
		"result": result,
		"opponent": Arenas.PLAYER,
		"opponent_parts": preview["opponent_parts"],
	})
	if not result["success"]:
		return
	var arena := state.arenas.strongest_arena(Arenas.PLAYER)
	if arena != "":
		state.change_arena(Arenas.PLAYER, arena, Balance.SCHEME_INFLUENCE, why)
	state.change_scrutiny(Balance.SCHEME_SCRUTINY, why)


## The opposed roll as it would be now, with the rival as the roller.
static func _scheme_preview(state: GameState) -> Dictionary:
	return Dice.preview({
		"base": Balance.RIVAL_DICE,
		"opponent": {
			"trait_id": PLAYER_TRAIT,
			"base": state.wizard.value(PLAYER_TRAIT),
			"modifiers": Rolls.modifiers(state, PLAYER_TRAIT, "scheme"),
		},
	})


## The arenas that a rival's Agenda uses, in the order of the data. Secret.
static func _arenas_used(state: GameState, rival: String) -> Array:
	var id: String = state.rivals.of(rival)["agenda"]
	for agenda: Dictionary in state.data.agendas["agendas"]:
		if agenda["id"] == id:
			return agenda["rival_arenas"]
	return []

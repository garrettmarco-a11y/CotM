class_name Rolls
extends RefCounted
## Every roll the player makes: its modifiers, its preview, the draw, and what
## follows from it: boosts and Backlash (R6 in hub/specs/dice-and-boosts.md, T1 in
## season-and-stances.md, B1 to B4 in scrutiny-and-tribunals.md).

## Purpose of a roll to the field of a Stance with dice for that purpose only.
const PURPOSE_DICE := {"assess": "assess_dice", "scheme": "scheme_dice"}


## The modifiers in force, as {source, amount}: Order, Stance, arena. No zeros.
static func modifiers(state: GameState, trait_id: String, purpose: String = "") -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var order_dice := state.wizard.order_dice(trait_id)
	if order_dice != 0:
		found.append({"source": "order:" + state.wizard.order, "amount": order_dice})
	var stance: Dictionary = Balance.STANCES.get(state.stance, {})
	var stance_dice: int = (stance.get("dice", {}).get(trait_id, 0)
			+ stance.get(PURPOSE_DICE.get(purpose, ""), 0))
	if stance_dice != 0:
		found.append({"source": "stance:" + state.stance, "amount": stance_dice})
	found.append_array(state.arenas.dice(trait_id))
	return found


## What the player is shown before committing. `need` is {difficulty} or {opponent}.
## `extra` may have purpose, boost_limit, price, on_success and on_failure. Empty if
## Dice does not accept it.
static func preview(state: GameState, trait_id: String, need: Dictionary,
		extra: Dictionary = {}) -> Dictionary:
	var request := need.duplicate(true)
	for field: String in ["boost_limit", "price", "on_success", "on_failure"]:
		if extra.has(field):
			request[field] = extra[field]
	request["trait_id"] = trait_id
	request["base"] = state.wizard.value(trait_id)
	request["modifiers"] = modifiers(state, trait_id, extra.get("purpose", ""))
	request["held"] = state.wizard.held(Balance.BOOST_BACKGROUND.get(trait_id, ""))
	request["busy"] = state.wizard.busy
	var made := Dice.preview(request)
	if not made.is_empty():
		made["backlash_scrutiny"] = _backlash_scrutiny(state, trait_id, made["price"])
	return made


## Whether that number of boosts can be used. Without a roll only 0 can.
static func boosts_ok(made: Dictionary, boosts: int) -> bool:
	return boosts >= 0 and boosts <= made.get("boosts_available", 0)


## Draws and changes nothing.
static func roll(state: GameState, made: Dictionary, boosts: int) -> Dictionary:
	return Dice.roll(made, boosts, state.rng)


## What follows from a roll by the player, before its success or failure: pays the
## boosts, logs the roll and applies Backlash. `id` stands after "boost:". Does
## nothing for an empty result, which is an action without a roll.
static func settle(state: GameState, result: Dictionary, id: String, why: String,
		extra: Dictionary = {}) -> void:
	if result.is_empty():
		return
	if result["spent"] > 0:
		state.change_background(result["boost_background"], -result["spent"], "boost:" + id)
	if result["made_busy"] > 0:
		state.make_busy(result["made_busy"], "boost:" + id)
	var fields := {"result": result}
	fields.merge(extra)
	state.game_log.add("roll", Arenas.PLAYER, why, fields)
	if result["backlash"]:
		state.change_scrutiny(Balance.BACKLASH_SCRUTINY, "backlash")


## Scrutiny once the price is paid, and that after a Backlash.
static func _backlash_scrutiny(state: GameState, trait_id: String, price: Dictionary) -> Dictionary:
	if trait_id != Dice.BACKLASH_TRAIT:
		return {}
	var before := GameState.hold("scrutiny", "", state.scrutiny.value + int(price.get("scrutiny", 0)))
	return {
		"before": before,
		"after": GameState.hold("scrutiny", "", before + Balance.BACKLASH_SCRUTINY),
	}

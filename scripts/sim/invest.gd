class_name Invest
extends RefCounted
## The action Invest and its contests (R3, R4, R9 and R11 in
## hub/specs/arenas-and-influence.md).
##
## act() draws and changes nothing itself; apply() changes and draws nothing. What an
## entry shows and what apply() does come from the same functions.

const ID := "invest"
const STEP := "actions"
const WHY := "action:" + ID
const TRAIT := "charisma"


## One entry for each arena and amount, in the order of the arenas and then by amount.
static func entries(state: GameState) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for arena in Balance.ARENAS:
		for amount in range(1, Balance.INVEST_MAX + 1):
			list.append(_entry(state, arena, amount))
	return list


## `choice` is "<arena>:<amount>". Gives {ok, reason}.
static func act(state: GameState, id: String, choice: String, boosts: int) -> Dictionary:
	var chosen := _chosen(choice) if id == ID else {}
	var reason := _reason(state, chosen)
	if reason != "":
		return Answers.refuse(reason)
	var preview := {}
	if contested_by(state, chosen["arena"]) != "":
		preview = _preview(state, chosen["arena"], chosen["amount"])
	if not Rolls.boosts_ok(preview, boosts):
		return Answers.refuse("bad_boosts")
	var result := {} if preview.is_empty() else Rolls.roll(state, preview, boosts)
	apply(state, id, choice, result)
	return Answers.ok()


## Carries out an investment that act() accepts. `result` is that of the contest, or
## {} if there is none.
static func apply(state: GameState, _id: String, choice: String, result: Dictionary) -> void:
	var chosen := _chosen(choice)
	var arena: String = chosen["arena"]
	var amount: int = chosen["amount"]
	# Who contests, and what goes in, are decided on the numbers before anything is paid.
	var rival := contested_by(state, arena)
	var won: bool = rival == "" or result["success"]
	var outcome := _outcome(state, arena, amount, rival, won)

	state.spend_action(Balance.ACTION_COST, WHY)
	state.pay({"influence": amount}, WHY)
	if rival != "":
		Rolls.settle(state, result, ID, WHY, {"opponent": rival})
	state.game_log.add("invest", Arenas.PLAYER, WHY, {
		"arena": arena,
		"amount": amount,
		"contested_by": rival,
		"won": won,
		"goes_in": outcome["goes_in"],
		"wasted": outcome["wasted"],
	})
	state.change_arena(Arenas.PLAYER, arena, _due(amount, won), WHY)
	if rival != "":
		state.change_regard(rival, Balance.CONTEST_REGARD, WHY)


## R4. The rival who would contest an investment in an arena now, or "".
static func contested_by(state: GameState, arena: String) -> String:
	var rival := state.arenas.strongest_rival(arena)
	if rival == "":
		return ""
	var needed := maxi(Balance.CONTEST_MIN, state.arenas.of(Arenas.PLAYER, arena))
	return rival if state.arenas.of(rival, arena) >= needed else ""


static func _entry(state: GameState, arena: String, amount: int) -> Dictionary:
	var choice := _choice(arena, amount)
	var entry := Answers.entry(ID, choice, _reason(state, _chosen(choice)))
	var rival := contested_by(state, arena)
	var success := _outcome(state, arena, amount, rival, true)
	entry["contested_by"] = rival
	entry["outcomes"] = {"success": success}
	if rival != "":
		entry["outcomes"]["failure"] = _outcome(state, arena, amount, rival, false)
		entry["preview"] = _preview(state, arena, amount)
	else:
		entry["gives"] = {"invest": amount}
		entry["after"] = {
			"invest": success["arena_after"],
			"influence": GameState.hold("influence", "", state.influence - amount),
		}
	return entry


## The first reason why an investment is refused, or "". `chosen` is {} for a choice
## that does not exist.
static func _reason(state: GameState, chosen: Dictionary) -> String:
	var reason := Answers.general(state, STEP, not chosen.is_empty(), Balance.ACTION_COST)
	if reason != "":
		return reason
	if state.influence == 0:
		return "no_influence"
	if chosen["amount"] > state.influence:
		return "not_enough"
	if state.arenas.of(Arenas.PLAYER, chosen["arena"]) >= Balance.ARENA_MAX:
		return "at_limit"
	return ""


## The contest. The amounts in it are those before limits. {} while there is no wizard
## to roll, when the list can be read but nothing can be done.
static func _preview(state: GameState, arena: String, amount: int) -> Dictionary:
	if state.wizard == null:
		return {}
	return Rolls.preview(state, TRAIT, {"opponent": {"base": Balance.RIVAL_DICE}}, {
		"price": {"influence": amount},
		"on_success": {"invest": _due(amount, true), "regard": Balance.CONTEST_REGARD},
		"on_failure": {"invest": _due(amount, false), "regard": Balance.CONTEST_REGARD},
	})


## R9. What an investment would leave, within the limits. `rival` is who contests it.
static func _outcome(state: GameState, arena: String, amount: int, rival: String,
		won: bool) -> Dictionary:
	var numbers: Dictionary = state.arenas.influence[arena].duplicate()
	var before: int = numbers[Arenas.PLAYER]
	var after := GameState.hold("influence", arena, before + _due(amount, won))
	numbers[Arenas.PLAYER] = after
	var outcome := {
		"goes_in": after - before,
		"wasted": amount - (after - before),
		"arena_after": after,
		"leader_after": state.arenas.leader(arena, {arena: numbers}),
	}
	if rival != "":
		outcome["regard_after"] = GameState.hold(
				"regard", "", state.value(rival, "regard", "") + Balance.CONTEST_REGARD)
	return outcome


## How much of the amount should go in, before the limit of the arena.
static func _due(amount: int, won: bool) -> int:
	@warning_ignore("integer_division")
	return amount if won else amount / Balance.CONTEST_LOSS_DIVISOR


static func _choice(arena: String, amount: int) -> String:
	return "%s:%d" % [arena, amount]


## {arena, amount} of a choice, or {} if it is not one of those in the list.
static func _chosen(choice: String) -> Dictionary:
	for arena in Balance.ARENAS:
		for amount in range(1, Balance.INVEST_MAX + 1):
			if choice == _choice(arena, amount):
				return {"arena": arena, "amount": amount}
	return {}

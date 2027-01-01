class_name ArenaReport
extends RefCounted
## What is shown of each arena (R10 in hub/specs/arenas-and-influence.md). Nothing in
## it is secret, and why a rival invested somewhere is never in it.

## Put after the id of a trait, for a benefit that is dice on that trait.
const DICE_SUFFIX := "_dice"


## One report for each arena, in order. All of it is a copy.
static func read(state: GameState) -> Array[Dictionary]:
	var reports: Array[Dictionary] = []
	for arena in Balance.ARENAS:
		reports.append({
			"id": arena,
			"kind": state.data.names[arena]["kind"],
			"influence": state.arenas.influence[arena].duplicate(),
			"leader": state.arenas.leader(arena),
			"benefit": _benefit(arena),
			"last_season": _last_season(state, arena),
			"leader_from": state.arenas.leader(arena, state.arenas.last_start),
			"leader_to": state.arenas.leader(arena, state.arenas.this_start),
		})
	return reports


## What leading the arena gives the player, by id. Empty for one that gives nothing.
static func _benefit(arena: String) -> Dictionary:
	var given: Dictionary = Balance.ARENA_BENEFITS.get(arena, {})
	var benefit: Dictionary = given.get("income", {}).duplicate()
	var dice: Dictionary = given.get("dice", {})
	for trait_id: String in dice:
		benefit[trait_id + DICE_SUFFIX] = dice[trait_id]
	return benefit


## How much each magus gained or lost between the last two beginnings of a season.
static func _last_season(state: GameState, arena: String) -> Dictionary:
	var changes := {}
	for magus in Arenas.magi():
		changes[magus] = (state.arenas.this_start[arena][magus]
				- state.arenas.last_start[arena][magus])
	return changes

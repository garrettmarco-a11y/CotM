class_name Arenas
extends RefCounted
## The Influence of every magus in every arena, who leads, and what leading gives
## (R1 and R6 to R8 in hub/specs/arenas-and-influence.md).
##
## change() and place_start() hold to the limits, log nothing and give {ok, amount}.
## In a game only GameState calls them.

const PLAYER := "player"

## Arena to magus to number, with zeros.
var influence: Dictionary = _empty_table()
## The same as it was when this season began, and the season before.
var this_start: Dictionary = _empty_table()
var last_start: Dictionary = _empty_table()


## The magi, the player first and then the rivals in table order.
static func magi() -> Array[String]:
	var ids: Array[String] = [PLAYER]
	ids.append_array(Balance.RIVALS)
	return ids


func of(who: String, arena: String) -> int:
	return influence.get(arena, {}).get(who, 0)


## R6. Who leads an arena, or "". `table` has the form of `influence`.
func leader(arena: String, table: Dictionary = influence) -> String:
	var numbers: Dictionary = table.get(arena, {})
	var most := 0
	var who := ""
	for magus: String in numbers:
		if numbers[magus] > most:
			most = numbers[magus]
			who = magus
		elif numbers[magus] == most:
			who = ""
	return who if most >= Balance.LEAD_MIN else ""


## The rival with the most in an arena, the first in table order on a tie, or ""
## if no rival has any.
func strongest_rival(arena: String) -> String:
	var strongest := ""
	for rival in Balance.RIVALS:
		if of(rival, arena) > (of(strongest, arena) if strongest != "" else 0):
			strongest = rival
	return strongest


## R7. The modifiers for a trait from the arenas the player leads.
func dice(trait_id: String) -> Array[Dictionary]:
	var modifiers: Array[Dictionary] = []
	for arena in Balance.ARENAS:
		var amount: int = Balance.ARENA_BENEFITS.get(arena, {}).get("dice", {}).get(trait_id, 0)
		if amount != 0 and leader(arena) == PLAYER:
			modifiers.append({"source": "arena:" + arena, "amount": amount})
	return modifiers


## R7. What Income brings from the arenas the player leads, as {arena, what, amount}.
func benefits_due() -> Array[Dictionary]:
	var due: Array[Dictionary] = []
	for arena in Balance.ARENAS:
		var income: Dictionary = Balance.ARENA_BENEFITS.get(arena, {}).get("income", {})
		if income.is_empty() or leader(arena) != PLAYER:
			continue
		for what: String in income:
			due.append({"arena": arena, "what": what, "amount": income[what]})
	return due


## The arenas of one kind, in the order of R1.
func ids_of_kind(state: GameState, kind: String) -> Array[String]:
	var ids: Array[String] = []
	for arena in Balance.ARENAS:
		if state.data.names[arena]["kind"] == kind:
			ids.append(arena)
	return ids


## Where a magus has the most, the first in the order of R1 on a tie, or "" if they
## have none anywhere (S4 in hub/specs/rivals.md).
func strongest_arena(who: String) -> String:
	var strongest := ""
	var most := 0
	for arena in Balance.ARENAS:
		if of(who, arena) > most:
			most = of(who, arena)
			strongest = arena
	return strongest


func begin_season() -> void:
	last_start = this_start
	this_start = influence.duplicate(true)


func change(who: String, arena: String, amount: int) -> Dictionary:
	return _add(influence, who, arena, amount)


## Starting Influence counts as having always been there.
func place_start(who: String, arena: String, amount: int) -> Dictionary:
	_add(this_start, who, arena, amount)
	_add(last_start, who, arena, amount)
	return _add(influence, who, arena, amount)


func snapshot() -> Dictionary:
	return {
		"influence": influence.duplicate(true),
		"this_start": this_start.duplicate(true),
		"last_start": last_start.duplicate(true),
	}


static func _add(table: Dictionary, who: String, arena: String, amount: int) -> Dictionary:
	if not table.has(arena) or not table[arena].has(who):
		return {"ok": false, "amount": 0}
	var before: int = table[arena][who]
	table[arena][who] = clampi(before + amount, Balance.ARENA_MIN, Balance.ARENA_MAX)
	return {"ok": true, "amount": table[arena][who] - before}


static func _empty_table() -> Dictionary:
	var table := {}
	for arena in Balance.ARENAS:
		table[arena] = {}
		for magus in magi():
			table[arena][magus] = 0
	return table

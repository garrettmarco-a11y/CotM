class_name Effects
extends RefCounted
## One way to apply, and to foresee, what something gives (H8 in
## hub/specs/challenges.md, C9 in council-and-motions.md).
##
## A step is {what, amount, where, who}, and at_least where there is one. `what` is a
## name from the log. `who` is a magus, or one of the words below.

## Everyone with Influence in the arena; everyone with the most there; the rival
## with the highest Regard.
const PRESENT := "present"
const MOST := "most"
const HIGHEST := "highest"


## The steps of effects written as id to amount. `place` is the arena of `invest`,
## and `rival` the one whom `clue` and `regard` concern.
static func steps(effects: Dictionary, place: String = "", rival: String = "") -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for id: String in effects:
		var step := {"what": id, "amount": int(effects[id]), "where": "", "who": Arenas.PLAYER}
		match id:
			"invest":
				step["what"] = "influence"
				step["where"] = place
			"clue":
				step["what"] = "evidence"
				step["who"] = rival
			"regard":
				step["who"] = rival
		list.append(step)
	return list


## The steps of the `effects` of a motion.
static func motion_steps(effects: Array) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for effect: Dictionary in effects:
		var step := {
			"what": effect["what"],
			"amount": int(effect["amount"]),
			"where": effect.get("where", ""),
			"who": effect.get("who", Arenas.PLAYER),
		}
		if effect.has("at_least"):
			step["at_least"] = int(effect["at_least"])
		list.append(step)
	return list


## Applies the steps one after another. Whom a step concerns is decided at its turn.
static func apply(state: GameState, list: Array, why: String) -> void:
	for step: Dictionary in list:
		for who in _concerned(state, step, {}):
			_change(state, who, step["what"], step["where"], step["amount"], why)


## What apply() would do, as a list of {who, what, where, before, after, amount, due}.
## `paid` is a price, by id, that is taken first. As in GameState.pay, `scrutiny` in
## it is gained. Apprenti are never paid, only made busy, so they are not taken.
## Leaves out what Evidence teaches, and a fall of `busy`.
static func foresee(state: GameState, list: Array, paid: Dictionary = {}) -> Array[Dictionary]:
	var numbers := {}
	for id: String in paid:
		if id == Wizard.APPRENTI:
			continue
		var amount: int = paid[id] if id == "scrutiny" else -paid[id]
		var left := GameState.hold(id, "", state.value(Arenas.PLAYER, id, "") + amount)
		numbers[[Arenas.PLAYER, id, ""]] = left
	var changes: Array[Dictionary] = []
	for step: Dictionary in list:
		var what: String = step["what"]
		var where: String = step["where"]
		var due: int = step["amount"]
		if due == 0:
			continue
		for who in _concerned(state, step, numbers):
			var before := _number(state, numbers, who, what, where)
			var after := GameState.hold(what, where, before + due)
			numbers[[who, what, where]] = after
			changes.append({
				"who": who,
				"what": what,
				"where": where,
				"before": before,
				"after": after,
				"amount": after - before,
				"due": due,
			})
	return changes


## The magi a step concerns now. Nobody if its `at_least` is not met. `numbers` holds
## those already foreseen to be different from the state.
static func _concerned(state: GameState, step: Dictionary, numbers: Dictionary) -> Array[String]:
	var what: String = step["what"]
	var where: String = step["where"]
	var found: Array[String] = []
	if step.has("at_least") and _number(state, numbers, Arenas.PLAYER, what, where) < step["at_least"]:
		return found
	match step["who"]:
		PRESENT:
			for magus in Arenas.magi():
				if _number(state, numbers, magus, what, where) > 0:
					found.append(magus)
		MOST:
			var most := 1
			for magus in Arenas.magi():
				most = maxi(most, _number(state, numbers, magus, what, where))
			for magus in Arenas.magi():
				if _number(state, numbers, magus, what, where) == most:
					found.append(magus)
		HIGHEST:
			var regards := {}
			for rival in state.rivals.ids():
				regards[rival] = _number(state, numbers, rival, "regard", "")
			found.append(Rivals.first_with_most(regards))
		_:
			found.append(step["who"])
	return found


static func _number(state: GameState, numbers: Dictionary, who: String, what: String,
		where: String) -> int:
	var key := [who, what, where]
	return numbers[key] if numbers.has(key) else state.value(who, what, where)


static func _change(state: GameState, who: String, what: String, where: String, amount: int,
		why: String) -> void:
	if what in Wizard.BACKGROUNDS:
		state.change_background(what, amount, why)
		return
	match what:
		"influence":
			if where == "":
				state.change_influence(amount, why)
			else:
				state.change_arena(who, where, amount, why)
		"scrutiny":
			state.change_scrutiny(amount, why)
		"regard":
			state.change_regard(who, amount, why)
		"evidence":
			state.change_evidence(who, amount, why)
		"aether_income":
			state.change_aether_income(amount, why)
		"agenda_steps":
			state.change_agenda_steps(amount, why)
		_:
			push_error("Effects: %s" % what)

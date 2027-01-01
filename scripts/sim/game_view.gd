class_name GameView
extends RefCounted
## What the interface may read of the state (section 5.3 of hub/specs/rules-code.md;
## L2 in hub/specs/season-and-stances.md).
##
## It is built from what may be known, and never made by taking secrets out of the
## snapshot: so something new stays hidden until it is added here.


## All of it is a copy. Without `with_log` there is no `log` and no `secret_log`.
static func read(state: GameState, with_log: bool = true) -> Dictionary:
	var over := state.ending != ""
	var view := {
		"season": state.season,
		"step": state.step,
		"stance": state.stance,
		"next_stance": state.next_stance,
		"gift": state.gift,
		"next_gift": state.next_gift,
		"actions_left": state.actions_left,
		"influence": state.influence,
		"done_this_season": state.done_this_season.duplicate(),
		"ending": state.ending,
		"ending_season": state.ending_season,
		"ending_step": state.ending_step,
		"setup": state.setup.duplicate(true),
		"log": state.game_log.public_entries() if with_log else [],
		"wizard": _wizard(state),
		"arenas": state.arenas.snapshot(),
		"council": state.council.snapshot(),
		"scrutiny": state.scrutiny.snapshot(),
		"challenges": state.challenges.snapshot(),
		"agenda": Agenda.public_part(state),
		"rivals": state.rivals.public_part(state),
		"schemer": "" if over else state.rivals.schemer(),
		"tribunal_warning": state.scrutiny.warning(state),
	}
	if not with_log:
		view.erase("log")
	elif over:
		view["secret_log"] = state.game_log.secret_entries()
	return view


## {} before the wizard is made.
static func _wizard(state: GameState) -> Dictionary:
	if state.wizard == null:
		return {}
	var shown := state.wizard.snapshot()
	shown["magery"] = state.wizard.magery()
	shown["free"] = state.wizard.free_apprenti()
	var modifiers := {}
	for trait_id: String in Wizard.TRAITS + [Wizard.MAGERY]:
		modifiers[trait_id] = Rolls.modifiers(state, trait_id)
	shown["modifiers"] = modifiers
	return shown

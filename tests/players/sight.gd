class_name Sight
extends RefCounted
## What a headless player is given: the open decision, and what a person could see of it
## (H1 in hub/specs/agendas.md). Only this file has the game in its hands.
##
## How it is used, with either player or any other class that has the same function:
##
##   var seen := Sight.of(game)
##   while not seen.is_empty():
##       var wanted := player.answer(seen)
##       game.callv(wanted["command"], wanted["args"])
##       seen = Sight.of(game)
##
## A command is {command, args}: a name from Game.COMMANDS and all of its arguments.

## The decisions, in `decision`.
const ORIGIN := "choose_origin"
const SCENE := "scene"
const AFTER_SCENE := "after"
const ORDER := "choose_order"
const AGENDA := "choose_agenda"
const COUNCIL := "council"
const TRIBUNAL := "tribunal"
const EVENT := "diplomacy"
const DELEGATE := "delegate"
const ACTIONS := "actions"
const STANCE := "stance"


## {} when the game is over, as nothing is left to decide. Otherwise:
## - always `decision`, `view`, `arenas` and `tribunal`. The last has how each Order
##   stands to the player; it is {} before the player has an Order;
## - what can be chosen at this decision, in the form in which Game gives it: `setup`,
##   `meeting`, `event`, `delegate`, `actions` with `table`, or `stances`. The offer of
##   Agendas is in `view`.
static func of(game: Game) -> Dictionary:
	var view := game.view()
	if view["ending"] != "":
		return {}
	var seen := {
		"decision": view["step"],
		"view": view,
		"arenas": game.arenas(),
		"tribunal": game.tribunal(),
	}
	match view["step"]:
		"setup":
			seen["setup"] = game.setup()
			seen["decision"] = (AGENDA if not view["agenda"]["offered"].is_empty()
					else seen["setup"]["step"])
		COUNCIL:
			seen["meeting"] = game.meeting()
			if seen["tribunal"]["sitting"]:
				seen["decision"] = TRIBUNAL
		EVENT:
			seen["event"] = game.event()
		DELEGATE:
			seen["delegate"] = game.delegate_options()
		ACTIONS:
			seen["actions"] = game.actions()
			seen["table"] = game.table()
		STANCE:
			seen["stances"] = game.stances()
	return seen

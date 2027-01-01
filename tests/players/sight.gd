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

## The decisions at which a player may ask who has what in the arenas, or how the
## Orders stand.
const ABOUT_ARENAS: Array[String] = [COUNCIL, EVENT, ACTIONS]


## {} when the game is over, as nothing is left to decide. Otherwise:
## - always `decision` and `view`, which is without the log;
## - `arenas` and `tribunal` at the steps in ABOUT_ARENAS. The last has how each Order
##   stands to the player;
## - what can be chosen at this decision, in the form in which Game gives it: `setup`,
##   `meeting`, `event`, `delegate`, `actions` with `table`, or `stances`. The offer of
##   Agendas is in `view`. No entry has `outcomes` or `after`.
## What is left out is public, but no player uses it, and reading it took most of the
## time of a game.
static func of(game: Game) -> Dictionary:
	var view := game.view(false)
	if view["ending"] != "":
		return {}
	var seen := {"decision": view["step"], "view": view}
	if view["step"] in ABOUT_ARENAS:
		seen["arenas"] = game.arenas()
		seen["tribunal"] = game.tribunal()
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
			seen["event"] = game.event(false)
		DELEGATE:
			seen["delegate"] = game.delegate_options()
		ACTIONS:
			seen["actions"] = game.actions(false)
			seen["table"] = game.table(false)
		STANCE:
			seen["stances"] = game.stances()
	return seen

class_name Answers
extends RefCounted
## The form of every answer to a command and of every entry for a choice, and the
## general reasons for a refusal (A2 in hub/specs/season-and-stances.md).


static func ok() -> Dictionary:
	return {"ok": true, "reason": ""}


static func refuse(reason: String) -> Dictionary:
	return {"ok": false, "reason": reason}


## The first general reason that is true, or "". `known` is whether the thing asked
## for exists, `cost` its price in actions, and `once` its id if it can be done only
## once a season.
static func general(state: GameState, step: String, known: bool, cost: int = 0,
		once: String = "") -> String:
	if state.ending != "":
		return "game_over"
	if state.step != step or state.step_over:
		return "wrong_step"
	if not known:
		return "unknown"
	if cost > state.actions_left:
		return "no_actions"
	if once != "" and once in state.done_this_season:
		return "already_done"
	return ""


## The caller adds the fields of its own.
static func entry(id: String, choice: String, reason: String) -> Dictionary:
	return {"id": id, "choice": choice, "available": reason == "", "reason": reason}

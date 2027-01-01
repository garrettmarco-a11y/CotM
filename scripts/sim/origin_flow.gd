class_name OriginFlow
extends RefCounted
## The steps from a name to a finished wizard (O1 in hub/specs/wizard-and-origins.md).
## Where the origin is stands in `state.setup`.
##
## Each command gives {ok, reason}. One that is refused changes nothing, and nothing
## here draws from the generator.

const CHOOSE_ORIGIN := "choose_origin"
const SCENE := "scene"
const AFTER := "after"
const CHOOSE_ORDER := "choose_order"
const DONE := "done"


## Settles the name (W6), makes the wizard (W1) and begins the first scene.
static func choose_origin(state: GameState, typed: String, origin: String) -> Dictionary:
	var chosen := _by_id(state.data.origins["origins"], origin)
	var reason := _reason(state, CHOOSE_ORIGIN, not chosen.is_empty())
	if reason != "":
		return Answers.refuse(reason)
	state.wizard = Wizard.new()
	state.wizard.name = WizardName.clean(
			typed, state.data.origins["default_name"], Balance.NAME_MAX_LENGTH)
	state.wizard.people = chosen["people"]
	state.setup["origin"] = origin
	state.setup["scene"] = 0
	state.setup["step"] = SCENE
	return Answers.ok()


## Takes a choice of the present scene, which raises its trait at once.
static func choose(state: GameState, choice: String) -> Dictionary:
	var scene := _scene(state)
	var chosen := _by_id(scene.get("choices", []), choice)
	var reason := _reason(state, SCENE, not chosen.is_empty())
	if reason != "":
		return Answers.refuse(reason)
	state.change_trait(chosen["trait"], Balance.ORIGIN_TRAIT_GAIN, "origin:" + choice)
	if scene.has("after"):
		state.setup["step"] = AFTER
	else:
		_leave_scene(state)
	return Answers.ok()


## Goes on once the closing text of a scene has been read.
static func continue_on(state: GameState) -> Dictionary:
	var reason := _reason(state, AFTER, true)
	if reason != "":
		return Answers.refuse(reason)
	_leave_scene(state)
	return Answers.ok()


## Takes an Order with what it gives (W7). The wizard is then finished.
static func choose_order(state: GameState, order: String) -> Dictionary:
	var reason := _reason(state, CHOOSE_ORDER, order in Balance.PLAYER_ORDERS)
	if reason != "":
		return Answers.refuse(reason)
	state.take_order(order)
	state.setup["step"] = DONE
	state.step_over = true
	return Answers.ok()


## The step and what can be chosen at it, as ids. Every key is always there; what the
## step does not offer is empty. `scene` is there while its closing text is read, too.
static func read(state: GameState) -> Dictionary:
	var step: String = state.setup["step"]
	var origins: Array[String] = []
	var choices: Array[Dictionary] = []
	var orders: Array[String] = []
	match step:
		CHOOSE_ORIGIN:
			for origin: Dictionary in state.data.origins["origins"]:
				origins.append(origin["id"])
		SCENE:
			for choice: Dictionary in _scene(state)["choices"]:
				choices.append({
					"id": choice["id"],
					"trait_id": choice["trait"],
					"amount": Balance.ORIGIN_TRAIT_GAIN,
				})
		CHOOSE_ORDER:
			orders.assign(Balance.PLAYER_ORDERS)
	return {
		"step": step,
		"default_name": state.data.origins["default_name"],
		"origins": origins,
		"scene": _scene(state).get("id", ""),
		"choices": choices,
		"orders": orders,
	}


## Why a command is refused, or "". A command that the origin's step does not accept
## is at the wrong step, whatever id it has.
static func _reason(state: GameState, step: String, known: bool) -> String:
	var reason := Answers.general(state, GameState.SETUP, true)
	if reason != "":
		return reason
	if state.setup["step"] != step:
		return "wrong_step"
	return Answers.general(state, GameState.SETUP, known)


## The next scene of the origin, or the choice of an Order after the last.
static func _leave_scene(state: GameState) -> void:
	var next: int = state.setup["scene"] + 1
	if next < _scene_ids(state).size():
		state.setup["scene"] = next
		state.setup["step"] = SCENE
	else:
		state.setup["step"] = CHOOSE_ORDER


## The scene that is being played or whose closing text is being read, otherwise {}.
static func _scene(state: GameState) -> Dictionary:
	if state.setup["step"] not in [SCENE, AFTER]:
		return {}
	return _by_id(state.data.origins["scenes"], _scene_ids(state)[state.setup["scene"]])


static func _scene_ids(state: GameState) -> Array:
	return _by_id(state.data.origins["origins"], state.setup["origin"])["scenes"]


## The entry with that id, or {}.
static func _by_id(entries: Array, id: String) -> Dictionary:
	for entry: Dictionary in entries:
		if entry["id"] == id:
			return entry
	return {}

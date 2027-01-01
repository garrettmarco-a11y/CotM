class_name GameFixtures
extends RefCounted
## Whole games for tests, through the commands of Game (section 10.4 of
## hub/specs/rules-code.md).
##
## A command is {command, args}: a name from Game.COMMANDS and its arguments. Send it
## with `game.callv(wanted["command"], wanted["args"])`.

const SETUP_STEP := "setup"
const AFTER_SCENE := "after"
const VOTES: Array[String] = ["for", "against", "abstain"]
const FIRST_GIFT := "allies"


## The fixture of that name, as Fixtures.state() makes it, in a Game.
static func game(name: String, changes: Dictionary = {}) -> Game:
	return Game.from_state(Fixtures.state(name, changes))


## A game at the first choice of season 1. `choices` has one for each scene. Without
## `agenda`, the first one offered is taken.
static func new_game(seed_value: int, origin: String, choices: Array, order: String,
		agenda: String = "") -> Game:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var made := Game.start(Fixtures.data(), rng)
	_send(made, "choose_origin", ["", origin])
	for choice: String in choices:
		_send(made, "choose", [choice])
		if made.setup()["step"] == AFTER_SCENE:
			_send(made, "continue_origin", [])
	_send(made, "choose_order", [order])
	_send(made, "choose_agenda", [agenda if agenda != "" else made.view()["agenda"]["offered"][0]])
	return made


## The command of R2a in hub/specs/season-and-stances.md: the first available option in
## the order listed, with 0 boosts. Stances are taken in turn, a new one each season, and
## Respite with Allies. {} when the game is over.
static func first_available(played: Game) -> Dictionary:
	var view := played.view()
	if view["ending"] == "" and view["step"] == "stance":
		var stances := Balance.STANCES.keys()
		var stance: String = stances[(view["season"] - 1) % stances.size()]
		var gift := FIRST_GIFT if Balance.STANCES[stance]["gift"] > 0 else ""
		return _wanted("choose_stance", [stance, gift])
	var options := _available(played, view)
	return {} if options.is_empty() else _without_limit(options[0])


## One of the commands available, each with the same chance, and then one of the numbers
## of boosts it allows. `rng` is never the generator of the game. {} when the game is
## over.
static func random_command(played: Game, rng: RandomNumberGenerator) -> Dictionary:
	var options := _available(played, played.view())
	if options.is_empty():
		return {}
	var picked := options[rng.randi_range(0, options.size() - 1)]
	if picked.get("boosts", 0) > 0:
		picked["args"][-1] = rng.randi_range(0, picked["boosts"])
	return _without_limit(picked)


## Every command that would be accepted now, with 0 boosts, in the order shown to the
## player. What ends a step comes last. One that can be boosted has its number of boosts
## as the last argument, and the most that are allowed in `boosts`.
static func _available(played: Game, view: Dictionary) -> Array[Dictionary]:
	if view["ending"] != "":
		return []
	var options: Array[Dictionary] = []
	match view["step"]:
		SETUP_STEP:
			options = _setup_options(played, view)
		"council":
			options = _council_options(played)
		"diplomacy":
			for entry: Dictionary in played.event()["entries"]:
				if entry["available"] and entry["id"] == "answer_event":
					options.append(_boostable("answer_event", [entry["choice"]], entry))
			options.append(_wanted("decline_event", []))
		"delegate":
			for entry in played.delegate_options():
				if entry["available"]:
					options.append(_wanted("delegate", [entry["choice"]]))
			options.append(_wanted("skip_delegate", []))
		"actions":
			for entry in played.actions():
				if entry["available"]:
					options.append(_boostable("act", [entry["id"], entry["choice"]], entry))
			options.append(_wanted("end_actions", []))
		"stance":
			for entry in played.stances():
				var parts: PackedStringArray = entry["choice"].split(":")
				options.append(_wanted("choose_stance",
						[parts[0], parts[1] if parts.size() > 1 else ""]))
	return options


static func _setup_options(played: Game, view: Dictionary) -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var setup := played.setup()
	for origin: String in setup["origins"]:
		options.append(_wanted("choose_origin", ["", origin]))
	for choice: Dictionary in setup["choices"]:
		options.append(_wanted("choose", [choice["id"]]))
	if setup["step"] == AFTER_SCENE:
		options.append(_wanted("continue_origin", []))
	for order: String in setup["orders"]:
		options.append(_wanted("choose_order", [order]))
	for id: String in view["agenda"]["offered"]:
		options.append(_wanted("choose_agenda", [id]))
	return options


static func _council_options(played: Game) -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var tribunal := played.tribunal()
	if tribunal["sitting"]:
		for option: Dictionary in tribunal["sway_options"]:
			if option["available"]:
				options.append(_wanted("sway", [option["rival"], "against"]))
		options.append(_wanted("call_vote", []))
		return options
	var meeting := played.meeting()
	for option: Dictionary in meeting["censure_options"]:
		if option["available"]:
			options.append(_wanted("bring_censure", [option["rival"]]))
	for option: Dictionary in meeting["sway_options"]:
		if option["available"]:
			options.append(_wanted("sway", [option["rival"], option["side"]]))
	for side in VOTES:
		options.append(_wanted("vote", [side]))
	return options


static func _wanted(command: String, args: Array) -> Dictionary:
	return {"command": command, "args": args}


static func _boostable(command: String, args: Array, entry: Dictionary) -> Dictionary:
	var wanted := _wanted(command, args + [0])
	wanted["boosts"] = entry.get("preview", {}).get("boosts_available", 0)
	return wanted


static func _without_limit(option: Dictionary) -> Dictionary:
	return _wanted(option["command"], option["args"])


static func _send(made: Game, command: String, args: Array) -> void:
	var answer: Dictionary = made.callv(command, args)
	if not answer["ok"]:
		push_error("GameFixtures: %s %s: %s" % [command, args, answer["reason"]])

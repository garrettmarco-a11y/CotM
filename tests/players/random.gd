class_name RandomPlayer
extends RefCounted
## The headless player that chooses at random (H4 in hub/specs/agendas.md).
##
##   var player := RandomPlayer.new("imperium", rng)
##   var wanted := player.answer(Sight.of(game))
##
## It is made with the Agenda being measured and a generator of its own, never that of
## the game. answer() is the one function of every player: it is given what Sight.of()
## gives and answers with one command, {command, args}. Nothing is remembered between
## decisions but how far the generator is.
##
## Every "one of" in H4 is one draw, also where only one choice is left.

const SIDES: Array[String] = ["for", "against", "abstain"]
## In place of a command, for a choice to do nothing and go on.
const NOTHING := {}

var _agenda: String
var _rng: RandomNumberGenerator


func _init(agenda: String, rng: RandomNumberGenerator) -> void:
	_agenda = agenda
	_rng = rng


func answer(seen: Dictionary) -> Dictionary:
	match seen["decision"]:
		Sight.ORIGIN:
			return _command("choose_origin", ["", _one_of(seen["setup"]["origins"])])
		Sight.SCENE:
			return _command("choose", [_one_of(seen["setup"]["choices"])["id"]])
		Sight.AFTER_SCENE:
			return _command("continue_origin")
		Sight.ORDER:
			return _command("choose_order", [_one_of(seen["setup"]["orders"])])
		Sight.AGENDA:
			return _command("choose_agenda", [_agenda])
		Sight.COUNCIL:
			return _council(seen["meeting"])
		Sight.TRIBUNAL:
			var sway := _sway(seen["tribunal"]["sway_options"])
			return sway if sway != NOTHING else _command("call_vote")
		Sight.EVENT:
			return _event(seen["event"])
		Sight.DELEGATE:
			return _delegate(seen["delegate"])
		Sight.ACTIONS:
			return _action(seen["actions"])
		Sight.STANCE:
			return _stance(seen["stances"])
	return NOTHING


## Once something has been swayed, or Censure brought, no Censure is available. So the
## question of Censure comes up only until then, though nothing is remembered.
func _council(meeting: Dictionary) -> Dictionary:
	var choices := [NOTHING]
	for option: Dictionary in _available(meeting["censure_options"]):
		choices.append(_command("bring_censure", [option["rival"]]))
	var wanted: Dictionary = _one_of(choices)
	if wanted == NOTHING:
		wanted = _sway(meeting["sway_options"])
	return wanted if wanted != NOTHING else _command("vote", [_one_of(SIDES)])


## NOTHING to stop. The options of a tribunal have no side: there is only one way.
func _sway(options: Array) -> Dictionary:
	var choices := [NOTHING]
	for option: Dictionary in _available(options):
		choices.append(_command("sway", [option["rival"], option.get("side", "against")]))
	return _one_of(choices)


func _event(event: Dictionary) -> Dictionary:
	var choices := [NOTHING]
	choices.append_array(_available(event["entries"]).filter(
			func(entry: Dictionary) -> bool: return entry["id"] == "answer_event"))
	var entry: Dictionary = _one_of(choices)
	if entry == NOTHING:
		return _command("decline_event")
	return _command("answer_event", [entry["choice"], _boosts(entry)])


func _delegate(options: Array) -> Dictionary:
	var choices := [_command("skip_delegate")]
	for option: Dictionary in _available(options):
		choices.append(_command("delegate", [option["choice"]]))
	return _one_of(choices)


## First the action and then its choice, so that one with many choices is not taken more.
func _action(entries: Array) -> Dictionary:
	var by_id := {}
	for entry: Dictionary in _available(entries):
		by_id.get_or_add(entry["id"], []).append(entry)
	if by_id.is_empty():
		return _command("end_actions")
	var entry: Dictionary = _one_of(by_id[_one_of(by_id.keys())])
	return _command("act", [entry["id"], entry["choice"], _boosts(entry)])


func _stance(entries: Array) -> Dictionary:
	var gifts := {}
	for entry: Dictionary in _available(entries):
		var parts: PackedStringArray = entry["choice"].split(":")
		gifts.get_or_add(parts[0], []).append_array(Array(parts.slice(1)))
	var stance: String = _one_of(gifts.keys())
	return _command("choose_stance",
			[stance, "" if gifts[stance].is_empty() else _one_of(gifts[stance])])


## A number of boosts for a roll. 0, without a draw, where there is no roll.
func _boosts(entry: Dictionary) -> int:
	if not entry.has("preview"):
		return 0
	return _rng.randi_range(0, entry["preview"]["boosts_available"])


func _one_of(choices: Array) -> Variant:
	return choices[_rng.randi_range(0, choices.size() - 1)]


static func _available(options: Array) -> Array:
	return options.filter(func(option: Dictionary) -> bool: return option["available"])


static func _command(command: String, args: Array = []) -> Dictionary:
	return {"command": command, "args": args}

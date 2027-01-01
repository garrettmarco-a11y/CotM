class_name ChallengeData
extends RefCounted
## Loads and checks the challenges. Every fault is reported, and with any fault
## there are no challenges: nothing is repaired or skipped.
## Spec: hub/specs/challenges.md, D1 to D5; L1 to L13 are the checks of D4.
##
## `names` is the content of names.json. `limits` has `seasons`,
## `approaches_min`, `approaches_max`, `amount_max` and `boost_limit_max`.

## The file named in a message when the text or data came without a path.
const FILE := "assets/data/challenges.json"

const KINDS: Array[String] = ["event", "opportunity"]
const ARENA_KINDS: Array[String] = ["region", "affiliation", "order"]
const SPECIAL_ARENAS: Array[String] = ["own_order", "rival"]
const NO_ROLL := "none"
const TRAITS: Array[String] = ["potence", "charisma", "foresight", "magery", NO_ROLL]
const ID_CHARACTERS := "abcdefghijklmnopqrstuvwxyz0123456789_"

const CHALLENGE_FIELDS := {
	"id": TYPE_STRING,
	"title": TYPE_STRING,
	"kind": TYPE_STRING,
	"arena": TYPE_STRING,
	"source": TYPE_STRING,
	"cost": TYPE_DICTIONARY,
	"text": TYPE_STRING,
	"approaches": TYPE_ARRAY,
}
## TYPE_INT stands for a whole number, which JSON may give as a float.
const APPROACH_FIELDS := {
	"label": TYPE_STRING,
	"trait": TYPE_STRING,
	"difficulty": TYPE_INT,
	"cost": TYPE_DICTIONARY,
	"success": TYPE_DICTIONARY,
	"success_text": TYPE_STRING,
	"failure": TYPE_DICTIONARY,
	"failure_text": TYPE_STRING,
}
const OPTIONAL_APPROACH_FIELDS: Array[String] = ["boost_limit"]
## The fields in which a name may be written as a token.
const TOKEN_FIELDS: Array[String] = ["title", "text", "label", "success_text", "failure_text"]

const COST_KEYS: Array[String] = ["influence", "aether", "allies", "prestige", "resources"]
## Effects that can be a gain or a loss, and those that can only be a gain.
const SIGNED_EFFECTS: Array[String] = [
	"aether", "allies", "prestige", "resources", "apprenti", "scrutiny", "invest", "regard",
]
const GAIN_EFFECTS: Array[String] = ["clue", "aether_income"]

## Above this a float no longer holds every whole number.
const WHOLE_MAX := 9007199254740992.0


## Returns `{data, faults}`. A file that cannot be read is a fault.
static func load_file(path: String, names: Dictionary, limits: Dictionary) -> Dictionary:
	var file_name := path.trim_prefix("res://")
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		var reason := error_string(FileAccess.get_open_error())
		return _refused(["%s: cannot be read: %s" % [file_name, reason]])
	return _parse(file.get_as_text(), names, limits, file_name)


## Returns `{data, faults}`. `data` is the list of challenges in the order of the
## file, with every number an integer. It is empty if there is any fault.
static func parse(text: String, names: Dictionary, limits: Dictionary) -> Dictionary:
	return _parse(text, names, limits, FILE)


## Returns the faults of parsed data, one message each. Changes nothing.
static func check(data: Variant, names: Dictionary, limits: Dictionary) -> Array[String]:
	return _check(data, names, limits, FILE)


static func _parse(text: String, names: Dictionary, limits: Dictionary,
		file_name: String) -> Dictionary:
	var json := JSON.new()
	if json.parse(text) != OK:
		return _refused(["%s: not valid JSON: %s" % [file_name, json.get_error_message()]])
	var faults := _check(json.data, names, limits, file_name)
	if not faults.is_empty():
		return _refused(faults)
	return {"data": _with_integers(json.data), "faults": faults}


static func _refused(faults: Array[String]) -> Dictionary:
	return {"data": [], "faults": faults}


static func _check(data: Variant, names: Dictionary, limits: Dictionary,
		file_name: String) -> Array[String]:
	var faults: Array[String] = []
	if not data is Array:
		faults.append("%s: must be one array of challenges" % file_name)
		return faults
	if data.size() < limits["seasons"]:
		faults.append("%s: has %d challenges, and needs at least %d, one for each season"
				% [file_name, data.size(), limits["seasons"]])
	# Each id to the place where it is first used.
	var places := {}
	for place in data.size():
		var found: Array[String] = []
		var shown := "challenges[%d]" % place
		if data[place] is Dictionary:
			var id: Variant = data[place].get("id")
			if id is String and id != "":
				if places.has(id):
					found.append("id: \"%s\" is already the id of challenges[%d]" % [id, places[id]])
				else:
					places[id] = place
					shown = id
			_check_challenge(data[place], names, limits, found)
		else:
			found.append("must be an object")
		for fault in found:
			faults.append("%s: %s: %s" % [file_name, shown, fault])
	return faults


static func _check_challenge(challenge: Dictionary, names: Dictionary, limits: Dictionary,
		faults: Array[String]) -> void:
	_check_fields(challenge, CHALLENGE_FIELDS, [], "", faults)
	_check_tokens(challenge, names, "", faults)
	var id: Variant = challenge.get("id")
	if id is String:
		for character in id:
			if not character in ID_CHARACTERS:
				faults.append("id: \"%s\" has a character other than a to z, 0 to 9 and _" % id)
				break
	var kind: Variant = challenge.get("kind")
	if kind is String and kind != "" and not kind in KINDS:
		faults.append("kind: \"%s\" is not event or opportunity" % kind)
	var arena: Variant = challenge.get("arena")
	if arena is String and arena != "" and not _is_arena(arena, names):
		faults.append("arena: \"%s\" is not an arena" % arena)
	if challenge.get("cost") is Dictionary:
		_check_cost(challenge["cost"], limits, "cost", faults)
	if challenge.get("approaches") is Array:
		_check_approaches(challenge["approaches"], names, limits, faults)


static func _check_approaches(approaches: Array, names: Dictionary, limits: Dictionary,
		faults: Array[String]) -> void:
	if approaches.size() < limits["approaches_min"] or approaches.size() > limits["approaches_max"]:
		faults.append("approaches: has %d, and must have from %d to %d"
				% [approaches.size(), limits["approaches_min"], limits["approaches_max"]])
	# Each label to the place where it is first used.
	var places := {}
	for place in approaches.size():
		var where := "approaches[%d]" % place
		if not approaches[place] is Dictionary:
			faults.append("%s: must be an object" % where)
			continue
		var approach: Dictionary = approaches[place]
		var label: Variant = approach.get("label")
		if label is String and label != "":
			if places.has(label):
				faults.append("%s.label: \"%s\" is already the label of approaches[%d]"
						% [where, label, places[label]])
			else:
				places[label] = place
		_check_approach(approach, names, limits, where + ".", faults)


static func _check_approach(approach: Dictionary, names: Dictionary, limits: Dictionary,
		prefix: String, faults: Array[String]) -> void:
	# An empty failure_text is right without a roll and wrong with one, so it is
	# checked below, once the trait is known.
	_check_fields(approach, APPROACH_FIELDS, OPTIONAL_APPROACH_FIELDS, prefix, faults,
			["failure_text"])
	_check_tokens(approach, names, prefix, faults)

	var trait_id: Variant = approach.get("trait")
	var known: bool = trait_id is String and trait_id in TRAITS
	var no_roll: bool = known and trait_id == NO_ROLL
	var rolls: bool = known and not no_roll
	if trait_id is String and trait_id != "" and not known:
		faults.append("%strait: \"%s\" is not a trait" % [prefix, trait_id])

	var difficulty: Variant = approach.get("difficulty")
	if _is_whole(difficulty):
		if rolls and difficulty < 1:
			faults.append("%sdifficulty: %d is not 1 or more" % [prefix, difficulty])
		elif no_roll and difficulty != 0:
			faults.append("%sdifficulty: %d is not 0, and there is no roll" % [prefix, difficulty])
		elif not known and difficulty < 0:
			faults.append("%sdifficulty: %d is less than 0" % [prefix, difficulty])

	if approach.has("boost_limit"):
		if no_roll:
			faults.append("%sboost_limit: not permitted without a roll" % prefix)
		else:
			_check_amount(approach["boost_limit"], 0, limits["boost_limit_max"], true,
					prefix + "boost_limit", faults)

	if approach.get("cost") is Dictionary:
		_check_cost(approach["cost"], limits, prefix + "cost", faults)
	if approach.get("success") is Dictionary:
		_check_effects(approach["success"], limits, prefix + "success", faults)
	if approach.get("failure") is Dictionary:
		if no_roll and not approach["failure"].is_empty():
			faults.append("%sfailure: must be {} without a roll" % prefix)
		elif not no_roll:
			_check_effects(approach["failure"], limits, prefix + "failure", faults)
	if approach.get("failure_text") is String:
		if no_roll and approach["failure_text"] != "":
			faults.append("%sfailure_text: must be empty without a roll" % prefix)
		elif rolls and approach["failure_text"] == "":
			faults.append("%sfailure_text: empty" % prefix)


## Every required field is there with its type, no string is empty except those
## in `may_be_empty`, and no other field is there (L2).
static func _check_fields(entry: Dictionary, required: Dictionary, optional: Array[String],
		prefix: String, faults: Array[String], may_be_empty: Array[String] = []) -> void:
	for field in required:
		if not entry.has(field):
			faults.append("%s%s: missing" % [prefix, field])
			continue
		var value: Variant = entry[field]
		match required[field]:
			TYPE_STRING:
				if not value is String:
					faults.append("%s%s: must be a string" % [prefix, field])
				elif value == "" and not field in may_be_empty:
					faults.append("%s%s: empty" % [prefix, field])
			TYPE_INT:
				if not _is_whole(value):
					faults.append("%s%s: %s is not a whole number"
							% [prefix, field, JSON.stringify(value)])
			TYPE_DICTIONARY:
				if not value is Dictionary:
					faults.append("%s%s: must be an object" % [prefix, field])
			TYPE_ARRAY:
				if not value is Array:
					faults.append("%s%s: must be an array" % [prefix, field])
	for field in entry:
		if not required.has(field) and not field in optional:
			faults.append("%s%s: unknown field" % [prefix, field])


static func _check_cost(cost: Dictionary, limits: Dictionary, where: String,
		faults: Array[String]) -> void:
	for key in cost:
		var field := "%s.%s" % [where, key]
		if key in COST_KEYS:
			_check_amount(cost[key], 1, limits["amount_max"], false, field, faults)
		else:
			faults.append("%s: unknown cost" % field)


static func _check_effects(effects: Dictionary, limits: Dictionary, where: String,
		faults: Array[String]) -> void:
	for key in effects:
		var field := "%s.%s" % [where, key]
		if key in SIGNED_EFFECTS:
			_check_amount(effects[key], -limits["amount_max"], limits["amount_max"], false,
					field, faults)
		elif key in GAIN_EFFECTS:
			_check_amount(effects[key], 1, limits["amount_max"], false, field, faults)
		else:
			faults.append("%s: unknown effect" % field)


static func _check_amount(amount: Variant, lowest: int, highest: int, zero_allowed: bool,
		field: String, faults: Array[String]) -> void:
	if not _is_whole(amount):
		faults.append("%s: %s is not a whole number" % [field, JSON.stringify(amount)])
	elif amount < lowest or amount > highest:
		faults.append("%s: %d is not from %d to %d" % [field, amount, lowest, highest])
	elif amount == 0 and not zero_allowed:
		faults.append("%s: 0 is not permitted, leave it out" % field)


## Every token is an id in `names`, and there is no other brace (L13).
static func _check_tokens(entry: Dictionary, names: Dictionary, prefix: String,
		faults: Array[String]) -> void:
	for field in TOKEN_FIELDS:
		if not entry.get(field) is String:
			continue
		var text: String = entry[field]
		var at := 0
		while at < text.length():
			if text[at] == "{":
				var close := text.find("}", at)
				var next_open := text.find("{", at + 1)
				if close != -1 and (next_open == -1 or close < next_open):
					var token := text.substr(at + 1, close - at - 1)
					if not names.has(token):
						faults.append("%s%s: {%s} is not in names.json" % [prefix, field, token])
					at = close + 1
					continue
			if text[at] == "{" or text[at] == "}":
				faults.append("%s%s: a %s that is not part of a token" % [prefix, field, text[at]])
			at += 1


static func _is_arena(id: String, names: Dictionary) -> bool:
	if id in SPECIAL_ARENAS:
		return true
	var entry: Variant = names.get(id)
	return entry is Dictionary and entry.get("kind") in ARENA_KINDS


static func _is_whole(value: Variant) -> bool:
	if value is int:
		return true
	return value is float and absf(value) <= WHOLE_MAX and value == floorf(value)


## A copy in which every number is an integer. Only for data without a fault,
## where every number is whole.
static func _with_integers(value: Variant) -> Variant:
	if value is float:
		return int(value)
	if value is Array:
		return value.map(_with_integers)
	if value is Dictionary:
		var copy := {}
		for key in value:
			copy[key] = _with_integers(value[key])
		return copy
	return value

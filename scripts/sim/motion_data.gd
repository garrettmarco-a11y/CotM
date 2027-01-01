class_name MotionData
extends RefCounted
## Loads and checks the motions (D1 to D3 in hub/specs/council-and-motions.md).
##
## `names` is the parsed names.json. `limits` has seasons, the fewest motions
## there may be, and rivals, the rival ids in table order. A fault is a string
## with the file, the id and what is wrong.

const FILE := "motions.json"

const CENSURE_ID := "censure"
const ARENA_KINDS: Array[String] = ["region", "affiliation", "order"]
const BACKGROUND_KIND := "background"
const SCRUTINY := "scrutiny"
const INFLUENCE := "influence"
const REGARD := "regard"
const INFLUENCE_WHO: Array[String] = ["present", "most"]
const REGARD_WHO: Array[String] = ["highest"]
const LEAN_MAX := 1
const AT_LEAST_MIN := 1
## Above this a number read as a float may not be the one that was written.
const EXACT_MAX := 9007199254740991.0


## Returns {data, faults}. With any fault, data is empty.
static func parse(text: String, names: Dictionary, limits: Dictionary) -> Dictionary:
	return _parse(text, names, limits, FILE)


## As parse(), for a file. The faults name the path.
static func load_file(path: String, names: Dictionary, limits: Dictionary) -> Dictionary:
	if not FileAccess.file_exists(path):
		return _refused("%s: the file does not exist" % path)
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return _refused("%s: the file cannot be read (%s)" % [
			path, error_string(FileAccess.get_open_error())])
	return _parse(file.get_as_text(), names, limits, path)


## The faults of parsed data, which is not changed.
static func check(data: Variant, names: Dictionary, limits: Dictionary) -> Array[String]:
	return _check(data, names, limits, FILE)


static func _parse(
		text: String, names: Dictionary, limits: Dictionary, file: String
) -> Dictionary:
	var json := JSON.new()
	if json.parse(text) != OK:
		return _refused("%s: not valid JSON, line %d: %s" % [
			file, json.get_error_line() + 1, json.get_error_message()])
	var faults := _check(json.data, names, limits, file)
	if not faults.is_empty():
		return {"data": {}, "faults": faults}
	return {"data": _with_integers(json.data), "faults": faults}


static func _refused(fault: String) -> Dictionary:
	var faults: Array[String] = [fault]
	return {"data": {}, "faults": faults}


## Only for data without faults.
static func _with_integers(data: Dictionary) -> Dictionary:
	var result := data.duplicate(true)
	for motion: Dictionary in result["motions"]:
		for rival: String in motion["leans"]:
			motion["leans"][rival] = int(motion["leans"][rival])
		for effect: Dictionary in motion["effects"]:
			for field: String in ["amount", "at_least"]:
				if effect.has(field):
					effect[field] = int(effect[field])
	return result


static func _check(
		data: Variant, names: Dictionary, limits: Dictionary, file: String
) -> Array[String]:
	var faults: Array[String] = []
	if not data is Dictionary:
		faults.append("%s: the file must be one object" % file)
		return faults
	_check_fields(data, {"motions": TYPE_ARRAY, "censure": TYPE_DICTIONARY}, file, faults)

	var motions: Variant = data.get("motions")
	if motions is Array and not motions.is_empty():
		if motions.size() < limits["seasons"]:
			faults.append("%s: motions: there are %d, fewer than the %d seasons" % [
				file, motions.size(), limits["seasons"]])
		_check_ids(motions, file, faults)
		for i in motions.size():
			_check_motion(motions[i], names, limits, _where(file, motions[i], i), faults)

	var censure: Variant = data.get("censure")
	if censure is Dictionary:
		var where := "%s: censure" % file
		_check_fields(censure, {"title": TYPE_STRING, "text": TYPE_STRING}, where, faults)
		_check_tokens(censure, names, where, faults)
	return faults


## L3.
static func _check_ids(motions: Array, file: String, faults: Array[String]) -> void:
	var allowed := RegEx.create_from_string("\\A[a-z0-9_]+\\z")
	var counts := {}
	for motion: Variant in motions:
		var id: Variant = motion.get("id") if motion is Dictionary else null
		if id is String and id != "":
			counts[id] = counts.get(id, 0) + 1
	for id: String in counts:
		var where := "%s: motion %s" % [file, id]
		if allowed.search(id) == null:
			faults.append("%s: an id may use only a to z, 0 to 9 and _" % where)
		if id == CENSURE_ID:
			faults.append("%s: this id is not allowed for a motion" % where)
		if counts[id] > 1:
			faults.append("%s: the id is used %d times" % [where, counts[id]])


static func _check_motion(
		motion: Variant, names: Dictionary, limits: Dictionary, where: String,
		faults: Array[String]
) -> void:
	if not motion is Dictionary:
		faults.append("%s: must be an object" % where)
		return
	_check_fields(motion, {
		"id": TYPE_STRING, "title": TYPE_STRING, "text": TYPE_STRING,
		"leans": TYPE_DICTIONARY, "effects": TYPE_ARRAY,
	}, where, faults)
	_check_tokens(motion, names, where, faults)
	if motion.get("leans") is Dictionary:
		_check_leans(motion["leans"], limits["rivals"], where, faults)
	if motion.get("effects") is Array:
		for i in motion["effects"].size():
			_check_effect(
					motion["effects"][i], names, "%s: effect %d" % [where, i + 1], faults)


## L5.
static func _check_leans(
		leans: Dictionary, rivals: Array, where: String, faults: Array[String]
) -> void:
	for rival: String in rivals:
		if not leans.has(rival):
			faults.append("%s: leans: %s is missing" % [where, rival])
		elif not _is_whole(leans[rival]) or absf(leans[rival]) > LEAN_MAX:
			faults.append("%s: leans: %s is %s and must be -1, 0 or 1" % [
				where, rival, _shown(leans[rival])])
	for key: Variant in leans:
		if key not in rivals:
			faults.append("%s: leans: '%s' is not a rival" % [where, key])


## L6.
static func _check_effect(
		effect: Variant, names: Dictionary, where: String, faults: Array[String]
) -> void:
	if not effect is Dictionary:
		faults.append("%s: must be an object" % where)
		return
	if effect.has("amount") and (not _is_whole(effect["amount"]) or effect["amount"] == 0):
		faults.append("%s: amount is %s and must be a whole number that is not 0" % [
			where, _shown(effect["amount"])])
	elif not effect.has("amount"):
		faults.append("%s: amount is missing" % where)

	var what: Variant = effect.get("what")
	if not effect.has("what"):
		faults.append("%s: what is missing" % where)
		return
	var allowed: Array[String] = ["what", "amount"]
	if what is String and what == SCRUTINY:
		allowed.append("at_least")
		if effect.has("at_least") and (
				not _is_whole(effect["at_least"]) or effect["at_least"] < AT_LEAST_MIN):
			faults.append("%s: at_least is %s and must be a whole number of %d or more" % [
				where, _shown(effect["at_least"]), AT_LEAST_MIN])
	elif what is String and what == INFLUENCE:
		allowed.append_array(["where", "who"])
		if not effect.has("where"):
			faults.append("%s: where is missing" % where)
		elif _kind(names, effect["where"]) not in ARENA_KINDS:
			faults.append("%s: where is %s, which is not an arena in names.json" % [
				where, _shown(effect["where"])])
		_check_who(effect, INFLUENCE_WHO, where, faults)
	elif what is String and what == REGARD:
		allowed.append("who")
		_check_who(effect, REGARD_WHO, where, faults)
	elif _kind(names, what) != BACKGROUND_KIND:
		faults.append("%s: what is %s, which is not a kind of effect" % [where, _shown(what)])
		return
	for field: Variant in effect:
		if field not in allowed:
			faults.append("%s: unknown field '%s' for %s" % [where, field, what])


static func _check_who(
		effect: Dictionary, allowed: Array[String], where: String, faults: Array[String]
) -> void:
	if not effect.has("who"):
		faults.append("%s: who is missing" % where)
	elif not effect["who"] is String or effect["who"] not in allowed:
		faults.append("%s: who is %s and must be %s" % [
			where, _shown(effect["who"]), " or ".join(allowed)])


## L2. `fields` gives the type of each field. All are required.
static func _check_fields(
		entry: Dictionary, fields: Dictionary, where: String, faults: Array[String]
) -> void:
	for field: String in fields:
		if not entry.has(field):
			faults.append("%s: %s is missing" % [where, field])
		elif typeof(entry[field]) != fields[field]:
			faults.append("%s: %s has the wrong type" % [where, field])
		elif fields[field] != TYPE_DICTIONARY and entry[field].is_empty():
			faults.append("%s: %s is empty" % [where, field])
	for field: Variant in entry:
		if not fields.has(field):
			faults.append("%s: unknown field '%s'" % [where, field])


## L7, for the title and the text.
static func _check_tokens(
		entry: Dictionary, names: Dictionary, where: String, faults: Array[String]
) -> void:
	var token := RegEx.create_from_string("\\{([^{}]*)\\}")
	for field: String in ["title", "text"]:
		if not entry.get(field) is String:
			continue
		for found in token.search_all(entry[field]):
			if not names.has(found.get_string(1)):
				faults.append("%s: %s: the token %s is not in names.json" % [
					where, field, found.get_string()])
		var rest := token.sub(entry[field], "", true)
		if rest.contains("{") or rest.contains("}"):
			faults.append("%s: %s: a brace that is not part of a token" % [where, field])


static func _kind(names: Dictionary, id: Variant) -> String:
	var entry: Variant = names.get(id) if id is String else null
	return str(entry.get("kind", "")) if entry is Dictionary else ""


## Godot reads every JSON number as a float, so 1.0 is whole and 1.5 is not.
static func _is_whole(value: Variant) -> bool:
	if value is int:
		return true
	return value is float and absf(value) <= EXACT_MAX and value == floorf(value)


static func _shown(value: Variant) -> String:
	return "'%s'" % value if value is String else str(value)


## Names a motion by its id, or by its place in the list when it has none.
static func _where(file: String, motion: Variant, index: int) -> String:
	var id: Variant = motion.get("id") if motion is Dictionary else null
	return "%s: motion %s" % [
		file, id if id is String and id != "" else "number %d" % (index + 1)]

class_name EndingData
extends RefCounted
## Loads and checks assets/data/endings.json: the texts of the four endings and
## of what became of each rival (9.2 and 9.3 in hub/specs/play-screen.md).
##
## `names` is the parsed names.json. A fault is a string with the file, the id
## and what is wrong.

## Named in the faults when there is no path to name.
const FILE := "endings.json"
const ENDINGS: Array[String] = ["agenda_completed", "time_up_seated", "time_up_rival", "expelled"]

const TEXT := "text"
const PARAGRAPHS := "paragraphs"
## The fields of each entry, with what they hold.
const ENDING_FIELDS := {"title": TEXT, "text": PARAGRAPHS}
const RIVAL_FIELDS := {"finished": TEXT, "unfinished": TEXT}


## Returns {data, faults}. With any fault, data is empty.
static func parse(text: String, names: Dictionary) -> Dictionary:
	return _parse(text, names, FILE)


## As parse(), for a file. The faults name the path.
static func load_file(path: String, names: Dictionary) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return _refused("%s: cannot be opened: %s" % [
			path, error_string(FileAccess.get_open_error())])
	return _parse(file.get_as_text(), names, path)


## The faults of parsed data, which is not changed.
static func check(data: Variant, names: Dictionary) -> Array[String]:
	return _check(data, names, FILE)


static func _parse(text: String, names: Dictionary, file: String) -> Dictionary:
	var json := JSON.new()
	if json.parse(text) != OK:
		return _refused("%s: not valid JSON, line %d: %s" % [
			file, json.get_error_line() + 1, json.get_error_message()])
	var faults := _check(json.data, names, file)
	return {"data": json.data if faults.is_empty() else {}, "faults": faults}


static func _refused(fault: String) -> Dictionary:
	var faults: Array[String] = [fault]
	return {"data": {}, "faults": faults}


static func _check(data: Variant, names: Dictionary, file: String) -> Array[String]:
	var faults: Array[String] = []
	if not data is Dictionary:
		faults.append("%s: must be one object" % file)
		return faults
	var groups: Array[String] = ["endings", "rivals"]
	_check_keys(data, groups, file, faults)
	_check_group(data, "endings", ENDINGS, ENDING_FIELDS, names, file, faults)
	_check_group(data, "rivals", Balance.RIVALS, RIVAL_FIELDS, names, file, faults)
	return faults


## L2. `where` starts every message, here and below.
static func _check_keys(entry: Dictionary, wanted: Array[String], where: String,
		faults: Array[String]) -> void:
	for key in wanted:
		if not entry.has(key):
			faults.append("%s: '%s' is missing" % [where, key])
	for key: Variant in entry:
		if not key in wanted:
			faults.append("%s: '%s' is not known here" % [where, key])


static func _check_group(data: Dictionary, group: String, ids: Array[String],
		fields: Dictionary, names: Dictionary, file: String, faults: Array[String]) -> void:
	if not data.has(group):
		return
	var where := "%s: %s" % [file, group]
	if not data[group] is Dictionary:
		faults.append("%s: must be an object" % where)
		return
	var entries: Dictionary = data[group]
	_check_keys(entries, ids, where, faults)
	for id in ids:
		if entries.has(id):
			_check_entry(entries[id], fields, names, "%s.%s" % [where, id], faults)


static func _check_entry(entry: Variant, fields: Dictionary, names: Dictionary,
		where: String, faults: Array[String]) -> void:
	if not entry is Dictionary:
		faults.append("%s: must be an object" % where)
		return
	var wanted: Array[String] = []
	wanted.assign(fields.keys())
	_check_keys(entry, wanted, where, faults)
	for field in wanted:
		if not entry.has(field):
			continue
		var value: Variant = entry[field]
		if fields[field] == TEXT:
			_check_text(value, names, where, "'%s'" % field, faults)
		elif not value is Array:
			faults.append("%s: '%s' must be an array of strings" % [where, field])
		elif value.is_empty():
			faults.append("%s: '%s' is empty" % [where, field])
		else:
			for i: int in value.size():
				_check_text(value[i], names, where, "paragraph %d of '%s'" % [i + 1, field], faults)


## L2 and L3 for one string. `what` says which one it is.
static func _check_text(value: Variant, names: Dictionary, where: String, what: String,
		faults: Array[String]) -> void:
	if not value is String:
		faults.append("%s: %s must be a string" % [where, what])
		return
	if value.strip_edges() == "":
		faults.append("%s: %s is empty" % [where, what])
		return
	var token := RegEx.create_from_string("\\{([^{}]*)\\}")
	for found in token.search_all(value):
		if not names.has(found.get_string(1)):
			faults.append("%s: %s has the unknown token %s" % [where, what, found.get_string()])
	var rest := token.sub(value, "", true)
	if rest.contains("{") or rest.contains("}"):
		faults.append("%s: %s has a brace that is not part of a token" % [where, what])

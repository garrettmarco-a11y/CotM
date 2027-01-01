class_name RivalData
extends RefCounted
## Loads and checks the rivals (D1 to D4 in hub/specs/rivals.md).
##
## `names` is the parsed names.json. `limits` has rivals, the rival ids in table
## order, and regard_min and regard_max. A fault is a string with the file, the
## id and what is wrong.

const FILE := "rivals.json"

const ORDER_KIND := "order"
const PEOPLE_KIND := "people"
const HOME_KINDS: Array[String] = ["region", "place"]
const BANDS: Array[String] = ["low", "middling", "high"]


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
	var data: Dictionary = json.data.duplicate(true)
	for rival: Dictionary in data["rivals"]:
		rival["regard"] = int(rival["regard"])
	return {"data": data, "faults": faults}


static func _refused(fault: String) -> Dictionary:
	var faults: Array[String] = [fault]
	return {"data": {}, "faults": faults}


static func _check(
		data: Variant, names: Dictionary, limits: Dictionary, file: String
) -> Array[String]:
	var faults: Array[String] = []
	if not data is Dictionary:
		faults.append("%s: the file must be one object" % file)
		return faults
	_check_fields(data, {"rivals": [TYPE_ARRAY]}, {}, file, faults)
	var rivals: Variant = data.get("rivals")
	if rivals is Array and not rivals.is_empty():
		_check_table(rivals, limits["rivals"], file, faults)
		for i in rivals.size():
			_check_rival(rivals[i], names, limits, _where(file, rivals[i], i), faults)
	return faults


## L3. An id that is missing or of the wrong type is a fault of L2 only.
static func _check_table(
		rivals: Array, expected: Array, file: String, faults: Array[String]
) -> void:
	var found := PackedStringArray()
	var wrong := rivals.size() != expected.size()
	for i in rivals.size():
		var id := _id(rivals[i])
		found.append(id if id != "" else "(no id)")
		if id != "" and i < expected.size() and id != expected[i]:
			wrong = true
	if wrong:
		faults.append("%s: rivals: must be exactly %s in that order, not %s" % [
			file, ", ".join(PackedStringArray(expected)), ", ".join(found)])


static func _check_rival(
		rival: Variant, names: Dictionary, limits: Dictionary, where: String,
		faults: Array[String]
) -> void:
	if not rival is Dictionary:
		faults.append("%s: must be an object" % where)
		return
	_check_fields(rival, {
		"id": [TYPE_STRING], "order": [TYPE_STRING], "name": [TYPE_STRING],
		"short_name": [TYPE_STRING], "people": [TYPE_STRING],
		"regard": [TYPE_INT, TYPE_FLOAT], "description": [TYPE_STRING],
		"lines": [TYPE_DICTIONARY],
	}, {"home": [TYPE_STRING]}, where, faults)

	# L4 and L5. An empty or wrongly typed id has been reported already.
	var order := _string(rival, "order")
	if order != "" and _kind(names, order) != ORDER_KIND:
		faults.append("%s: order '%s' is not an Order in names.json" % [where, order])
	if order != "" and _id(rival) != "" and order != _id(rival):
		faults.append("%s: order '%s' is not the same as the id" % [where, order])
	var people := _string(rival, "people")
	if people != "" and _kind(names, people) != PEOPLE_KIND:
		faults.append("%s: people '%s' is not a people in names.json" % [where, people])
	var home := _string(rival, "home")
	if home != "" and _kind(names, home) not in HOME_KINDS:
		faults.append("%s: home '%s' is not a region or place in names.json" % [where, home])

	# L6. Godot reads every JSON number as a float, so 1.0 is whole and 1.5 is not.
	var regard: Variant = rival.get("regard")
	if (regard is int or regard is float) and not (
			regard >= limits["regard_min"] and regard <= limits["regard_max"]
			and regard == floorf(regard)):
		faults.append("%s: regard is %s and must be a whole number from %d to %d" % [
			where, regard, limits["regard_min"], limits["regard_max"]])

	for field: String in ["name", "short_name", "description"]:
		_check_tokens(_string(rival, field), names, "%s: %s" % [where, field], faults)
	if rival.get("lines") is Dictionary:
		_check_lines(rival["lines"], names, "%s: lines" % where, faults)


## L7, and L2 and L8 for each line.
static func _check_lines(
		lines: Dictionary, names: Dictionary, where: String, faults: Array[String]
) -> void:
	var fields := {}
	for band in BANDS:
		fields[band] = [TYPE_ARRAY]
	_check_fields(lines, fields, {}, where, faults)
	for band in BANDS:
		if not lines.get(band) is Array:
			continue
		for i in lines[band].size():
			var line: Variant = lines[band][i]
			var line_where := "%s: %s %d" % [where, band, i + 1]
			if not line is String:
				faults.append("%s: has the wrong type" % line_where)
			elif line == "":
				faults.append("%s: is empty" % line_where)
			else:
				_check_tokens(line, names, line_where, faults)


## L2. Both give the types a field may have.
static func _check_fields(
		entry: Dictionary, required: Dictionary, optional: Dictionary, where: String,
		faults: Array[String]
) -> void:
	for field: String in required:
		if not entry.has(field):
			faults.append("%s: %s is missing" % [where, field])
	for field: Variant in entry:
		var types: Array = required.get(field, optional.get(field, []))
		var value: Variant = entry[field]
		if types.is_empty():
			faults.append("%s: unknown field '%s'" % [where, field])
		elif typeof(value) not in types:
			faults.append("%s: %s has the wrong type" % [where, field])
		elif (value is String or value is Array) and value.is_empty():
			faults.append("%s: %s is empty" % [where, field])


## L8.
static func _check_tokens(
		text: String, names: Dictionary, where: String, faults: Array[String]
) -> void:
	var token := RegEx.create_from_string("\\{([^{}]*)\\}")
	for found in token.search_all(text):
		if not names.has(found.get_string(1)):
			faults.append("%s: the token %s is not in names.json" % [where, found.get_string()])
	var rest := token.sub(text, "", true)
	if rest.contains("{") or rest.contains("}"):
		faults.append("%s: a brace that is not part of a token" % where)


static func _kind(names: Dictionary, id: String) -> String:
	var entry: Variant = names.get(id)
	return str(entry.get("kind", "")) if entry is Dictionary else ""


## A missing field or one of the wrong type reads as empty.
static func _string(entry: Dictionary, field: String) -> String:
	var value: Variant = entry.get(field)
	return value if value is String else ""


static func _id(rival: Variant) -> String:
	return _string(rival, "id") if rival is Dictionary else ""


## Names a rival by their id, or by their place in the list when there is none.
static func _where(file: String, rival: Variant, index: int) -> String:
	var id := _id(rival)
	return "%s: rival %s" % [file, id if id != "" else "number %d" % (index + 1)]

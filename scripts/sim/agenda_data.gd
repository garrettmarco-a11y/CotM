class_name AgendaData
## Loads and checks assets/data/agendas.json: the texts of the Agendas and the
## arenas a rival uses for each. Spec: hub/specs/agendas.md, D1 to D3.
##
## `names` is the content of names.json. `limits` has `agenda_steps`, Agenda id
## to its number of steps, and `rivals`, the list of rival ids.

## Named in the faults when there is no path to name.
const FILE := "agendas.json"
const KINDS: Array[String] = ["scholarly", "actuative"]
const ARENA_KINDS: Array[String] = ["region", "affiliation", "order"]

## The fields of an Agenda. A value stands for its type, and the one entry of an
## array for every entry.
const AGENDA_SHAPE := {
	"id": "",
	"kind": "",
	"title": "",
	"text": "",
	"rival_text": "",
	"foundation": "",
	"rival_arenas": [""],
	"steps": [{"text": "", "success": "", "failure": ""}],
	"culmination": {"text": "", "failure": ""},
	"completed": {"player": "", "rival": ""},
}
const TYPE_WORDS := {
	TYPE_STRING: "a string",
	TYPE_ARRAY: "an array",
	TYPE_DICTIONARY: "an object",
}


## Returns `data`, the whole parsed file, and `faults`, a list of strings. With
## any fault `data` is empty.
static func load_file(path: String, names: Dictionary, limits: Dictionary) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		var reason := error_string(FileAccess.get_open_error())
		return _result({}, _name_file(path, ["cannot be opened: " + reason]))
	return _parse(file.get_as_text(), names, limits, path)


## As load_file, for the text of a file.
static func parse(text: String, names: Dictionary, limits: Dictionary) -> Dictionary:
	return _parse(text, names, limits, FILE)


## Every fault of parsed data, in the order found. Changes nothing.
static func check(data: Variant, names: Dictionary, limits: Dictionary) -> Array[String]:
	return _name_file(FILE, _find_faults(data, names, limits))


static func _parse(text: String, names: Dictionary, limits: Dictionary,
		file_name: String) -> Dictionary:
	var json := JSON.new()
	if json.parse(text) != OK:
		return _result({}, _name_file(file_name, [
			"is not valid JSON: %s, line %d" % [json.get_error_message(), json.get_error_line() + 1],
		]))
	return _result(json.data, _name_file(file_name, _find_faults(json.data, names, limits)))


static func _result(data: Variant, faults: Array[String]) -> Dictionary:
	return {"data": data if faults.is_empty() else {}, "faults": faults}


static func _name_file(file_name: String, faults: Array[String]) -> Array[String]:
	var named: Array[String] = []
	for fault in faults:
		named.append("%s: %s" % [file_name, fault])
	return named


static func _find_faults(data: Variant, names: Dictionary, limits: Dictionary) -> Array[String]:
	var faults: Array[String] = []
	if not data is Dictionary:
		faults.append("must be one object")
		return faults
	_check_value(data, {"agendas": []}, "", names, faults)
	var agendas: Variant = data.get("agendas")
	if not agendas is Array:
		return faults

	var id_counts := {}
	var kinds_used := {}
	for i in agendas.size():
		var agenda: Variant = agendas[i]
		var at := "agendas[%d]" % i
		if agenda is Dictionary:
			var id: Variant = agenda.get("id")
			if id is String and id != "":
				at = id
				id_counts[id] = id_counts.get(id, 0) + 1
			kinds_used[agenda.get("kind")] = true
		_check_value(agenda, AGENDA_SHAPE, at, names, faults)
		if agenda is Dictionary:
			_check_kind(agenda.get("kind"), at, faults)
			_check_arenas(agenda.get("rival_arenas"), at, names, faults)
			_check_step_count(agenda, at, limits["agenda_steps"], faults)

	var repeats := 0
	for id in id_counts:
		if not limits["agenda_steps"].has(id):
			faults.append("%s is not an Agenda that has rules" % id)
		if id_counts[id] > 1:
			faults.append("%s is there %d times" % [id, id_counts[id]])
			repeats += id_counts[id] - 1
	for id in limits["agenda_steps"]:
		if not id_counts.has(id):
			faults.append("%s is missing" % id)
	for kind in KINDS:
		if not kinds_used.has(kind):
			faults.append("agendas has none of kind %s" % kind)
	var different: int = agendas.size() - repeats
	var needed: int = limits["rivals"].size() + 1
	if different < needed:
		faults.append("agendas has %d different Agendas and needs at least %d" % [different, needed])
	return faults


## Checks types, missing, unknown and empty values, and the tokens in all text.
## `at` is where the value is, such as `imperium.steps[0]`.
static func _check_value(value: Variant, shape: Variant, at: String, names: Dictionary,
		faults: Array[String]) -> void:
	if typeof(value) != typeof(shape):
		faults.append("%s must be %s" % [at, TYPE_WORDS[typeof(shape)]])
	elif value is Dictionary:
		var prefix := "" if at == "" else at + "."
		for field in shape:
			if value.has(field):
				_check_value(value[field], shape[field], prefix + field, names, faults)
			else:
				faults.append("%s%s is missing" % [prefix, field])
		for field in value:
			if not shape.has(field):
				faults.append("%s%s is not a known field" % [prefix, field])
	elif value.is_empty():
		faults.append("%s is empty" % at)
	elif value is String:
		_check_tokens(value, at, names, faults)
	elif not shape.is_empty():
		for i in value.size():
			_check_value(value[i], shape[0], "%s[%d]" % [at, i], names, faults)


static func _check_tokens(text: String, at: String, names: Dictionary,
		faults: Array[String]) -> void:
	var token := RegEx.create_from_string("\\{([^{}]*)\\}")
	for found in token.search_all(text):
		if not names.has(found.get_string(1)):
			faults.append("%s has the unknown token %s" % [at, found.get_string()])
	var rest := token.sub(text, "", true)
	if rest.contains("{") or rest.contains("}"):
		faults.append("%s has a brace that is not part of a token" % at)


## The checks below leave a value of the wrong type to _check_value.

static func _check_kind(kind: Variant, at: String, faults: Array[String]) -> void:
	if kind is String and kind != "" and not KINDS.has(kind):
		faults.append("%s.kind is %s and must be %s" % [at, kind, " or ".join(KINDS)])


static func _check_arenas(arenas: Variant, at: String, names: Dictionary,
		faults: Array[String]) -> void:
	if not arenas is Array:
		return
	var counts := {}
	for arena in arenas:
		if arena is String and arena != "":
			counts[arena] = counts.get(arena, 0) + 1
	for arena in counts:
		if not names.has(arena) or not ARENA_KINDS.has(names[arena].get("kind")):
			faults.append("%s.rival_arenas has %s, which is not an arena" % [at, arena])
		if counts[arena] > 1:
			faults.append("%s.rival_arenas has %s %d times" % [at, arena, counts[arena]])


static func _check_step_count(agenda: Dictionary, at: String, agenda_steps: Dictionary,
		faults: Array[String]) -> void:
	var steps: Variant = agenda.get("steps")
	if not steps is Array or not agenda_steps.has(agenda.get("id")):
		return
	var needed: int = agenda_steps[agenda["id"]]
	if steps.size() != needed:
		faults.append("%s.steps has %d steps and must have %d" % [at, steps.size(), needed])

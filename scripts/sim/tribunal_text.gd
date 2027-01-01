class_name TribunalText
## Loads and checks assets/data/tribunal.json: the texts shown for Scrutiny,
## Backlash and tribunals. Spec: hub/specs/scrutiny-and-tribunals.md, D1 and D2.
##
## `names` is the content of names.json. `limits` is empty: this file has none,
## and takes it only to be called like the other loaders.

## Named in the faults when there is no path to name.
const FILE := "tribunal.json"
const KEYS: Array[String] = [
	"warning_near", "warning_due", "opening", "opening_again",
	"survived", "expelled", "backlash",
]


## Returns `data`, the whole parsed file, and `faults`, a list of strings. With
## any fault `data` is empty.
static func load_file(path: String, names: Dictionary, _limits: Dictionary) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		var reason := error_string(FileAccess.get_open_error())
		return _result({}, _name_file(path, ["cannot be opened: " + reason]))
	return _parse(file.get_as_text(), names, path)


## As load_file, for the text of a file.
static func parse(text: String, names: Dictionary, _limits: Dictionary) -> Dictionary:
	return _parse(text, names, FILE)


## Every fault of parsed data, in the order found. Changes nothing.
static func check(data: Variant, names: Dictionary, _limits: Dictionary) -> Array[String]:
	return _name_file(FILE, _find_faults(data, names))


static func _parse(text: String, names: Dictionary, file_name: String) -> Dictionary:
	var json := JSON.new()
	if json.parse(text) != OK:
		return _result({}, _name_file(file_name, [
			"is not valid JSON: %s, line %d" % [json.get_error_message(), json.get_error_line() + 1],
		]))
	return _result(json.data, _name_file(file_name, _find_faults(json.data, names)))


static func _result(data: Variant, faults: Array[String]) -> Dictionary:
	return {"data": data if faults.is_empty() else {}, "faults": faults}


static func _name_file(file_name: String, faults: Array[String]) -> Array[String]:
	var named: Array[String] = []
	for fault in faults:
		named.append("%s: %s" % [file_name, fault])
	return named


static func _find_faults(data: Variant, names: Dictionary) -> Array[String]:
	var faults: Array[String] = []
	if not data is Dictionary:
		faults.append("must be one object")
		return faults
	for key in KEYS:
		if not data.has(key):
			faults.append("%s is missing" % key)
		elif not data[key] is String:
			faults.append("%s must be a string" % key)
		elif data[key] == "":
			faults.append("%s is empty" % key)
		else:
			_check_tokens(data[key], key, names, faults)
	for key in data:
		if not KEYS.has(key):
			faults.append("%s is not a known key" % key)
	return faults


static func _check_tokens(text: String, key: String, names: Dictionary,
		faults: Array[String]) -> void:
	var token := RegEx.create_from_string("\\{([^{}]*)\\}")
	for found in token.search_all(text):
		if not names.has(found.get_string(1)):
			faults.append("%s has the unknown token %s" % [key, found.get_string()])
	var rest := token.sub(text, "", true)
	if rest.contains("{") or rest.contains("}"):
		faults.append("%s has a brace that is not part of a token" % key)

class_name Names
extends RefCounted
## Display names (D1 in hub/specs/wizard-and-origins.md) and the tokens that
## stand for them in other data files (D3).
##
## `names` is always the parsed names.json. A fault is a string with the file,
## the id and what is wrong.

const FILE := "names.json"

const KINDS: Array[String] = [
	"region", "affiliation", "order", "place", "people", "trait", "background",
]

## Ids the rules rely on, with their kinds (L4).
const REQUIRED := {
	"kem": "region", "roth": "region", "ithgar": "region",
	"koinon": "affiliation", "ocelots": "affiliation", "alisei": "affiliation",
	"indago": "order", "verum": "order", "ars": "order",
	"vendex": "order", "aedilis": "order", "rutilis": "order",
	"human": "people",
	"potence": "trait", "charisma": "trait", "foresight": "trait", "magery": "trait",
	"aether": "background", "allies": "background", "apprenti": "background",
	"prestige": "background", "resources": "background",
}


## Returns {data, faults}. With any fault, data is empty.
static func parse(text: String) -> Dictionary:
	return _checked(parse_json(text, FILE), FILE)


## As parse(), for a file. The faults name the path.
static func load_file(path: String) -> Dictionary:
	return _checked(load_json(path), path)


static func check(data: Variant) -> Array[String]:
	return _check(data, FILE)


## The name of an id, as it stands alone.
static func display(names: Dictionary, id: String) -> String:
	if not names.has(id):
		push_error("%s: no name for the id '%s'" % [FILE, id])
		return id
	return names[id]["name"]


## The name of an id, as it stands inside a sentence.
static func in_text(names: Dictionary, id: String) -> String:
	if names.has(id) and names[id].has("in_text"):
		return names[id]["in_text"]
	return display(names, id)


## Replaces each token, such as {kem}, by its name. A name put in is not
## searched for tokens again.
static func fill(names: Dictionary, text: String) -> String:
	var result := ""
	var from := 0
	for token in _token_pattern().search_all(text):
		result += text.substr(from, token.get_start() - from)
		result += display(names, token.get_string(1))
		from = token.get_end()
	return result + text.substr(from)


## What is wrong with the tokens in a text, without file or id. Empty when
## every token is known and there is no other brace.
static func token_faults(names: Dictionary, text: String) -> Array[String]:
	var faults: Array[String] = []
	var pattern := _token_pattern()
	for token in pattern.search_all(text):
		if not names.has(token.get_string(1)):
			faults.append("the token %s is not an id in %s" % [token.get_string(), FILE])
	var rest := pattern.sub(text, "", true)
	if rest.contains("{") or rest.contains("}"):
		faults.append("a brace that is not part of a token in '%s'" % text)
	return faults


## Whether an id uses only a to z, 0 to 9 and _.
static func is_id(id: String) -> bool:
	return RegEx.create_from_string("\\A[a-z0-9_]+\\z").search(id) != null


## Reads JSON without judging what is in it. Returns {data, faults}; data is
## null when there is a fault.
static func parse_json(text: String, file: String) -> Dictionary:
	var faults: Array[String] = []
	var json := JSON.new()
	if json.parse(text) != OK:
		faults.append("%s: not valid JSON, line %d: %s" % [
			file, json.get_error_line() + 1, json.get_error_message()])
		return {"data": null, "faults": faults}
	return {"data": json.data, "faults": faults}


static func load_json(path: String) -> Dictionary:
	var file: FileAccess = null
	if FileAccess.file_exists(path):
		file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		var faults: Array[String] = ["%s: the file does not exist or cannot be read" % path]
		return {"data": null, "faults": faults}
	return parse_json(file.get_as_text(), path)


## Checks the fields of one object (L2). `required` and `optional` map a field
## to "string", "strings" (an array of strings) or "objects" (an array of
## objects). `where` starts every message.
static func field_faults(
		entry: Dictionary, required: Dictionary, optional: Dictionary, where: String
) -> Array[String]:
	var faults: Array[String] = []
	for field in required:
		if not entry.has(field):
			faults.append("%s: the field '%s' is missing" % [where, field])
	for field in entry:
		var type: String = required.get(field, optional.get(field, ""))
		var value: Variant = entry[field]
		if type == "":
			faults.append("%s: unknown field '%s'" % [where, field])
		elif type == "string":
			if not value is String:
				faults.append("%s: '%s' must be a string" % [where, field])
			elif value == "":
				faults.append("%s: '%s' is empty" % [where, field])
		elif not value is Array:
			faults.append("%s: '%s' must be an array" % [where, field])
		elif value.is_empty():
			faults.append("%s: '%s' is empty" % [where, field])
		else:
			for i in value.size():
				var item: Variant = value[i]
				if type == "objects":
					if not item is Dictionary:
						faults.append("%s: item %d of '%s' must be an object" % [where, i + 1, field])
				elif not item is String:
					faults.append("%s: item %d of '%s' must be a string" % [where, i + 1, field])
				elif item == "":
					faults.append("%s: item %d of '%s' is empty" % [where, i + 1, field])
	return faults


static func _checked(read: Dictionary, file: String) -> Dictionary:
	var faults: Array[String] = read["faults"]
	if faults.is_empty():
		faults = _check(read["data"], file)
	return {"data": read["data"] if faults.is_empty() else {}, "faults": faults}


static func _check(data: Variant, file: String) -> Array[String]:
	var faults: Array[String] = []
	if not data is Dictionary:
		faults.append("%s: the file must be one object" % file)
		return faults
	for id: String in data:
		var where := "%s: %s" % [file, id]
		if not is_id(id):
			faults.append("%s: the id '%s' may use only a to z, 0 to 9 and _" % [file, id])
		var entry: Variant = data[id]
		if not entry is Dictionary:
			faults.append("%s: must be an object" % where)
			continue
		faults.append_array(field_faults(
				entry, {"kind": "string", "name": "string"}, {"in_text": "string"}, where))
		var kind: Variant = entry.get("kind")
		if not kind is String or kind == "":
			continue
		if kind not in KINDS:
			faults.append("%s: unknown kind '%s'" % [where, kind])
		elif kind != REQUIRED.get(id, kind):
			faults.append("%s: the kind is '%s' and must be '%s'" % [where, kind, REQUIRED[id]])
	for id: String in REQUIRED:
		if not data.has(id):
			faults.append("%s: %s: missing, and the game needs it as a %s" % [file, id, REQUIRED[id]])
	return faults


static func _token_pattern() -> RegEx:
	return RegEx.create_from_string("\\{([a-z0-9_]+)\\}")

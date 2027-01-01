class_name OriginData
extends RefCounted
## Loads and checks the origins (D2 to D4 in hub/specs/wizard-and-origins.md).
##
## `names` is the parsed names.json. `limits` has origin_scenes, the number of
## scenes in an origin, and name_max_length. A fault is a string with the file,
## the id and what is wrong.

const FILE := "origins.json"

## The traits a choice can raise (L9). Magery is worked out from them.
const CHOICE_TRAITS: Array[String] = ["potence", "charisma", "foresight"]
const MIN_CHOICES := 2


## Returns {data, faults}. With any fault, data is empty.
static func parse(text: String, names: Dictionary, limits: Dictionary) -> Dictionary:
	return _checked(Names.parse_json(text, FILE), names, limits, FILE)


## As parse(), for a file. The faults name the path.
static func load_file(path: String, names: Dictionary, limits: Dictionary) -> Dictionary:
	return _checked(Names.load_json(path), names, limits, path)


static func check(data: Variant, names: Dictionary, limits: Dictionary) -> Array[String]:
	return _check(data, names, limits, FILE)


static func _checked(
		read: Dictionary, names: Dictionary, limits: Dictionary, file: String
) -> Dictionary:
	var faults: Array[String] = read["faults"]
	if faults.is_empty():
		faults = _check(read["data"], names, limits, file)
	return {"data": read["data"] if faults.is_empty() else {}, "faults": faults}


static func _check(
		data: Variant, names: Dictionary, limits: Dictionary, file: String
) -> Array[String]:
	var faults: Array[String] = []
	if not data is Dictionary:
		faults.append("%s: the file must be one object" % file)
		return faults
	faults.append_array(Names.field_faults(
			data, {"default_name": "string", "origins": "objects", "scenes": "objects"}, {}, file))
	faults.append_array(_default_name_faults(data, limits, file))

	var origins := _objects(data, "origins")
	var scenes := _objects(data, "scenes")
	var scene_ids := _ids(scenes)
	for i in origins.size():
		faults.append_array(_origin_faults(
				origins[i], scene_ids, names, limits, _where(file, "origin", origins[i], i)))
	for i in scenes.size():
		faults.append_array(_scene_faults(scenes[i], names, _where(file, "scene", scenes[i], i)))
	faults.append_array(_repeat_faults(_ids(origins), "%s: origin" % file))
	faults.append_array(_repeat_faults(scene_ids, "%s: scene" % file))

	var used := {}
	for origin in origins:
		for id in _strings(origin, "scenes"):
			used[id] = true
	var reported := {}
	for id in scene_ids:
		if not used.has(id) and not reported.has(id):
			reported[id] = true
			faults.append("%s: scene %s: not used by any origin" % [file, id])
	return faults


static func _default_name_faults(data: Dictionary, limits: Dictionary, file: String) -> Array[String]:
	var faults: Array[String] = []
	var default_name := _string(data, "default_name")
	if default_name == "":
		return faults
	# The fallback is empty here, so that a name of spaces only is not
	# replaced by itself and passed.
	if WizardName.clean(default_name, "", limits["name_max_length"]) != default_name:
		faults.append("%s: default_name: '%s' is not a name the game would keep unchanged (1 to %d characters, no space at either end)" % [
			file, default_name, limits["name_max_length"]])
	if default_name.contains("{") or default_name.contains("}"):
		faults.append("%s: default_name: a brace in '%s', where tokens are not replaced" % [
			file, default_name])
	return faults


static func _origin_faults(
		origin: Dictionary, scene_ids: Array[String], names: Dictionary, limits: Dictionary,
		where: String
) -> Array[String]:
	var faults := Names.field_faults(origin, {
		"id": "string", "name": "string", "summary": "string",
		"people": "string", "scenes": "strings",
	}, {}, where)
	faults.append_array(_id_faults(origin, where))
	faults.append_array(_text_faults(origin, ["name", "summary"], names, where))

	var people := _string(origin, "people")
	if people != "":
		var entry: Variant = names.get(people)
		if not entry is Dictionary or entry.get("kind") != "people":
			faults.append("%s: people '%s' is not an id of kind people in %s" % [
				where, people, Names.FILE])

	var listed: Variant = origin.get("scenes")
	if listed is Array and not listed.is_empty() and listed.size() != limits["origin_scenes"]:
		faults.append("%s: has %d scenes and must have %d" % [
			where, listed.size(), limits["origin_scenes"]])
	var counts := _counts(_strings(origin, "scenes"))
	for id: String in counts:
		if counts[id] > 1:
			faults.append("%s: names the scene %s %d times" % [where, id, counts[id]])
		if id not in scene_ids:
			faults.append("%s: names the scene %s, which does not exist" % [where, id])
	return faults


static func _scene_faults(scene: Dictionary, names: Dictionary, where: String) -> Array[String]:
	var faults := Names.field_faults(scene, {
		"id": "string", "title": "string", "text": "strings", "choices": "objects",
	}, {"after": "strings"}, where)
	faults.append_array(_id_faults(scene, where))
	faults.append_array(_text_faults(scene, ["title", "text", "after"], names, where))

	var listed: Variant = scene.get("choices")
	if listed is Array and not listed.is_empty() and listed.size() < MIN_CHOICES:
		faults.append("%s: has %d choice and must have at least %d" % [
			where, listed.size(), MIN_CHOICES])
	var choices := _objects(scene, "choices")
	for i in choices.size():
		var choice := choices[i]
		var choice_where := _where(where, "choice", choice, i)
		faults.append_array(Names.field_faults(
				choice, {"id": "string", "text": "string", "trait": "string"}, {}, choice_where))
		faults.append_array(_id_faults(choice, choice_where))
		faults.append_array(_text_faults(choice, ["text"], names, choice_where))
		var trait_id := _string(choice, "trait")
		if trait_id != "" and trait_id not in CHOICE_TRAITS:
			faults.append("%s: the trait '%s' is not one of %s" % [
				choice_where, trait_id, ", ".join(CHOICE_TRAITS)])
	faults.append_array(_repeat_faults(_ids(choices), "%s: choice" % where))
	return faults


static func _id_faults(entry: Dictionary, where: String) -> Array[String]:
	var faults: Array[String] = []
	var id := _string(entry, "id")
	if id != "" and not Names.is_id(id):
		faults.append("%s: the id '%s' may use only a to z, 0 to 9 and _" % [where, id])
	return faults


static func _repeat_faults(ids: Array[String], what: String) -> Array[String]:
	var faults: Array[String] = []
	var counts := _counts(ids)
	for id: String in counts:
		if counts[id] > 1:
			faults.append("%s %s: the id is used %d times" % [what, id, counts[id]])
	return faults


## Tokens and braces in the given fields, each a string or an array of strings.
static func _text_faults(
		entry: Dictionary, fields: Array[String], names: Dictionary, where: String
) -> Array[String]:
	var faults: Array[String] = []
	for field in fields:
		var texts := _strings(entry, field)
		if entry.get(field) is String:
			texts.append(entry[field])
		for text in texts:
			for fault in Names.token_faults(names, text):
				faults.append("%s: %s: %s" % [where, field, fault])
	return faults


## Names an entry by its id, or by its place in the list when it has none.
static func _where(parent: String, what: String, entry: Dictionary, index: int) -> String:
	var id := _string(entry, "id")
	return "%s: %s %s" % [parent, what, id if id != "" else "number %d" % (index + 1)]


# The readers below pass over values of the wrong type. field_faults() has
# reported those already.

static func _string(entry: Dictionary, field: String) -> String:
	var value: Variant = entry.get(field)
	return value if value is String else ""


static func _strings(entry: Dictionary, field: String) -> Array[String]:
	var result: Array[String] = []
	var value: Variant = entry.get(field)
	if value is Array:
		for item in value:
			if item is String and item != "":
				result.append(item)
	return result


static func _objects(entry: Dictionary, field: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var value: Variant = entry.get(field)
	if value is Array:
		for item in value:
			if item is Dictionary:
				result.append(item)
	return result


static func _ids(entries: Array[Dictionary]) -> Array[String]:
	var result: Array[String] = []
	for entry in entries:
		var id := _string(entry, "id")
		if id != "":
			result.append(id)
	return result


static func _counts(ids: Array[String]) -> Dictionary:
	var counts := {}
	for id in ids:
		counts[id] = counts.get(id, 0) + 1
	return counts

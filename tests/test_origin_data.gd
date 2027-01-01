extends RefCounted
## origins.json and its loader: T41 to T43, T45 and T47 to T50 in
## hub/specs/wizard-and-origins.md.

const NamesScript := preload("res://scripts/sim/names.gd")
const OriginDataScript := preload("res://scripts/sim/origin_data.gd")
const NAMES_PATH := "res://assets/data/names.json"
const PATH := "res://assets/data/origins.json"
const REFERENCE := "res://hub/reference/stage-1-origins.md"
const LIMITS := {"origin_scenes": 3, "name_max_length": 24}

## O2.
const ORIGINS := {
	"urchin": ["urchin_city", "urchin_alley", "citadel_years"],
	"devotee": ["devotee_gate", "devotee_infirmary", "citadel_years"],
}

## O3: the choices of each scene with their traits, in the order shown.
const SCENES := {
	"urchin_city": {"unguarded": "potence", "company": "charisma", "others": "foresight"},
	"urchin_alley": {"rope": "potence", "haggle": "charisma", "notice": "foresight"},
	"devotee_gate": {"voices": "potence", "truth": "charisma", "monastic": "foresight"},
	"devotee_infirmary": {"stand": "potence", "hope": "charisma", "ask": "foresight"},
	"citadel_years": {"refuse": "potence", "missed": "charisma", "examiners": "foresight"},
}

var _names: Dictionary = NamesScript.load_file(NAMES_PATH)["data"]


func test_t41_shipped_files_load() -> String:
	var loaded := OriginDataScript.load_file(PATH, _names, LIMITS)
	if not loaded["faults"].is_empty():
		return str(loaded["faults"])
	var data: Dictionary = loaded["data"]
	if data["default_name"] != "Maren Tallis":
		return "wrong default name"
	if _ids(data["origins"]) != ORIGINS.keys():
		return "wrong origins: %s" % str(_ids(data["origins"]))
	for origin: Dictionary in data["origins"]:
		if origin["scenes"] != ORIGINS[origin["id"]] or origin["people"] != "human":
			return "wrong scenes or people for %s" % origin["id"]
	var ids := _ids(data["scenes"])
	if ids.size() != 5 or ids.count("citadel_years") != 1:
		return "wrong scenes: %s" % str(ids)
	return ""


func test_t42_choices_and_traits() -> String:
	var data := _shipped()
	if data["scenes"].size() != SCENES.size():
		return "expected %d scenes" % SCENES.size()
	for scene: Dictionary in data["scenes"]:
		var found := {}
		for choice: Dictionary in scene["choices"]:
			found[choice["id"]] = choice["trait"]
		if scene["choices"].size() != 3 or found != SCENES.get(scene["id"]) \
				or found.keys() != SCENES[scene["id"]].keys():
			return "%s has %s" % [scene["id"], str(found)]
	return ""


func test_t43_text_is_that_of_the_reference() -> String:
	var reference := _read_reference()
	var data := _shipped()
	var origins := []
	for origin: Dictionary in data["origins"]:
		origins.append({
			"id": origin["id"], "name": _fill(origin["name"]), "summary": _fill(origin["summary"]),
		})
	if origins != reference["origins"]:
		return "origins differ: %s and %s" % [str(origins), str(reference["origins"])]
	if reference["scenes"].size() != 5:
		return "expected 5 scenes in the reference, got %d" % reference["scenes"].size()
	# The reference has no scene ids. Its scenes are in the order of O3.
	for i in SCENES.size():
		var scene := _by_id(data["scenes"], SCENES.keys()[i])
		var choices := []
		for choice: Dictionary in scene["choices"]:
			choices.append([_fill(choice["text"]), _names[choice["trait"]]["name"]])
		var shown := {
			"title": _fill(scene["title"]),
			"text": scene["text"].map(_fill),
			"choices": choices,
			"after": scene.get("after", []).map(_fill),
		}
		if shown != reference["scenes"][i]:
			return "%s differs: %s and %s" % [scene["id"], str(shown), str(reference["scenes"][i])]
	return ""


func test_names_are_tokens() -> String:
	var text := JSON.stringify(_shipped())
	for id: String in ["seral", "nilarian", "gao_atua", "citadel"]:
		if not text.contains("{%s}" % id):
			return "no token for %s" % id
		if text.contains(_names[id]["name"]):
			return "%s is written out" % _names[id]["name"]
	return ""


func test_t45_a_changed_name_is_shown() -> String:
	var names := _names.duplicate(true)
	names["nilarian"]["name"] = "Testville"
	var text: String = _by_id(_shipped()["scenes"], "urchin_city")["text"][0]
	var shown := NamesScript.fill(names, text)
	if not shown.begins_with("Testville is a city without comparison"):
		return "begins '%s'" % shown.left(50)
	return "the old name is still there" if shown.contains("Nilarian") else ""


func test_t47_not_json() -> String:
	for text: String in ["", "not json", "{\"origins\": [", "[]", "null"]:
		var parsed := OriginDataScript.parse(text, _names, LIMITS)
		if parsed["data"] != {} or parsed["faults"].size() != 1:
			return "'%s' gave %s" % [text, str(parsed)]
		if not parsed["faults"][0].contains("origins.json"):
			return "the file is not named: %s" % parsed["faults"][0]
	return ""


func test_t47_after_misspelled() -> String:
	return _one_fault(func(data: Dictionary) -> void:
		var scene := _by_id(data["scenes"], "devotee_infirmary")
		scene["afer"] = scene["after"]
		scene.erase("after")
	, ["devotee_infirmary", "unknown field 'afer'"])


func test_t47_text_empty() -> String:
	return _one_fault(func(data: Dictionary) -> void:
		_by_id(data["scenes"], "urchin_city")["text"] = []
	, ["urchin_city", "'text' is empty"])


func test_t47_origin_id_with_a_capital() -> String:
	return _one_fault(func(data: Dictionary) -> void:
		data["origins"][0]["id"] = "Urchin"
	, ["Urchin", "a to z"])


func test_t47_scene_id_twice() -> String:
	return _one_fault(func(data: Dictionary) -> void:
		data["scenes"].append(_by_id(data["scenes"], "urchin_city").duplicate(true))
	, ["scene urchin_city", "used 2 times"])


func test_t47_choice_id_twice() -> String:
	return _one_fault(func(data: Dictionary) -> void:
		_by_id(data["scenes"], "urchin_alley")["choices"][1]["id"] = "rope"
	, ["urchin_alley", "choice rope", "used 2 times"])


# An origin is added for the next three, so that the shipped scenes stay in
# use and the fault is the only one.

func test_t47_origin_with_two_scenes() -> String:
	return _one_fault(func(data: Dictionary) -> void:
		_add_origin(data, ["urchin_city", "citadel_years"])
	, ["origin test", "has 2 scenes", "3"])


func test_t47_origin_with_an_unknown_scene() -> String:
	return _one_fault(func(data: Dictionary) -> void:
		_add_origin(data, ["urchin_city", "no_such", "citadel_years"])
	, ["origin test", "no_such", "does not exist"])


func test_t47_origin_with_a_scene_twice() -> String:
	return _one_fault(func(data: Dictionary) -> void:
		_add_origin(data, ["urchin_city", "urchin_city", "citadel_years"])
	, ["origin test", "urchin_city", "2 times"])


func test_t47_scene_nobody_uses() -> String:
	return _one_fault(func(data: Dictionary) -> void:
		_add_scene(data, "spare")
	, ["scene spare", "not used"])


func test_t47_scene_with_one_choice() -> String:
	return _one_fault(func(data: Dictionary) -> void:
		_by_id(data["scenes"], "urchin_city")["choices"].resize(1)
	, ["urchin_city", "1 choice", "at least 2"])


func test_t47_trait_magery() -> String:
	return _one_fault(func(data: Dictionary) -> void:
		_by_id(data["scenes"], "urchin_city")["choices"][0]["trait"] = "magery"
	, ["urchin_city", "unguarded", "magery"])


func test_t47_unknown_token() -> String:
	return _one_fault(func(data: Dictionary) -> void:
		_by_id(data["scenes"], "devotee_gate")["text"][0] += " {nowhere}"
	, ["devotee_gate", "{nowhere}"])


func test_t47_default_name_too_long() -> String:
	return _one_fault(func(data: Dictionary) -> void:
		data["default_name"] = "a".repeat(25)
	, ["default_name", "a".repeat(25), "24"])


func test_other_faults() -> String:
	return _first([
		_one_fault(func(d: Dictionary) -> void: d["default_name"] = "   ", ["default_name"]),
		_one_fault(func(d: Dictionary) -> void: d["default_name"] = "{kem}", ["default_name", "brace"]),
		_one_fault(func(d: Dictionary) -> void: d["version"] = "1", ["unknown field 'version'"]),
		_one_fault(func(d: Dictionary) -> void: d.erase("default_name"), ["default_name", "missing"]),
		_one_fault(func(d: Dictionary) -> void: d["scenes"].append("x"), ["item 6", "scenes", "object"]),
		_one_fault(func(d: Dictionary) -> void: d["origins"].append(d["origins"][0].duplicate(true)),
				["origin urchin", "used 2 times"]),
		_one_fault(func(d: Dictionary) -> void: d["origins"][0]["people"] = "kem",
				["urchin", "people", "kem"]),
		_one_fault(func(d: Dictionary) -> void: d["origins"][0]["people"] = "nobody",
				["urchin", "people", "nobody"]),
		_one_fault(func(d: Dictionary) -> void: d["origins"][0]["summary"] = 3.0,
				["urchin", "summary", "string"]),
		_one_fault(func(d: Dictionary) -> void: d["origins"][0]["name"] = "{Kem}",
				["urchin", "name", "brace"]),
		_one_fault(func(d: Dictionary) -> void: d["scenes"][0]["title"] = "The } city",
				["urchin_city", "title", "brace"]),
		_one_fault(func(d: Dictionary) -> void: d["scenes"][0]["after"] = [],
				["urchin_city", "'after' is empty"]),
		_one_fault(func(d: Dictionary) -> void: d["scenes"][0]["text"] = "one",
				["urchin_city", "text", "array"]),
		_one_fault(func(d: Dictionary) -> void: d["scenes"][0]["text"].append(""),
				["urchin_city", "item 2", "empty"]),
		_one_fault(func(d: Dictionary) -> void: d["scenes"][0]["choices"][0].erase("id"),
				["urchin_city", "choice number 1", "id", "missing"]),
		_one_fault(func(d: Dictionary) -> void: d["scenes"][0]["choices"][0]["text"] = "{nowhere}",
				["urchin_city", "unguarded", "{nowhere}"]),
		_one_fault(func(d: Dictionary) -> void: d["scenes"][3]["after"][0] = "{nowhere}",
				["devotee_infirmary", "after", "{nowhere}"]),
	])


func test_values_of_the_wrong_type_do_not_crash() -> String:
	for value: Variant in [null, 3.0, "x", "", [], [null], [[]], {}, {"id": 3.0}, [{"id": []}]]:
		if OriginDataScript.check(value, _names, LIMITS).is_empty():
			return "%s has no fault" % str(value)
		for field: String in ["default_name", "origins", "scenes"]:
			var data := _shipped()
			data[field] = value
			if OriginDataScript.check(data, _names, LIMITS).is_empty() \
					and not (field == "default_name" and value is String and value == "x"):
				return "%s as %s has no fault" % [str(value), field]
	return ""


func test_without_names_nothing_is_offered() -> String:
	var loaded := OriginDataScript.load_file(PATH, {}, LIMITS)
	return "" if loaded["data"] == {} and not loaded["faults"].is_empty() else "it loaded"


func test_missing_file_is_a_fault() -> String:
	var loaded := OriginDataScript.load_file("res://assets/data/no_such.json", _names, LIMITS)
	if loaded["data"] != {} or loaded["faults"].size() != 1:
		return "got %s" % str(loaded)
	return "" if loaded["faults"][0].contains("no_such.json") else "the file is not named"


func test_t48_two_faults_are_both_reported() -> String:
	var data := _shipped()
	_by_id(data["scenes"], "urchin_city")["choices"][0]["trait"] = "magery"
	_by_id(data["scenes"], "devotee_gate")["text"][0] += " {nowhere}"
	var faults: Array = OriginDataScript.check(data, _names, LIMITS)
	if faults.size() != 2:
		return "expected 2 faults, got %s" % str(faults)
	var all := "\n".join(faults)
	for word: String in ["urchin_city", "magery", "devotee_gate", "{nowhere}"]:
		if not all.contains(word):
			return "'%s' is not reported: %s" % [word, all]
	return ""


## Playing it belongs to the order that builds the steps of an origin.
func test_t49_a_third_origin_loads() -> String:
	var data := _shipped()
	_add_scene(data, "test_one")
	_add_scene(data, "test_two")
	_add_origin(data, ["test_one", "test_two", "citadel_years"])
	var parsed := OriginDataScript.parse(JSON.stringify(data), _names, LIMITS)
	if not parsed["faults"].is_empty():
		return str(parsed["faults"])
	return "" if _ids(parsed["data"]["origins"]) == ["urchin", "devotee", "test"] else "wrong origins"


func test_t50_the_rules_contain_no_story_text() -> String:
	var texts: Array[String] = []
	var data := _shipped()
	for origin: Dictionary in data["origins"]:
		texts.append(origin["name"])
	for scene: Dictionary in data["scenes"]:
		texts.append_array(scene["text"])
		texts.append_array(scene.get("after", []))
		for choice: Dictionary in scene["choices"]:
			texts.append(choice["text"])
	var files := _scripts_in("res://scripts/sim")
	if files.is_empty():
		return "no scripts found"
	for file in files:
		for literal in _string_literals(FileAccess.get_file_as_string(file)):
			for text in texts:
				if literal.contains(text) or literal.contains(_fill(text)):
					return "%s contains '%s'" % [file, text]
	return ""


func test_the_search_of_t50_finds_string_literals() -> String:
	var source := "var a := \"one\" # \"no\"\nvar b := 'it\\'s' + \"\"\"two\n\"three\" \"\"\"\nvar c := \"# four\""
	var found := _string_literals(source)
	var expected: Array[String] = ["one", "it's", "two\n\"three\" ", "# four"]
	return "" if found == expected else "got %s" % str(found)


## Breaks a copy of the shipped data in one way. The loader must refuse it with
## one message that has the file and every word in `words`.
func _one_fault(break_it: Callable, words: Array) -> String:
	var data := _shipped()
	break_it.call(data)
	var before := data.duplicate(true)
	var names_before := _names.duplicate(true)
	var faults: Array = OriginDataScript.check(data, _names, LIMITS)
	if data != before or _names != names_before:
		return "check changed the data"
	if faults.size() != 1:
		return "expected one fault with %s, got %s" % [str(words), str(faults)]
	for word: String in ["origins.json"] + words:
		if not faults[0].contains(word):
			return "'%s' does not say '%s'" % [faults[0], word]
	var parsed := OriginDataScript.parse(JSON.stringify(data), _names, LIMITS)
	if parsed["data"] != {} or parsed["faults"] != faults:
		return "parse did not refuse what check refused: %s" % str(parsed)
	return ""


## A fresh copy of the shipped file, read without the loader under test.
func _shipped() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(PATH))


func _add_origin(data: Dictionary, scenes: Array) -> void:
	data["origins"].append({
		"id": "test", "name": "Test", "summary": "A test.", "people": "human", "scenes": scenes,
	})


func _add_scene(data: Dictionary, id: String) -> void:
	data["scenes"].append({
		"id": id, "title": "Test", "text": ["In {kem}."],
		"choices": [
			{"id": "one", "text": "One", "trait": "potence"},
			{"id": "two", "text": "Two", "trait": "foresight"},
		],
	})


func _fill(text: String) -> String:
	return NamesScript.fill(_names, text)


func _ids(entries: Array) -> Array:
	return entries.map(func(entry: Dictionary) -> String: return entry["id"])


func _by_id(entries: Array, id: String) -> Dictionary:
	for entry: Dictionary in entries:
		if entry["id"] == id:
			return entry
	return {}


func _first(problems: Array) -> String:
	for problem: String in problems:
		if problem != "":
			return problem
	return ""


## Reads the story out of the reference: origins with id, name and summary, and
## scenes with title, text, choices (text and trait name) and after.
func _read_reference() -> Dictionary:
	var origins := []
	var scenes := []
	var heading := ""
	var scene := {}
	var summary := RegEx.create_from_string("^`(\\w+)`\\. (.+)$")
	var title := RegEx.create_from_string("^### \\d+\\. (.+?)(?: \\([^)]*\\))?$")
	var choice := RegEx.create_from_string("^- (.+) \\(\\+1 (\\w+)\\)$")
	for line in FileAccess.get_file_as_string(REFERENCE).split("\n"):
		if line.begins_with("## "):
			heading = line.trim_prefix("## ")
		var found := summary.search(line)
		if found:
			origins.append({
				"id": found.get_string(1), "name": heading, "summary": found.get_string(2),
			})
		found = title.search(line)
		if found:
			scene = {"title": found.get_string(1), "text": [], "choices": [], "after": []}
			scenes.append(scene)
		found = choice.search(line)
		if found:
			scene["choices"].append([found.get_string(1), found.get_string(2)])
		if line.begins_with("> "):
			var part := "text" if scene["choices"].is_empty() else "after"
			scene[part].append(line.trim_prefix("> "))
	return {"origins": origins, "scenes": scenes}


func _scripts_in(folder: String) -> Array[String]:
	var result: Array[String] = []
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(".gd"):
			result.append(folder.path_join(file))
	for child in DirAccess.get_directories_at(folder):
		result.append_array(_scripts_in(folder.path_join(child)))
	return result


## The contents of every string in GDScript source, comments left out.
func _string_literals(source: String) -> Array[String]:
	var result: Array[String] = []
	var pattern := RegEx.create_from_string(
			"(?s)#[^\\n]*|\"\"\"(.*?)\"\"\"|'''(.*?)'''|\"((?:\\\\.|[^\"\\\\])*)\"|'((?:\\\\.|[^'\\\\])*)'")
	for found in pattern.search_all(source):
		if not found.get_string().begins_with("#"):
			for group in range(1, 5):
				if found.get_start(group) != -1:
					result.append(found.get_string(group).c_unescape())
	return result

extends RefCounted
## motions.json and its loader: D3a to D3e in hub/specs/council-and-motions.md.
## Of D3d, only that the ninth motion loads.

const PATH := "res://assets/data/motions.json"
const SPEC_PATH := "res://hub/specs/council-and-motions.md"
const SIM_PATH := "res://scripts/sim"
const LIMITS := {"seasons": 8, "rivals": ["verum", "vendex", "rutilis"]}

## From D1 of hub/specs/wizard-and-origins.md. Also used by test_rival_data.gd.
const NAMES := {
	"kem": {"kind": "region", "name": "Kemish Lowlands", "in_text": "the Kemish Lowlands"},
	"roth": {"kind": "region", "name": "Roth"},
	"ithgar": {"kind": "region", "name": "Ithgar"},
	"koinon": {"kind": "affiliation", "name": "Koinon", "in_text": "the Koinon"},
	"indago": {"kind": "order", "name": "Ordo Indago"},
	"verum": {"kind": "order", "name": "Ordo Verum"},
	"ars": {"kind": "order", "name": "Ordo Ars"},
	"vendex": {"kind": "order", "name": "Ordo Vendex"},
	"aedilis": {"kind": "order", "name": "Ordo Aedilis"},
	"rutilis": {"kind": "order", "name": "Ordo Rutilis"},
	"nilarian": {"kind": "place", "name": "Nilarian"},
	"citadel": {"kind": "place", "name": "Citadel", "in_text": "the Citadel"},
	"human": {"kind": "people", "name": "Human"},
	"verath": {"kind": "people", "name": "Verath"},
	"saurokin": {"kind": "people", "name": "Suaruken"},
	"potence": {"kind": "trait", "name": "Potence"},
	"aether": {"kind": "background", "name": "Æther"},
	"allies": {"kind": "background", "name": "Allies"},
	"apprenti": {"kind": "background", "name": "Apprenti"},
	"prestige": {"kind": "background", "name": "Prestige"},
	"resources": {"kind": "background", "name": "Resources"},
}

## The table of C3: the leans of verum, vendex and rutilis.
const LEANS := {
	"envoys": [0, -1, 1],
	"levy": [-1, 1, 1],
	"inquiry": [0, 1, 0],
	"archive": [1, -1, 0],
	"roads": [-1, 0, 1],
	"apprentices": [1, 0, -1],
	"vault": [1, -1, 0],
	"honour": [0, 0, 0],
}


# --- D3a ---

func test_d3a_shipped_file() -> String:
	var loaded := MotionData.load_file(PATH, NAMES, LIMITS)
	if loaded["faults"] != []:
		return "faults: %s" % [loaded["faults"]]
	var spec := FileAccess.get_file_as_string(SPEC_PATH)
	var block := spec.get_slice("### D2.", 1).get_slice("```json\n", 1).get_slice("```", 0)
	var expected: Variant = JSON.parse_string(block)
	if not expected is Dictionary:
		return "D2 was not found in the spec"
	if JSON.stringify(loaded["data"]) != JSON.stringify(whole_as_int(expected)):
		return "the file is not equal to D2"
	return ""


func test_d3a_leans() -> String:
	var found := {}
	for motion: Dictionary in _loaded()["motions"]:
		var leans: Dictionary = motion["leans"]
		found[motion["id"]] = [leans["verum"], leans["vendex"], leans["rutilis"]]
	if found != LEANS or found.keys() != LEANS.keys():
		return "expected %s, got %s" % [LEANS, found]
	return ""


func test_whole_numbers_are_integers() -> String:
	var data := _loaded()
	return "a float is left in the data" if has_float(data) else ""


# --- D3b ---

func test_d3b_not_json() -> String:
	return refusal(MotionData.parse("{\"motions\": [", NAMES, LIMITS),
			["motions.json", "not valid JSON"])


func test_d3b_text_missing() -> String:
	return _one_fault(func(data): _motion(data, "levy").erase("text"),
			["levy", "text is missing"])


func test_d3b_leans_renamed() -> String:
	# One mistake, but two things are wrong: a field is missing and one is unknown.
	return _faults(func(data):
		var levy := _motion(data, "levy")
		levy["lean"] = levy["leans"]
		levy.erase("leans"),
		[["levy", "leans is missing"], ["levy", "unknown field 'lean'"]])


func test_d3b_effects_empty() -> String:
	return _one_fault(func(data): _motion(data, "levy")["effects"] = [],
			["levy", "effects is empty"])


func test_d3b_two_levies() -> String:
	return _one_fault(func(data): _motion(data, "roads")["id"] = "levy",
			["levy", "used 2 times"])


func test_d3b_motion_censure() -> String:
	return _one_fault(func(data): _motion(data, "roads")["id"] = "censure",
			["motion censure", "not allowed"])


func test_d3b_seven_motions() -> String:
	return _one_fault(func(data): data["motions"].pop_back(), ["motions", "7", "8 seasons"])


func test_d3b_lean_missing() -> String:
	return _one_fault(func(data): _motion(data, "levy")["leans"].erase("rutilis"),
			["levy", "leans", "rutilis is missing"])


func test_d3b_lean_of_2() -> String:
	return _one_fault(func(data): _motion(data, "levy")["leans"]["verum"] = 2,
			["levy", "leans", "verum is 2"])


func test_d3b_unknown_effect() -> String:
	return _one_fault(func(data): _motion(data, "levy")["effects"][0]["what"] = "fame",
			["levy", "effect 1", "'fame'"])


func test_d3b_unknown_arena() -> String:
	return _one_fault(func(data): _motion(data, "roads")["effects"][0]["where"] = "nowhere",
			["roads", "where is 'nowhere'"])


func test_d3b_influence_without_who() -> String:
	return _one_fault(func(data): _motion(data, "roads")["effects"][0].erase("who"),
			["roads", "who is missing"])


func test_d3b_amount_0() -> String:
	return _one_fault(func(data): _motion(data, "levy")["effects"][1]["amount"] = 0,
			["levy", "effect 2", "amount is 0"])


func test_d3b_unknown_token() -> String:
	return _one_fault(func(data): _motion(data, "roads")["text"] = "To {nowhere}.",
			["roads", "text", "{nowhere}"])


# --- More of L1 to L7 ---

func test_missing_file() -> String:
	return refusal(MotionData.load_file("res://assets/data/no_such.json", NAMES, LIMITS),
			["res://assets/data/no_such.json", "does not exist"])


func test_not_an_object() -> String:
	return refusal(MotionData.parse("[]", NAMES, LIMITS), ["motions.json", "one object"])


func test_other_faults() -> String:
	# Each change, and what its only fault says.
	for row: Array in [
		[func(data): data.erase("censure"), ["censure is missing"]],
		[func(data): data["version"] = 1, ["unknown field 'version'"]],
		[func(data): data["motions"] = {}, ["motions has the wrong type"]],
		[func(data): data["motions"] = [], ["motions is empty"]],
		[func(data): data["motions"].append(5), ["number 9", "must be an object"]],
		[func(data): data["censure"]["title"] = "", ["censure", "title is empty"]],
		[func(data): data["censure"]["cost"] = 1, ["censure", "unknown field 'cost'"]],
		[func(data): data["censure"]["text"] = "{nowhere}", ["censure", "{nowhere}"]],
		[func(data): _motion(data, "levy")["id"] = "Levy", ["Levy", "only a to z"]],
		[func(data): _motion(data, "levy")["id"] = "levy\n", ["only a to z"]],
		[func(data): _motion(data, "levy")["id"] = 3, ["number 2", "id has the wrong type"]],
		[func(data): _motion(data, "levy")["title"] = 3, ["levy", "title has the wrong type"]],
		[func(data): _motion(data, "levy")["title"] = "A } brace", ["levy", "title", "a brace"]],
		[func(data): _motion(data, "levy")["leans"]["ars"] = 0, ["levy", "'ars' is not a rival"]],
		[func(data): _motion(data, "levy")["leans"]["verum"] = 0.5, ["levy", "verum is 0.5"]],
		[func(data): _motion(data, "levy")["leans"]["verum"] = "1", ["levy", "verum is '1'"]],
		[func(data): _motion(data, "levy")["effects"][0] = 1, ["levy", "must be an object"]],
		[func(data): _effect(data, "levy").erase("what"), ["levy", "what is missing"]],
		[func(data): _effect(data, "levy").erase("amount"), ["levy", "amount is missing"]],
		[func(data): _effect(data, "levy")["amount"] = 1.5, ["levy", "amount is 1.5"]],
		[func(data): _effect(data, "levy")["who"] = "most", ["levy", "unknown field 'who'"]],
		[func(data): _effect(data, "levy")["what"] = "potence", ["levy", "'potence'"]],
		[func(data): _effect(data, "inquiry")["at_least"] = 0, ["inquiry", "at_least is 0"]],
		[func(data): _effect(data, "inquiry")["at_least"] = 1.5, ["inquiry", "at_least is 1.5"]],
		[func(data): _effect(data, "roads")["where"] = "citadel", ["roads", "'citadel'"]],
		[func(data): _effect(data, "roads").erase("where"), ["roads", "where is missing"]],
		[func(data): _effect(data, "roads")["who"] = "highest", ["roads", "who is 'highest'"]],
		[func(data): _effect(data, "honour")["who"] = "most", ["honour", "who is 'most'"]],
	]:
		var message := _one_fault(row[0], row[1])
		if message != "":
			return "%s: %s" % [row[1], message]
	return ""


func test_at_least_is_optional() -> String:
	return _faults(func(data): _effect(data, "inquiry").erase("at_least"), [])


func test_check_changes_nothing() -> String:
	var data := _copy()
	_motion(data, "levy")["leans"]["verum"] = 2.0
	var before := var_to_str(data)
	MotionData.check(data, NAMES, LIMITS)
	return "" if var_to_str(data) == before else "the data was changed"


# --- D3c to D3e ---

func test_d3c_two_faults() -> String:
	return _faults(func(data):
		_motion(data, "levy")["leans"]["verum"] = 2
		_motion(data, "roads")["text"] = "To {nowhere}.",
		[["levy", "verum is 2"], ["roads", "{nowhere}"]])


func test_d3d_ninth_motion_loads() -> String:
	var data := _copy()
	data["motions"].append({
		"id": "test", "title": "Test", "text": "A test.",
		"leans": {"verum": 0, "vendex": 0, "rutilis": 0},
		"effects": [{"what": "allies", "amount": 1}],
	})
	var loaded := MotionData.parse(JSON.stringify(data), NAMES, LIMITS)
	if loaded["faults"] != []:
		return "faults: %s" % [loaded["faults"]]
	var motions: Array = loaded["data"]["motions"]
	return "" if motions.size() == 9 and motions[8]["id"] == "test" else "it is not the ninth"


func test_d3e_no_text_in_the_rules() -> String:
	var data := _loaded()
	var texts: Array[String] = [data["censure"]["title"], data["censure"]["text"]]
	for motion: Dictionary in data["motions"]:
		texts.append_array([motion["title"], motion["text"]])
	if texts.size() != 18:
		return "expected 18 texts, got %d" % texts.size()
	return found_in_literals(texts)


func test_string_literals() -> String:
	var source := "var a := \"one\" # \"no\"\nvar b := 'it\\'s' + \"# two\"\n\"\"\"three\n\"four\" \"\"\"\n"
	var found := string_literals(source)
	var expected: Array[String] = ["one", "it's", "# two", "three\n\"four\" "]
	return "" if found == expected else "got %s" % [found]


# --- Helpers also used by test_rival_data.gd ---

## "" if the loader refused with exactly one fault, which has all of `parts`.
static func refusal(loaded: Dictionary, parts: Array) -> String:
	return refusals(loaded, [parts])


## As refusal(), for several faults in any order.
static func refusals(loaded: Dictionary, expected: Array) -> String:
	var faults: Array = loaded["faults"]
	if faults.size() != expected.size():
		return "expected %d faults, got %s" % [expected.size(), faults]
	if not faults.is_empty() and loaded["data"] != {}:
		return "data is not empty"
	for parts: Array in expected:
		if not faults.any(func(fault): return parts.all(func(part): return fault.contains(part))):
			return "no fault has all of %s: %s" % [parts, faults]
	return ""


static func has_float(value: Variant) -> bool:
	if value is Dictionary:
		return value.values().any(has_float)
	if value is Array:
		return value.any(has_float)
	return value is float


static func whole_as_int(value: Variant) -> Variant:
	if value is Dictionary:
		var result := {}
		for key in value:
			result[key] = whole_as_int(value[key])
		return result
	if value is Array:
		return value.map(whole_as_int)
	return int(value) if value is float else value


## "" if no string literal in scripts/sim/ has any of the texts, either as they
## stand in the file or with their names filled in.
static func found_in_literals(texts: Array[String]) -> String:
	var files := _scripts(SIM_PATH)
	if files.is_empty():
		return "no scripts found"
	var shown := {}
	for id: String in NAMES:
		shown[id] = NAMES[id]["name"]
	for path in files:
		for literal in string_literals(FileAccess.get_file_as_string(path)):
			for text in texts:
				if literal.contains(text) or literal.contains(text.format(shown)):
					return "%s has the text '%s'" % [path, text]
	return ""


## Every string literal of a script, without those in comments.
static func string_literals(source: String) -> Array[String]:
	var pattern := RegEx.create_from_string(
			"#[^\\n]*|\"\"\"([\\s\\S]*?)\"\"\"|'''([\\s\\S]*?)'''"
			+ "|\"((?:\\\\[\\s\\S]|[^\"\\\\])*)\"|'((?:\\\\[\\s\\S]|[^'\\\\])*)'")
	var result: Array[String] = []
	for found in pattern.search_all(source):
		if found.get_string().begins_with("#"):
			continue
		for group in range(1, 5):
			if found.get_start(group) >= 0:
				result.append(found.get_string(group).c_unescape())
	return result


static func _scripts(folder: String) -> Array[String]:
	var result: Array[String] = []
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(".gd"):
			result.append(folder.path_join(file))
	for inner in DirAccess.get_directories_at(folder):
		result.append_array(_scripts(folder.path_join(inner)))
	return result


# --- Helpers ---

func _loaded() -> Dictionary:
	return MotionData.load_file(PATH, NAMES, LIMITS)["data"]


## The shipped file as JSON gives it, to be made faulty.
func _copy() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(PATH))


func _motion(data: Dictionary, id: String) -> Dictionary:
	for motion: Dictionary in data["motions"]:
		if motion["id"] == id:
			return motion
	return {}


func _effect(data: Dictionary, id: String) -> Dictionary:
	return _motion(data, id)["effects"][0]


func _one_fault(change: Callable, parts: Array) -> String:
	return _faults(change, [parts])


## Makes the change in a copy and looks for the faults in parse() and check().
func _faults(change: Callable, expected: Array) -> String:
	var data := _copy()
	change.call(data)
	var wanted := expected.map(func(parts): return ["motions.json"] + parts)
	var message := refusals(MotionData.parse(JSON.stringify(data), NAMES, LIMITS), wanted)
	if message != "":
		return message
	return refusals({"data": {}, "faults": MotionData.check(data, NAMES, LIMITS)}, wanted)

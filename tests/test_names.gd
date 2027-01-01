extends RefCounted
## names.json and its loader: T44, T46 and the names part of T47 in
## hub/specs/wizard-and-origins.md.

const NamesScript := preload("res://scripts/sim/names.gd")
const PATH := "res://assets/data/names.json"

## D1, written out again so that a change to the file is noticed.
const EXPECTED := {
	"kem": {"kind": "region", "name": "Kemish Lowlands", "in_text": "the Kemish Lowlands"},
	"roth": {"kind": "region", "name": "Roth"},
	"ithgar": {"kind": "region", "name": "Ithgar"},
	"koinon": {"kind": "affiliation", "name": "Koinon", "in_text": "the Koinon"},
	"ocelots": {"kind": "affiliation", "name": "Obsidian Ocelots", "in_text": "the Obsidian Ocelots"},
	"alisei": {"kind": "affiliation", "name": "i Alisei"},
	"indago": {"kind": "order", "name": "Ordo Indago"},
	"verum": {"kind": "order", "name": "Ordo Verum"},
	"ars": {"kind": "order", "name": "Ordo Ars"},
	"vendex": {"kind": "order", "name": "Ordo Vendex"},
	"aedilis": {"kind": "order", "name": "Ordo Aedilis"},
	"rutilis": {"kind": "order", "name": "Ordo Rutilis"},
	"nilarian": {"kind": "place", "name": "Nilarian"},
	"seral": {"kind": "place", "name": "Serral"},
	"gao_atua": {"kind": "place", "name": "North Wind"},
	"citadel": {"kind": "place", "name": "Citadel", "in_text": "the Citadel"},
	"lothren": {"kind": "place", "name": "Lothren"},
	"verli": {"kind": "place", "name": "Verli"},
	"solei": {"kind": "place", "name": "Solei"},
	"human": {"kind": "people", "name": "Human"},
	"verath": {"kind": "people", "name": "Verath"},
	"saurokin": {"kind": "people", "name": "Suaruken"},
	"ashmedai": {"kind": "people", "name": "Ashmedai"},
	"mechanoman": {"kind": "people", "name": "Mechanoman"},
	"potence": {"kind": "trait", "name": "Potence"},
	"charisma": {"kind": "trait", "name": "Charisma"},
	"foresight": {"kind": "trait", "name": "Foresight"},
	"magery": {"kind": "trait", "name": "Magery"},
	"aether": {"kind": "background", "name": "Æther"},
	"allies": {"kind": "background", "name": "Allies"},
	"apprenti": {"kind": "background", "name": "Apprenti"},
	"prestige": {"kind": "background", "name": "Prestige"},
	"resources": {"kind": "background", "name": "Resources"},
}


## Keeps the errors that were reported while it is registered.
class ErrorLog extends Logger:
	var messages: Array[String] = []

	func _log_error(
			_function: String, _file: String, _line: int, code: String, rationale: String,
			_editor_notify: bool, _error_type: int, _backtraces: Array[ScriptBacktrace]
	) -> void:
		messages.append(code + rationale)


func test_shipped_file_has_no_faults() -> String:
	var loaded := NamesScript.load_file(PATH)
	return "" if loaded["faults"].is_empty() else str(loaded["faults"])


func test_t44_shipped_file_equals_the_spec() -> String:
	var data: Dictionary = NamesScript.load_file(PATH)["data"]
	if data != EXPECTED:
		return "names.json differs from D1"
	return "" if data.keys() == EXPECTED.keys() else "the order differs from D1"


func test_display_and_in_text() -> String:
	if NamesScript.display(EXPECTED, "koinon") != "Koinon":
		return "wrong name for koinon"
	if NamesScript.in_text(EXPECTED, "koinon") != "the Koinon":
		return "wrong name in a sentence for koinon"
	if NamesScript.in_text(EXPECTED, "roth") != "Roth":
		return "without in_text the name should be used"
	return ""


func test_t46_unknown_id_is_returned_and_reported() -> String:
	for ask: Callable in [NamesScript.display, NamesScript.in_text]:
		var log := ErrorLog.new()
		OS.add_logger(log)
		var got: String = ask.call(EXPECTED, "nowhere")
		OS.remove_logger(log)
		if got != "nowhere":
			return "expected nowhere, got '%s'" % got
		if log.messages.size() != 1 or not log.messages[0].contains("nowhere"):
			return "expected one error naming nowhere, got %s" % str(log.messages)
	return ""


func test_fill() -> String:
	var cases := {
		"": "",
		"no token": "no token",
		"{kem}": "Kemish Lowlands",
		"From {roth} to {gao_atua}, and {roth} again.": "From Roth to North Wind, and Roth again.",
		"the {citadel}": "the Citadel",
	}
	for text: String in cases:
		var got := NamesScript.fill(EXPECTED, text)
		if got != cases[text]:
			return "'%s' gave '%s'" % [text, got]
	return ""


func test_fill_does_not_search_a_name_for_tokens() -> String:
	var names := EXPECTED.duplicate(true)
	names["kem"]["name"] = "{roth}"
	var got := NamesScript.fill(names, "{kem} and {roth}")
	return "" if got == "{roth} and Roth" else "got '%s'" % got


func test_t47_kem_missing() -> String:
	return _one_fault(func(names: Dictionary) -> void: names.erase("kem"), ["kem", "missing"])


func test_every_required_id_is_missed() -> String:
	var required: Array = []
	for id: String in EXPECTED:
		if EXPECTED[id]["kind"] not in ["place", "people"] or id == "human":
			required.append(id)
	if required.size() != 22:
		return "expected 12 arenas, 4 traits, 5 Backgrounds and human, got %d" % required.size()
	for id: String in required:
		var problem := _one_fault(
				func(names: Dictionary) -> void: names.erase(id), [id, "missing"])
		if problem != "":
			return problem
	return ""


func test_each_fault_in_an_entry() -> String:
	return _first([
		_one_fault(func(n: Dictionary) -> void: n["kem"]["kind"] = "town", ["kem", "town"]),
		_one_fault(func(n: Dictionary) -> void: n["kem"]["kind"] = "place", ["kem", "place", "region"]),
		_one_fault(func(n: Dictionary) -> void: n["kem"].erase("name"), ["kem", "name", "missing"]),
		_one_fault(func(n: Dictionary) -> void: n["kem"]["name"] = "", ["kem", "name", "empty"]),
		_one_fault(func(n: Dictionary) -> void: n["kem"]["name"] = 3.0, ["kem", "name", "string"]),
		_one_fault(func(n: Dictionary) -> void: n["koinon"]["in_text"] = "", ["koinon", "in_text", "empty"]),
		_one_fault(func(n: Dictionary) -> void: n["koinon"]["intext"] = "x", ["koinon", "intext", "unknown"]),
		_one_fault(func(n: Dictionary) -> void: n["solei"] = "Solei", ["solei", "object"]),
		_one_fault(func(n: Dictionary) -> void: n["New"] = {"kind": "place", "name": "New"}, ["New", "a to z"]),
	])


func test_two_faults_are_both_reported() -> String:
	var names := EXPECTED.duplicate(true)
	names.erase("kem")
	names["roth"]["kind"] = "town"
	var faults := NamesScript.check(names)
	return "" if faults.size() == 2 else "expected 2 faults, got %s" % str(faults)


func test_text_that_is_not_one_object() -> String:
	for text: String in ["", "{", "not json", "[]", "null", "3"]:
		var parsed := NamesScript.parse(text)
		if parsed["data"] != {} or parsed["faults"].size() != 1:
			return "'%s' gave %s" % [text, str(parsed)]
		if not parsed["faults"][0].contains("names.json"):
			return "the file is not named: %s" % parsed["faults"][0]
	return ""


func test_missing_file_is_a_fault() -> String:
	var loaded := NamesScript.load_file("res://assets/data/no_such.json")
	if loaded["data"] != {} or loaded["faults"].size() != 1:
		return "got %s" % str(loaded)
	return "" if loaded["faults"][0].contains("no_such.json") else "the file is not named"


## Breaks a copy of the names in one way. The loader must refuse it with one
## message that has the file and every word in `words`.
func _one_fault(break_it: Callable, words: Array) -> String:
	var names := EXPECTED.duplicate(true)
	break_it.call(names)
	var before := names.duplicate(true)
	var faults: Array = NamesScript.check(names)
	if names != before:
		return "check changed the data"
	if faults.size() != 1:
		return "expected one fault with %s, got %s" % [str(words), str(faults)]
	for word: String in ["names.json"] + words:
		if not faults[0].contains(word):
			return "'%s' does not say '%s'" % [faults[0], word]
	var parsed := NamesScript.parse(JSON.stringify(names))
	if parsed["data"] != {} or parsed["faults"] != faults:
		return "parse did not refuse what check refused: %s" % str(parsed)
	return ""


func _first(problems: Array) -> String:
	for problem: String in problems:
		if problem != "":
			return problem
	return ""

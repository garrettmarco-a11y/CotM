extends RefCounted
## Spec: hub/specs/scrutiny-and-tribunals.md, D2a to D2d. D1 of the spec is
## written out at the end.

const TribunalTextScript := preload("res://scripts/sim/tribunal_text.gd")
const AgendaTests := preload("res://tests/test_agenda_data.gd")
const PATH := "res://assets/data/tribunal.json"
const NAMES := AgendaTests.NAMES


func test_d2a_shipped_file() -> String:
	var result := TribunalTextScript.load_file(PATH, NAMES, {})
	if result["faults"] != []:
		return "faults: %s" % [result["faults"]]
	return _expect("data", result["data"], SPEC_D1)


func test_d2b_l1_not_json() -> String:
	var result := TribunalTextScript.parse("{\"opening\": \n}", NAMES, {})
	if result["data"] != {} or result["faults"].size() != 1:
		return "got %s" % result
	var fault: String = result["faults"][0]
	return "" if fault.begins_with("tribunal.json: is not valid JSON: ") else fault


func test_d2b_l1_missing_file() -> String:
	return _expect("result", TribunalTextScript.load_file("res://no/tribunal.json", NAMES, {}),
			{"data": {}, "faults": ["res://no/tribunal.json: cannot be opened: File not found"]})


func test_d2b_l1_not_an_object() -> String:
	return _expect_faults(["opening"], ["must be one object"])


func test_d2b_l2_survived_missing() -> String:
	var data := SPEC_D1.duplicate()
	data.erase("survived")
	return _expect_faults(data, ["survived is missing"])


func test_d2b_l2_extra_key() -> String:
	return _expect_faults(_with({"verdict": "Out."}), ["verdict is not a known key"])


func test_d2b_l2_opening_empty() -> String:
	return _expect_faults(_with({"opening": ""}), ["opening is empty"])


func test_d2b_l2_backlash_a_number() -> String:
	return _expect_faults(_with({"backlash": 3}), ["backlash must be a string"])


func test_d2b_l3_unknown_token() -> String:
	return _expect_faults(_with({"expelled": "Go to {nowhere}."}),
			["expelled has the unknown token {nowhere}"])


func test_d2b_l3_stray_braces() -> String:
	for text in ["a { b", "a } b", "{{citadel}}", "{citadel", "}citadel{"]:
		var failure := _expect_faults(_with({"expelled": text}),
				["expelled has a brace that is not part of a token"])
		if failure != "":
			return "%s: %s" % [text, failure]
	return ""


func test_known_token_is_accepted() -> String:
	return _expect("faults",
			TribunalTextScript.check(_with({"expelled": "Leave the {citadel}."}), NAMES, {}), [])


func test_d2c_two_faults() -> String:
	return _expect_faults(_with({"opening": "", "expelled": "{nowhere}"}),
			["opening is empty", "expelled has the unknown token {nowhere}"])


func test_d2d_no_text_in_the_rules() -> String:
	var texts: Array[String] = []
	texts.assign(SPEC_D1.values())
	return AgendaTests.find_in_literals("res://scripts/sim", texts)


func _with(changes: Dictionary) -> Dictionary:
	return SPEC_D1.merged(changes, true)


## Checks the data as it is and as text, and that checking changes nothing.
func _expect_faults(data: Variant, wanted: Array) -> String:
	var named := wanted.map(func(fault: String) -> String: return "tribunal.json: " + fault)
	var before := var_to_str(data)
	var failure := _expect("check", TribunalTextScript.check(data, NAMES, {}), named)
	if failure != "":
		return failure
	if var_to_str(data) != before:
		return "check changed the data"
	return _expect("parse", TribunalTextScript.parse(JSON.stringify(data, "", false), NAMES, {}),
			{"data": {}, "faults": named})


func _expect(what: String, got: Variant, wanted: Variant) -> String:
	return "" if got == wanted else "%s: expected %s, got %s" % [what, wanted, got]


const SPEC_D1 := {
	"warning_near": "People have begun to stop talking when you come in. Not all of them, yet.",
	"warning_due": "Somebody has put your name down for the next Council. It is in pencil.",
	"opening": "There is no motion this season. The chairs have been moved so that yours faces the others, and someone has thought to bring you water. The question is whether you should go on sitting here. You are not asked what you think.",
	"opening_again": "Your chair faces the others again. Someone has kept the notes from last time, and has marked the place.",
	"survived": "It is not enough to be rid of you. The chairs are put back where they were. Everyone is pleasant to you on the stairs, which is how you know they will go on talking about it.",
	"expelled": "The count is read once, and nobody asks to hear it again. Your keys are requested, politely. Two people you have never met offer to see you out, and do not say where to.",
	"backlash": "For a moment everything near you leans the wrong way. Then the world remembers what it was supposed to be, rather hard. Somebody will have noticed.",
}

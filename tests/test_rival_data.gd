extends RefCounted
## rivals.json and its loader: D3d, D4a, D4b and D4d in hub/specs/rivals.md.

const Shared := preload("res://tests/test_motion_data.gd")
const PATH := "res://assets/data/rivals.json"
const NAMES := Shared.NAMES
const LIMITS := {"rivals": ["verum", "vendex", "rutilis"], "regard_min": -3, "regard_max": 3}

## No text may have these: the Agendas and their kinds, and the people under
## "Use with care" in hub/reference/setting-notes.md.
const FORBIDDEN: Array[String] = [
	"Canto Magica", "Forbidden Arts", "Imperium", "Grand Councilor",
	"Scholarly", "Actuative",
	"Sonal", "Salazar", "Ogden", "Firrak", "Hermilien", "Kairen", "Roland", "Grey",
]

## D1, D2 and D3, written out.
const EXPECTED := {
	"rivals": [
		{
			"id": "verum",
			"order": "verum",
			"name": "Ilvaren Tisk",
			"short_name": "Ilvaren",
			"people": "verath",
			"regard": 1,
			"description": "Has corrected the same history for three hundred years, and is nearly happy with it.",
			"lines": {
				"low": [
					"I have made a note of what you said. I have made several.",
					"Three hundred years of records, and you are the first page I have wanted to lose.",
				],
				"middling": [
					"You are in the margins at present. Most people are.",
					"Do tell me what happened. I will tell you where you are wrong.",
				],
				"high": [
					"I have corrected your entry. You come out of it rather well.",
					"Sit down. I have found a very old mistake, and I would like somebody to enjoy it with.",
				],
			},
		},
		{
			"id": "vendex",
			"order": "vendex",
			"name": "Hesh-Karu",
			"short_name": "Hesh-Karu",
			"people": "saurokin",
			"regard": -1,
			"description": "Keeps the lower vault. Has never raised their voice, which people mention.",
			"lines": {
				"low": [
					"You need not speak up. I heard you the first time.",
					"I have counted the keys again. I do that when you visit.",
				],
				"middling": [
					"The lower vault is shut. Was there something else?",
					"You may stay. Please touch nothing.",
				],
				"high": [
					"I have put a chair out for you. It is the one that does not wobble.",
					"If something troubles you, tell me quietly. I will see to it quietly.",
				],
			},
		},
		{
			"id": "rutilis",
			"order": "rutilis",
			"name": "Casimir Drault",
			"short_name": "Casimir",
			"people": "human",
			"home": "roth",
			"regard": 0,
			"description": "Knows every ambassador's children by name. Asks after them.",
			"lines": {
				"low": [
					"I asked after your family. Nobody seemed to know them.",
					"How good to see you. I was only now explaining you to somebody.",
				],
				"middling": [
					"You look well. The ambassador's youngest has a cough, since you did not ask.",
					"We must have dinner. I say that to everyone, and some of them come.",
				],
				"high": [
					"I told the ambassador's daughter about you. She wants to be you, poor child.",
					"Say nothing yet. Let me pour, and then say everything.",
				],
			},
		},
	],
}


# --- D3d ---

func test_d3d_nothing_forbidden() -> String:
	var texts := _texts()
	if texts.size() != 27:
		return "expected 27 texts, got %d" % texts.size()
	for text in texts:
		for word in FORBIDDEN:
			if text.containsn(word):
				return "'%s' has '%s'" % [text, word]
	return ""


# --- D4a ---

func test_d4a_shipped_file() -> String:
	var loaded := RivalData.load_file(PATH, NAMES, LIMITS)
	if loaded["faults"] != []:
		return "faults: %s" % [loaded["faults"]]
	if JSON.stringify(loaded["data"]) != JSON.stringify(EXPECTED):
		return "the file is not equal to D1, D2 and D3"
	return "a float is left in the data" if Shared.has_float(loaded["data"]) else ""


# --- D4b ---

func test_d4b_not_json() -> String:
	return Shared.refusal(RivalData.parse("{\"rivals\": [", NAMES, LIMITS),
			["rivals.json", "not valid JSON"])


func test_d4b_description_missing() -> String:
	return _one_fault(func(data): data["rivals"][0].erase("description"),
			["verum", "description is missing"])


func test_d4b_regard_renamed() -> String:
	# One mistake, but two things are wrong: a field is missing and one is unknown.
	return _faults(func(data):
		data["rivals"][0]["reguard"] = data["rivals"][0]["regard"]
		data["rivals"][0].erase("regard"),
		[["verum", "regard is missing"], ["verum", "unknown field 'reguard'"]])


func test_d4b_leans_added() -> String:
	return _one_fault(func(data): data["rivals"][0]["leans"] = {"levy": -1},
			["verum", "unknown field 'leans'"])


func test_d4b_two_rivals() -> String:
	return _one_fault(func(data): data["rivals"].pop_back(),
			["verum, vendex, rutilis", "not verum, vendex"])


func test_d4b_vendex_first() -> String:
	return _one_fault(func(data): data["rivals"].insert(0, data["rivals"].pop_at(1)),
			["verum, vendex, rutilis", "not vendex, verum, rutilis"])


func test_d4b_wrong_order() -> String:
	return _one_fault(func(data): data["rivals"][0]["order"] = "indago",
			["verum", "order 'indago'", "not the same as the id"])


func test_d4b_people_is_a_region() -> String:
	return _one_fault(func(data): data["rivals"][0]["people"] = "roth",
			["verum", "people 'roth'"])


func test_d4b_home_is_a_people() -> String:
	return _one_fault(func(data): data["rivals"][2]["home"] = "human",
			["rutilis", "home 'human'"])


func test_d4b_regard_4() -> String:
	return _one_fault(func(data): data["rivals"][0]["regard"] = 4,
			["verum", "regard is 4", "from -3 to 3"])


func test_d4b_regard_not_whole() -> String:
	return _one_fault(func(data): data["rivals"][0]["regard"] = 1.5,
			["verum", "regard is 1.5", "whole number"])


func test_d4b_high_missing() -> String:
	return _one_fault(func(data): data["rivals"][1]["lines"].erase("high"),
			["vendex", "lines", "high is missing"])


func test_d4b_high_empty() -> String:
	return _one_fault(func(data): data["rivals"][1]["lines"]["high"] = [],
			["vendex", "lines", "high is empty"])


func test_d4b_unknown_token() -> String:
	return _one_fault(func(data): data["rivals"][1]["lines"]["low"][1] = "To {nowhere}.",
			["vendex", "low 2", "{nowhere}"])


# --- More of L1 to L8 ---

func test_missing_file() -> String:
	return Shared.refusal(RivalData.load_file("res://assets/data/no_such.json", NAMES, LIMITS),
			["res://assets/data/no_such.json", "does not exist"])


func test_not_an_object() -> String:
	return Shared.refusal(RivalData.parse("[]", NAMES, LIMITS), ["rivals.json", "one object"])


func test_other_faults() -> String:
	# Each change to the data, and what its only fault says.
	for row: Array in [
		[func(data): data.erase("rivals"), ["rivals is missing"]],
		[func(data): data["rivals"] = [], ["rivals is empty"]],
		[func(data): data["rivals"] = {}, ["rivals has the wrong type"]],
		[func(data): data["version"] = 1, ["unknown field 'version'"]],
		[func(data): data["rivals"][1] = 5, ["number 2", "must be an object"]],
		[func(data): data["rivals"][1].erase("id"), ["number 2", "id is missing"]],
		[func(data): data["rivals"][0]["name"] = "", ["verum", "name is empty"]],
		[func(data): data["rivals"][0]["name"] = "A {b", ["verum", "name", "a brace"]],
		[func(data): data["rivals"][0]["regard"] = "1", ["verum", "regard has the wrong type"]],
		[func(data): data["rivals"][0]["regard"] = -4, ["verum", "regard is -4"]],
		[func(data): data["rivals"][0]["home"] = "koinon", ["verum", "home 'koinon'"]],
		[func(data): data["rivals"][0]["home"] = "", ["verum", "home is empty"]],
		[func(data): data["rivals"][0]["people"] = "nobody", ["verum", "people 'nobody'"]],
		[func(data): data["rivals"][0]["description"] = "{nowhere}",
				["verum", "description", "{nowhere}"]],
		[func(data): data["rivals"][0]["lines"]["middle"] = ["A."],
				["verum", "lines", "unknown field 'middle'"]],
		[func(data): data["rivals"][0]["lines"]["low"] = "A.",
				["verum", "low has the wrong type"]],
		[func(data): data["rivals"][0]["lines"]["low"][0] = 1,
				["verum", "low 1", "has the wrong type"]],
		[func(data): data["rivals"][0]["lines"]["low"][0] = "", ["verum", "low 1", "is empty"]],
	]:
		var message := _one_fault(row[0], row[1])
		if message != "":
			return "%s: %s" % [row[1], message]
	return ""


func test_order_of_the_wrong_kind() -> String:
	return _faults(func(data): data["rivals"][0]["order"] = "roth",
			[["verum", "'roth' is not an Order"], ["verum", "not the same as the id"]])


func test_every_fault_is_reported() -> String:
	return _faults(func(data):
		data["rivals"][0]["regard"] = 4
		data["rivals"][2]["lines"]["high"][0] = "{nowhere}",
		[["verum", "regard is 4"], ["rutilis", "{nowhere}"]])


func test_home_may_be_a_place() -> String:
	return _faults(func(data): data["rivals"][0]["home"] = "nilarian", [])


func test_check_changes_nothing() -> String:
	var data := _copy()
	data["rivals"][0]["regard"] = 4.0
	var before := var_to_str(data)
	RivalData.check(data, NAMES, LIMITS)
	return "" if var_to_str(data) == before else "the data was changed"


# --- D4d ---

func test_d4d_no_text_in_the_rules() -> String:
	return Shared.found_in_literals(_texts())


# --- Helpers ---

## Every name, short name, description and line in the shipped file.
func _texts() -> Array[String]:
	var texts: Array[String] = []
	for rival: Dictionary in _copy()["rivals"]:
		texts.append_array([rival["name"], rival["short_name"], rival["description"]])
		for band: String in rival["lines"]:
			texts.append_array(rival["lines"][band])
	return texts


## The shipped file as JSON gives it, to be made faulty.
func _copy() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(PATH))


func _one_fault(change: Callable, parts: Array) -> String:
	return _faults(change, [parts])


## Makes the change in a copy and looks for the faults in parse() and check().
func _faults(change: Callable, expected: Array) -> String:
	var data := _copy()
	change.call(data)
	var wanted := expected.map(func(parts): return ["rivals.json"] + parts)
	var message := Shared.refusals(RivalData.parse(JSON.stringify(data), NAMES, LIMITS), wanted)
	if message != "":
		return message
	return Shared.refusals({"data": {}, "faults": RivalData.check(data, NAMES, LIMITS)}, wanted)

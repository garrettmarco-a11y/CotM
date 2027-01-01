extends RefCounted
## The tests D4a to D4f of hub/specs/challenges.md, and the loading part of D5a.
## Previews, playing a challenge and the font belong to later orders.

const PATH := "res://assets/data/challenges.json"
const REFERENCE := "res://hub/reference/challenges.json"
const RULES := "res://scripts/sim"
const IN_FILE := "assets/data/challenges.json: "

const LIMITS := {
	"seasons": 8,
	"approaches_min": 2,
	"approaches_max": 3,
	"amount_max": 10,
	"boost_limit_max": 10,
}

## D1 of hub/specs/wizard-and-origins.md.
const NAMES := {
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

## D5 of hub/specs/challenges.md.
const TEST_BRIDGE := """
{
  "id": "test_bridge",
  "title": "The Bridge at {roth}",
  "kind": "event",
  "arena": "own_order",
  "source": "test",
  "cost": {"influence": 1},
  "text": "A bridge your Order built is leaning. It has asked for you by name.",
  "approaches": [
    {
      "label": "Hold it up",
      "trait": "potence",
      "difficulty": 1,
      "cost": {},
      "boost_limit": 1,
      "success": {"invest": 2},
      "success_text": "It stands. It would like you to visit more.",
      "failure": {"invest": -3},
      "failure_text": "It was a good bridge."
    },
    {
      "label": "Ask a colleague to hold it up",
      "trait": "none",
      "difficulty": 0,
      "cost": {"resources": 2},
      "success": {"regard": 3, "clue": 1},
      "success_text": "They talk the whole time, and mean some of it.",
      "failure": {},
      "failure_text": ""
    }
  ]
}
"""

# Places in the shipped file.
const GRANARY := 3
## Its approach 0 has the trait `none`.
const LEGIONS := 4
const OCELOT := 6

var _wrong := PackedStringArray()


# --- D4a ---

func test_d4a_shipped_file() -> String:
	var loaded := ChallengeData.load_file(PATH, NAMES, LIMITS)
	_same("faults", loaded["faults"], [])
	_same("challenges", loaded["data"].size(), 12)
	var kinds := {"event": 0, "opportunity": 0}
	var approaches := 0
	for challenge in loaded["data"]:
		kinds[challenge["kind"]] += 1
		approaches += challenge["approaches"].size()
	_same("kinds", kinds, {"event": 6, "opportunity": 6})
	_same("approaches", approaches, 30)
	_same("parsed data", _shipped(),
			JSON.parse_string(FileAccess.get_file_as_string(REFERENCE)))
	return _result()


func test_data_keeps_the_order_and_has_integers() -> String:
	var data: Array = ChallengeData.load_file(PATH, NAMES, LIMITS)["data"]
	var raw := _shipped()
	_same("ids", data.map(func(c): return c["id"]), raw.map(func(c): return c["id"]))
	_same("numbers that are floats", _count_floats(data), 0)
	if data.size() == 12:
		var first: Array = data[0]["approaches"]
		_same("boost limit as written", first[2].get("boost_limit"), 5)
		_same("boost limit left out", first[0].has("boost_limit"), false)
		# The order of the keys is the order in which they are applied (D2).
		_same("order of effects", first[2]["success"].keys(),
				["allies", "resources", "prestige", "invest"])
	return _result()


# --- D4b: one fault in each copy ---

func test_d4b_l1_file() -> String:
	_refused_text("not JSON", "[{", "not valid JSON: ")
	_refused_text("empty text", "", "not valid JSON: ")
	_refused_text("an object", "{}", "must be one array of challenges")
	_refused_text("null", "null", "must be one array of challenges")
	return _result()


func test_d4b_l1_missing_file() -> String:
	var loaded := ChallengeData.load_file("res://assets/data/no_such.json", NAMES, LIMITS)
	_same("data", loaded["data"], [])
	_same("number of faults", loaded["faults"].size(), 1)
	for fault in loaded["faults"]:
		_same("start of '%s'" % fault,
				fault.begins_with("assets/data/no_such.json: cannot be read: "), true)
	return _result()


func test_d4b_l2_fields() -> String:
	_fault("sealed_granary: text: missing",
			func(c): c[GRANARY].erase("text"))
	_fault("sealed_granary: cost: missing",
			func(c): c[GRANARY].erase("cost"))
	_fault("sealed_granary: approaches[1].cost: missing",
			func(c): c[GRANARY]["approaches"][1].erase("cost"))
	_fault("sealed_granary: title: empty",
			func(c): c[GRANARY]["title"] = "")
	_fault("sealed_granary: approaches[0].success_text: empty",
			func(c): c[GRANARY]["approaches"][0]["success_text"] = "")
	_fault("sealed_granary: approaches[0].failure_text: empty",
			func(c): c[GRANARY]["approaches"][0]["failure_text"] = "")
	_fault("sealed_granary: cost: must be an object",
			func(c): c[GRANARY]["cost"] = [])
	_fault("sealed_granary: title: must be a string",
			func(c): c[GRANARY]["title"] = null)
	_fault("sealed_granary: approaches: must be an array",
			func(c): c[GRANARY]["approaches"] = {})
	_fault("sealed_granary: approaches[1]: must be an object",
			func(c): c[GRANARY]["approaches"][1] = "x")
	_fault("sealed_granary: approaches[0].difficulty: \"2\" is not a whole number",
			func(c): c[GRANARY]["approaches"][0]["difficulty"] = "2")
	_fault("sealed_granary: note: unknown field",
			func(c): c[GRANARY]["note"] = "x")
	_fault("challenges[3]: must be an object",
			func(c): c[GRANARY] = 5)
	return _result()


## A misspelled field is two faults: one is missing and the other is unknown.
func test_d4b_l2_renamed_field() -> String:
	_faults([
		"sealed_granary: approaches[0].failure_text: missing",
		"sealed_granary: approaches[0].fail_text: unknown field",
	], func(c):
		var approach: Dictionary = c[GRANARY]["approaches"][0]
		approach["fail_text"] = approach["failure_text"]
		approach.erase("failure_text"))
	return _result()


func test_d4b_l3_ids() -> String:
	_fault("Granary: id: \"Granary\" has a character other than a to z, 0 to 9 and _",
			func(c): c[GRANARY]["id"] = "Granary")
	_fault("challenges[6]: id: \"sealed_granary\" is already the id of challenges[3]",
			func(c): c[OCELOT]["id"] = "sealed_granary")
	_fault("challenges[3]: id: empty",
			func(c): c[GRANARY]["id"] = "")
	_fault("challenges[3]: id: must be a string",
			func(c): c[GRANARY]["id"] = 7)
	return _result()


func test_d4b_l4_number_of_challenges() -> String:
	_fault("has 7 challenges, and needs at least 8, one for each season",
			func(c): c.resize(7))
	_faults([], func(c): c.resize(8))
	return _result()


func test_d4b_l5_l6_kind_and_arena() -> String:
	_fault("sealed_granary: kind: \"quest\" is not event or opportunity",
			func(c): c[GRANARY]["kind"] = "quest")
	_fault("sealed_granary: arena: \"solei\" is not an arena",
			func(c): c[GRANARY]["arena"] = "solei")
	_fault("sealed_granary: arena: \"player\" is not an arena",
			func(c): c[GRANARY]["arena"] = "player")
	return _result()


func test_d4b_l7_approaches() -> String:
	_fault("sealed_granary: approaches: has 1, and must have from 2 to 3",
			func(c): c[GRANARY]["approaches"].resize(1))
	_fault("sealed_granary: approaches: has 4, and must have from 2 to 3",
			func(c):
				for label in ["Third", "Fourth"]:
					var more: Dictionary = c[GRANARY]["approaches"][0].duplicate(true)
					more["label"] = label
					c[GRANARY]["approaches"].append(more))
	_fault("sealed_granary: approaches[1].label: \"Same\" is already the label of approaches[0]",
			func(c):
				for approach in c[GRANARY]["approaches"]:
					approach["label"] = "Same")
	return _result()


func test_d4b_l8_trait_and_difficulty() -> String:
	_fault("sealed_granary: approaches[0].trait: \"luck\" is not a trait",
			func(c): c[GRANARY]["approaches"][0]["trait"] = "luck")
	_fault("legions_unpaid: approaches[1].difficulty: 0 is not 1 or more",
			func(c): c[LEGIONS]["approaches"][1]["difficulty"] = 0)
	_fault("legions_unpaid: approaches[0].difficulty: 2 is not 0, and there is no roll",
			func(c): c[LEGIONS]["approaches"][0]["difficulty"] = 2)
	_fault("legions_unpaid: approaches[1].difficulty: 2.5 is not a whole number",
			func(c): c[LEGIONS]["approaches"][1]["difficulty"] = 2.5)
	_fault("legions_unpaid: approaches[1].difficulty: -1 is not 1 or more",
			func(c): c[LEGIONS]["approaches"][1]["difficulty"] = -1)
	return _result()


func test_d4b_l9_no_roll() -> String:
	_fault("legions_unpaid: approaches[0].failure: must be {} without a roll",
			func(c): c[LEGIONS]["approaches"][0]["failure"] = {"prestige": -1})
	_fault("legions_unpaid: approaches[0].failure_text: must be empty without a roll",
			func(c): c[LEGIONS]["approaches"][0]["failure_text"] = "No.")
	_fault("legions_unpaid: approaches[0].boost_limit: not permitted without a roll",
			func(c): c[LEGIONS]["approaches"][0]["boost_limit"] = 2)
	return _result()


func test_d4b_l10_boost_limit() -> String:
	_fault("sealed_granary: approaches[0].boost_limit: -1 is not from 0 to 10",
			func(c): c[GRANARY]["approaches"][0]["boost_limit"] = -1)
	_fault("sealed_granary: approaches[0].boost_limit: 11 is not from 0 to 10",
			func(c): c[GRANARY]["approaches"][0]["boost_limit"] = 11)
	_fault("sealed_granary: approaches[0].boost_limit: 1.5 is not a whole number",
			func(c): c[GRANARY]["approaches"][0]["boost_limit"] = 1.5)
	for limit in [0, 10]:
		_faults([], func(c): c[GRANARY]["approaches"][0]["boost_limit"] = limit)
	return _result()


func test_d4b_l11_costs() -> String:
	for row in [
		[{"apprenti": 1}, "apprenti: unknown cost"],
		[{"scrutiny": 1}, "scrutiny: unknown cost"],
		[{"allies": -1}, "allies: -1 is not from 1 to 10"],
		[{"allies": 0}, "allies: 0 is not from 1 to 10"],
		[{"allies": 1.5}, "allies: 1.5 is not a whole number"],
		[{"allies": 11}, "allies: 11 is not from 1 to 10"],
	]:
		_fault("sealed_granary: cost." + row[1],
				func(c): c[GRANARY]["cost"] = row[0])
		_fault("sealed_granary: approaches[0].cost." + row[1],
				func(c): c[GRANARY]["approaches"][0]["cost"] = row[0])
	_faults([], func(c): c[GRANARY]["cost"] = {
		"influence": 1, "aether": 10, "allies": 1, "prestige": 1, "resources": 1,
	})
	return _result()


func test_d4b_l12_effects() -> String:
	for outcome in ["success", "failure"]:
		for row in [
			[{"gold": 1}, "gold: unknown effect"],
			[{"influence": 1}, "influence: unknown effect"],
			[{"invest": 0}, "invest: 0 is not permitted, leave it out"],
			[{"clue": -1}, "clue: -1 is not from 1 to 10"],
			[{"aether_income": -1}, "aether_income: -1 is not from 1 to 10"],
			[{"regard": 11}, "regard: 11 is not from -10 to 10"],
			[{"regard": 0.5}, "regard: 0.5 is not a whole number"],
		]:
			_fault("sealed_granary: approaches[1].%s.%s" % [outcome, row[1]],
					func(c): c[GRANARY]["approaches"][1][outcome] = row[0])
		_faults([], func(c): c[GRANARY]["approaches"][1][outcome] = {
			"aether": -10, "allies": 10, "prestige": -1, "resources": 1, "apprenti": -1,
			"scrutiny": 1, "invest": -10, "clue": 1, "regard": -10, "aether_income": 10,
		})
	return _result()


func test_d4b_l13_tokens() -> String:
	for field in ["title", "text"]:
		_fault("sealed_granary: %s: {nowhere} is not in names.json" % field,
				func(c): c[GRANARY][field] = "In {nowhere}.")
	for field in ["label", "success_text", "failure_text"]:
		_fault("sealed_granary: approaches[1].%s: {nowhere} is not in names.json" % field,
				func(c): c[GRANARY]["approaches"][1][field] = "In {nowhere}.")
	_fault("sealed_granary: text: a { that is not part of a token",
			func(c): c[GRANARY]["text"] = "A { alone")
	_fault("sealed_granary: text: a } that is not part of a token",
			func(c): c[GRANARY]["text"] = "A } alone")
	_fault("sealed_granary: text: a { that is not part of a token",
			func(c): c[GRANARY]["text"] = "A { before {roth}")
	_faults([], func(c): c[GRANARY]["text"] = "{roth} and {solei}")
	return _result()


# --- D4c and D4d ---

func test_d4c_two_faults() -> String:
	_faults([
		"sealed_granary: approaches[0].trait: \"luck\" is not a trait",
		"ocelot_contract: approaches[1].success.gold: unknown effect",
	], func(c):
		c[GRANARY]["approaches"][0]["trait"] = "luck"
		c[OCELOT]["approaches"][1]["success"] = {"gold": 1})
	return _result()


func test_d4d_missing_id() -> String:
	_fault("challenges[3]: id: missing", func(c): c[GRANARY].erase("id"))
	return _result()


# --- D4e, without the previews ---

func test_d4e_difficulty_as_float() -> String:
	var number := RegEx.create_from_string("\"difficulty\":(\\d+)")
	var shipped := FileAccess.get_file_as_string(PATH)
	_same("difficulties in the text", number.search_all(shipped).size(), 30)
	var loaded := ChallengeData.parse(number.sub(shipped, "\"difficulty\":$1.0", true),
			NAMES, LIMITS)
	_same("faults", loaded["faults"], [])
	_same("numbers that are floats", _count_floats(loaded["data"]), 0)
	_same("data", loaded["data"], ChallengeData.load_file(PATH, NAMES, LIMITS)["data"])
	return _result()


# --- D4f ---

func test_d4f_no_challenge_in_the_rules() -> String:
	var texts := {}
	for challenge in _shipped():
		for field in ["id", "title", "text"]:
			texts[challenge[field]] = true
		for approach in challenge["approaches"]:
			for field in ["label", "success_text", "failure_text"]:
				texts[approach[field]] = true
	texts.erase("")  # failure_text without a roll
	var files := _files_in(RULES)
	_same("the loader is searched", RULES + "/challenge_data.gd" in files, true)
	for path in files:
		for literal in _literals(FileAccess.get_file_as_string(path)):
			for text in texts:
				if literal.contains(text):
					_wrong.append("%s has \"%s\"" % [path, text])
	return _result()


func test_literals_are_found() -> String:
	var source := "var a = \"one\" # \"no\"\nvar b = 'it\\'s' + \"\"\"two\n\"# 2\"\"\"\nvar c = \"\" + &\"three\""
	_same("literals", _literals(source), ["one", "it's", "two\n\"# 2", "", "three"])
	return _result()


# --- D5a, without the display of the title ---

func test_d5_added_challenge() -> String:
	var copy := _shipped()
	copy.append(JSON.parse_string(TEST_BRIDGE))
	var loaded := ChallengeData.parse(JSON.stringify(copy), NAMES, LIMITS)
	_same("faults", loaded["faults"], [])
	_same("challenges", loaded["data"].size(), 13)
	if loaded["data"].size() == 13:
		_same("last", loaded["data"][12]["id"], "test_bridge")
		_same("boost limit", loaded["data"][12]["approaches"][0]["boost_limit"], 1)
	return _result()


# --- The functions ---

func test_check_changes_nothing() -> String:
	var copy := _shipped()
	copy[GRANARY]["approaches"][0]["trait"] = "luck"
	var before := var_to_str(copy)
	_same("faults", ChallengeData.check(copy, NAMES, LIMITS),
			[IN_FILE + "sealed_granary: approaches[0].trait: \"luck\" is not a trait"])
	_same("data", var_to_str(copy), before)
	# What the loader returns passes the check as well.
	_same("loaded data", ChallengeData.check(
			ChallengeData.load_file(PATH, NAMES, LIMITS)["data"], NAMES, LIMITS), [])
	return _result()


func test_limits_are_the_ones_passed_in() -> String:
	for row in [
		["seasons", 13, 1],
		["approaches_min", 3, 6],
		["approaches_max", 2, 6],
		["amount_max", 5, 1],
		["boost_limit_max", 4, 1],
	]:
		var limits := LIMITS.duplicate()
		limits[row[0]] = row[1]
		_same("faults with %s %d" % [row[0], row[1]],
				ChallengeData.check(_shipped(), NAMES, limits).size(), row[2])
	return _result()


# --- Helpers ---

## The shipped file as JSON gives it, new each time.
func _shipped() -> Array:
	return JSON.parse_string(FileAccess.get_file_as_string(PATH))


## Changes a copy of the shipped file and expects exactly this fault.
func _fault(expected: String, change: Callable) -> void:
	_faults([expected], change)


func _faults(expected: Array, change: Callable) -> void:
	var copy := _shipped()
	change.call(copy)
	var loaded := ChallengeData.parse(JSON.stringify(copy), NAMES, LIMITS)
	_same("faults", loaded["faults"], expected.map(func(fault): return IN_FILE + fault))
	_same("data is empty with %s" % [expected], loaded["data"].is_empty(), not expected.is_empty())


func _refused_text(what: String, text: String, start: String) -> void:
	var loaded := ChallengeData.parse(text, NAMES, LIMITS)
	_same("data of " + what, loaded["data"], [])
	_same("number of faults of " + what, loaded["faults"].size(), 1)
	for fault in loaded["faults"]:
		_same("start of '%s'" % fault, fault.begins_with(IN_FILE + start), true)


func _count_floats(value: Variant) -> int:
	if value is float:
		return 1
	var count := 0
	if value is Array:
		for item in value:
			count += _count_floats(item)
	elif value is Dictionary:
		for key in value:
			count += _count_floats(value[key])
	return count


func _files_in(folder: String) -> Array[String]:
	var files: Array[String] = []
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(".gd"):
			files.append(folder + "/" + file)
	for inner in DirAccess.get_directories_at(folder):
		files.append_array(_files_in(folder + "/" + inner))
	return files


## Every string literal of a script, without its quotes. Comments are skipped.
func _literals(source: String) -> Array[String]:
	var found: Array[String] = []
	var at := 0
	while at < source.length():
		if source[at] == "#":
			var end := source.find("\n", at)
			at = source.length() if end == -1 else end
		elif source[at] == "\"" or source[at] == "'":
			var quote := source[at]
			if source.substr(at, 3) == quote.repeat(3):
				quote = quote.repeat(3)
			var start := at + quote.length()
			at = start
			while at < source.length() and source.substr(at, quote.length()) != quote:
				at += 2 if source[at] == "\\" else 1
			found.append(source.substr(start, at - start).c_unescape())
			at += quote.length()
		else:
			at += 1
	return found


func _same(what: String, got: Variant, expected: Variant) -> void:
	if got != expected:
		_wrong.append("%s: expected %s, got %s" % [what, expected, got])


## The runner uses one instance for the whole file, so each test starts clean.
func _result() -> String:
	var message := "; ".join(_wrong)
	_wrong.clear()
	return message

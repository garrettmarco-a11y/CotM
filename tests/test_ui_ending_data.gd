extends RefCounted
## Spec: hub/specs/play-screen.md, H1, H2, H7 and H8 of 9.4. H3 to H6 need the
## ending page.

const EndingDataScript := preload("res://scripts/ui/ending_data.gd")
const AgendaTests := preload("res://tests/test_agenda_data.gd")
const PATH := "res://assets/data/endings.json"
const SPEC_PATH := "res://hub/specs/play-screen.md"
const NAMES_PATH := "res://assets/data/names.json"
const AGENDAS_PATH := "res://assets/data/agendas.json"
## The people under "Use with care" in hub/reference/setting-notes.md.
const PEOPLE: Array[String] = [
	"Sonal", "Salazar", "Ogden", "Firrak", "Hermilien", "Kairen", "Roland", "Grey",
]


func test_h1_shipped_file_has_no_faults() -> String:
	var result := EndingDataScript.load_file(PATH, _names())
	if result["faults"] != []:
		return "faults: %s" % [result["faults"]]
	return _expect("data", result["data"], _shipped())


func test_h1_shipped_file_is_the_block_in_the_spec() -> String:
	var spec := FileAccess.get_file_as_string(SPEC_PATH).replace("\r\n", "\n")
	var section := spec.find("\n### 9.2 ")
	var start := spec.find("```json\n", section)
	var end := spec.find("\n```", start)
	if section < 0 or start < 0 or end < 0:
		return "no JSON block in 9.2 of %s" % SPEC_PATH
	start += "```json\n".length()
	# The line break before the closing fence ends the file.
	var block := spec.substr(start, end + 1 - start)
	var shipped := FileAccess.get_file_as_string(PATH).replace("\r\n", "\n")
	return "" if shipped == block else "%s is not the block in 9.2" % PATH


func test_h2_l1_not_json() -> String:
	var result := EndingDataScript.parse("{\"endings\": \n}", _names())
	if result["data"] != {} or result["faults"].size() != 1:
		return "got %s" % result
	var fault: String = result["faults"][0]
	return "" if fault.begins_with("endings.json: not valid JSON, line ") else fault


func test_h2_l1_missing_file() -> String:
	return _expect("result", EndingDataScript.load_file("res://no/endings.json", _names()),
			{"data": {}, "faults": ["res://no/endings.json: cannot be opened: File not found"]})


func test_h2_l1_not_an_object() -> String:
	return _expect_faults([], ["must be one object"])


func test_h2_l2_expelled_missing() -> String:
	var data := _shipped()
	data["endings"].erase("expelled")
	return _expect_faults(data, ["endings: 'expelled' is missing"])


func test_h2_l2_fifth_ending() -> String:
	var data := _shipped()
	data["endings"]["resigned"] = data["endings"]["expelled"].duplicate(true)
	return _expect_faults(data, ["endings: 'resigned' is not known here"])


func test_h2_l2_vendex_without_finished() -> String:
	var data := _shipped()
	data["rivals"]["vendex"].erase("finished")
	return _expect_faults(data, ["rivals.vendex: 'finished' is missing"])


func test_h2_l2_text_an_empty_array() -> String:
	return _expect_faults(_with("endings", "expelled", "text", []),
			["endings.expelled: 'text' is empty"])


func test_h2_l2_title_a_number() -> String:
	return _expect_faults(_with("endings", "expelled", "title", 3),
			["endings.expelled: 'title' must be a string"])


func test_h2_l3_unknown_token() -> String:
	return _expect_faults(_with("endings", "expelled", "text", ["Out.", "To {nowhere}."]),
			["endings.expelled: paragraph 2 of 'text' has the unknown token {nowhere}"])


func test_h2_two_faults() -> String:
	var data := _with("endings", "expelled", "title", 3)
	data["rivals"]["vendex"].erase("finished")
	return _expect_faults(data, [
		"endings.expelled: 'title' must be a string",
		"rivals.vendex: 'finished' is missing",
	])


func test_l2_groups() -> String:
	var data := _shipped()
	data.erase("rivals")
	data["extra"] = {}
	var failure := _expect_faults(data, ["'rivals' is missing", "'extra' is not known here"])
	if failure != "":
		return failure
	data = _shipped()
	data["endings"] = []
	return _expect_faults(data, ["endings: must be an object"])


func test_l2_rivals() -> String:
	var data := _shipped()
	data["rivals"].erase("verum")
	data["rivals"]["ars"] = {}
	data["rivals"]["rutilis"] = "gone"
	return _expect_faults(data, [
		"rivals: 'verum' is missing",
		"rivals: 'ars' is not known here",
		"rivals.rutilis: must be an object",
	])


func test_l2_fields() -> String:
	var cases := [
		["endings", "expelled", "title", "", "'title' is empty"],
		["endings", "expelled", "text", "Out.", "'text' must be an array of strings"],
		["endings", "expelled", "text", ["Out.", ""], "paragraph 2 of 'text' is empty"],
		["endings", "expelled", "text", [3], "paragraph 1 of 'text' must be a string"],
		["endings", "expelled", "note", "Out.", "'note' is not known here"],
		["rivals", "verum", "finished", " ", "'finished' is empty"],
		["rivals", "verum", "unfinished", ["a"], "'unfinished' must be a string"],
		["rivals", "verum", "note", "a", "'note' is not known here"],
	]
	for case: Array in cases:
		var failure := _expect_faults(_with(case[0], case[1], case[2], case[3]),
				["%s.%s: %s" % [case[0], case[1], case[4]]])
		if failure != "":
			return failure
	return ""


func test_l3_braces_in_every_kind_of_text() -> String:
	for text: String in ["a { b", "a } b", "{{citadel}}", "{citadel", "}citadel{"]:
		for place: Array in [["endings", "expelled", "title"], ["rivals", "verum", "finished"]]:
			var failure := _expect_faults(_with(place[0], place[1], place[2], text),
					["%s.%s: '%s' has a brace that is not part of a token" % place])
			if failure != "":
				return "%s: %s" % [text, failure]
	return ""


func test_known_token_is_accepted() -> String:
	var data := _with("endings", "expelled", "title", "Out of the {citadel}")
	return _expect("faults", EndingDataScript.check(data, _names()), [])


func test_check_changes_nothing() -> String:
	var faulty := _with("endings", "expelled", "title", 3)
	faulty["rivals"]["vendex"].erase("finished")
	for data: Dictionary in [_shipped(), faulty]:
		var names := _names()
		var data_before := var_to_str(data)
		var names_before := var_to_str(names)
		EndingDataScript.check(data, names)
		if var_to_str(data) != data_before:
			return "check changed the data"
		if var_to_str(names) != names_before:
			return "check changed the names"
	return ""


func test_h7_words_to_avoid() -> String:
	var file := FileAccess.get_file_as_string(PATH)
	if file == "":
		return "%s is empty or missing" % PATH
	if RegEx.create_from_string("[0-9]").search(file) != null:
		return "a digit is in the file"
	var words: Array[String] = ["god", "machine"]
	words.append_array(PEOPLE)
	var agendas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(AGENDAS_PATH))
	var titles := _agenda_titles(agendas)
	if titles.size() != 4:
		return "expected 4 Agenda titles, got %s" % [titles]
	words.append_array(titles)
	for word in words:
		if file.containsn(word):
			return "'%s' is in the file" % word
	return ""


func test_h8_no_text_in_scripts_or_scenes() -> String:
	var texts: Array[String] = []
	_collect_strings(_shipped(), texts)
	# 4 titles, 4 texts of 2 paragraphs and 3 rivals with 2 texts.
	if texts.size() != 18:
		return "expected 18 texts, got %d" % texts.size()
	var failure := AgendaTests.find_in_literals("res://scripts", texts)
	return failure if failure != "" else _find_in_files("res://scenes", texts)


## Looks at the whole of each scene, where a quote in a text is escaped.
func _find_in_files(folder: String, texts: Array[String]) -> String:
	for inner in DirAccess.get_directories_at(folder):
		var failure := _find_in_files(folder.path_join(inner), texts)
		if failure != "":
			return failure
	for file in DirAccess.get_files_at(folder):
		if file.get_extension() not in ["tscn", "gd", "tres"]:
			continue
		var content := FileAccess.get_file_as_string(folder.path_join(file))
		for text in texts:
			if content.contains(text) or content.contains(text.replace("\"", "\\\"")):
				return "%s has the text: %s" % [folder.path_join(file), text]
	return ""


func _agenda_titles(agendas: Dictionary) -> Array[String]:
	var titles: Array[String] = []
	for agenda: Dictionary in agendas["agendas"]:
		titles.append(agenda["title"])
	return titles


func _collect_strings(value: Variant, into: Array[String]) -> void:
	if value is String:
		into.append(value)
	elif value is Array:
		for entry: Variant in value:
			_collect_strings(entry, into)
	elif value is Dictionary:
		_collect_strings(value.values(), into)


func _names() -> Dictionary:
	return Names.load_file(NAMES_PATH)["data"]


## A fresh copy of the shipped data, read without the loader.
func _shipped() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(PATH))


## The shipped data with one field of one entry set.
func _with(group: String, id: String, field: String, value: Variant) -> Dictionary:
	var data := _shipped()
	data[group][id][field] = value
	return data


## Checks the data as it is and as text.
func _expect_faults(data: Variant, wanted: Array) -> String:
	var named := wanted.map(func(fault: String) -> String: return "endings.json: " + fault)
	var failure := _expect("check", EndingDataScript.check(data, _names()), named)
	if failure != "":
		return failure
	return _expect("parse", EndingDataScript.parse(JSON.stringify(data, "", false), _names()),
			{"data": {}, "faults": named})


func _expect(what: String, got: Variant, wanted: Variant) -> String:
	return "" if got == wanted else "%s: expected %s, got %s" % [what, wanted, got]

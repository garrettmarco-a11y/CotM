extends RefCounted
## Spec: hub/specs/agendas.md, D3a to D3e. D2 of the spec is written out at the
## end, as is D1 of wizard-and-origins.md.

const AgendaDataScript := preload("res://scripts/sim/agenda_data.gd")
const PATH := "res://assets/data/agendas.json"
const SIM_DIR := "res://scripts/sim"
const LIMITS := {
	"agenda_steps": {"canto_magica": 4, "forbidden_arts": 4, "imperium": 4, "grand_councilor": 4},
	"rivals": ["verum", "vendex", "rutilis"],
}


func test_d3a_shipped_file() -> String:
	var result := AgendaDataScript.load_file(PATH, NAMES, LIMITS)
	if result["faults"] != []:
		return "faults: %s" % [result["faults"]]
	if JSON.stringify(result["data"], "", false) != JSON.stringify(_spec_data(), "", false):
		return "the file is not D2 of the spec"
	var table := []
	for agenda in result["data"]["agendas"]:
		table.append([agenda["id"], agenda["kind"], agenda["rival_arenas"]])
	return _expect("table", table, [
		["canto_magica", "scholarly", ["indago", "ars"]],
		["forbidden_arts", "scholarly", ["vendex", "ocelots"]],
		["imperium", "actuative", ["roth", "kem", "ithgar"]],
		["grand_councilor", "actuative", ["aedilis", "koinon"]],
	])


func test_d3b_l1_not_json() -> String:
	var result := AgendaDataScript.parse("{\"agendas\": [\n}", NAMES, LIMITS)
	if result["data"] != {} or result["faults"].size() != 1:
		return "got %s" % result
	var fault: String = result["faults"][0]
	return "" if fault.begins_with("agendas.json: is not valid JSON: ") else fault


func test_d3b_l1_missing_file() -> String:
	return _expect("result", AgendaDataScript.load_file("res://no/agendas.json", NAMES, LIMITS),
			{"data": {}, "faults": ["res://no/agendas.json: cannot be opened: File not found"]})


func test_d3b_l1_not_an_object() -> String:
	return _expect_faults([], ["must be one object"])


func test_d3b_l2_foundation_missing() -> String:
	var data := _spec_data()
	data["agendas"][0].erase("foundation")
	return _expect_faults(data, ["canto_magica.foundation is missing"])


func test_d3b_l2_rival_text_missing() -> String:
	var data := _spec_data()
	data["agendas"][0].erase("rival_text")
	return _expect_faults(data, ["canto_magica.rival_text is missing"])


func test_d3b_rival_text_is_checked_like_the_other_texts() -> String:
	var faults := {
		"": "is empty",
		7: "must be a string",
		"They are in {nowhere}.": "has the unknown token {nowhere}",
		"They are in { the vault.": "has a brace that is not part of a token",
		"They are in } the vault.": "has a brace that is not part of a token",
	}
	for value: Variant in faults:
		var data := _spec_data()
		data["agendas"][3]["rival_text"] = value
		var failure := _expect_faults(data, ["grand_councilor.rival_text " + faults[value]])
		if failure != "":
			return "'%s': %s" % [value, failure]
	return ""


func test_d3b_l2_completed_without_rival() -> String:
	var data := _spec_data()
	data["agendas"][1]["completed"].erase("rival")
	return _expect_faults(data, ["forbidden_arts.completed.rival is missing"])


func test_d3b_l2_text_renamed() -> String:
	var data := _spec_data()
	data["agendas"][2]["txt"] = data["agendas"][2]["text"]
	data["agendas"][2].erase("text")
	return _expect_faults(data,
			["imperium.text is missing", "imperium.txt is not a known field"])


func test_d3b_l2_wrong_types_and_empty() -> String:
	var data := _spec_data()
	data["agendas"][0]["title"] = 3
	data["agendas"][0]["culmination"] = "text"
	data["agendas"][0]["steps"][1]["success"] = ""
	data["agendas"][0]["steps"][2] = []
	data["agendas"][1]["rival_arenas"] = []
	data["agendas"][2]["rival_arenas"][1] = 5
	data["more"] = true
	return _expect_faults(data, [
		"more is not a known field",
		"canto_magica.title must be a string",
		"canto_magica.steps[1].success is empty",
		"canto_magica.steps[2] must be an object",
		"canto_magica.culmination must be an object",
		"forbidden_arts.rival_arenas is empty",
		"imperium.rival_arenas[1] must be a string",
	])


func test_d3b_l2_agendas_missing_or_not_an_array() -> String:
	var failure := _expect_faults({}, ["agendas is missing"])
	return failure if failure != "" else _expect_faults({"agendas": "x"}, ["agendas must be an array"])


func test_d3b_agendas_empty() -> String:
	return _expect_faults({"agendas": []}, [
		"agendas is empty",
		"canto_magica is missing", "forbidden_arts is missing",
		"imperium is missing", "grand_councilor is missing",
		"agendas has none of kind scholarly", "agendas has none of kind actuative",
		"agendas has 0 different Agendas and needs at least 4",
	])


func test_d3b_l2_entry_not_an_object_or_without_id() -> String:
	var data := _spec_data()
	data["agendas"].append(7)
	data["agendas"][3].erase("id")
	return _expect_faults(data, [
		"agendas[3].id is missing",
		"agendas[4] must be an object",
		"grand_councilor is missing",
	])


func test_d3b_l3_two_imperium() -> String:
	var data := _spec_data()
	data["agendas"].append(data["agendas"][2].duplicate(true))
	return _expect_faults(data, ["imperium is there 2 times"])


func test_d3b_l3_imperium_in_place_of_another() -> String:
	var data := _spec_data()
	data["agendas"][3] = data["agendas"][2].duplicate(true)
	return _expect_faults(data, [
		"imperium is there 2 times",
		"grand_councilor is missing",
		"agendas has 3 different Agendas and needs at least 4",
	])


func test_d3b_l3_apotheosis() -> String:
	var data := _spec_data()
	var extra: Dictionary = data["agendas"][2].duplicate(true)
	extra["id"] = "apotheosis"
	data["agendas"].append(extra)
	return _expect_faults(data, ["apotheosis is not an Agenda that has rules"])


func test_d3b_l4_kind_secret() -> String:
	var data := _spec_data()
	data["agendas"][0]["kind"] = "secret"
	return _expect_faults(data,
			["canto_magica.kind is secret and must be scholarly or actuative"])


func test_d3b_l4_all_scholarly() -> String:
	var data := _spec_data()
	data["agendas"][2]["kind"] = "scholarly"
	data["agendas"][3]["kind"] = "scholarly"
	return _expect_faults(data, ["agendas has none of kind actuative"])


func test_d3b_l3_l5_grand_councilor_left_out() -> String:
	var data := _spec_data()
	data["agendas"].remove_at(3)
	return _expect_faults(data, [
		"grand_councilor is missing",
		"agendas has 3 different Agendas and needs at least 4",
	])


func test_d3b_l6_solei() -> String:
	var data := _spec_data()
	data["agendas"][2]["rival_arenas"].append("solei")
	return _expect_faults(data, ["imperium.rival_arenas has solei, which is not an arena"])


func test_d3b_l6_unknown_and_repeated_arena() -> String:
	var data := _spec_data()
	data["agendas"][0]["rival_arenas"] = ["nowhere", "ars", "ars"]
	return _expect_faults(data, [
		"canto_magica.rival_arenas has nowhere, which is not an arena",
		"canto_magica.rival_arenas has ars 2 times",
	])


func test_d3b_l7_three_steps() -> String:
	var data := _spec_data()
	data["agendas"][0]["steps"].remove_at(3)
	return _expect_faults(data, ["canto_magica.steps has 3 steps and must have 4"])


func test_d3b_l2_l7_no_steps() -> String:
	var data := _spec_data()
	data["agendas"][0]["steps"] = []
	return _expect_faults(data, [
		"canto_magica.steps is empty",
		"canto_magica.steps has 0 steps and must have 4",
	])


func test_d3b_l8_unknown_token() -> String:
	var data := _spec_data()
	data["agendas"][1]["steps"][0]["text"] += " {nowhere}"
	return _expect_faults(data,
			["forbidden_arts.steps[0].text has the unknown token {nowhere}"])


func test_d3b_l8_stray_braces() -> String:
	for text in ["a { b", "a } b", "{{citadel}}", "{citadel", "}citadel{"]:
		var data := _spec_data()
		data["agendas"][2]["completed"]["player"] = text
		var failure := _expect_faults(data,
				["imperium.completed.player has a brace that is not part of a token"])
		if failure != "":
			return "%s: %s" % [text, failure]
	return ""


func test_d3c_two_faults() -> String:
	var data := _spec_data()
	data["agendas"][0]["kind"] = "secret"
	data["agendas"][3]["culmination"]["failure"] = "{nowhere}"
	return _expect_faults(data, [
		"canto_magica.kind is secret and must be scholarly or actuative",
		"grand_councilor.culmination.failure has the unknown token {nowhere}",
	])


func test_d3d_no_text_in_the_rules() -> String:
	var texts: Array[String] = []
	for agenda in _spec_data()["agendas"]:
		agenda.erase("id")
		agenda.erase("kind")
		agenda.erase("rival_arenas")
		_collect_strings(agenda, texts)
	# 4 titles, texts, rival_texts and foundations; 14 steps of 3; 4 culminations and 4 endings of 2.
	if texts.size() != 80:
		return "expected 80 texts, got %d" % texts.size()
	return find_in_literals(SIM_DIR, texts)


func test_string_literals_are_read_from_code() -> String:
	var source := "var a := \"one\" # \"no\", it's not\nvar b := 'two \\' #2'\n" \
			+ "## \"no\"\nvar c := \"\"\"three \"x\"\nlines\"\"\" + \"\" + \"fo\\\"ur\""
	return _expect("literals", string_literals(source),
			["one", "two ' #2", "three \"x\"\nlines", "", "fo\"ur"])


func test_d3e_people_and_words_to_avoid() -> String:
	var texts: Array[String] = []
	_collect_strings(_spec_data(), texts)
	for text in texts:
		for word in ["Sonal", "Salazar", "Ogden", "Firrak", "Hermilien", "Kairen",
				"Roland", "Grey", "machine", "god"]:
			if text.containsn(word):
				return "'%s' is in: %s" % [word, text]
	return ""


## Shared with test_tribunal_text.gd. Returns "" if no string literal of a script
## in `folder`, or in a folder inside it, has any of the texts in it.
static func find_in_literals(folder: String, texts: Array[String]) -> String:
	var files := 0
	var folders := [folder]
	while not folders.is_empty():
		var current: String = folders.pop_back()
		for inner in DirAccess.get_directories_at(current):
			folders.append(current.path_join(inner))
		for file in DirAccess.get_files_at(current):
			if file.get_extension() != "gd":
				continue
			files += 1
			var path := current.path_join(file)
			for literal in string_literals(FileAccess.get_file_as_string(path)):
				for text in texts:
					if literal.contains(text):
						return "%s has the text: %s" % [path, text]
	return "" if files > 0 else "no scripts in %s" % folder


## The content of each string in GDScript source, leaving out comments.
static func string_literals(source: String) -> Array[String]:
	var pattern := RegEx.create_from_string("(?s)#[^\\n]*"
			+ "|\"\"\"((?:\\\\.|(?!\"\"\").)*)\"\"\"|'''((?:\\\\.|(?!''').)*)'''"
			+ "|\"((?:\\\\.|[^\"\\\\])*)\"|'((?:\\\\.|[^'\\\\])*)'")
	var literals: Array[String] = []
	for found in pattern.search_all(source):
		if not found.get_string().begins_with("#"):
			var content := ""
			for group in range(1, 5):
				content += found.get_string(group)
			literals.append(content.c_unescape())
	return literals


func _collect_strings(value: Variant, into: Array[String]) -> void:
	if value is String:
		into.append(value)
	elif value is Array:
		for entry in value:
			_collect_strings(entry, into)
	elif value is Dictionary:
		_collect_strings(value.values(), into)


## Checks the data as it is and as text, and that checking changes nothing.
func _expect_faults(data: Variant, wanted: Array) -> String:
	var named := wanted.map(func(fault: String) -> String: return "agendas.json: " + fault)
	var before := var_to_str(data)
	var failure := _expect("check", AgendaDataScript.check(data, NAMES, LIMITS), named)
	if failure != "":
		return failure
	if var_to_str(data) != before:
		return "check changed the data"
	return _expect("parse", AgendaDataScript.parse(JSON.stringify(data, "", false), NAMES, LIMITS),
			{"data": {}, "faults": named})


func _expect(what: String, got: Variant, wanted: Variant) -> String:
	return "" if got == wanted else "%s: expected %s, got %s" % [what, wanted, got]


func _spec_data() -> Dictionary:
	return JSON.parse_string(SPEC_D2)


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
	"resources": {"kind": "background", "name": "Resources"}
}

const SPEC_D2 := r"""{
  "agendas": [
    {
      "id": "canto_magica",
      "kind": "scholarly",
      "title": "Canto Magica",
      "text": "Somebody began a great working before the {citadel} had a roof, and did not write down why they stopped. Most of it is in the archive, filed under music. You mean to finish it.",
      "rival_text": "It is a great working, begun before the {citadel} had a roof and never finished. Nobody wrote down why. They mean to finish it all the same.",
      "foundation": "No single Order has all the pages. You need friends in more Orders than your own.",
      "rival_arenas": ["indago", "ars"],
      "steps": [
        {
          "text": "Collect the pages, and put them in an order that does not give you a nosebleed.",
          "success": "It begins in the middle. Once you see that, the rest sits down and behaves.",
          "failure": "You have read it aloud backwards. The candles will not speak to you."
        },
        {
          "text": "Perform the first part, quietly, with the door shut.",
          "success": "Every glass in the building hums one note, and then is polite about it.",
          "failure": "The door opens by itself, and the porter asks whether you called."
        },
        {
          "text": "Write the part that was never written.",
          "success": "Your hand knows it before you do. You choose not to think about that until spring.",
          "failure": "It is very beautiful, and by morning it is a list of groceries."
        },
        {
          "text": "Join the old part to the new.",
          "success": "You cannot find the seam. Neither can the cat, who has looked.",
          "failure": "They will not touch. There is a gap one breath wide, and something breathes in it."
        }
      ],
      "culmination": {
        "text": "All of it, once, from beginning to end, without stopping.",
        "failure": "You stop. Anyone would have. Several people in the building have begun to ask what that was."
      },
      "completed": {
        "player": "It ends, and for a moment everything in the room is exactly where it ought to be. You had not known that it wasn't.",
        "rival": "They have finished an old piece of work. The lamps of the {citadel} all burned one colour that evening, and the last of them will not go out."
      }
    },
    {
      "id": "forbidden_arts",
      "kind": "scholarly",
      "title": "Forbidden Arts",
      "text": "There are things the Council has agreed not to know. It keeps them in the lower vault, with a list, and the list is forbidden too. You would like to read it.",
      "rival_text": "The lower vault is for what the Council has agreed not to know. They would like to know it. They have not mentioned this at the table.",
      "foundation": "You need to be a familiar face in {vendex}, the sort that nobody signs in.",
      "rival_arenas": ["vendex", "ocelots"],
      "steps": [
        {
          "text": "Borrow the list.",
          "success": "It is short. Somebody has underlined one entry, and the ink is fresh.",
          "failure": "It is the wrong list. Somebody now knows that you wanted the right one."
        },
        {
          "text": "Copy what is written on the inside of the third door.",
          "success": "It is a set of instructions. They are for the door.",
          "failure": "The writing has moved by the time you find your pen."
        },
        {
          "text": "Try the smallest of them, on something you can spare.",
          "success": "You could spare it. You are less sure that it could spare you.",
          "failure": "Nothing happens, for rather a long time, in every room but yours."
        },
        {
          "text": "Ask it a question.",
          "success": "It answers in your own voice, and it is right.",
          "failure": "It asks you one instead. You leave without your coat."
        }
      ],
      "culmination": {
        "text": "Go down, open the last door, and stay on your feet.",
        "failure": "You are found on the stairs, smiling. You say that you slipped. It is written down that you say so."
      },
      "completed": {
        "player": "Now you know why it was forbidden. You lock the door behind you and keep the key, and the thing behind it wishes you good night.",
        "rival": "They have been down to the lower vault and come back up. They seem well. They no longer blink at the same time as other people."
      }
    },
    {
      "id": "imperium",
      "kind": "actuative",
      "title": "Imperium",
      "text": "The Council advises rulers. It has never said that a councilor may not own one. Somewhere there is a country that would hardly notice the difference.",
      "rival_text": "The Council advises rulers. It has never said that a councilor may not own one. They have noticed this, and would like a country of their own.",
      "foundation": "You need to matter somewhere, more than a guest should.",
      "rival_arenas": ["roth", "kem", "ithgar"],
      "steps": [
        {
          "text": "Find out who really signs things.",
          "success": "It is a clerk. The clerk has a mother, and the mother likes you.",
          "failure": "Everyone signs things. You now have a great many things, all signed."
        },
        {
          "text": "Make yourself useful to the garrison.",
          "success": "They have begun to salute you by mistake, and then to stop calling it a mistake.",
          "failure": "They thank you warmly and change the locks."
        },
        {
          "text": "Settle a quarrel that you may have started.",
          "success": "Both sides are grateful, and both are in your debt. It is a very quiet street now.",
          "failure": "They have made it up without you, and are comparing notes."
        },
        {
          "text": "See that the next ruler is nobody in particular.",
          "success": "The cousins withdraw, one after another, for their health.",
          "failure": "A seventh cousin is found, in excellent health."
        }
      ],
      "culmination": {
        "text": "Walk into the palace by the front door, and sit down.",
        "failure": "Somebody is already sitting there. You say that you came about the curtains."
      },
      "completed": {
        "player": "There is a ruler, and a flag, and a great deal of ceremony. When anything has to be decided, they look at you. You nod. It is done by supper.",
        "rival": "They have a country now. Nothing has been announced, but the new coins have arrived, and the profile on them is familiar."
      }
    },
    {
      "id": "grand_councilor",
      "kind": "actuative",
      "title": "Grand Councilor",
      "text": "There are six chairs at the table, all the same height. This was a compromise. There is an older chair in the cellar, and you have measured it.",
      "rival_text": "The chairs at the table are all the same height, which was a compromise. There is an older one in the cellar, a little taller. They would rather sit in that.",
      "foundation": "You need a name that people lower their voices for.",
      "rival_arenas": ["aedilis", "koinon"],
      "steps": [
        {
          "text": "Have someone else suggest it.",
          "success": "By the end of dinner three people believe that it was their idea.",
          "failure": "Your friend suggests it beautifully, and is asked whether they would like the post."
        },
        {
          "text": "Find out what each of them is afraid of.",
          "success": "It is mostly each other. You promise each of them to be somebody else.",
          "failure": "They compare what you asked. It makes a short list, and you are at the top of it."
        },
        {
          "text": "Find the old rule that permits it.",
          "success": "It was never repealed. It was only put where nobody would be unhappy about it.",
          "failure": "There is an old rule. It permits it on a date that has passed."
        },
        {
          "text": "Have the old chair mended.",
          "success": "The carpenter asks who it is for. You say that it is for the table.",
          "failure": "The carpenter is proud of the work, and tells everyone."
        }
      ],
      "culmination": {
        "text": "Put it to the table, and count the hands.",
        "failure": "There are not enough hands. Everyone is very kind about it, and that is the worst of it."
      },
      "completed": {
        "player": "The old chair is brought up from the cellar. It is not comfortable. You find that you can see everybody from it, and that they have all stopped talking.",
        "rival": "They hold a second vote now, and a title to go with it. The chair came up from the cellar overnight. It was a little too tall for the table, so the table has been raised."
      }
    }
  ]
}"""

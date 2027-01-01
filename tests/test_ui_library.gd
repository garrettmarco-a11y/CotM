extends RefCounted
## scripts/ui/library.gd on the shipped data, and D3f of
## hub/specs/council-and-motions.md. Also used by test_ui_words.gd.

const DATA := "res://assets/data/"
const SCREEN_SPEC := "res://hub/specs/play-screen.md"
const RIVAL_BANDS: Array[String] = ["low", "middling", "high"]
const TRIBUNAL_KEYS: Array[String] = [
	"warning_near", "warning_due", "opening", "opening_again", "survived", "expelled", "backlash",
]


## Keeps the errors that were reported while it is registered.
class ErrorLog extends Logger:
	var messages: Array[String] = []

	func _log_error(
			_function: String, _file: String, _line: int, code: String, rationale: String,
			_editor_notify: bool, _error_type: int, _backtraces: Array[ScriptBacktrace]
	) -> void:
		messages.append(code + rationale)


## The errors reported while `call` runs.
static func errors_of(call: Callable) -> Array[String]:
	var log := ErrorLog.new()
	OS.add_logger(log)
	call.call()
	OS.remove_logger(log)
	return log.messages


## What the loaders give for the shipped files. The endings are those of 9.2 of
## the spec, because their loader belongs to another order.
static func shipped_data() -> Dictionary:
	var names: Dictionary = Names.load_file(DATA + "names.json")["data"]
	var agenda_steps := {}
	for id: String in Balance.AGENDAS:
		agenda_steps[id] = Balance.AGENDAS[id]["steps"]
	var spec := FileAccess.get_file_as_string(SCREEN_SPEC)
	var endings := spec.get_slice("### 9.2", 1).get_slice("```json\n", 1).get_slice("```", 0)
	return {
		"names": names,
		"origins": OriginData.load_file(DATA + "origins.json", names, {
			"origin_scenes": Balance.ORIGIN_SCENES, "name_max_length": Balance.NAME_MAX_LENGTH,
		})["data"],
		"motions": MotionData.load_file(DATA + "motions.json", names, {
			"seasons": Balance.SEASONS, "rivals": Balance.RIVALS,
		})["data"],
		"rivals": RivalData.load_file(DATA + "rivals.json", names, {
			"rivals": Balance.RIVALS,
			"regard_min": Balance.REGARD_MIN, "regard_max": Balance.REGARD_MAX,
		})["data"],
		"agendas": AgendaData.load_file(DATA + "agendas.json", names, {
			"agenda_steps": agenda_steps, "rivals": Balance.RIVALS,
		})["data"],
		"tribunal": TribunalText.load_file(DATA + "tribunal.json", names, {})["data"],
		"challenges": ChallengeData.load_file(DATA + "challenges.json", names, {
			"seasons": Balance.SEASONS,
			"approaches_min": Balance.APPROACHES_MIN, "approaches_max": Balance.APPROACHES_MAX,
			"amount_max": Balance.CHALLENGE_AMOUNT_MAX,
			"boost_limit_max": Balance.CHALLENGE_BOOST_LIMIT_MAX,
		})["data"],
		"endings": JSON.parse_string(endings),
	}


## Every name, title and text the library offers, each with where it is from.
static func every_text(library: Library, data: Dictionary) -> Dictionary:
	var texts := {}
	for id: String in data["names"]:
		texts["name " + id] = library.name_of(id)
		texts["in text " + id] = library.in_text(id)
	for rival: Dictionary in data["rivals"]["rivals"]:
		var id: String = rival["id"]
		texts["rival %s name" % id] = library.rival_name(id)
		texts["rival %s short" % id] = library.rival_short(id)
		texts["rival %s description" % id] = library.rival_description(id)
		texts["rival %s people" % id] = library.rival_people(id)
		if rival.has("home"):
			texts["rival %s home" % id] = library.rival_home(id)
		for band in RIVAL_BANDS:
			for i in rival["lines"][band].size():
				texts["rival %s %s %d" % [id, band, i]] = library.rival_line(id, band, i)
		texts["rival %s finished" % id] = library.rival_ending(id, true)
		texts["rival %s unfinished" % id] = library.rival_ending(id, false)
	for origin: Dictionary in data["origins"]["origins"]:
		texts["origin %s name" % origin["id"]] = library.origin_name(origin["id"])
		texts["origin %s summary" % origin["id"]] = library.origin_summary(origin["id"])
	for scene: Dictionary in data["origins"]["scenes"]:
		var id: String = scene["id"]
		texts["scene %s title" % id] = library.scene_title(id)
		texts["scene %s text" % id] = "\n".join(library.scene_text(id))
		if scene.has("after"):
			texts["scene %s after" % id] = "\n".join(library.scene_after(id))
		for choice: Dictionary in scene["choices"]:
			texts["choice %s %s" % [id, choice["id"]]] = library.choice_text(choice["id"], id)
			texts["choice " + choice["id"]] = library.choice_text(choice["id"])
	for motion: Dictionary in data["motions"]["motions"] + [{"id": "censure"}]:
		texts["motion %s title" % motion["id"]] = library.motion_title(motion["id"])
		texts["motion %s text" % motion["id"]] = library.motion_text(motion["id"])
	for agenda: Dictionary in data["agendas"]["agendas"]:
		var id: String = agenda["id"]
		texts["agenda %s title" % id] = library.agenda_title(id)
		texts["agenda %s text" % id] = library.agenda_text(id)
		texts["agenda %s rival text" % id] = library.agenda_rival_text(id)
		texts["agenda %s kind" % id] = library.agenda_kind(id)
		texts["agenda %s foundation" % id] = library.agenda_foundation(id)
		for i in agenda["steps"].size():
			for part: String in ["text", "success", "failure"]:
				texts["agenda %s step %d %s" % [id, i, part]] = library.agenda_step(id, i, part)
		for part: String in ["text", "failure"]:
			texts["agenda %s culmination %s" % [id, part]] = library.agenda_culmination(id, part)
		for who: String in ["player", "rival"]:
			texts["agenda %s completed %s" % [id, who]] = library.agenda_completed(id, who)
	for challenge: Dictionary in data["challenges"]:
		var id: String = challenge["id"]
		texts["challenge %s title" % id] = library.challenge_title(id)
		texts["challenge %s text" % id] = library.challenge_text(id)
		for i in challenge["approaches"].size():
			texts["approach %s %d label" % [id, i]] = library.approach_label(id, i)
			texts["approach %s %d success" % [id, i]] = library.approach_result(id, i, true)
			if challenge["approaches"][i]["trait"] != "none":
				texts["approach %s %d failure" % [id, i]] = library.approach_result(id, i, false)
	for key in TRIBUNAL_KEYS:
		texts["tribunal " + key] = library.tribunal_text(key)
	for ending: String in data["endings"]["endings"]:
		texts["ending %s title" % ending] = library.ending_title(ending)
		texts["ending %s text" % ending] = "\n".join(library.ending_text(ending))
	return texts


func test_every_text_is_there_and_has_no_brace() -> String:
	var data := shipped_data()
	var library := Library.make(data)
	var found := [{}]
	var errors := errors_of(func() -> void: found[0] = every_text(library, data))
	if errors != []:
		return "errors: %s" % [errors]
	# There are more than 250. Far fewer means that a file was not loaded.
	if found[0].size() < 250:
		return "only %d texts were read" % found[0].size()
	for where: String in found[0]:
		var text: String = found[0][where]
		if text == "":
			return "%s is empty" % where
		if text.contains("{") or text.contains("}"):
			return "%s has a brace: %s" % [where, text]
	return ""


func test_the_data_is_not_changed() -> String:
	var data := shipped_data()
	var before := data.duplicate(true)
	var library := Library.make(data)
	every_text(library, data)
	library.scene_text("citadel_years").append("more")
	library.ending_text("expelled").clear()
	return "" if data == before else "the data was changed"


func test_names_and_texts() -> String:
	var library := Library.make(shipped_data())
	return _first_difference([
		["name", library.name_of("koinon"), "Koinon"],
		["name in a sentence", library.in_text("koinon"), "the Koinon"],
		["name without another form", library.in_text("roth"), "Roth"],
		["the Order, not its rival", library.name_of("verum"), "Ordo Verum"],
		["rival", library.rival_name("verum"), "Ilvaren Tisk"],
		["short name", library.rival_short("rutilis"), "Casimir"],
		["line", library.rival_line("vendex", "middling", 1), "You may stay. Please touch nothing."],
		["origin", library.origin_name("devotee"), "Serral Devotee"],
		["scene", library.scene_title("urchin_alley"), "The alley"],
		["paragraphs", library.scene_text("devotee_infirmary").size(), 2],
		["no closing text", library.scene_after("urchin_city"), []],
		["closing text", library.scene_after("devotee_infirmary"),
			["Whatever answers you give, you are taken into their custody."]],
		["choice", library.choice_text("rope"), "Work the rope off your wrists"],
		["choice in its scene", library.choice_text("haggle", "urchin_alley"), "Haggle"],
		["Censure", library.motion_title("censure"), "Censure a colleague"],
		["Agenda", library.agenda_title("imperium"), "Imperium"],
		["text about a rival", library.agenda_rival_text("canto_magica"),
			"It is a great working, begun before the Citadel had a roof and never finished."
			+ " Nobody wrote down why. They mean to finish it all the same."],
		["foundation", library.agenda_foundation("forbidden_arts"),
			"You need to be a familiar face in Ordo Vendex, the sort that nobody signs in."],
		["step", library.agenda_step("forbidden_arts", 0, "text"), "Borrow the list."],
		["challenge", library.challenge_title("sealed_granary"), "The Sealed Granary"],
		["approach", library.approach_label("sealed_granary", 0), "Unpick whatever is in the walls"],
		["success", library.approach_result("reality_snaps_back", 0, true),
			"He leaves with a cough, and thanks you for it."],
		["failure", library.approach_result("reality_snaps_back", 0, false),
			"Now you have never been ill either."],
		["ending", library.ending_title("expelled"), "Seen out"],
	])


func test_people_and_home_of_every_rival() -> String:
	var library := Library.make(shipped_data())
	var want := {"verum": ["Verath", ""], "vendex": ["Suaruken", ""], "rutilis": ["Human", "Roth"]}
	var got := {}
	var errors := errors_of(func() -> void:
			for rival in Balance.RIVALS:
				got[rival] = [library.rival_people(rival), library.rival_home(rival)])
	return _first_difference([["people and homes", got, want], ["errors", errors, []]])


func test_a_home_has_its_form_inside_a_sentence() -> String:
	var data := shipped_data()
	data["rivals"]["rivals"][0]["home"] = "kem"
	return _first_difference([
		["home", Library.make(data).rival_home("verum"), "the Kemish Lowlands"],
	])


func test_kind_of_every_agenda() -> String:
	var library := Library.make(shipped_data())
	var want := {
		"canto_magica": "scholarly", "forbidden_arts": "scholarly",
		"imperium": "actuative", "grand_councilor": "actuative",
	}
	var got := {}
	for agenda: String in Balance.AGENDAS:
		got[agenda] = library.agenda_kind(agenda)
	return _first_difference([["kinds", got, want]])


func test_d3f_title_of_envoys() -> String:
	var library := Library.make(shipped_data())
	return _first_difference([
		["title", library.motion_title("envoys"), "Send envoys to Ithgar"],
	])


func test_an_unknown_id_gives_the_id_and_an_error() -> String:
	var library := Library.make(shipped_data())
	var calls := {
		"name_of": library.name_of,
		"in_text": library.in_text,
		"rival_name": library.rival_name,
		"rival_short": library.rival_short,
		"rival_description": library.rival_description,
		"rival_people": library.rival_people,
		"rival_home": library.rival_home,
		"rival_line": library.rival_line.bind("low", 0),
		"origin_name": library.origin_name,
		"origin_summary": library.origin_summary,
		"scene_title": library.scene_title,
		"scene_text": library.scene_text,
		"scene_after": library.scene_after,
		"choice_text": library.choice_text,
		"choice_text in a scene": library.choice_text.bind("urchin_city"),
		"motion_title": library.motion_title,
		"motion_text": library.motion_text,
		"agenda_title": library.agenda_title,
		"agenda_text": library.agenda_text,
		"agenda_rival_text": library.agenda_rival_text,
		"agenda_foundation": library.agenda_foundation,
		"agenda_kind": library.agenda_kind,
		"agenda_step": library.agenda_step.bind(0, "text"),
		"agenda_culmination": library.agenda_culmination.bind("text"),
		"agenda_completed": library.agenda_completed.bind("player"),
		"challenge_title": library.challenge_title,
		"challenge_text": library.challenge_text,
		"approach_label": library.approach_label.bind(0),
		"approach_result": library.approach_result.bind(0, true),
		"tribunal_text": library.tribunal_text,
		"ending_title": library.ending_title,
		"ending_text": library.ending_text,
		"rival_ending": library.rival_ending.bind(true),
	}
	for what: String in calls:
		var failure := _expect_unknown(what, calls[what], "no_such")
		if failure != "":
			return failure
	return ""


func test_a_place_that_is_not_there_gives_the_id() -> String:
	var library := Library.make(shipped_data())
	var calls := {
		"a fifth step": ["imperium", library.agenda_step.bind(4, "text")],
		"a step before the first": ["imperium", library.agenda_step.bind(-1, "text")],
		"a part": ["imperium", library.agenda_step.bind(0, "txt")],
		"an approach": ["sealed_granary", library.approach_label.bind(2)],
		"a line": ["verum", library.rival_line.bind("high", 2)],
		"a choice of another scene": ["rope", library.choice_text.bind("urchin_city")],
	}
	for what: String in calls:
		var failure := _expect_unknown(what, calls[what][1], calls[what][0])
		if failure != "":
			return failure
	return ""


func test_endings_may_be_missing() -> String:
	var data := shipped_data()
	data.erase("endings")
	var library := Library.make(data)
	if library.motion_title("archive") != "Open the archive":
		return "the other texts are not there"
	return _expect_unknown("ending", library.ending_title, "expelled")


func _expect_unknown(what: String, read: Callable, id: String) -> String:
	var got := [null]
	var errors := errors_of(func() -> void: got[0] = read.call(id))
	if got[0] is Array:
		got[0] = got[0][0] if got[0].size() == 1 else str(got[0])
	if got[0] != id:
		return "%s: expected the id %s, got %s" % [what, id, got[0]]
	if errors.size() != 1 or not errors[0].contains(id):
		return "%s: expected one error with the id, got %s" % [what, errors]
	return ""


## Each row is what it is, what was found and what was expected.
func _first_difference(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: expected %s, got %s" % [row[0], row[2], row[1]]
	return ""

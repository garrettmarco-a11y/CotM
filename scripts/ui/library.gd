class_name Library
extends RefCounted
## The one place where the screen finds names and texts by id. Spec:
## hub/specs/play-screen.md, 3.2 and 12.2. Names in a text are tokens, and are
## replaced before the text is given.
##
## An id that is not there gives the id itself, and an error is reported. The
## data is only read. Every list given is a new one.
##
## make(data)                                 a Library. `data` is described there
##
## name_of(id)                                a name from names.json, as it stands alone
## in_text(id)                                the same inside a sentence: "the Koinon"
##
## rival_name(rival), rival_short(rival)      "Ilvaren Tisk", "Ilvaren"
## rival_description(rival)
## rival_people(rival)                        "Human"
## rival_home(rival)                          where they are from, inside a sentence: "Roth".
##                                            "" without an error if the data gives none
## rival_line(rival, band, place)             `band` is low, middling or high; `place` counts from 0
##
## origin_name(origin), origin_summary(origin)
## scene_title(scene)
## scene_text(scene), scene_after(scene)      a list of paragraphs. `after` may be empty
## choice_text(choice, scene = "")            without a scene, the first choice with that id
##
## motion_title(motion), motion_text(motion)  the motion "censure" is Censure
##
## agenda_title(agenda), agenda_text(agenda), agenda_foundation(agenda)
## agenda_rival_text(agenda)                  the same as agenda_text, about a rival who works on it
## agenda_kind(agenda)                        the kind's id, such as "scholarly"
## agenda_step(agenda, step, part)            `step` counts from 0; `part` is text, success or failure
## agenda_culmination(agenda, part)           `part` is text or failure
## agenda_completed(agenda, who)              `who` is player or rival
##
## challenge_title(challenge), challenge_text(challenge)
## approach_label(challenge, approach)        `approach` counts from 0
## approach_result(challenge, approach, success)   empty for the failure of one without a roll
##
## tribunal_text(key)                         a key of tribunal.json, such as "backlash"
##
## ending_title(ending), ending_text(ending)  the text is a list of paragraphs
## rival_ending(rival, finished)              what became of a rival

const CENSURE := "censure"

var _names: Dictionary
var _rivals: Dictionary
var _origins: Dictionary
var _scenes: Dictionary
var _motions: Dictionary
var _agendas: Dictionary
var _challenges: Dictionary
var _tribunal: Dictionary
var _endings: Dictionary
var _rival_endings: Dictionary


## `data` has the keys names, origins, motions, rivals, agendas, tribunal,
## challenges and, if it is there, endings. Each value is the `data` that the
## loader of that file returns.
static func make(data: Dictionary) -> Library:
	var library := Library.new()
	library._names = data["names"]
	library._rivals = _by_id(data["rivals"].get("rivals", []))
	library._origins = _by_id(data["origins"].get("origins", []))
	library._scenes = _by_id(data["origins"].get("scenes", []))
	library._motions = _by_id(data["motions"].get("motions", []))
	if data["motions"].has("censure"):
		library._motions[CENSURE] = data["motions"]["censure"]
	library._agendas = _by_id(data["agendas"].get("agendas", []))
	library._challenges = _by_id(data["challenges"])
	library._tribunal = data["tribunal"]
	var endings: Dictionary = data.get("endings", {})
	library._endings = endings.get("endings", {})
	library._rival_endings = endings.get("rivals", {})
	return library


# --- names.json ---

func name_of(id: String) -> String:
	return Names.display(_names, id)


func in_text(id: String) -> String:
	return Names.in_text(_names, id)


# --- rivals.json ---

func rival_name(rival: String) -> String:
	return _text(_rivals, [rival, "name"])


func rival_short(rival: String) -> String:
	return _text(_rivals, [rival, "short_name"])


func rival_description(rival: String) -> String:
	return _text(_rivals, [rival, "description"])


func rival_people(rival: String) -> String:
	var people: Variant = _find(_rivals, [rival, "people"])
	return name_of(people) if people is String else _unknown([rival, "people"], rival)


func rival_home(rival: String) -> String:
	if _rivals.has(rival) and not _rivals[rival].has("home"):
		return ""
	var home: Variant = _find(_rivals, [rival, "home"])
	return in_text(home) if home is String else _unknown([rival, "home"], rival)


func rival_line(rival: String, band: String, place: int) -> String:
	return _text(_rivals, [rival, "lines", band, place])


# --- origins.json ---

func origin_name(origin: String) -> String:
	return _text(_origins, [origin, "name"])


func origin_summary(origin: String) -> String:
	return _text(_origins, [origin, "summary"])


func scene_title(scene: String) -> String:
	return _text(_scenes, [scene, "title"])


func scene_text(scene: String) -> Array[String]:
	return _paragraphs(_scenes, [scene, "text"])


func scene_after(scene: String) -> Array[String]:
	if _scenes.has(scene) and not _scenes[scene].has("after"):
		return []
	return _paragraphs(_scenes, [scene, "after"])


func choice_text(choice: String, scene: String = "") -> String:
	for id: String in _scenes:
		if scene != "" and id != scene:
			continue
		for entry: Dictionary in _scenes[id]["choices"]:
			if entry["id"] == choice:
				return Names.fill(_names, entry["text"])
	return _unknown([choice] if scene == "" else [scene, choice], choice)


# --- motions.json ---

func motion_title(motion: String) -> String:
	return _text(_motions, [motion, "title"])


func motion_text(motion: String) -> String:
	return _text(_motions, [motion, "text"])


# --- agendas.json ---

func agenda_title(agenda: String) -> String:
	return _text(_agendas, [agenda, "title"])


func agenda_text(agenda: String) -> String:
	return _text(_agendas, [agenda, "text"])


func agenda_rival_text(agenda: String) -> String:
	return _text(_agendas, [agenda, "rival_text"])


func agenda_foundation(agenda: String) -> String:
	return _text(_agendas, [agenda, "foundation"])


func agenda_kind(agenda: String) -> String:
	return _text(_agendas, [agenda, "kind"])


func agenda_step(agenda: String, step: int, part: String) -> String:
	return _text(_agendas, [agenda, "steps", step, part])


func agenda_culmination(agenda: String, part: String) -> String:
	return _text(_agendas, [agenda, "culmination", part])


func agenda_completed(agenda: String, who: String) -> String:
	return _text(_agendas, [agenda, "completed", who])


# --- challenges.json ---

func challenge_title(challenge: String) -> String:
	return _text(_challenges, [challenge, "title"])


func challenge_text(challenge: String) -> String:
	return _text(_challenges, [challenge, "text"])


func approach_label(challenge: String, approach: int) -> String:
	return _text(_challenges, [challenge, "approaches", approach, "label"])


func approach_result(challenge: String, approach: int, success: bool) -> String:
	var field := "success_text" if success else "failure_text"
	return _text(_challenges, [challenge, "approaches", approach, field])


# --- tribunal.json ---

func tribunal_text(key: String) -> String:
	return _text(_tribunal, [key])


# --- endings.json ---

func ending_title(ending: String) -> String:
	return _text(_endings, [ending, "title"])


func ending_text(ending: String) -> Array[String]:
	return _paragraphs(_endings, [ending, "text"])


func rival_ending(rival: String, finished: bool) -> String:
	return _text(_rival_endings, [rival, "finished" if finished else "unfinished"])


# --- finding ---

static func _by_id(entries: Array) -> Dictionary:
	var found := {}
	for entry: Dictionary in entries:
		found[entry["id"]] = entry
	return found


## The text at the end of `path`, which starts with the id.
func _text(from: Dictionary, path: Array) -> String:
	var value: Variant = _find(from, path)
	return Names.fill(_names, value) if value is String else _unknown(path, path[0])


func _paragraphs(from: Dictionary, path: Array) -> Array[String]:
	var filled: Array[String] = []
	var value: Variant = _find(from, path)
	if value is Array:
		for paragraph: String in value:
			filled.append(Names.fill(_names, paragraph))
	else:
		filled.append(_unknown(path, path[0]))
	return filled


## Null if there is nothing at `path`.
static func _find(from: Dictionary, path: Array) -> Variant:
	var value: Variant = from
	for key: Variant in path:
		if value is Dictionary and value.has(key):
			value = value[key]
		elif value is Array and key is int and key >= 0 and key < value.size():
			value = value[key]
		else:
			return null
	return value


static func _unknown(path: Array, id: String) -> String:
	push_error("Library: there is no text for '%s'" % ".".join(path.map(str)))
	return id

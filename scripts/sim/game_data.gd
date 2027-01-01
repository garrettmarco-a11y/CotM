class_name GameData
extends RefCounted
## Every data file of the rules, loaded and checked (section 7 of
## hub/specs/rules-code.md). It is loaded once and shared by every game, and nothing
## may change it.

const FOLDER := "res://assets/data/"

## What each loader gives as its data. Empty for a file with a fault.
var names: Dictionary = {}
var origins: Dictionary = {}
var motions: Dictionary = {}
var rivals: Dictionary = {}
var agendas: Dictionary = {}
var tribunal: Dictionary = {}
var challenges: Array = []
## Every message of every loader, in the order of the files. No game may begin if
## there is one.
var faults: Array[String] = []


## `replaced` is for tests: a file's name without .json, to a text to read in place of
## the file. The faults are also written to the error output.
static func load_all(replaced: Dictionary = {}) -> GameData:
	var made := GameData.new()
	made._load(replaced)
	for fault in made.faults:
		printerr(fault)
	return made


## scholarly or actuative. "" for an unknown id.
func agenda_kind(id: String) -> String:
	for agenda: Dictionary in agendas.get("agendas", []):
		if agenda["id"] == id:
			return agenda["kind"]
	return ""


func _load(replaced: Dictionary) -> void:
	var read: Dictionary = (Names.parse(replaced["names"]) if replaced.has("names")
			else Names.load_file(FOLDER + Names.FILE))
	names = read["data"]
	faults.append_array(read["faults"])
	# Without names every token in the other files would be reported.
	if names.is_empty():
		return
	origins = _read("origins", OriginData, replaced, {
		"origin_scenes": Balance.ORIGIN_SCENES,
		"name_max_length": Balance.NAME_MAX_LENGTH,
	}, {})
	motions = _read("motions", MotionData, replaced, {
		"seasons": Balance.SEASONS,
		"rivals": Balance.RIVALS,
	}, {})
	rivals = _read("rivals", RivalData, replaced, {
		"rivals": Balance.RIVALS,
		"regard_min": Balance.REGARD_MIN,
		"regard_max": Balance.REGARD_MAX,
	}, {})
	var agenda_steps := {}
	for id: String in Balance.AGENDAS:
		agenda_steps[id] = Balance.AGENDAS[id]["steps"]
	agendas = _read("agendas", AgendaData, replaced, {
		"agenda_steps": agenda_steps,
		"rivals": Balance.RIVALS,
	}, {})
	tribunal = _read("tribunal", TribunalText, replaced, {}, {})
	challenges = _read("challenges", ChallengeData, replaced, {
		"seasons": Balance.SEASONS,
		"approaches_min": Balance.APPROACHES_MIN,
		"approaches_max": Balance.APPROACHES_MAX,
		"amount_max": Balance.CHALLENGE_AMOUNT_MAX,
		"boost_limit_max": Balance.CHALLENGE_BOOST_LIMIT_MAX,
	}, [])


## The data of one file, or `none` if it has a fault.
func _read(file: String, loader: GDScript, replaced: Dictionary, limits: Dictionary,
		none: Variant) -> Variant:
	var read: Dictionary = (loader.parse(replaced[file], names, limits) if replaced.has(file)
			else loader.load_file("%s%s.json" % [FOLDER, file], names, limits))
	faults.append_array(read["faults"])
	return read["data"] if read["faults"].is_empty() else none

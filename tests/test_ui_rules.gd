extends RefCounted
## M1 and M2 of hub/specs/play-screen.md: the screen does not reach into the
## rules, and the rules do not know the screen. Both read whatever files are in
## the folders when they run.

const UI := "res://scripts/ui"
const SIM := "res://scripts/sim"
## The one link to the rules. It may name anything.
const SESSION := "session.gd"
const NUMBERS := "Balance"
const LOADERS: Array[String] = [
	"Names", "OriginData", "MotionData", "RivalData", "AgendaData", "TribunalText", "ChallengeData",
]
const GENERATOR := "RandomNumberGenerator"


func test_m1_the_screen_names_no_rule() -> String:
	var classes := rule_classes()
	for needed: String in LOADERS + [NUMBERS, "Dice", "GameLog"]:
		if needed not in classes:
			return "the class %s was not found in %s" % [needed, SIM]
	var paths := scripts_in(UI)
	if paths.is_empty():
		return "no file was found in %s" % UI
	for path in paths:
		var found := forbidden_in(path.get_file(), FileAccess.get_file_as_string(path), classes)
		if found != []:
			return "%s names %s" % [path, ", ".join(found)]
	return ""


func test_m1_finds_a_forbidden_name() -> String:
	var classes: Array[String] = ["Balance", "Names", "Dice", "GameLog", "Scrutiny"]
	# File, text, what is found.
	var rows := [
		["page.gd", "var log := GameLog.new()", ["GameLog"]],
		["page.gd", "func f(rules: Scrutiny) -> void:\n\tpass", ["Scrutiny"]],
		["page.gd", "var rng := RandomNumberGenerator.new()", [GENERATOR]],
		["page.gd", "var x := Names.display({}, 'kem')", ["Names"]],
		["page.gd", "var x := Dice.percent_text(0.5)", ["Dice"]],
		["page.gd", "var x = preload(\"res://scripts/sim/dice.gd\")", [SIM]],
		["page.gd", "var x := \"a # b\" + str(Scrutiny.new())", ["Scrutiny"]],
		["page.gd", "var x := \"\"\"a \"quoted\" b\"\"\" + str(Scrutiny.new())", ["Scrutiny"]],
		["page.gd", "var x := '\\'' + str(Scrutiny.new()) + '\\''", ["Scrutiny"]],
		["words.gd", "var x := Dice.chance(3, 2)", ["Dice"]],
		["words.gd", "var x := Dice.percent_text(Dice.chance(3, 2))", ["Dice"]],
		["words.gd", "var x := Dice.percent_text_of(1)", ["Dice"]],
		["library.gd", "var x := GameLog.new()", ["GameLog"]],
		# These are allowed.
		["page.gd", "var x := Balance.SEASONS", []],
		["page.gd", "var x := \"Scrutiny\" # Scrutiny, from the rules", []],
		["page.gd", "var x := '''\nScrutiny\n'''", []],
		["page.gd", "var ScrutinyLabel := 1", []],
		["words.gd", "var x := Dice.percent_text(0.5)", []],
		["library.gd", "var x := Names.display({}, 'kem')", []],
	]
	for row: Array in rows:
		var found := forbidden_in(row[0], row[1], classes)
		if found != row[2]:
			return "%s in %s: expected %s, got %s" % [row[1], row[0], row[2], found]
	return ""


func test_m2_the_rules_do_not_name_the_screen() -> String:
	var paths := scripts_in(SIM)
	if paths.is_empty():
		return "no file was found in %s" % SIM
	for path in paths:
		var text := FileAccess.get_file_as_string(path)
		for forbidden: String in ["scripts/ui", "scenes/"]:
			if text.contains(forbidden):
				return "%s has %s" % [path, forbidden]
	return ""


## The names in the code of one file of the screen that it may not use. Comments
## and the contents of strings are not code, but a path to a rule's script is
## found in a string too.
static func forbidden_in(file: String, text: String, classes: Array[String]) -> Array[String]:
	var found: Array[String] = []
	if file == SESSION:
		return found
	if _code_of(text, true).contains("scripts/sim"):
		found.append(SIM)
	var code := _code_of(text, false)
	if file == "words.gd":
		code = RegEx.create_from_string("\\bDice\\.percent_text\\b").sub(code, "", true)
	for name: String in classes + [GENERATOR]:
		if name == NUMBERS or (file == "library.gd" and name in LOADERS):
			continue
		if RegEx.create_from_string("\\b%s\\b" % name).search(code) != null:
			found.append(name)
	return found


## Every class_name in the rules' scripts.
static func rule_classes() -> Array[String]:
	var classes: Array[String] = []
	var pattern := RegEx.create_from_string("(?m)^(?:@\\w+\\s+)*class_name\\s+(\\w+)")
	for path in scripts_in(SIM):
		var found := pattern.search(FileAccess.get_file_as_string(path))
		if found != null:
			classes.append(found.get_string(1))
	return classes


## The paths of all scripts in a folder and the folders in it.
static func scripts_in(folder: String) -> Array[String]:
	var paths: Array[String] = []
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(".gd"):
			paths.append(folder.path_join(file))
	for inner in DirAccess.get_directories_at(folder):
		paths.append_array(scripts_in(folder.path_join(inner)))
	return paths


## A script without its comments, and with its strings emptied unless they are kept.
static func _code_of(text: String, keep_strings: bool) -> String:
	var pattern := RegEx.create_from_string(
			"(?s)(\"\"\".*?\"\"\"|'''.*?'''|\"(?:\\\\.|[^\"\\\\])*\"|'(?:\\\\.|[^'\\\\])*')|#[^\\n]*")
	return pattern.sub(text, "$1" if keep_strings else "\"\"", true)

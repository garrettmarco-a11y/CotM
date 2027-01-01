extends RefCounted
## Q6 of hub/specs/rules-code.md: every data file is loaded, and every fault reported.

const NOT_JSON := "{"


func test_q6_shipped_files() -> String:
	var data := GameData.load_all()
	return _compare([
		["faults", data.faults, []],
		["names", data.names["kem"]["name"], "Kemish Lowlands"],
		["origins", data.origins["origins"].size(), 2],
		["motions", data.motions["motions"].size(), 8],
		["rivals", data.rivals["rivals"].size(), 3],
		["agendas", data.agendas["agendas"].size(), 4],
		["tribunal", data.tribunal.size(), 7],
		["challenges", data.challenges.size(), 12],
	])


func test_q6_two_faulty_files() -> String:
	var motions := _text("motions").replace("\"apprentices\"", "\"censure\"")
	var tribunal := _text("tribunal").replace("\"opening\"", "\"opened\"")
	# The same loaders alone say what the messages must be, and how many.
	var names := Fixtures.data().names
	var expected: Array = MotionData.parse(motions, names, {
		"seasons": 8, "rivals": ["verum", "vendex", "rutilis"],
	})["faults"] + TribunalText.parse(tribunal, names, {})["faults"]
	var data := GameData.load_all({"tribunal": tribunal, "motions": motions})
	return _compare([
		["the first is about motions", data.faults[0].begins_with("motions.json"), true],
		["the last is about tribunal", data.faults[-1].begins_with("tribunal.json"), true],
		["faults", data.faults, expected],
		["the others are there", data.challenges.size(), 12],
		["motions", data.motions, {}],
	])


func test_q6_names_that_cannot_be_read() -> String:
	var data := GameData.load_all({"names": NOT_JSON, "motions": NOT_JSON})
	return _compare([
		["faults", data.faults, Names.parse(NOT_JSON)["faults"]],
		["how many", data.faults.size(), 1],
		["challenges", data.challenges, []],
	])


## Each loader has the limits it needs, and a fault of each is reported in order.
func test_every_file_can_be_replaced() -> String:
	var files: Array[String] = ["origins", "motions", "rivals", "agendas", "tribunal", "challenges"]
	var replaced := {}
	for file in files:
		replaced[file] = NOT_JSON
	var data := GameData.load_all(replaced)
	if data.faults.size() != files.size():
		return "faults: %s" % [data.faults]
	for i in files.size():
		if not data.faults[i].contains(files[i] + ".json"):
			return "fault %d: %s" % [i, data.faults[i]]
	return ""


func test_agenda_kind() -> String:
	var data := Fixtures.data()
	return _compare([
		["canto_magica", data.agenda_kind("canto_magica"), "scholarly"],
		["imperium", data.agenda_kind("imperium"), "actuative"],
		["none", data.agenda_kind(""), ""],
	])


func test_fixtures_keep_the_shipped_data() -> String:
	return _compare([
		["kept", Fixtures.data() == Fixtures.data(), true],
		["replaced", Fixtures.data({"motions": NOT_JSON}).faults.size(), 1],
		["not kept", Fixtures.data().faults, []],
	])


func _text(file: String) -> String:
	return FileAccess.get_file_as_string("res://assets/data/%s.json" % file)


## Each row is what it is about, what was found and what was expected.
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: %s, expected %s" % row
	return ""

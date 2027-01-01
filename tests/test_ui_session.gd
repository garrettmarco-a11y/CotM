extends RefCounted
## The session without a screen: sections 4, 10 and 12.3 of hub/specs/play-screen.md,
## with F6 there and Q16 of hub/specs/rules-code.md.

const Shared := preload("res://tests/test_ui_library.gd")
const Proof := preload("res://tests/test_ui_rules.gd")
const SEED := 7
## More than any game here needs.
const MOST_COMMANDS := 400
const KEYS: Array[String] = [
	"page", "page_season", "page_entries", "ends_next", "setup", "view", "arenas", "meeting",
	"tribunal", "event", "table", "delegate", "stances", "actions", "library", "faults",
	"page_from", "added_from",
]
const SECRETS: Array[String] = [
	"snapshot(", "secret_log", "rng_state", "_state", "GameState", "secret_entries",
]


func test_f6_and_q16_the_screen_names_no_secret() -> String:
	var paths := Proof.scripts_in("res://scripts/ui")
	if "res://scripts/ui/session.gd" not in paths:
		return "the session was not read"
	paths.append("res://scenes/main.tscn")
	for file in DirAccess.get_files_at("res://scenes/ui"):
		paths.append("res://scenes/ui/" + file)
	for path in paths:
		var text := FileAccess.get_file_as_string(path)
		if text == "":
			return "%s could not be read" % path
		for secret in SECRETS:
			if text.contains(secret):
				return "%s has %s" % [path, secret]
	return ""


func test_it_begins_at_the_title() -> String:
	var picture := Session.new(SEED).picture()
	for key in KEYS:
		if not picture.has(key):
			return "the picture has no '%s'" % key
	if picture.has("typed_name"):
		return "there is a typed name before one was typed"
	if picture["page"] != "title" or picture["faults"] != []:
		return "the page is %s, the faults %s" % [picture["page"], picture["faults"]]
	return "" if picture["setup"]["default_name"] == "Maren Tallis" else "no default name"


func test_the_typed_name_is_kept_until_a_new_game() -> String:
	var session := Session.new(SEED)
	session.begin("Ada")
	if session.picture()["page"] != "origin" or session.picture()["typed_name"] != "Ada":
		return "begin leads to %s" % session.picture()["page"]
	session.back()
	if session.picture()["page"] != "title" or session.picture()["typed_name"] != "Ada":
		return "back does not lead to the title with the name"
	session.begin("")
	if session.picture().get("typed_name") != "":
		return "an empty name is not kept as it was typed"
	session.start_over()
	if session.picture()["page"] != "title" or session.picture().has("typed_name"):
		return "the name is still there in a new game"
	return ""


func test_all_faults_are_given_together() -> String:
	var session := Session.new(SEED, {"motions": "{", "endings": "[]"})
	var want: Array = GameData.load_all({"motions": "{"}).faults.duplicate()
	want.append_array(EndingData.parse("[]", Fixtures.data().names)["faults"])
	for time in 2:
		var picture := session.picture()
		if picture["page"] != "fault" or picture["faults"] != want or want.size() != 2:
			return "expected %s, got %s on %s" % [want, picture["faults"], picture["page"]]
		if picture.has("library") or picture["view"] != {}:
			return "there is a game in spite of a fault"
		session.start_over()
	return ""


## With no names at all, nothing is said about the tokens of the endings.
func test_a_fault_in_the_names_stands_alone() -> String:
	var faults: Array = Session.new(SEED, {"names": "{"}).picture()["faults"]
	return "" if faults.size() == 1 else "the faults are %s" % [faults]


func test_seeds() -> String:
	var rows := [
		[["--seed=123"], 123], [["--other", "--seed=-4"], -4], [[], null],
		[["--seed="], null], [["--seed=abc"], null], [["seed=5"], null],
	]
	for row: Array in rows:
		var got: Variant = Session.seed_in(PackedStringArray(row[0]))
		if got != row[1]:
			return "%s gives %s" % [row[0], got]
	var session := Session.new(123)
	for want: int in [123, 124, 125]:
		var got := session._game._state.rng.seed
		if got != want:
			return "expected the seed %d, got %d" % [want, got]
		session.start_over()
	var first := Session.new()
	var before := first._game._state.rng.seed
	first.start_over()
	return "" if first._game._state.rng.seed != before else "two games at random have one seed"


func test_the_same_seed_and_commands_give_the_same_pictures() -> String:
	var one := Session.new(SEED)
	var other := Session.new(SEED)
	var chooser := RandomNumberGenerator.new()
	chooser.seed = 3
	for turn in MOST_COMMANDS:
		var got := _plain(one.picture())
		if got != _plain(other.picture()):
			return "after %d turns the pictures differ on %s" % [turn, got["page"]]
		var wanted := _next(one, chooser)
		if wanted.is_empty():
			return "" if got["page"] == "ending" else "it stopped on %s" % got["page"]
		for session: Session in [one, other]:
			_do(session, wanted)
	return "no ending was reached"


func test_a_picture_changes_nothing_and_is_a_copy() -> String:
	var session := Session.new(SEED)
	var chooser := RandomNumberGenerator.new()
	chooser.seed = 4
	for turn in MOST_COMMANDS:
		var page := session.picture()
		var before := session._game.snapshot()
		var generator := session._game._state.rng.state
		var plain := _plain(session.picture())
		_spoil(page)
		if session._game.snapshot() != before or session._game._state.rng.state != generator:
			return "the game changed on %s" % plain["page"]
		if _plain(session.picture()) != plain:
			return "a change to one picture is in the next on %s" % plain["page"]
		var wanted := _next(session, chooser)
		if wanted.is_empty():
			return ""
		_do(session, wanted)
	return "no ending was reached"


## `page_from` and `added_from` lead to the entries in the log, on every page of a game.
func test_places_in_the_log() -> String:
	var session := Session.new(SEED)
	var chooser := RandomNumberGenerator.new()
	chooser.seed = 5
	var told := 0
	for turn in MOST_COMMANDS:
		var picture := session.picture()
		var log_entries: Array = picture["view"]["log"]
		var entries: Array = picture["page_entries"]
		var from: int = picture["page_from"]
		if log_entries.slice(from, from + entries.size()) != entries:
			return "on %s the entries are not at %d" % [picture["page"], from]
		if picture["added_from"] != session._game.log_from():
			return "added_from is %d" % picture["added_from"]
		told += entries.size()
		var wanted := _next(session, chooser)
		if wanted.is_empty():
			return "" if told > 50 else "only %d entries were told of" % told
		_do(session, wanted)
	return "no ending was reached"


func test_a_part_that_does_not_apply_is_empty() -> String:
	# The step, and which of the parts that belong to one step are there.
	var rows := [
		["council", {"motion": "archive"}, ["meeting"]],
		["diplomacy", {"event": "sealed_granary"}, ["event"]],
		["delegate", {}, ["delegate"]],
		["actions", {}, ["actions"]],
		["stance", {}, ["stances"]],
	]
	var session := Session.new(SEED)
	for row: Array in rows:
		session.use_game(GameFixtures.game("G", {"step": row[0]}.merged(row[1])))
		var picture := session.picture()
		if picture["page"] not in [row[0], "event"]:
			return "at %s the page is %s" % [row[0], picture["page"]]
		var there := ["meeting", "event", "delegate", "actions", "stances"].filter(
				func(key: String) -> bool: return not picture[key].is_empty())
		if there != row[2]:
			return "at %s there are %s" % [row[0], there]
		if picture["arenas"].size() != Balance.ARENAS.size() or picture["tribunal"].is_empty():
			return "at %s the arenas or the tribunal are missing" % row[0]
	return ""


func test_a_refused_command_leaves_the_page() -> String:
	var session := Session.new(SEED)
	session.use_game(GameFixtures.game("G", {"step": "delegate", "apprenti": 0}))
	var before := _plain(session.picture())
	if session.send("delegate", ["aether"]) or _plain(session.picture()) != before:
		return "a refused command changed the picture"
	var answers := []
	var errors := Shared.errors_of(func() -> void: answers.append(session.send("snapshot", [])))
	return "" if answers == [false] and errors.size() == 1 else "what is no command was passed on"


func test_use_game_when_the_game_is_over() -> String:
	var game := GameFixtures.game("G", {"season": 8, "step": "actions"})
	game.end_actions()
	var session := Session.new(SEED)
	session.use_game(game)
	var picture := session.picture()
	session.next_page()
	if picture["page"] != "ending" or session.picture()["page"] != "ending":
		return "the page is %s" % picture["page"]
	return ""


# --- helpers ---

## The next thing to do, by a generator of the test's own. {} at the ending.
func _next(session: Session, chooser: RandomNumberGenerator) -> Dictionary:
	if session._pages.size() > 1:
		return {"command": "next_page", "args": []}
	return GameFixtures.random_command(session._game, chooser)


func _do(session: Session, wanted: Dictionary) -> void:
	if wanted["command"] == "next_page":
		session.next_page()
	elif not session.send(wanted["command"], wanted["args"].duplicate()):
		push_error("the rules refused %s" % wanted)


## Without the library, which each session makes for itself.
func _plain(picture: Dictionary) -> Dictionary:
	picture.erase("library")
	return picture


## Empties every list and dictionary in it.
func _spoil(value: Variant) -> void:
	for inner: Variant in value.values() if value is Dictionary else value:
		if (inner is Dictionary or inner is Array) and not inner.is_read_only():
			_spoil(inner)
	value.clear()

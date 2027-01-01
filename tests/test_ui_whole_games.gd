extends RefCounted
## Whole games played with nothing but the buttons on the screen: the checks C5, C6, G3,
## G4, G5 and J1 of hub/specs/play-screen.md.
##
## The games are played once, by the first test that needs them, and every check is made
## in them after every click. Each test then reports what its own check found.
##
## "In sight" when something lies over the page: a rival's card covers all of it (7.3), and
## the larger log its lower part (2.2). What is under them is not clicked. The button in
## `forward` has to be there all the same, and so has what takes the cover away: Close, or
## Smaller.

const Screen := preload("res://tests/test_ui_main.gd")
const Alone := preload("res://tests/test_ui_agenda_page.gd")
const Wide := preload("res://tests/test_ui_wizard_panel.gd")

const SEEDS := 20
## J1: the game that is played twice, and the one before it, which Start over leaves.
const TWICE := 7
## Played after the 20, for the actions that they do not reach.
const FURTHER_SEED := 5
const BEFORE_IT := 6
const MOST_CLICKS := 3000
const FORWARD := "forward"
## What is wrong in the two games that are not among the 20 is kept under these.
const AGAIN := "J1"
const FURTHER := "further"
const CARD_CLOSE := "Parts/Head/Close"
const CHOSEN := "Parts/Columns/Chosen"
const LOG_RESIZE := "Parts/Resize"
const NEVER_CLICKED: Array[StringName] = [&"Quit", &"StartOver", &"Confirm", &"GoOn"]
## C6, without `fault`, `tribunal`, `tribunal_result` and `action_result`.
const PAGES: Array[String] = [
	"title", "origin", "scene", "order", "agenda", "council", "event", "delegate", "actions",
	"stance", "income", "rivals", "opportunity", "event_result", "council_result", "ending",
]
const ACTIONS: Array[String] = [
	"invest", "take_opportunity", "further_agenda", "assess", "court", "gather", "gather_allies",
	"public_service", "lie_low",
]
## Ids that are also words of the sentences in 8.1 and 8.2.
const PLAIN_WORDS: Array[String] = [
	"tribunal", "invest", "sway", "roll", "for", "against", "actions", "season", "scheme",
	"expelled", "boost",
]
## Ids of the log's own fields that are in no data file.
const FIELD_IDS: Array[String] = [
	"busy", "regard", "evidence", "scrutiny", "influence", "stance", "motion", "verdict", "learned",
	"ending", "change", "delegate", "backlash", "player",
]

## What was found: the check to its messages, one at most for each game.
var _problems := {}
## Page to how often it was come to in C5.
var _pages_seen := {}
## Action to how often it was carried out, in C5 and in the further game.
var _done_in_twenty := {}
var _done_further := {}
var _was_played := false
var _screen := Screen.new()


## Every error and warning, wherever it comes from.
class Catcher extends Logger:
	var _lock := Mutex.new()
	var _caught: Array[String] = []

	func _log_error(function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, _error_type: int, _backtraces: Array[ScriptBacktrace]) -> void:
		_lock.lock()
		_caught.append("%s at %s:%d in %s" % [
				rationale if rationale != "" else code, file, line, function])
		_lock.unlock()

	func first() -> String:
		_lock.lock()
		var text: String = "" if _caught.is_empty() else _caught[0]
		_lock.unlock()
		return text


## What can be read in the log of one game. It takes in only the lines that are new, and
## checks that the old ones are as they were.
class LogReader:
	var lines: Array[String] = []
	## Thing, as the log names it, to the number the last line about it ends at.
	var last := {}
	## Season to thing to how much it changed.
	var changed := {}
	## Thing to the number first seen beside the log, for one that has no line.
	var first_seen := {}

	static var _change := RegEx.create_from_string("^(.+) (-?\\d+) to (-?\\d+) \\([^)]+\\): ")
	static var _stays := RegEx.create_from_string("^(.+) stays (-?\\d+) \\(0 of [^)]+\\): ")
	static var _puts := RegEx.create_from_string(
			"^(.+) puts \\d+ Influence into (.+): (\\d+) to (\\d+)\\.$")
	static var _puts_none := RegEx.create_from_string(
			"^(.+) puts \\d+ Influence into (.+), where they can have no more: (\\d+)\\.$")

	## {thing, before, after}, or {} if the line is not about a number.
	static func number_in(line: String) -> Dictionary:
		var found := _puts.search(line)
		if found != null:
			return _about("%s's Influence in %s" % [found.get_string(1), found.get_string(2)],
					found.get_string(3), found.get_string(4))
		found = _puts_none.search(line)
		if found != null:
			return _about("%s's Influence in %s" % [found.get_string(1), found.get_string(2)],
					found.get_string(3), found.get_string(3))
		found = _change.search(line)
		if found != null:
			return _about(found.get_string(1), found.get_string(2), found.get_string(3))
		found = _stays.search(line)
		if found != null:
			return _about(found.get_string(1), found.get_string(2), found.get_string(2))
		return {}

	static func _about(thing: String, before: String, after: String) -> Dictionary:
		return {"thing": thing, "before": before.to_int(), "after": after.to_int()}

	## Takes in a line of that season. Gives what is wrong with its number, or "".
	func add(line: String, season: int, is_change: bool) -> String:
		lines.append(line)
		var about := number_in(line)
		if about.is_empty() == is_change:
			return "'%s' %s a number that changed" % [line, "does not tell" if is_change else "tells"]
		if not is_change:
			return ""
		var thing: String = about["thing"]
		if last.get(thing, about["before"]) != about["before"]:
			return "'%s' follows a line that ended at %d" % [line, last[thing]]
		last[thing] = about["after"]
		var in_season: Dictionary = changed.get_or_add(season, {})
		in_season[thing] = in_season.get(thing, 0) + about["after"] - about["before"]
		return ""


# --- the checks ---

func test_c5_twenty_games_by_clicking() -> String:
	return await _found("C5")


func test_c6_every_page_was_seen() -> String:
	await _play_all()
	var missing := PAGES.filter(func(page: String) -> bool: return not _pages_seen.has(page))
	return "" if missing.is_empty() else "not seen: %s" % [missing]


func test_every_action_was_carried_out() -> String:
	await _play_all()
	var missing := ACTIONS.filter(func(id: String) -> bool:
			return not _done_in_twenty.has(id) and not _done_further.has(id))
	if not missing.is_empty():
		return "never carried out: %s" % [missing]
	return await _found(FURTHER)


func test_g3_a_line_for_every_entry() -> String:
	return await _found("G3")


func test_g4_every_number_is_where_its_last_line_ends() -> String:
	return await _found("G4")


func test_g5_no_line_gives_a_rival_away() -> String:
	return await _found("G5")


func test_j1_the_same_seed_after_another_game() -> String:
	return await _found("J1")


# --- the checks can fail ---

func test_g3_finds_a_bad_line() -> String:
	var main := await _begun()
	var labels := main.get_node("LogPanel/Parts/Body/Lines").get_children()
	var label: Label = labels[-1]
	var right := label.text
	var problem: String = _read_now(main)["G3"]
	for wrong: String in [
		"Æther 3 to 4 (+1): action:gather.", "Æther 3 to 4 (+1): gather.",
		"Your Influence in kem 0 to 1 (+1): Invest.", "busy 0 to 1 (+1): an Apprenti at work.",
		"challenge_drawn", "Gone from the table: sealed_granary.", "Your Stance is wary.",
		"Your Influence in {kem} 0 to 1 (+1): Invest.", "Æther 3 to 4 (+1): .", "Æther 3 to 4 (+1):",
	]:
		label.text = wrong
		if _read_now(main)["G3"] == "":
			problem = "'%s' was let through" % wrong
	label.text = right
	# A line too few, one too many, and one under the wrong season.
	var added: Label = label.duplicate()
	label.get_parent().add_child(added)
	if _read_now(main)["G3"] == "":
		problem = "a line too many was let through"
	added.free()
	label.get_parent().move_child(label, 0)
	if _read_now(main)["G3"] == "":
		problem = "a line over the heading was let through"
	label.free()
	if _read_now(main)["G3"] == "":
		problem = "a missing line was let through"
	_screen._close(main)
	return problem


func test_g4_finds_a_wrong_number() -> String:
	var main := await _begun()
	var view := main.session._game.view()
	var log_reader := LogReader.new()
	_read_log(main, view, log_reader)
	# The Council page has a table of its own.
	main._seats.show()
	var problem := _unexplained(main, view, log_reader)
	var parts := "WizardPanel/Scroll/Parts/"
	for path: String in [
		"TopBar/Bar/Now/ActionsText", "TopBar/Bar/Now/InfluenceText", "TopBar/Bar/Now/ScrutinyText",
		parts + "Traits/potence", parts + "Backgrounds/aether", parts + "Backgrounds/apprenti",
		parts + "Watched/ScrutinyText", parts + "Work/StepsText", "ArenasPanel/roth",
		"Seats/verum/Lines/Parts/Second/Note",
	]:
		var label: Label = (main.get_node("ArenasPanel/Parts/Rows/roth").get_child(0).get_child(-1)
				.get_child(0) if path == "ArenasPanel/roth" else main.get_node(path))
		var right := label.text
		var number := _number_in(right)
		label.text = right.replace(str(number), str(number + 1))
		if _unexplained(main, view, log_reader) == "":
			problem = "%s with '%s' for '%s' was let through" % [path, label.text, right]
		label.text = right
	# And a line that does not go on from the last one about the same number.
	if log_reader.add("Æther 8 to 9 (+1): Gather Æther or Resources.", 1, true) == "":
		problem = "a line that begins at another number was let through"
	_screen._close(main)
	return problem


func test_g5_finds_what_gives_a_rival_away() -> String:
	var main := await _begun()
	var view := main.session._game.view()
	var library: Library = main.session._library
	var problem := ""
	for line: String in [
		"Ilvaren is working on Imperium.", "What Ilvaren wants is Scholarly.",
		"Ilvaren has finished what they were doing. It was Imperium. They have a second vote.",
		"Ilvaren's plan 1 to 2 (+1): the season is over.", "Ilvaren is a step nearer.",
	]:
		if gives_away(line, library, view) == "":
			problem = "'%s' was let through" % line
	view["rivals"][0].merge({"agenda": "imperium", "agenda_kind": "actuative"}, true)
	if gives_away("Ilvaren is working on Imperium.", library, view) != "":
		problem = "what is known may be said"
	if gives_away("Casimir is working on Imperium.", library, view) == "":
		problem = "it may be said only of the rival it is known of"
	_screen._close(main)
	return problem


func test_c5_finds_a_page_that_cannot_be_left_and_an_error() -> String:
	var main := await _begun()
	var problem := _stuck(main, Alone.in_sight(main))
	for button: Button in _screen._forward(main):
		button.disabled = true
	if _stuck(main, Alone.in_sight(main)) == "":
		problem = "a page with nothing enabled was let through"
	_screen._close(main)
	var catcher := Catcher.new()
	OS.add_logger(catcher)
	push_warning("A warning made by a test")
	OS.remove_logger(catcher)
	return problem if catcher.first() != "" else "a warning was not caught"


func test_j1_finds_what_is_not_the_same() -> String:
	var main := await _begun()
	var first := [_note(main, Alone.in_sight(main), ""), _note(main, Alone.in_sight(main), "a")]
	var same := _difference(first, first.duplicate(true))
	main.get_node("TopBar/Bar/Now/InfluenceText").text = "Influence 9"
	var on_screen := [first[0], _note(main, Alone.in_sight(main), "a")]
	var in_rules := first.duplicate(true)
	in_rules[1]["rules"]["view"]["influence"] = 9
	_screen._close(main)
	if same != "" or _difference(first, on_screen) == "" or _difference(first, in_rules) == "":
		return "the same is not told from what is not"
	return ""


## A game at its first choice of season 1, with the lines of its first Income.
func _begun() -> Main:
	return await _screen._open(
			GameFixtures.new_game(1, "urchin", ["unguarded", "haggle", "examiners"], "indago"))


func _read_now(main: Main) -> Dictionary:
	return _read_log(main, main.session._game.view(), LogReader.new())


static func _number_in(text: String) -> int:
	return RegEx.create_from_string("-?\\d+").search(text).get_string().to_int()


# --- playing ---

func _found(check: String) -> String:
	await _play_all()
	return "\n".join(_problems.get(check, []))


func _play_all() -> void:
	if _was_played:
		return
	_was_played = true
	var started := Time.get_ticks_msec()
	# Without a window to draw, the engine sleeps so long in every frame.
	var sleep := OS.low_processor_usage_mode_sleep_usec
	OS.low_processor_usage_mode_sleep_usec = 1
	var first: Array = []
	var second: Array = []
	var clicks := 0
	for game_seed in range(1, SEEDS + 1):
		var main := await _screen._open(null, Session.new(game_seed))
		clicks += await _play(main, game_seed, "", first if game_seed == TWICE else null)
		if game_seed == BEFORE_IT and _page(main) == "ending":
			# The game of C5 is over. What follows is the second game of J1.
			await _click(_screen._shown(main).get_node("Parts/Foot/StartOver"))
			await _play(main, TWICE, AGAIN, second)
		_screen._close(main)
	_add(AGAIN, _difference(first, second))
	var further := await _screen._open(null, Session.new(FURTHER_SEED))
	await _play(further, FURTHER_SEED, FURTHER, null)
	_screen._close(further)
	OS.low_processor_usage_mode_sleep_usec = sleep
	print("%d games with %d clicks, and 2 more, in %d ms" % [
			SEEDS, clicks, Time.get_ticks_msec() - started])
	print("Actions in the %d games: %s. In the further game: %s" % [
			SEEDS, _done_in_twenty, _done_further])


func _add(check: String, problem: String) -> void:
	if problem != "":
		_problems.get_or_add(check, []).append(problem)


## Plays from the title to the ending, and gives the number of clicks. What is wrong is
## kept under its check, or all under `other` if the game is not one of C5. `notes` is null
## or gets everything that can be seen and read after each click.
func _play(main: Main, game_seed: int, other: String, notes: Variant) -> int:
	var actions_done := _done_further if other == FURTHER else {}
	if other == "":
		actions_done = _done_in_twenty
	var chooser := RandomNumberGenerator.new()
	chooser.seed = game_seed
	var catcher := Catcher.new()
	OS.add_logger(catcher)
	var sent: Array = []
	for page: Control in main._pages.values():
		page.connect("command", func(id: String, args: Array) -> void: sent.append([id, args]))
	var log_reader := LogReader.new()
	var found := {}
	var last := "nothing"
	var clicks := 0
	while true:
		var in_sight := Alone.in_sight(main)
		var page := _page(main)
		if other == "":
			_pages_seen[page] = _pages_seen.get(page, 0) + 1
		if notes != null:
			notes.append(_note(main, in_sight, last))
		var game := main.session._game
		var view := game.view()
		var now := {"C5": catcher.first()}
		if now["C5"] == "":
			now["C5"] = _stuck(main, in_sight)
		now.merge(_read_log(main, view, log_reader))
		if now["G4"] == "":
			now["G4"] = _unexplained(main, view, log_reader)
		if page != "ending" and clicks == MOST_CLICKS and now["C5"] == "":
			now["C5"] = "no ending after %d clicks" % clicks
		_keep(found, now, main, game_seed, view, last)
		if page == "ending" or now["C5"] != "":
			break

		var button := _choose(main, in_sight, chooser, other == FURTHER)
		last = _name_of(button)
		sent.clear()
		var entries: int = view["log"].size()
		var problem := await _click(button)
		clicks += 1
		for command: Array in sent:
			if command[0] not in Game.COMMANDS:
				continue
			if game.log_from() != entries:
				problem = "the rules refused %s" % [command]
			elif command[0] == "act":
				actions_done[command[1][0]] = actions_done.get(command[1][0], 0) + 1
		if problem != "":
			_keep(found, {"C5": problem}, main, game_seed, game.view(), last)
			break
	OS.remove_logger(catcher)
	for check: String in found:
		_add(check if other == "" else other, found[check])
	return clicks


## Keeps the first problem of each check, with what is needed to play it again.
func _keep(found: Dictionary, now: Dictionary, main: Main, game_seed: int, view: Dictionary,
		last: String) -> void:
	for check: String in now:
		if now[check] != "" and not found.has(check):
			found[check] = "seed %d, page %s, season %d, last clicked '%s': %s" % [
					game_seed, _page(main), view["season"], last, now[check]]


## C5: of the enabled buttons that can be reached, one that moves on one time in three.
## Of the others half the time the one that carries out what is open, if it is there, and
## mostly one of the page, so that much is done in the games. An `eager` game ends its
## actions only when none is left.
func _choose(main: Main, in_sight: Array, chooser: RandomNumberGenerator, eager: bool) -> Button:
	var ways: Array = []
	var others: Array = []
	for control: Control in in_sight:
		if not control is Button or control.disabled or control.name in NEVER_CLICKED:
			continue
		if not _covered(main, control):
			(ways if control.is_in_group(FORWARD) else others).append(control)
	# What lies over them is taken away half the time.
	if ways.is_empty():
		for button: Button in others:
			if (button == main._card.get_node(CARD_CLOSE)
					or main._log._large and button == main._log.get_node(LOG_RESIZE)):
				if chooser.randi_range(1, 2) == 1:
					return button
	var stays: bool = (eager and _page(main) == "actions"
			and main.session._game.view()["actions_left"] > 0)
	if others.is_empty() or (not ways.is_empty() and not stays and chooser.randi_range(1, 3) == 1):
		return ways[chooser.randi_range(0, ways.size() - 1)]
	var commits := others.filter(func(button: Button) -> bool: return button.name == &"Commit")
	if not commits.is_empty() and chooser.randi_range(1, 2) == 1:
		return commits[0]
	var of_page := others.filter(func(button: Button) -> bool:
			return main.get_node("Page").is_ancestor_of(button))
	if not of_page.is_empty() and chooser.randi_range(1, 5) > 1:
		others = of_page
	# An action that is open is mostly gone on with.
	var of_action := others.filter(func(button: Button) -> bool:
			return main._pages["actions"].get_node(CHOSEN).is_ancestor_of(button))
	if not of_action.is_empty() and chooser.randi_range(1, 5) > 1:
		others = of_action
	return others[chooser.randi_range(0, others.size() - 1)]


func _covered(main: Main, control: Control) -> bool:
	if main._card.visible and (main.get_node("Page").is_ancestor_of(control)
			or main.get_node("Seats").is_ancestor_of(control)):
		return true
	if not main._log._large or main._log.is_ancestor_of(control):
		return false
	# Only what is above the log as it stands, without scrolling.
	var middle := control.get_global_rect().get_center()
	if main._log.get_global_rect().has_point(middle):
		return true
	var around := _scroll_around(control)
	return around != null and not around.get_global_rect().has_point(middle)


## Through the window, after scrolling to it as a player would. Names a button that the
## click did not reach.
func _click(button: Button) -> String:
	var reached := [false]
	var told := func() -> void: reached[0] = true
	button.pressed.connect(told, CONNECT_ONE_SHOT)
	var around := _scroll_around(button)
	var middle := button.get_global_rect().get_center()
	if around != null and not around.get_global_rect().has_point(middle):
		around.ensure_control_visible(button)
		await Wide.frames(1)
	await Alone.click(button)
	await Wide.frames(2)
	return "" if reached[0] else "the click did not reach it"


func _page(main: Main) -> String:
	return main.session._pages[0]["page"]


static func _name_of(button: Button) -> String:
	var title := button.text if button.text != "" else button.accessibility_name
	title = title.replace("\n", " ")
	# The engine's own names are not the same twice.
	return title if str(button.name).begins_with("@") else "%s (%s)" % [title, button.name]


# --- C5: nobody is ever stuck ---

## "" if a button in `forward` is there, enabled, and in the window or where the page can
## be scrolled to it.
func _stuck(main: Main, in_sight: Array) -> String:
	if main._card.visible and _covered(main, main._card.get_node(CARD_CLOSE)):
		return "a card cannot be closed"
	if main._log._large and not main._log.get_node(LOG_RESIZE).is_visible_in_tree():
		return "the log cannot be made smaller"
	var window := main.get_global_rect()
	for control: Control in in_sight:
		if not (control is Button and control.is_in_group(FORWARD) and not control.disabled):
			continue
		if window.encloses(control.get_global_rect()) or _scroll_around(control) != null:
			return ""
	return "no button in the group forward is in sight and enabled"


static func _scroll_around(control: Control) -> ScrollContainer:
	var around := control.get_parent()
	while around != null and not around is ScrollContainer:
		around = around.get_parent()
	return around


# --- G3 and G5, and the lines for G4 ---

## The first problem of G3, G4 and G5 in the lines that are new, each "" if there is none.
func _read_log(main: Main, view: Dictionary, log_reader: LogReader) -> Dictionary:
	var found := {"G3": "", "G4": "", "G5": ""}
	var library: Library = main.session._library
	var entries: Array = view["log"]
	var labels := main.get_node("LogPanel/Parts/Body/Lines").get_children()
	var place := 0
	for index in entries.size():
		var season: int = entries[index]["season"]
		if index == 0 or season != entries[index - 1]["season"]:
			var heading := "Before the first season" if season == 0 else "Season %d" % season
			if place >= labels.size() or labels[place].text != heading:
				found["G3"] = "the heading '%s' is not over line %d" % [heading, index]
				return found
			place += 1
		if place >= labels.size():
			found["G3"] = "%d entries have no line" % (entries.size() - index)
			return found
		var line: String = labels[place].text
		place += 1
		if index < log_reader.lines.size():
			if line != log_reader.lines[index]:
				found["G3"] = "'%s' has become '%s'" % [log_reader.lines[index], line]
				return found
			continue
		var wrong := log_reader.add(line, season, entries[index]["kind"] == "change")
		if found["G4"] == "":
			found["G4"] = wrong
		if found["G3"] == "":
			found["G3"] = bad_line(line, library, entries[index])
		if found["G5"] == "" and view["ending"] == "":
			found["G5"] = gives_away(line, library, view)
	if place != labels.size():
		found["G3"] = "the log has '%s' after its last entry" % labels[place].text
	return found


static var _ids := {}
static var _data_texts: Array[String] = []
static var _word := RegEx.create_from_string("[\\p{L}_]+(:[\\p{L}_]+)*")
static var _empty := RegEx.create_from_string(":\\s*\\.?$|\"\"|  |\\s[.,:]|\\(\\)")


## G3: an id, a brace or an empty reason in a line of the log.
static func bad_line(line: String, library: Library, entry: Dictionary) -> String:
	if line.contains("{") or line.contains("}"):
		return "there is a brace in '%s'" % line
	if _empty.search(line) != null:
		return "something is missing in '%s'" % line
	_learn_ids(library)
	# Those of this entry too, whatever they are.
	var own := {}
	for field: String in ["kind", "who", "why", "what", "where"]:
		for part: String in str(entry.get(field, "")).split(":"):
			own[part] = true
	for found in _word.search_all(_without_data(line)):
		var word := found.get_string()
		if word.contains("_") or word.contains(":") or (
				(_ids.has(word) or own.has(word)) and word not in PLAIN_WORDS):
			return "there is the id '%s' in '%s'" % [word, line]
	return ""


## The line without the titles and sentences of the data, in which any word may stand.
static func _without_data(line: String) -> String:
	for text in _data_texts:
		line = line.replace(text, "")
	return line


static func _learn_ids(library: Library) -> void:
	if not _ids.is_empty():
		return
	for id in FIELD_IDS:
		_ids[id] = true
	for known: Dictionary in [library._names, library._rivals, library._origins, library._scenes,
			library._motions, library._agendas, library._challenges, library._endings,
			Words.STANCES, Words.ACTIONS, Words.STEPS]:
		for id: String in known:
			_ids[id] = true
	for id: String in library._challenges:
		_data_texts.append(library.challenge_title(id))
		for approach: int in library._challenges[id]["approaches"].size():
			_data_texts.append(library.approach_label(id, approach))
	for id: String in library._motions:
		_data_texts.append(library.motion_title(id))
	for id: String in library._endings:
		_data_texts.append(library.ending_title(id))
	for scene: String in library._scenes:
		for choice: Dictionary in library._scenes[scene]["choices"]:
			_ids[choice["id"]] = true
			_data_texts.append(library.choice_text(choice["id"]))
	_data_texts.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())


## G5: an Agenda that the rules do not say a rival has, or a word about a plan.
static func gives_away(line: String, library: Library, view: Dictionary) -> String:
	_learn_ids(library)
	var said := _without_data(line)
	var named: Array = view["rivals"].filter(func(rival: Dictionary) -> bool:
			return said.contains(library.rival_short(rival["id"])))
	if said.containsn("plan") or (not named.is_empty() and said.containsn("step")):
		return "'%s' is about a plan" % line
	for rival: Dictionary in named:
		for kind: String in ["scholarly", "actuative"]:
			if said.contains(Words.agenda_kind(kind)) and rival["agenda_kind"] != kind:
				return "'%s' gives a kind that is not known" % line
	# What the player was offered, and which one they took, they have seen.
	if said.begins_with("You are offered ") or said.begins_with("You choose "):
		return ""
	for agenda: String in library._agendas:
		if not said.contains(library.agenda_title(agenda)):
			continue
		var holders: Array = named.filter(
				func(rival: Dictionary) -> bool: return rival["agenda"] == agenda)
		if holders.size() != named.size() or (named.is_empty() and view["agenda"]["id"] != agenda):
			return "'%s' names an Agenda that is not known" % line
	return ""


# --- G4 ---

## A number beside the log that is not where the last line about it ends, or that has
## changed without any line.
func _unexplained(main: Main, view: Dictionary, log_reader: LogReader) -> String:
	for row: Array in _numbers(main, view["season"], log_reader):
		var thing: String = row[0]
		var number: int = row[1]
		if log_reader.last.has(thing):
			if log_reader.last[thing] != number:
				return "%s is shown as %d, and the last line about it ends at %d" % [
						thing, number, log_reader.last[thing]]
		elif log_reader.first_seen.get_or_add(thing, number) != number:
			return "%s went from %d to %d, and no line says so" % [
					thing, log_reader.first_seen[thing], number]
	return ""


## Every number of the top bar, the two side panels and the seats that is in sight, as
## [thing, number], with the thing as the log names it. A count of arenas, such as the
## foundation of Canto Magica, has no line of its own and is not here.
func _numbers(main: Main, season: int, log_reader: LogReader) -> Array:
	var rows: Array = []
	var library: Library = main.session._library
	var now: Control = main.get_node("TopBar/Bar/Now")
	if now.is_visible_in_tree():
		rows.append(_named(now.get_node("ActionsText")))
		rows.append(["Unused Influence", _named(now.get_node("InfluenceText"))[1]])
		rows.append(_named(now.get_node("ScrutinyText")))
	if main._wizard.is_visible_in_tree():
		var parts := main._wizard.get_node("Scroll/Parts")
		for label: Label in (parts.get_node("Traits").get_children()
				+ parts.get_node("Backgrounds").get_children()):
			if str(label.name).ends_with("_bonus"):
				continue
			# Magery is worked out from the traits, whose lines explain it, until it is settled.
			if label.name != &"magery" or season > 0:
				rows.append(_named(label))
			if label.name == &"apprenti":
				var busy := label.text.get_slice(", ", 1) if label.text.contains(", ") else "0"
				rows.append(["Busy Apprenti", busy.to_int()])
		var lasting: Label = parts.get_node("LastingText")
		rows.append(["Lasting Æther each season", lasting.text.to_int() if lasting.visible else 0])
		rows.append(_named(parts.get_node("Watched/ScrutinyText")))
		if parts.get_node("Work").visible:
			rows.append(["Steps of your Agenda", _named(parts.get_node("Work/StepsText"))[1]])
			var foundation: String = parts.get_node("Work/FoundationText").text
			for thing: String in ["Prestige", "Influence in Ordo Vendex"]:
				if foundation.contains(" %s, " % thing):
					rows.append([thing if thing == "Prestige" else "Your " + thing,
							foundation.get_slice(": ", 1).get_slice(" ", 0).to_int()])
	if main._arenas.is_visible_in_tree():
		for arena: String in Balance.ARENAS:
			var columns := main._arenas.get_node("Parts/Rows/" + arena).get_child(0).get_children()
			for place in 4:
				var whose := "Your" if place == 0 else (
						library.rival_short(Balance.RIVALS[place - 1]) + "'s")
				var thing := "%s Influence in %s" % [whose, library.in_text(arena)]
				var column: Node = columns[columns.size() - 4 + place]
				rows.append([thing, column.get_child(0).text.to_int()])
				# In brackets is what the lines of last season add up to.
				var change := 0
				if column.get_child_count() > 1:
					change = column.get_child(1).text.trim_prefix("(").to_int()
				var logged: int = log_reader.changed.get(season - 1, {}).get(thing, 0)
				if season > 1 and change != logged:
					rows.append(["%s last season, %d in the log," % [thing, logged], change])
					log_reader.last[rows[-1][0]] = logged
	if main._seats.is_visible_in_tree():
		for rival: String in Balance.RIVALS:
			var note: Label = main._seats.get_node(rival + "/Lines/Parts/Second/Note")
			rows.append(["Regard of " + library.rival_short(rival), _named(note)[1]])
	return rows


static var _number := RegEx.create_from_string("^(.+?) (-?\\d+)")


## "Scrutiny 2 of 6" as ["Scrutiny", 2].
static func _named(label: Label) -> Array:
	var found := _number.search(label.text)
	return [label.text, 0] if found == null else [found.get_string(1), found.get_string(2).to_int()]


# --- J1 ---

## Everything on the screen, and everything the rules give to read.
func _note(main: Main, in_sight: Array, last: String) -> Dictionary:
	var focused := Alone.root().gui_get_focus_owner()
	var screen := in_sight.map(func(control: Control) -> Array: return [
		control.get_class(), control.get("text"), control.get_global_rect(),
		control.theme_type_variation, control.get("disabled"), control.get("button_pressed"),
		control == focused,
	])
	var given := main.session.picture()
	given.erase("library")
	return {"clicked": last, "screen": screen, "rules": given}


## Names the first click after which two games are not the same.
static func _difference(first: Array, second: Array) -> String:
	for click in maxi(first.size(), second.size()):
		if click >= first.size() or click >= second.size():
			return "one game has %d clicks and the other %d" % [first.size() - 1, second.size() - 1]
		for what: String in first[click]:
			# The first note of each game comes before any click.
			if first[click][what] == second[click][what]:
				continue
			var shown := ""
			if what == "screen":
				for place in mini(first[click][what].size(), second[click][what].size()):
					if first[click][what][place] != second[click][what][place]:
						shown = "%s and %s" % [first[click][what][place], second[click][what][place]]
						break
			return "after click %d, '%s', %s is not the same: %s" % [
					click, first[click]["clicked"], what, shown]
	return "" if first.size() > 1 else "nothing was noted"

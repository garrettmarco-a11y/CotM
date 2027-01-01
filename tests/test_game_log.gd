extends RefCounted
## Spec: hub/specs/season-and-stances.md, L1 and L2.

const GameLogScript := preload("res://scripts/sim/game_log.gd")


## Collects the messages given to push_error while it is attached.
class ErrorCatcher extends Logger:
	var messages: Array[String] = []

	func _log_error(_function: String, _file: String, _line: int, code: String,
			rationale: String, _editor_notify: bool, _error_type: int,
			_script_backtraces: Array[ScriptBacktrace]) -> void:
		messages.append(code + rationale)


func _expect(what: String, got: Variant, wanted: Variant) -> String:
	return "" if got == wanted else "%s: expected %s, got %s" % [what, wanted, got]


func _first_failure(results: Array) -> String:
	for result in results:
		if result != "":
			return result
	return ""


func test_starts_empty_in_setup() -> String:
	var game_log = GameLogScript.new()
	return _first_failure([
		_expect("season", game_log.season, 0),
		_expect("step", game_log.step, "setup"),
		_expect("public", game_log.public_entries(), []),
		_expect("secret", game_log.secret_entries(), []),
		_expect("count", game_log.public_count(), 0),
	])


func test_entries_of_l1b() -> String:
	var game_log = GameLogScript.new()
	game_log.season = 2
	game_log.step = "actions"
	game_log.change("player", "actions", "", 3, 2, -1, "action:gather")
	game_log.change("player", "aether", "", 9, 10, 3, "action:gather")
	return _expect("entries", game_log.public_entries(), [
		{
			"kind": "change", "season": 2, "step": "actions", "who": "player",
			"what": "actions", "where": "", "before": 3, "after": 2,
			"amount": -1, "due": -1, "why": "action:gather",
		},
		{
			"kind": "change", "season": 2, "step": "actions", "who": "player",
			"what": "aether", "where": "", "before": 9, "after": 10,
			"amount": 1, "due": 3, "why": "action:gather",
		},
	])


func test_change_keeps_arena_and_rival() -> String:
	var game_log = GameLogScript.new()
	game_log.change("verum", "influence", "kem", 1, 2, 1, "rival:verum")
	var entry: Dictionary = game_log.public_entries()[0]
	return _first_failure([
		_expect("who", entry["who"], "verum"),
		_expect("where", entry["where"], "kem"),
	])


func test_nothing_due_gives_no_entry() -> String:
	var game_log = GameLogScript.new()
	game_log.change("player", "aether", "", 3, 3, 0, "stance:wary")
	game_log.change("verum", "plan", "", 1, 1, 0, "rival:verum", true)
	return _first_failure([
		_expect("public", game_log.public_entries(), []),
		_expect("secret", game_log.secret_entries(), []),
	])


func test_due_but_no_gain_gives_an_entry() -> String:
	var game_log = GameLogScript.new()
	game_log.change("player", "resources", "", 10, 10, 1, "arena:alisei")
	if game_log.public_count() != 1:
		return "expected 1 entry, got %d" % game_log.public_count()
	var entry: Dictionary = game_log.public_entries()[0]
	return _first_failure([
		_expect("amount", entry["amount"], 0),
		_expect("due", entry["due"], 1),
	])


func test_season_and_step_are_those_of_the_moment() -> String:
	var game_log = GameLogScript.new()
	game_log.change("player", "potence", "", 2, 3, 1, "origin:haggle")
	game_log.season = 1
	game_log.step = "income"
	game_log.add("stance", "player", "stance:wary", {"stance": "wary"})
	game_log.season = 2
	game_log.step = "council"
	var when := []
	for entry in game_log.public_entries():
		when.append([entry["season"], entry["step"]])
	return _expect("when", when, [[0, "setup"], [1, "income"]])


func test_event_with_extra_fields() -> String:
	var game_log = GameLogScript.new()
	game_log.season = 3
	game_log.step = "actions"
	game_log.add("roll", "player", "action:assess", {"result": {"dice": [1, 5], "success": false}})
	game_log.add("note", "player", "delegate")
	return _expect("entries", game_log.public_entries(), [
		{
			"kind": "roll", "season": 3, "step": "actions", "who": "player",
			"why": "action:assess", "result": {"dice": [1, 5], "success": false},
		},
		{"kind": "note", "season": 3, "step": "actions", "who": "player", "why": "delegate"},
	])


## The errors this prints in the test output are expected.
func test_extra_cannot_replace_a_common_field() -> String:
	var game_log = GameLogScript.new()
	var catcher := ErrorCatcher.new()
	OS.add_logger(catcher)
	game_log.add("ending", "player", "tribunal", {
		"kind": "x", "season": 99, "step": "x", "who": "x", "why": "x", "ending": "expelled",
	})
	OS.remove_logger(catcher)
	var reported := []
	for field in ["kind", "season", "step", "who", "why"]:
		for message in catcher.messages:
			if message.contains("'%s' of" % field):
				reported.append(field)
	return _first_failure([
		_expect("entries", game_log.public_entries(), [{
			"kind": "ending", "season": 0, "step": "setup", "who": "player",
			"why": "tribunal", "ending": "expelled",
		}]),
		_expect("reported", reported, ["kind", "season", "step", "who", "why"]),
	])


func test_secret_entries_are_kept_apart() -> String:
	var game_log = GameLogScript.new()
	game_log.change("verum", "influence", "kem", 1, 2, 1, "rival:verum")
	game_log.change("verum", "plan", "", 0, 1, 1, "rival:verum", true)
	game_log.add("stance", "player", "stance:wary", {"stance": "wary"})
	# The same game without the secret: the public lists must be identical.
	var open_log = GameLogScript.new()
	open_log.change("verum", "influence", "kem", 1, 2, 1, "rival:verum")
	open_log.add("stance", "player", "stance:wary", {"stance": "wary"})
	return _first_failure([
		_expect("public count", game_log.public_count(), 2),
		_expect("public size", game_log.public_entries().size(), 2),
		_expect("public", game_log.public_entries(), open_log.public_entries()),
		_expect("secret", game_log.secret_entries(), [{
			"kind": "change", "season": 0, "step": "setup", "who": "verum",
			"what": "plan", "where": "", "before": 0, "after": 1,
			"amount": 1, "due": 1, "why": "rival:verum",
		}]),
	])


func test_secret_event_is_only_in_the_secret_list() -> String:
	var game_log = GameLogScript.new()
	game_log.add("roll", "verum", "rival:verum", {"result": {"dice": [4]}}, true)
	return _first_failure([
		_expect("public", game_log.public_entries(), []),
		_expect("secret", game_log.secret_entries(), [{
			"kind": "roll", "season": 0, "step": "setup", "who": "verum",
			"why": "rival:verum", "result": {"dice": [4]},
		}]),
	])


func test_changing_what_came_out_or_went_in_leaves_the_log_alone() -> String:
	var game_log = GameLogScript.new()
	var extra := {"result": {"dice": [1, 5]}}
	game_log.add("roll", "player", "action:assess", extra)
	game_log.add("roll", "verum", "rival:verum", extra, true)
	var public_before: String = str(game_log.public_entries())
	var secret_before: String = str(game_log.secret_entries())

	extra["result"]["dice"].append(6)
	extra["added"] = true
	for entries: Array in [game_log.public_entries(), game_log.secret_entries()]:
		entries[0]["who"] = "nobody"
		entries[0]["result"]["dice"].clear()
		entries.clear()

	return _first_failure([
		_expect("public", str(game_log.public_entries()), public_before),
		_expect("secret", str(game_log.secret_entries()), secret_before),
	])

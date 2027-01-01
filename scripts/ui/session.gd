class_name Session
extends RefCounted
## The one link between the screen and the rules: it makes the generator and the game,
## passes on commands, keeps the pages that wait to be read, and gathers everything that
## may be read into one dictionary, the picture. Sections 4, 10 and 12.3 of
## hub/specs/play-screen.md, with 5 and 7 of hub/specs/rules-code.md.
##
## The picture has the keys of 12.3, and
##   library      the Library. Not there if the data has faults
##   faults       the messages of every loader
##   typed_name   the name as it was typed. Not there before that
##   page_from    the place in `view.log` of the first of `page_entries`
##   added_from   how many entries the log had before the last accepted command

const SEED_ARGUMENT := "--seed="
const ENDINGS := "endings"
const SETUP := "setup"
## The pages that the rules do not tell apart.
const TITLE := "title"
const ORIGIN := "origin"
const FAULT := "fault"

var _data: GameData
var _library: Library
var _faults: Array[String] = []
var _game: Game
## The seed of the next game, or null if each has one at random.
var _next_seed: Variant
## The page being shown and those that wait behind it, as Pages gives them.
var _pages: Array[Dictionary] = []
## Null until a name was typed.
var _typed_name: Variant = null


## `first_seed` is an int, or null for seeds at random. `replaced` is for tests: a data
## file's name without .json, to a text to read in place of the file.
func _init(first_seed: Variant = null, replaced: Dictionary = {}) -> void:
	_next_seed = first_seed
	_load(replaced)
	start_over()


## The seed in the arguments after `--`, as in `-- --seed=123`, or null.
static func seed_in(arguments: PackedStringArray) -> Variant:
	for argument in arguments:
		if argument.begins_with(SEED_ARGUMENT):
			var given := argument.trim_prefix(SEED_ARGUMENT)
			if given.is_valid_int():
				return given.to_int()
			printerr("The seed '%s' is not a whole number. One is taken at random." % given)
	return null


## Throws the game away with everything that was typed or waits, and makes another.
## With a fault in the data there is none.
func start_over() -> void:
	_typed_name = null
	_game = null
	if not _faults.is_empty():
		_pages = [_page(FAULT)]
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = randi() if _next_seed == null else _next_seed
	if _next_seed != null:
		_next_seed += 1
	print("Seed: %d" % rng.seed)
	use_game(Game.start(_data, rng))


## For tests: goes on with a game that is already in some position, at the page where
## the player chooses, or at the ending.
func use_game(game: Game) -> void:
	_game = game
	var view := game.view()
	var entries: Array = view["log"]
	# The last entry of a game that is over is its ending.
	var from := entries.size() if view["ending"] == "" else entries.size() - 1
	_pages = [Pages.after(entries, from, view)[-1]]


# --- what moves the pages on ---

func begin(typed: String) -> void:
	_typed_name = typed
	_pages = [_page(ORIGIN)]


func back() -> void:
	_pages = [_page(TITLE)]


## Goes to the next page that waits. The last one stays.
func next_page() -> void:
	if _pages.size() > 1:
		_pages.pop_front()


## Passes a command of Game.COMMANDS to the rules. True if they accepted it. If not, the
## page stays as it is.
func send(command: String, args: Array) -> bool:
	if _game == null or command not in Game.COMMANDS:
		push_error("Session: '%s' cannot be sent" % command)
		return false
	var answer: Dictionary = _game.callv(command, args)
	if answer["ok"]:
		var view := _game.view()
		_pages = Pages.after(view["log"], _game.log_from(), view)
	return answer["ok"]


# --- the picture ---

## Everything that may be read now, as copies. Making it changes and draws nothing.
func picture() -> Dictionary:
	var made: Dictionary = _pages[0].duplicate(true)
	made.merge({
		"faults": _faults.duplicate(), "page_from": 0, "added_from": 0,
		"setup": {}, "view": {}, "arenas": [], "meeting": {}, "tribunal": {},
		"event": {}, "table": [], "delegate": [], "stances": [], "actions": [],
	})
	if _typed_name != null:
		made["typed_name"] = _typed_name
	if _game == null:
		return made
	var view := _game.view()
	made["library"] = _library
	made["view"] = view
	made["added_from"] = _game.log_from()
	made["page_from"] = _place_of(made["page_entries"], view["log"])
	if view["step"] == SETUP:
		made["setup"] = _game.setup()
		return made
	made["arenas"] = _game.arenas()
	made["meeting"] = _game.meeting()
	made["tribunal"] = _game.tribunal()
	made["event"] = _game.event()
	made["table"] = _game.table()
	match view["step"]:
		"delegate":
			made["delegate"] = _game.delegate_options()
		"stance":
			made["stances"] = _game.stances()
		"actions":
			made["actions"] = _game.actions()
	return made


## The end of the log if there are none.
func _place_of(entries: Array, log_entries: Array) -> int:
	if entries.is_empty():
		return log_entries.size()
	return log_entries.find(entries[0], _game.log_from())


static func _page(page: String) -> Dictionary:
	return {"page": page, "page_season": 0, "page_entries": [], "ends_next": false}


# --- the data ---

func _load(replaced: Dictionary) -> void:
	_data = GameData.load_all(replaced)
	_faults.assign(_data.faults)
	# Without names every token in the endings would be reported too.
	if _data.names.is_empty():
		return
	var endings: Dictionary = (EndingData.parse(replaced[ENDINGS], _data.names)
			if replaced.has(ENDINGS)
			else EndingData.load_file("%s%s.json" % [GameData.FOLDER, ENDINGS], _data.names))
	for fault: String in endings["faults"]:
		printerr(fault)
	_faults.append_array(endings["faults"])
	if _faults.is_empty():
		_library = Library.make({
			"names": _data.names, "origins": _data.origins, "motions": _data.motions,
			"rivals": _data.rivals, "agendas": _data.agendas, "tribunal": _data.tribunal,
			"challenges": _data.challenges, ENDINGS: endings["data"],
		})

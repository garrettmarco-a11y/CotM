class_name ActionsPage
extends PanelContainer
## The step Actions: the nine actions on the left, and on the right what is chosen, or
## what came of the last one. The pages `actions` and `action_result`. There is no title
## above them, so that a whole roll panel can be seen at once. Section 6.7 of
## hub/specs/play-screen.md. What is said of an entry is in actions_words.gd.
##
## present(picture) takes `library`, `page` and `view` with the public log, and
##   for `actions`        `actions`, `table`, `arenas`, and `added_from`, the number of
##                        public entries before the last command
##   for `action_result`  `page_entries`, `page_from` and `ends_next`
##
## command: `act` with [id, choice, boosts], `end_actions` with [], and `next_page` with
## []. Choosing anything sends nothing. Every present() closes what was open.

signal command(id: String, args: Array)

const RESULT := "action_result"
const STEP := "actions"
const ASK := "Choose an action. You will see what it costs and what can follow before you do it."
const END := "End your actions"
const END_EARLY := "End your actions: %d left will be lost"

const WHERE := "Where?"
const HOW_MUCH := "How much? You have %s."
const WHICH := "Which one?"
const WHOM := "Whom?"
const WHAT := "What?"
const HOW := "How?"
const SEASONS_LEFT := "%s\n%d %s left, counting this one"
const STEPS_DONE := "Steps done: %d of %d"

var _picture: Dictionary = {}
## Action to its entries, in the order of the rules.
var _entries: Dictionary = {}
## The open action, and what is chosen for it. "" for nothing.
var _id := ""
var _first := ""
var _amount := ""

@onready var _rows: Container = $Parts/Columns/List/Rows
@onready var _body: ScrollContainer = $Parts/Columns/Chosen
@onready var _lines: Node = $Parts/Columns/Chosen/Lines
@onready var _choices: ActionsChoices = $Parts/Columns/Chosen/Lines/Choices
@onready var _amounts: ActionsChoices = $Parts/Columns/Chosen/Lines/Amounts
@onready var _approaches: ApproachList = $Parts/Columns/Chosen/Lines/Approaches
@onready var _vote: ActionsVote = $Parts/Columns/Chosen/Lines/Vote
@onready var _roll: RollPanel = $Parts/Columns/Chosen/Lines/Roll


func _ready() -> void:
	EventPage.scroll_with_keys($Parts/Columns/List)
	EventPage.scroll_with_keys(_body)
	_choices.command.connect(func(_command: String, args: Array) -> void: _choose(args[0]))
	_amounts.command.connect(func(_command: String, args: Array) -> void: _choose_amount(args[0]))
	_approaches.command.connect(func(_command: String, args: Array) -> void:
			command.emit("act", [_id] + args))
	_approaches.opened.connect(_bring_into_sight)
	_vote.command.connect(_on_panel_command)
	_roll.command.connect(_on_panel_command)
	$Parts/Foot/End.pressed.connect(func() -> void: command.emit("end_actions", []))
	$Parts/Foot/Continue.pressed.connect(func() -> void: command.emit("next_page", []))


func present(picture: Dictionary) -> void:
	var had_focus := _has_focus()
	_picture = picture
	var over: bool = picture["page"] == RESULT
	$Parts/Columns/List.visible = not over
	$Parts/Foot/End.visible = not over
	$Parts/Foot/Continue.visible = over
	WizardPanel.clear(_rows)
	_entries.clear()
	if over:
		$Parts/Foot/Continue.text = EventPage.continue_text(picture)
	else:
		_read_actions()
	_open("")
	var places := _places_of_result()
	if places.is_empty():
		return
	var done := ActionsWords.done(picture, places)
	_show_result(done, places)
	# What was pressed is gone. The focus goes to the action that was taken.
	if had_focus and _rows.has_node(done["id"]):
		_rows.get_node(done["id"] + "/Press").grab_focus()


func _has_focus() -> bool:
	var focused := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	return focused != null and $Parts/Columns.is_ancestor_of(focused)


# --- the left column ---

func _read_actions() -> void:
	var left: int = _picture["view"]["actions_left"]
	$Parts/Foot/End.text = END if left == 0 else END_EARLY % left
	for entry: Dictionary in _picture["actions"]:
		_entries.get_or_add(entry["id"], []).append(entry)
	for id: String in _entries:
		_rows.add_child(_row(id))


## The button fills the row and lies under the texts, which let every click through.
func _row(id: String) -> Control:
	var row := MarginContainer.new()
	row.name = id
	var button := Button.new()
	button.name = "Press"
	button.toggle_mode = true
	button.accessibility_name = Words.action(id)
	button.pressed.connect(_open.bind(id))
	row.add_child(button)
	var inside := MarginContainer.new()
	inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side: String in ["left", "right"]:
		inside.add_theme_constant_override("margin_" + side, 10)
	for side: String in ["top", "bottom"]:
		inside.add_theme_constant_override("margin_" + side, 5)
	row.add_child(inside)
	var lines := VBoxContainer.new()
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_theme_constant_override("separation", 0)
	inside.add_child(lines)
	var reason := _reason_of(_entries[id])
	lines.add_child(_label(Words.action(id), &"" if reason == "" else &"QuietLabel"))
	if reason != "":
		lines.add_child(_label(reason, &"WarningLabel"))
	return row


## The reason of the first, if none of them can be done. Otherwise "".
func _reason_of(entries: Array) -> String:
	if entries.any(func(entry: Dictionary) -> bool: return entry["available"]):
		return ""
	return ActionsWords.reason(_picture, entries[0])


static func _label(text: String, variation: StringName) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


# --- the right column ---

## Opens an action with nothing chosen for it yet, or closes the open one with "".
func _open(id: String) -> void:
	_id = id
	_first = ""
	_amount = ""
	for row in _rows.get_children():
		row.get_node("Press").set_pressed_no_signal(row.name == id)
	for part: Control in _lines.get_children():
		part.hide()
	_body.scroll_vertical = 0
	match id:
		"":
			_ask(ASK)
		ActionsWords.INVEST:
			_offer(WHERE, 2, _arenas())
		ActionsWords.TAKE:
			_open_table()
		ActionsWords.FURTHER:
			_show_work()
			_offer_or_show(HOW, 2)
		ActionsWords.ASSESS:
			_offer_or_show(WHOM, 1)
		ActionsWords.COURT:
			_offer_or_show(WHOM, 3)
		ActionsWords.GATHER:
			_offer_or_show(WHAT, 2)
		_:
			_offer_or_show(HOW, 2)


func _ask(text: String) -> void:
	_lines.get_node("Ask").text = text
	_lines.get_node("Ask").show()


func _offer(prompt: String, columns: int, options: Array) -> void:
	_choices.present({"prompt": prompt, "columns": columns, "chosen": _first, "options": options})
	_choices.show()


## The choices of the open action, or what there is to see of its only one.
func _offer_or_show(prompt: String, columns: int) -> void:
	var entries: Array = _entries[_id]
	if entries.size() == 1:
		_show_entry(entries[0])
		return
	_offer(prompt, columns, entries.map(func(entry: Dictionary) -> Dictionary: return {
		"key": entry["choice"],
		"text": _choice_text(entry),
		"reason": ActionsWords.reason(_picture, entry),
	}))


func _choice_text(entry: Dictionary) -> String:
	var library: Library = _picture["library"]
	var choice: String = entry["choice"]
	if _id == ActionsWords.GATHER:
		return library.name_of(choice)
	if _id not in [ActionsWords.ASSESS, ActionsWords.COURT]:
		return RollPanel.chance_text(library, {"entry": entry})
	var rival := ActionsWords.by_id(_picture["view"]["rivals"], choice)
	if _id == ActionsWords.COURT:
		return "%s\n%s %d" % [library.rival_short(choice), Words.term("regard"), rival["regard"]]
	return "%s\n%s %d. %s" % [library.rival_short(choice), Words.term("evidence"),
			rival["evidence"], ActionsWords.known(library, rival)]


func _arenas() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	for report: Dictionary in _picture["arenas"]:
		options.append({
			"key": report["id"],
			"text": "%s: %d" % [_picture["library"].name_of(report["id"]),
					report["influence"][ActionsWords.PLAYER]],
			"reason": _reason_of(_investments(report["id"])),
		})
	return options


func _investments(arena: String) -> Array:
	return _entries[ActionsWords.INVEST].filter(func(entry: Dictionary) -> bool:
			return entry["choice"].get_slice(":", 0) == arena)


func _open_table() -> void:
	var table: Array = _picture["table"]
	if table.is_empty():
		_ask(_reason_of(_entries[_id]))
		return
	if table.size() == 1:
		_first = table[0]["id"]
	_offer(WHICH, 1, table.map(func(challenge: Dictionary) -> Dictionary:
		var seasons: int = challenge["seasons_left"]
		return {
			"key": challenge["id"],
			"text": SEASONS_LEFT % [_picture["library"].challenge_title(challenge["id"]),
					seasons, "season" if seasons == 1 else "seasons"],
			"reason": _reason_of(challenge["entries"]),
		}))
	if _first != "":
		_show_opportunity()


## What the next step or the culmination is about.
func _show_work() -> void:
	var library: Library = _picture["library"]
	var agenda: Dictionary = _picture["view"]["agenda"]
	_lines.get_node("Work/Text").text = (
			library.agenda_step(agenda["id"], agenda["steps"], "text")
			if agenda["next"] == "step" else library.agenda_culmination(agenda["id"], "text"))
	_lines.get_node("Work/Steps").text = STEPS_DONE % [agenda["steps"], agenda["steps_needed"]]
	_lines.get_node("Work").show()


# --- choosing ---

func _choose(key: String) -> void:
	_first = key
	match _id:
		ActionsWords.INVEST:
			_offer_amounts()
		ActionsWords.TAKE:
			_show_opportunity()
		_:
			_show_entry(_entry(key))


func _offer_amounts() -> void:
	var unused: int = _picture["view"]["influence"]
	_amounts.present({
		"prompt": HOW_MUCH % (Words.price(_picture["library"], {"influence": unused})
				if unused != 0 else "none"),
		"columns": Balance.INVEST_MAX,
		"chosen": _amount,
		"options": _investments(_first).map(func(entry: Dictionary) -> Dictionary: return {
			"key": entry["choice"].get_slice(":", 1),
			"text": entry["choice"].get_slice(":", 1),
			"reason": ActionsWords.reason(_picture, entry),
		}),
	})
	_amounts.show()
	# An amount chosen before stays, so that arenas can be compared.
	if _amount == "":
		_bring_into_sight(_amounts)
	else:
		_choose_amount(_amount)


func _choose_amount(amount: String) -> void:
	_amount = amount
	_show_entry(_entry("%s:%s" % [_first, amount]))


func _entry(choice: String) -> Dictionary:
	for entry: Dictionary in _entries[_id]:
		if entry["choice"] == choice:
			return entry
	push_error("ActionsPage: '%s' has no choice '%s'" % [_id, choice])
	return {}


func _show_opportunity() -> void:
	var library: Library = _picture["library"]
	var challenge := ActionsWords.by_id(_picture["table"], _first)
	EventPage.describe(_lines.get_node("About"), library, challenge)
	_approaches.present({
		"library": library, "approaches": EventPage.approaches(library, challenge)})
	_lines.get_node("About").show()
	_approaches.show()


func _show_entry(entry: Dictionary) -> void:
	if entry.has("vote"):
		_vote.present({
			"library": _picture["library"], "view": _picture["view"], "entry": entry,
			"reason": ActionsWords.reason(_picture, entry),
		})
		_vote.show()
		return
	_roll.present(ActionsWords.panel(_picture, entry))
	_roll.show()
	if _choices.visible:
		_bring_into_sight(_roll)


func _on_panel_command(panel_command: String, args: Array) -> void:
	if panel_command == "commit":
		var choice := "%s:%s" % [_first, _amount] if _id == ActionsWords.INVEST else _first
		command.emit("act", [_id, choice] + args)
		return
	# Back: one choice less.
	_roll.hide()
	if _amounts.visible:
		_amount = ""
		_amounts.unchoose()
	elif _choices.visible:
		_first = ""
		_choices.unchoose()
	else:
		var row := _rows.get_node(_id)
		_open("")
		row.get_node("Press").grab_focus()


## Once the parts have their places, which takes until the next frame.
func _bring_into_sight(part: Control) -> void:
	await get_tree().process_frame
	if part.is_visible_in_tree():
		_body.ensure_control_visible(part)


# --- the result ---

## Where in the log it stands what the last action did. Nothing if the last command was
## of another step.
func _places_of_result() -> Array:
	var entries: Array = _picture["view"]["log"]
	if _picture["page"] == RESULT:
		var from: int = _picture["page_from"]
		return range(from, from + _picture["page_entries"].size())
	return range(_picture["added_from"], entries.size()).filter(func(place: int) -> bool:
			return (entries[place]["step"] == STEP
					and entries[place]["season"] == _picture["view"]["season"]))


func _show_result(done: Dictionary, places: Array) -> void:
	var entries: Array = _picture["view"]["log"]
	_lines.get_node("Ask").hide()
	_lines.get_node("Result").present({
		"library": _picture["library"],
		"log": entries,
		# What these two would say is in the title and the story, and on the next page.
		"places": places.filter(func(place: int) -> bool:
				return entries[place]["kind"] not in ["challenge_done", "ending"]),
		"title": done["title"],
		"text": done["text"],
	})
	_lines.get_node("Result").show()

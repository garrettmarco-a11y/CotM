class_name ApproachList
extends VBoxContainer
## A few ways to do one thing, each as a row with its chance, price and what can follow.
## Pressing a row opens the roll panel under it, and pressing it again closes that. One
## is open at a time. Section 6.5 of hub/specs/play-screen.md.
##
## present(picture) takes:
##   library     a Library
##   approaches  a list. Each is a picture for the roll panel without `library`, as in
##               roll_panel.gd: title, entry, actions, and what else is needed
##   read_only   true if there is nothing to choose now. Then no row can be pressed,
##               and of the reasons only what the player is short of is shown
##
## command: `commit` with [choice, boosts], the choice being that of the entry. Opening
## and closing send nothing. Every present() closes what was open.
##
## `opened` is given the roll panel when it opens, so that a page that scrolls can bring
## it into sight.

signal command(id: String, args: Array)
signal opened(panel: Control)

## Around a row that cannot be pressed.
@export var card_style: StyleBox

var _library: Library
var _approaches: Array = []
var _rows: Array[Control] = []
## The place of the open row, or -1.
var _open := -1

@onready var _panel: RollPanel = $RollPanel


func _ready() -> void:
	_panel.command.connect(_on_panel_command)


func present(picture: Dictionary) -> void:
	_library = picture["library"]
	_approaches = picture["approaches"]
	# Freed later, because the button whose press led here may be among them.
	for row in _rows:
		remove_child(row)
		row.queue_free()
	_rows.clear()
	for place in _approaches.size():
		var row := _row(place, picture.get("read_only", false))
		_rows.append(row)
		add_child(row)
	_show_open(-1)


func _press(place: int) -> void:
	_show_open(-1 if place == _open else place)
	if _open != -1:
		opened.emit(_panel)


func _show_open(place: int) -> void:
	_open = place
	_panel.visible = place != -1
	for i in _rows.size():
		if _rows[i].has_node("Press"):
			_rows[i].get_node("Press").set_pressed_no_signal(i == place)
	if place == -1:
		return
	# From the end, so that the panel itself does not count in the place of the row.
	move_child(_panel, -1)
	move_child(_panel, _rows[place].get_index() + 1)
	_panel.present(_approaches[place].merged({"library": _library}))


func _on_panel_command(id: String, args: Array) -> void:
	if id == "back":
		var row := _rows[_open]
		_show_open(-1)
		row.get_node("Press").grab_focus()
	else:
		command.emit(id, [_approaches[_open]["entry"]["choice"]] + args)


## The button fills the row and lies under the texts, which let every click through.
func _row(place: int, read_only: bool) -> Control:
	var approach: Dictionary = _approaches[place]
	var entry: Dictionary = approach["entry"]
	var row := MarginContainer.new()
	if read_only:
		var card := Panel.new()
		card.add_theme_stylebox_override("panel", card_style)
		row.add_child(card)
	else:
		var button := Button.new()
		button.name = "Press"
		button.toggle_mode = true
		button.accessibility_name = approach["title"]
		button.pressed.connect(_press.bind(place))
		row.add_child(button)

	var inside := MarginContainer.new()
	inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side: String in ["left", "right"]:
		inside.add_theme_constant_override("margin_" + side, 10)
	for side: String in ["top", "bottom"]:
		inside.add_theme_constant_override("margin_" + side, 4)
	row.add_child(inside)
	var lines := VBoxContainer.new()
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_theme_constant_override("separation", 0)
	inside.add_child(lines)

	var variation := &"" if read_only or entry["available"] else &"QuietLabel"
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_theme_constant_override("separation", 12)
	lines.add_child(head)
	head.add_child(_label(approach["title"], variation))
	var chance := _label(RollPanel.chance_text(_library, approach), variation)
	chance.autowrap_mode = TextServer.AUTOWRAP_OFF
	chance.size_flags_horizontal = Control.SIZE_FILL
	head.add_child(chance)
	lines.add_child(_label("Price: %s" % RollPanel.price_text(_library, approach), variation))
	for line: Array in RollPanel.outcome_rows(_library, approach, 0):
		lines.add_child(_label(line[1] if line[0] == "" else "%s: %s" % line, variation))
	var reason := _missing(entry) if read_only else RollPanel.reason_text(_library, approach)
	if reason != "":
		lines.add_child(_label(reason, &"WarningLabel"))
	return row


## What the player is short of, whether or not that is the first reason.
func _missing(entry: Dictionary) -> String:
	if entry.get("missing", {}).is_empty():
		return ""
	return Words.reason(_library, "cannot_pay", "", entry)


static func _label(text: String, variation: StringName) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label

class_name LogPanel
extends PanelContainer
## The public log along the bottom, a line for each entry under the heading of its
## season. Section 8 of hub/specs/play-screen.md.
##
## Larger and Smaller move the upper edge only. For that the upper and the lower edge
## have the same anchor, as in the scene, and the panel is not placed by a container.

## Here because every panel has it. The log asks for nothing.
@warning_ignore("unused_signal")
signal command(id: String, args: Array)

const SMALL := 140.0
const LARGE := 420.0
const LARGER := "Larger"
const SMALLER := "Smaller"
## How far a key scrolls when the lines have the focus.
const KEY_STEPS := {"ui_up": -40, "ui_down": 40, "ui_page_up": -100, "ui_page_down": 100}

## The entries that have a line, and the library their names came from.
var _entries: Array = []
var _library: Library = null
## Whether the newest line is kept in sight while the lines or the panel change size.
var _at_newest := true
var _large := false

@onready var _body: ScrollContainer = $Parts/Body
@onready var _lines: Container = $Parts/Body/Lines
@onready var _bar: VScrollBar = _body.get_v_scroll_bar()


func _ready() -> void:
	$Parts/Resize.pressed.connect(func() -> void: _resize(not _large))
	# Heights are known only after a frame. Then the bar changes, and not before.
	_bar.changed.connect(_follow)
	_bar.value_changed.connect(func(_value: float) -> void:
			_at_newest = _bar.value >= _bar.max_value - _bar.page - 1.0)
	_body.gui_input.connect(_scroll_with_keys)
	_resize(false)


## Adds the lines that are new, or begins again if this is another log.
func present(picture: Dictionary) -> void:
	var library: Library = picture["library"]
	var entries: Array = picture["view"]["log"]
	if library != _library or entries.slice(0, _entries.size()) != _entries:
		_clear()
	_library = library
	if entries.size() == _entries.size():
		return
	for index in range(_entries.size(), entries.size()):
		var season: int = entries[index]["season"]
		if index == 0 or season != entries[index - 1]["season"]:
			_add(LogLines.heading(season), &"QuietLabel")
		_add(LogLines.line(library, entries, index), &"SideLabel")
		_entries.append(entries[index].duplicate(true))
	_at_newest = true
	_follow()


## The size a new game starts with.
func make_small() -> void:
	_resize(false)


func _resize(large: bool) -> void:
	_large = large
	offset_top = offset_bottom - (LARGE if large else SMALL)
	$Parts/Resize.text = SMALLER if large else LARGER


func _follow() -> void:
	if _at_newest:
		_body.scroll_vertical = ceili(_bar.max_value)


## A ScrollContainer can have the focus but does nothing with the keys.
func _scroll_with_keys(event: InputEvent) -> void:
	for action: String in KEY_STEPS:
		if event.is_action_pressed(action, true):
			_body.scroll_vertical += KEY_STEPS[action]
			_body.accept_event()


func _clear() -> void:
	_entries.clear()
	for line in _lines.get_children():
		_lines.remove_child(line)
		line.queue_free()


func _add(text: String, variation: StringName) -> void:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lines.add_child(label)

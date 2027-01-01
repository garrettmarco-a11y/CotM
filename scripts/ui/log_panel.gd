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
## The height of one line of text. Every line has it and nothing stands between them, and
## the body is so many of them high, so that no line is ever shown cut in half.
const ROW := 20
## Above and below the lines. SMALL and LARGE less both are so many rows.
const MARGIN := 10.0
## How far outside the lines the frame for the focus is.
const FRAME := 5.0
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
	# What is left between these two is a whole number of rows, small or large.
	var panel := get_theme_stylebox("panel").duplicate() as StyleBox
	panel.content_margin_top = MARGIN
	panel.content_margin_bottom = MARGIN
	panel.content_margin_left = MARGIN
	add_theme_stylebox_override("panel", panel)
	# The body's own frame would take room from the lines, so the panel draws it around them.
	_body.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_body.focus_entered.connect(queue_redraw)
	_body.focus_exited.connect(queue_redraw)
	_body.resized.connect(queue_redraw)
	$Parts/Resize.pressed.connect(func() -> void: _resize(not _large))
	# Heights are known only after a frame. Then the bar changes, and not before.
	_bar.changed.connect(_follow)
	_bar.value_changed.connect(_scrolled)
	_body.gui_input.connect(_scroll_with_keys)
	_resize(false)


func _draw() -> void:
	if _body.has_focus(true):
		var around := Rect2(_body.global_position - global_position, _body.size).grow(FRAME)
		draw_style_box(get_theme_stylebox("focus", "ScrollContainer"), around)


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


## Stops only where a line begins.
func _scrolled(value: float) -> void:
	_at_newest = value >= _bar.max_value - _bar.page - 1.0
	var row := snappedf(value, ROW)
	# While sizes change the newest line may be off the rows. It is followed, not moved.
	if not _at_newest and not is_equal_approx(row, value):
		_bar.value = row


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
	label.add_theme_font_size_override("font_size", get_theme_font_size("font_size", "SideLabel"))
	label.add_theme_constant_override("line_spacing", 0)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lines.add_child(label)

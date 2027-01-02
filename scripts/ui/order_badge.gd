class_name OrderBadge
extends PanelContainer
## One Order's badge: its emblem on a plate, or its full name if the caller gives one.
## Without the emblem's file the plate has the Order's two letters. Section 3.1 of
## hub/specs/play-screen.md, and section 2 of hub/specs/art-on-screen.md.
##
##     badge.show_order("ars")
##     badge.say_name(library.name_of("ars"), badge)
##
## say_name() is for a badge that stands without its Order's name. While the mouse is
## over `asked`, or `asked` has the focus, a small tag says the name.
##
## The tag and the frame for the focus are `top_level`: no container places them, nothing
## that scrolls cuts them, and they go with the badge when it goes.

## Every badge that can say its name. put_tags_away() goes through it.
const GROUP := "badges_with_a_tag"
## Inside the plate at the left and right: beside an emblem or letters, and beside a name.
const MARGIN := 2
const NAME_MARGIN := 5
## Between the badge and its tag.
const TAG_GAP := 4
## How far the frame for the focus is outside the plate.
const FRAME_OUTSIDE := 3

## The side of the emblem. Read each time an Order is shown.
@export var emblem_size := 16

## What takes the hover and the focus, or null if the badge says no name.
var _asked: Control
var _hovered := false
var _focused := false


func _ready() -> void:
	$Frame.add_theme_stylebox_override("panel", get_theme_stylebox("focus", "Button"))
	_update_tag()


func _notification(what: int) -> void:
	if not is_node_ready():
		return
	# What is hidden or taken away would otherwise come back with its tag.
	if what == NOTIFICATION_EXIT_TREE or (
			what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree()):
		_put_tag_away()


## Only while there is a tag. The badge moves when something scrolls or the window changes.
func _process(_delta: float) -> void:
	_place_tag()


## May be called at any time, also before the badge is in the tree.
func show_order(order: String, full_name: String = "") -> void:
	var style := OrderStyle.of(order)
	var named := full_name != ""
	# The plate is local to the scene, so no other badge changes with it.
	var plate: StyleBoxFlat = get_theme_stylebox("panel")
	plate.bg_color = style["plate"]
	plate.border_color = OrderStyle.EDGE
	plate.content_margin_left = NAME_MARGIN if named else MARGIN
	plate.content_margin_right = plate.content_margin_left
	var emblem: TextureRect = $Emblem
	emblem.texture = null if named else Art.find("orders", order)
	emblem.visible = emblem.texture != null
	emblem.custom_minimum_size = Vector2(emblem_size, emblem_size)
	emblem.modulate = style["ink"]
	var label: Label = $Text
	label.text = full_name if named else style["letters"]
	label.add_theme_color_override("font_color", style["ink"])
	# Not hidden, so that the plate is as high with an emblem as with letters.
	label.self_modulate.a = 0.0 if emblem.visible else 1.0
	if named:
		_ask(null)
	# A container sizes the badge itself. Elsewhere it would stay as wide as the
	# longest name it has shown.
	if is_inside_tree() and not get_parent() is Container:
		reset_size()


## `asked` is the badge itself, which can then have the focus, or the button it stands on.
## May be called again each time the badge is shown.
func say_name(full_name: String, asked: Control) -> void:
	$Tag/Name.text = full_name
	_ask(asked)
	_update_tag()


## Takes away every tag in sight, for a new page or a card. A tag comes back when the
## mouse or the focus comes again.
static func put_tags_away(tree: SceneTree) -> void:
	tree.call_group(GROUP, "_put_tag_away")


func _ask(asked: Control) -> void:
	if asked == _asked:
		return
	if _asked != null:
		_asked.mouse_entered.disconnect(_on_hover)
		_asked.mouse_exited.disconnect(_on_hover)
		_asked.focus_entered.disconnect(_on_focus)
		_asked.focus_exited.disconnect(_on_focus)
		remove_from_group(GROUP)
	_asked = asked
	if asked != null:
		asked.mouse_entered.connect(_on_hover.bind(true))
		asked.mouse_exited.connect(_on_hover.bind(false))
		asked.focus_entered.connect(_on_focus.bind(true))
		asked.focus_exited.connect(_on_focus.bind(false))
		add_to_group(GROUP)
	# Clicks and the wheel go on to what lies behind.
	mouse_filter = MOUSE_FILTER_PASS if asked == self else MOUSE_FILTER_IGNORE
	focus_mode = FOCUS_ALL if asked == self else FOCUS_NONE
	_put_tag_away()


func _on_hover(here: bool) -> void:
	_hovered = here
	_update_tag()


func _on_focus(here: bool) -> void:
	_focused = here
	_update_tag()


func _put_tag_away() -> void:
	_hovered = false
	_focused = false
	_update_tag()


func _update_tag() -> void:
	var wanted := _hovered or _focused
	set_process(wanted)
	if wanted:
		_place_tag()
	else:
		$Tag.hide()
		$Frame.hide()


## Under the badge, or above it if there is no room, and always inside the window.
func _place_tag() -> void:
	var badge := get_global_rect()
	var tag: Control = $Tag
	var frame: Control = $Frame
	tag.visible = _is_in_sight(badge.get_center())
	frame.visible = tag.visible and _asked == self and has_focus(true)
	frame.position = badge.position - Vector2(FRAME_OUTSIDE, FRAME_OUTSIDE)
	frame.size = badge.size + 2 * Vector2(FRAME_OUTSIDE, FRAME_OUTSIDE)
	tag.reset_size()
	var window := get_viewport_rect()
	var place := Vector2(badge.position.x, badge.end.y + TAG_GAP)
	if place.y + tag.size.y > window.end.y:
		place.y = badge.position.y - TAG_GAP - tag.size.y
	place.x = clampf(place.x, window.position.x, maxf(window.position.x, window.end.x - tag.size.x))
	tag.position = place


## Whether nothing that scrolls has cut that point of the badge off.
func _is_in_sight(point: Vector2) -> bool:
	var around := get_parent_control()
	while around != null:
		if around.clip_contents and not around.get_global_rect().has_point(point):
			return false
		around = around.get_parent_control()
	return true

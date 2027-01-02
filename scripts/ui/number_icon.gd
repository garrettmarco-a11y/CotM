class_name NumberIcon
extends TextureRect
## The icon of a number, left of its word. Spec: hub/specs/art-on-screen.md, 3.
##
##     NumberIcon.put($Bar/Now/InfluenceText, "influence")
##
## Call put() on the word's label when the part is ready, and again each time it is
## shown. The first call makes the icon, a child of the label named "NumberIcon", and
## every later call uses that one, so the number of nodes does not change during play.
##
## The label keeps its place in the scene and its text, and makes room with the left
## margin of its "normal" style. If there is no file, the icon is hidden and the label
## is as it was. So put(label, "") takes an icon away for a while.
##
## The icon follows the label's colour and font by itself. It is meant for a label
## whose text is at the left and at the top, as it is unless a scene says otherwise. In
## a label that wraps, it stands beside the first line.

const NODE_NAME := "NumberIcon"
const SIDE := 16
## Between the icon and the word.
const GAP := 4

## The label's style while it makes room, and the one it had of its own before, if any.
var _room: StyleBox
var _before: StyleBox


## `id` is the name of a picture in the folder "icons". Gives the icon.
static func put(label: Label, id: String) -> NumberIcon:
	var icon := label.get_node_or_null(NODE_NAME) as NumberIcon
	if icon == null:
		icon = NumberIcon.new()
		icon.name = NODE_NAME
		label.add_child(icon)
		label.theme_changed.connect(icon._follow)
	icon.texture = Art.find("icons", id)
	icon.visible = icon.texture != null
	icon._make_room()
	icon._follow()
	return icon


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# The files are much larger than the icon, and would be jagged without this.
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	size = Vector2(SIDE, SIDE)


func _make_room() -> void:
	var label: Label = get_parent()
	var style := label.get_theme_stylebox("normal")
	var has_room := _room != null and style == _room
	if visible and not has_room:
		_before = style if label.has_theme_stylebox_override("normal") else null
		_room = style.duplicate()
		_room.content_margin_left = style.get_margin(SIDE_LEFT) + SIDE + GAP
		label.add_theme_stylebox_override("normal", _room)
	elif has_room and not visible:
		_room = null
		if _before != null:
			label.add_theme_stylebox_override("normal", _before)
		else:
			label.remove_theme_stylebox_override("normal")


## Level with the label's first line, and in its colour.
func _follow() -> void:
	var label: Label = get_parent()
	var style := label.get_theme_stylebox("normal")
	var line := label.get_theme_font("font").get_height(label.get_theme_font_size("font_size"))
	position = Vector2(
			style.get_margin(SIDE_LEFT) - SIDE - GAP,
			style.get_margin(SIDE_TOP) + floorf((line - SIDE) / 2))
	modulate = label.get_theme_color("font_color")

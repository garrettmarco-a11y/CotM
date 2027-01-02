class_name Backdrop
extends Node2D
## A picture behind a whole page, and the veils between it and the text. Section 7 of
## hub/specs/art-on-screen.md.
##
## It is the first child of a page that is a PanelContainer, so it is drawn before all
## the page's parts. It is no Control, so the container gives it no place among them.
##
##     @onready var _backdrop: Backdrop = $Backdrop
##
##     func _ready() -> void:
##         _backdrop.add_veil([$Parts/Body/Title, $Parts/Body/NameField], 24)
##         _backdrop.add_veil()                         # or one over the whole picture
##
##     func present(picture: Dictionary) -> void:
##         _backdrop.show_picture("title", "background")
##
## add_veil(parts, larger)     once for each veil, when the page is ready. It lies behind
##                             all of `parts`, `larger` more on every side, and follows them
## show_picture(folder, id)    each time the page is shown. If there is no such picture,
##                             there is no veil either, and the page has its own panel
##
## Every text of the page must lie on a veil or on an opaque box of its own.

const VEIL := Color(OrderStyle.BACKGROUND, 0.86)
const PANEL := "panel"

var _picture := TextureRect.new()
## Each veil to the parts it lies behind. Without any it covers the page.
var _parts: Dictionary[ColorRect, Array] = {}
var _larger: Dictionary[ColorRect, float] = {}

@onready var _page: PanelContainer = get_parent()


func _init() -> void:
	hide()
	_picture.name = "Picture"
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Its own size never counts. It fills the page, and what is too much is cut off.
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(_picture)


func _ready() -> void:
	_follow(_page)


func add_veil(parts: Array[Control] = [], larger := 0.0) -> void:
	var veil := ColorRect.new()
	veil.name = "Veil%d" % (_parts.size() + 1)
	veil.color = VEIL
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)
	_parts[veil] = parts
	_larger[veil] = larger
	# A part also moves when something around it does.
	for part in parts:
		var moving := part
		while moving != _page:
			_follow(moving)
			moving = moving.get_parent_control()


func show_picture(folder: String, id: String) -> void:
	_picture.texture = Art.find(folder, id)
	visible = _picture.texture != null
	if not visible:
		_page.remove_theme_stylebox_override(PANEL)
		return
	if not _page.has_theme_stylebox_override(PANEL):
		_page.add_theme_stylebox_override(PANEL, _only_margins(_page.get_theme_stylebox(PANEL)))
	_place()


## The picture takes the place of the page's panel, and the contents stay where they are.
static func _only_margins(panel: StyleBox) -> StyleBoxEmpty:
	var empty := StyleBoxEmpty.new()
	for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		empty.set_content_margin(side, panel.get_margin(side))
	return empty


func _follow(control: Control) -> void:
	if not control.item_rect_changed.is_connected(_place):
		control.item_rect_changed.connect(_place)


func _place() -> void:
	if not visible:
		return
	var whole := Rect2(Vector2.ZERO, _page.size)
	_put(_picture, whole)
	for veil in _parts:
		var parts := _parts[veil]
		var behind := whole
		if not parts.is_empty():
			behind = _in_page(parts[0])
			for part: Control in parts:
				behind = behind.merge(_in_page(part))
		_put(veil, behind.grow(_larger[veil]))


static func _put(control: Control, rect: Rect2) -> void:
	control.position = rect.position
	control.size = rect.size


## Added up from the positions, which are right even while the containers are at work.
func _in_page(part: Control) -> Rect2:
	var rect := part.get_rect()
	var around := part.get_parent_control()
	while around != _page:
		rect.position += around.position
		around = around.get_parent_control()
	return rect

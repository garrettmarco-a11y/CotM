class_name OriginPage
extends PanelContainer
## The origins as cards, and the way back to the title. Section 5.1 of
## hub/specs/play-screen.md.

signal command(id: String, args: Array)

const TITLE := "Choose your origin"
const CHOOSE := "Choose"
const BACK := "Back"
const NAME_SIZE := 20

@export var card_style: StyleBox


func _ready() -> void:
	$Parts/Foot/Back.pressed.connect(func() -> void: command.emit("back", []))


## Choosing an origin sends `typed_name` of the picture with it, or the default name
## if the picture has none.
func present(picture: Dictionary) -> void:
	$Parts/Title.text = TITLE
	$Parts/Foot/Back.text = BACK
	var cards: Container = $Parts/Body/Cards
	# Not freed at once, because the button that was pressed may be among them.
	for card in cards.get_children():
		cards.remove_child(card)
		card.queue_free()
	var setup: Dictionary = picture["setup"]
	var typed: String = picture.get("typed_name", setup["default_name"])
	for origin: String in setup["origins"]:
		cards.add_child(_card(picture["library"], origin, typed))
	$Parts/Body.scroll_vertical = 0


func _card(library: Library, origin: String, typed: String) -> Control:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", card_style)
	card.size_flags_horizontal = SIZE_EXPAND_FILL
	var parts := VBoxContainer.new()
	parts.add_theme_constant_override("separation", 12)
	card.add_child(parts)
	var title := _text(library.origin_name(origin))
	title.add_theme_font_size_override("font_size", NAME_SIZE)
	parts.add_child(title)
	var summary := _text(library.origin_summary(origin))
	summary.size_flags_vertical = SIZE_EXPAND_FILL
	parts.add_child(summary)
	var choose := Button.new()
	choose.text = CHOOSE
	choose.size_flags_horizontal = SIZE_SHRINK_BEGIN
	choose.add_to_group("forward")
	choose.pressed.connect(func() -> void: command.emit("choose_origin", [typed, origin]))
	parts.add_child(choose)
	return card


static func _text(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	return label

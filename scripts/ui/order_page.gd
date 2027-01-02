class_name OrderPage
extends PanelContainer
## The choice of an Order: a card for each, with its badge, its full name and what it
## gives. Section 5.1 of hub/specs/play-screen.md, and W7 of
## hub/specs/wizard-and-origins.md.

signal command(id: String, args: Array)

const BadgeScene := preload("res://scenes/ui/order_badge.tscn")
const EMBLEM_SIZE := 32
## Wider than the emblem and than any two letters, so that the names begin at one place.
const BADGE_WIDTH := 36
const TITLE := "Choose your Order"
const CHOOSE := "Choose"
const GATHERING := "Gathering %s gives %d more"
const STARTING := "Start with %d more %s"

@export var card_style: StyleBox


func present(picture: Dictionary) -> void:
	$Parts/Title.text = TITLE
	var cards: Container = $Parts/Body/Cards
	# Not freed at once, because the button that was pressed may be among them.
	for card in cards.get_children():
		cards.remove_child(card)
		card.queue_free()
	for order: String in picture["setup"]["orders"]:
		cards.add_child(_card(picture["library"], order))
	$Parts/Body.scroll_vertical = 0


func _card(library: Library, order: String) -> Control:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", card_style)
	var parts := HBoxContainer.new()
	parts.add_theme_constant_override("separation", 12)
	card.add_child(parts)
	var badge: OrderBadge = BadgeScene.instantiate()
	badge.emblem_size = EMBLEM_SIZE
	badge.show_order(order)
	badge.custom_minimum_size.x = BADGE_WIDTH
	parts.add_child(badge)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = SIZE_EXPAND_FILL
	texts.add_child(_text(library.name_of(order)))
	texts.add_child(_text(_gives(library, order)))
	parts.add_child(texts)
	var choose := Button.new()
	choose.text = CHOOSE
	choose.size_flags_vertical = SIZE_SHRINK_CENTER
	choose.add_to_group("forward")
	choose.pressed.connect(func() -> void: command.emit("choose_order", [order]))
	parts.add_child(choose)
	return card


## What the Order gives, in the words of W7. An Order without words is reported.
static func _gives(library: Library, order: String) -> String:
	match order:
		"indago":
			return Words.dice_on(library, "magery", Balance.INDAGO_MAGERY_DICE)
		"ars":
			return GATHERING % [library.name_of("aether"), Balance.ARS_GATHER_AETHER]
		"aedilis":
			return STARTING % [Balance.AEDILIS_APPRENTI, library.name_of("apprenti")]
	push_error("OrderPage: no words for what '%s' gives" % order)
	return ""


static func _text(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

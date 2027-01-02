class_name StancePage
extends PanelContainer
## The page that asks for the next Stance: section 6.8 of hub/specs/play-screen.md, and
## S5 and T1 in hub/specs/season-and-stances.md. What a Stance gives is read from
## Balance, and which can be chosen from the entries of the rules.

signal command(id: String, args: Array)

const CHOOSE_STANCE := "choose_stance"
const FORWARD := "forward"

## Around each Stance.
@export var card_style: StyleBox

@onready var _body: ScrollContainer = $Parts/Body
@onready var _cards: VBoxContainer = $Parts/Body/Content/Cards


func present(picture: Dictionary) -> void:
	WizardPanel.show_warning($Parts/Body/Content/Warning, picture,
			get_theme_font_size("font_size", "Label"))
	for badge: Control in $Parts/Body/Content/Warning.find_children("*", "OrderBadge", true, false):
		badge.focus_entered.connect(_bring_top_into_sight.bind(badge))
	WizardPanel.clear(_cards)
	# An entry's choice is a Stance, or "<stance>:<gift>". One card has all of a Stance.
	var by_stance := {}
	for entry: Dictionary in picture["stances"]:
		var stance: String = entry["choice"].get_slice(":", 0)
		by_stance.get_or_add(stance, []).append(entry)
	for stance: String in by_stance:
		_cards.add_child(_card(picture, stance, by_stance[stance]))
	_body.scroll_vertical = 0


func _card(picture: Dictionary, stance: String, entries: Array) -> Control:
	var library: Library = picture["library"]
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", card_style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	card.add_child(row)

	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_theme_constant_override("separation", 0)
	row.add_child(texts)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 12)
	heading.add_child(_label(Words.stance(stance)))
	if picture["view"]["stance"] == stance:
		heading.add_child(_label("Now", &"WarningLabel"))
	texts.add_child(heading)
	for line in _gives(library, stance):
		texts.add_child(_wrapped(line))

	var buttons := VBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(buttons)
	var reasons: Array[String] = []
	for entry: Dictionary in entries:
		buttons.add_child(_button(library, stance, entry, card))
		if not entry["available"]:
			var reason := Words.reason(library, entry["reason"])
			if reason not in reasons:
				reasons.append(reason)
	for reason in reasons:
		texts.add_child(_wrapped(reason, &"QuietLabel"))
	return card


## What the next season brings with a Stance, every number of it.
static func _gives(library: Library, stance: String) -> Array[String]:
	var given: Dictionary = Balance.STANCES[stance]
	var lines: Array[String] = ["%s, %s" % [
		Words.price(library, {}, given["actions"]),
		Words.effects(library, {"influence": given["influence"], "aether": given["aether"]}),
	]]
	var more: Array[String] = []
	if given["gift"] != 0:
		more.append("%s or %s" % [
			Words.amount(library, "allies", given["gift"]),
			Words.amount(library, "resources", given["gift"])])
	if given["scrutiny"] != 0:
		more.append(Words.amount(library, "scrutiny", given["scrutiny"]))
	for trait_id: String in given["dice"]:
		more.append(Words.dice_on(library, trait_id, given["dice"][trait_id]))
	more.append_array(WizardPanel.purpose_dice(stance))
	if not more.is_empty():
		lines.append(", ".join(more))
	return lines


func _button(library: Library, stance: String, entry: Dictionary, card: Control) -> Button:
	var gift: String = entry["choice"].get_slice(":", 1) if entry["choice"].contains(":") else ""
	var button := Button.new()
	button.text = "Choose"
	if gift != "":
		button.text = "Choose, with %s" % Words.price(library, {gift: Balance.STANCES[stance]["gift"]})
	button.disabled = not entry["available"]
	button.add_to_group(FORWARD)
	button.pressed.connect(func() -> void: command.emit(CHOOSE_STANCE, [stance, gift]))
	button.focus_entered.connect(_bring_into_sight.bind(card))
	return button


## The warning stands at the top.
func _bring_top_into_sight(badge: Control) -> void:
	_body.scroll_vertical = 0
	_body.ensure_control_visible(badge)


## With the first card comes what stands above it, so that the warning can be read
## again with the keyboard alone.
func _bring_into_sight(card: Control) -> void:
	if card.get_index() == 0:
		_body.scroll_vertical = 0
	_body.ensure_control_visible(card)


static func _label(text: String, variation: StringName = &"") -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	return label


static func _wrapped(text: String, variation: StringName = &"") -> Label:
	var label := _label(text, variation)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

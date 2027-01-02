class_name WizardPanel
extends PanelContainer
## The panel on the left: the wizard as the rules have them now. Section 7.1 of
## hub/specs/play-screen.md. Also the one place that makes the warning about Scrutiny
## (V1 in hub/specs/scrutiny-and-tribunals.md), which the Stance page shows too.
## The icons of the numbers: section 3 of hub/specs/art-on-screen.md.

## Every page and panel has it. This one has nothing to ask for.
@warning_ignore("unused_signal")
signal command(id: String, args: Array)

const BadgeScene := preload("res://scenes/ui/order_badge.tscn")

const FURTHER_AGENDA := "further_agenda"
## `view().agenda.next` in words.
const NEXT := {
	"step": "Next: a step",
	"roll": "Next: the last roll",
	"vote": "Next: the vote",
}
## What a foundation counts, for each Agenda. _foundation() fills the tokens.
const FOUNDATIONS := {
	"canto_magica": "{have} of {need} Orders",
	"forbidden_arts": "{have} of {need} {influence} in {arena}",
	"imperium": "{have} of {need} {influence} in one region",
	"grand_councilor": "{have} of {need} {prestige}",
}
## The sides of a tribunal in words, in the order shown.
const SIDES := {
	"for": "To expel you:",
	"against": "Against it:",
	"abstain": "Abstaining:",
}
## How far one press of Up or Down scrolls.
const KEY_SCROLL := 40

@onready var _scroll: ScrollContainer = $Scroll


func _ready() -> void:
	_scroll.get_v_scroll_bar().visibility_changed.connect(_update_focus)
	_scroll.gui_input.connect(_scroll_with_keys)
	# The badges in the warning can have the focus.
	_scroll.follow_focus = true
	_update_focus()
	_put_icons()


func present(picture: Dictionary) -> void:
	var view: Dictionary = picture["view"]
	var library: Library = picture["library"]
	var wizard: Dictionary = view["wizard"]
	_scroll.visible = not wizard.is_empty()
	if wizard.is_empty():
		clear($Scroll/Parts/Watched/Warning)
		return
	_show_wizard(library, wizard)
	_put($Scroll/Parts/LastingText, _lasting_gain(library, view))
	_show_stance(view["stance"])
	$Scroll/Parts/Watched/ScrutinyText.text = "%s %d of %d" % [
			Words.term("scrutiny"), view["scrutiny"]["value"], Balance.SCRUTINY_MAX]
	show_warning($Scroll/Parts/Watched/Warning, picture,
			get_theme_font_size("font_size", "SideLabel"))
	_show_agenda(library, view)
	_put_icons()


# --- the warning, for both scenes ---

## The warning in words, or {} if there is none:
## {text, rule, income, sides, earlier, count}. `sides` is a list of {words, orders},
## and each of `orders` is {order, votes}. The last three are empty unless a tribunal
## is due, and `earlier` also if the player has survived none.
static func warning(picture: Dictionary) -> Dictionary:
	var library: Library = picture["library"]
	var about: Dictionary = picture["view"]["tribunal_warning"]
	var level: String = about["level"]
	if level == "":
		return {}
	var due := level == "due"
	var words := {
		"text": library.tribunal_text("warning_" + level),
		"rule": ("Lose %d before the next Council, or it is a tribunal." % about["to_lose"] if due
				else "At %d the next Council is a tribunal." % Balance.TRIBUNAL_SCRUTINY),
		"income": _income_lowers(library),
		"sides": [],
		"earlier": "",
		"count": "",
	}
	var tribunal: Dictionary = picture["tribunal"]
	if not due or tribunal.is_empty():
		return words
	for side: String in SIDES:
		var orders: Array = tribunal["orders"].filter(
				func(entry: Dictionary) -> bool: return entry["side"] == side)
		words["sides"].append({"words": SIDES[side], "orders": orders})
	if tribunal["survived_votes"] > 0:
		words["earlier"] = "For earlier tribunals: %d to expel you" % tribunal["survived_votes"]
	words["count"] = "Today: %d to %d, you would %s" % [
		tribunal["votes_for"], tribunal["votes_against"],
		"be expelled" if tribunal["expelled"] else "stay"]
	if tribunal["votes_for"] == tribunal["votes_against"]:
		words["count"] += ". A tie does not expel"
	return words


## Fills `box` with the warning and nothing else, and hides it if there is none.
static func show_warning(box: Container, picture: Dictionary, font_size: int) -> void:
	clear(box)
	var words := warning(picture)
	box.visible = not words.is_empty()
	if words.is_empty():
		return
	_add_line(box, words["text"], font_size, &"WarningLabel")
	_add_line(box, words["rule"], font_size)
	_add_line(box, words["income"], font_size)
	for side: Dictionary in words["sides"]:
		box.add_child(_side_row(picture["library"], side, font_size))
	for line: String in [words["earlier"], words["count"]]:
		if line != "":
			_add_line(box, line, font_size)


## The dice of a Stance that belong to no trait: "+2 dice when you Assess".
static func purpose_dice(stance: String) -> Array[String]:
	var lines: Array[String] = []
	var given: Dictionary = Balance.STANCES[stance]
	for purpose: Array in [["scheme_dice", "against schemes"], ["assess_dice", "when you Assess"]]:
		var number: int = given[purpose[0]]
		if number != 0:
			lines.append("%+d %s %s" % [number, "die" if absi(number) == 1 else "dice", purpose[1]])
	return lines


## Takes everything out of `box` at once. What is taken out is freed later, because it
## may be the button whose press led here.
static func clear(box: Container) -> void:
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()


## "Income comes first: Respite takes 1, leading Ithgar takes 1."
static func _income_lowers(library: Library) -> String:
	var parts: Array[String] = []
	for stance: String in Balance.STANCES:
		var change: int = Balance.STANCES[stance]["scrutiny"]
		if change < 0:
			parts.append("%s takes %d" % [Words.stance(stance), -change])
	for arena: String in Balance.ARENA_BENEFITS:
		var change: int = Balance.ARENA_BENEFITS[arena]["income"].get("scrutiny", 0)
		if change < 0:
			parts.append("leading %s takes %d" % [library.in_text(arena), -change])
	return "Income comes first: %s." % ", ".join(parts)


## The badges of one side. An Order with more than one vote has the number behind it.
static func _side_row(library: Library, side: Dictionary, font_size: int) -> Container:
	var row := HFlowContainer.new()
	row.add_child(_label(side["words"], font_size))
	for entry: Dictionary in side["orders"]:
		var badge: OrderBadge = BadgeScene.instantiate()
		badge.show_order(entry["order"])
		badge.say_name(library.name_of(entry["order"]), badge)
		row.add_child(badge)
		if entry["votes"] > 1:
			row.add_child(_label("×%d" % entry["votes"], font_size))
	if side["orders"].is_empty():
		row.add_child(_label("nobody", font_size))
	return row


static func _add_line(box: Container, text: String, font_size: int,
		variation: StringName = &"") -> void:
	var label := _label(text, font_size)
	label.theme_type_variation = variation
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(label)


static func _label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	return label


# --- the parts ---

func _put_icons() -> void:
	for label: Label in $Scroll/Parts/Backgrounds.get_children():
		NumberIcon.put(label, str(label.name))
	NumberIcon.put($Scroll/Parts/Watched/ScrutinyText, "scrutiny")


func _show_wizard(library: Library, wizard: Dictionary) -> void:
	$Scroll/Parts/NameText.text = wizard["name"]
	$Scroll/Parts/Origin/PeopleText.text = library.name_of(wizard["people"])
	var order: String = wizard["order"]
	$Scroll/Parts/Origin/OrderPlate.visible = order != ""
	if order != "":
		$Scroll/Parts/Origin/OrderPlate.show_order(order, library.name_of(order))
	# The labels of traits and Backgrounds have the id as their name.
	for label: Label in $Scroll/Parts/Traits.get_children():
		var id := str(label.name)
		if id.ends_with("_bonus"):
			var bonuses: Array = wizard["modifiers"][id.trim_suffix("_bonus")]
			label.text = ", ".join(bonuses.map(_modifier.bind(library)))
		else:
			label.text = "%s %d" % [library.name_of(id), wizard[id]]
	for label: Label in $Scroll/Parts/Backgrounds.get_children():
		var id := str(label.name)
		label.text = "%s %d" % [library.name_of(id), wizard[id]]
		if id == "apprenti" and wizard["busy"] > 0:
			label.text += ", %d busy" % wizard["busy"]


## "Ordo Indago +1", "Studious +1", "the Koinon +1".
static func _modifier(modifier: Dictionary, library: Library) -> String:
	var source: String = modifier["source"]
	var id := source.get_slice(":", 1)
	var title := Words.stance(id) if source.begins_with("stance:") else library.in_text(id)
	return "%s %+d" % [title, modifier["amount"]]


static func _lasting_gain(library: Library, view: Dictionary) -> String:
	var gain: int = view["challenges"]["aether_income"]
	return "" if gain == 0 else "%s every season" % Words.amount(library, "aether", gain)


func _show_stance(stance: String) -> void:
	# There is none before the first season.
	$Scroll/Parts/Stance.visible = stance != ""
	if stance == "":
		return
	$Scroll/Parts/Stance/StanceText.text = "Stance: %s" % Words.stance(stance)
	_put($Scroll/Parts/Stance/StanceDice, ", ".join(purpose_dice(stance)))


func _show_agenda(library: Library, view: Dictionary) -> void:
	var agenda: Dictionary = view["agenda"]
	var id: String = agenda["id"]
	$Scroll/Parts/Work.visible = id != ""
	if id == "":
		return
	$Scroll/Parts/Work/TitleText.text = "Agenda: %s" % library.agenda_title(id)
	$Scroll/Parts/Work/FoundationText.text = _foundation(library, id, agenda["foundation"])
	$Scroll/Parts/Work/StepsText.text = "Steps %d of %d" % [agenda["steps"], agenda["steps_needed"]]
	$Scroll/Parts/Work/NextText.text = "Completed" if agenda["completed"] else NEXT[agenda["next"]]
	$Scroll/Parts/Work/DoneText.visible = FURTHER_AGENDA in view["done_this_season"]


static func _foundation(library: Library, agenda: String, foundation: Dictionary) -> String:
	var counted: String = FOUNDATIONS[agenda].format({
		"have": foundation["have"],
		"need": foundation["need"],
		"influence": Words.term("influence"),
		"prestige": library.name_of("prestige"),
		"arena": library.in_text(Balance.AGENDAS["forbidden_arts"]["foundation"]["arena"]),
	})
	return "Foundation: %s, %s" % [counted, "in place" if foundation["met"] else "not in place"]


## A label without text takes no room.
static func _put(label: Label, text: String) -> void:
	label.text = text
	label.visible = text != ""


# --- scrolling with the keyboard ---

## Tab stops here only while there is something to scroll.
func _update_focus() -> void:
	var scrolls := _scroll.get_v_scroll_bar().visible
	_scroll.focus_mode = Control.FOCUS_ALL if scrolls else Control.FOCUS_NONE


func _scroll_with_keys(event: InputEvent) -> void:
	for action: String in ["ui_up", "ui_down"]:
		if event.is_action_pressed(action, true):
			_scroll.scroll_vertical += KEY_SCROLL if action == "ui_down" else -KEY_SCROLL
			_scroll.accept_event()

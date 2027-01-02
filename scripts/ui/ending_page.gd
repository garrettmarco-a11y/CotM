class_name EndingPage
extends PanelContainer
## The last page: how the game ended, and what became of the wizard and of each
## rival. Section 9.1 of hub/specs/play-screen.md.
##
## present(picture) takes `library` and `view`, as it is once the game is over.
##
## command: `start_over` with [], and `quit` with [].

signal command(id: String, args: Array)

const START_OVER := "Start over"
const QUIT := "Quit"
const PARAGRAPH_BREAK := "\n\n"
## The ending, and the log entry, of an Agenda the player completed.
const COMPLETED_ENDING := "agenda_completed"

const REGION := "It is %s."
## Name, Order and season, then the Agenda and how far it got.
const WIZARD := "%s of %s, in season %d. %s, %s."
const TURNED_DOWN := "You turned down %s."
## An Agenda, its kind, and how far it got.
const RIVAL_AGENDA := "%s (%s), %s"
const WAS_TURNED_DOWN := ", the one you turned down"
const COMPLETED := "completed"
const ALL_STEPS := "all steps done, and not completed"
const SOME_STEPS := "%d of %d steps"
const PLAN := "%d of %d"

@onready var _body: ScrollContainer = $Parts/Body
@onready var _lines: Node = $Parts/Body/Lines


func _ready() -> void:
	EventPage.scroll_with_keys(_body)
	$Parts/Foot/StartOver.text = START_OVER
	$Parts/Foot/Quit.text = QUIT
	$Parts/Foot/StartOver.pressed.connect(func() -> void: command.emit("start_over", []))
	$Parts/Foot/Quit.pressed.connect(func() -> void: command.emit("quit", []))


func present(picture: Dictionary) -> void:
	var library: Library = picture["library"]
	var view: Dictionary = picture["view"]
	var ending: String = view["ending"]
	var agenda: Dictionary = view["agenda"]
	var turned_down := _turned_down(agenda)

	_lines.get_node("Picture").show_story("endings", ending)
	_lines.get_node("Title").text = library.ending_title(ending)
	var won := ending == COMPLETED_ENDING
	_put(_lines.get_node("Completed"),
			library.agenda_completed(agenda["id"], "player") if won else "")
	var region := _region(view["log"]) if won else ""
	_put(_lines.get_node("Region"), "" if region == "" else REGION % library.in_text(region))
	_lines.get_node("Text").text = PARAGRAPH_BREAK.join(library.ending_text(ending))

	var wizard: Dictionary = view["wizard"]
	_lines.get_node("You").text = WIZARD % [
			wizard["name"], library.name_of(wizard["order"]), view["ending_season"],
			library.agenda_title(agenda["id"]), _progress(agenda)]
	_lines.get_node("TurnedDown").text = TURNED_DOWN % library.agenda_title(turned_down)

	var blocks := _lines.get_node("Colleagues").get_children()
	for place in blocks.size():
		_show_rival(blocks[place], library, view["rivals"][place], turned_down)
	_body.scroll_vertical = 0


static func _show_rival(block: Node, library: Library, rival: Dictionary,
		turned_down: String) -> void:
	var id: String = rival["id"]
	# A rival's id is also that of their Order.
	var badge: OrderBadge = block.get_node("Head/Badge")
	badge.show_order(id)
	badge.say_name(library.name_of(id), badge)
	block.get_node("Head/Name").text = library.rival_name(id)
	var line := RIVAL_AGENDA % [
			library.agenda_title(rival["agenda"]), Words.agenda_kind(rival["agenda_kind"]),
			COMPLETED if rival["finished"] else PLAN % [rival["plan"], Balance.PLAN_GOAL]]
	if rival["agenda"] == turned_down:
		line += WAS_TURNED_DOWN
	block.get_node("Work").text = line
	block.get_node("Text").text = library.rival_ending(id, rival["finished"])


static func _turned_down(agenda: Dictionary) -> String:
	for id: String in agenda["offered"]:
		if id != agenda["id"]:
			return id
	return ""


static func _progress(agenda: Dictionary) -> String:
	if agenda["completed"]:
		return COMPLETED
	if agenda["steps"] >= agenda["steps_needed"]:
		return ALL_STEPS
	return SOME_STEPS % [agenda["steps"], agenda["steps_needed"]]


## The region the rules say was gained, or "" for an Agenda that gains none.
static func _region(entries: Array) -> String:
	for entry: Dictionary in entries:
		if entry["kind"] == COMPLETED_ENDING:
			return entry["region"]
	return ""


## A label without text takes no room.
static func _put(label: Label, text: String) -> void:
	label.text = text
	label.visible = text != ""

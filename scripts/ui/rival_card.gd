class_name RivalCard
extends PanelContainer
## One rival, what is known of them and what they were seen to do. Section 7.3 of
## hub/specs/play-screen.md. `card` in the picture is the rival's id.
##
## Everything about the rival is as `view` gives it. What is hidden there is not
## worked out here, also when only one Agenda is left possible.
##
## The portrait is beside the body and not in it, so it stays while the text scrolls.
## Without a portrait the text has the whole width. Sections 3 and 6.3 of
## hub/specs/art-on-screen.md.

signal command(id: String, args: Array)

const PEOPLE_AND_HOME := "%s, of %s"
const SAYS := "\"%s\""
const REGARD := "%d, from %d to %d"
const INFLUENCE := "%d in %s"
const NO_INFLUENCE := "None"
const SCHEMES := ("Likes you least. As things stand they will scheme against you"
		+ " at the end of this season.")
const PLAN_RULE := ("Each season they may come one step nearer to what they want."
		+ " It takes them %d.")

const KNOW_NOTHING := "You do not know what they want."
const KNOW_KIND := "What they want is %s."
const KNOW_AGENDA := "They are working on %s."
const KNOW_FINISHED := "They have finished %s. They have %d votes."
const OVER_COMPLETED := "%s, completed."
const OVER_UNFINISHED := "%s, %d of %d."

## How far a key scrolls when the body has the focus.
const KEY_STEPS := {"ui_up": -40, "ui_down": 40, "ui_page_up": -360, "ui_page_down": 360}

## Between the portrait and the text.
const PORTRAIT_GAP := 12
## Each number with an icon, by the label of its word.
const ICONS := {"RegardName": "regard", "EvidenceName": "evidence", "InfluenceName": "influence"}

const SEEN := "Season %d: %d %s into %s"
const SEEN_NOTHING := "Nothing yet."

var _shown := ""

@onready var _parts: Container = $Parts
@onready var _portrait: TextureRect = $Parts/Portrait
@onready var _body: ScrollContainer = $Parts/Body
@onready var _lines: Node = $Parts/Body/Lines


func _ready() -> void:
	$Parts/Head/Close.pressed.connect(_close)
	_body.gui_input.connect(_scroll_with_keys)
	_parts.sort_children.connect(_put_body_beside_portrait)
	_show_icons()


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func present(picture: Dictionary) -> void:
	var library: Library = picture["library"]
	var view: Dictionary = picture["view"]
	var id: String = picture["card"]
	var rival: Dictionary = {}
	for entry: Dictionary in view["rivals"]:
		if entry["id"] == id:
			rival = entry

	_portrait.texture = Art.rival(id, rival["band"])
	_portrait.visible = _portrait.texture != null
	# A rival's id is also that of their Order.
	$Parts/Head/Badge.show_order(id)
	$Parts/Head/Badge.say_name(library.name_of(id), $Parts/Head/Badge)
	$Parts/Head/Name.text = library.rival_name(id)
	var home := library.rival_home(id)
	var people := library.rival_people(id)
	_lines.get_node("Origin/People").text = (
			people if home == "" else PEOPLE_AND_HOME % [people, home])
	_lines.get_node("Origin/Order").show_order(id, library.name_of(id))
	_lines.get_node("Description").text = library.rival_description(id)
	_lines.get_node("Says").text = SAYS % library.rival_line(id, rival["band"], rival["line"])

	var numbers := _lines.get_node("Numbers")
	numbers.get_node("RegardName").text = Words.term("regard")
	numbers.get_node("Regard").text = REGARD % [
			rival["regard"], Balance.REGARD_MIN, Balance.REGARD_MAX]
	numbers.get_node("EvidenceName").text = Words.term("evidence")
	numbers.get_node("Evidence").text = str(rival["evidence"])
	numbers.get_node("Votes").text = str(rival["votes"])
	numbers.get_node("InfluenceName").text = Words.term("influence")
	numbers.get_node("Influence").text = _influence(library, view["arenas"]["influence"], id)

	_show_icons()

	_lines.get_node("Schemes").text = SCHEMES
	_lines.get_node("Schemes").visible = view["schemer"] == id
	_lines.get_node("Known").text = _known(library, rival)
	# What the Agenda is, told of a rival, goes with "They are working on", and with nothing else.
	var working: bool = rival["agenda"] != "" and not rival["finished"] and not rival.has("plan")
	_lines.get_node("AgendaText").text = (
			library.agenda_rival_text(rival["agenda"]) if working else "")
	_lines.get_node("AgendaText").visible = working
	_lines.get_node("PlanRule").text = PLAN_RULE % Balance.PLAN_GOAL
	_lines.get_node("PlanRule").visible = not rival["finished"]
	_lines.get_node("Seen").text = _seen(library, view["log"], id)

	if id != _shown:
		_body.scroll_vertical = 0
	_shown = id


## The parts stand one under the other. The body then moves up, beside the portrait, and
## reaches from there to the corner of the card.
func _put_body_beside_portrait() -> void:
	if not _portrait.visible:
		return
	_body.position = _portrait.position + Vector2(_portrait.size.x + PORTRAIT_GAP, 0)
	_body.size = _parts.size - _body.position


func _show_icons() -> void:
	for word: String in ICONS:
		NumberIcon.put(_lines.get_node("Numbers/" + word), ICONS[word])


func _close() -> void:
	command.emit("close_card", [])


## A ScrollContainer can have the focus but does nothing with the keys.
func _scroll_with_keys(event: InputEvent) -> void:
	for action: String in KEY_STEPS:
		if event.is_action_pressed(action, true):
			_body.scroll_vertical += KEY_STEPS[action]
			_body.accept_event()


static func _influence(library: Library, influence: Dictionary, rival: String) -> String:
	var parts: Array[String] = []
	for arena in Balance.ARENAS:
		if influence[arena][rival] != 0:
			parts.append(INFLUENCE % [influence[arena][rival], library.in_text(arena)])
	return NO_INFLUENCE if parts.is_empty() else ", ".join(parts)


## `plan` is there only when the game is over.
static func _known(library: Library, rival: Dictionary) -> String:
	if rival["agenda"] == "":
		if rival["agenda_kind"] == "":
			return KNOW_NOTHING
		return KNOW_KIND % Words.agenda_kind(rival["agenda_kind"])
	var title := library.agenda_title(rival["agenda"])
	if rival.has("plan"):
		if rival["finished"]:
			return OVER_COMPLETED % title
		return OVER_UNFINISHED % [title, rival["plan"], Balance.PLAN_GOAL]
	if rival["finished"]:
		return KNOW_FINISHED % [title, rival["votes"]]
	return KNOW_AGENDA % title


## The rival's own investments, one line for each. What a motion gave them is not among
## them.
static func _seen(library: Library, entries: Array, rival: String) -> String:
	var lines: Array[String] = []
	for entry: Dictionary in entries:
		if (entry["kind"] == "change" and entry["who"] == rival
				and entry["what"] == "influence" and entry["why"] == "rival:" + rival):
			lines.append(SEEN % [entry["season"], entry["due"], Words.term("influence"),
					library.in_text(entry["where"])])
	return SEEN_NOTHING if lines.is_empty() else "\n".join(lines)

class_name EventPage
extends PanelContainer
## The event that waits for an answer, `event`, and what came of it, `event_result`.
## Section 6.5 of hub/specs/play-screen.md, and H10 of hub/specs/challenges.md. Its
## static functions show an opportunity the same way.
##
## present(picture) takes `library` and `page`, and
##   for `event`         `event`
##   for `event_result`  `view` with the public log, `page_entries`, `page_from`, which
##                       is the place in the log of the first of them, and `ends_next`
##
## command: `answer_event` with [choice, boosts], `decline_event` with [], and
## `next_page` with [].

signal command(id: String, args: Array)

const CONTINUE := "Continue"
const TO_THE_END := "See how it ends"
## How far one press of Up or Down scrolls.
const KEY_SCROLL := 40

@onready var _body: ScrollContainer = $Parts/Body
@onready var _approaches: ApproachList = $Parts/Body/Lines/Approaches


func _ready() -> void:
	scroll_with_keys(_body)
	_approaches.command.connect(func(_id: String, args: Array) -> void:
			command.emit("answer_event", args))
	_approaches.opened.connect(_bring_into_sight)
	$Parts/Foot/Decline.pressed.connect(func() -> void: command.emit("decline_event", []))
	$Parts/Foot/Continue.pressed.connect(func() -> void: command.emit("next_page", []))


func present(picture: Dictionary) -> void:
	var library: Library = picture["library"]
	var over: bool = picture["page"] == "event_result"
	for part: Control in [$Parts/Body/Lines/About, _approaches, $Parts/Foot/Decline]:
		part.visible = not over
	for part: Control in [$Parts/Body/Lines/Result, $Parts/Foot/Continue]:
		part.visible = over
	if over:
		_show_result(library, picture)
	else:
		var event: Dictionary = picture["event"]
		_head(library, event["id"])
		describe($Parts/Body/Lines/About, library, event)
		_approaches.present({"library": library, "approaches": approaches(library, event)})
	_body.scroll_vertical = 0


## The picture and the title, which the result has in common with its event.
func _head(library: Library, challenge: String) -> void:
	$Parts/Body/Lines/Picture.show_story("challenges", challenge)
	$Parts/Body/Lines/Title.text = library.challenge_title(challenge)


func _show_result(library: Library, picture: Dictionary) -> void:
	$Parts/Foot/Continue.text = continue_text(picture)
	var places: Array[int] = []
	var title := ""
	var text := ""
	for i: int in picture["page_entries"].size():
		var entry: Dictionary = picture["page_entries"][i]
		# What it would say is in the titles, the count and the story.
		if entry["kind"] == "challenge_done":
			_head(library, entry["challenge"])
			title = library.approach_label(entry["challenge"], entry["approach"])
			text = library.approach_result(entry["challenge"], entry["approach"], entry["success"])
		else:
			places.append(picture["page_from"] + i)
	$Parts/Body/Lines/Result.present({
		"library": library, "log": picture["view"]["log"], "places": places,
		"title": title, "text": text,
	})


## Once the row and the panel have their places, which takes until the next frame.
func _bring_into_sight(panel: Control) -> void:
	get_tree().process_frame.connect(
			_body.ensure_control_visible.bind(panel), CONNECT_ONE_SHOT)


# --- for every page about a challenge ---

## Where it takes place, who it is about, and its text. `about` has a label for each.
static func describe(about: Node, library: Library, challenge: Dictionary) -> void:
	about.get_node("Where").text = "Where: %s" % library.name_of(challenge["place"])
	var rival: String = challenge["rival"]
	about.get_node("Who").visible = rival != ""
	about.get_node("Who").text = "" if rival == "" else "Who: %s" % library.rival_name(rival)
	about.get_node("Text").text = library.challenge_text(challenge["id"])


## The `approaches` for an ApproachList, of an event or an opportunity as the rules give it.
static func approaches(library: Library, challenge: Dictionary) -> Array[Dictionary]:
	var event: bool = challenge["kind"] == "event"
	var list: Array[Dictionary] = []
	for entry: Dictionary in challenge["entries"]:
		# An event has one more entry, to decline it.
		if entry["choice"] != "":
			list.append({
				"title": library.approach_label(challenge["id"], list.size()),
				"entry": entry,
				"actions": Balance.EVENT_ACTION_COST if event else Balance.ACTION_COST,
			})
	return list


static func continue_text(picture: Dictionary) -> String:
	return TO_THE_END if picture["ends_next"] else CONTINUE


## Lets Tab stop at `body` while there is something to scroll, and Up and Down scroll it.
static func scroll_with_keys(body: ScrollContainer) -> void:
	var bar := body.get_v_scroll_bar()
	var update := func() -> void:
		body.focus_mode = Control.FOCUS_ALL if bar.visible else Control.FOCUS_NONE
	bar.visibility_changed.connect(update)
	update.call()
	body.gui_input.connect(func(event: InputEvent) -> void:
		for action: String in ["ui_up", "ui_down"]:
			if event.is_action_pressed(action, true):
				body.scroll_vertical += KEY_SCROLL if action == "ui_down" else -KEY_SCROLL
				body.accept_event())

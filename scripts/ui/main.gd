class_name Main
extends Control
## The frame: it places the parts, shows the page that is due, and passes what the pages
## ask for to the session. Section 2 of hub/specs/play-screen.md.
##
## Every page and every panel has present(picture) and command(id, args). This scene
## knows nothing else about them, except which page belongs where.

const SMALLEST_WINDOW := Vector2i(1024, 576)
const PAGE_PATH := "res://scenes/ui/%s_page.tscn"
const CARD_PATH := "res://scenes/ui/rival_card.tscn"

const TOP := 36.0
const TABLE := 52.0
const LEFT := 270.0
const RIGHT := 350.0
const BOTTOM := 140.0

## A page to the scene that shows it. Each is found by its path.
const SCENE_OF := {
	"fault": "fault",
	"title": "title",
	"origin": "origin",
	"scene": "scene",
	"order": "order",
	"agenda": "agenda",
	"income": "income",
	"council": "council",
	"council_result": "council",
	"tribunal": "tribunal",
	"tribunal_result": "tribunal",
	"event": "event",
	"event_result": "event",
	"opportunity": "opportunity",
	"delegate": "delegate",
	"actions": "actions",
	"action_result": "actions",
	"stance": "stance",
	"rivals": "rivals",
	"ending": "ending",
}
## Before there is a wizard to show. These have the whole width.
const WITHOUT_WIZARD: Array[String] = ["fault", "title", "origin"]
## These show a larger table of their own.
const WITH_TABLE: Array[String] = ["council", "council_result", "tribunal", "tribunal_result"]
## Pages that only tell. The focus goes to what moves them on, and on every other page
## to the first thing that can have it.
const READING: Array[String] = [
	"income", "council_result", "tribunal_result", "event_result", "opportunity",
	"action_result", "rivals",
]
const FORWARD := "forward"

## Made when the scene becomes ready, unless a test has put one here before.
var session: Session

var _pages: Dictionary = {}
var _card: RivalCard
## The rival whose card is open, or "".
var _card_of := ""
## What had the focus before the card was opened.
var _focus_before: Control
## What the page being shown is about.
var _subject: Array = []
## Whether that has changed since the focus was last seen to.
var _page_is_new := false

@onready var _top_bar: TopBar = $TopBar
@onready var _seats: Seats = $Seats
@onready var _place: Control = $Page
@onready var _card_place: Control = $Card
@onready var _wizard: WizardPanel = $WizardPanel
@onready var _arenas: ArenasPanel = $ArenasPanel
@onready var _log: LogPanel = $LogPanel


func _ready() -> void:
	get_window().min_size = SMALLEST_WINDOW
	if session == null:
		session = Session.new(Session.seed_in(OS.get_cmdline_user_args()))
	for panel: Control in [_top_bar, _seats, _wizard, _arenas, _log]:
		panel.connect("command", handle)
	_make_pages()
	show_page()


## Does what a page or a panel asks for.
func handle(id: String, args: Array) -> void:
	match id:
		"open_card":
			_open_card(args[0])
			return
		"close_card":
			_close_card()
			return
		"quit":
			get_tree().quit()
			return
		"begin":
			session.begin(args[0])
		"back":
			session.back()
		"next_page":
			session.next_page()
		"start_over":
			session.start_over()
			_close_card()
			_log.make_small()
			_make_pages()
		_:
			if session.send(id, args):
				_close_card()
	show_page()


## Shows the page that is due, and everything around it as it is now.
func show_page() -> void:
	var picture := session.picture()
	var page: String = picture["page"]
	var in_season := page == Pages.ENDING or Pages.STEP_OF.has(page)
	_wizard.visible = page not in WITHOUT_WIZARD
	_arenas.visible = in_season
	_log.visible = in_season
	_seats.visible = in_season and page not in WITH_TABLE
	_wizard.offset_bottom = -BOTTOM if in_season else 0.0
	_place.offset_left = LEFT if _wizard.visible else 0.0
	_place.offset_right = -RIGHT if _wizard.visible else 0.0
	_place.offset_top = TOP + TABLE if _seats.visible else TOP
	_place.offset_bottom = -BOTTOM if in_season else 0.0

	_top_bar.present(picture)
	# Without a library the data has faults, and there is nothing to show beside them.
	if picture.has("library"):
		for panel: Control in [_wizard, _arenas, _seats, _log]:
			panel.call("present", picture)
	var shown: Control = _pages.get(SCENE_OF[page])
	for other: Control in _pages.values():
		other.visible = other == shown
	if shown != null:
		shown.call("present", picture)
	if _card_of != "":
		_card.present(picture.merged({"card": _card_of}))

	# The scenes of an origin are one page, and so is the closing text of each.
	var subject := [page, picture["page_season"], picture["setup"].get("scene", ""),
			picture["setup"].get("step", "")]
	if subject != _subject:
		_page_is_new = true
		OrderBadge.put_tags_away(get_tree())
	_subject = subject
	# What can have the focus is known once everything has its size, at the next frame.
	if not get_tree().process_frame.is_connected(_move_focus):
		get_tree().process_frame.connect(_move_focus, CONNECT_ONE_SHOT)


## All pages, as if none had ever been shown. Those there were are freed later, because
## the button that was pressed may be in one of them.
func _make_pages() -> void:
	for place: Control in [_place, _card_place]:
		for old in place.get_children():
			place.remove_child(old)
			old.queue_free()
	_pages.clear()
	_subject = []
	for id: String in SCENE_OF.values():
		if _pages.has(id):
			continue
		var path := PAGE_PATH % id
		# This one is built by an order of its own. Until it is there its place is empty.
		if id == "actions" and not ResourceLoader.exists(path):
			continue
		_pages[id] = _put(path, _place)
	_card = _put(CARD_PATH, _card_place)


func _put(path: String, place: Control) -> Control:
	var part: Control = load(path).instantiate()
	part.hide()
	part.connect("command", handle)
	place.add_child(part)
	part.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	return part


# --- a rival's card ---

## The card lies over the page, which is not presented again and stays as it is.
func _open_card(rival: String) -> void:
	OrderBadge.put_tags_away(get_tree())
	_card_of = rival
	_focus_before = get_viewport().gui_get_focus_owner()
	_card.present(session.picture().merged({"card": rival}))
	_card.show()
	# What lies under the card cannot be seen, so the keyboard does not lead there.
	for part: Control in [_place, _seats]:
		part.focus_behavior_recursive = FOCUS_BEHAVIOR_DISABLED
	_focus_first(_card)


func _close_card() -> void:
	if _card_of == "":
		return
	_card_of = ""
	_card.hide()
	OrderBadge.put_tags_away(get_tree())
	for part: Control in [_place, _seats]:
		part.focus_behavior_recursive = FOCUS_BEHAVIOR_INHERITED
	if is_instance_valid(_focus_before) and _focus_before.is_visible_in_tree():
		_focus_before.grab_focus()
	_focus_before = null


# --- the focus ---

## Puts the focus into the page if the page is a new one, or if what had the focus is
## gone, so that the keyboard alone is enough.
func _move_focus() -> void:
	var changed := _page_is_new
	_page_is_new = false
	var shown: Control = _pages.get(SCENE_OF[_subject[0]])
	if shown == null or _card_of != "":
		return
	var focused := get_viewport().gui_get_focus_owner()
	if focused != null and (not changed
			or shown.is_ancestor_of(focused) and not focused is OrderBadge):
		return
	if _subject[0] in READING or _subject[3] == ScenePage.AFTER:
		for button: Control in shown.find_children("*", "Button", true, false):
			if button.is_in_group(FORWARD) and button.is_visible_in_tree():
				button.grab_focus()
				return
	_focus_first(shown)


## Passes badges over: they can have the focus, but only say a name.
static func _focus_first(part: Control) -> void:
	for control: Control in part.find_children("*", "Control", true, false):
		if (control.get_focus_mode_with_override() == FOCUS_ALL and control.is_visible_in_tree()
				and not (control is BaseButton and control.disabled)
				and not control is OrderBadge):
			control.grab_focus()
			return

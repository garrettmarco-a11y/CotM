extends RefCounted
## The Stance page alone: 6.8 and E16 of hub/specs/play-screen.md, with T1 and S5 of
## hub/specs/season-and-stances.md.

const PageScene := preload("res://scenes/ui/stance_page.tscn")
const PanelScene := preload("res://scenes/ui/wizard_panel.tscn")
const Alone := preload("res://tests/test_ui_agenda_page.gd")
const Shared := preload("res://tests/test_ui_wizard_panel.gd")
const WINDOW := Vector2i(1280, 720)
## The page's part of the centre, by 2.2.
const SIZE := Vector2(660, 492)
const TITLE := "How will you spend next season?"
const CHOICES: Array[String] = [
	"respite:allies", "respite:resources", "studious", "guarded", "wary", "aggressive",
]
## Every number of T1, in words.
const CARDS := [
	["Respite", "2 actions, +2 unused Influence, +2 Æther",
			"+1 Ally or +1 Resource, -1 Scrutiny",
			"Choose, with 1 Ally", "Choose, with 1 Resource"],
	["Studious", "3 actions, +2 unused Influence, +3 Æther",
			"+1 die on Magery, -1 die on Charisma", "Choose"],
	["Guarded", "3 actions, +3 unused Influence, +1 Æther",
			"-1 die on Potence, -1 die on Magery, +2 dice against schemes", "Choose"],
	["Wary", "3 actions, +3 unused Influence, +1 Æther", "+2 dice when you Assess", "Choose"],
	["Aggressive", "4 actions, +2 unused Influence, +1 Æther",
			"+1 die on Potence, -1 die on Charisma", "Choose"],
]
const COMMANDS := [
	["respite", "allies"], ["respite", "resources"], ["studious", ""], ["guarded", ""],
	["wary", ""], ["aggressive", ""],
]

var _sent: Array = []
var _window_before: Vector2i


func test_e16_the_cards() -> String:
	var page := await _open(_picture({}))
	var problem := ""
	for i in CARDS.size():
		var in_force: String = CARDS[i][0]
		page.present(_picture({"stance": in_force.to_lower()}))
		var want := [TITLE]
		for card: Array in CARDS:
			want.append(card[0])
			if card[0] == in_force:
				want.append("Now")
			want.append_array(card.slice(1))
		var got := Shared.texts_of(page)
		if got != want:
			problem = "in %s: expected %s, got %s" % [in_force, want, got]
	_close(page)
	return problem


func test_the_warning_is_that_of_the_panel() -> String:
	var page := await _open(_picture({}))
	var panel: WizardPanel = PanelScene.instantiate()
	Shared.root().add_child(panel)
	var problem := ""
	for changes: Dictionary in [{"scrutiny": 3}, {"scrutiny": 4}, {"scrutiny": 5},
			{"scrutiny": 6, "survived": 2, "finished": [true, false, true]},
			{"scrutiny": 5, "indago": [2, 0, 0, 0]}]:
		var shown := _picture(changes)
		page.present(shown)
		panel.present(shown)
		var here := Shared.texts_of(page.get_node("Parts/Body/Content/Warning"))
		var there := Shared.texts_of(panel.get_node("Scroll/Parts/Watched/Warning"))
		if here != there or here.is_empty() != (changes["scrutiny"] == 3):
			problem = "%s: the page has %s, the panel %s" % [changes, here, there]
	_close(page)
	panel.free()
	return problem


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var first := _picture({"scrutiny": 6, "stance": "guarded"})
	var second := _picture({"scrutiny": 2, "stance": "aggressive"})
	var page := await _open(first)
	var once := Shared.texts_of(page)
	page.present(first)
	var twice := Shared.texts_of(page)
	page.present(second)
	var got := Shared.texts_of(page)
	_close(page)
	var fresh := await _open(second)
	var want := Shared.texts_of(fresh)
	_close(fresh)
	if once != twice:
		return "the same picture gave %s, then %s" % [once, twice]
	return "" if got == want else "expected %s, got %s" % [want, got]


## With the longest warning, and without one.
func test_every_button_can_be_seen_and_clicked_once() -> String:
	var problem := ""
	for scrutiny: int in [2, 6]:
		for i in COMMANDS.size():
			var page := await _open(_longest(scrutiny))
			var button := _buttons(page)[i]
			var body: ScrollContainer = page.get_node("Parts/Body")
			body.ensure_control_visible(button)
			await Shared.frames(1)
			if not body.get_global_rect().encloses(button.get_global_rect()):
				problem = "'%s' of %s cannot be seen" % [button.text, COMMANDS[i]]
			await _click(button)
			if _sent != [["choose_stance", COMMANDS[i]]]:
				problem = "a click for %s sent %s" % [COMMANDS[i], _sent]
			_close(page)
	return problem


func test_nothing_is_wider_than_the_page() -> String:
	var problem := ""
	for shown: Dictionary in [_longest(2), _longest(6), _unavailable()]:
		var page := await _open(shown)
		var body: ScrollContainer = page.get_node("Parts/Body")
		if page.size != SIZE:
			problem = "the page is %s" % page.size
		elif body.get_h_scroll_bar().visible or Shared.too_wide(page) != "":
			problem = "too wide: %s" % Shared.too_wide(page)
		elif Shared.too_wide(body) != "":
			problem = Shared.too_wide(body)
		_close(page)
	return problem


## Tab brings each button into sight, and the warning again after the last one.
func test_tab_reaches_every_button() -> String:
	var page := await _open(_longest(6))
	var body: ScrollContainer = page.get_node("Parts/Body")
	var problem := ""
	# The badges of the warning come first.
	var badges := Alone.badges(page)
	for badge: Control in badges:
		await Shared.press(KEY_TAB)
		if Shared.root().gui_get_focus_owner() != badge:
			problem = "Tab goes to %s, not to a badge" % Shared.root().gui_get_focus_owner()
	for button in _buttons(page):
		await Shared.press(KEY_TAB)
		await Shared.frames(1)
		if Shared.root().gui_get_focus_owner() != button:
			problem = "Tab goes to %s" % Shared.root().gui_get_focus_owner()
		elif not body.get_global_rect().encloses(button.get_global_rect()):
			problem = "'%s' has the focus out of sight" % button.text
	if body.scroll_vertical == 0:
		problem = "the page did not scroll"
	await Shared.press(KEY_TAB)
	if body.scroll_vertical != 0:
		problem = "the warning stays out of sight, at %d" % body.scroll_vertical
	for badge: Control in badges:
		await Shared.press(KEY_TAB)
	await Shared.press(KEY_ENTER)
	_close(page)
	if problem != "":
		return problem
	return "" if _sent == [["choose_stance", COMMANDS[0]]] else "Enter sent %s" % [_sent]


func test_the_ways_forward() -> String:
	var page := await _open(_picture({}))
	var problem := "" if _buttons(page).size() == CHOICES.size() else "not six buttons"
	for button in _buttons(page):
		if not button.is_in_group("forward") or button.disabled:
			problem = "'%s' is no way forward" % button.text
	_close(page)
	return problem


func test_an_unavailable_stance_has_its_reason() -> String:
	var page := await _open(_unavailable())
	var texts := Shared.texts_of(page)
	var problem := ""
	if texts.count("The game is over.") != CARDS.size():
		problem = "the reasons are %s" % [texts]
	for button in _buttons(page):
		await _click(button)
		if not button.disabled:
			problem = "'%s' is enabled" % button.text
	_close(page)
	return problem if problem != "" or _sent == [] else "it sent %s" % [_sent]


# --- helpers ---

## T at `stance`, with six entries made by hand.
static func _picture(changes: Dictionary, reason: String = "") -> Dictionary:
	var all: Dictionary = {"step": "stance", "scrutiny": 2}
	all.merge(changes, true)
	var shown := Shared.picture(Fixtures.state("T", all))
	shown["stances"] = CHOICES.map(func(choice: String) -> Dictionary:
			return {"id": "choose_stance", "choice": choice, "available": reason == "", "reason": reason})
	return shown


static func _longest(scrutiny: int) -> Dictionary:
	return _picture({"scrutiny": scrutiny, "survived": 5, "finished": [true, true, true]})


static func _unavailable() -> Dictionary:
	return _picture({}, "game_over")


func _open(shown: Dictionary) -> StancePage:
	_sent = []
	_window_before = Shared.root().size
	Shared.root().size = WINDOW
	var page: StancePage = PageScene.instantiate()
	page.command.connect(func(id: String, args: Array) -> void: _sent.append([id, args]))
	Shared.root().add_child(page)
	page.size = SIZE
	page.present(shown)
	await Shared.frames(3)
	return page


func _close(page: StancePage) -> void:
	page.free()
	Shared.root().size = _window_before


func _buttons(page: StancePage) -> Array[Button]:
	var buttons: Array[Button] = []
	buttons.assign(page.find_children("*", "Button", true, false))
	return buttons


func _click(button: Button) -> void:
	var place := Shared.root().get_final_transform() * button.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = place
		event.global_position = place
		Shared.root().push_input(event)
	await Shared.frames(1)

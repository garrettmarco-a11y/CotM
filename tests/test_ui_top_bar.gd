extends RefCounted
## The top bar alone, with pictures made by hand: sections 2.2, 2.3 and 12.1 of
## hub/specs/play-screen.md, and the top bar's part of A4 and A7.

const BarScene := preload("res://scenes/ui/top_bar.tscn")
const WINDOW := Vector2i(1280, 720)
const BAR := Vector2(1280, 36)
const STEPS := ["Income", "Council", "Diplomacy", "Delegate", "Actions", "Stance", "Rivals"]
const NUMBERS := ["Actions left 2", "Influence 3", "Scrutiny 2 of 6"]
## More than any number of the rules can be.
const HIGHEST := 99

var _sent: Array = []
var _window_before: Vector2i


func test_what_a_season_shows() -> String:
	var bar := await _open(_picture("actions", 3))
	var want := ["Season 3 of 8"] + STEPS + NUMBERS + ["Start over"]
	var got := _texts(bar)
	_close(bar)
	return "" if got == want else "expected %s, got %s" % [want, got]


func test_each_page_marks_its_step() -> String:
	var steps := {
		"income": "Income", "council": "Council", "council_result": "Council",
		"tribunal": "Council", "tribunal_result": "Council", "event": "Diplomacy",
		"event_result": "Diplomacy", "opportunity": "Diplomacy", "delegate": "Delegate",
		"actions": "Actions", "action_result": "Actions", "stance": "Stance",
		"rivals": "Rivals", "ending": "Council",
	}
	var bar := await _open(_picture("actions", 3))
	var problem := ""
	for page: String in steps:
		var picture := _picture(page, 3)
		picture["view"]["ending_step"] = "council" if page == "ending" else ""
		bar.present(picture)
		if _marked(bar) != [steps[page]]:
			problem = "on %s these are marked: %s" % [page, _marked(bar)]
	_close(bar)
	return problem


## The rules are already in season 4 while the page tells how season 3 ended.
func test_season_of_the_page_and_numbers_of_now() -> String:
	var picture := _picture("rivals", 3)
	picture["view"]["season"] = 4
	picture["view"]["step"] = "council"
	var bar := await _open(picture)
	var texts := _texts(bar)
	var marked := _marked(bar)
	_close(bar)
	if "Season 3 of 8" not in texts or marked != ["Rivals"]:
		return "got %s with %s marked" % [texts, marked]
	return ""


func test_setup_pages_show_only_start_over() -> String:
	var bar := await _open(_picture("actions", 3))
	var problem := ""
	for page: String in ["title", "origin", "scene", "order", "agenda"]:
		bar.present(_picture(page, 0))
		if _texts(bar) != ["Start over"]:
			problem = "%s shows %s" % [page, _texts(bar)]
	_close(bar)
	return problem


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var first := _picture("actions", 3)
	var second := _picture("stance", 7)
	second["view"].merge({"actions_left": 0, "influence": 1, "scrutiny": {"value": 5}}, true)
	var fresh := await _open(second)
	var want := _texts(fresh)
	_close(fresh)
	var bar := await _open(first)
	var once := _texts(bar)
	bar.present(first)
	var twice := _texts(bar)
	_button(bar, "Start over").pressed.emit()
	bar.present(second)
	var got := _texts(bar)
	var marked := _marked(bar)
	_close(bar)
	if once != twice:
		return "the same picture gave %s, then %s" % [once, twice]
	if got != want or marked != ["Stance"]:
		return "expected %s, got %s with %s marked" % [want, got, marked]
	return ""


func test_everything_fits_with_the_highest_numbers() -> String:
	var problem := ""
	for page: String in Pages.STEP_OF:
		var picture := _picture(page, Balance.SEASONS)
		picture["view"].merge({"actions_left": HIGHEST, "influence": HIGHEST,
				"scrutiny": {"value": HIGHEST}}, true)
		var bar := await _open(picture)
		if problem == "":
			problem = _outside(bar)
		_button(bar, "Start over").pressed.emit()
		await _frame()
		if problem == "":
			problem = _outside(bar)
		_close(bar)
	return problem


func test_go_on_playing_sends_nothing() -> String:
	var bar := await _open(_picture("actions", 3))
	var before := _texts(bar)
	await _click(_button(bar, "Start over"))
	var asked := _texts(bar)
	await _click(_button(bar, "Go on playing"))
	var after := _texts(bar)
	_close(bar)
	if asked != ["Leave this game? It is not saved.", "Start over", "Go on playing"]:
		return "the question is %s" % [asked]
	if after != before:
		return "before %s, after %s" % [before, after]
	return "" if _sent == [] else "it sent %s" % [_sent]


func test_start_over_twice_sends_it_once() -> String:
	var bar := await _open(_picture("actions", 3))
	await _click(_button(bar, "Start over"))
	if _sent != []:
		_close(bar)
		return "asking sent %s" % [_sent]
	await _click(_button(bar, "Start over"))
	_close(bar)
	return "" if _sent == [["start_over", []]] else "it sent %s" % [_sent]


## A double click on Start over must not leave the game.
func test_two_clicks_at_one_place_send_nothing() -> String:
	var bar := await _open(_picture("actions", 3))
	var place := _button(bar, "Start over").get_global_rect().get_center()
	await _click_at(place)
	await _click_at(place)
	_close(bar)
	return "" if _sent == [] else "it sent %s" % [_sent]


func test_tab_reaches_every_button_and_focus_is_kept() -> String:
	var bar := await _open(_picture("actions", 3))
	var problem := await _unreached(bar)
	await _press(KEY_ENTER)
	if problem == "" and _focused() != _button(bar, "Go on playing"):
		problem = "after asking the focus is on %s" % _focused()
	if problem == "":
		problem = await _unreached(bar)
	_button(bar, "Go on playing").grab_focus()
	await _press(KEY_ENTER)
	if problem == "" and _focused() != _button(bar, "Start over"):
		problem = "after going back the focus is on %s" % _focused()
	_close(bar)
	return problem if problem != "" or _sent == [] else "it sent %s" % [_sent]


# --- helpers ---

func _picture(page: String, season: int) -> Dictionary:
	return {
		"page": page, "page_season": season, "page_entries": [], "ends_next": false,
		"view": {
			"season": season, "step": "actions", "ending": "", "ending_step": "",
			"actions_left": 2, "influence": 3, "scrutiny": {"value": 2, "sitting": false},
		},
	}


func _open(picture: Dictionary) -> TopBar:
	_sent = []
	_window_before = _root().size
	_root().size = WINDOW
	var bar: TopBar = BarScene.instantiate()
	bar.command.connect(func(id: String, args: Array) -> void: _sent.append([id, args]))
	_root().add_child(bar)
	bar.size = BAR
	bar.present(picture)
	await _frame()
	return bar


func _close(bar: TopBar) -> void:
	bar.free()
	_root().size = _window_before


## The texts in sight, from left to right.
func _texts(bar: TopBar) -> Array:
	return _in_sight(bar).map(func(control: Control) -> String: return control.get("text"))


func _in_sight(bar: TopBar) -> Array:
	return bar.find_children("*", "Control", true, false).filter(
			func(control: Control) -> bool: return control.is_visible_in_tree() and "text" in control)


## The steps that have a frame around them.
func _marked(bar: TopBar) -> Array:
	var marked := []
	for control: Control in _in_sight(bar):
		if control is Label:
			var box := control.get_theme_stylebox("normal") as StyleBoxFlat
			if box != null and box.get_border_width_min() > 0:
				marked.append(control.text)
	return marked


func _outside(bar: TopBar) -> String:
	if bar.size != BAR:
		return "the bar is %s" % bar.size
	var right := 0.0
	for control: Control in _in_sight(bar):
		var rect := control.get_global_rect()
		if not bar.get_global_rect().encloses(rect):
			return "'%s' is at %s" % [control.get("text"), rect]
		if rect.position.x < right:
			return "'%s' begins at %f, before %f" % [control.get("text"), rect.position.x, right]
		right = rect.end.x
	return ""


func _button(bar: TopBar, text: String) -> Button:
	for control: Control in _in_sight(bar):
		if control is Button and control.text == text:
			return control
	return null


## Moves the focus with Tab as often as there are buttons, and names one it missed.
func _unreached(bar: TopBar) -> String:
	var left := _in_sight(bar).filter(func(control: Control) -> bool:
			return control is Button and not control.disabled)
	for i in left.size():
		await _press(KEY_TAB)
		left.erase(_focused())
	return "" if left.is_empty() else "Tab does not reach '%s'" % left[0].text


func _focused() -> Control:
	return _root().gui_get_focus_owner()


func _press(key: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = pressed
		_root().push_input(event)
	await _frame()


func _click(button: Button) -> void:
	await _click_at(button.get_global_rect().get_center())


func _click_at(place: Vector2) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = _root().get_final_transform() * place
		event.global_position = event.position
		_root().push_input(event)
	await _frame()


func _frame() -> void:
	await (Engine.get_main_loop() as SceneTree).process_frame


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root

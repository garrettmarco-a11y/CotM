extends RefCounted
## The choice of an origin alone: sections 4.3 and 5.1 of hub/specs/play-screen.md, and its part of D1 and D2.

const PageScene := preload("res://scenes/ui/origin_page.tscn")
const WINDOW := Vector2i(1280, 720)
const PAGE := Vector2(1280, 684)
const TYPED := "{kem} [b]x[/b]"

var _sent: Array = []
var _window_before: Vector2i


func test_d2_both_origins_with_name_and_summary() -> String:
	var page := await _open(_picture())
	var texts := _texts(page)
	_close(page)
	var origins: Array = Fixtures.data().origins["origins"]
	var want := ["Choose your origin",
			"Kemish Street Urchin", origins[0]["summary"], "Choose",
			"Serral Devotee", origins[1]["summary"], "Choose", "Back"]
	return "" if texts == want else "expected %s, got %s" % [want, texts]


func test_each_button_sends_its_command_once() -> String:
	var page := await _open(_picture())
	var problem := await _clicks_send(page, [
		["choose_origin", [TYPED, "urchin"]], ["choose_origin", [TYPED, "devotee"]], ["back", []],
	])
	var forward := _buttons(page).map(
			func(button: Button) -> bool: return button.is_in_group("forward"))
	_close(page)
	if problem == "" and forward != [true, true, false]:
		return "in the group forward: %s" % [forward]
	return problem


func test_an_empty_name_is_sent_as_it_is() -> String:
	var picture := _picture()
	picture["typed_name"] = ""
	var page := await _open(picture)
	await _click(_buttons(page)[0])
	_close(page)
	return "" if _sent == [["choose_origin", ["", "urchin"]]] else "it sent %s" % [_sent]


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var first := _picture()
	first["setup"]["origins"] = ["urchin"]
	var second := _picture()
	second["setup"]["origins"] = ["devotee"]
	second["typed_name"] = "Ada"
	var page := await _open(first)
	var once := _texts(page)
	page.present(first)
	var twice := _texts(page)
	page.present(second)
	var other := _texts(page)
	await _frame()
	await _click(_buttons(page)[0])
	_close(page)
	if once != twice:
		return "the same picture gave %s, then %s" % [once, twice]
	var summary: String = Fixtures.data().origins["origins"][1]["summary"]
	if other != ["Choose your origin", "Serral Devotee", summary, "Choose", "Back"]:
		return "then it shows %s" % [other]
	return "" if _sent == [["choose_origin", ["Ada", "devotee"]]] else "it sent %s" % [_sent]


func test_everything_fits_and_tab_reaches_it() -> String:
	var page := await _open(_picture())
	var problem := _misfit(page)
	for button: Button in _buttons(page):
		if not page.get_global_rect().encloses(button.get_global_rect()):
			problem = "'%s' is at %s" % [button.text, button.get_global_rect()]
	if problem == "":
		problem = await _unreached(page)
	_close(page)
	return problem


func test_a_summary_longer_than_the_page_scrolls() -> String:
	var origins := Fixtures.data().origins.duplicate(true)
	for origin: Dictionary in origins["origins"]:
		origin["summary"] = "It goes on for a long while. ".repeat(200)
	var long_data := Fixtures.data({"origins": JSON.stringify(origins)})
	var picture := _picture()
	picture["library"] = _library(long_data)
	var page := await _open(picture)
	var problem := _misfit(page)
	var body: ScrollContainer = page.get_node("Parts/Body")
	_buttons(page)[1].grab_focus()
	await _frame()
	await _frame()
	if problem == "" and not body.get_global_rect().encloses(_buttons(page)[1].get_global_rect()):
		problem = "the button in focus is at %s" % _buttons(page)[1].get_global_rect()
	_close(page)
	return problem


# --- helpers ---

func _picture() -> Dictionary:
	return {
		"page": "origin", "library": _library(), "setup": OriginFlow.read(_new_game()),
		"typed_name": TYPED,
	}


func _new_game() -> GameState:
	return GameState.make(Fixtures.data(), RandomNumberGenerator.new())


func _library(game_data: GameData = Fixtures.data()) -> Library:
	return Library.make({
		"names": game_data.names, "origins": game_data.origins, "motions": game_data.motions,
		"rivals": game_data.rivals, "agendas": game_data.agendas,
		"tribunal": game_data.tribunal, "challenges": game_data.challenges,
	})


func _open(picture: Dictionary) -> OriginPage:
	_sent = []
	_window_before = _root().size
	_root().size = WINDOW
	var page: OriginPage = PageScene.instantiate()
	page.command.connect(func(id: String, args: Array) -> void: _sent.append([id, args]))
	_root().add_child(page)
	page.size = PAGE
	page.present(picture)
	await _frame()
	await _frame()
	return page


func _close(page: OriginPage) -> void:
	page.free()
	_root().size = _window_before


func _in_sight(page: OriginPage) -> Array:
	return page.find_children("*", "Control", true, false).filter(
			func(control: Control) -> bool: return control.is_visible_in_tree())


## The texts in sight, from top to bottom.
func _texts(page: OriginPage) -> Array:
	var texts := []
	for control: Control in _in_sight(page):
		if control is RichTextLabel:
			texts.append(control.get_parsed_text())
		elif "text" in control:
			texts.append(control.get("text"))
	return texts


func _buttons(page: OriginPage) -> Array:
	return _in_sight(page).filter(func(control: Control) -> bool: return control is Button)


## What is wider than the page, or not in sight in its foot. "" if all fits.
func _misfit(page: OriginPage) -> String:
	if page.size != PAGE:
		return "the page is %s, not %s" % [page.size, PAGE]
	var bounds := page.get_global_rect()
	for control: Control in _in_sight(page):
		var rect := control.get_global_rect()
		if rect.position.x < bounds.position.x or rect.end.x > bounds.end.x:
			return "%s is at %s" % [control, rect]
	var foot := page.get_node_or_null("Parts/Foot")
	if foot != null:
		for control: Control in [foot] + foot.find_children("*", "Control", true, false):
			if control.is_visible_in_tree() and not bounds.encloses(control.get_global_rect()):
				return "%s in the foot is at %s" % [control, control.get_global_rect()]
	return ""


## Moves the focus with Tab until it returns, and names a button it missed.
func _unreached(page: OriginPage) -> String:
	var left := _buttons(page)
	for i in _in_sight(page).size():
		await _press(KEY_TAB)
		left.erase(_root().gui_get_focus_owner())
	return "" if left.is_empty() else "Tab does not reach '%s'" % left[0].text


## Clicks each button in turn through the window. "" if each sent its one command.
func _clicks_send(page: OriginPage, want: Array) -> String:
	for button: Button in _buttons(page):
		await _click(button)
	return "" if _sent == want else "expected %s, it sent %s" % [want, _sent]


func _press(key: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = pressed
		_root().push_input(event)
	await _frame()


func _click(button: Button) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = _root().get_final_transform() * button.get_global_rect().get_center()
		event.global_position = event.position
		_root().push_input(event)
	await _frame()


func _frame() -> void:
	await (Engine.get_main_loop() as SceneTree).process_frame


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root

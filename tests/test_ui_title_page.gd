extends RefCounted
## The title alone: sections 4.3 and 5.1 of hub/specs/play-screen.md, and its part of D1.

const PageScene := preload("res://scenes/ui/title_page.tscn")
const WINDOW := Vector2i(1280, 720)
const PAGE := Vector2(1280, 684)

var _sent: Array = []
var _window_before: Vector2i


func test_the_default_name_is_in_the_field() -> String:
	var page := await _open(_picture())
	var texts := _texts(page)
	_close(page)
	var want := ["Council of Magi", "Your wizard's name", "Maren Tallis", "Begin", "Quit"]
	return "" if texts == want else "expected %s, got %s" % [want, texts]


func test_d1_begin_sends_what_was_typed() -> String:
	var page := await _open(_picture())
	var field := _field(page)
	field.grab_focus()
	field.select_all()
	for letter in "Ada":
		await _type(letter)
	await _click(page.get_node("Parts/Foot/Begin"))
	page.present(_picture("Ada"))
	var shown := field.text
	_close(page)
	if _sent != [["begin", ["Ada"]]]:
		return "it sent %s" % [_sent]
	return "" if shown == "Ada" else "shown again the field has '%s'" % shown


func test_an_empty_name_is_kept_and_sent() -> String:
	var page := await _open(_picture(""))
	var shown := _field(page).text
	await _click(page.get_node("Parts/Foot/Begin"))
	_close(page)
	if shown != "":
		return "the field has '%s'" % shown
	return "" if _sent == [["begin", [""]]] else "it sent %s" % [_sent]


func test_the_field_takes_no_more_than_a_name_has() -> String:
	var page := await _open(_picture(""))
	_field(page).grab_focus()
	for i in Balance.NAME_MAX_LENGTH + 3:
		await _type("W")
	var typed := _field(page).text
	var problem := _misfit(page)
	_close(page)
	if typed != "W".repeat(Balance.NAME_MAX_LENGTH):
		return "the field took '%s'" % typed
	return problem


func test_a_name_is_plain_text() -> String:
	var typed := "{kem} [b]x[/b]"
	var page := await _open(_picture(typed))
	var shown := _field(page).text
	await _click(page.get_node("Parts/Foot/Begin"))
	_close(page)
	if shown != typed or _sent != [["begin", [typed]]]:
		return "it shows '%s' and sent %s" % [shown, _sent]
	return ""


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var page := await _open(_picture("Ada"))
	var once := _texts(page)
	page.present(_picture("Ada"))
	var twice := _texts(page)
	page.present(_picture())
	var other := _texts(page)
	_close(page)
	if once != twice:
		return "the same picture gave %s, then %s" % [once, twice]
	return "" if "Ada" not in other and "Maren Tallis" in other else "then it shows %s" % [other]


func test_buttons_by_tab_and_by_click() -> String:
	var page := await _open(_picture())
	var problem := await _unreached(page)
	if problem == "":
		problem = await _clicks_send(page, [["begin", ["Maren Tallis"]], ["quit", []]])
	if problem == "":
		problem = _misfit(page)
	if not page.get_node("Parts/Foot/Begin").is_in_group("forward"):
		problem = "Begin is not a way forward"
	_close(page)
	return problem


# --- helpers ---

## Without a name, the picture has no `typed_name`.
func _picture(typed: Variant = null) -> Dictionary:
	var picture := {
		"page": "title", "library": _library(), "setup": OriginFlow.read(_new_game()),
	}
	if typed != null:
		picture["typed_name"] = typed
	return picture


func _field(page: TitlePage) -> LineEdit:
	return page.get_node("Parts/Body/NameField")


func _type(letter: String) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.unicode = letter.unicode_at(0)
		event.pressed = pressed
		_root().push_input(event)
	await _frame()


func _new_game() -> GameState:
	return GameState.make(Fixtures.data(), RandomNumberGenerator.new())


func _library(game_data: GameData = Fixtures.data()) -> Library:
	return Library.make({
		"names": game_data.names, "origins": game_data.origins, "motions": game_data.motions,
		"rivals": game_data.rivals, "agendas": game_data.agendas,
		"tribunal": game_data.tribunal, "challenges": game_data.challenges,
	})


func _open(picture: Dictionary) -> TitlePage:
	_sent = []
	_window_before = _root().size
	_root().size = WINDOW
	var page: TitlePage = PageScene.instantiate()
	page.command.connect(func(id: String, args: Array) -> void: _sent.append([id, args]))
	_root().add_child(page)
	page.size = PAGE
	page.present(picture)
	await _frame()
	await _frame()
	return page


func _close(page: TitlePage) -> void:
	page.free()
	_root().size = _window_before


func _in_sight(page: TitlePage) -> Array:
	return page.find_children("*", "Control", true, false).filter(
			func(control: Control) -> bool: return control.is_visible_in_tree())


## The texts in sight, from top to bottom.
func _texts(page: TitlePage) -> Array:
	var texts := []
	for control: Control in _in_sight(page):
		if control is RichTextLabel:
			texts.append(control.get_parsed_text())
		elif "text" in control:
			texts.append(control.get("text"))
	return texts


func _buttons(page: TitlePage) -> Array:
	return _in_sight(page).filter(func(control: Control) -> bool: return control is Button)


## What is wider than the page, or not in sight in its foot. "" if all fits.
func _misfit(page: TitlePage) -> String:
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
func _unreached(page: TitlePage) -> String:
	var left := _buttons(page)
	for i in _in_sight(page).size():
		await _press(KEY_TAB)
		left.erase(_root().gui_get_focus_owner())
	return "" if left.is_empty() else "Tab does not reach '%s'" % left[0].text


## Clicks each button in turn through the window. "" if each sent its one command.
func _clicks_send(page: TitlePage, want: Array) -> String:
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

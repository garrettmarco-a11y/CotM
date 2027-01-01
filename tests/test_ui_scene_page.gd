extends RefCounted
## One scene of an origin alone: sections 4.3 and 5.1 of hub/specs/play-screen.md, and its part of D2 and D4.

const PageScene := preload("res://scenes/ui/scene_page.tscn")
const WINDOW := Vector2i(1280, 720)
const PAGE := Vector2(660, 684)
## Each origin to its scenes, with whether each has closing text, by O3.
const SCENES := {
	"urchin": {"urchin_city": false, "urchin_alley": false, "citadel_years": true},
	"devotee": {"devotee_gate": false, "devotee_infirmary": true, "citadel_years": true},
}
const LONG := "It goes on for a long while. "

var _sent: Array = []
var _window_before: Vector2i


## Plays each origin through the page: a click sends the command, and the page is shown
## again while the command is sent, as the game does it.
func test_d2_both_origins_played_by_clicks() -> String:
	for origin: String in SCENES:
		var state := _at(origin)
		var page := await _open(_picture(state))
		page.command.connect(func(id: String, args: Array) -> void:
				if id == "choose":
					OriginFlow.choose(state, args[0])
				else:
					OriginFlow.continue_on(state)
				if OriginFlow.read(state)["step"] != "choose_order":
					page.present(_picture(state)))
		var want_sent := []
		var problem := ""
		for scene: String in SCENES[origin]:
			var entry := _entry(scene)
			problem = _shows(page, entry, false)
			want_sent.append(["choose", [entry["choices"][0]["id"]]])
			await _click(_buttons(page)[0])
			if problem == "" and SCENES[origin][scene]:
				problem = _shows(page, entry, true)
				want_sent.append(["continue_origin", []])
				await _click(_buttons(page)[0])
			if problem == "" and _sent != want_sent:
				problem = "expected %s, it sent %s" % [want_sent, _sent]
			if problem != "":
				break
		_close(page)
		if problem != "":
			return "%s: %s" % [origin, problem]
	return ""


## The trait is the one that rises when the rules are given the choice.
func test_d4_the_words_on_a_choice_are_what_it_raises() -> String:
	for origin: String in SCENES:
		for place in SCENES[origin].size():
			for choice in 3:
				var state := _at(origin, place)
				var page := await _open(_picture(state))
				var words: String = _buttons(page)[choice].text
				_close(page)
				var before := _traits(state)
				OriginFlow.choose(state, OriginFlow.read(state)["choices"][choice]["id"])
				var after := _traits(state)
				var raised := ""
				for id: String in before:
					if after[id] != before[id]:
						raised += "(%+d %s)" % [after[id] - before[id], _library().name_of(id)]
				if raised == "" or not words.ends_with(" " + raised):
					return "'%s' raises %s" % [words, raised]
	return ""


func test_each_choice_sends_its_command_once() -> String:
	for origin: String in SCENES:
		for place in SCENES[origin].size():
			var state := _at(origin, place)
			var want: Array = OriginFlow.read(state)["choices"].map(
					func(choice: Dictionary) -> Array: return ["choose", [choice["id"]]])
			var page := await _open(_picture(state))
			var problem := await _clicks_send(page, want)
			_close(page)
			if problem != "":
				return problem
	return ""


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var first := _picture(_at("urchin", 0))
	var closing := _at("devotee", 1)
	OriginFlow.choose(closing, "stand")
	var page := await _open(first)
	var once := _texts(page)
	page.present(first)
	var twice := _texts(page)
	page.present(_picture(closing))
	var problem := _shows(page, _entry("devotee_infirmary"), true)
	page.present(first)
	var again := _texts(page)
	_close(page)
	if once != twice or once != again:
		return "the same picture gave %s, then %s, then %s" % [once, twice, again]
	return problem


func test_everything_fits_and_tab_reaches_it() -> String:
	for origin: String in SCENES:
		for place in SCENES[origin].size():
			var state := _at(origin, place)
			var page := await _open(_picture(state))
			var problem := _unfit(page)
			if problem == "":
				problem = await _unreached(page)
			OriginFlow.choose(state, OriginFlow.read(state)["choices"][0]["id"])
			if OriginFlow.read(state)["step"] == "after":
				page.present(_picture(state))
				await _frame()
				await _frame()
				if problem == "":
					problem = _unfit(page)
				if problem == "":
					problem = await _unreached(page)
			_close(page)
			if problem != "":
				return "%s, scene %d: %s" % [origin, place, problem]
	return ""


## Text longer than any in the data scrolls in the body, with the keyboard too, and a
## choice of several lines stays inside its button.
func test_a_text_longer_than_the_page_scrolls() -> String:
	var origins := Fixtures.data().origins.duplicate(true)
	for scene: Dictionary in origins["scenes"]:
		scene["text"] = [LONG.repeat(200)]
		for choice: Dictionary in scene["choices"]:
			choice["text"] = LONG.repeat(8)
	var picture := _picture(_at("urchin"))
	picture["library"] = _library(Fixtures.data({"origins": JSON.stringify(origins)}))
	var page := await _open(picture)
	var problem := _misfit(page)
	for button: Button in _buttons(page):
		if button.size.y < 3 * button.get_theme_font_size("font_size"):
			problem = "a choice of several lines is %s" % button.size
	var body: RichTextLabel = page.get_node("Parts/Body")
	var bar := body.get_v_scroll_bar()
	body.grab_focus()
	await _press(KEY_END)
	if problem == "" and (bar.value == 0.0 or bar.value < bar.max_value - bar.page - 1.0):
		problem = "End goes to %f of %f, %f in sight" % [bar.value, bar.max_value, bar.page]
	page.present(picture)
	await _frame()
	if problem == "" and bar.value != 0.0:
		problem = "shown again it begins at %f" % bar.value
	_close(page)
	return problem


# --- helpers ---

## A game at one scene of an origin, counted from 0.
func _at(origin: String, place: int = 0) -> GameState:
	var state := _new_game()
	OriginFlow.choose_origin(state, "Ada", origin)
	for i in place:
		OriginFlow.choose(state, OriginFlow.read(state)["choices"][0]["id"])
		OriginFlow.continue_on(state)
	return state


func _picture(state: GameState) -> Dictionary:
	return {"page": "scene", "library": _library(), "setup": OriginFlow.read(state)}


func _traits(state: GameState) -> Dictionary:
	return {
		"potence": state.wizard.potence, "charisma": state.wizard.charisma,
		"foresight": state.wizard.foresight,
	}


func _entry(scene: String) -> Dictionary:
	for entry: Dictionary in Fixtures.data().origins["scenes"]:
		if entry["id"] == scene:
			return entry
	return {}


func _filled(text: String) -> String:
	return text.format({"nilarian": "Nilarian", "gao_atua": "North Wind", "citadel": "Citadel"})


## "" if the page has just the texts of the scene, in order, with no token left.
func _shows(page: ScenePage, entry: Dictionary, closing: bool) -> String:
	var paragraphs: Array = entry["text"] + (entry["after"] if closing else [])
	var want := [entry["title"], "\n\n".join(paragraphs.map(_filled))]
	if closing:
		want.append("Continue")
	else:
		for choice: Dictionary in entry["choices"]:
			want.append("%s (+1 %s)" % [_filled(choice["text"]), choice["trait"].capitalize()])
	var texts := _texts(page)
	if texts != want or "{" in str(texts):
		return "expected %s, got %s" % [want, texts]
	for button: Button in _buttons(page):
		if not button.is_in_group("forward"):
			return "'%s' is not a way forward" % button.text
	return ""


## As _misfit(), and the texts of the data need no scrolling.
func _unfit(page: ScenePage) -> String:
	var body: RichTextLabel = page.get_node("Parts/Body")
	if body.get_content_height() > body.size.y:
		return "the text is %d high in %f" % [body.get_content_height(), body.size.y]
	return _misfit(page)


func _new_game() -> GameState:
	return GameState.make(Fixtures.data(), RandomNumberGenerator.new())


func _library(game_data: GameData = Fixtures.data()) -> Library:
	return Library.make({
		"names": game_data.names, "origins": game_data.origins, "motions": game_data.motions,
		"rivals": game_data.rivals, "agendas": game_data.agendas,
		"tribunal": game_data.tribunal, "challenges": game_data.challenges,
	})


func _open(picture: Dictionary) -> ScenePage:
	_sent = []
	_window_before = _root().size
	_root().size = WINDOW
	var page: ScenePage = PageScene.instantiate()
	page.command.connect(func(id: String, args: Array) -> void: _sent.append([id, args]))
	_root().add_child(page)
	page.size = PAGE
	page.present(picture)
	await _frame()
	await _frame()
	return page


func _close(page: ScenePage) -> void:
	page.free()
	_root().size = _window_before


func _in_sight(page: ScenePage) -> Array:
	return page.find_children("*", "Control", true, false).filter(
			func(control: Control) -> bool: return control.is_visible_in_tree())


## The texts in sight, from top to bottom.
func _texts(page: ScenePage) -> Array:
	var texts := []
	for control: Control in _in_sight(page):
		if control is RichTextLabel:
			texts.append(control.get_parsed_text())
		elif "text" in control:
			texts.append(control.get("text"))
	return texts


func _buttons(page: ScenePage) -> Array:
	return _in_sight(page).filter(func(control: Control) -> bool: return control is Button)


## What is wider than the page, or not in sight in its foot. "" if all fits.
func _misfit(page: ScenePage) -> String:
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
func _unreached(page: ScenePage) -> String:
	var left := _buttons(page)
	for i in _in_sight(page).size():
		await _press(KEY_TAB)
		left.erase(_root().gui_get_focus_owner())
	return "" if left.is_empty() else "Tab does not reach '%s'" % left[0].text


## Clicks each button in turn through the window. "" if each sent its one command.
func _clicks_send(page: ScenePage, want: Array) -> String:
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

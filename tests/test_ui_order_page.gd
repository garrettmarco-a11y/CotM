extends RefCounted
## The choice of an Order alone: sections 4.3 and 5.1 of hub/specs/play-screen.md, and the words of W7 of hub/specs/wizard-and-origins.md.

const PageScene := preload("res://scenes/ui/order_page.tscn")
const WINDOW := Vector2i(1280, 720)
const PAGE := Vector2(660, 684)
const TEXTS := ["Choose your Order",
	"In", "Ordo Indago", "+1 die on Magery", "Choose",
	"Ar", "Ordo Ars", "Gathering Æther gives 1 more", "Choose",
	"Ae", "Ordo Aedilis", "Start with 2 more Apprenti", "Choose",
]

var _sent: Array = []
var _window_before: Vector2i


func test_three_orders_with_badge_name_and_gain() -> String:
	var page := await _open(_picture())
	var texts := _texts(page)
	var plates := page.find_children("*", "OrderBadge", true, false).map(
			func(badge: OrderBadge) -> Color: return badge.get_theme_stylebox("panel").bg_color)
	_close(page)
	if texts != TEXTS:
		return "expected %s, got %s" % [TEXTS, texts]
	var want := Balance.PLAYER_ORDERS.map(
			func(order: String) -> Color: return OrderStyle.of(order)["plate"])
	return "" if plates == want else "the plates are %s" % [plates]


func test_each_button_sends_its_command_once() -> String:
	var page := await _open(_picture())
	var problem := await _clicks_send(page, [
		["choose_order", ["indago"]], ["choose_order", ["ars"]], ["choose_order", ["aedilis"]],
	])
	for button: Button in _buttons(page):
		if not button.is_in_group("forward"):
			problem = "'%s' is not a way forward" % button.text
	_close(page)
	return problem


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var page := await _open(_picture())
	var once := _texts(page)
	page.present(_picture())
	var twice := _texts(page)
	var second := _picture()
	second["setup"]["orders"] = ["ars"]
	page.present(second)
	var other := _texts(page)
	_close(page)
	if once != twice:
		return "the same picture gave %s, then %s" % [once, twice]
	var want := [TEXTS[0]] + TEXTS.slice(5, 9)
	return "" if other == want else "then it shows %s" % [other]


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


# --- helpers ---

func _picture() -> Dictionary:
	var state := _new_game()
	OriginFlow.choose_origin(state, "Ada", "urchin")
	while OriginFlow.read(state)["step"] != "choose_order":
		if OriginFlow.read(state)["step"] == "after":
			OriginFlow.continue_on(state)
		else:
			OriginFlow.choose(state, OriginFlow.read(state)["choices"][0]["id"])
	return {"page": "order", "library": _library(), "setup": OriginFlow.read(state)}


func _new_game() -> GameState:
	return GameState.make(Fixtures.data(), RandomNumberGenerator.new())


func _library(game_data: GameData = Fixtures.data()) -> Library:
	return Library.make({
		"names": game_data.names, "origins": game_data.origins, "motions": game_data.motions,
		"rivals": game_data.rivals, "agendas": game_data.agendas,
		"tribunal": game_data.tribunal, "challenges": game_data.challenges,
	})


func _open(picture: Dictionary) -> OrderPage:
	_sent = []
	_window_before = _root().size
	_root().size = WINDOW
	var page: OrderPage = PageScene.instantiate()
	page.command.connect(func(id: String, args: Array) -> void: _sent.append([id, args]))
	_root().add_child(page)
	page.size = PAGE
	page.present(picture)
	await _frame()
	await _frame()
	return page


func _close(page: OrderPage) -> void:
	page.free()
	_root().size = _window_before


func _in_sight(page: OrderPage) -> Array:
	return page.find_children("*", "Control", true, false).filter(
			func(control: Control) -> bool: return control.is_visible_in_tree())


## The texts in sight, from top to bottom.
func _texts(page: OrderPage) -> Array:
	var texts := []
	for control: Control in _in_sight(page):
		if control is RichTextLabel:
			texts.append(control.get_parsed_text())
		elif "text" in control:
			texts.append(control.get("text"))
	return texts


func _buttons(page: OrderPage) -> Array:
	return _in_sight(page).filter(func(control: Control) -> bool: return control is Button)


## What is wider than the page, or not in sight in its foot. "" if all fits.
func _misfit(page: OrderPage) -> String:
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
func _unreached(page: OrderPage) -> String:
	var left := _buttons(page)
	for i in _in_sight(page).size():
		await _press(KEY_TAB)
		left.erase(_root().gui_get_focus_owner())
	return "" if left.is_empty() else "Tab does not reach '%s'" % left[0].text


## Clicks each button in turn through the window. "" if each sent its one command.
func _clicks_send(page: OrderPage, want: Array) -> String:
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

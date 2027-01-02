extends RefCounted
## The strip of six seats alone: section 6.1 of hub/specs/play-screen.md.

const SeatsScene := preload("res://scenes/ui/seats.tscn")
const WINDOW := Vector2i(1280, 720)
const STRIP := Vector2(660, 52)
const ORDERS := ["indago", "verum", "ars", "vendex", "aedilis", "rutilis"]
const BODY_TEXT := 16

var _sent: Array = []
var _window_before: Vector2i


func test_six_seats_in_order() -> String:
	return await _shows(_picture(Fixtures.state("G")), [
		["In", "No leader"], ["Ve", "Ilvaren", "Regard 1"], ["Ar", "You"],
		["Vx", "Hesh-Karu", "Regard -1"], ["Ae", "No leader"], ["Ru", "Casimir", "Regard 0"],
	])


func test_the_players_seat_in_each_order() -> String:
	for order in Balance.PLAYER_ORDERS:
		var strip := await _open(_picture(Fixtures.state("G", {"order": order})))
		var seats := _seats(strip)
		_close(strip)
		for i: int in [0, 2, 4]:
			var want := "You" if ORDERS[i] == order else "No leader"
			if seats[i].slice(1) != [want]:
				return "%s: the seat of %s has %s" % [order, ORDERS[i], seats[i]]
	return ""


func test_a_rival_with_a_second_vote() -> String:
	var state := Fixtures.state("G", {"finished": [false, true, false]})
	return await _shows(_picture(state), [
		["In", "No leader"], ["Ve", "Ilvaren", "Regard 1"], ["Ar", "You"],
		["Vx", "Hesh-Karu", "Regard -1", "×2"], ["Ae", "No leader"],
		["Ru", "Casimir", "Regard 0"],
	])


## Indago follows the player. Aedilis does not, since a rival has as much there.
func test_orders_without_a_leader() -> String:
	var state := Fixtures.state("G", {"indago": [2, 1, 0, 0], "aedilis": [2, 2, 0, 0]})
	return await _shows(_picture(state), [
		["In", "No leader", "With you"], ["Ve", "Ilvaren", "Regard 1"], ["Ar", "You"],
		["Vx", "Hesh-Karu", "Regard -1"], ["Ae", "No leader"], ["Ru", "Casimir", "Regard 0"],
	])


## It is read, not worked out: the open meeting first, and otherwise the tribunal.
func test_where_the_role_is_read() -> String:
	var picture := _picture(Fixtures.state("C", {"motion": "archive"}))
	if picture["meeting"].is_empty():
		return "no meeting is open"
	picture["meeting"]["orders"][0]["role"] = "follows"
	picture["tribunal"]["orders"][4]["role"] = "follows"
	var strip := await _open(picture)
	var council := [_seats(strip)[0].slice(1), _seats(strip)[4].slice(1)]
	picture["meeting"] = {}
	strip.present(picture)
	var later := [_seats(strip)[0].slice(1), _seats(strip)[4].slice(1)]
	_close(strip)
	var follows := ["No leader", "With you"]
	if council != [follows, ["No leader"]] or later != [["No leader"], follows]:
		return "during a Council %s, later %s" % [council, later]
	return ""


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var first := _fullest("ars")
	var second := _picture(Fixtures.state("G", {"order": "indago"}))
	var fresh := await _open(second)
	var want := _seats(fresh)
	_close(fresh)
	var strip := await _open(first)
	var once := _seats(strip)
	strip.present(first)
	var twice := _seats(strip)
	strip.present(second)
	var got := _seats(strip)
	_close(strip)
	if once != twice:
		return "the same picture gave %s, then %s" % [once, twice]
	return "" if got == want else "expected %s, got %s" % [want, got]


func test_everything_fits() -> String:
	for order in Balance.PLAYER_ORDERS:
		var strip := await _open(_fullest(order))
		var problem := _misfit(strip)
		_close(strip)
		if problem != "":
			return "%s: %s" % [order, problem]
	return ""


func test_only_rivals_can_be_clicked_and_each_sends_once() -> String:
	var strip := await _open(_picture(Fixtures.state("G")))
	for seat: Control in strip.get_children():
		await _click(seat.get_global_rect().get_center())
		# On the text too, which lies over the button.
		await _click(seat.get_node("Lines/Parts/First/Badge").get_global_rect().get_center())
	_close(strip)
	var want := []
	for rival in Balance.RIVALS:
		want.append_array([["open_card", [rival]], ["open_card", [rival]]])
	return "" if _sent == want else "expected %s, it sent %s" % [want, _sent]


func test_tab_reaches_each_rival_and_enter_sends_once() -> String:
	var strip := await _open(_picture(Fixtures.state("G")))
	for rival in Balance.RIVALS:
		# Once for the badge of the seat before it, and once for the rival.
		await _press(KEY_TAB)
		await _press(KEY_TAB)
		await _press(KEY_ENTER)
	# Shown again, the same seat keeps the focus.
	var focused := _root().gui_get_focus_owner()
	strip.present(_picture(Fixtures.state("G", {"regard": [0, 0, 0]})))
	var kept := focused != null and _root().gui_get_focus_owner() == focused
	_close(strip)
	var want := Balance.RIVALS.map(func(rival: String) -> Array: return ["open_card", [rival]])
	if _sent != want:
		return "expected %s, it sent %s" % [want, _sent]
	return "" if kept else "the focus was lost"


# --- helpers ---

func _picture(state: GameState) -> Dictionary:
	var game_data := state.data
	return {
		"page": "actions", "view": {"rivals": state.rivals.public_part(state)},
		"meeting": Council.meeting(state), "tribunal": Tribunal.read(state),
		"library": Library.make({
			"names": game_data.names, "origins": game_data.origins,
			"motions": game_data.motions, "rivals": game_data.rivals,
			"agendas": game_data.agendas, "tribunal": game_data.tribunal,
			"challenges": game_data.challenges,
		}),
	}


## Regard -3 and a second vote at every rival, and both other Orders follow.
func _fullest(order: String) -> Dictionary:
	var changes := {"order": order, "regard": [-3, -3, -3], "finished": [true, true, true]}
	for other in Balance.PLAYER_ORDERS:
		changes[other] = [2, 0, 0, 0]
	return _picture(Fixtures.state("G", changes))


func _shows(picture: Dictionary, want: Array) -> String:
	var strip := await _open(picture)
	var got := _seats(strip)
	_close(strip)
	return "" if got == want else "expected %s, got %s" % [want, got]


func _open(picture: Dictionary) -> Seats:
	ArtFixtures.begin()
	_sent = []
	_window_before = _root().size
	_root().size = WINDOW
	var strip: Seats = SeatsScene.instantiate()
	strip.command.connect(func(id: String, args: Array) -> void: _sent.append([id, args]))
	_root().add_child(strip)
	strip.size = STRIP
	strip.present(picture)
	await _frame()
	await _frame()
	return strip


func _close(strip: Seats) -> void:
	strip.free()
	_root().size = _window_before
	ArtFixtures.end()


## The texts in sight of each seat, from left to right.
func _seats(strip: Seats) -> Array:
	return strip.get_children().map(func(seat: Node) -> Array:
			return _labels(seat).map(func(label: Label) -> String: return label.text))


func _labels(part: Node) -> Array:
	return part.find_children("*", "Label", true, false).filter(
			func(label: Label) -> bool: return label.is_visible_in_tree())


func _misfit(strip: Seats) -> String:
	var least := strip.get_combined_minimum_size()
	if least.x > STRIP.x or least.y > STRIP.y or strip.size != STRIP:
		return "the strip needs %s and is %s" % [least, strip.size]
	var right := 0.0
	for seat: Control in strip.get_children():
		if seat.position.x < right or seat.get_rect().end.x > STRIP.x:
			return "the seat of %s is at %s" % [seat.name, seat.get_rect()]
		right = seat.get_rect().end.x
		for label: Label in _labels(seat):
			if not seat.get_global_rect().encloses(label.get_global_rect()):
				return "'%s' is at %s" % [label.text, label.get_global_rect()]
			if label.get_theme_font_size("font_size") < BODY_TEXT:
				return "'%s' is too small" % label.text
	return ""


func _press(key: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = pressed
		_root().push_input(event)
	await _frame()


func _click(place: Vector2) -> void:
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

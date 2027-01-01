extends RefCounted
## The page for faulty data alone: sections 4.3, 5.1 and 12.1 of
## hub/specs/play-screen.md.

const PageScene := preload("res://scenes/ui/fault_page.tscn")
const WINDOW := Vector2i(1280, 720)
## The page's part of the centre, by 2.2.
const CENTRE := Vector2(660, 492)
const MANY := 40

var _sent: Array = []
var _window_before: Vector2i


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var page := await _open(["names.json: kem is missing", "rivals.json: [b]two[/b] {faults}"])
	var once := _texts(page)
	page.present({"page": "fault", "faults": ["names.json: kem is missing",
			"rivals.json: [b]two[/b] {faults}"]})
	var twice := _texts(page)
	page.present({"page": "fault", "faults": ["another"]})
	var other := _texts(page)
	_close(page)
	if once != twice:
		return "the same picture gave '%s', then '%s'" % [once, twice]
	if not (once.contains("kem is missing") and once.contains("[b]two[/b] {faults}")):
		return "a message is missing in '%s'" % once
	if not other.contains("another") or other.contains(".json"):
		return "after another picture there is '%s'" % other
	return ""


func test_forty_long_messages() -> String:
	var faults: Array[String] = []
	for i in MANY:
		faults.append("challenges.json: fault %d. %s" % [i, "It goes on for a long while. ".repeat(12)])
	var problem := ""
	for size: Vector2 in [Vector2(WINDOW), CENTRE]:
		var page := await _open(faults, size)
		if problem == "":
			problem = _misses(page, faults, size)
		if problem == "":
			problem = await _cannot_scroll(page)
		_close(page)
	return problem


func test_quit_is_the_way_forward_and_sends_quit() -> String:
	var page := await _open(["a fault"])
	var quit: Button = page.get_node("Parts/Foot/Quit")
	var problem := "" if quit.is_in_group("forward") and quit.text == "Quit" else "no way forward"
	var place := _root().get_final_transform() * quit.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = place
		event.global_position = place
		_root().push_input(event)
	_close(page)
	return problem if problem != "" or _sent == [["quit", []]] else "it sent %s" % [_sent]


func test_tab_reaches_the_list_and_quit() -> String:
	var page := await _open(["a fault"])
	var reached: Array[String] = []
	for i in 2:
		await _press(KEY_TAB)
		var focused := _root().gui_get_focus_owner()
		reached.append("nothing" if focused == null else str(focused.name))
	_close(page)
	return "" if reached == ["Faults", "Quit"] else "Tab reaches %s" % [reached]


# --- helpers ---

func _misses(page: FaultPage, faults: Array[String], size: Vector2) -> String:
	if page.size != size:
		return "the page is %s, not %s" % [page.size, size]
	var texts := _texts(page)
	for fault in faults:
		if not texts.contains(fault):
			return "not in the page: %s" % fault
	var quit: Button = page.get_node("Parts/Foot/Quit")
	if not page.get_global_rect().encloses(quit.get_global_rect()):
		return "Quit is at %s in a page of %s" % [quit.get_global_rect(), size]
	return ""


## The last message can be brought into sight, with the keyboard alone.
func _cannot_scroll(page: FaultPage) -> String:
	var list: RichTextLabel = page.get_node("Parts/Faults")
	var bar := list.get_v_scroll_bar()
	if bar.value != 0.0 or bar.max_value <= bar.page:
		return "the list begins at %f of %f, %f in sight" % [bar.value, bar.max_value, bar.page]
	list.grab_focus()
	await _press(KEY_END)
	if bar.value < bar.max_value - bar.page - 1.0:
		return "End goes to %f of %f, %f in sight" % [bar.value, bar.max_value, bar.page]
	page.present({"page": "fault", "faults": ["short"]})
	await _frame()
	return "" if bar.value == 0.0 else "a new list begins at %f" % bar.value


func _open(faults: Array[String], size: Vector2 = Vector2(WINDOW)) -> FaultPage:
	_sent = []
	_window_before = _root().size
	_root().size = WINDOW
	var page: FaultPage = PageScene.instantiate()
	page.command.connect(func(id: String, args: Array) -> void: _sent.append([id, args]))
	_root().add_child(page)
	page.size = size
	page.present({"page": "fault", "faults": faults})
	await _frame()
	await _frame()
	return page


func _close(page: FaultPage) -> void:
	page.free()
	_root().size = _window_before


func _texts(page: FaultPage) -> String:
	var texts := PackedStringArray()
	for control in page.find_children("*", "Control", true, false):
		if control is RichTextLabel:
			texts.append(control.get_parsed_text())
		elif "text" in control:
			texts.append(control.text)
	return "\n".join(texts)


func _press(key: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = pressed
		_root().push_input(event)
	await _frame()


func _frame() -> void:
	await (Engine.get_main_loop() as SceneTree).process_frame


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root

extends RefCounted
## The log panel alone: sections 2.2 and 8 of hub/specs/play-screen.md.

const Shared := preload("res://tests/test_ui_library.gd")
const Alone := preload("res://tests/test_ui_agenda_page.gd")
const PanelScene := preload("res://scenes/ui/log_panel.tscn")
const WINDOW := Vector2i(1280, 720)
const SIZE := Vector2(1280, 140)
const LARGE := 420.0
const MANY := 400

var _library: Library = Library.make(Shared.shipped_data())
var _sent: Array = []


func test_a_line_for_each_entry_under_its_heading() -> String:
	var entries := _entries([0, 0, 1, 1, 1, 2])
	var panel := await _open(entries)
	var got := _lines(panel)
	panel.free()
	var want := ["Before the first season", _line(entries, 0), _line(entries, 1),
		"Season 1", _line(entries, 2), _line(entries, 3), _line(entries, 4),
		"Season 2", _line(entries, 5)]
	return _differs("the log", got, want)


## Adding changes no line that was there, and begins a heading only for a new season.
func test_only_new_lines_are_added_and_the_newest_is_in_sight() -> String:
	var entries := _entries([1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	var panel := await _open(entries)
	var before := _labels(panel)
	var problem := _newest_hidden(panel, entries)
	for season: int in [1, 2, 2]:
		entries = entries + _entries([season], entries.size())
		panel.present(_picture(entries))
		await _settle()
		if problem == "":
			problem = _newest_hidden(panel, entries)
	var after := _labels(panel)
	var got := _lines(panel)
	panel.free()
	if problem == "" and after.slice(0, before.size()) != before:
		problem = "the old lines were made again"
	return problem if problem != "" else _differs("the log", got, _expected(entries))


## Who reads an old line is not moved by a picture without news, and is by a new line.
func test_reading_back_lasts_until_a_line_is_added() -> String:
	var entries := _entries([1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	var panel := await _open(entries)
	var body: ScrollContainer = panel.get_node("Parts/Body")
	body.scroll_vertical = 0
	panel.present(_picture(entries))
	await _settle()
	var stayed := body.scroll_vertical
	entries += _entries([1], entries.size())
	panel.present(_picture(entries))
	await _settle()
	var problem := _newest_hidden(panel, entries)
	panel.free()
	return problem if stayed == 0 else "the same log moved it to %d" % stayed


func test_another_log_is_built_afresh() -> String:
	var first := _entries([0, 1, 1, 2])
	var same_start := first.duplicate(true)
	same_start[3]["after"] = 9
	var logs := {
		"shorter": _entries([0, 1]),
		"as long": same_start,
		"longer with another start": _entries([1, 1, 2, 2, 3, 3], 50),
		"empty": [],
	}
	for what: String in logs:
		var panel := await _open(first)
		var once := _lines(panel)
		panel.present(_picture(first))
		var twice := _lines(panel)
		panel.present(_picture(logs[what]))
		await _settle()
		var got := _lines(panel)
		var problem := "" if logs[what].is_empty() else _newest_hidden(panel, logs[what])
		panel.free()
		if problem == "":
			problem = _differs("the same log again", twice, once)
		if problem == "":
			problem = _differs(what, got, _expected(logs[what]))
		if problem != "":
			return problem
	return ""


## The names come from the library, so another one means other lines.
func test_another_library_is_built_afresh() -> String:
	var data := Shared.shipped_data()
	data["names"] = data["names"].duplicate(true)
	data["names"]["aether"]["name"] = "Ether"
	var entries := _entries([1])
	var panel := await _open(entries)
	var picture := _picture(entries)
	picture["library"] = Library.make(data)
	panel.present(picture)
	var got := _lines(panel)
	panel.free()
	return _differs("the log", got, ["Season 1", LogLines.line(picture["library"], entries, 0)])


func test_a_log_of_400() -> String:
	var seasons := []
	for i in MANY:
		seasons.append(i * (Balance.SEASONS + 1) / MANY)
	var entries := _entries(seasons)
	var panel := await _open(entries.slice(0, MANY - 1))
	panel.present(_picture(entries))
	await _settle()
	var problem := _newest_hidden(panel, entries)
	if problem == "":
		problem = _sideways(panel)
	var got := _lines(panel)
	panel.free()
	return problem if problem != "" else _differs("the log", got, _expected(entries))


func test_larger_and_smaller_move_the_upper_edge() -> String:
	var entries := _entries([1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	var panel := await _open(entries)
	var problem := ""
	# What is done, the height after it and the word on the button.
	for row: Array in [
		["", SIZE.y, "Larger"], ["click", LARGE, "Smaller"], ["click", SIZE.y, "Larger"],
		["make_small", SIZE.y, "Larger"], ["click", LARGE, "Smaller"],
		["make_small", SIZE.y, "Larger"], ["click", LARGE, "Smaller"],
	]:
		if row[0] == "click":
			await Alone.click(Alone.buttons(panel)[0])
		elif row[0] == "make_small":
			panel.make_small()
		await _settle()
		var rect := panel.get_global_rect()
		if problem == "":
			problem = _differs("after '%s'" % row[0],
					[rect.size, rect.end, Alone.buttons(panel)[0].text],
					[Vector2(SIZE.x, row[1]), Vector2(WINDOW), row[2]])
		if problem == "":
			problem = _newest_hidden(panel, entries)
		if problem == "":
			problem = _sideways(panel)
	panel.free()
	return problem if problem != "" else _differs("it sent", _sent, [])


## At the newest line, at the first, anywhere between and in both sizes, each line in
## sight is there from top to bottom, also when a line wraps.
func test_no_line_is_cut() -> String:
	var data := Shared.shipped_data()
	data["names"] = data["names"].duplicate(true)
	data["names"]["aether"]["name"] = "A very long name for it ".repeat(20)
	var library := Library.make(data)
	var problem := ""
	for picked: Library in [_library, library]:
		var panel := await _open(_entries([0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 3]))
		var picture := _picture(_entries([0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 3]))
		picture["library"] = picked
		panel.present(picture)
		await _settle()
		var body: ScrollContainer = panel.get_node("Parts/Body")
		for size: String in ["small", "large"]:
			for at: int in [100000, 0, 33, 67, 105]:
				body.scroll_vertical = at
				await _settle()
				if problem == "":
					problem = _cut(body, "%s log at %d" % [size, at])
			await Alone.click(Alone.buttons(panel)[0])
			await _settle()
		panel.free()
	return problem


func test_long_lines_wrap() -> String:
	var data := Shared.shipped_data()
	data["names"] = data["names"].duplicate(true)
	data["names"]["aether"]["name"] = "A very long name for it ".repeat(20)
	var entries := _entries([1, 1, 1])
	var panel := await _open(entries)
	var picture := _picture(entries)
	picture["library"] = Library.make(data)
	panel.present(picture)
	await _settle()
	var problem := _sideways(panel)
	var wrapped: bool = _labels(panel)[-1].get_line_count() > 1
	if problem == "":
		problem = _newest_hidden(panel, entries)
	panel.free()
	return problem if problem != "" or wrapped else "the line was not long enough to wrap"


func test_tab_and_keys() -> String:
	var panel := await _open(_entries([1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]))
	var body: ScrollContainer = panel.get_node("Parts/Body")
	var reached := []
	for i in 2:
		await _press(KEY_TAB)
		reached.append(Alone.root().gui_get_focus_owner())
	var want := [body, panel.get_node("Parts/Resize")]
	var before := body.scroll_vertical
	body.grab_focus()
	await _press(KEY_UP)
	var after := body.scroll_vertical
	panel.get_node("Parts/Resize").grab_focus()
	await _press(KEY_ENTER)
	await _settle()
	var height := panel.size.y
	panel.free()
	if reached != want:
		return "Tab does not reach the lines and then the button"
	if after >= before:
		return "the up key does not scroll"
	return _differs("the height after Enter", height, LARGE)


# --- helpers ---

## The rows of text are counted from the top of each label.
func _cut(body: ScrollContainer, where: String) -> String:
	var top := body.global_position.y
	var bottom := top + body.size.y
	var seen := 0
	for label: Label in body.get_node("Lines").get_children():
		if not is_equal_approx(label.size.y, label.get_line_count() * LogPanel.ROW):
			return "%s: '%s' has %d lines and is %s high" % [
					where, label.text.left(20), label.get_line_count(), label.size.y]
		for row in label.get_line_count():
			var from := label.global_position.y + row * LogPanel.ROW
			if from + LogPanel.ROW <= top + 0.01 or from >= bottom - 0.01:
				continue
			seen += 1
			if from < top - 0.01 or from + LogPanel.ROW > bottom + 0.01:
				return "%s: '%s' is cut" % [where, label.text.left(20)]
	return "" if seen >= 6 else "%s: only %d lines in sight" % [where, seen]


## One changed number for each season given, all of them different.
func _entries(seasons: Array, from: int = 0) -> Array:
	var made := []
	for i in seasons.size():
		made.append({
			"kind": "change", "season": seasons[i], "step": "actions", "who": "player",
			"why": "action:gather", "what": "aether", "where": "",
			"before": from + i, "after": from + i + 1, "amount": 1, "due": 1,
		})
	return made


func _line(entries: Array, index: int) -> String:
	return LogLines.line(_library, entries, index)


func _expected(entries: Array) -> Array:
	var lines := []
	var season := -1
	for i in entries.size():
		if entries[i]["season"] != season:
			season = entries[i]["season"]
			lines.append(LogLines.heading(season))
		lines.append(_line(entries, i))
	return lines


func _picture(entries: Array) -> Dictionary:
	return {"library": _library, "view": {"log": entries}}


## On the lower edge of the window, where the anchors of the scene put it.
func _open(entries: Array) -> LogPanel:
	_sent = []
	Alone.root().size = WINDOW
	var panel: LogPanel = PanelScene.instantiate()
	panel.command.connect(func(id: String, args: Array) -> void: _sent.append([id, args]))
	panel.tree_exited.connect(func() -> void: Alone.root().size = Vector2i(64, 64))
	Alone.root().add_child(panel)
	panel.present(_picture(entries))
	await _settle()
	return panel


func _labels(panel: LogPanel) -> Array:
	return Alone.in_sight(panel).filter(func(control: Control) -> bool: return control is Label)


func _lines(panel: LogPanel) -> Array:
	return _labels(panel).map(func(label: Label) -> String: return label.text)


## Says so if the last line is not wholly in sight, or is not that of the last entry.
func _newest_hidden(panel: LogPanel, entries: Array) -> String:
	var last: Label = _labels(panel)[-1]
	var body: Control = panel.get_node("Parts/Body")
	if entries[-1]["after"] != 0 and not last.text.contains("%d to" % entries[-1]["before"]):
		return "the last line is '%s'" % last.text
	if not body.get_global_rect().grow(0.5).encloses(last.get_global_rect()):
		return "'%s' is at %s, outside %s" % [
				last.text, last.get_global_rect(), body.get_global_rect()]
	return ""


func _sideways(panel: LogPanel) -> String:
	var body: Control = panel.get_node("Parts/Body")
	var lines: Control = panel.get_node("Parts/Body/Lines")
	if lines.size.x > body.size.x:
		return "the lines are %f wide in %f" % [lines.size.x, body.size.x]
	return ""


func _press(key: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = pressed
		Alone.root().push_input(event)
	await Alone.frame()


func _settle() -> void:
	await Alone.frame()
	await Alone.frame()


func _differs(what: String, got: Variant, want: Variant) -> String:
	return "" if got == want else "%s: expected %s, got %s" % [what, want, got]

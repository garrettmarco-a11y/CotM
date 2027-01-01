extends RefCounted
## The council table alone: 6.3 and 12.5 of hub/specs/play-screen.md. The question is one
## that no motion or tribunal asks, since the table knows of neither.

const TableScene := preload("res://scenes/ui/vote_table.tscn")
const Alone := preload("res://tests/test_ui_agenda_page.gd")
const LibraryTest := preload("res://tests/test_ui_library.gd")
## What a page of 660 leaves for it.
const SIZE := Vector2(636, 0)
const ORDERS: Array[String] = ["indago", "verum", "ars", "vendex", "aedilis", "rutilis"]
const LONG := "Hesh-Karu is the one being censured, and will not be moved."

var _library := Library.make(LibraryTest.shipped_data())
var _sent: Array = []


func test_what_each_seat_says() -> String:
	var table := await _open(_picture())
	var got := Alone.texts(table)
	table.free()
	var want := [
		"In", "No leader", "Abstains, 1 vote", "Nobody leads it",
		"Ve", "Ilvaren", "For, 1 vote", "Likes tea", "More", "Less", "Ilvaren has had enough.",
		"Ar", "You", "1 vote",
		"Is there cake?",
		"Vx", "Hesh-Karu", "Against, 2 votes", "Does not", "More", "Less",
		"Not today.\nNot ever.",
		"Ae", "No leader", "For, 1 vote", "Follows you",
		"Ru", "Casimir", "No vote", "More",
	]
	return "" if got == want else "expected %s, got %s" % [want, got]


func test_the_seats_are_in_two_rows_around_the_question() -> String:
	var table := await _open(_picture())
	var problem := ""
	var question: Rect2 = table.get_node("Question").get_global_rect()
	for i in ORDERS.size():
		var upper := i < 3
		var row := table.get_node("Upper" if upper else "Lower")
		if str(row.get_child(i % 3).name) != ORDERS[i]:
			problem = "seat %d is that of %s" % [i, row.get_child(i % 3).name]
		var seat: Rect2 = row.get_node(ORDERS[i]).get_global_rect()
		if (seat.end.y > question.position.y) if upper else (seat.position.y < question.end.y):
			problem = "the seat of %s is at %s, the question at %s" % [ORDERS[i], seat, question]
		if absf(seat.size.x - table.size.x / 3.0) > 4.0:
			problem = "the seat of %s is %f wide" % [ORDERS[i], seat.size.x]
	table.free()
	return problem


func test_a_click_sends_what_the_option_has() -> String:
	var table := await _open(_picture())
	for button: Button in Alone.buttons(table):
		await Alone.click(button)
	table.free()
	var want := [["nudge", ["verum", 1]], ["tip", []]]
	return "" if _sent == want else "expected %s, got %s" % [want, _sent]


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var table := await _open(_picture())
	var once := Alone.texts(table)
	table.present(_picture())
	var twice := Alone.texts(table)
	table.present(_plain())
	var got := Alone.texts(table)
	table.free()
	var fresh := await _open(_plain())
	var want := Alone.texts(fresh)
	fresh.free()
	if once != twice:
		return "the same picture gave %s, then %s" % [once, twice]
	return "" if got == want else "expected %s, got %s" % [want, got]


func test_the_focus_stays_on_its_button() -> String:
	var table := await _open(_picture())
	var button: Button = Alone.buttons(table)[0]
	button.grab_focus()
	table.present(_picture())
	var kept := Alone.root().gui_get_focus_owner() == button
	table.free()
	return "" if kept else "the focus is gone"


func test_tab_reaches_every_enabled_button() -> String:
	var table := await _open(_picture())
	var problem: String = await Alone.unreached(table)
	table.free()
	return problem


func test_long_texts_wrap() -> String:
	var picture := _plain()
	picture["question"] = LONG
	for seat: Dictionary in picture["seats"]:
		seat["side"] = LONG
		seat["why"] = LONG
		seat["options"] = [_option("Make them abstain", "a", [], LONG), _option(LONG, "b", [])]
	var table := await _open(picture)
	var problem := "" if table.size.x == SIZE.x else "the table is %f wide" % table.size.x
	for control: Control in Alone.in_sight(table):
		if not table.get_global_rect().grow(0.5).encloses(control.get_global_rect()):
			problem = "%s is at %s" % [control.name, control.get_global_rect()]
		if control is Label and control.get_visible_line_count() < control.get_line_count():
			problem = "'%s' is cut off" % control.text
	table.free()
	return problem


# --- helpers ---

func _open(picture: Dictionary) -> VoteTable:
	_sent = []
	return await Alone.open(TableScene, SIZE, picture, _sent)


func _picture() -> Dictionary:
	return {"library": _library, "question": "Is there cake?", "seats": [
		_seat("indago", "unled", "Abstains", 1, "Nobody leads it"),
		# One reason for both buttons is there once.
		_seat("verum", "rival", "For", 1, "Likes tea", [
			_option("More", "nudge", ["verum", 1]),
			_option("Less", "nudge", ["verum", -1], "Ilvaren has had enough.")]),
		_seat("ars", "player", "", 1, ""),
		_seat("vendex", "rival", "Against", 2, "Does not", [
			_option("More", "nudge", ["vendex", 1], "Not today."),
			_option("Less", "nudge", ["vendex", -1], "Not ever.")]),
		_seat("aedilis", "follows", "For", 1, "Follows you"),
		_seat("rutilis", "rival", "No vote", 0, "", [_option("More", "tip", [])]),
	]}


func _plain() -> Dictionary:
	return {"library": _library, "question": "Who is next?", "seats": ORDERS.map(
			func(order: String) -> Dictionary: return _seat(order, "unled", "", 0, ""))}


static func _seat(order: String, role: String, side: String, votes: int, why: String,
		options: Array = []) -> Dictionary:
	return {"order": order, "role": role, "side": side, "votes": votes, "why": why, "options": options}


## Available unless a reason is given.
static func _option(text: String, id: String, args: Array, reason: String = "") -> Dictionary:
	return {"text": text, "id": id, "args": args, "available": reason == "", "reason": reason}

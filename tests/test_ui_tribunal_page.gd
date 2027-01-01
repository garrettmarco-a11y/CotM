extends RefCounted
## The tribunal page alone: 6.4, and E6 and B6, of hub/specs/play-screen.md, with V2 and
## the worked tribunals of hub/specs/scrutiny-and-tribunals.md.

const PageScene := preload("res://scenes/ui/tribunal_page.tscn")
const Alone := preload("res://tests/test_ui_agenda_page.gd")
const Shared := preload("res://tests/test_ui_council_page.gd")
const TABLE := Shared.TABLE
const LINES := Shared.LINES
const ABSTAIN := "Make them abstain"
const CALL := "Parts/Foot/Call"
const LONG_NAME := "WWWWWWWWWWWWWWWWWWWWWWWW"

var _sent: Array = []


func test_e6_read_sway_and_call() -> String:
	var state := _tribunal({})
	var page := await _open(state)
	var problem := Shared._first([
		Shared._seat_is(page, "indago", ["In", "No leader", "Abstains, 1 vote", "Nobody leads it"]),
		Shared._seat_is(page, "verum", ["Ve", "Ilvaren", "Against it, 1 vote", "Regard 1", ABSTAIN,
				"Ilvaren does not vote to expel you."]),
		Shared._seat_is(page, "ars", ["Ar", "You", "No vote", "It is about you"]),
		Shared._seat_is(page, "vendex", ["Vx", "Hesh-Karu", "To expel you, 1 vote", "Regard -1", ABSTAIN]),
		Shared._seat_is(page, "aedilis", ["Ae", "No leader", "Abstains, 1 vote", "Nobody leads it"]),
		Shared._seat_is(page, "rutilis", ["Ru", "Casimir", "To expel you, 1 vote", "Regard 0", ABSTAIN]),
		_says(page, TABLE + "Question/Text", "Shall Maren Tallis be expelled?"),
		_says(page, LINES + "Opening", Shared.library().tribunal_text("opening")),
		_says(page, LINES + "Sway", "Make a colleague abstain for 1 unused Influence: 2 left."
				+ " You have 3 unused Influence."),
		_says(page, LINES + "Results", "If you are expelled, the game ends. If you stay:"
				+ " Scrutiny 5 to 2, Prestige 2 to 1."),
		_says(page, CALL, "Call the vote: 2 to 1, you are expelled"),
		"" if not page.get_node(LINES + "LastTime").visible else "a tribunal before is counted",
	])
	if problem == "":
		await Shared.click(page, Alone.buttons(page.get_node(TABLE + "Lower/vendex"))[0])
		problem = Shared.differs("it sent", _sent, [["sway", ["vendex", "against"]]])
	if problem == "":
		Shared.obey(state, _sent)
		page.present(Shared.picture(state, "tribunal"))
		problem = Shared._first([
			Shared._seat_is(page, "vendex", ["Vx", "Hesh-Karu", "Abstains, 1 vote",
					"Regard -1. You have swayed them", ABSTAIN,
					"Hesh-Karu does not vote to expel you."]),
			_says(page, CALL, "Call the vote: 1 to 1, a tie does not expel you"),
		])
	if problem == "":
		_sent.clear()
		var from := state.game_log.public_count()
		await Shared.click(page, page.get_node(CALL))
		problem = Shared.differs("it sent", _sent, [["call_vote", []]])
		Shared.obey(state, _sent)
		page.present(Shared.result_picture(state, "tribunal_result", from))
	if problem == "":
		problem = Shared._first([
			Shared._seat_is(page, "verum", ["Ve", "Ilvaren", "Against it, 1 vote"]),
			Shared._seat_is(page, "ars", ["Ar", "You", "No vote", "It is about you"]),
			Shared._seat_is(page, "vendex", ["Vx", "Hesh-Karu", "Abstains, 1 vote"]),
			_says(page, LINES + "Result/Outcome", "1 to 1, a tie does not expel you"),
			_says(page, LINES + "Result/Text", Shared.library().tribunal_text("survived")),
			_says(page, LINES + "Result/Changes", "Scrutiny 5 to 2 (-3): the tribunal.\n"
					+ "Prestige 2 to 1 (-1): the tribunal."),
			Shared.differs("the way forward", Shared.forward(page), ["Continue"]),
		])
	page.free()
	return problem


func test_e6_calling_at_once() -> String:
	var state := _tribunal({})
	var page := await _open(state)
	await Shared.click(page, page.get_node(CALL))
	Shared.obey(state, _sent)
	page.present(Shared.result_picture(state, "tribunal_result", 0, true))
	var problem := Shared._first([
		Shared.differs("the ending", state.ending, "expelled"),
		_says(page, LINES + "Result/Outcome", "2 to 1, you are expelled"),
		_says(page, LINES + "Result/Text", Shared.library().tribunal_text("expelled")),
		_says(page, LINES + "Result/Changes", "Nothing changed."),
		Shared.differs("the way forward", Shared.forward(page), ["See how it ends"]),
	])
	_sent.clear()
	await Shared.click(page, page.get_node("Parts/Foot/Continue"))
	page.free()
	return Shared._first([problem, Shared.differs("it sent", _sent, [["next_page", []]])])


## W10: a second vote, an Order that follows, and two tribunals survived.
func test_votes_from_before_a_second_vote_and_a_follower() -> String:
	var state := _tribunal({
		"survived": 2, "finished": [true, false, false], "regard": [2, -1, 0],
		"indago": [3, 0, 0, 0], "aedilis": [2, 0, 2, 0],
	})
	var page := await _open(state)
	var last_time := "Last time still counts: 2 votes to expel you."
	var problem := Shared._first([
		_says(page, LINES + "Opening", Shared.library().tribunal_text("opening_again")),
		_says(page, LINES + "LastTime", last_time),
		Shared._seat_is(page, "indago", ["In", "No leader", "Against it, 1 vote", "Follows you"]),
		Shared._seat_is(page, "verum", ["Ve", "Ilvaren", "Against it, 2 votes", "Regard 2", ABSTAIN,
				"Ilvaren does not vote to expel you."]),
		_says(page, CALL, "Call the vote: 4 to 3, you are expelled"),
	])
	Tribunal.sway(state, "rutilis", "against")
	var from := state.game_log.public_count()
	Tribunal.call_vote(state)
	page.present(Shared.result_picture(state, "tribunal_result", from))
	problem = Shared._first([problem,
		_says(page, LINES + "LastTime", last_time),
		Shared._seat_is(page, "indago", ["In", "No leader", "Against it, 1 vote", "Follows you"]),
		_says(page, LINES + "Result/Outcome", "3 to 3, a tie does not expel you"),
	])
	page.free()
	return problem


func test_one_survived_before() -> String:
	var page := await _open(_tribunal({"survived": 1}))
	var problem := Shared._first([
		_says(page, LINES + "LastTime", "Last time still counts: 1 vote to expel you."),
		_says(page, CALL, "Call the vote: 3 to 1, you are expelled"),
	])
	page.free()
	return problem


## W11: a count that lets the player stay, and no Prestige to lose.
func test_staying_with_nothing_to_lose() -> String:
	var page := await _open(_tribunal({"scrutiny": 6, "prestige": 0, "regard": [1, 1, 1]}))
	var problem := Shared._first([
		_says(page, CALL, "Call the vote: 0 to 3, you stay"),
		_says(page, LINES + "Results", "If you are expelled, the game ends. If you stay:"
				+ " Scrutiny 6 to 2, Prestige stays 0 (0 of -1)."),
	])
	page.free()
	return problem


func test_b6_every_reason_is_shown_and_nothing_is_sent() -> String:
	# Rows of: the changes to T, who is swayed before, the reason, how often it is there.
	var rows := [
		[{"influence": 0}, [], "You have no unused Influence.", 3],
		[{}, [], "Ilvaren does not vote to expel you.", 1],
		[{"regard": [0, -1, 0]}, ["verum", "vendex"],
				"You have swayed twice, which is all there is time for.", 3],
	]
	for row: Array in rows:
		var state := _tribunal(row[0])
		for rival: String in row[1]:
			Tribunal.sway(state, rival, "against")
		var before := state.snapshot()
		var page := await _open(state)
		var problem := await Shared.refused(page)
		if problem == "" and Alone.texts(page).count(row[2]) != row[3]:
			problem = "'%s' is not there %d times: %s" % [row[2], row[3], Alone.texts(page)]
		page.free()
		if problem == "":
			problem = Shared.differs("it sent", _sent, [])
		if problem != "" or state.snapshot() != before:
			return "%s: %s" % [row[0], problem]
	return ""


## Nothing but the three rivals and the call can be pressed.
func test_the_player_cannot_vote() -> String:
	var page := await _open(_tribunal({"regard": [0, 0, 0]}))
	for button: Button in Alone.buttons(page):
		await Shared.click(page, button)
	var problem := Shared.differs("the way forward", Shared.forward(page), [said_call(page)])
	page.free()
	return Shared._first([problem, Shared.differs("it sent", _sent, [
		["sway", ["verum", "against"]], ["sway", ["vendex", "against"]],
		["sway", ["rutilis", "against"]], ["call_vote", []]])])


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var called := _tribunal({"survived": 1, "regard": [1, 1, 1]})
	Tribunal.call_vote(called)
	var pictures := [
		Shared.picture(_tribunal({"survived": 2}), "tribunal"),
		Shared.picture(_tribunal({"influence": 0}), "tribunal"),
		Shared.result_picture(called, "tribunal_result", 0),
	]
	for first: Dictionary in pictures:
		for second: Dictionary in pictures:
			var page := await Shared.open_page(PageScene, first, _sent)
			var once := Alone.texts(page)
			page.present(first)
			var twice := Alone.texts(page)
			page.present(second)
			var got := Alone.texts(page)
			page.free()
			var fresh := await Shared.open_page(PageScene, second, _sent)
			var want := Alone.texts(fresh)
			fresh.free()
			if once != twice:
				return "the same picture gave %s, then %s" % [once, twice]
			if got != want:
				return "expected %s, got %s" % [want, got]
	return ""


func test_the_longest_page_fits() -> String:
	for survived: int in [0, 7]:
		var state := _tribunal({"survived": survived, "scrutiny": 6, "finished": [true, true, true]})
		state.wizard.name = LONG_NAME
		var shown := Shared.picture(state, "tribunal")
		for option: Dictionary in shown["tribunal"]["sway_options"]:
			option.merge({"available": false, "reason": "no_sways_left"}, true)
		for rival: Dictionary in shown["tribunal"]["rivals"]:
			rival["swayed"] = true
		var page := await Shared.open_page(PageScene, shown, _sent)
		var problem := await Shared.fits(page)
		Tribunal.call_vote(state)
		page.present(Shared.result_picture(state, "tribunal_result", 0, true))
		await Alone.frame()
		problem = Shared._first([problem, await Shared.fits(page)])
		page.free()
		if problem != "":
			return problem
	return ""


func test_tab_reaches_every_enabled_button() -> String:
	var state := _tribunal({"regard": [0, 0, 0]})
	var page := await _open(state)
	var problem := await Shared.unreached(page)
	Tribunal.call_vote(state)
	page.present(Shared.result_picture(state, "tribunal_result", 0))
	problem = Shared._first([problem, await Shared.unreached(page)])
	page.free()
	return problem


# --- helpers ---

## Fixture T with the tribunal sitting.
func _tribunal(changes: Dictionary) -> GameState:
	var all := {"sitting": true}
	all.merge(changes)
	return Fixtures.state("T", all)


func _open(state: GameState) -> TribunalPage:
	return await Shared.open_page(PageScene, Shared.picture(state, "tribunal"), _sent)


func said_call(page: Node) -> String:
	return Shared.said(page, CALL)


static func _says(page: Node, path: String, want: String) -> String:
	var label: Control = page.get_node(path)
	if not label.is_visible_in_tree():
		return "'%s' is not in sight" % want
	return Shared.differs(path.get_file(), label.get("text"), want)

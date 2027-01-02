extends RefCounted
## The four endings through the whole screen: H3, H5 and J2 of hub/specs/play-screen.md,
## with E1a, E1b, E1c and E1f of hub/specs/season-and-stances.md. The click that ends each
## game goes through the window.
##
## The static functions are also used by test_ui_whole_screen.gd.

const Actions := preload("res://tests/test_ui_actions_page.gd")
const Alone := preload("res://tests/test_ui_agenda_page.gd")
const EndingTest := preload("res://tests/test_ui_ending_page.gd")
const Screen := preload("res://tests/test_ui_main.gd")
const Shared := preload("res://tests/test_ui_library.gd")
const Wide := preload("res://tests/test_ui_wizard_panel.gd")

## Each ending: its title, the season and step it comes in, and the pages that follow the
## last click.
const ENDINGS := {
	"agenda_completed": ["What you came for", 5, "actions", ["action_result", "ending"]],
	"time_up_seated": ["Still at the table", 8, "rivals", ["rivals", "ending"]],
	"time_up_rival": ["Somebody else's turn", 8, "rivals", ["rivals", "ending"]],
	"expelled": ["Seen out", 2, "council", ["tribunal_result", "ending"]],
}
const CANTO_READY := {
	"season": 5, "step": "actions", "agenda": "canto_magica", "steps": 4,
	"indago": [2, 0, 0, 0], "aedilis": [2, 0, 0, 0], "aether": 9, "influence": 2,
}
const LAST_ACTIONS := {"season": 8, "step": "actions"}
const BOOSTS := 3
## What a game can leave behind for the next one.
const LEFT_BEHIND := {
	"table": ["koinon_price"], "challenges_drawn": ["koinon_price"],
	"evidence": [1, 0, 0], "known": [1, 0, 0],
}
const DEFAULT_NAME := "Maren Tallis"
const SEE_THE_END := "See how it ends"
const KINDS := ["scholarly", "actuative"]

var _screen := Screen.new()
var _ending_test := EndingTest.new()


func test_h3_each_ending_through_the_screen() -> String:
	for ending: String in ENDINGS:
		var errors := Shared.ErrorLog.new()
		OS.add_logger(errors)
		var main := await _screen._open(_before(ending))
		var problem := await _end(main, ending)
		if problem == "":
			problem = _tells(main, ending)
		_screen._close(main)
		OS.remove_logger(errors)
		if problem == "" and not errors.messages.is_empty():
			problem = "errors: %s" % [errors.messages]
		if problem != "":
			return "%s: %s" % [ending, problem]
	return ""


func test_h5_no_hidden_agenda_before_the_end_and_all_after() -> String:
	for ending: String in ENDINGS:
		var main := await _screen._open(_before(ending))
		var problem := await _secret_on(main)
		if problem == "":
			problem = await _end(main, ending)
		if problem == "":
			problem = await _all_revealed(main)
		_screen._close(main)
		if problem != "":
			return "%s: %s" % [ending, problem]
	return ""


## The check of H5 finds the title of a hidden Agenda wherever one is put.
func test_h5_the_check_finds_a_secret() -> String:
	var main := await _screen._open(_before("time_up_seated"))
	var library: Library = main.session._library
	var problem := await _secret_on(main)
	var card: Node = main.get_node("Card").get_child(0)
	# Where it is put, and what. verum has canto_magica, and nothing is known of anyone.
	var rows := [
		[main, library.agenda_title("canto_magica")],
		[main, "So it is %s." % library.agenda_title("forbidden_arts")],
		[main, library.agenda_title("grand_councilor").to_upper()],
		[main, library.agenda_text("canto_magica")],
		[main.get_node("LogPanel/Parts/Body/Lines"), library.agenda_title("canto_magica")],
		[card, library.agenda_title("canto_magica")],
		[card, "What they want is %s." % Words.agenda_kind("scholarly")],
	]
	for row: Array in rows:
		if problem != "":
			break
		var label := Label.new()
		label.text = row[1]
		row[0].add_child(label)
		if await _secret_on(main) == "":
			problem = "not found: '%s' in %s" % [row[1], row[0].name]
		label.free()
	if problem == "":
		problem = await _secret_on(main)
	_screen._close(main)
	return problem


func test_j2_start_over_after_each_ending() -> String:
	for ending: String in ENDINGS:
		var main := await _screen._open()
		_screen._shown(main).get_node("Parts/Body/NameField").text = "Ada"
		await _screen._click(_screen._button(main, "Begin"))
		await _screen._use(main, _before(ending, LEFT_BEHIND))
		var problem := await _end(main, ending)
		var left := _carried(main)
		if problem == "" and (left[0] == 0 or left[1] == 0 or left[2] == 0 or left[3] == 0
				or left[4] == ""):
			problem = "the old game had nothing to carry over: %s" % [left]
		if problem == "":
			await _screen._click(_screen._button(main, "StartOver"))
			problem = await _begins_clean(main)
		_screen._close(main)
		if problem != "":
			return "%s: %s" % [ending, problem]
	return ""


# --- reaching an ending ---

## The game of E1a, E1b, E1c or E1f, at the last choice before that ending. The Agendas
## dealt stand in its secret log, as in a game played from the start.
func _before(ending: String, more: Dictionary = {}) -> Game:
	var changes := {}
	match ending:
		"agenda_completed":
			changes = CANTO_READY.merged(more)
			changes["seed"] = _seed_for(changes, ending, func(game: Game) -> void:
					game.act("further_agenda", "", BOOSTS))
		"time_up_seated":
			changes = LAST_ACTIONS.merged(more)
		"time_up_rival":
			changes = LAST_ACTIONS.merged(more).merged({"plan": [4, 0, 0]})
			changes["seed"] = _seed_for(changes, ending, func(game: Game) -> void:
					game.end_actions())
		"expelled":
			changes = more.merged({"scrutiny": 5, "regard": [-1, -1, -1]})
	var state := Fixtures.state("F", changes)
	for record: Dictionary in state.rivals.records:
		state.game_log.add("agenda_dealt", record["id"], "agenda:offer",
				{"agenda": record["agenda"]}, true)
	if ending == "expelled":
		Income.run(state)
		Season.run_on(state)
	return Game.from_state(state)


## The first seed with which `last` brings that ending.
static func _seed_for(changes: Dictionary, ending: String, last: Callable) -> int:
	return Fixtures.seed_where(func(seed_value: int) -> bool:
		var game := GameFixtures.game("F", changes.merged({"seed": seed_value}))
		last.call(game)
		return game.view()["ending"] == ending)


## Makes the last choice by clicks, and reads on until the ending. Until the last click
## nothing hidden may be on the screen.
func _end(main: Main, ending: String) -> String:
	var page := _screen._shown(main)
	var last: Button
	match ending:
		"agenda_completed":
			await Actions._choose(page, "further_agenda", "")
			await Actions._boost(page, BOOSTS)
			last = Actions._commit(page, "further_agenda")
		"expelled":
			last = page.get_node("Parts/Foot/Call")
		_:
			last = page.get_node(Actions.END)
	var problem := _secret_in(Alone.texts(main), main)
	if problem != "":
		return "before the last click: %s" % problem
	if main.session._game.view()["ending"] != "":
		return "the game is over before the last click"
	await _screen._click(last)

	var view := main.session._game.view()
	var got := [view["ending"], view["ending_season"], view["ending_step"]]
	var want: Array = ENDINGS[ending]
	if got != [ending, want[1], want[2]]:
		return "the game ended as %s" % [got]
	var pages := [_screen._page(main)]
	while pages[-1] != "ending" and pages.size() < 5:
		var ways := _screen._forward(main)
		if ways.size() != 1 or ways[0].text != SEE_THE_END:
			return "on %s the ways forward are %s" % [pages[-1],
					ways.map(func(way: Button) -> String: return way.text)]
		await _screen._click(ways[0])
		pages.append(_screen._page(main))
	return "" if pages == want[3] else "the pages are %s" % [pages]


# --- H3 ---

## Title, text, the wizard with their Agenda, and each rival with theirs, as in the state.
func _tells(main: Main, ending: String) -> String:
	var page: EndingPage = _screen._shown(main)
	var state := main.session._game._state
	var written: Dictionary = _ending_test._data["endings"]["endings"][ending]
	var title: Label = page.get_node("Parts/Body/Lines/Title")
	var text: Label = page.get_node("Parts/Body/Lines/Text")
	if not (title.is_visible_in_tree() and text.is_visible_in_tree()):
		return "the title or the text is not in sight"
	if title.text != ENDINGS[ending][0] or title.text != written["title"]:
		return "the title is '%s'" % title.text
	if text.text != "\n\n".join(written["text"]):
		return "the text is '%s'" % text.text
	var won := ending == "agenda_completed"
	var you := "%s of Ordo Ars, in season %d. %s, %s." % [
			DEFAULT_NAME, ENDINGS[ending][1], EndingTest.TITLES[state.agenda.id],
			"completed" if won else "0 of 4 steps"]
	var texts := Alone.texts(page)
	if you not in texts:
		return "'%s' is not among %s" % [you, texts]
	if won != (_ending_test._completed_text(state.agenda.id) in texts):
		return "the text of a completed Agenda is in the wrong place"
	var held := [state.agenda.id]
	for place in state.rivals.records.size():
		held.append(state.rivals.records[place]["agenda"])
		var problem := _ending_test._rival_differs(page, state, place)
		if problem != "":
			return problem
	held.sort()
	var all := EndingTest.TITLES.keys()
	all.sort()
	return "" if held == all else "the Agendas held are %s" % [held]


# --- H5 ---

## Of the screen and of each card: the first thing that tells of an Agenda still hidden.
func _secret_on(main: Main) -> String:
	var problem := _secret_in(Alone.texts(main), main)
	for rival in Balance.RIVALS:
		if problem != "":
			break
		var card := await _open_card(main, rival)
		problem = _secret_in(Alone.texts(main), main)
		if problem == "":
			problem = _kind_in(Alone.texts(card), main, rival)
		if problem == "" and not main.get_node("LogPanel").is_visible_in_tree():
			problem = "the log is not there"
		await _screen._click(card.get_node("Parts/Head/Close"))
		if problem != "":
			problem = "with the card of %s: %s" % [rival, problem]
	return problem


## The first of these texts with the title, the id or a text of an Agenda that a rival
## has and that the player has not found out. The games here have no log entry for the
## offer, so the Agenda that was turned down may not be named either.
static func _secret_in(texts: Array, main: Main) -> String:
	var library: Library = main.session._library
	for record: Dictionary in main.session._game._state.rivals.records:
		if record["finished"] or record["known"] == 2:
			continue
		var id: String = record["agenda"]
		for secret: String in [id, library.agenda_title(id), library.agenda_text(id),
				library.agenda_completed(id, "rival")]:
			for text: String in texts:
				if text.to_lower().contains(secret.to_lower()):
					return "'%s' tells that %s has %s" % [text, record["id"], id]
	return ""


## The same for the kind of a rival's Agenda, on their own card.
static func _kind_in(texts: Array, main: Main, rival: String) -> String:
	var record: Dictionary = main.session._game._state.rivals.records[Balance.RIVALS.find(rival)]
	if record["finished"] or record["known"] > 0:
		return ""
	for text: String in texts:
		for kind: String in KINDS:
			if text.contains(Words.agenda_kind(kind)):
				return "'%s' tells the kind" % text
	return ""


## Once the game is over: every Agenda on the page, each rival's on their card, and in the
## log no more than the public one has.
func _all_revealed(main: Main) -> String:
	var state := main.session._game._state
	var titles: Dictionary = EndingTest.TITLES
	var page := "\n".join(Alone.texts(_screen._shown(main)))
	for id: String in titles:
		if not page.contains(titles[id]):
			return "%s is not on the page" % titles[id]
	var log_text := "\n".join(Alone.texts(main.get_node("LogPanel")))
	for record: Dictionary in state.rivals.records:
		var title: String = titles[record["agenda"]]
		var want := "%s, completed." % title if record["finished"] else (
				"%s, %d of 5." % [title, record["plan"]])
		var card := await _open_card(main, record["id"])
		var texts := Alone.texts(card)
		await _screen._click(card.get_node("Parts/Head/Close"))
		if want not in texts:
			return "the card of %s has no '%s': %s" % [record["id"], want, texts]
		if log_text.contains(title) != record["finished"]:
			return "%s in the log: %s" % [title, log_text]
	# One line for each public entry, and the numbers at the sides are those of now.
	return _screen._sides(main)


## By a click on the seat. The pages with the large table have no seats to click.
func _open_card(main: Main, rival: String) -> Control:
	if main.get_node("Seats").visible:
		await _screen._click(main.get_node("Seats/%s/Plate" % rival))
	else:
		main.handle("open_card", [rival])
		await Wide.frames(2)
	return main.get_node("Card").get_child(0)


# --- J2 ---

## What there is of: log entries, opportunities, Scrutiny, Evidence, and the Agenda.
func _carried(main: Main) -> Array:
	var view := main.session._game.view()
	return [view["log"].size(), main.session._game.table().size(), view["scrutiny"]["value"],
		view["rivals"].reduce(func(sum: int, rival: Dictionary) -> int:
				return sum + rival["evidence"], 0),
		view["agenda"]["id"]]


func _begins_clean(main: Main) -> String:
	var clean := [0, 0, 0, 0, ""]
	var field: LineEdit = _screen._shown(main).get_node_or_null("Parts/Body/NameField")
	if _screen._page(main) != "title" or field == null or field.text != DEFAULT_NAME:
		return "the page is %s, with %s" % [_screen._page(main), Alone.texts(main)]
	if _carried(main) != clean:
		return "at the title there is %s" % [_carried(main)]
	await _screen._click(_screen._button(main, "Begin"))
	await _screen._click(_screen._forward(main)[0])
	if _screen._page(main) != "scene" or _carried(main) != clean:
		return "on %s there is %s" % [_screen._page(main), _carried(main)]

	# On to the first season, where the panels show it.
	var agenda_at_offer := "?"
	for click in 20:
		if _screen._page(main) == "council":
			break
		if _screen._page(main) == "agenda":
			agenda_at_offer = main.session._game.view()["agenda"]["id"]
		await _screen._click(_screen._forward(main)[0])
	if _screen._page(main) != "council" or agenda_at_offer != "":
		return "it came to %s, with the Agenda '%s'" % [_screen._page(main), agenda_at_offer]
	if _carried(main).slice(1, 4) != clean.slice(1, 4):
		return "in season 1 there is %s" % [_carried(main)]
	if main.get_node("TopBar/Bar/Now/ScrutinyText").text != "Scrutiny 0 of 6":
		return "Scrutiny is not 0 in the top bar"
	for rival in Balance.RIVALS:
		var card := await _open_card(main, rival)
		var evidence: String = card.get_node("Parts/Body/Lines/Numbers/Evidence").text
		var texts := Alone.texts(card)
		await _screen._click(card.get_node("Parts/Head/Close"))
		if evidence != "0" or "You do not know what they want." not in texts:
			return "the card of %s says %s" % [rival, texts]
	return _screen._sides(main)

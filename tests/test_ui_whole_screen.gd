extends RefCounted
## The whole screen at once: F5 and M3 to M5 of hub/specs/play-screen.md, with K4a to K4e
## of hub/specs/rivals.md.

const Alone := preload("res://tests/test_ui_agenda_page.gd")
const Endings := preload("res://tests/test_ui_endings.gd")
const Parts := preload("res://tests/test_ui_roll_panel.gd")
const Screen := preload("res://tests/test_ui_main.gd")
const Secrets := preload("res://tests/test_secrets.gd")
const Shared := preload("res://tests/test_ui_library.gd")
const Wide := preload("res://tests/test_ui_wizard_panel.gd")

## The scenes of 12.2.
const SCENES: Array[String] = [
	"main",
	"ui/top_bar", "ui/order_badge", "ui/fault_page",
	"ui/title_page", "ui/origin_page", "ui/scene_page", "ui/order_page", "ui/agenda_page",
	"ui/wizard_panel", "ui/arenas_panel", "ui/seats", "ui/rival_card", "ui/log_panel",
	"ui/roll_panel", "ui/result_panel", "ui/approach_list", "ui/event_page",
	"ui/opportunity_page", "ui/delegate_page",
	"ui/vote_table", "ui/council_page", "ui/tribunal_page",
	"ui/actions_page", "ui/stance_page",
	"ui/income_page", "ui/rivals_page", "ui/ending_page",
]
## Parts of the actions page, which 12.2 does not name.
const PART_OF_ACTIONS := "ui/actions_"
const SCENE_PATH := "res://scenes/%s.tscn"
## Every page of the two tables of 4.1. `scene_after` is `scene` with its closing text.
const PAGES: Array[String] = [
	"title", "origin", "scene", "scene_after", "order", "agenda",
	"income", "council", "council_result", "tribunal", "tribunal_result",
	"event", "event_result", "opportunity", "delegate", "actions", "action_result",
	"stance", "rivals", "ending",
]
const AFTER := "scene_after"
const BEFORE_THE_SEASONS: Array[String] = [
	"title", "origin", "scene", "scene_after", "order", "agenda",
]
const SEED := 7
const EVENT := "sealed_granary"
const OPPORTUNITY := "koinon_price"
const VENDEX_CARD := 2

var _screen := Screen.new()
var _secrets := Secrets.new()
var _endings := Endings.new()
## Every step of K4a. The first of the list is a Council with nothing on the table, which
## no game comes to and no page can show.
var _situations: Array = Secrets.SITUATIONS.slice(1)


# --- F5: the screen does not depend on a secret ---

func test_f5_k4a_nothing_known() -> String:
	return await _all_equal({}, Secrets.DEALS, Secrets.PLANS)


func test_f5_k4b_one_is_scholarly() -> String:
	return await _all_equal(_secrets._about_vendex(1, 1),
			_secrets._deals_to_vendex(["canto_magica", "forbidden_arts"]), Secrets.PLANS)


## Equal to each other. From K4b they differ in one line of one card.
func test_f5_k4c_one_is_actuative() -> String:
	var changes := _secrets._about_vendex(1, 1)
	var deals := _secrets._deals_to_vendex(["grand_councilor"])
	var problem := await _all_equal(changes, deals, Secrets.PLANS)
	if problem != "":
		return problem
	var main := await _screen._open(_secrets._copy(changes, _situations[0], deals[0], [0, 0, 0]))
	for situation: Array in _situations:
		var actuative := _all_texts(main, _secrets._copy(changes, situation, deals[0], [0, 0, 0]))
		var scholarly := _all_texts(main, _secrets._copy(
				changes, situation, Secrets.DEALS[2], [0, 0, 0]))
		var line := actuative[VENDEX_CARD].find("What they want is Actuative.") as int
		if line == -1 or scholarly[VENDEX_CARD][line] != "What they want is Scholarly.":
			problem = "the card of vendex does not say the kind"
			break
		scholarly[VENDEX_CARD][line] = actuative[VENDEX_CARD][line]
		problem = _differs(scholarly, actuative)
		if problem != "":
			problem = "%s: what else differs from K4b: %s" % [situation[0], problem]
			break
	_screen._close(main)
	return problem


func test_f5_k4d_one_is_known() -> String:
	return await _all_equal(_secrets._about_vendex(2, 0),
			_secrets._deals_to_vendex(["canto_magica"]), Secrets.PLANS)


func test_f5_k4e_one_is_finished() -> String:
	var plans := []
	for verum: int in [0, 4]:
		for rutilis: int in [0, 4]:
			plans.append([verum, 5, rutilis])
	return await _all_equal({"finished": [false, true, false]},
			_secrets._deals_to_vendex(["canto_magica"]), plans)


# --- M3 to M5 ---

func test_m3_every_scene_alone_is_given_its_picture_twice() -> String:
	var errors := Shared.ErrorLog.new()
	OS.add_logger(errors)
	var seen := {}
	var problem := ""
	for row: Array in _pictures():
		seen[row[0]] = true
		problem = await _twice(row[0], row[1])
		if problem == "" and not errors.messages.is_empty():
			problem = "errors: %s" % [errors.messages]
		if problem != "":
			problem = "%s: %s" % [row[0], problem]
			break
	OS.remove_logger(errors)
	if problem != "":
		return problem
	for scene in _scenes():
		if not seen.has(scene):
			return "%s was not tried" % scene
	return ""


func test_m4_the_scenes_are_those_of_the_table() -> String:
	var found := _scenes()
	for scene in SCENES:
		if scene not in found:
			return "%s is missing" % scene
		if not FileAccess.file_exists("res://scripts/ui/%s.gd" % scene.get_file()):
			return "%s has no script of its name" % scene
	for scene in found:
		if scene not in SCENES and not scene.begins_with(PART_OF_ACTIONS):
			return "%s is not in the table" % scene
	return ""


func test_m5_reading_changes_nothing() -> String:
	var main := await _screen._open()
	var problem := ""
	for page in PAGES:
		var session := _at(page)
		var game := session._game
		if not _is_at(session, page):
			problem = "it is %s" % session.picture()["page"]
		var before := game.snapshot()
		if not before.has("rng_state"):
			problem = "the snapshot has no generator"
		main.session = session
		main.show_page()
		await Wide.frames(2)
		var texts := _read(main, page not in BEFORE_THE_SEASONS)
		await Wide.frames(1)
		if texts[0].is_empty():
			problem = "there is nothing to read"
		if game.snapshot() != before:
			problem = "the state or the generator has changed"
		if session._game != game or not _is_at(session, page):
			problem = "the page has changed"
		if problem != "":
			problem = "%s: %s" % [page, problem]
			break
	_screen._close(main)
	return problem


# --- helpers for F5 ---

## Whether every text is the same for every deal with every set of plans, at every step.
func _all_equal(changes: Dictionary, deals: Array, plans: Array) -> String:
	var errors := Shared.ErrorLog.new()
	OS.add_logger(errors)
	var main := await _screen._open(_secrets._copy(
			changes, _situations[0], deals[0], plans[0]))
	var problem := ""
	for situation: Array in _situations:
		var first := []
		for deal: Array in deals:
			for plan: Array in plans:
				var texts := _all_texts(main, _secrets._copy(changes, situation, deal, plan))
				if first.is_empty():
					first = texts
				if problem == "" and _differs(first, texts) != "":
					problem = "%s, Agendas %s, plans %s: %s" % [
							situation[0], deal, plan, _differs(first, texts)]
		# Lets what was replaced be freed.
		await Wide.frames(1)
	_screen._close(main)
	OS.remove_logger(errors)
	if problem == "" and not errors.messages.is_empty():
		problem = "errors: %s" % [errors.messages.slice(0, 3)]
	return problem


func _all_texts(main: Main, game: Game) -> Array:
	main.session.use_game(game)
	main.show_page()
	return _read(main, true)


## Every text on the whole screen, and again with the card of each rival open.
static func _read(main: Main, cards: bool) -> Array:
	var all := [Alone.texts(main)]
	if not cards:
		return all
	var card: RivalCard = main.get_node("Card").get_child(0)
	for rival in Balance.RIVALS:
		main.handle("open_card", [rival])
		var texts := Alone.texts(main)
		if not card.is_visible_in_tree() or main.session._library.rival_name(rival) not in texts:
			push_error("the card of %s is not open" % rival)
		all.append(texts)
		main.handle("close_card", [])
	return all


## The first text that is not equal, or "".
static func _differs(one: Array, other: Array) -> String:
	for part in one.size():
		for i in maxi(one[part].size(), other[part].size()):
			var texts := [one, other].map(func(all: Array) -> String:
					return all[part][i] if i < all[part].size() else "nothing")
			if texts[0] != texts[1]:
				return "%s '%s' and '%s'" % [
					"on the page" if part == 0 else "with the card of %s" % Balance.RIVALS[part - 1],
					texts[0], texts[1]]
	return ""


# --- helpers for M3 to M5 ---

## The scenes there are, by their path under scenes/ without the ending.
static func _scenes(folder: String = "") -> Array[String]:
	var found: Array[String] = []
	var path := "res://scenes/" + folder
	for file in DirAccess.get_files_at(path):
		found.append(folder + file.trim_suffix(".tscn"))
	for inner in DirAccess.get_directories_at(path):
		found.append_array(_scenes(folder + inner + "/"))
	return found


## A session at that page.
func _at(page: String) -> Session:
	var session := Session.new(SEED)
	match page:
		"title":
			pass
		"origin":
			session.begin("Ada")
		"scene", AFTER, "order", "agenda":
			for turn in 20:
				if turn > 0 and _is_at(session, page):
					break
				var next := GameFixtures.first_available(session._game)
				session.send(next["command"], next["args"])
		"council":
			session.use_game(GameFixtures.game("C", {"motion": "archive"}))
		"council_result":
			session.use_game(GameFixtures.game("C", {"motion": "archive"}))
			session.send("vote", ["for"])
		"tribunal":
			session.use_game(GameFixtures.game("T", {"sitting": true}))
		"tribunal_result":
			session.use_game(GameFixtures.game("T", {"sitting": true, "regard": [1, 1, 1]}))
			session.send("call_vote", [])
		"event":
			session.use_game(Game.from_state(Parts.with_challenge(EVENT)))
		"event_result":
			session.use_game(Game.from_state(Parts.with_challenge(EVENT)))
			session.send("answer_event", [EVENT + ":0", 1])
		"opportunity":
			var others := Fixtures.data().challenges.map(
					func(challenge: Dictionary) -> String: return challenge["id"])
			others.erase(OPPORTUNITY)
			session.use_game(GameFixtures.game("C", {"motion": "archive", "challenges_drawn": others}))
			session.send("vote", ["for"])
			session.next_page()
		"delegate", "stance":
			session.use_game(GameFixtures.game("G", {"step": page}))
		"actions":
			session.use_game(GameFixtures.game("G",
					{"table": [OPPORTUNITY], "challenges_drawn": [OPPORTUNITY]}))
		"rivals", "income":
			session.use_game(GameFixtures.game("G", {"step": "stance"}))
			session.send("choose_stance", ["wary", ""])
			if page == "income":
				session.next_page()
		"action_result", "ending":
			session.use_game(_endings._before("agenda_completed"))
			session.send("act", ["further_agenda", "", Endings.BOOSTS])
			if page == "ending":
				session.next_page()
	return session


static func _is_at(session: Session, page: String) -> bool:
	var picture := session.picture()
	var closing: bool = picture["setup"].get("step", "") == ScenePage.AFTER
	if picture["page"] == "scene":
		return page == (AFTER if closing else "scene")
	return picture["page"] == page


## For each scene one or more pictures, as [scene, picture].
func _pictures() -> Array:
	var rows := [["main", {}], ["ui/order_badge", {}]]
	for page in PAGES:
		var picture := _at(page).picture()
		rows.append(["ui/%s_page" % Main.SCENE_OF[picture["page"]], picture])
		if page in BEFORE_THE_SEASONS:
			continue
		for panel: String in ["top_bar", "wizard_panel", "arenas_panel", "log_panel", "seats"]:
			rows.append(["ui/" + panel, picture])
		rows.append(["ui/rival_card", picture.merged({"card": "vendex"})])
	var endings := FileAccess.get_file_as_string("res://assets/data/endings.json")
	rows.append(["ui/fault_page", Session.new(SEED, {
		"endings": endings.replace("\"expelled\"", "\"thrown_out\""),
	}).picture()])
	rows.append_array(_components())
	return rows


## The smaller pictures that the comments at the top of the components describe.
func _components() -> Array:
	var event := _at("event").picture()
	var library: Library = event["library"]
	var approaches := EventPage.approaches(library, event["event"])
	var result := _at("event_result").picture()
	var from: int = result["page_from"]
	var vote := GameFixtures.game("N", {"agenda": "grand_councilor", "steps": 4})
	var council_vote: Dictionary = vote.actions().filter(
			func(entry: Dictionary) -> bool: return entry.has("vote"))[0]
	return [
		["ui/roll_panel", approaches[0].merged({"library": library})],
		["ui/approach_list", {"library": library, "approaches": approaches}],
		["ui/approach_list", {"library": library, "approaches": approaches, "read_only": true}],
		["ui/result_panel", {
			"library": library, "log": result["view"]["log"],
			"places": range(from, from + result["page_entries"].size()),
			"title": library.approach_label(EVENT, 0),
			"text": library.approach_result(EVENT, 0, true),
		}],
		["ui/vote_table", {
			"library": library, "question": "Is there cake?",
			"seats": OrderStyle.ORDERS.keys().map(func(order: String) -> Dictionary: return {
				"order": order, "role": "rival" if order in Balance.RIVALS else "unled",
				"side": "For", "votes": 1, "why": "Likes it",
				"options": [{"text": "More", "id": "nudge", "args": [order],
						"available": false, "reason": "Not today."}],
			}),
		}],
		["ui/actions_vote", {
			"library": library, "view": vote.view(), "entry": council_vote, "reason": "",
		}],
		["ui/actions_choices", {
			"prompt": "Which?", "columns": 2, "chosen": "one", "options": [
				{"key": "one", "text": "One", "reason": ""},
				{"key": "two", "text": "Two", "reason": "Not today."},
			],
		}],
	]


## Loads the scene alone and shows the picture twice.
func _twice(scene: String, picture: Dictionary) -> String:
	var packed: PackedScene = load(SCENE_PATH % scene)
	var once := []
	var again := []
	if scene == "main":
		var main := await _screen._open(_at("actions")._game)
		once = Alone.texts(main)
		main.show_page()
		await Wide.frames(2)
		again = Alone.texts(main)
		_screen._close(main)
	elif scene == "ui/order_badge":
		# It has no present(): the one thing it shows is given to show_order().
		var badge: OrderBadge = packed.instantiate()
		Alone.root().add_child(badge)
		for full_name: String in ["", "Ordo Vendex"]:
			badge.show_order("vendex", full_name)
			once.append_array(Alone.texts(badge))
			badge.show_order("vendex", full_name)
			again.append_array(Alone.texts(badge))
		badge.free()
	else:
		var given := picture.duplicate(true)
		var part: Control = packed.instantiate()
		Alone.root().size = Screen.OPENS_AT
		Alone.root().add_child(part)
		# Later, as a container would, because the log keeps to the edge it is anchored to.
		part.set_deferred("size", Vector2(660, 492))
		part.call("present", picture)
		await Wide.frames(2)
		once = Alone.texts(part)
		part.call("present", picture)
		await Alone.frame()
		again = Alone.texts(part)
		part.free()
		Alone.root().size = Vector2i(64, 64)
		if picture != given:
			return "the picture was changed"
	if once.is_empty():
		return "there is no text"
	return "" if once == again else "first %s, then %s" % [once, again]

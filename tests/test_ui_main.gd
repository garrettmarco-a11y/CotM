extends RefCounted
## The whole screen through its window: the checks A1, A3, A7, C2 to C4, D1 to D5, J3 and
## J4 of hub/specs/play-screen.md, and a game from the title to an ending.
##
## The actions page is built by another order. These tests hold with and without it:
## where the actions have to be passed, the session ends them.

const MainScene := preload("res://scenes/main.tscn")
const Alone := preload("res://tests/test_ui_agenda_page.gd")
const Wide := preload("res://tests/test_ui_wizard_panel.gd")
const Parts := preload("res://tests/test_ui_roll_panel.gd")

const SEED := 7
const OPENS_AT := Vector2i(1280, 720)
const SMALLEST := Vector2i(1024, 576)
const COMMIT := "RollPanel/Lines/Foot/Commit"
const NUMBERS := "RollPanel/Lines/Boosts/Numbers"
const MOST_CLICKS := 600
## The size each page was built for.
const WHOLE := Vector2(1280, 684)
const SETUP := Vector2(660, 684)
const VOTE := Vector2(660, 544)
const UNDER_SEATS := Vector2(660, 492)
const SIZES := {
	"title": WHOLE, "origin": WHOLE, "fault": WHOLE,
	"scene": SETUP, "order": SETUP, "agenda": SETUP,
	"council": VOTE, "council_result": VOTE, "tribunal": VOTE, "tribunal_result": VOTE,
}
const READING: Array[String] = [
	"income", "rivals", "opportunity", "event_result", "council_result", "tribunal_result",
]


# --- the frame ---

func test_a1_the_parts_do_not_overlap_in_any_window() -> String:
	var main := await _open()
	var problem := ""
	# Without the strip of seats, with it, and before the seasons.
	var games := [
		GameFixtures.game("C", {"motion": "archive"}), GameFixtures.game("G", {"step": "delegate"}),
		null,
	]
	for game: Game in games:
		if game == null:
			main.session.start_over()
		else:
			main.session.use_game(game)
		main.show_page()
		for window: Vector2i in [OPENS_AT, SMALLEST, Vector2i(1024, 768), Vector2i(1920, 1080),
				Vector2i(2560, 1080)]:
			_root().size = window
			await Wide.frames(2)
			var size := _root().get_visible_rect().size
			if size.x < OPENS_AT.x or size.y < OPENS_AT.y:
				problem = "the layout is %s in %s" % [size, window]
			var wrong := _overlaps(main)
			if wrong != "":
				problem = "in %s: %s" % [window, wrong]
	_close(main)
	return problem


func test_a3_the_smallest_window() -> String:
	var main := await _open()
	var got := _root().min_size
	_close(main)
	return "" if got == SMALLEST else "it is %s" % got


func test_a7_start_over_asks_first() -> String:
	var main := await _open(GameFixtures.game("G", {"step": "delegate"}))
	var before := main.session._game.snapshot()
	var shown := _texts(main)
	await _click(main.get_node("TopBar/Bar/StartOver"))
	var asked := "Leave this game? It is not saved." in _texts(main)
	await _click(main.get_node("TopBar/Question/GoOn"))
	var problem := ""
	if not asked or _page(main) != "delegate" or _texts(main) != shown:
		problem = "it does not go on with the same page"
	if main.session._game.snapshot() != before:
		problem = "the game has changed"
	await _start_over(main)
	if problem == "" and _page(main) != "title":
		problem = "the page is %s" % _page(main)
	_close(main)
	return problem


# --- which page follows ---

func test_c2_a_vote_and_then_an_opportunity() -> String:
	var others := Fixtures.data().challenges.map(
			func(challenge: Dictionary) -> String: return challenge["id"])
	others.erase("koinon_price")
	var main := await _open(GameFixtures.game("C", {"motion": "archive", "challenges_drawn": others}))
	await _click(_button(main, "for"))
	var got := await _read_on(main)
	_close(main)
	return _differs(got, ["council_result", "opportunity", "delegate"])


func test_c3_a_season_ends_and_nobody_did_anything() -> String:
	for scrutiny: int in [0, Balance.TRIBUNAL_SCRUTINY]:
		var main := await _open(GameFixtures.game("G", {
			"step": "stance", "finished": [true, true, true], "regard": [0, 0, 0],
			"scrutiny": scrutiny, "influence": 0,
		}))
		await _click(_forward(main)[3])
		var title: String = _shown(main).get_node("Parts/Title").text
		var got := await _read_on(main)
		_close(main)
		var want := ["rivals", "income", "council" if scrutiny == 0 else "tribunal"]
		if got != want or title != "How season 2 ended":
			return "with Scrutiny %d: %s, %s" % [scrutiny, title, _differs(got, want)]
	return ""


func test_c4_the_last_season_has_no_stance() -> String:
	var main := await _open(GameFixtures.game("G", {"season": Balance.SEASONS}))
	main.handle("end_actions", [])
	var way: String = _forward(main)[0].text
	var got := await _read_on(main)
	var beside := (main.get_node("WizardPanel") as Control).visible and (
			main.get_node("LogPanel") as Control).visible
	_close(main)
	if way != "See how it ends" or not beside:
		return "the way on is '%s', or the sides are gone" % way
	return _differs(got, ["rivals", "ending"])


# --- before the seasons ---

func test_d1_back_keeps_the_typed_name() -> String:
	var main := await _open()
	var first := _page(main)
	_shown(main).get_node("Parts/Body/NameField").text = "Ada"
	await _click(_button(main, "Begin"))
	var second := _page(main)
	await _click(_button(main, "Back"))
	var got := [first, second, _page(main), _shown(main).get_node("Parts/Body/NameField").text]
	_close(main)
	return _differs(got, ["title", "origin", "title", "Ada"])


func test_d2_both_origins_to_the_agenda() -> String:
	var library := Session.new(SEED)._library
	var origins: Array = Fixtures.data().origins["origins"]
	for place: int in origins.size():
		var want := ["title", "origin"]
		for id: String in origins[place]["scenes"]:
			want.append("%s: %s" % [library.scene_title(id), "\n\n".join(library.scene_text(id))])
			if not library.scene_after(id).is_empty():
				want.append("%s: %s" % [library.scene_title(id),
						"\n\n".join(library.scene_text(id) + library.scene_after(id))])
		want.append_array(["order", "agenda"])
		var main := await _open()
		var got := []
		for step in want.size():
			var page := _page(main)
			if page == "scene":
				page = "%s: %s" % [_shown(main).get_node("Parts/Title").text,
						_shown(main).get_node("Parts/Body").text]
			got.append(page)
			if page == "agenda":
				break
			await _click(_forward(main)[place if page == "origin" else 0])
		_close(main)
		if got != want or got.any(func(text: String) -> bool: return text.contains("{")):
			return "%s: %s" % [origins[place]["id"], _differs(got, want)]
	return ""


func test_d3_a_name_is_shown_as_it_was_typed() -> String:
	var typed := "{kem} [b]x[/b]"
	var main := await _open()
	_shown(main).get_node("Parts/Body/NameField").text = typed
	await _click(_button(main, "Begin"))
	await _click(_forward(main)[0])
	var got := [_page(main), main.get_node("WizardPanel/Scroll/Parts/NameText").text,
			main.get_node("WizardPanel").is_visible_in_tree()]
	_close(main)
	return _differs(got, ["scene", typed, true])


func test_d4_a_choice_raises_the_trait_it_names() -> String:
	var seen := 0
	for origin in 2:
		for choice in 3:
			var main := await _open()
			await _click(_button(main, "Begin"))
			await _click(_forward(main)[origin])
			while _page(main) == "scene":
				var ways := _forward(main)
				if ways.size() == 1:
					await _click(ways[0])
					continue
				var before := _traits(main)
				var words: String = ways[choice].text
				await _click(ways[choice])
				var after := _traits(main)
				for id: String in before:
					var named: bool = words.ends_with("(+1 %s)" % id)
					if after[id] - before[id] != int(named):
						_close(main)
						return "'%s' leads from %s to %s" % [words, before, after]
				seen += 1
			_close(main)
	return "" if seen == 18 else "%d choices were made" % seen


func test_d5_a_fault_in_the_endings() -> String:
	var text := FileAccess.get_file_as_string("res://assets/data/endings.json")
	var broken := text.replace("\"expelled\"", "\"thrown_out\"")
	var main := await _open(null, Session.new(SEED, {"endings": broken}))
	var got := [_page(main), _forward(main).map(func(way: Button) -> String: return way.text)]
	var shown: String = _shown(main).get_node("Parts/Faults").text
	var begin := _texts(main).has("Begin")
	# There is no game to begin, whatever is pressed.
	await _start_over(main)
	got.append(_page(main))
	_close(main)
	if not shown.contains("'expelled' is missing") or begin:
		return "the page says %s" % shown
	return _differs(got, ["fault", ["Quit"], "fault"])


# --- a rival's card ---

func test_a_card_over_an_open_roll_panel() -> String:
	var main := await _open(Game.from_state(Parts.with_challenge("sealed_granary")))
	var list := await _open_roll(main)
	var before := _roll(list)
	var state := main.session._game.snapshot()
	var problem := "" if before[1] == "1" else "no boost is chosen: %s" % [before]
	for way: String in ["click", "escape"]:
		await _click(main.get_node("Seats/vendex/Plate"))
		var card: Control = main.get_node("Card").get_child(0)
		if not card.visible or card.get_node("Parts/Head/Name").text != "Hesh-Karu":
			problem = "the card is not open"
		if card.size != VOTE:
			problem = "the card is %s" % card.size
		# Nothing under the card can be reached, with the mouse or with the keyboard.
		await Alone.click(list.get_node(COMMIT))
		for press in 12:
			await Wide.press(KEY_TAB)
			var focused := _root().gui_get_focus_owner()
			if focused == null or main.get_node("Page").is_ancestor_of(focused):
				problem = "Tab leads to %s" % focused
		if way == "click":
			await _click(card.get_node("Parts/Head/Close"))
		else:
			await Wide.press(KEY_ESCAPE)
			await Wide.frames(2)
		if card.visible or _roll(list) != before:
			problem = "after %s: %s, before %s" % [way, _roll(list), before]
		if _root().gui_get_focus_owner() != main.get_node("Seats/vendex/Plate"):
			problem = "the focus is not where it was"
	if main.session._game.snapshot() != state:
		problem = "the game has changed"
	await _click(list.get_node(COMMIT))
	var rolled: Array = main.session._game.view()["log"].filter(
			func(entry: Dictionary) -> bool: return entry["kind"] == "roll")
	if problem == "" and (_page(main) != "event_result" or rolled[0]["result"]["boosts"] != 1):
		problem = "the boost is not in the roll"
	_close(main)
	return problem


func test_a_card_closes_when_a_command_changes_the_game() -> String:
	var main := await _open(GameFixtures.game("G", {"step": "delegate", "aether": 10}))
	await _click(main.get_node("Seats/verum/Plate"))
	var card: Control = main.get_node("Card").get_child(0)
	main.handle("delegate", ["aether"])
	await Wide.frames(2)
	var problem := "" if card.visible and _page(main) == "delegate" else "a refusal closes it"
	main.handle("delegate", ["resources"])
	await Wide.frames(2)
	if card.visible or _page(main) != "actions":
		problem = "it is still open"
	_close(main)
	return problem


# --- starting over ---

func test_j3_start_over_in_the_middle() -> String:
	var main := await _open()
	var problem := ""
	for place: String in ["scene", "roll", "reading", "card"]:
		match place:
			"scene":
				await _click(_button(main, "Begin"))
				await _click(_forward(main)[1])
				await _click(_forward(main)[0])
			"roll":
				await _use(main, Game.from_state(Parts.with_challenge("sealed_granary")))
				await _open_roll(main)
			"reading":
				await _use(main, GameFixtures.game("G", {"step": "stance"}))
				await _click(_forward(main)[0])
				await _click(main.get_node("LogPanel/Parts/Resize"))
				if main.session._pages.size() < 2:
					problem = "no page waits"
			"card":
				await _use(main, GameFixtures.game("G", {"step": "delegate"}))
				await _click(main.get_node("Seats/rutilis/Plate"))
		await _start_over(main)
		if _page(main) != "title" or main.get_node("Card").get_child(0).visible:
			problem = "in %s: the page is %s, or a card is open" % [place, _page(main)]
		if _shown(main).get_node("Parts/Body/NameField").text != "Maren Tallis":
			problem = "in %s: the name is not the default one" % place
		if main.get_node("LogPanel").size.y != 140:
			problem = "in %s: the log is still large" % place
		# A new game goes as usual.
		var pages := await _begin(main)
		if pages != ["title", "origin", "scene", "order", "agenda", "income", "council"]:
			problem = "after %s: %s" % [place, pages]
		if _sides(main) != "":
			problem = "after %s: %s" % [place, _sides(main)]
		if place == "roll":
			await _use(main, Game.from_state(Parts.with_challenge("sealed_granary")))
			if _shown(main).get_node("Parts/Body/Lines/Approaches/RollPanel").visible:
				problem = "the roll panel is still open"
		if problem != "":
			break
	_close(main)
	return problem


func test_j4_nothing_is_left_behind() -> String:
	var main := await _open()
	var games := [
		GameFixtures.game("T", {"step": "stance", "motions_drawn": [], "survived": 1}),
		GameFixtures.game("C", {"motion": "archive", "kem": [3, 1, 2, 0]}),
		Game.from_state(Parts.with_challenge("sealed_granary")),
	]
	var counts := {}
	for time in 20:
		if time % 4 != 0:
			await _use(main, games[time % 4 - 1])
		await _start_over(main)
		counts[(Engine.get_main_loop() as SceneTree).get_node_count()] = true
	_close(main)
	return "" if counts.size() == 1 else "the numbers of nodes are %s" % [counts.keys()]


# --- a whole game ---

## Two games, so that every page is seen that this can lead to.
func test_from_the_title_to_an_ending() -> String:
	var seen := {}
	for game_seed: int in [4, 16]:
		var problem := await _play(game_seed, seen)
		if problem != "":
			return "with seed %d, %s" % [game_seed, problem]
	for page: String in ["title", "origin", "scene", "order", "agenda", "income", "council",
			"council_result", "event", "event_result", "opportunity", "delegate", "stance", "rivals",
			"tribunal", "tribunal_result", "ending"]:
		if not seen.has(page):
			return "%s was not seen" % page
	return ""


## Everything is clicked through the window. The buttons are chosen by a generator of the
## test's own, one that moves on one time in three. The pages are added to `seen`.
func _play(game_seed: int, seen: Dictionary) -> String:
	var main := await _open(null, Session.new(game_seed))
	var chooser := RandomNumberGenerator.new()
	chooser.seed = game_seed
	var problem := ""
	for click in MOST_CLICKS:
		var page := _page(main)
		seen[page] = true
		problem = _sides(main)
		if problem == "" and page != "actions":
			problem = _right_page(main)
		if problem != "" or page == "ending":
			break
		if page == "actions":
			main.handle("end_actions", [])
			await Wide.frames(2)
			continue
		var ways := _forward(main)
		var others := Alone.buttons(_shown(main)).filter(func(button: Button) -> bool:
				return not (button.disabled or button in ways or button.name in [&"Quit", &"Back"]))
		if others.is_empty() or chooser.randi_range(1, 3) == 1:
			others = ways
		await _click(others[chooser.randi_range(0, others.size() - 1)])
	if problem != "":
		problem = "on %s: %s" % [_page(main), problem]
	elif _page(main) != "ending":
		problem = "no ending was reached"
	_close(main)
	return problem


## From the title to the first event or opportunity without the mouse.
func test_the_keyboard_alone_is_enough() -> String:
	var main := await _open()
	var problem := ""
	for turn in 20:
		if main.session._game.view()["step"] == "actions":
			break
		var wanted: Button = _forward(main)[0]
		var presses := 0
		while _root().gui_get_focus_owner() != wanted and presses < 60:
			await Wide.press(KEY_TAB)
			presses += 1
		if presses == 60:
			problem = "on %s Tab does not reach '%s'" % [_page(main), wanted.text]
			break
		if presses > 0 and _page(main) in READING:
			problem = "on %s the focus is not on what moves on" % _page(main)
		await Wide.press(KEY_ENTER)
		await Wide.frames(2)
	if problem == "" and main.session._game.view()["step"] != "actions":
		problem = "it stopped on %s" % _page(main)
	_close(main)
	return problem


# --- what is right at any moment ---

## The page is where and as large as it should be, can be left, and has the focus.
func _right_page(main: Main) -> String:
	var page := _page(main)
	var shown := _shown(main)
	if shown.size != SIZES.get(page, UNDER_SEATS):
		return "it is %s" % shown.size
	if _forward(main).is_empty():
		return "there is no way forward"
	var focused := _root().gui_get_focus_owner()
	if focused == null or not main.is_ancestor_of(focused):
		return "nothing has the focus"
	if main.get_node("Page").get_children().filter(
			func(other: Control) -> bool: return other.visible) != [shown]:
		return "another page is in sight"
	return _overlaps(main)


## What the top bar and the sides show is what the rules say now, and the season and the
## step are those of the page.
func _sides(main: Main) -> String:
	var page := _page(main)
	var game := main.session._game
	var view := game.view()
	var now: Control = main.get_node("TopBar/Bar/Now")
	if view["season"] == 0:
		for part: String in ["LogPanel", "ArenasPanel", "Seats", "TopBar/Bar/Now"]:
			if main.get_node(part).is_visible_in_tree():
				return "%s is there before the seasons" % part
		var made: bool = not view["wizard"].is_empty()
		return "" if main.get_node("WizardPanel").visible == made else "the wizard is %s" % made
	var season: int = view["season"]
	if page == "rivals" and view["ending"] == "":
		season -= 1
	var wizard: Dictionary = view["wizard"]
	var parts := "WizardPanel/Scroll/Parts/"
	var rows := [
		[now.get_node("SeasonText"), "Season %d of %d" % [season, Balance.SEASONS]],
		[now.get_node("ActionsText"), "Actions left %d" % view["actions_left"]],
		[now.get_node("InfluenceText"), "Influence %d" % view["influence"]],
		[now.get_node("ScrutinyText"), "Scrutiny %d of 6" % view["scrutiny"]["value"]],
		[main.get_node(parts + "Watched/ScrutinyText"),
				"Scrutiny %d of 6" % view["scrutiny"]["value"]],
		[main.get_node(parts + "Stance/StanceText"), "Stance: %s" % view["stance"].capitalize()],
		[main.get_node(parts + "Traits/foresight"), "Foresight %d" % wizard["foresight"]],
		[main.get_node(parts + "Traits/magery"), "Magery %d" % wizard["magery"]],
		[main.get_node(parts + "Backgrounds/aether"), "Æther %d" % wizard["aether"]],
		[main.get_node(parts + "Backgrounds/prestige"), "Prestige %d" % wizard["prestige"]],
		[main.get_node(parts + "Backgrounds/resources"), "Resources %d" % wizard["resources"]],
	]
	for row: Array in rows:
		if row[0].text != row[1] or not row[0].is_visible_in_tree():
			return "expected '%s', got '%s'" % [row[1], row[0].text]
	var step: String = view["ending_step"] if page == "ending" else Pages.STEP_OF[page]
	for label: Label in now.get_node("Steps").get_children():
		if (label.theme_type_variation == &"") != (label.name == step):
			return "the step %s is marked wrongly" % label.name
	for report: Dictionary in game.arenas():
		var line: Node = main.get_node("ArenasPanel/Parts/Rows/%s" % report["id"]).get_child(0)
		var numbers := line.get_children().slice(-4).map(
				func(column: Node) -> int: return column.get_child(0).text.to_int())
		if numbers != report["influence"].values():
			return "%s has %s, not %s" % [report["id"], numbers, report["influence"]]
	for rival: Dictionary in view["rivals"]:
		var note: Label = main.get_node("Seats/%s/Lines/Parts/Second/Note" % rival["id"])
		if note.text != "Regard %d" % rival["regard"]:
			return "%s has '%s'" % [rival["id"], note.text]
	var lines := main.get_node("LogPanel/Parts/Body/Lines").get_children().filter(
			func(line: Label) -> bool: return line.theme_type_variation == &"SideLabel")
	return "" if lines.size() == view["log"].size() else "the log has %d lines" % lines.size()


## Of the parts in sight, two that overlap or one outside the window.
func _overlaps(main: Main) -> String:
	var window := _root().get_visible_rect()
	var rects := {}
	for part: String in ["TopBar", "WizardPanel", "ArenasPanel", "LogPanel", "Seats"]:
		if main.get_node(part).visible:
			rects[part] = main.get_node(part).get_global_rect()
	rects["Page"] = _shown(main).get_global_rect()
	for part: String in rects:
		if not window.encloses(rects[part]):
			return "%s is at %s" % [part, rects[part]]
		for other: String in rects:
			if other != part and rects[part].intersects(rects[other]):
				return "%s at %s lies over %s at %s" % [part, rects[part], other, rects[other]]
	return ""


# --- helpers ---

## The main scene in a window of 1280 by 720, with that game or at the title.
func _open(game: Game = null, session: Session = null) -> Main:
	_root().size = OPENS_AT
	var main: Main = MainScene.instantiate()
	main.session = Session.new(SEED) if session == null else session
	if game != null:
		main.session.use_game(game)
	_root().add_child(main)
	await Wide.frames(3)
	return main


## Leaves the window as the other tests expect it.
func _close(main: Main) -> void:
	main.free()
	_root().min_size = Vector2i.ZERO
	_root().size = Vector2i(64, 64)


func _use(main: Main, game: Game) -> void:
	main.session.use_game(game)
	main.show_page()
	await Wide.frames(2)


func _page(main: Main) -> String:
	return main.session.picture()["page"]


func _shown(main: Main) -> Control:
	return main._pages.get(Main.SCENE_OF[_page(main)], main.get_node("Page"))


func _texts(main: Main) -> Array:
	return Alone.texts(main)


func _button(main: Main, id: String) -> Button:
	return _shown(main).find_child(id, true, false)


## The buttons in sight, and not disabled, that move on.
func _forward(main: Main) -> Array:
	return Alone.buttons(_shown(main)).filter(func(button: Button) -> bool:
			return button.is_in_group("forward") and not button.disabled)


## Through the window, after scrolling to it.
func _click(button: Button) -> void:
	var around := button.get_parent()
	while around != null:
		if around is ScrollContainer:
			around.ensure_control_visible(button)
		around = around.get_parent()
	await Wide.frames(1)
	await Alone.click(button)
	await Wide.frames(2)


func _start_over(main: Main) -> void:
	await _click(main.get_node("TopBar/Bar/StartOver"))
	await _click(main.get_node("TopBar/Question/Confirm"))


## Presses Continue until there is a choice or the game has ended. Every page on the way.
func _read_on(main: Main) -> Array:
	var pages := [_page(main)]
	while _page(main) in READING and pages.size() < 9:
		await _click(_forward(main)[0])
		pages.append(_page(main))
	return pages


## From the title to the first Council by the first way each time. Each page once.
func _begin(main: Main) -> Array:
	var pages := [_page(main)]
	for click in 20:
		if pages[-1] == "council":
			break
		await _click(_forward(main)[0])
		if _page(main) != pages[-1]:
			pages.append(_page(main))
	return pages


## The first approach of the event, with 1 boost chosen.
func _open_roll(main: Main) -> ApproachList:
	var list: ApproachList = _shown(main).get_node("Parts/Body/Lines/Approaches")
	await _click(list.find_child("Press", true, false))
	await _click(list.get_node(NUMBERS).get_child(1))
	return list


## Whether it is open, the chosen boosts, and every text.
func _roll(list: ApproachList) -> Array:
	var chosen := ""
	for button: Button in list.get_node(NUMBERS).get_children():
		if button.button_pressed:
			chosen += button.text
	return [list.get_node("RollPanel").is_visible_in_tree(), chosen, Alone.texts(list)]


func _traits(main: Main) -> Dictionary:
	var traits := {}
	for id: String in ["Potence", "Charisma", "Foresight"]:
		traits[id] = main.get_node("WizardPanel/Scroll/Parts/Traits/" + id.to_lower()).text.to_int()
	return traits


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _differs(got: Array, want: Array) -> String:
	return "" if got == want else "expected %s, got %s" % [want, got]

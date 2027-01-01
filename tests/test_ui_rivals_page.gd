extends RefCounted
## The page on which a season ends, alone: sections 4.3, 6.8, 12.1 and E17 of 6.10 of
## hub/specs/play-screen.md, with S5, K3 and K4 of hub/specs/rivals.md. The static
## helpers at the end are also used by test_ui_income_page.gd.

const Shared := preload("res://tests/test_ui_library.gd")
const Alone := preload("res://tests/test_ui_agenda_page.gd")
const PageScene := preload("res://scenes/ui/rivals_page.tscn")
## The centre of the screen without the table.
const SIZE := Vector2(660, 492)

const WORKS := [4, 5, 1, 2]
const FAILS := [1, 1, 2, 3]
## The Agendas as the page would name them.
const TITLES := {
	"canto_magica": "Canto Magica", "forbidden_arts": "Forbidden Arts",
	"imperium": "Imperium", "grand_councilor": "Grand Councilor",
}
const SECRET_WORDS: Array[String] = ["plan", "because", "secret", "hidden", "Scholarly", "Actuative"]

var _library: Library = Library.make(Shared.shipped_data())
var _sent: Array = []


func test_e17_the_worked_step_7() -> String:
	var state := _s5()
	_act_s5(state)
	_next_season(state)
	return await _shows(_picture(state, 5), ["How season 5 ended", "\n".join([
		"Ilvaren puts 1 Influence into the Obsidian Ocelots: 3 to 4.",
		"Ilvaren has finished what they were doing. It was Forbidden Arts. They have a second vote.",
		"They have been down to the lower vault and come back up. They seem well."
				+ " They no longer blink at the same time as other people.",
		"Prestige 3 to 2 (-1): Ilvaren has finished.",
		"Hesh-Karu puts 1 Influence into the Kemish Lowlands: 1 to 2.",
		"Casimir puts 1 Influence into Ordo Indago: 2 to 3.",
		"Ilvaren schemes against you: 4, 2, 6, 1, against your 5, 3, 1, 4, 2"
				+ " (Foresight 3, Guarded +2). 2 successes to 2: it works.",
		"Your Influence in the Kemish Lowlands 3 to 2 (-1): Ilvaren's scheme.",
		"Scrutiny 2 to 3 (+1): Ilvaren's scheme.",
		"Unused Influence 3 to 0 (-3): the season is over.",
		"You no longer lead the Kemish Lowlands. Nobody does.",
		"Casimir now leads Ordo Indago. Nobody did before.",
	]), "The numbers at the sides are already those of season 6.", "Continue"], ["forbidden_arts"])


func test_a_season_in_which_nothing_shows() -> String:
	var state := Fixtures.state("V", {"finished": [true, true, true], "regard": [0, 0, 0],
		"influence": 0, "season": 2})
	state.enter(2, "rivals")
	RivalTurn.run(state)
	_next_season(state)
	var nothing := ["How season 2 ended", "",
		"The numbers at the sides are already those of season 3.", "Continue"]
	return await _shows(_picture(state, 2), nothing)


## The whole log is longer than what the page tells of.
func test_what_was_lost_with_the_season() -> String:
	var state := Fixtures.state("K", {"season": 4, "table": [
		{"id": "alisei_ledger", "seasons_left": 1}, {"id": "koinon_price", "seasons_left": 2}]})
	state.change_background("aether", 2, "action:gather")
	var from := state.game_log.public_count()
	state.enter(4, "rivals")
	_next_season(state)
	return await _shows(_picture(state, 4, from), ["How season 4 ended",
		"Unused Influence 3 to 0 (-3): the season is over.\nGone from the table: %s."
				% _library.challenge_title("alisei_ledger"),
		"The numbers at the sides are already those of season 5.", "Continue"])


func test_a_scheme_that_fails() -> String:
	var state := Fixtures.state("V", {"influence": 0})
	state.enter(3, "rivals")
	RivalTurn.scheme(state, "vendex", FAILS, [4, 2, 3])
	_next_season(state)
	return await _shows(_picture(state, 3), ["How season 3 ended",
		"Hesh-Karu schemes against you: 1, 1, 2, 3, against your 4, 2, 3 (Foresight 3)."
				+ " 0 successes to 1: it fails.",
		"The numbers at the sides are already those of season 4.", "Continue"])


## Who had 3 and who has it afterwards, by the place in a list of Influence.
func test_every_way_the_lead_can_pass() -> String:
	var place := "the Kemish Lowlands"
	var rows := [
		[[3, 0, 0, 0], [3, 3, 0, 0], "You no longer lead %s. Nobody does." % place],
		[[3, 0, 0, 0], [3, 0, 4, 0], "You no longer lead %s. Hesh-Karu does." % place],
		[[0, 3, 0, 0], [0, 2, 0, 0], "Ilvaren no longer leads %s. Nobody does." % place],
		[[0, 3, 0, 0], [4, 3, 0, 0], "Ilvaren no longer leads %s. You do." % place],
		[[0, 3, 0, 0], [0, 3, 0, 4], "Ilvaren no longer leads %s. Casimir does." % place],
		[[2, 0, 0, 0], [3, 0, 0, 0], "You now lead %s. Nobody did before." % place],
		[[0, 0, 0, 2], [0, 0, 0, 3], "Casimir now leads %s. Nobody did before." % place],
		[[3, 0, 0, 0], [5, 4, 0, 0], ""],
		[[1, 0, 0, 0], [2, 2, 0, 0], ""],
	]
	for row: Array in rows:
		var state := Fixtures.state("V", {"kem": row[0], "influence": 0})
		for i in 4:
			state.arenas.change(Arenas.magi()[i], "kem", row[1][i] - row[0][i])
		_next_season(state)
		var page := await _open(_picture(state, 3))
		var got := Alone.texts(page)
		page.free()
		if got[1] != row[2]:
			return "%s to %s: expected '%s', got %s" % [row[0], row[1], row[2], got]
	return ""


## The lead in Kem is lost in the last season too, but no season begins after it.
func test_the_last_season() -> String:
	var state := _s5()
	state.enter(8, "rivals")
	RivalTurn.act(state, "vendex", "kem", FAILS)
	RivalTurn.scheme(state, "verum", WORKS, [5, 3, 1, 1, 2])
	state.set_influence(0, "season_end")
	state.finish("time_up_seated")
	var picture := _picture(state, 8)
	picture["ends_next"] = true
	# As if a season had begun, so that it is the ending that keeps the lead out.
	state.arenas.begin_season()
	picture["arenas"] = ArenaReport.read(state)
	return await _shows(picture, ["How season 8 ended", "\n".join([
		"Hesh-Karu puts 1 Influence into the Kemish Lowlands: 1 to 2.",
		"Ilvaren schemes against you: 4, 5, 1, 2, against your 5, 3, 1, 1, 2"
				+ " (Foresight 3, Guarded +2). 2 successes to 1: it works.",
		"Your Influence in the Kemish Lowlands 3 to 2 (-1): Ilvaren's scheme.",
		"Scrutiny 2 to 3 (+1): Ilvaren's scheme.",
		"Unused Influence 3 to 0 (-3): the season is over.",
	]), "See how it ends"])


## K3c: with the same arenas and the same scheme, how the plans went changes no text.
func test_how_the_plans_went_changes_nothing() -> String:
	var seen := []
	for dice: Array in [WORKS, FAILS]:
		var state := Fixtures.state("V")
		state.enter(3, "rivals")
		RivalTurn.act(state, "verum", "indago", dice)
		RivalTurn.act(state, "vendex", "koinon", dice)
		RivalTurn.act(state, "rutilis", "ocelots", dice)
		_next_season(state)
		var page := await _open(_picture(state, 3))
		seen.append(Alone.texts(page))
		page.free()
		var problem := _tells_secrets(seen[-1], [])
		if problem != "":
			return problem
	return "" if seen[0] == seen[1] else "%s, and then %s" % seen


## Each Agenda finished by a rival is told with its title and text, and no other.
func test_a_finished_agenda_is_the_only_one_named() -> String:
	for agenda: String in TITLES:
		var own := "imperium" if agenda != "imperium" else "canto_magica"
		var others := TITLES.keys().filter(func(id: String) -> bool: return id not in [own, agenda])
		var state := Fixtures.state("V", {
			"agenda": own, "agendas": [others[0], agenda, others[1]], "plan": [0, 4, 3]})
		state.enter(3, "rivals")
		RivalTurn.act(state, "verum", "alisei", WORKS)
		RivalTurn.act(state, "vendex", "alisei", WORKS)
		RivalTurn.act(state, "rutilis", "alisei", WORKS)
		_next_season(state)
		var page := await _open(_picture(state, 3))
		var got := Alone.texts(page)
		page.free()
		var told := "It was %s. They have a second vote.\n%s\n" % [
				TITLES[agenda], _library.agenda_completed(agenda, "rival")]
		if not got[1].contains(told):
			return "%s is not told: %s" % [agenda, got]
		var problem := _tells_secrets(got, [agenda])
		if problem != "":
			return problem
	return ""


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var first := _s5()
	_act_s5(first)
	_next_season(first)
	var second := Fixtures.state("V", {"season": 8})
	second.enter(8, "rivals")
	RivalTurn.act(second, "vendex", "koinon", FAILS)
	second.finish("time_up_seated")
	var last := _picture(second, 8)
	last["ends_next"] = true
	return await presents_anew(PageScene, _picture(first, 5), last)


## Three finish at once, with each three of the Agendas; every opportunity leaves the
## table, and every lead passes on.
func test_the_longest_page_fits_and_scrolls() -> String:
	for own: String in TITLES:
		var page := await _open(_picture(_fullest(own), 7))
		var problem := misfit(page)
		var body: RichTextLabel = page.get_node("Parts/Body")
		var bar := body.get_v_scroll_bar()
		if problem == "" and not (bar.visible and body.get_content_height() > body.size.y):
			problem = "nothing has to be scrolled"
		body.grab_focus()
		await press(KEY_END)
		if problem == "" and (bar.value == 0.0 or bar.value < bar.max_value - bar.page - 1.0):
			problem = "End goes to %f of %f, %f in sight" % [bar.value, bar.max_value, bar.page]
		if problem == "":
			problem = misfit(page)
		page.present(_picture(_fullest(own), 7))
		await Alone.frame()
		if problem == "" and bar.value != 0.0:
			problem = "shown again it begins at %f" % bar.value
		page.free()
		if problem != "":
			return "%s: %s" % [own, problem]
	return ""


func test_continue_is_reached_and_sends_next_page_once() -> String:
	return await goes_on(PageScene, _picture(_fullest("imperium"), 7))


# --- helpers ---

## The position of S5 in rivals.md.
func _s5() -> GameState:
	return Fixtures.state("V", {
		"season": 5, "stance": "guarded", "agenda": "grand_councilor",
		"agendas": ["forbidden_arts", "imperium", "canto_magica"],
		"plan": [4, 2, 3], "regard": [-1, -1, 1], "prestige": 3, "scrutiny": 2,
		"kem": [3, 0, 1, 0], "roth": [0, 0, 2, 0], "ithgar": [0, 0, 1, 0],
		"koinon": [2, 0, 0, 0], "ocelots": [0, 3, 0, 0], "indago": [0, 0, 0, 2],
		"verum": [0, 2, 0, 0], "ars": [3, 0, 0, 2], "vendex": [0, 1, 2, 0],
		"rutilis": [0, 0, 0, 2],
	})


func _act_s5(state: GameState) -> void:
	state.enter(5, "rivals")
	RivalTurn.act(state, "verum", "ocelots", [4, 6, 2, 5])
	RivalTurn.act(state, "vendex", "kem", [1, 4, 3, 2])
	RivalTurn.act(state, "rutilis", "indago", [5, 5, 1, 3])
	RivalTurn.scheme(state, state.rivals.schemer(), [4, 2, 6, 1], [5, 3, 1, 4, 2])


## The end of a season and the start of the next, as the rules do it.
func _next_season(state: GameState) -> void:
	state.set_influence(0, "season_end")
	Challenges.end_season(state)
	state.enter(state.season + 1, "income")
	state.arenas.begin_season()
	state.game_log.add("stance", "player", "stance:wary", {"stance": "wary"})
	Income.run(state)


func _fullest(own: String) -> GameState:
	var table := []
	for challenge: Dictionary in Fixtures.data().challenges:
		if challenge["kind"] == "opportunity":
			table.append({"id": challenge["id"], "seasons_left": 1})
	var changes := {"season": 7, "agenda": own, "plan": [4, 4, 4], "regard": [-3, -3, -3],
		"stance": "guarded", "table": table, "foresight": 5}
	for arena in Balance.ARENAS:
		changes[arena] = [0, 9, 0, 0]
	changes["koinon"] = [10, 0, 9, 0]
	var state := Fixtures.state("V", changes)
	state.enter(7, "rivals")
	for rival in Balance.RIVALS:
		RivalTurn.act(state, rival, "ocelots", WORKS)
	RivalTurn.scheme(state, "verum", [6, 6, 6, 6], [1, 1, 1, 1, 1, 1, 1, 1])
	for arena in Balance.ARENAS:
		state.arenas.change("vendex", arena, 10)
	_next_season(state)
	return state


func _picture(state: GameState, season: int, from: int = 0) -> Dictionary:
	return picture(_library, state, "rivals", season, from)


func _open(shown: Dictionary) -> RivalsPage:
	_sent = []
	return await Alone.open(PageScene, SIZE, shown, _sent)


func _shows(shown: Dictionary, want: Array, named: Array = []) -> String:
	var page := await _open(shown)
	var got := Alone.texts(page)
	page.free()
	return _tells_secrets(got, named) if got == want else "expected %s, got %s" % [want, got]


## Names an Agenda that is not among those `named`, or a word about what is hidden.
func _tells_secrets(texts: Array, named: Array) -> String:
	var all := "\n".join(texts)
	for agenda: String in TITLES:
		if agenda not in named and all.contains(TITLES[agenda]):
			return "it names %s: %s" % [TITLES[agenda], all]
	for word in SECRET_WORDS:
		if all.contains(word):
			return "it says '%s': %s" % [word, all]
	return ""


# --- helpers for both reading pages ---

## The picture of a page that tells of one season's step of the same name. `from` is the
## place of its first entry in the public log.
static func picture(library: Library, state: GameState, step: String, season: int,
		from: int) -> Dictionary:
	var entries := state.game_log.public_entries()
	return {
		"page": step, "page_season": season, "page_from": from, "ends_next": false,
		"page_entries": entries.slice(from).filter(func(entry: Dictionary) -> bool:
				return entry["season"] == season and entry["step"] == step),
		"library": library,
		"view": {
			"season": state.season, "step": state.step, "stance": state.stance,
			"ending": state.ending, "log": entries, "scrutiny": state.scrutiny.snapshot(),
		},
		"arenas": ArenaReport.read(state),
	}


## Shows `first` twice and then `second`, which has to look as on a fresh page.
static func presents_anew(scene: PackedScene, first: Dictionary, second: Dictionary) -> String:
	var untouched := first.duplicate(true)
	var fresh := await Alone.open(scene, SIZE, second, [])
	var want := Alone.texts(fresh)
	fresh.free()
	var page := await Alone.open(scene, SIZE, first, [])
	var once := Alone.texts(page)
	page.call("present", first)
	var twice := Alone.texts(page)
	page.call("present", second)
	var got := Alone.texts(page)
	page.free()
	if once != twice:
		return "the same picture gave %s, then %s" % [once, twice]
	untouched["library"] = first["library"]
	if first != untouched:
		return "the picture was changed"
	if once == want:
		return "the two pictures look the same"
	return "" if got == want else "expected %s, got %s" % [want, got]


## Continue is the one button, is a way forward, and sends its command once.
static func goes_on(scene: PackedScene, shown: Dictionary) -> String:
	var sent := []
	var page := await Alone.open(scene, SIZE, shown, sent)
	var buttons := Alone.buttons(page)
	var problem := ""
	if buttons.size() != 1 or buttons[0].disabled or not buttons[0].is_in_group("forward"):
		problem = "the buttons are %s" % [buttons]
	else:
		# The body can have the focus too, so Tab may need one press more.
		await press(KEY_TAB)
		if page.get_viewport().gui_get_focus_owner() != buttons[0]:
			await press(KEY_TAB)
		if page.get_viewport().gui_get_focus_owner() != buttons[0]:
			problem = "Tab does not reach Continue"
		await Alone.click(buttons[0])
	page.free()
	if problem == "" and sent != [["next_page", []]]:
		problem = "it sent %s" % [sent]
	return problem


## Names what is not wholly inside the page, or a text that is cut off.
static func misfit(page: Control) -> String:
	if page.size != SIZE:
		return "the page is %s, not %s" % [page.size, SIZE]
	for control: Control in Alone.in_sight(page):
		if not page.get_global_rect().grow(0.5).encloses(control.get_global_rect()):
			return "%s is at %s" % [control.name, control.get_global_rect()]
		if control is Label and control.get_visible_line_count() < control.get_line_count():
			return "'%s' is cut off" % control.text
	var body: RichTextLabel = page.get_node("Parts/Body")
	if body.get_content_width() > body.size.x:
		return "the text is %d wide in %f" % [body.get_content_width(), body.size.x]
	return ""


static func press(key: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = pressed
		Alone.root().push_input(event)
	await Alone.frame()

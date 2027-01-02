extends RefCounted
## The ending alone: 4.3, 9.1 and 12.5 of hub/specs/play-screen.md, with H4, H6 and the
## page's part of H3 in 9.4. Reaching the endings through the whole screen is not here.

const PageScene := preload("res://scenes/ui/ending_page.tscn")
const Alone := preload("res://tests/test_ui_agenda_page.gd")
const Wide := preload("res://tests/test_ui_wizard_panel.gd")
const Parts := preload("res://tests/test_ui_roll_panel.gd")
const Pages := preload("res://tests/test_ui_event_page.gd")
const Shared := preload("res://tests/test_ui_library.gd")
## The centre of the screen under the table.
const SIZE := Pages.SIZE

const WON := "agenda_completed"
const TITLES := {
	"canto_magica": "Canto Magica", "forbidden_arts": "Forbidden Arts",
	"imperium": "Imperium", "grand_councilor": "Grand Councilor",
}
const KINDS := {
	"canto_magica": "Scholarly", "forbidden_arts": "Scholarly",
	"imperium": "Actuative", "grand_councilor": "Actuative",
}
const NAMES := {"verum": "Ilvaren Tisk", "vendex": "Hesh-Karu", "rutilis": "Casimir Drault"}
const BLOCKS: Array[String] = ["First", "Second", "Third"]

var _data: Dictionary = Shared.shipped_data()
var _library: Library = Library.make(_data)
var _sent: Array = []


func test_the_whole_page() -> String:
	var state := Fixtures.state("V", {"season": 8, "steps": 3, "plan": [3, 0, 4]})
	var page := await _open(_over(state, "time_up_seated"))
	var got := Alone.texts(page)
	page.free()
	var ending: Dictionary = _data["endings"]["endings"]["time_up_seated"]
	var rivals: Dictionary = _data["endings"]["rivals"]
	return _differs("the page", got, [
		"Still at the table", "\n\n".join(ending["text"]),
		"Maren Tallis of Ordo Ars, in season 8. Imperium, 3 of 4 steps.",
		"You turned down Canto Magica.",
		"Ve", "Ilvaren Tisk", "Canto Magica (Scholarly), 3 of 5, the one you turned down",
		rivals["verum"]["unfinished"],
		"Vx", "Hesh-Karu", "Grand Councilor (Actuative), 0 of 5", rivals["vendex"]["unfinished"],
		"Ru", "Casimir Drault", "Forbidden Arts (Scholarly), 4 of 5",
		rivals["rutilis"]["unfinished"],
		"Start over", "Quit",
	])


func test_h3_each_ending() -> String:
	var rows := [
		[WON, {"season": 5, "steps": 4, "plan": [1, 2, 3]}],
		["time_up_seated", {"season": 8, "plan": [0, 4, 2]}],
		["time_up_rival", {"season": 8, "plan": [2, 0, 1], "finished": [false, true, false]}],
		["expelled", {"season": 4, "plan": [4, 3, 0]}],
	]
	for row: Array in rows:
		var state := Fixtures.state("V", row[1])
		var page := await _open(_over(state, row[0], "kem"))
		var title: String = page.get_node("Parts/Body/Lines/Title").text
		var text := _line(page, "Text")
		var you := _line(page, "You")
		var completed: bool = page.get_node("Parts/Body/Lines/Completed").visible
		var all := "\n".join(Alone.texts(page))
		var problem := ""
		for place in BLOCKS.size():
			if problem == "":
				problem = _rival_differs(page, state, place)
		page.free()
		var ending: Dictionary = _data["endings"]["endings"][row[0]]
		if problem == "":
			problem = _differs("the ending", [title, text], [ending["title"], "\n\n".join(ending["text"])])
		if problem == "" and not you.contains("in season %d. Imperium, " % row[1]["season"]):
			problem = "of the wizard it says: %s" % you
		if problem == "" and completed != (row[0] == WON):
			problem = "the text of a completed Agenda is in the wrong place"
		for agenda: String in TITLES:
			if problem == "" and not all.contains(TITLES[agenda]):
				problem = "%s is not named" % TITLES[agenda]
		if problem != "":
			return "%s: %s" % [row[0], problem]
	return ""


## Each rival, finished and not, with each of the three Agendas left, for each Agenda
## the player can have.
func test_h4_each_rival_with_each_agenda() -> String:
	var page := await _open(_over(Fixtures.state("V"), "expelled"))
	var seen := {}
	var problem := ""
	for own: String in TITLES:
		var left := TITLES.keys()
		left.erase(own)
		for turn in 3:
			var deal := [left[turn], left[(turn + 1) % 3], left[(turn + 2) % 3]]
			for finished: bool in [false, true]:
				var state := Fixtures.state("V", {
					"agenda": own, "agendas": deal, "plan": [turn, turn + 1, turn + 2],
					"finished": [finished, finished, finished],
				})
				page.present(_over(state, "time_up_rival" if finished else "time_up_seated"))
				for place in BLOCKS.size():
					seen["%d %s %s %s" % [place, deal[place], own, finished]] = true
					if problem == "":
						problem = _rival_differs(page, state, place)
	page.free()
	if problem == "" and seen.size() != 4 * 3 * 3 * 2:
		problem = "only %d were tried" % seen.size()
	return problem


func test_h6_the_region_of_imperium() -> String:
	var rows := [
		["roth", "It is Roth."], ["kem", "It is the Kemish Lowlands."], ["ithgar", "It is Ithgar."],
	]
	for row: Array in rows:
		# The most is elsewhere: the page says what the log says, and works out nothing.
		var state := Fixtures.state("V", {"steps": 4, "kem": [5, 0, 0, 0], "roth": [6, 0, 0, 0]})
		var page := await _open(_over(state, WON, row[0]))
		var got := Alone.texts(page).slice(1, 3)
		page.free()
		var problem := _differs(row[0], got, [_completed_text("imperium"), row[1]])
		if problem != "":
			return problem
	return ""


## The same with an entry the rules write themselves.
func test_h6_through_the_rules() -> String:
	var state := Fixtures.state("N", {"agenda": "imperium", "steps": 4, "roth": [4, 0, 0, 0]})
	var preview: Dictionary = Agenda.entries(state)[0]["preview"]
	Agenda.apply(state, "further_agenda", "charisma", Fixtures.all_of(preview, 3, 6))
	if state.ending != WON:
		return "the Agenda was not completed"
	var page := await _open(_picture(state))
	var got := [_line(page, "Region"), _line(page, "You")]
	page.free()
	return _differs("the page", got, [
		"It is Roth.", "Maren Tallis of Ordo Ars, in season 4. Imperium, completed."])


func test_h6_no_region_for_another_agenda() -> String:
	for agenda: String in TITLES:
		if agenda == "imperium":
			continue
		var state := Fixtures.state("V", {"agenda": agenda, "steps": 4, "roth": [6, 0, 0, 0]})
		var page := await _open(_over(state, WON))
		var texts := Alone.texts(page)
		var region: Control = page.get_node("Parts/Body/Lines/Region")
		var shown := region.visible
		page.free()
		if shown or "\n".join(texts).contains("It is Roth") or texts[1] != _completed_text(agenda):
			return "%s: %s" % [agenda, texts]
	return ""


func test_how_far_the_agenda_got() -> String:
	# Agenda, steps, what is said.
	var rows := [
		["canto_magica", 0, "Canto Magica, 0 of 4 steps."],
		["canto_magica", 3, "Canto Magica, 3 of 4 steps."],
		["canto_magica", 4, "Canto Magica, all steps done, and not completed."],
		["grand_councilor", 1, "Grand Councilor, 1 of 4 steps."],
		["grand_councilor", 4, "Grand Councilor, all steps done, and not completed."],
	]
	for row: Array in rows:
		var state := Fixtures.state("V", {"season": 8, "agenda": row[0], "steps": row[1]})
		var page := await _open(_over(state, "time_up_seated"))
		var got := _line(page, "You")
		page.free()
		var problem := _differs(str(row), got,
				"Maren Tallis of Ordo Ars, in season 8. " + row[2])
		if problem != "":
			return problem
	return ""


## Each rival in turn has the one that was turned down, of either kind.
func test_who_had_the_agenda_turned_down() -> String:
	for own: String in ["imperium", "forbidden_arts"]:
		for holder in 3:
			var state := Fixtures.state("V", {"agenda": own})
			var turned_down: String = state.agenda.offered.filter(
					func(id: String) -> bool: return id != own)[0]
			var deal := TITLES.keys().filter(
					func(id: String) -> bool: return id not in [own, turned_down])
			deal.insert(holder, turned_down)
			for place in 3:
				state.rivals.records[place]["agenda"] = deal[place]
			var page := await _open(_over(state, "expelled"))
			var got := [_line(page, "TurnedDown")]
			for place in 3:
				got.append(_line(page, "Colleagues/%s/Work" % BLOCKS[place]).ends_with(
						", the one you turned down"))
			page.free()
			var problem := _differs("%s, place %d" % [own, holder], got, [
				"You turned down %s." % TITLES[turned_down], holder == 0, holder == 1, holder == 2])
			if problem != "":
				return problem
	return ""


func test_a_name_is_plain_text() -> String:
	for wizard_name: String in ["[b]Wren[/b]", "%s {ars} %d"]:
		var state := Fixtures.state("V")
		state.wizard.name = wizard_name
		var page := await _open(_over(state, "expelled"))
		var label := page.get_node("Parts/Body/Lines/You")
		var right: bool = label is Label and label.text.begins_with(wizard_name + " of Ordo Ars, in")
		page.free()
		if not right:
			return "'%s' is not shown as it is" % wizard_name
	return ""


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var first := _over(Fixtures.state("V", {"steps": 4, "finished": [true, false, true]}), WON, "roth")
	var second := _over(Fixtures.state("V", {
		"season": 8, "order": "indago", "agenda": "canto_magica", "steps": 1, "plan": [1, 2, 3],
	}), "expelled")
	var untouched := first.duplicate(true)
	var fresh := await _open(second)
	var want := Alone.texts(fresh)
	fresh.free()
	var page := await _open(first)
	var once := Alone.texts(page)
	page.present(first)
	var twice := Alone.texts(page)
	var body := Pages._body(page)
	body.scroll_vertical = 100
	var scrolled := body.scroll_vertical
	page.present(second)
	var got := Alone.texts(page)
	var at := body.scroll_vertical
	page.free()
	if once != twice:
		return "the same picture gave %s, then %s" % [once, twice]
	if first["view"] != untouched["view"]:
		return "the picture was changed"
	if scrolled == 0 or at != 0:
		return "it was scrolled to %d, and then to %d" % [scrolled, at]
	return _differs("the second", got, want)


## Every ending and Agenda, so the longest texts too. All of it can be read by
## scrolling, also with the keyboard alone.
func test_it_fits_with_the_longest_texts() -> String:
	for ending: String in _data["endings"]["endings"]:
		for own: String in TITLES:
			for finished: bool in [false, true]:
				var state := Fixtures.state("V", {
					"season": 8, "agenda": own, "steps": Balance.AGENDAS[own]["steps"],
					"order": "aedilis", "finished": [finished, finished, finished],
				})
				state.wizard.name = "W".repeat(Balance.NAME_MAX_LENGTH)
				var page := await _open(_over(state, ending, "kem" if own == "imperium" else ""))
				await Wide.frames(2)
				var problem := Pages.misfit(page)
				if problem == "":
					problem = await _unread(page)
				page.free()
				if problem != "":
					return "%s, %s: %s" % [ending, own, problem]
	return ""


func test_both_buttons_are_reached_and_send_once() -> String:
	var page := await _open(_over(Fixtures.state("V"), "expelled"))
	var problem := await Parts.unreached(page)
	var start: Button = page.get_node("Parts/Foot/StartOver")
	var quit: Button = page.get_node("Parts/Foot/Quit")
	if problem == "" and Alone.buttons(page) != [start, quit]:
		problem = "the buttons are %s" % [Alone.buttons(page)]
	if problem == "" and (start.disabled or quit.disabled
			or not start.is_in_group("forward") or quit.is_in_group("forward")):
		problem = "Start over is not the one way forward"
	await Alone.click(start)
	var first := _sent.duplicate()
	await Alone.click(quit)
	page.free()
	if problem != "":
		return problem
	return _differs("what was sent", [first, _sent],
			[[["start_over", []]], [["start_over", []], ["quit", []]]])


# --- helpers ---

## Ends the game as the rules do, and gives the picture of it. `region` is for an
## Agenda that is completed.
func _over(state: GameState, ending: String, region: String = "") -> Dictionary:
	if ending == WON:
		state.agenda.completed = true
		state.game_log.add(WON, "player", "action:further_agenda",
				{"agenda": state.agenda.id, "region": region})
	state.finish(ending)
	return _picture(state)


func _picture(state: GameState) -> Dictionary:
	return {"page": "ending", "library": _library, "view": {
		"ending": state.ending, "ending_season": state.ending_season,
		"wizard": state.wizard.snapshot(), "agenda": Agenda.public_part(state),
		"rivals": state.rivals.public_part(state), "log": state.game_log.public_entries(),
	}}


func _open(picture: Dictionary) -> EndingPage:
	_sent = []
	return await Alone.open(PageScene, SIZE, picture, _sent)


func _line(page: EndingPage, path: String) -> String:
	return page.get_node("Parts/Body/Lines/" + path).text


func _completed_text(agenda: String) -> String:
	for entry: Dictionary in _data["agendas"]["agendas"]:
		if entry["id"] == agenda:
			return entry["completed"]["player"]
	return ""


## Holds the block of one rival against the state.
func _rival_differs(page: EndingPage, state: GameState, place: int) -> String:
	var record: Dictionary = state.rivals.records[place]
	var id: String = record["id"]
	var work := "%s (%s), %s" % [
		TITLES[record["agenda"]], KINDS[record["agenda"]],
		"completed" if record["finished"] else "%d of 5" % record["plan"]]
	if record["agenda"] in state.agenda.offered:
		work += ", the one you turned down"
	return _differs(id, Alone.texts(page.get_node("Parts/Body/Lines/Colleagues/" + BLOCKS[place])), [
		OrderStyle.of(id)["letters"], NAMES[id], work,
		_data["endings"]["rivals"][id]["finished" if record["finished"] else "unfinished"],
	])


## Scrolls to the end with the keyboard, and names what stays out of sight.
func _unread(page: EndingPage) -> String:
	var body := Pages._body(page)
	if not body.get_v_scroll_bar().visible:
		return "there is nothing to scroll"
	await Wide.press(KEY_TAB)
	if Alone.root().gui_get_focus_owner() != body:
		return "the body has no focus"
	for i in 40:
		await Wide.press(KEY_DOWN)
	var last: Control = page.get_node("Parts/Body/Lines/Colleagues/Third/Text")
	if not body.get_global_rect().grow(0.5).encloses(last.get_global_rect()):
		return "the last text is at %s" % last.get_global_rect()
	return ""


static func _differs(what: String, got: Variant, want: Variant) -> String:
	return "" if got == want else "%s: expected %s, got %s" % [what, want, got]

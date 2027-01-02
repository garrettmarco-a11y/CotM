extends RefCounted
## The heading font: HF1 to HF6 of hub/specs/art-on-screen.md. HF7 is for a person.
##
## Every page is looked at in the main scene, so that the panels around it are too.

const Alone := preload("res://tests/test_ui_agenda_page.gd")
const Letters := preload("res://tests/test_ui_font.gd")
const Parts := preload("res://tests/test_ui_roll_panel.gd")
const Screen := preload("res://tests/test_ui_main.gd")
const Shared := preload("res://tests/test_ui_library.gd")
const Whole := preload("res://tests/test_ui_whole_screen.gd")
const Wide := preload("res://tests/test_ui_wizard_panel.gd")

const THEME_PATH := "res://assets/ui/theme.tres"
const FONT_PATH := "res://assets/fonts/im_fell_english.ttf"
const SIZES := {"GameTitleLabel": 72, "TitleLabel": 28, "HeadingLabel": 20}

## Every title and heading of the table in section 1: the class of the page or part, the
## path of the label in it, and its size. The names on the cards of OriginPage have no
## path and are found by _headings().
const PLACES := {
	"TitlePage": {"Parts/Body/Title": 72},
	"FaultPage": {"Parts/Title": 28},
	"OriginPage": {"Parts/Title": 28},
	"ScenePage": {"Parts/Title": 28},
	"OrderPage": {"Parts/Title": 28},
	"AgendaPage": {
		"Parts/Title": 28,
		"Parts/Body/Cards/Scholarly/Lines/Title": 20,
		"Parts/Body/Cards/Actuative/Lines/Title": 20,
	},
	"IncomePage": {"Parts/Title": 28},
	"EventPage": {"Parts/Body/Lines/Title": 28},
	"OpportunityPage": {"Parts/Body/Lines/Title": 28},
	"DelegatePage": {"Parts/Title": 28},
	"StancePage": {"Parts/Title": 28},
	"RivalsPage": {"Parts/Title": 28},
	"CouncilPage": {"Parts/Body/Lines/Result/Outcome": 28},
	"TribunalPage": {"Parts/Body/Lines/Result/Outcome": 28},
	"EndingPage": {
		"Parts/Body/Lines/Title": 28,
		"Parts/Body/Lines/Colleagues/First/Head/Name": 20,
		"Parts/Body/Lines/Colleagues/Second/Head/Name": 20,
		"Parts/Body/Lines/Colleagues/Third/Head/Name": 20,
	},
	"RivalCard": {"Parts/Head/Name": 28},
	"VoteTable": {"Question/Text": 20},
	"RollPanel": {"Lines/Head/Title": 20},
	"ResultPanel": {"Lines/Title": 20},
}
const ORIGIN_NAME := 20
const CHANCE := "Lines/Head/Chance"
const CHANCE_SIZE := 20

## The windows of check A1 of play-screen.md.
const WINDOWS: Array[Vector2i] = [
	Vector2i(1280, 720), Vector2i(1024, 576), Vector2i(1024, 768), Vector2i(1920, 1080),
	Vector2i(2560, 1080),
]

## Every number at its limit, with a tribunal due.
const LIMITS := {
	"season": 7, "order": "indago", "stance": "respite", "gift": "resources",
	"potence": 10, "charisma": 10, "foresight": 10, "aether": 10, "allies": 10,
	"apprenti": 10, "busy": 10, "prestige": 10, "resources": 10, "aether_income": 10,
	"actions": 4, "scrutiny": 6, "survived": 5, "regard": [3, 3, 3],
	"evidence": [3, 3, 3], "known": [2, 2, 2], "finished": [true, true, true],
}
## More than anyone has of anything, for "You are short of ...".
const MISSING := {"aether": 10, "allies": 10, "apprenti": 10, "prestige": 10, "resources": 10}
const AGENDAS: Array[String] = ["canto_magica", "forbidden_arts", "imperium", "grand_councilor"]
const WON := "agenda_completed"

var _screen := Screen.new()
var _whole := Whole.new()


## A session that shows the picture it was given.
class Given extends Session:
	var shown: Dictionary = {}

	func picture() -> Dictionary:
		return shown.duplicate()


# --- HF1 ---

func test_hf1_the_theme_gives_the_font_to_three_variations_and_no_more() -> String:
	var theme: Theme = load(THEME_PATH)
	if theme.default_font != null:
		return "the theme has a font for everything"
	var got := {}
	for type in theme.get_font_type_list():
		for item in theme.get_font_list(type):
			if item != "font" or theme.get_font(item, type).resource_path != FONT_PATH:
				return "%s of %s is %s" % [item, type, theme.get_font(item, type).resource_path]
			if theme.get_type_variation_base(type) != "Label":
				return "%s is not a variation of Label" % type
			got[type] = theme.get_font_size("font_size", type)
	return "" if got == SIZES else "expected %s, got %s" % [SIZES, got]


func test_hf1_every_title_and_heading() -> String:
	var main := await _open()
	var problem := ""
	for row: Array in _table(main.session._library):
		await _show(main, row[1])
		if row[2] != "":
			problem = await _press(main, row[2])
		var got := []
		var headings := _headings(main)
		for label: Label in headings:
			got.append([label.text, headings[label]])
			var wrong := _not_a_heading(label, headings[label])
			if problem == "":
				problem = wrong
		got.sort()
		var want: Array = row[3].duplicate()
		want.sort()
		if problem == "" and got != want:
			problem = "expected %s, got %s" % [want, got]
		if problem != "":
			problem = "%s: %s" % [row[0], problem]
			break
	_screen._close(main)
	return problem


func test_hf1_the_name_on_a_rivals_card() -> String:
	var main := await _open()
	await _show(main, _picture_at("delegate"))
	var problem := ""
	for rival in Balance.RIVALS:
		main.handle("open_card", [rival])
		await Wide.frames(1)
		var label: Label = main._card.get_node("Parts/Head/Name")
		if problem == "" and not (label.is_visible_in_tree()
				and label.text == main.session._library.rival_name(rival)):
			problem = "the card of %s says '%s'" % [rival, label.text]
		if problem == "":
			problem = _not_a_heading(label, 28)
		main.handle("close_card", [])
	_screen._close(main)
	return problem


# --- HF2 ---

func test_hf2_everything_else_keeps_its_font() -> String:
	var errors := Shared.ErrorLog.new()
	OS.add_logger(errors)
	var main := await _open()
	var problem := ""
	var pages := {}
	# Class of the controls looked at, and "chance", to how many there were.
	var seen := {}
	for row: Array in _longest():
		await _show(main, row[1])
		pages[row[0]] = true
		if row[1]["page"] != row[0].trim_suffix("_after"):
			problem = "the page for %s is %s" % [row[0], row[1]["page"]]
			break
		problem = await _strays_on(main, seen)
		if problem == "" and not errors.messages.is_empty():
			problem = "errors: %s" % [errors.messages.slice(0, 3)]
		if problem != "":
			problem = "%s: %s" % [row[0], problem]
			break
	_screen._close(main)
	OS.remove_logger(errors)
	if problem != "":
		return problem
	for page: String in Whole.PAGES + ["fault"]:
		if not pages.has(page):
			return "%s was not looked at" % page
	for kind: String in ["Label", "Button", "LineEdit", "RichTextLabel", "chance", "card", "log"]:
		if seen.get(kind, 0) == 0:
			return "no %s was looked at" % kind
	return ""


## The search finds the heading font wherever it does not belong.
func test_hf2_the_search_finds_a_stray() -> String:
	var main := await _open()
	await _show(main, _picture_at("event"))
	await _press(main, "Press")
	var problem := _stray(main, {})
	var label: Label = _screen._shown(main).get_node("Parts/Body/Lines/About/Text")
	label.theme_type_variation = &"HeadingLabel"
	if problem == "" and not _stray(main, {}).contains(label.text):
		problem = "a body text in the heading font is not found"
	label.theme_type_variation = &""
	var panel: RollPanel = Alone.in_sight(main).filter(
			func(control: Control) -> bool: return control is RollPanel)[0]
	for control: Control in [panel.get_node(CHANCE), _screen._button(main, "Decline")]:
		control.add_theme_font_override("font", load(FONT_PATH))
		if problem == "" and not _stray(main, {}).contains(control.text):
			problem = "'%s' in the heading font is not found" % control.text
		control.remove_theme_font_override("font")
	var rich := RichTextLabel.new()
	rich.text = "Rich"
	_screen._shown(main).add_child(rich)
	rich.add_theme_font_override("bold_font", load(FONT_PATH))
	if problem == "" and not _stray(main, {}).contains("Rich"):
		problem = "a RichTextLabel with the heading font is not found"
	rich.free()
	if problem == "":
		problem = _stray(main, {})
	_screen._close(main)
	return problem


# --- HF3 and HF4 ---

func test_hf3_the_font_has_every_character() -> String:
	var letters := Letters.new()
	var texts := {"Æ and æ": "Ææ"}
	for folder in Letters.FOLDERS:
		letters._read_folder(folder, texts)
	for path in Letters.SURELY_READ:
		if texts.get(path, "") == "":
			return "%s was not read" % path
	return ", ".join(_missing(texts))


func test_hf4_a_star_is_missed_and_named() -> String:
	var missing := _missing({"a_text.json": "Æther ★"})
	if missing.size() != SIZES.size():
		return "the star is missed %d times: %s" % [missing.size(), missing]
	for line in missing:
		if not (line.contains("★") and line.contains("a_text.json")):
			return "'%s' does not name the star and the file" % line
	return ""


# --- HF5 ---

func test_hf5_the_name_of_the_game_comes_first() -> String:
	var main := await _open()
	var problem := ""
	for window in WINDOWS:
		Alone.root().size = window
		await Wide.frames(2)
		var wrong := _not_first(main)
		if problem == "" and wrong != "":
			problem = "in %s: %s" % [window, wrong]
	_screen._close(main)
	return problem


# --- HF6 ---

func test_hf6_a_letter_the_font_lacks() -> String:
	var typed := "Ж Ada"
	var import := ConfigFile.new()
	if import.load(FONT_PATH + ".import") != OK:
		return "there is no .import file"
	if import.get_value("params", "allow_system_fallback", false) != true:
		return "allow_system_fallback is off"
	var state := Fixtures.state("T", {"sitting": true})
	state.wizard.name = typed
	var main := await _open()
	await _show(main, _picture_of(state))
	var label: Label = _screen._shown(main).get_node("Parts/Body/Lines/Table/Question/Text")
	var got := label.text
	var problem := _not_a_heading(label, 20)
	_screen._close(main)
	return problem if got == "Shall %s be expelled?" % typed else "it says '%s'" % got


# --- what is a heading ---

## Each title and heading in sight, to the size it should have.
static func _headings(main: Main) -> Dictionary:
	var found := {}
	for part: Control in Alone.in_sight(main):
		var script: Script = part.get_script()
		if script == null:
			continue
		var places: Dictionary = PLACES.get(script.get_global_name(), {})
		for path: String in places:
			if part.get_node(path).is_visible_in_tree():
				found[part.get_node(path)] = places[path]
		if part is OriginPage:
			for card in part.get_node("Parts/Body/Cards").get_children():
				found[card.get_child(0).get_child(0)] = ORIGIN_NAME
	return found


static func _not_a_heading(label: Label, size: int) -> String:
	var path := label.get_theme_font("font").resource_path
	if path != FONT_PATH:
		return "'%s' has the font '%s'" % [label.text, path]
	if label.get_theme_font_size("font_size") != size:
		return "'%s' has the size %d, not %d" % [
				label.text, label.get_theme_font_size("font_size"), size]
	return ""


## Names a control in sight that is no heading and has not the font it would have
## without a theme. Counts in `seen` what was looked at.
static func _stray(main: Main, seen: Dictionary) -> String:
	var headings := _headings(main)
	for control: Control in Alone.in_sight(main):
		if control is RollPanel:
			var chance: Label = control.get_node(CHANCE)
			if chance.is_visible_in_tree():
				seen["chance"] = seen.get("chance", 0) + 1
				if headings.has(chance) or chance.get_theme_font_size("font_size") != CHANCE_SIZE:
					return "the chance '%s' has not its own size" % chance.text
		if headings.has(control) or not (control is Label or control is Button
				or control is LineEdit or control is RichTextLabel):
			continue
		var kind := control.get_class()
		seen[kind] = seen.get(kind, 0) + 1
		var plain := ThemeDB.get_default_theme()
		for item in plain.get_font_list("RichTextLabel" if control is RichTextLabel else kind):
			if control.get_theme_font(item) != plain.get_font(item, kind):
				return "%s '%s' has the %s '%s'" % [kind, control.get("text"), item,
						control.get_theme_font(item).resource_path]
	return ""


static func _missing(texts: Dictionary) -> PackedStringArray:
	var letters := Letters.new()
	var lines := PackedStringArray()
	for variation: String in SIZES:
		var label := Label.new()
		label.theme_type_variation = variation
		Alone.root().add_child(label)
		var font := label.get_theme_font("font")
		label.free()
		for file: String in texts:
			for code: int in letters._codes(texts[file]):
				if not font.has_char(code):
					lines.append("%s has no '%s' (U+%04X), which is in %s" % [
							variation, String.chr(code), code, file])
	return lines


func _not_first(main: Main) -> String:
	var page := _screen._shown(main)
	var title: Label = page.get_node("Parts/Body/Title")
	var rect := title.get_global_rect()
	if title.text != "Council of Magi" or not title.is_visible_in_tree():
		return "the title is '%s'" % title.text
	if not page.get_global_rect().encloses(rect):
		return "it is at %s, outside %s" % [rect, page.get_global_rect()]
	var size := title.get_theme_font_size("font_size")
	var width := title.get_theme_font("font").get_string_size(
			title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	if title.get_line_count() != 1 or width > rect.size.x + 0.5:
		return "%d lines, %f wide in %f" % [title.get_line_count(), width, rect.size.x]
	for control: Control in Alone.in_sight(page):
		if control == title or not "text" in control or control.get("text") == "":
			continue
		if control.get_global_rect().position.y < rect.end.y:
			return "'%s' is not below it" % control.get("text")
		if control.get_theme_font_size("font_size") >= size:
			return "'%s' is as large" % control.get("text")
	return ""


# --- showing ---

## The main scene at the title.
func _open() -> Main:
	var session := Given.new(Whole.SEED)
	session.shown = _picture_at("title")
	return await _screen._open(null, session)


func _show(main: Main, picture: Dictionary) -> void:
	main.session.shown = picture
	main.show_page()
	await Wide.frames(2)


func _picture_at(page: String) -> Dictionary:
	return _whole._at(page).picture()


static func _picture_of(state: GameState) -> Dictionary:
	return _session(state).picture()


static func _session(state: GameState) -> Session:
	var session := Session.new(Whole.SEED)
	session.use_game(Game.from_state(state))
	return session


## The picture after a command at that state.
static func _after(state: GameState, command: String, args: Array) -> Dictionary:
	var session := _session(state)
	if not session.send(command, args):
		push_error("%s %s was refused" % [command, args])
	return session.picture()


static func _faults() -> Dictionary:
	return Session.new(Whole.SEED, {"endings": "{}", "motions": "{}"}).picture()


## Presses the first button of that name on the page, or that of the action so named.
func _press(main: Main, name: String) -> String:
	var found := _screen._shown(main).find_child(name, true, false)
	if found == null:
		return "there is no '%s'" % name
	var button: Button = found if found is Button else found.get_node("Press")
	button.pressed.emit()
	await Wide.frames(2)
	return ""


# --- the table of section 1 ---

## For HF1: what is shown, its picture, what is pressed on it or "", and the text and size
## of every title and heading that is then in sight.
func _table(library: Library) -> Array:
	var rivals := Balance.RIVALS.map(
			func(rival: String) -> Array: return [library.rival_name(rival), 20])
	var scene := _picture_at("scene")
	var scene_after := _picture_at("scene_after")
	var agenda := _picture_at("agenda")
	var offered: Array = agenda["view"]["agenda"]["offered"].map(
			func(id: String) -> Array: return [library.agenda_title(id), 20])
	var origins: Array = _picture_at("origin")["setup"]["origins"].map(
			func(id: String) -> Array: return [library.origin_name(id), 20])
	var motion := [library.motion_title("archive"), 20]
	var event := [library.challenge_title(Whole.EVENT), 28]
	var opportunity := [library.challenge_title(Whole.OPPORTUNITY), 28]
	var councilor := Fixtures.state("N", {"agenda": "grand_councilor", "steps": 4})
	var council := {"motion": "archive"}
	var tribunal := {"sitting": true}
	return [
		["title", _picture_at("title"), "", [["Council of Magi", 72]]],
		["fault", _faults(), "", [["The game cannot begin", 28]]],
		["origin", _picture_at("origin"), "", [["Choose your origin", 28]] + origins],
		["scene", scene, "", [[library.scene_title(scene["setup"]["scene"]), 28]]],
		["scene, after", scene_after, "",
				[[library.scene_title(scene_after["setup"]["scene"]), 28]]],
		["order", _picture_at("order"), "", [["Choose your Order", 28]]],
		["agenda", agenda, "", [["Choose your Agenda", 28]] + offered],
		["income", _picture_at("income"), "", [["Season 3 begins", 28]]],
		["event", _picture_at("event"), "", [event]],
		["the roll panel", _picture_at("event"), "Press",
				[event, [library.approach_label(Whole.EVENT, 0), 20]]],
		["event_result", _picture_at("event_result"), "",
				[event, [library.approach_label(Whole.EVENT, 0), 20]]],
		["opportunity", _picture_at("opportunity"), "", [opportunity]],
		["delegate", _picture_at("delegate"), "", [["Delegate", 28]]],
		["stance", _picture_at("stance"), "", [["How will you spend next season?", 28]]],
		["rivals", _picture_at("rivals"), "", [["How season 2 ended", 28]]],
		["council", _picture_at("council"), "", [motion]],
		["council_result, passed", _after(Fixtures.state("C", council), "vote", ["for"]), "",
				[motion, ["The motion passes", 28]]],
		["council_result, failed", _after(Fixtures.state("C", council), "vote", ["against"]), "",
				[motion, ["The motion fails", 28]]],
		["tribunal", _picture_at("tribunal"), "", [["Shall Maren Tallis be expelled?", 20]]],
		["tribunal_result", _after(Fixtures.state("T", tribunal), "call_vote", []), "",
				[["Shall Maren Tallis be expelled?", 20], ["2 to 1, you are expelled", 28]]],
		["the Grand Councilor vote", _picture_of(councilor), "further_agenda",
				[[library.agenda_title("grand_councilor"), 20]]],
		["an action", _picture_at("actions"), "lie_low", [["Lie low", 20]]],
		["action_result", _picture_at("action_result"), "", [["Further your Agenda", 20]]],
		["ending", _picture_at("ending"), "",
				[[library.ending_title(WON), 28]] + rivals],
	]


# --- the longest content ---

## For HF2: a page of Whole.PAGES or `fault`, and a picture of it. Every page is there, and
## most are there more than once.
func _longest() -> Array:
	var rows := [["fault", _faults()]]
	var typed := Session.new(Whole.SEED)
	typed.begin(Wide.LONG_NAME)
	rows.append(["origin", typed.picture()])
	typed.back()
	rows.append(["title", typed.picture()])
	rows.append_array(_setup_pages(typed.picture()["setup"]["origins"]))
	for scholarly: String in ["canto_magica", "forbidden_arts"]:
		for actuative: String in ["imperium", "grand_councilor"]:
			var agenda := _picture_at("agenda")
			agenda["view"]["agenda"]["offered"] = [scholarly, actuative]
			rows.append(["agenda", agenda])

	var stance := _session(_full({"step": "stance"}))
	rows.append(["stance", _refused(stance.picture())])
	stance.send("choose_stance", ["respite", "resources"])
	rows.append(["rivals", stance.picture()])
	stance.next_page()
	rows.append(["income", stance.picture()])

	var motion := _longest_motion()
	var council := {"step": "council", "motion": motion}
	rows.append(["council", _refused(_picture_of(_full(council)))])
	# Here a Censure can be looked at.
	rows.append(["council", _picture_of(_full(
			council.merged({"finished": [false, false, false]})))])
	rows.append(["council_result", _after(_full(council), "vote", ["for"])])
	var tribunal := {"step": "council", "sitting": true}
	rows.append(["tribunal", _refused(_picture_of(_full(tribunal)))])
	rows.append(["tribunal_result", _after(_full(tribunal), "call_vote", [])])

	rows.append_array(_challenge_pages(motion))
	rows.append(["delegate", _refused(_picture_of(_full({"step": "delegate"})))])
	for own in AGENDAS:
		var actions := _full({"step": "actions", "agenda": own, "steps": 4, "foundation": true})
		for entry: Dictionary in Fixtures.data().challenges:
			if entry["kind"] == "opportunity":
				actions.challenges.table.append({"id": entry["id"], "seasons_left": 3})
		rows.append(["actions", _picture_of(actions)])
		rows.append(["actions", _refused(_picture_of(actions))])
	rows.append(["action_result", _picture_at("action_result")])
	for ending: String in Shared.shipped_data()["endings"]["endings"]:
		var over := _full({"season": 8, "step": "rivals"})
		if ending == WON:
			over.agenda.completed = true
			over.game_log.add(WON, "player", "action:further_agenda",
					{"agenda": over.agenda.id, "region": "kem"})
		over.finish(ending)
		rows.append(["ending", _picture_of(over)])
	return rows


## Every scene of every origin, before and after its choice, and the choice of an Order.
func _setup_pages(origins: Array) -> Array:
	var rows := []
	for origin: String in origins:
		var session := Session.new(Whole.SEED)
		session.begin(Wide.LONG_NAME)
		session.send("choose_origin", [Wide.LONG_NAME, origin])
		while session.picture()["page"] in ["scene", "order"]:
			var picture := session.picture()
			var page: String = picture["page"]
			if picture["setup"]["step"] == ScenePage.AFTER:
				page = Whole.AFTER
			rows.append([page, picture])
			var next := GameFixtures.first_available(session._game)
			session.send(next["command"], next["args"])
	return rows


## Each event, each of its approaches once carried out, and each opportunity.
func _challenge_pages(motion: String) -> Array:
	var rows := []
	var all := Fixtures.data().challenges.map(
			func(entry: Dictionary) -> String: return entry["id"])
	for entry: Dictionary in Fixtures.data().challenges:
		var id: String = entry["id"]
		if entry["kind"] == "event":
			var waits := {"step": "diplomacy", "event": id, "challenges_drawn": all}
			rows.append(["event", _refused(_picture_of(_full(waits)))])
			var session := _session(_full(waits))
			for way: Dictionary in session.picture()["event"]["entries"]:
				if way["available"] and way["choice"] != "":
					rows.append(["event_result", _after(
							_full(waits), "answer_event", [way["choice"], 0])])
		else:
			var others := all.duplicate()
			others.erase(id)
			var session := _session(_full({
				"step": "council", "motion": motion, "challenges_drawn": others}))
			session.send("vote", ["for"])
			session.next_page()
			rows.append(["opportunity", _refused(session.picture())])
	return rows


static func _longest_motion() -> String:
	var longest := ""
	var most := 0
	for motion: Dictionary in Fixtures.data().motions["motions"]:
		var length: int = str(motion).length()
		if length > most:
			longest = motion["id"]
			most = length
	return longest


## A state with every number at its limit, and with something in the log.
static func _full(changes: Dictionary) -> GameState:
	var all := LIMITS.merged(changes, true)
	for arena in Balance.ARENAS:
		all[arena] = [10, 9, 9, 9]
	var state := Fixtures.state("T", all)
	state.wizard.name = Wide.LONG_NAME
	state.set_influence(0, "season_end")
	state.influence = 10
	return state


## The picture with every option unavailable, for a reason that has a long sentence.
static func _refused(picture: Dictionary) -> Dictionary:
	var entries: Array = (picture["actions"] + picture["event"].get("entries", []))
	for challenge: Dictionary in picture["table"]:
		entries.append_array(challenge["entries"])
	_refuse(entries, {"reason": "cannot_pay", "missing": MISSING})
	_refuse(picture["delegate"], {"reason": "at_limit"})
	_refuse(picture["stances"], {"reason": "game_over"})
	_refuse(picture["meeting"].get("sway_options", []), {"reason": "is_target"})
	_refuse(picture["meeting"].get("censure_options", []), {"reason": "finished"})
	_refuse(picture["tribunal"].get("sway_options", []), {"reason": "no_sways_left"})
	return picture


static func _refuse(options: Array, why: Dictionary) -> void:
	for option: Dictionary in options:
		option.merge(why.merged({"available": false}), true)


# --- HF2 on one page ---

## Looks at the page as it is, with each thing on it opened in turn, and then with the
## log made larger and the card of each rival open.
func _strays_on(main: Main, seen: Dictionary) -> String:
	var problem := _stray(main, seen)
	for opener in _openers(_screen._shown(main)):
		if problem != "":
			return problem
		opener.pressed.emit()
		await Wide.frames(2)
		problem = _stray(main, seen)
		# An action may ask where and how much before it shows what there is to roll.
		for choices in ["Choices", "Amounts"]:
			var options := _first_option(main, choices)
			if problem == "" and options != null:
				options.pressed.emit()
				await Wide.frames(2)
				problem = _stray(main, seen)
	if problem != "" or not main._log.visible:
		return problem
	var resize: Button = main._log.get_node("Parts/Resize")
	resize.pressed.emit()
	for rival in Balance.RIVALS:
		main.handle("open_card", [rival])
		await Wide.frames(1)
		if main._card.is_visible_in_tree() and resize.text == LogPanel.SMALLER:
			seen["card"] = seen.get("card", 0) + 1
			seen["log"] = seen.get("log", 0) + main._log.get_node("Parts/Body/Lines").get_child_count()
		if problem == "":
			problem = _stray(main, seen)
		main.handle("close_card", [])
	resize.pressed.emit()
	return problem


## What opens a roll panel, an action, or the terms of a Censure.
static func _openers(page: Control) -> Array[Button]:
	var found: Array[Button] = []
	for button: Button in Alone.buttons(page):
		if button.name in [&"Press", &"Open"] and not button.disabled:
			found.append(button)
	return found


func _first_option(main: Main, name: String) -> Button:
	var choices := _screen._shown(main).find_child(name, true, false) as ActionsChoices
	if choices == null or not choices.is_visible_in_tree():
		return null
	return Alone.buttons(choices)[0]

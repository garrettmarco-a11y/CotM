extends RefCounted
## The wizard panel alone: 2.2, 7.1 and F1, F2 and D3 of hub/specs/play-screen.md, with
## V1 of hub/specs/scrutiny-and-tribunals.md. test_ui_stance_page.gd uses picture()
## and the helpers at the end.

const PanelScene := preload("res://scenes/ui/wizard_panel.tscn")
const LibraryTest := preload("res://tests/test_ui_library.gd")
const WINDOW := Vector2i(1280, 720)
const SIZE := Vector2(270, 544)
const LONG_NAME := "WWWWWWWWWWWWWWWWWWWWWWWW"
const TRAITS: Array[String] = ["potence", "charisma", "foresight", "magery"]
## T1 of season-and-stances.md: Potence, Charisma, Foresight, Magery.
const STANCE_BONUSES := {
	"respite": ["", "", "", ""],
	"studious": ["", "Studious -1", "", "Studious +1"],
	"guarded": ["Guarded -1", "", "", "Guarded -1"],
	"wary": ["", "", "", ""],
	"aggressive": ["Aggressive +1", "Aggressive -1", "", ""],
}
const STANCE_LINES := {
	"respite": "", "studious": "", "guarded": "+2 dice against schemes",
	"wary": "+2 dice when you Assess", "aggressive": "",
}
const INCOME := "Income comes first: Respite takes 1, leading Ithgar takes 1."
const NEAR_RULE := "At 5 the next Council is a tribunal."
const DUE_RULE := "Lose %d before the next Council, or it is a tribunal."
## T3a of scrutiny-and-tribunals.md, as the badges show it.
const SIDES_OF_T := ["To expel you:", "Vx", "Ru", "Against it:", "Ve", "Abstaining:", "In", "Ae"]

static var _library: Library = null

var _sent: Array = []
var _window_before: Vector2i


func test_f1_each_stance_and_order() -> String:
	var panel := await _open(_f({}))
	var problem := ""
	for stance: String in STANCE_BONUSES:
		for order: String in OrderStyle.ORDERS:
			var state := Fixtures.state("F", {
				"stance": stance, "order": order, "potence": 2, "charisma": 4, "foresight": 5,
				"apprenti": 3, "busy": 1, "aether": 7,
			})
			panel.present(picture(state))
			var want: Array = ["Potence 2", "Charisma 4", "Foresight 5", "Magery 4"]
			var bonuses: Array = STANCE_BONUSES[stance].duplicate()
			if order == "indago":
				bonuses[3] = "Ordo Indago +1" + ("" if bonuses[3] == "" else ", " + bonuses[3])
			var texts := texts_of(panel)
			if _traits(panel) != want or _bonuses(panel) != bonuses:
				problem = "%s, %s: %s with %s" % [stance, order, _traits(panel), _bonuses(panel)]
			for text: String in ["Human", library().name_of(order), "Æther 7", "Allies 1",
					"Apprenti 3, 1 busy", "Prestige 2", "Resources 2", "Scrutiny 2 of 6",
					"Stance: " + stance.capitalize()]:
				if text not in texts:
					problem = "%s, %s: no '%s' in %s" % [stance, order, text, texts]
			for line: String in STANCE_LINES.values():
				if line != "" and (line in texts) != (line == STANCE_LINES[stance]):
					problem = "%s: '%s' is wrong in %s" % [stance, line, texts]
	_close(panel)
	return problem


func test_arena_bonuses_and_lasting_gain() -> String:
	var panel := await _open(_f({
		"stance": "guarded", "ocelots": [3, 0, 0, 0], "koinon": [3, 0, 0, 0], "aether_income": 1,
	}))
	var got := _bonuses(panel)
	var texts := texts_of(panel)
	panel.present(_f({}))
	var after := texts_of(panel)
	_close(panel)
	if got != ["Guarded -1, the Obsidian Ocelots +1", "", "the Koinon +1", "Guarded -1"]:
		return "got %s" % [got]
	if "+1 Æther every season" not in texts:
		return "no lasting gain in %s" % [texts]
	return "" if "+1 Æther every season" not in after else "a gain that is not there"


func test_f2_the_warning() -> String:
	var lowered := Fixtures.state("T", {"step": "actions", "scrutiny": 6})
	lowered.change_scrutiny(-2, "action:lie_low")
	var due := func(to_lose: int) -> Array:
		return ([library().tribunal_text("warning_due"), DUE_RULE % to_lose, INCOME]
				+ SIDES_OF_T + ["Today: 2 to 1, you would be expelled"])
	var near := [library().tribunal_text("warning_near"), NEAR_RULE, INCOME]
	# Name, state, the warning.
	var rows := [
		["V1a", Fixtures.state("T", {"step": "actions", "scrutiny": 3}), []],
		["V1b", Fixtures.state("T", {"step": "actions", "scrutiny": 4}), near],
		["V1c", Fixtures.state("T", {"step": "actions"}), due.call(1)],
		["V1d", Fixtures.state("T", {"step": "actions", "scrutiny": 6}), due.call(2)],
		["V1e", lowered, near],
		["V1f", Fixtures.state("T", {"step": "actions", "season": 8}), []],
		["V1g", Fixtures.state("T", {"sitting": true}), []],
	]
	var panel := await _open(_f({}))
	var problem := ""
	for row: Array in rows:
		panel.present(picture(row[1]))
		if _warning(panel) != row[2]:
			problem = "%s: expected %s, got %s" % [row[0], row[2], _warning(panel)]
	_close(panel)
	return problem


## Votes of a finished rival and of an Order that follows, earlier tribunals, and a tie.
func test_the_count_is_that_of_the_tribunal() -> String:
	# Changes to T, the lines after what lowers Scrutiny.
	var rows := [
		[{"finished": [false, true, false], "survived": 2}, ["To expel you:", "Vx", "×2", "Ru",
				"Against it:", "Ve", "Abstaining:", "In", "Ae",
				"For earlier tribunals: 2 to expel you", "Today: 5 to 1, you would be expelled"]],
		[{"indago": [2, 0, 0, 0]}, ["To expel you:", "Vx", "Ru", "Against it:", "In", "Ve",
				"Abstaining:", "Ae", "Today: 2 to 2, you would stay. A tie does not expel"]],
		[{"regard": [1, 1, 1]}, ["To expel you:", "nobody", "Against it:", "Ve", "Vx", "Ru",
				"Abstaining:", "In", "Ae", "Today: 0 to 3, you would stay"]],
	]
	var panel := await _open(_f({}))
	var problem := ""
	for row: Array in rows:
		var changes: Dictionary = {"step": "actions"}
		changes.merge(row[0])
		var shown := picture(Fixtures.state("T", changes))
		panel.present(shown)
		var got := _warning(panel).slice(3)
		var count := "Today: %d to %d," % [
				shown["tribunal"]["votes_for"], shown["tribunal"]["votes_against"]]
		if got != row[1] or not str(got.back()).begins_with(count):
			problem = "%s: expected %s, got %s" % [row[0], row[1], got]
	_close(panel)
	return problem


func test_d3_a_name_is_plain_text() -> String:
	var name := "{kem} [b]x[/b]"
	var state := Fixtures.state("F")
	state.wizard.name = name
	var panel := await _open(picture(state))
	var label: Control = panel.get_node("Scroll/Parts/NameText")
	var problem := "" if label is Label and label.text == name else "the name is not as typed"
	if name not in texts_of(panel):
		problem = "no name in %s" % [texts_of(panel)]
	_close(panel)
	return problem


func test_each_agenda() -> String:
	# Title, without a foundation, with one, the number of steps, what comes after them.
	var agendas := {
		"canto_magica": ["Canto Magica", "0 of 2 Orders", "2 of 2 Orders", 4, "the last roll"],
		"forbidden_arts": ["Forbidden Arts", "0 of 3 Influence in Ordo Vendex",
				"3 of 3 Influence in Ordo Vendex", 4, "the last roll"],
		"imperium": ["Imperium", "0 of 4 Influence in one region",
				"4 of 4 Influence in one region", 4, "the last roll"],
		"grand_councilor": ["Grand Councilor", "3 of 4 Prestige", "4 of 4 Prestige", 4, "the vote"],
	}
	var panel := await _open(_f({}))
	var problem := ""
	for id: String in agendas:
		var row: Array = agendas[id]
		for met: bool in [false, true]:
			for steps: int in [0, 1, row[3]]:
				for done: bool in [false, true]:
					panel.present(picture(Fixtures.state("N", {
						"agenda": id, "foundation": met, "prestige": 4 if met else 3,
						"steps": steps, "done": ["further_agenda"] if done else [],
					})))
					var want := [
						"Agenda: %s" % row[0],
						"Foundation: %s, %s" % [row[2], "in place"] if met
								else "Foundation: %s, %s" % [row[1], "not in place"],
						"Steps %d of %d" % [steps, row[3]],
						"Next: %s" % (row[4] if steps == row[3] else "a step"),
					]
					if done:
						want.append("Done for this season")
					var got := texts_of(panel.get_node("Scroll/Parts/Work"))
					if got != want:
						problem = "expected %s, got %s" % [want, got]
	var one := picture(Fixtures.state("N", {"agenda": "canto_magica", "verum": [2, 2, 0, 0]}))
	panel.present(one)
	if "Foundation: 1 of 2 Orders, not in place" not in texts_of(panel):
		problem = "with one Order: %s" % [texts_of(panel)]
	one["view"]["agenda"]["completed"] = true
	panel.present(one)
	if "Completed" not in texts_of(panel) or "Next: a step" in texts_of(panel):
		problem = "when completed: %s" % [texts_of(panel)]
	_close(panel)
	return problem


func test_before_the_seasons() -> String:
	var panel := await _open(before_the_seasons())
	var got := texts_of(panel)
	var empty := before_the_seasons()
	empty["view"]["wizard"] = {}
	panel.present(empty)
	var without := texts_of(panel)
	_close(panel)
	var want := [library_name(), "Human", "Potence 3", "", "Charisma 3", "", "Foresight 3", "",
			"Magery 3", "", "Æther 3", "Allies 1", "Apprenti 1", "Prestige 2", "Resources 2",
			"Scrutiny 0 of 6"]
	if got != want:
		return "expected %s, got %s" % [want, got]
	return "" if without == [] else "without a wizard: %s" % [without]


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var first := picture(_fullest("guarded", 6))
	var panel := await _open(first)
	var once := texts_of(panel)
	panel.present(first)
	var twice := texts_of(panel)
	panel.present(before_the_seasons())
	var got := texts_of(panel)
	_close(panel)
	var fresh := await _open(before_the_seasons())
	var want := texts_of(fresh)
	_close(fresh)
	if once != twice:
		return "the same picture gave %s, then %s" % [once, twice]
	return "" if got == want else "expected %s, got %s" % [want, got]


## A game that is started over has no wizard yet, and nothing stays of the one before.
func test_without_a_wizard_the_warning_is_gone() -> String:
	var panel := await _open(picture(Fixtures.state("T")))
	var box := panel.get_node("Scroll/Parts/Watched/Warning")
	var before := box.get_child_count()
	panel.present({
		"library": library(), "view": {"wizard": {}},
	})
	var after := box.get_child_count()
	_close(panel)
	return "" if before > 0 and after == 0 else "%d lines, then %d" % [before, after]


func test_it_fits() -> String:
	var problem := ""
	for stance: String in STANCE_BONUSES:
		for scrutiny: int in [3, 4, 6]:
			for agenda: String in Balance.AGENDAS:
				var panel := await _open(picture(_fullest(stance, scrutiny, agenda)))
				var scroll: ScrollContainer = panel.get_node("Scroll")
				var parts: Control = scroll.get_node("Parts")
				var where := "%s, %s, %d: " % [stance, agenda, scrutiny]
				if panel.size != SIZE:
					problem = where + "the panel is %s" % panel.size
				elif parts.size.x > scroll.size.x or scroll.get_h_scroll_bar().visible:
					problem = where + "%f wide in %f" % [parts.size.x, scroll.size.x]
				elif scroll.get_v_scroll_bar().visible and scrutiny == 3:
					problem = where + "it scrolls, %f in %f" % [parts.size.y, scroll.size.y]
				elif too_wide(parts) != "":
					problem = where + too_wide(parts)
				_close(panel)
	return problem


## Everything can be brought into sight with the keyboard, and Tab stops here only then.
func test_a_long_warning_can_be_scrolled_with_keys() -> String:
	var panel := await _open(picture(_fullest("guarded", 6)))
	var scroll: ScrollContainer = panel.get_node("Scroll")
	var bar := scroll.get_v_scroll_bar()
	await press(KEY_TAB)
	var problem := "" if root().gui_get_focus_owner() == scroll else "Tab does not reach it"
	for i in 40:
		await press(KEY_DOWN)
	if not bar.visible or bar.value < bar.max_value - bar.page - 1.0:
		problem = "Down goes to %f of %f, %f in sight" % [bar.value, bar.max_value, bar.page]
	for i in 40:
		await press(KEY_UP)
	if bar.value != 0.0:
		problem = "Up goes back to %f" % bar.value
	panel.present(_f({}))
	await frames(3)
	if scroll.focus_mode != Control.FOCUS_NONE:
		problem = "without a warning Tab still stops here"
	_close(panel)
	return problem if problem != "" or _sent == [] else "it sent %s" % [_sent]


# --- pictures ---

static func library() -> Library:
	if _library == null:
		_library = Library.make(LibraryTest.shipped_data())
	return _library


static func library_name() -> String:
	return Fixtures.data().origins["default_name"]


## What the session will give these two scenes, made from the rule classes.
static func picture(state: GameState) -> Dictionary:
	var wizard := state.wizard.snapshot()
	wizard["magery"] = state.wizard.magery()
	wizard["free"] = state.wizard.free_apprenti()
	wizard["modifiers"] = {}
	for trait_id in TRAITS:
		wizard["modifiers"][trait_id] = Rolls.modifiers(state, trait_id)
	return {
		"library": library(),
		"view": {
			"season": state.season, "step": state.step, "stance": state.stance,
			"done_this_season": state.done_this_season.duplicate(),
			"ending": state.ending,
			"wizard": wizard,
			"scrutiny": state.scrutiny.snapshot(),
			"challenges": state.challenges.snapshot(),
			"agenda": Agenda.public_part(state),
			"tribunal_warning": state.scrutiny.warning(state),
		},
		"tribunal": Tribunal.read(state),
		"arenas": ArenaReport.read(state),
	}


## At the first scene: no Order, no Agenda, no Stance, and nothing to vote on.
static func before_the_seasons() -> Dictionary:
	return picture(Fixtures.state("F", {
		"season": 0, "step": "setup", "stance": "", "order": "", "agenda": "", "scrutiny": 0,
	}))


static func _f(changes: Dictionary) -> Dictionary:
	return picture(Fixtures.state("F", changes))


## The longest that every part can be.
static func _fullest(stance: String, scrutiny: int, agenda: String = "forbidden_arts") -> GameState:
	var state := Fixtures.state("T", {
		"step": "actions", "stance": stance, "order": "indago", "scrutiny": scrutiny,
		"potence": 10, "charisma": 10, "foresight": 10, "aether": 10, "allies": 10,
		"apprenti": 10, "busy": 10, "prestige": 10, "resources": 10, "aether_income": 3,
		"koinon": [3, 0, 0, 0], "ocelots": [3, 0, 0, 0], "agenda": agenda,
		"done": ["further_agenda"], "finished": [true, true, true], "survived": 5,
	})
	state.wizard.name = LONG_NAME
	return state


# --- reading the panel ---

func _open(shown: Dictionary) -> WizardPanel:
	_sent = []
	_window_before = root().size
	root().size = WINDOW
	var panel: WizardPanel = PanelScene.instantiate()
	panel.command.connect(func(id: String, args: Array) -> void: _sent.append([id, args]))
	root().add_child(panel)
	panel.size = SIZE
	panel.present(shown)
	await frames(3)
	return panel


func _close(panel: WizardPanel) -> void:
	panel.free()
	root().size = _window_before


func _traits(panel: WizardPanel) -> Array:
	return TRAITS.map(func(id: String) -> String:
			return panel.get_node("Scroll/Parts/Traits/" + id).text)


func _bonuses(panel: WizardPanel) -> Array:
	return TRAITS.map(func(id: String) -> String:
			return panel.get_node("Scroll/Parts/Traits/%s_bonus" % id).text)


func _warning(panel: WizardPanel) -> Array:
	return texts_of(panel.get_node("Scroll/Parts/Watched/Warning"))


# --- helpers for both scenes ---

## The texts of every label and button that is shown, from top to bottom.
static func texts_of(part: Node) -> Array:
	return part.find_children("*", "Control", true, false).filter(
			func(control: Control) -> bool:
				return control.is_visible_in_tree() and "text" in control
	).map(func(control: Control) -> String: return control.get("text"))


## Names a control that reaches over the left or right edge of `part`.
static func too_wide(part: Control) -> String:
	var room := part.get_global_rect()
	for control: Control in part.find_children("*", "Control", true, false):
		var rect := control.get_global_rect()
		if control.is_visible_in_tree() and (
				rect.position.x < room.position.x - 0.5 or rect.end.x > room.end.x + 0.5):
			return "%s is at %s, outside %s" % [control.name, rect, room]
	return ""


static func press(key: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = pressed
		root().push_input(event)
	await frames(1)


static func frames(count: int) -> void:
	for i in count:
		await (Engine.get_main_loop() as SceneTree).process_frame


static func root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root

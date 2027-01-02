extends RefCounted
## The choice of an Agenda alone: sections 4.3, 5.1, 5.2 (D6) and 12.1 of
## hub/specs/play-screen.md. The static helpers at the end are also used by
## test_ui_delegate_page.gd.

const Shared := preload("res://tests/test_ui_library.gd")
const PageScene := preload("res://scenes/ui/agenda_page.tscn")
## The centre of the screen without the table and the log.
const SIZE := Vector2(660, 684)
const SEEDS := 20
const SCHOLARLY: Array[String] = ["canto_magica", "forbidden_arts"]
const ACTUATIVE: Array[String] = ["imperium", "grand_councilor"]
const CHOOSE := "Choose this"
const OFTEN := "Once a season, for 1 action"
## The numbers of each card in words, as in the example of 5.1.
const NUMBERS := {
	"canto_magica": [
		"Needs", "2 Influence in each of 2 Orders besides your own",
		"4 steps", "Magery, 2 successes. Each costs 1 Æther, also if it fails",
		"At the end", "Magery, 4 successes, with up to 3 boosts", OFTEN,
	],
	"forbidden_arts": [
		"Needs", "3 Influence in Ordo Vendex",
		"4 steps", "Magery, 2 successes. Each costs 1 Æther and +2 Scrutiny, also if it fails",
		"At the end", "Magery, 4 successes, with up to 3 boosts", OFTEN,
	],
	"imperium": [
		"Needs", "4 Influence in one region",
		"4 steps", "Charisma or Potence, 2 successes. Each costs 1 Resource, also if it fails",
		"At the end", "Charisma or Potence, 4 successes, with up to 3 boosts", OFTEN,
	],
	"grand_councilor": [
		"Needs", "4 Prestige",
		"4 steps", "Charisma, 2 successes. Each costs 1 Ally, also if it fails",
		"At the end", "A vote: at least 5 for, and more for than against", OFTEN,
	],
}

var _library: Library = Library.make(Shared.shipped_data())
var _sent: Array = []


func test_d6_the_two_offered_for_seeds_1_to_20() -> String:
	var seen := {}
	var page := await _open(_picture(["canto_magica", "imperium"]))
	var problem := ""
	for seed_value in range(1, SEEDS + 1):
		var state := Fixtures.state("N", {"agenda": "", "seed": seed_value})
		Agenda.offer(state)
		var offered: Array = state.agenda.offered
		page.present({"library": _library, "view": {"agenda": Agenda.public_part(state)}})
		await frame()
		if offered[0] not in SCHOLARLY or offered[1] not in ACTUATIVE:
			problem = "seed %d offers %s" % [seed_value, offered]
		for place in 2:
			seen[offered[place]] = true
			var got := texts(_cards(page)[place])
			if got != _card(offered[place]):
				problem = "seed %d: expected %s, got %s" % [seed_value, _card(offered[place]), got]
	page.free()
	if problem == "" and seen.size() != NUMBERS.size():
		problem = "only these were offered: %s" % [seen.keys()]
	return problem


## The words above, held against the numbers themselves, so that the cards follow them.
func test_the_numbers_are_those_of_balance() -> String:
	for id: String in NUMBERS:
		var rules: Dictionary = Balance.AGENDAS[id]
		var words: Array = NUMBERS[id]
		var want := [
			rules["steps"], Balance.AGENDA_STEP_DIFFICULTY, rules["price"].values()[0],
			rules["foundation"].get("influence", rules["foundation"].get("prestige")),
			Balance.COUNCILOR_VOTES_NEEDED if id == "grand_councilor"
					else Balance.AGENDA_CULMINATION_DIFFICULTY,
		]
		var got := [
			_numbers(words[2])[0], _numbers(words[3])[0], _numbers(words[3])[1],
			_numbers(words[1])[0], _numbers(words[5])[0],
		]
		if got != want:
			return "%s: expected %s, got %s" % [id, want, got]
	return ""


func test_the_one_left_goes_to_a_colleague_unnamed() -> String:
	var page := await _open(_picture(["canto_magica", "imperium"]))
	var all := "\n".join(texts(page))
	page.free()
	if not all.contains("The one you leave goes to a colleague. You will not be told which."):
		return "it does not say so: %s" % all
	for rival in Balance.RIVALS:
		if all.contains(_library.rival_short(rival)):
			return "it names %s" % _library.rival_short(rival)
	return ""


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var first := _picture(["canto_magica", "imperium"])
	var second := _picture(["forbidden_arts", "grand_councilor"])
	var untouched := _picture(["canto_magica", "imperium"])
	var fresh := await _open(second)
	var want := texts(fresh)
	fresh.free()
	var page := await _open(first)
	var once := texts(page)
	page.present(first)
	var twice := texts(page)
	page.present(second)
	var got := texts(page)
	await click(buttons(page)[0])
	page.free()
	if once != twice:
		return "the same picture gave %s, then %s" % [once, twice]
	if first != untouched:
		return "the picture was changed"
	if got != want:
		return "expected %s, got %s" % [want, got]
	return "" if _sent == [["choose_agenda", ["forbidden_arts"]]] else "it sent %s" % [_sent]


## Each pair, so the longest text too. Nothing has to be scrolled.
func test_everything_fits() -> String:
	for scholarly in SCHOLARLY:
		for actuative in ACTUATIVE:
			var page := await _open(_picture([scholarly, actuative]))
			var problem := outside(page, SIZE)
			page.free()
			if problem != "":
				return "%s and %s: %s" % [scholarly, actuative, problem]
	return ""


func test_each_button_is_reached_and_sends_its_command_once() -> String:
	var page := await _open(_picture(["forbidden_arts", "grand_councilor"]))
	var problem := await unreached(page)
	var choices := buttons(page)
	if problem == "" and not (choices.size() == 2 and choices.all(func(button: Button) -> bool:
			return button.text == CHOOSE and button.is_in_group("forward") and not button.disabled)):
		problem = "the ways forward are %s" % [choices]
	for button: Button in choices:
		await click(button)
	page.free()
	if problem == "" and _sent != [
			["choose_agenda", ["forbidden_arts"]], ["choose_agenda", ["grand_councilor"]]]:
		problem = "it sent %s" % [_sent]
	return problem


func _picture(offered: Array) -> Dictionary:
	return {"page": "agenda", "library": _library, "view": {"agenda": {"id": "", "offered": offered}}}


func _open(picture: Dictionary) -> AgendaPage:
	_sent = []
	return await open(PageScene, SIZE, picture, _sent)


func _cards(page: AgendaPage) -> Array:
	return page.get_node("Parts/Body/Cards").get_children()


## All that a card says, from top to bottom.
func _card(id: String) -> Array:
	return [
		_library.agenda_title(id), "Scholarly" if id in SCHOLARLY else "Actuative",
		_library.agenda_text(id), _library.agenda_foundation(id),
	] + NUMBERS[id] + [CHOOSE]


func _numbers(text: String) -> Array:
	return RegEx.create_from_string("\\d+").search_all(text).map(
			func(found: RegExMatch) -> int: return found.get_string().to_int())


# --- helpers for a page alone ---

## The page at a size in the middle of the window, showing the picture. What it sends is
## added to `sent`. The caller frees it.
static func open(scene: PackedScene, size: Vector2, picture: Dictionary, sent: Array) -> Control:
	root().size = Vector2i(1280, 720)
	var page: Control = scene.instantiate()
	page.connect("command", func(id: String, args: Array) -> void: sent.append([id, args]))
	page.tree_exited.connect(func() -> void: root().size = Vector2i(64, 64))
	root().add_child(page)
	page.position = Vector2(270, 36)
	page.size = size
	page.call("present", picture)
	await frame()
	await frame()
	return page


static func in_sight(page: Node) -> Array:
	return page.find_children("*", "Control", true, false).filter(
			func(control: Control) -> bool: return control.is_visible_in_tree())


static func texts(page: Node) -> Array:
	return in_sight(page).filter(func(control: Control) -> bool: return "text" in control).map(
			func(control: Control) -> String: return control.get("text"))


static func buttons(page: Node) -> Array:
	return in_sight(page).filter(func(control: Control) -> bool: return control is Button)


## Names a control that is not wholly inside the page, or a text that is cut off.
static func outside(page: Control, size: Vector2) -> String:
	if page.size != size:
		return "the page is %s, not %s" % [page.size, size]
	var body: ScrollContainer = page.get_node("Parts/Body")
	for control: Control in in_sight(page):
		var rect := control.get_global_rect()
		var part: Control = body if body.is_ancestor_of(control) else page
		if not part.get_global_rect().grow(0.5).encloses(rect):
			return "%s is at %s, outside %s" % [control.name, rect, part.get_global_rect()]
		if control is Label and control.get_visible_line_count() < control.get_line_count():
			return "'%s' is cut off" % control.text
	return ""


## The badges in sight that can have the focus.
static func badges(page: Node) -> Array:
	return in_sight(page).filter(func(control: Control) -> bool:
			return control is OrderBadge and control.focus_mode == Control.FOCUS_ALL)


## Moves the focus with Tab once for each button and each badge that says its name, and
## names an enabled button it missed.
static func unreached(page: Node) -> String:
	var left := buttons(page).filter(func(button: Button) -> bool: return not button.disabled)
	for i in buttons(page).size() + badges(page).size():
		for pressed: bool in [true, false]:
			var event := InputEventKey.new()
			event.keycode = KEY_TAB
			event.pressed = pressed
			root().push_input(event)
		await frame()
		left.erase(root().gui_get_focus_owner())
	return "" if left.is_empty() else "Tab does not reach '%s'" % left[0].text


static func click(button: Button) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = root().get_final_transform() * button.get_global_rect().get_center()
		event.global_position = event.position
		root().push_input(event)
	await frame()


static func frame() -> void:
	await (Engine.get_main_loop() as SceneTree).process_frame


static func root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root

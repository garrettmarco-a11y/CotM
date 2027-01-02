extends RefCounted
## The number icons in the top bar and the wizard panel: NI1 to NI4 of
## hub/specs/art-on-screen.md, as far as they concern these two. The icons of the seats
## and of a rival's card are tested with the rivals. NI5 comes with the last order of the
## stage, and NI6 is for a person.

const Full := preload("res://tests/test_ui_heading_font.gd")
const Screen := preload("res://tests/test_ui_main.gd")
const Wide := preload("res://tests/test_ui_wizard_panel.gd")

const COLOUR := "ece8deff"
const SIDE := 16.0
const GAP := 4.0
## What the icon and the gap after it take.
const ROOM := 20.0
const BAR_WIDTH := 1280.0
const BAR_HEIGHT := 36.0
## The inside of the wizard panel.
const PANEL_INSIDE := 254.0
## Between the two columns of Backgrounds, and between the parts of the panel.
const COLUMN_GAP := 6.0
const PART_GAP := 5.0
## The most that a Stance gives.
const MOST_ACTIONS := 4
const NUMBERS := "TopBar/Bar/Now/"
const PARTS := "WizardPanel/Scroll/Parts/"
## The place of each word in the main scene, its icon, and the word.
const PLACES := [
	[NUMBERS + "ActionsText", "actions", "Actions left 4"],
	[NUMBERS + "InfluenceText", "influence", "Influence 10"],
	[NUMBERS + "ScrutinyText", "scrutiny", "Scrutiny 2 of 6"],
	[PARTS + "Backgrounds/aether", "aether", "Æther 7"],
	[PARTS + "Backgrounds/allies", "allies", "Allies 4"],
	[PARTS + "Backgrounds/apprenti", "apprenti", "Apprenti 3, 2 busy"],
	[PARTS + "Backgrounds/prestige", "prestige", "Prestige 5"],
	[PARTS + "Backgrounds/resources", "resources", "Resources 6"],
	[PARTS + "Watched/ScrutinyText", "scrutiny", "Scrutiny 2 of 6"],
]

var _full := Full.new()
var _screen := Screen.new()
var _panels := Wide.new()


func test_ni1_each_icon_is_beside_its_word() -> String:
	var main := await _open(_usual())
	var problem := _each_place(main, true)
	_screen._close(main)
	return problem


func test_ni2_without_files_there_is_no_icon() -> String:
	var main := await _open(_usual())
	var widths := _widths(main)
	_screen._close(main)
	return await _without_files(_ni2.bind(widths))


func _ni2(with_icons: Array[float]) -> String:
	var main := await _open(_usual())
	var problem := _each_place(main, false)
	var widths := _widths(main)
	_screen._close(main)
	for i in PLACES.size():
		if problem == "" and not is_equal_approx(widths[i] + ROOM, with_icons[i]):
			problem = "%s needs %f, and %f with its icon" % [PLACES[i][0], widths[i], with_icons[i]]
	return problem


func test_ni3_the_top_bar_is_one_line() -> String:
	var problem := await _ni3()
	return problem if problem != "" else await _without_files(_ni3)


func _ni3() -> String:
	var problem := ""
	for order: String in Balance.PLAYER_ORDERS:
		var picture := Full._picture_of(Full._full({"order": order, "step": "stance", "scrutiny": 6}))
		picture["view"]["actions_left"] = MOST_ACTIONS
		var main := await _open(picture)
		if problem == "":
			problem = _one_line(main.get_node("TopBar"))
			if problem != "":
				problem = "%s: %s" % [order, problem]
		_screen._close(main)
	return problem


func _one_line(top: Control) -> String:
	var bar: Control = top.get_node("Bar")
	if top.size != Vector2(BAR_WIDTH, BAR_HEIGHT):
		return "the bar is %s" % top.size
	# Its margins are at both sides of what it holds.
	var needs := bar.get_combined_minimum_size()
	if needs.x + BAR_WIDTH - bar.size.x > BAR_WIDTH or needs.y > BAR_HEIGHT:
		return "the bar needs %s" % needs
	for want: String in ["Actions left 4", "Influence 10", "Scrutiny 6 of 6"]:
		if want not in Wide.texts_of(top):
			return "'%s' is not in %s" % [want, Wide.texts_of(top)]
	var right := 0.0
	for label: Label in bar.find_children("*", "Label", true, false):
		var place := label.get_global_rect()
		if label.get_line_count() != 1:
			return "'%s' has %d lines" % [label.text, label.get_line_count()]
		if place.position.x < right or not top.get_global_rect().encloses(place):
			return "'%s' is at %s, after %f" % [label.text, place, right]
		right = place.end.x
	var button: Control = bar.get_node("StartOver")
	if button.get_global_rect().position.x < right or button.get_global_rect().end.x > BAR_WIDTH:
		return "Start over is at %s" % button.get_global_rect()
	return ""


func test_ni4_the_wizard_panel_fits() -> String:
	var problem := await _ni4()
	return problem if problem != "" else await _without_files(_ni4)


func _ni4() -> String:
	# Without a warning, with the near one, and with a tribunal due.
	for scrutiny: int in [3, 4, 6]:
		for stance: String in Balance.STANCES:
			for agenda: String in Balance.AGENDAS:
				for name: String in [Wide.LONG_NAME, Wide.library_name()]:
					var state := Wide._fullest(stance, scrutiny, agenda)
					state.wizard.name = name
					var panel := await _panels._open(Wide.picture(state))
					var may_scroll := scrutiny != 3 or name == Wide.LONG_NAME
					var problem := _fits(panel, may_scroll)
					_panels._close(panel)
					if problem != "":
						return "%s, %s, %s, Scrutiny %d: %s" % [name, stance, agenda, scrutiny, problem]
	return ""


func _fits(panel: WizardPanel, may_scroll: bool) -> String:
	var scroll: ScrollContainer = panel.get_node("Scroll")
	var parts: Control = scroll.get_node("Parts")
	var texts := Wide.texts_of(panel)
	for want: String in ["Æther 10", "Allies 10", "Apprenti 10, 10 busy", "Prestige 10",
			"Resources 10", "+3 Æther every season"]:
		if want not in texts:
			return "'%s' is not in %s" % [want, texts]
	if panel.size != Wide.SIZE or scroll.size.x != PANEL_INSIDE:
		return "the panel is %s, and %f inside" % [panel.size, scroll.size.x]
	if scroll.get_h_scroll_bar().visible or parts.size.x > PANEL_INSIDE:
		return "the parts are %f wide" % parts.size.x
	if Wide.too_wide(parts) != "":
		return Wide.too_wide(parts)
	var left: Control = parts.get_node("Backgrounds/apprenti")
	var right: Control = parts.get_node("Backgrounds/prestige")
	if right.position.x - left.get_rect().end.x != COLUMN_GAP:
		return "the columns are at %s and %s" % [left.get_rect(), right.get_rect()]
	var above: Control = parts.get_node("Traits")
	var below: Control = parts.get_node("Backgrounds")
	if below.position.y - above.get_rect().end.y != PART_GAP:
		return "the parts are at %s and %s" % [above.get_rect(), below.get_rect()]
	if not may_scroll and scroll.get_v_scroll_bar().visible:
		return "it scrolls, %f in %f" % [parts.size.y, scroll.size.y]
	return ""


func test_presenting_again_adds_no_node() -> String:
	var problem := await _same_nodes()
	return problem if problem != "" else await _without_files(_same_nodes)


func _same_nodes() -> String:
	var main := await _open(_usual())
	var problem := ""
	for path: String in ["TopBar", "WizardPanel"]:
		var part := main.get_node(path)
		# A part that was never shown has its icons as well.
		var alone: Control = load(part.scene_file_path).instantiate()
		Wide.root().add_child(alone)
		var counts := [_nodes(alone)]
		alone.free()
		for time in 3:
			counts.append(_nodes(part))
			part.call("present", main.session.picture())
			await Wide.frames(1)
		counts.append(_nodes(part))
		if counts.min() != counts.max():
			problem = "%s has %s nodes" % [path, counts]
	_screen._close(main)
	return problem


# --- helpers ---

## Runs a check with every picture missing, and always brings them back. A check that stops
## at a script error gives no text, and so fails.
func _without_files(check: Callable) -> String:
	ArtFixtures.begin()
	var problem: Variant = await check.call()
	ArtFixtures.end()
	return "" if problem is String and problem == "" else "without files: %s" % str(problem)


## The main scene with that picture.
func _open(picture: Dictionary) -> Main:
	var main := await _full._open()
	await _full._show(main, picture)
	return main


## Every number of PLACES, some Apprenti busy, and no warning.
func _usual() -> Dictionary:
	var picture := Full._picture_of(Fixtures.state("F", {
		"step": "stance", "aether": 7, "allies": 4, "apprenti": 3, "busy": 2, "prestige": 5,
		"resources": 6, "scrutiny": 2,
	}))
	picture["view"]["actions_left"] = MOST_ACTIONS
	picture["view"]["influence"] = 10
	return picture


func _each_place(main: Main, files: bool) -> String:
	for row: Array in PLACES:
		var problem := _wrong(main.get_node(row[0]), row[1], row[2], files)
		if problem != "":
			return "%s: %s" % [row[0], problem]
	var icons := 0
	for path: String in ["TopBar", "WizardPanel"]:
		for child in main.get_node(path).find_children("*", "TextureRect", true, false):
			icons += 1 if child is NumberIcon else 0
	return "" if icons == PLACES.size() else "there are %d icons" % icons


func _wrong(label: Label, id: String, words: String, files: bool) -> String:
	if label.text != words or not label.is_visible_in_tree():
		return "the word is '%s', or hidden" % label.text
	if label.get_theme_color("font_color").to_html() != COLOUR:
		return "the word is %s" % label.get_theme_color("font_color").to_html()
	var icon: NumberIcon = label.get_node("NumberIcon")
	# Where the first letter stands in the label.
	var letter := label.get_character_bounds(0)
	if not files:
		if icon.is_visible_in_tree():
			return "there is an icon"
		return "" if letter.position.x == 0 else "the word begins at %f" % letter.position.x
	if not icon.is_visible_in_tree() or icon.texture != Art.find("icons", id):
		return "the icon is hidden or another one"
	if icon.size != Vector2(SIDE, SIDE):
		return "the icon is %s" % icon.size
	if (icon.modulate * icon.self_modulate).to_html() != COLOUR:
		return "the icon is %s" % (icon.modulate * icon.self_modulate).to_html()
	if icon.position.x != 0 or letter.position.x != SIDE + GAP:
		return "the icon is at %f and the word at %f" % [icon.position.x, letter.position.x]
	if absf(icon.get_rect().get_center().y - letter.get_center().y) > 1:
		return "the icon is not level with the word"
	return ""


## The least width of each label. In a column some are wider than that.
func _widths(main: Main) -> Array[float]:
	var widths: Array[float] = []
	for row: Array in PLACES:
		widths.append((main.get_node(row[0]) as Label).get_minimum_size().x)
	return widths


func _nodes(part: Node) -> int:
	return part.find_children("*", "", true, false).size()

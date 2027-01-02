extends RefCounted
## The backgrounds of the title page and the council page: BG1 to BG6 of
## hub/specs/art-on-screen.md. BG7 is for a person.
##
## Nothing is drawn in a headless run, so BG3 works out what would be behind each text.

const Alone := preload("res://tests/test_ui_agenda_page.gd")
const Council := preload("res://tests/test_ui_council_page.gd")
const Full := preload("res://tests/test_ui_heading_font.gd")
const Screen := preload("res://tests/test_ui_main.gd")
const Shared := preload("res://tests/test_ui_library.gd")
const Wide := preload("res://tests/test_ui_wizard_panel.gd")
const TitleScene := preload("res://scenes/ui/title_page.tscn")
const CouncilScene := preload("res://scenes/ui/council_page.tscn")

const PICTURE := Vector2i(256, 144)
const VEIL := Color("#17181C", 0.86)
const PANEL := Color("#23252B")
const TITLE_PARTS: Array[String] = [
	"Parts/Body/Title", "Parts/Body/NameLead", "Parts/Body/NameField",
]
const TITLE_BUTTONS: Array[String] = ["Parts/Foot/Begin", "Parts/Foot/Quit"]
const ENOUGH := 4.5
## The styles of a button that can be pressed, each with the colour of its text.
const BUTTON_STYLES := {
	"normal": "font_color",
	"hover": "font_hover_color",
	"pressed": "font_pressed_color",
	"hover_pressed": "font_hover_pressed_color",
}
const SCROLL_STEP := 200

var _full := Full.new()
var _screen := Screen.new()


# --- BG1 and BG2 ---

func test_bg1_the_title_page_with_and_without() -> String:
	return await _with_fixtures(_with_and_without.bind(["title"]))


func test_bg2_the_council_pages_with_and_without() -> String:
	return await _with_fixtures(_with_and_without.bind(["council", "council_result"]))


## Without, with, and without again, in the same scene.
func _with_and_without(pages: Array) -> String:
	var main := await _full._open()
	var problem := ""
	for row: Array in _longest():
		if problem != "" or row[1]["page"] not in pages:
			continue
		ArtFixtures.begin()
		await _full._show(main, row[1])
		var page := _screen._shown(main)
		var places := _places(page)
		var nodes := main.get_tree().get_node_count()
		problem = _has_none(page)
		for there: bool in [true, false]:
			if there:
				_add_both(Color.WHITE)
			else:
				ArtFixtures.begin()
			await _full._show(main, row[1])
			if problem == "":
				problem = _has_one(page) if there else _has_none(page)
			if problem == "" and _places(page) != places:
				problem = "a control has another place"
			if problem == "" and main.get_tree().get_node_count() != nodes:
				problem = "%d nodes, and then %d" % [nodes, main.get_tree().get_node_count()]
			if problem != "":
				problem = "%s, picture %s: %s" % [row[0], there, problem]
				break
	_screen._close(main)
	return problem


func test_starting_over_adds_no_nodes() -> String:
	return await _with_fixtures(_start_over)


func _start_over() -> String:
	_add_both(Color.WHITE)
	var main := await _screen._open()
	var counts := []
	for i in 4:
		main.handle("begin", ["Ada"])
		main.handle("start_over", [])
		await Wide.frames(3)
		counts.append(main.get_tree().get_node_count())
	var problem := _has_one(_screen._shown(main))
	_screen._close(main)
	if counts.count(counts[0]) != counts.size():
		return "the numbers of nodes are %s" % [counts]
	return problem


# --- BG3 ---

func test_bg3_every_text_can_be_read() -> String:
	return await _with_fixtures(_every_text)


func _every_text() -> String:
	var main := await _full._open()
	var problem := ""
	var seen := {}
	for under: Color in [Color.WHITE, Color.BLACK]:
		ArtFixtures.begin()
		_add_both(under)
		for row: Array in _longest():
			if problem != "":
				break
			await _full._show(main, row[1])
			var page := _screen._shown(main)
			problem = _has_one(page)
			if problem == "":
				problem = await _weak_anywhere(page, under, seen)
			# The terms of a Censure, if one can be looked at.
			for opener in _full._openers(page):
				if problem == "":
					opener.pressed.emit()
					await Wide.frames(2)
					seen["terms"] = true
					problem = await _weak_anywhere(page, under, seen)
			if problem != "":
				problem = "%s over %s: %s" % [row[0], under, problem]
	_screen._close(main)
	if problem != "":
		return problem
	for kind: String in ["Label", "Button", "LineEdit", "disabled", "terms"]:
		if not seen.has(kind):
			return "no %s was looked at" % kind
	return ""


## The check can fail: on each page with a veil that is too thin, and with one too small.
func test_bg3_a_weak_veil_is_found() -> String:
	return await _with_fixtures(_weak_veil)


func _weak_veil() -> String:
	_add_both(Color.WHITE)
	var main := await _full._open()
	var problem := ""
	for row: Array in _longest():
		await _full._show(main, row[1])
		var page := _screen._shown(main)
		var veil: ColorRect = _veils(page)[0]
		veil.color.a = 0.5
		var found := _weak(page, Color.WHITE, {})
		veil.color.a = VEIL.a
		if not found.contains("to 1"):
			problem = "%s: a veil of 0.5 gives '%s'" % [row[0], found]
			break
		var size := veil.size
		veil.size.x = size.x / 2
		found = _weak(page, Color.WHITE, {})
		veil.size = size
		if not found.contains("partly"):
			problem = "%s: half a veil gives '%s'" % [row[0], found]
			break
		problem = _weak(page, Color.WHITE, {})
		if problem != "":
			break
	_screen._close(main)
	return problem


## The table of 7.2, to show that the sums are right.
func test_bg3_the_numbers_of_the_spec() -> String:
	for row: Array in [
		[OrderStyle.TEXT, 9.5, 15.0], [OrderStyle.QUIET_TEXT, 5.1, 8.0],
		[OrderStyle.WARNING, 6.3, 9.9],
	]:
		var got := [_contrast(row[0], Color.WHITE.blend(VEIL)),
				_contrast(row[0], Color.BLACK.blend(VEIL))]
		if absf(got[0] - row[1]) > 0.06 or absf(got[1] - row[2]) > 0.06:
			return "expected %s, got %s" % [row, got]
	return ""


# --- BG4 ---

func test_bg4_the_window_changes_its_size() -> String:
	return await _with_fixtures(_window_sizes)


func _window_sizes() -> String:
	_add_both(Color.WHITE)
	var main := await _full._open()
	var problem := ""
	for row: Array in _longest():
		await _full._show(main, row[1])
		var page := _screen._shown(main)
		var sizes := {}
		# The first one once more, so that it also gets smaller.
		for window: Vector2i in Full.WINDOWS + [Full.WINDOWS[0]]:
			Alone.root().size = window
			await Wide.frames(2)
			sizes[page.size] = true
			var wrong := _has_one(page)
			if wrong == "":
				wrong = _weak(page, Color.WHITE, {})
			if problem == "" and wrong != "":
				problem = "%s in %s: %s" % [row[0], window, wrong]
		if problem == "" and sizes.size() < 3:
			problem = "%s: the page had only the sizes %s" % [row[0], sizes.keys()]
	_screen._close(main)
	return problem


func test_bg4_the_veils_follow_their_contents() -> String:
	return await _with_fixtures(_contents_move)


func _contents_move() -> String:
	_add_both(Color.WHITE)
	var main := await _full._open()
	var page := _screen._shown(main)
	var before := _veils(page).map(func(veil: ColorRect) -> Rect2: return veil.get_rect())
	# Each of these moves or widens something, one of them from outside the veil's parts.
	page.get_node("Parts/Body/NameField").custom_minimum_size.x = 700
	page.get_node("Parts/Foot/Quit").text = "Quit, and never come back"
	page.get_node("Parts").add_theme_constant_override("separation", 90)
	page.get_node("Parts/Foot").custom_minimum_size.y = 80
	await Wide.frames(2)
	var after := _veils(page).map(func(veil: ColorRect) -> Rect2: return veil.get_rect())
	var problem := _has_one(page)
	_screen._close(main)
	if before[0] == after[0] or before[1] == after[1]:
		return "nothing moved"
	return problem


## A picture of any shape fills the page, and keeps its own proportions.
func test_bg4_pictures_of_other_shapes() -> String:
	return await _with_fixtures(_other_shapes)


func _other_shapes() -> String:
	var main := await _full._open()
	var problem := ""
	for size: Vector2i in [Vector2i(40, 400), Vector2i(3000, 20), Vector2i(1, 1)]:
		ArtFixtures.begin()
		ArtFixtures.add("title", "background", "png", size, Color.RED)
		await _full._show(main, _full._picture_at("title"))
		if problem == "":
			problem = _has_one(_screen._shown(main))
	_screen._close(main)
	return problem


# --- BG5 ---

func test_bg5_no_other_page_has_a_background() -> String:
	return await _with_fixtures(_other_pages)


func _other_pages() -> String:
	_add_both(Color.WHITE)
	var main := await _full._open()
	var problem := ""
	# Those that have one are shown first, so that they could leave it behind.
	for id: String in ["title", "council"]:
		await _full._show(main, _full._picture_at(id))
		if _backgrounds(main) != 1:
			problem = "%s has %d backgrounds" % [id, _backgrounds(main)]
	for id: String in ["tribunal", "tribunal_result", "event", "origin"]:
		var picture := _full._picture_at(id)
		await _full._show(main, picture)
		if problem != "":
			break
		if picture["page"] != id:
			problem = "the page for %s is %s" % [id, picture["page"]]
		elif _backgrounds(main) != 0:
			problem = "%s has a background" % id
		elif not _has_panel(_screen._shown(main)):
			problem = "%s has lost its panel" % id
	_screen._close(main)
	return problem


# --- BG6 ---

func test_bg6_every_button_works() -> String:
	return await _with_fixtures(_buttons_work)


func _buttons_work() -> String:
	for row: Array in _longest():
		ArtFixtures.begin()
		var without := await _clicks(row[1], false)
		_add_both(Color.WHITE)
		var with := await _clicks(row[1], true)
		if without.is_empty() or without != with:
			return "%s: without %s, with %s" % [row[0], without, with]
		for clicked: Array in with:
			# Opening and closing the terms of a Censure is the page's own affair.
			if clicked[1].is_empty() and not clicked[0].begins_with("Censure"):
				return "%s: '%s' sent nothing" % [row[0], clicked[0]]
	return ""


## Nothing of the backdrop is under the mouse, in the veil or beside it.
func test_bg6_the_backdrop_takes_no_clicks() -> String:
	return await _with_fixtures(_no_clicks)


func _no_clicks() -> String:
	_add_both(Color.WHITE)
	var page := await _alone(_full._picture_at("title"), [])
	var field: Control = page.get_node("Parts/Body/NameField")
	page.get_node("Parts/Foot/Quit").grab_focus()
	var problem := ""
	for part in page.get_node("Backdrop").get_children():
		if part.mouse_filter != Control.MOUSE_FILTER_IGNORE or part.focus_mode != Control.FOCUS_NONE:
			problem = "%s takes the mouse or the focus" % part.name
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = Alone.root().get_final_transform() * field.get_global_rect().get_center()
		event.global_position = event.position
		Alone.root().push_input(event)
	await Alone.frame()
	if problem == "" and not field.has_focus():
		problem = "the field cannot be clicked"
	page.free()
	return problem


## For each enabled button: its text, what a click on it sent, and the texts then in sight.
## Each is clicked on a page of its own.
func _clicks(picture: Dictionary, there: bool) -> Array:
	var got := []
	var count := 1
	var i := 0
	while i < count:
		var sent := []
		var page := await _alone(picture, sent)
		var enabled := Alone.buttons(page).filter(
				func(button: Button) -> bool: return not button.disabled)
		count = enabled.size()
		if page.get_node("Backdrop").visible != there:
			page.free()
			return ["the background is not as it should be"]
		if count > 0:
			var text: String = enabled[i].text
			if page is CouncilPage:
				await Council.click(page, enabled[i])
			else:
				await Alone.click(enabled[i])
			got.append([text, sent.duplicate(true), Alone.texts(page)])
		page.free()
		i += 1
	return got


# --- what a page has ---

## "" if the page has its picture and its veils, each in its place.
static func _has_one(page: Control) -> String:
	var backdrop: Node2D = page.get_node("Backdrop")
	if page.get_child(0) != backdrop or backdrop.z_index != 0:
		return "the backdrop is not behind everything"
	var picture: TextureRect = backdrop.get_child(0)
	if not picture.is_visible_in_tree() or picture.texture == null:
		return "there is no picture"
	if not picture.get_global_rect().is_equal_approx(page.get_global_rect()):
		return "the picture is at %s, the page at %s" % [
				picture.get_global_rect(), page.get_global_rect()]
	if picture.stretch_mode != TextureRect.STRETCH_KEEP_ASPECT_COVERED:
		return "the picture is stretched"
	if not page.get_theme_stylebox("panel") is StyleBoxEmpty:
		return "the page still has its panel"
	var want: Array[Rect2] = [page.get_global_rect()]
	if page is TitlePage:
		want = [_around(page, TITLE_PARTS).grow(24), _around(page, TITLE_BUTTONS).grow(8)]
	var veils := _veils(page)
	if veils.size() != want.size():
		return "there are %d veils" % veils.size()
	for i in want.size():
		if not veils[i].is_visible_in_tree() or not veils[i].color.is_equal_approx(VEIL):
			return "veil %d is not in sight, or %s" % [i, veils[i].color]
		if not veils[i].get_global_rect().is_equal_approx(want[i]):
			return "veil %d is at %s, not %s" % [i, veils[i].get_global_rect(), want[i]]
	return ""


static func _has_none(page: Control) -> String:
	for part in page.get_node("Backdrop").get_children():
		if part.is_visible_in_tree():
			return "%s is in sight" % part.name
	if page.get_node("Backdrop").get_child(0).texture != null:
		return "the picture is still held"
	return "" if _has_panel(page) else "the page has not its panel"


static func _has_panel(page: Control) -> bool:
	var panel := page.get_theme_stylebox("panel") as StyleBoxFlat
	return panel != null and panel.bg_color.is_equal_approx(PANEL)


static func _veils(page: Control) -> Array:
	return page.get_node("Backdrop").get_children().slice(1)


static func _around(page: Control, paths: Array[String]) -> Rect2:
	var rect: Rect2 = page.get_node(paths[0]).get_global_rect()
	for path in paths:
		rect = rect.merge(page.get_node(path).get_global_rect())
	return rect


## Every control of the page but the backdrop's, with its place and whether it is in sight.
static func _places(page: Control) -> Array:
	var backdrop := page.get_node("Backdrop")
	return page.find_children("*", "Control", true, false).filter(
			func(control: Control) -> bool: return not backdrop.is_ancestor_of(control)
	).map(func(control: Control) -> Array:
			return [control.name, control.get_global_rect(), control.is_visible_in_tree()])


## How many pictures in sight are a stand-in. There are only those of the backgrounds.
static func _backgrounds(main: Main) -> int:
	return Alone.in_sight(main).filter(func(control: Control) -> bool:
			return control is TextureRect and control.texture in ArtFixtures._held).size()


# --- BG3: what is behind a text ---

## Scrolls through the page, and names a text that is too weak at any place.
func _weak_anywhere(page: Control, under: Color, seen: Dictionary) -> String:
	var body := page.get_node("Parts/Body") as ScrollContainer
	if body == null:
		return _weak(page, under, seen)
	var bar := body.get_v_scroll_bar()
	for at in range(0, maxi(1, ceili(bar.max_value - bar.page)) + SCROLL_STEP, SCROLL_STEP):
		body.scroll_vertical = at
		await Alone.frame()
		var problem := _weak(page, under, seen)
		if problem != "":
			return problem
	return ""


## Names a text in sight on the page that has less than 4.5 to 1, or lies partly outside
## something that is behind it. `under` is the colour of the picture. Counts in `seen`.
static func _weak(page: Control, under: Color, seen: Dictionary) -> String:
	# What has been drawn before, in order: [rect, colour].
	var boxes := []
	var drawn: Array[CanvasItem] = []
	_in_order(page, drawn)
	for item in drawn:
		var control := item as Control
		if control == null:
			continue
		var rect := _seen_part(page, control)
		if control is TextureRect and control.texture != null:
			boxes.append([rect, under])
		elif control is ColorRect:
			boxes.append([rect, control.color])
		var looks := _looks(control)
		if looks.is_empty():
			continue
		if "text" in control and control.text != "" and control.self_modulate.a > 0 \
				and rect.has_area():
			seen[control.get_class()] = true
			if control is Button and control.disabled:
				seen["disabled"] = true
			for look: Array in looks:
				var problem := _look_problem(rect, boxes + _box(rect, look[0]), look[1], under)
				if problem != "":
					return "'%s' %s" % [control.text, problem]
		boxes.append_array(_box(rect, looks[0][0]))
	return ""


## Everything in sight, in the order in which it is drawn.
static func _in_order(item: Node, drawn: Array[CanvasItem]) -> void:
	if not item is CanvasItem or not item.visible:
		return
	drawn.append(item)
	for child in item.get_children():
		_in_order(child, drawn)


## Without what a part that scrolls cuts off.
static func _seen_part(page: Control, control: Control) -> Rect2:
	var rect := control.get_global_rect()
	var around := control.get_parent_control()
	while around != null and around != page:
		if around.clip_contents:
			rect = rect.intersection(around.get_global_rect())
		around = around.get_parent_control()
	return rect


## Each way the control can look: [style box or null, colour of its text].
static func _looks(control: Control) -> Array:
	if control is Button:
		if control.disabled:
			return [[control.get_theme_stylebox("disabled"),
					control.get_theme_color("font_disabled_color")]]
		return BUTTON_STYLES.keys().map(func(style: String) -> Array: return [
				control.get_theme_stylebox(style), control.get_theme_color(BUTTON_STYLES[style])])
	if control is LineEdit:
		return [[control.get_theme_stylebox("normal"), control.get_theme_color("font_color")]]
	if control is Label:
		return [[null, control.get_theme_color("font_color")]]
	if control is PanelContainer or control is Panel:
		return [[control.get_theme_stylebox("panel"), Color.WHITE]]
	return []


static func _box(rect: Rect2, style: StyleBox) -> Array:
	var flat := style as StyleBoxFlat
	return [] if flat == null or not flat.draw_center else [[rect, flat.bg_color]]


static func _look_problem(rect: Rect2, boxes: Array, ink: Color, under: Color) -> String:
	var behind := under
	var partly := false
	for box: Array in boxes:
		var colour: Color = box[1]
		if box[0].grow(0.1).encloses(rect):
			# What is opaque hides whatever was wrong under it.
			partly = partly and colour.a < 1
			behind = behind.blend(colour)
		elif box[0].intersects(rect):
			partly = true
	if partly:
		return "lies partly outside what is behind it"
	var contrast := _contrast(ink, behind)
	return "" if contrast >= ENOUGH else "has %.2f to 1" % contrast


## By the WCAG formula.
static func _contrast(a: Color, b: Color) -> float:
	var first := _luminance(a)
	var second := _luminance(b)
	return (maxf(first, second) + 0.05) / (minf(first, second) + 0.05)


static func _luminance(color: Color) -> float:
	var linear := color.srgb_to_linear()
	return 0.2126 * linear.r + 0.7152 * linear.g + 0.0722 * linear.b


# --- helpers ---

## Whatever the test does, the real pictures are back afterwards. An error fails it, also
## one that stops it: what it gives back then is "".
func _with_fixtures(test: Callable) -> String:
	var errors := Shared.ErrorLog.new()
	OS.add_logger(errors)
	ArtFixtures.begin()
	var problem: Variant = await test.call()
	ArtFixtures.end()
	OS.remove_logger(errors)
	return str(problem) if errors.messages.is_empty() else "errors: %s" % [errors.messages]


static func _add_both(colour: Color) -> void:
	ArtFixtures.add("title", "background", "webp", PICTURE, colour)
	ArtFixtures.add("places", "council", "webp", PICTURE, colour)


## The three pages with the longest content, as [what it is, picture].
func _longest() -> Array:
	var typed := Session.new(Full.Whole.SEED)
	typed.begin(Wide.LONG_NAME)
	typed.back()
	var council := {"step": "council", "motion": Full._longest_motion()}
	var open := council.merged({"finished": [false, false, false]})
	return [
		["title", typed.picture()],
		["council, all refused", Full._refused(Full._picture_of(Full._full(council)))],
		["council, all open", Full._picture_of(Full._full(open))],
		["council_result", Full._after(Full._full(council), "vote", ["for"])],
	]


## The page without the rest of the screen, as large as it is there.
static func _alone(picture: Dictionary, sent: Array) -> Control:
	var of_title: bool = picture["page"] == "title"
	var page := await Alone.open(TitleScene if of_title else CouncilScene,
			Vector2(1280, 684) if of_title else Vector2(660, 544), picture, sent)
	page.position.x = 0
	await Alone.frame()
	return page

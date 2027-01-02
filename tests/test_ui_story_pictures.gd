extends RefCounted
## The pictures across the top of scenes, events, opportunities and endings: SP1 to SP11
## of hub/specs/art-on-screen.md. SP12 is for a person.
##
## Every picture here is a stand-in, so the results stay the same once there are real ones.

const Alone := preload("res://tests/test_ui_agenda_page.gd")
const Approaches := preload("res://tests/test_ui_approach_list.gd")
const Endings := preload("res://tests/test_ui_ending_page.gd")
const Events := preload("res://tests/test_ui_event_page.gd")
const Headings := preload("res://tests/test_ui_heading_font.gd")
const Parts := preload("res://tests/test_ui_roll_panel.gd")
const Scenes := preload("res://tests/test_ui_scene_page.gd")
const Shared := preload("res://tests/test_ui_library.gd")
const Whole := preload("res://tests/test_ui_whole_screen.gd")
const Wide := preload("res://tests/test_ui_wizard_panel.gd")

const SCENE_IDS: Array[String] = [
	"urchin_city", "urchin_alley", "devotee_gate", "devotee_infirmary", "citadel_years",
]
const ENDING_IDS: Array[String] = [
	"agenda_completed", "time_up_seated", "time_up_rival", "expelled",
]
const CHALLENGES := 12
## Each page that has a picture, to its scene. `scene_after` is `scene` with its closing text.
const PAGES := {
	"scene": preload("res://scenes/ui/scene_page.tscn"),
	"scene_after": preload("res://scenes/ui/scene_page.tscn"),
	"event": preload("res://scenes/ui/event_page.tscn"),
	"event_result": preload("res://scenes/ui/event_page.tscn"),
	"opportunity": preload("res://scenes/ui/opportunity_page.tscn"),
	"ending": preload("res://scenes/ui/ending_page.tscn"),
}
const SCENE_SIZE := Vector2(660, 684)
const SEASON_SIZE := Vector2(660, 492)
## So high that nothing scrolls.
const TALL := Vector2(660, 1600)
const MARGIN := 8.0
const HEIGHT := 215.0
## What is in sight at once of a body that scrolls.
const BODY := 435.0

const FILE := Vector2i(1320, 440)
const COLOUR := Color(0.2, 0.4, 0.6)
const WIDEST := Vector2i(2560, 1080)

var _library: Library = Library.make(Shared.shipped_data())
var _headings := Headings.new()
var _scenes := Scenes.new()
var _events := Events.new()
var _endings := Endings.new()


# --- SP1 to SP6: there, and missing ---

func test_sp1_a_scene_has_its_picture() -> String:
	return await _guarded(_each_with.bind(["scene", "scene_after"], SCENE_IDS))


func test_sp2_a_scene_without_files() -> String:
	return await _guarded(_each_without.bind(["scene", "scene_after"], SCENE_IDS))


func test_sp3_an_event_with_and_without() -> String:
	return await _guarded(_both.bind("event", _challenge_ids()))


func test_sp4_a_result_has_the_picture_of_its_event() -> String:
	return await _guarded(_both.bind("event_result", _challenge_ids()))


## The same page goes from the event to its result, and the picture stays where it is.
func test_sp4_the_page_does_not_jump() -> String:
	return await _guarded(_sp4_stays)


func _sp4_stays() -> String:
	var stand_in := _only("event", Whole.EVENT)
	var page := await _open("event", Whole.EVENT)
	var before := _picture_of(page).get_global_rect()
	_body(page).scroll_vertical = 100
	await Wide.frames(1)
	page.call("present", _shown("event_result", Whole.EVENT))
	await Wide.frames(2)
	var after := _picture_of(page).get_global_rect()
	var problem := _has_picture(page, stand_in)
	page.free()
	return problem if problem != "" or before == after else "from %s to %s" % [before, after]


func test_sp5_an_opportunity_with_and_without() -> String:
	return await _guarded(_both.bind("opportunity", _challenge_ids()))


func test_sp6_an_ending_with_and_without() -> String:
	return await _guarded(_both.bind("ending", ENDING_IDS))


func test_the_ids_are_those_of_the_data() -> String:
	var scenes: Array = Fixtures.data().origins["scenes"].map(
			func(scene: Dictionary) -> String: return scene["id"])
	var endings: Array = Shared.shipped_data()["endings"]["endings"].keys()
	for pair: Array in [[scenes, SCENE_IDS.duplicate()], [endings, ENDING_IDS.duplicate()]]:
		pair[0].sort()
		pair[1].sort()
		if pair[0] != Array(pair[1]):
			return "%s are not %s" % pair
	return "" if _challenge_ids().size() == CHALLENGES else "%s" % [_challenge_ids()]


## With room for everything, so that no scroll bar makes a difference.
func test_a_picture_moves_the_rest_by_its_height_and_one_gap() -> String:
	return await _guarded(_moves_the_rest)


func _moves_the_rest() -> String:
	for kind: String in PAGES:
		var id := _ids(kind)[0]
		ArtFixtures.begin()
		var without := await _open(kind, id, TALL)
		var before := _places(without)
		without.free()
		_only(kind, id)
		var page := await _open(kind, id, TALL)
		var lines: Control = _picture_of(page).get_parent()
		var step: float = HEIGHT + lines.get_theme_constant("separation")
		var after := _places(page)
		var picture := Alone.in_sight(page).find(_picture_of(page))
		var problem := ""
		if picture == -1 or after.size() != before.size() + 1:
			problem = "%d controls without, and %d with" % [before.size(), after.size()]
		else:
			after.remove_at(picture)
		var controls := Alone.in_sight(page)
		controls.erase(_picture_of(page))
		for i in before.size():
			if problem != "":
				break
			var want: Rect2 = before[i][2]
			if controls[i] == lines:
				# It begins where it did, and is higher if it is not stretched already.
				continue
			if lines is VBoxContainer and lines.name == "Lines":
				if lines.is_ancestor_of(controls[i]):
					want.position.y += step
			elif controls[i].name == "Title":
				want.position.y += step
			elif controls[i].name == "Body":
				want.position.y += step
				want.size.y -= step
			if after[i][2] != want or after[i][3] != before[i][3]:
				problem = "%s is at %s, not %s" % [controls[i].name, after[i][2], want]
		page.free()
		if problem != "":
			return "%s: %s" % [kind, problem]
	return ""


# --- SP7 ---

func test_sp7_the_longest_content_at_the_five_sizes() -> String:
	return await _guarded(_sp7)


func _sp7() -> String:
	var rows := _headings._longest().filter(func(row: Array) -> bool: return PAGES.has(row[0]))
	var main := await _headings._open()
	var errors := Shared.ErrorLog.new()
	OS.add_logger(errors)
	var problem := ""
	var seen := {}
	for with: bool in [false, true]:
		ArtFixtures.begin()
		if with:
			_add_all()
		for window in Headings.WINDOWS:
			Alone.root().size = window
			await Wide.frames(2)
			for row: Array in rows:
				if problem != "":
					break
				await _headings._show(main, row[1])
				seen[row[0]] = true
				problem = _unfit(_headings._screen._shown(main), with)
				if problem == "" and not errors.messages.is_empty():
					problem = "errors: %s" % [errors.messages.slice(0, 3)]
				if problem != "":
					problem = "%s in %s, %s a picture: %s" % [
							row[0], window, "with" if with else "without", problem]
	OS.remove_logger(errors)
	_headings._screen._close(main)
	if problem == "" and seen.size() != PAGES.size():
		problem = "only %s were looked at" % [seen.keys()]
	return problem


## A page that is new gets the focus, and that may not scroll the picture away.
func test_a_page_opens_with_its_body_at_the_top() -> String:
	return await _guarded(_at_the_top)


func _at_the_top() -> String:
	_add_all()
	for kind: String in PAGES:
		var main := await _headings._open()
		await _headings._show(main, _headings._picture_at(kind))
		await Wide.frames(3)
		var page := _headings._screen._shown(main)
		var problem := _has_picture(page, _picture_of(page).texture)
		var focused := Alone.root().gui_get_focus_owner()
		if problem == "" and (focused == null or not page.is_ancestor_of(focused)):
			problem = "the focus is on %s" % focused
		_headings._screen._close(main)
		if problem != "":
			return "%s: %s" % [kind, problem]
	return ""


# --- SP8 ---

## A headless run draws nothing. What covers the place without stretching is the way the
## picture is drawn in it.
func test_sp8_another_shape_covers_its_place() -> String:
	return await _guarded(_sp8)


func _sp8() -> String:
	# The size of the file, and that of the window.
	for row: Array in [
		[Vector2i(400, 400), Headings.WINDOWS[0]], [Vector2i(2000, 200), Headings.WINDOWS[0]],
		[FILE, WIDEST],
	]:
		for kind: String in PAGES:
			ArtFixtures.begin()
			var main := await _headings._open()
			Alone.root().size = row[1]
			var shown := _headings._picture_at(kind)
			_add_all(row[0])
			await _headings._show(main, shown)
			var page := _headings._screen._shown(main)
			var picture := _picture_of(page)
			var problem := _has_picture(page, picture.texture)
			if problem == "" and picture.texture.get_size() != Vector2(row[0]):
				problem = "the picture is %s" % picture.texture.get_size()
			if problem == "" and row[1] == WIDEST and picture.size.x < 1000:
				problem = "it is only %f wide" % picture.size.x
			if problem == "" and picture.stretch_mode != TextureRect.STRETCH_KEEP_ASPECT_COVERED:
				problem = "it is stretched, or does not cover its place"
			_headings._screen._close(main)
			if problem != "":
				return "%s, %s in %s: %s" % [kind, row[0], row[1], problem]
	return ""


# --- SP9 ---

func test_sp9_an_open_roll_panel_is_seen_whole() -> String:
	return await _guarded(_sp9)


func _sp9() -> String:
	_add_all()
	var whole := 0
	for id in _challenge_ids():
		for changes: Dictionary in [{}, Parts.fullest()]:
			var event := Parts.shown(Parts.with_challenge(id, changes))
			var page := await _open_picture("event", _event(event))
			var list: ApproachList = page.get_node("Parts/Body/Lines/Approaches")
			var panel: Control = list.get_node("RollPanel")
			var sight := _body(page).get_global_rect()
			var problem := ""
			for place: int in event["entries"].size():
				# Not every approach has a roll, and the last entry may be to decline.
				if problem != "" or not event["entries"][place].has("preview"):
					continue
				await Events._bring_into_sight(page, Approaches._rows(list)[place])
				await Approaches._choose(list, place, 0)
				await Wide.frames(2)
				var rect := panel.get_global_rect()
				if not panel.is_visible_in_tree():
					problem = "the panel of %d is not open" % place
				elif rect.size.y <= BODY:
					whole += 1
					if not sight.grow(0.5).encloses(rect):
						problem = "the panel of %d is at %s, not in %s" % [place, rect, sight]
				elif not sight.grow(0.5).encloses(
						panel.get_node("Lines/Foot/Commit").get_global_rect()):
					problem = "the end of the panel of %d is out of sight" % place
			page.free()
			if problem != "":
				return "%s with %s: %s" % [id, changes, problem]
	return "" if whole > 20 else "only %d were seen whole" % whole


# --- SP10 ---

func test_sp10_the_actions_have_no_picture() -> String:
	return await _guarded(_sp10)


## The result of an action is shown on `actions` itself. `action_result` comes only when an
## Agenda is completed, so there the picture is of a challenge on the table.
func _sp10() -> String:
	_add_all()
	var session := _headings._whole._at("actions")
	var main := await _headings._open()
	await _headings._show(main, session.picture())
	var problem := await _headings._press(main, ActionsWords.TAKE)
	var approaches: Control = _headings._screen._shown(main).find_child("Approaches", true, false)
	if problem == "" and not approaches.is_visible_in_tree():
		problem = "the challenge is not open"
	if problem == "":
		problem = _has_none(main)
	if problem == "" and not session.send("act", [ActionsWords.TAKE, Whole.OPPORTUNITY + ":0", 0]):
		problem = "the action was refused"
	var over := _headings._picture_at("action_result")
	over["table"] = Challenges.table(Parts.with_challenge(Whole.OPPORTUNITY))
	for shown: Dictionary in [session.picture(), over]:
		if problem == "":
			await _headings._show(main, shown)
			problem = _has_none(main)
			if problem != "":
				problem = "the result on %s: %s" % [shown["page"], problem]
	_headings._screen._close(main)
	return problem


# --- SP11 ---

func test_sp11_a_picture_does_not_stay_for_the_next_id() -> String:
	return await _guarded(_sp11)


func _sp11() -> String:
	for kind: String in PAGES:
		var ids := _ids(kind)
		for place in ids.size():
			var next := ids[(place + 1) % ids.size()]
			var stand_in := _only(kind, ids[place])
			var page := await _open(kind, ids[place])
			var nodes := page.find_children("*", "StoryPicture", true, false).size()
			var problem := _has_picture(page, stand_in)
			if kind not in ["scene", "scene_after"]:
				_body(page).scroll_vertical = 100
			await Wide.frames(1)
			page.call("present", _shown(kind, next))
			await Wide.frames(2)
			if problem == "" and page.find_children("*", "StoryPicture", true, false).size() != nodes:
				problem = "the number of pictures has changed"
			if problem == "":
				problem = await _as_without(page, kind, next)
			page.free()
			if problem != "":
				return "%s, %s after %s: %s" % [kind, next, ids[place], problem]
	return ""


# --- with and without ---

## Calls end() whatever comes of it. See art_fixtures.gd.
func _guarded(part: Callable) -> String:
	ArtFixtures.begin()
	var problem: Variant = await part.call()
	ArtFixtures.end()
	return str(problem)


func _both(kind: String, ids: Array[String]) -> String:
	var problem := await _each_with([kind], ids)
	return problem if problem != "" else await _each_without([kind], ids)


## Only the one file is there each time, so a picture of another id or folder is found out.
func _each_with(kinds: Array, ids: Array[String]) -> String:
	for kind: String in kinds:
		for id in ids:
			var stand_in := _only(kind, id)
			var page := await _open(kind, id)
			var problem := _has_picture(page, stand_in)
			var body := page.get_node("Parts/Body") as RichTextLabel
			if problem == "" and body != null and body.get_content_height() > body.size.y:
				problem = "the text is %d high in %f" % [body.get_content_height(), body.size.y]
			page.free()
			if problem != "":
				return "%s %s, with a picture: %s" % [kind, id, problem]
	return ""


func _each_without(kinds: Array, ids: Array[String]) -> String:
	ArtFixtures.begin()
	for kind: String in kinds:
		for id in ids:
			var page := await _open(kind, id)
			var problem := await _as_without(page, kind, id)
			page.free()
			if problem != "":
				return "%s %s, without a picture: %s" % [kind, id, problem]
	return ""


## In sight across the page, 215 high, above the title, with the body at the top.
func _has_picture(page: Control, stand_in: Texture2D) -> String:
	var picture := _picture_of(page)
	var title := _title_of(page)
	if not picture.is_visible_in_tree() or stand_in == null or picture.texture != stand_in:
		return "the picture is not in sight"
	if picture.get_index() != 0 or title.get_index() != 1:
		return "picture and title are not the first two things"
	var want := Rect2(page.global_position + Vector2(MARGIN, MARGIN),
			Vector2(page.size.x - 2 * MARGIN, HEIGHT))
	var body := page.get_node("Parts/Body") as ScrollContainer
	if body != null:
		if body.scroll_vertical != 0:
			return "the body is scrolled to %d" % body.scroll_vertical
		if body.get_v_scroll_bar().visible:
			want.size.x -= body.get_v_scroll_bar().size.x
	if picture.get_global_rect() != want:
		return "it is at %s, not %s" % [picture.get_global_rect(), want]
	var gap: float = title.global_position.y - want.end.y
	if gap != picture.get_parent().get_theme_constant("separation") or gap < MARGIN:
		return "the title is %f under it" % gap
	return "" if title.text != "" and title.is_visible_in_tree() else "there is no title"


## No picture, the title at the top margin, and everything as on a page that has no place
## for a picture.
func _as_without(page: Control, kind: String, id: String) -> String:
	if _picture_of(page).is_visible_in_tree() or _picture_of(page).texture != null:
		return "there is a picture"
	var top := _title_of(page).global_position - page.global_position
	if top != Vector2(MARGIN, MARGIN):
		return "the title is at %s" % top
	var got := _places(page)
	var bare := await _open(kind, id, Vector2.ZERO, true)
	var want := _places(bare)
	bare.free()
	# The window is as it was for the page that is still there.
	Alone.root().size = Headings.WINDOWS[0]
	if got.size() != want.size():
		return "there are %d controls, not %d" % [got.size(), want.size()]
	for i in got.size():
		if got[i] != want[i]:
			return "expected %s, got %s" % [want[i], got[i]]
	return ""


## Name, class, place and text of each control in sight. A name the engine gave is left out.
static func _places(page: Control) -> Array:
	return Alone.in_sight(page).map(func(control: Control) -> Array:
			return ["" if "@" in control.name else str(control.name), control.get_class(),
					control.get_global_rect(), control.get("text")])


## No story picture and no stand-in in sight, whatever shows it.
static func _has_none(main: Main) -> String:
	for control: Control in Alone.in_sight(main):
		if control is StoryPicture or control is TextureRect and control.texture != null \
				and control.texture.resource_path.begins_with(ArtFixtures.NO_ART):
			return "%s shows a picture" % control.get_path()
	return ""


## For SP7: what is out of sight in the foot, too wide, or cut off, or lies over another.
func _unfit(page: Control, with: bool) -> String:
	var picture := _picture_of(page)
	if with:
		var wrong := _has_picture(page, picture.texture)
		if wrong != "":
			return wrong
	elif picture.visible:
		return "there is a picture"
	var window := Alone.root().get_visible_rect()
	for control: Control in Alone.in_sight(page.get_node("Parts/Foot")):
		var rect := control.get_global_rect()
		if not (page.get_global_rect().encloses(rect) and window.encloses(rect)):
			return "%s in the foot is at %s" % [control.name, rect]
	for part: Control in [page, page.get_node("Parts/Body")]:
		if Wide.too_wide(part) != "":
			return Wide.too_wide(part)
	var body := page.get_node("Parts/Body")
	if body is ScrollContainer and body.get_h_scroll_bar().visible:
		return "it scrolls sideways"
	for control: Control in Alone.in_sight(page):
		if control is Label and control.get_visible_line_count() < control.get_line_count():
			return "'%s' is cut off" % control.text
	for column: Node in [page.get_node("Parts"), picture.get_parent()]:
		var end := -INF
		for part: Control in column.get_children():
			if not part.visible:
				continue
			if part.position.y < end + MARGIN:
				return "%s begins at %f, and what is above it ends at %f" % [
						part.name, part.position.y, end]
			end = part.position.y + part.size.y
	return ""


# --- stand-ins ---

## The one file there is.
static func _only(kind: String, id: String) -> Texture2D:
	ArtFixtures.begin()
	return ArtFixtures.add(_folder(kind), id, "png", FILE, COLOUR)


## A file for every page.
static func _add_all(size: Vector2i = FILE) -> void:
	for kind: String in ["scene", "event", "ending"]:
		for id in _ids(kind):
			ArtFixtures.add(_folder(kind), id, "webp", size, COLOUR)


static func _folder(kind: String) -> String:
	match kind:
		"scene", "scene_after":
			return "origins"
		"ending":
			return "endings"
	return "challenges"


static func _ids(kind: String) -> Array[String]:
	match kind:
		"scene", "scene_after":
			return SCENE_IDS
		"ending":
			return ENDING_IDS
	return _challenge_ids()


static func _challenge_ids() -> Array[String]:
	var ids: Array[String] = []
	for challenge: Dictionary in Fixtures.data().challenges:
		ids.append(challenge["id"])
	return ids


# --- pages ---

static func _picture_of(page: Control) -> StoryPicture:
	return page.find_children("*", "StoryPicture", true, false)[0]


static func _title_of(page: Control) -> Label:
	return page.get_node("Parts/Title" if page is ScenePage else "Parts/Body/Lines/Title")


static func _body(page: Control) -> ScrollContainer:
	return page.get_node("Parts/Body")


## The page alone in the window, as large as at 1280 by 720 unless a size is given. With
## `bare` the picture's node is taken out before anything has its place.
func _open(kind: String, id: String, size: Vector2 = Vector2.ZERO, bare: bool = false) -> Control:
	return await _open_picture(kind, _shown(kind, id), size, bare)


func _open_picture(kind: String, shown: Dictionary, size: Vector2 = Vector2.ZERO,
		bare: bool = false) -> Control:
	Alone.root().size = Headings.WINDOWS[0]
	var page: Control = PAGES[kind].instantiate()
	page.tree_exited.connect(func() -> void: Alone.root().size = Vector2i(64, 64))
	Alone.root().add_child(page)
	page.position = Vector2(270, 36)
	page.size = size if size != Vector2.ZERO else (
			SCENE_SIZE if page is ScenePage else SEASON_SIZE)
	page.call("present", shown)
	if bare:
		_picture_of(page).free()
	await Wide.frames(3)
	return page


## What the page is given. A challenge is given to each kind of page, also where the game
## would draw it as the other kind.
func _shown(kind: String, id: String) -> Dictionary:
	match kind:
		"scene", "scene_after":
			return _scene(id, kind == "scene_after")
		"event":
			return _event(Parts.shown(Parts.with_challenge(id)))
		"event_result":
			return _events._result(Parts.with_challenge(id), 0, Approaches.WIN)
		"opportunity":
			var challenge := Parts.shown(Parts.with_challenge(id))
			return {
				"page": kind, "library": _library, "ends_next": false,
				"table": [challenge.merged({"seasons_left": 3})],
				"page_entries": [{"kind": "challenge_drawn", "challenge": id}],
			}
	return _endings._over(Fixtures.state("V", {"steps": 4}), id, "kem")


func _event(challenge: Dictionary) -> Dictionary:
	return {"page": "event", "library": _library, "event": challenge}


## With `closing` the page after the choice, also for a scene that has no closing text.
func _scene(id: String, closing: bool) -> Dictionary:
	for origin: String in Scenes.SCENES:
		var place: int = Scenes.SCENES[origin].keys().find(id)
		if place == -1:
			continue
		var shown := _scenes._picture(_scenes._at(origin, place))
		if closing:
			shown["setup"] = shown["setup"].merged({"step": ScenePage.AFTER, "choices": []}, true)
		return shown
	return {}

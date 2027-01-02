extends RefCounted
## The emblem on every badge, and the tag that says an Order's name: EM1 to EM8 of
## hub/specs/art-on-screen.md. EM9 and EM10 are for a person.
##
## Everything is looked at in the main scene, as the player sees it.

const BadgeScene := preload("res://scenes/ui/order_badge.tscn")
const Alone := preload("res://tests/test_ui_agenda_page.gd")
const Badges := preload("res://tests/test_ui_order_badge.gd")
const Full := preload("res://tests/test_ui_heading_font.gd")
const Screen := preload("res://tests/test_ui_main.gd")
const Whole := preload("res://tests/test_ui_whole_screen.gd")
const Wide := preload("res://tests/test_ui_wizard_panel.gd")

## The table of 2.1: the size of the emblem at each place. The five uses of the table of
## six seats are five places.
const SIZES := {
	"strip": 16, "heading": 16, "row": 16, "panel sides": 16, "stance sides": 16,
	"council": 20, "council_result": 20, "tribunal": 20, "tribunal_result": 20,
	"councilor": 20, "ending": 20, "card": 28, "order": 32,
}
## The places of 2.1 where the name stands beside the badge. All others are those of 2.2.
const BESIDE_ITS_NAME: Array[String] = ["row", "order"]
const WARNING := "Scroll/Parts/Watched/Warning"
const TABLE := "Parts/Body/Lines/Table"
const TAG_GAP := 4.0
const FRAME_OUTSIDE := 3.0
const LEAST_DIFFERENCE := 0.15
## A point of the top bar with nothing to hover over.
const AWAY := Vector2(2, 2)

var _screen := Screen.new()
var _full := Full.new()
var _whole := Whole.new()


# --- EM1 and EM2 ---

func test_em1_every_order_at_every_place_has_its_emblem() -> String:
	return await _every_badge(true)


func test_em2_without_files_the_letters_are_there() -> String:
	ArtFixtures.begin()
	var problem: Variant = await _every_badge(false)
	ArtFixtures.end()
	return str(problem)


## The Orders the game shows at a place, with the player in each of their three. Those it
## never shows there are then given to a badge of that place.
func _every_badge(files: bool) -> String:
	var main := await _full._open()
	# Place to the Orders that were seen there.
	var seen := {}
	var problem := ""
	for own in Balance.PLAYER_ORDERS:
		for row: Array in _shows(own):
			await _show(main, row)
			var places := _places(main, row[0])
			for place: String in places:
				var orders: Dictionary = seen.get_or_add(place, {})
				for order: String in places[place]:
					orders[order] = true
					if problem == "":
						problem = _wrong_emblem(places[place][order], order, SIZES[place], files)
					if problem != "":
						problem = "%s at %s: %s" % [order, place, problem]
						break
				if own != Balance.PLAYER_ORDERS[-1] or places[place].is_empty():
					continue
				var badge: OrderBadge = places[place].values()[0]
				for order: String in Badges.EXPECTED:
					if problem != "" or orders.has(order):
						continue
					badge.show_order(order)
					await Wide.frames(2)
					orders[order] = true
					problem = _wrong_emblem(badge, order, SIZES[place], files)
					if problem != "":
						problem = "%s, given to %s: %s" % [order, place, problem]
			await _leave(main)
	_screen._close(main)
	if problem != "":
		return problem
	for place: String in SIZES:
		if seen.get(place, {}).size() != Badges.EXPECTED.size():
			return "at %s only %s were seen" % [place, seen.get(place, {}).keys()]
	return ""


func _wrong_emblem(badge: OrderBadge, order: String, size: int, files: bool) -> String:
	var want: Array = Badges.EXPECTED[order]
	var ink := Color(want[1])
	var emblem: TextureRect = badge.get_node("Emblem")
	var letters: Label = badge.get_node("Text")
	if letters.text != want[2] or not letters.is_visible_in_tree():
		return "the letters are '%s', or hidden" % letters.text
	if letters.self_modulate.a != (0.0 if files else 1.0) or letters.modulate.a != 1.0:
		return "the letters have alpha %f" % letters.self_modulate.a
	if letters.get_theme_color("font_color") != ink:
		return "the letters are %s" % letters.get_theme_color("font_color")
	if emblem.is_visible_in_tree() != files:
		return "the emblem is %s" % ("missing" if files else "there")
	var least := Vector2(letters.get_combined_minimum_size().x, letters.size.y)
	if files:
		if emblem.texture.resource_path.get_file().get_basename() != order:
			return "the emblem is %s" % emblem.texture.resource_path
		if emblem.size != Vector2(size, size):
			return "the emblem is %s" % emblem.size
		if emblem.modulate * emblem.self_modulate != ink:
			return "the emblem is tinted %s" % (emblem.modulate * emblem.self_modulate)
		if not badge.get_global_rect().encloses(emblem.get_global_rect()):
			return "the emblem is outside the plate"
		least.x = maxf(least.x, size)
	# The place may keep more room, as the cards of `order` do.
	if badge.size.x != maxf(least.x + 4, badge.custom_minimum_size.x):
		return "the plate is %f wide, and its contents %f" % [badge.size.x, least.x]
	return ""


# --- EM3 ---

func test_em3_the_emblems_can_be_told_apart_at_16() -> String:
	var images := {}
	for order: String in Badges.EXPECTED:
		images[order] = _small(Art.find("orders", order))
		if images[order] == null:
			return "%s has no image" % order
	var orders := images.keys()
	var pairs := 0
	for i in orders.size():
		for j in range(i + 1, orders.size()):
			pairs += 1
			var sum := 0.0
			for x in 16:
				for y in 16:
					sum += absf(images[orders[i]].get_pixel(x, y).a - images[orders[j]].get_pixel(x, y).a)
			if sum / 256 < LEAST_DIFFERENCE:
				return "%s and %s differ by %f" % [orders[i], orders[j], sum / 256]
	return "" if pairs == 15 else "%d pairs were compared" % pairs


## The picture at 16 by 16. Without a screen a texture may have no image. Then the file
## itself is read.
static func _small(picture: Texture2D) -> Image:
	var image := picture.get_image()
	if image == null or image.is_empty():
		image = Image.new()
		if image.load_svg_from_string(FileAccess.get_file_as_string(picture.resource_path)) != OK:
			return null
	if image.is_compressed():
		image.decompress()
	image.clear_mipmaps()
	image.convert(Image.FORMAT_RGBA8)
	image.resize(16, 16, Image.INTERPOLATE_LANCZOS)
	return image


# --- EM4 ---

func test_em4_the_mouse_and_the_focus_say_the_name() -> String:
	return await _every_name()


func test_em4_the_same_without_files() -> String:
	ArtFixtures.begin()
	var problem: Variant = await _every_name()
	ArtFixtures.end()
	return str(problem)


func _every_name() -> String:
	var main := await _full._open()
	var seen := {}
	var problem := ""
	for row: Array in _shows("ars"):
		await _show(main, row)
		var places := _places(main, row[0])
		for place: String in places:
			if place in BESIDE_ITS_NAME:
				continue
			for order: String in places[place]:
				seen[place] = seen.get(place, 0) + 1
				var badge: OrderBadge = places[place][order]
				problem = await _says_its_name(main, badge, _asked(main, badge), order)
				if problem != "":
					problem = "%s at %s: %s" % [order, place, problem]
					break
			if problem != "":
				break
		await _leave(main)
		if problem != "":
			break
	_screen._close(main)
	if problem != "":
		return problem
	for place: String in SIZES:
		var want := 0 if place in BESIDE_ITS_NAME else 6
		if place == "heading":
			want = 4
		elif place == "ending":
			want = 3
		elif place == "card":
			want = 1
		elif place.ends_with("sides"):
			# The player's own Order is on no side.
			want = 5
		if seen.get(place, 0) != want:
			return "at %s %d badges were tried, not %d" % [place, seen.get(place, 0), want]
	return ""


func _says_its_name(main: Main, badge: OrderBadge, asked: Control, order: String) -> String:
	await _bring_into_sight(asked)
	var names: Dictionary = JSON.parse_string(
			FileAccess.get_file_as_string("res://assets/data/names.json"))
	var full_name: String = names[order]["name"]
	if full_name != Badges.EXPECTED[order][3]:
		return "names.json has '%s'" % full_name
	if not _tags(main).is_empty():
		return "a tag is there before"
	var ways := {"the middle": asked.get_global_rect().get_center()}
	if asked != badge:
		# The whole seat counts, and not only the badge on it.
		ways["a corner"] = asked.get_global_rect().end - Vector2(3, 3)
		ways["the badge"] = badge.get_global_rect().get_center()
	for way: String in ways:
		await _move_mouse(ways[way])
		if _tags(main) != [full_name]:
			return "with the mouse on %s the tags are %s" % [way, _tags(main)]
		var problem := _misplaced(badge)
		if problem != "":
			return problem
		await _move_mouse(AWAY)
		if not _tags(main).is_empty():
			return "the mouse has left, and the tags are %s" % [_tags(main)]
	asked.grab_focus()
	await Wide.frames(2)
	if _tags(main) != [full_name]:
		return "with the focus the tags are %s" % [_tags(main)]
	if badge.get_node("Frame").visible != (asked == badge):
		return "the frame for the focus is wrong"
	var outside := badge.get_global_rect().grow(FRAME_OUTSIDE)
	if asked == badge and badge.get_node("Frame").get_global_rect() != outside:
		return "the frame is at %s" % badge.get_node("Frame").get_global_rect()
	# It stays as long as one of the two is there.
	await _move_mouse(asked.get_global_rect().get_center())
	await _move_mouse(AWAY)
	if _tags(main) != [full_name]:
		return "the tag goes with the mouse, and the focus is still there"
	asked.release_focus()
	await Wide.frames(2)
	if not _tags(main).is_empty() or badge.get_node("Frame").visible:
		return "the focus has left, and the tags are %s" % [_tags(main)]
	return ""


## At the badge's left edge and 4 under it, or else moved no further than it must be.
func _misplaced(badge: OrderBadge) -> String:
	var tag: Control = badge.get_node("Tag")
	var label: Label = tag.get_node("Name")
	var window := Alone.root().get_visible_rect()
	var at := badge.get_global_rect()
	var rect := tag.get_global_rect()
	if label.get_theme_font_size("font_size") != 16 or label.get_line_count() != 1:
		return "the name is not in body text on one line"
	if rect.size != tag.get_combined_minimum_size():
		return "the tag is %s, and needs %s" % [rect.size, tag.get_combined_minimum_size()]
	if not window.encloses(rect):
		return "the tag is at %s, outside %s" % [rect, window]
	var below := at.end.y + TAG_GAP
	var fits := below + rect.size.y <= window.end.y
	var want := Vector2(minf(at.position.x, window.end.x - rect.size.x),
			below if fits else at.position.y - TAG_GAP - rect.size.y)
	return "" if rect.position.is_equal_approx(want) else "the tag is at %s, not %s" % [
			rect.position, want]


# --- EM5 ---

func test_em5_tags_are_in_the_window_and_move_nothing() -> String:
	var main := await _full._open()
	var problem := ""
	for row: Array in _shows("ars"):
		if row[0] not in ["stance", "council", "ending", "card"]:
			continue
		for window in Full.WINDOWS:
			Alone.root().size = window
			await _show(main, row)
			for badge: OrderBadge in _sayers(main):
				if problem == "":
					problem = await _moves_something(main, badge)
				if problem != "":
					problem = "%s in %s, %s: %s" % [
							row[0], window, badge.get_node("Text").text, problem]
					break
			await _leave(main)
			if problem != "":
				break
		if problem != "":
			break
	_screen._close(main)
	return problem


func _moves_something(main: Main, badge: OrderBadge) -> String:
	var asked := _asked(main, badge)
	# This may scroll to the badge, which is not what the tag does.
	asked.grab_focus()
	await Wide.frames(3)
	asked.release_focus()
	await Wide.frames(2)
	var before := _rects(main)
	asked.grab_focus()
	await Wide.frames(3)
	var problem := "" if _tags(main).size() == 1 else "the tags are %s" % [_tags(main)]
	if problem == "":
		problem = _misplaced(badge)
	var after := _rects(main)
	for control: Control in before:
		if problem == "" and after.get(control) != before[control]:
			problem = "%s moves from %s to %s" % [control, before[control], after.get(control)]
	if problem == "" and after.size() != before.size():
		problem = "%d controls, then %d" % [before.size(), after.size()]
	asked.release_focus()
	await Wide.frames(1)
	return problem


## Where every control in sight is, without tags and frames.
func _rects(main: Main) -> Dictionary:
	var rects := {}
	for control: Control in Alone.in_sight(main):
		if not (control.top_level or control.get_parent_control().top_level):
			rects[control] = control.get_global_rect()
	return rects


func test_a_tag_in_a_corner_goes_above_and_sideways() -> String:
	Alone.root().size = Screen.OPENS_AT
	var window := Alone.root().get_visible_rect()
	var problem := ""
	# In a part that scrolls and cuts off, and is as small as the badge.
	for place: Vector2 in [Vector2.ZERO, Vector2(window.end.x, 0), window.end, Vector2(0, window.end.y)]:
		var body := ScrollContainer.new()
		var badge: OrderBadge = BadgeScene.instantiate()
		badge.show_order("ars")
		badge.say_name("Ordo Ars", badge)
		body.add_child(badge)
		Alone.root().add_child(body)
		body.size = badge.get_combined_minimum_size()
		body.position = place.clamp(Vector2.ZERO, window.end - body.size)
		await Wide.frames(2)
		var at := body.get_global_rect()
		badge.grab_focus()
		await Wide.frames(2)
		if problem == "" and _tags(body) != ["Ordo Ars"]:
			problem = "at %s the tags are %s" % [place, _tags(body)]
		if problem == "":
			problem = _misplaced(badge)
		if problem == "" and body.get_global_rect() != at:
			problem = "the part has changed to %s" % body.get_global_rect()
		body.free()
	Alone.root().size = Vector2i(64, 64)
	return problem


## It follows when its badge is scrolled, and is not there while the badge is out of sight.
func test_a_tag_goes_with_a_badge_that_scrolls() -> String:
	var main := await _full._open()
	await _show(main, _shows("ars").filter(func(row: Array) -> bool: return row[0] == "ending")[0])
	var page := _screen._shown(main)
	var body: ScrollContainer = page.get_node("Parts/Body")
	var badge: OrderBadge = page.get_node("Parts/Body/Lines/Colleagues/Third/Head/Badge")
	badge.grab_focus()
	await Wide.frames(3)
	var problem := "" if _tags(main).size() == 1 else "there is no tag"
	body.scroll_vertical += 10
	await Wide.frames(3)
	if problem == "":
		problem = _misplaced(badge)
	body.scroll_vertical = 0
	await Wide.frames(3)
	if problem == "" and body.get_global_rect().intersects(badge.get_global_rect()):
		problem = "the badge is still in sight"
	if problem == "" and not _tags(main).is_empty():
		problem = "the badge is out of sight, and its tag is not"
	body.ensure_control_visible(badge)
	await Wide.frames(3)
	if problem == "" and _tags(main).size() != 1:
		problem = "the tag does not come back"
	_screen._close(main)
	return problem


# --- EM6 ---

func test_em6_nothing_opens_with_the_focus_on_a_badge() -> String:
	var main := await _full._open()
	var problem := ""
	var rows := Whole.PAGES.map(func(page: String) -> Array:
			return [page, _full._picture_at(page), ""])
	rows.append(["fault", Full._faults(), ""])
	rows.append_array(_shows("ars"))
	for row: Array in rows:
		await _show(main, row)
		problem = _on_a_badge()
		if problem == "" and main._seats.visible:
			for rival in Balance.RIVALS:
				main.handle("close_card", [])
				main.handle("open_card", [rival])
				await Wide.frames(2)
				if problem == "" and not main._card.is_ancestor_of(Alone.root().gui_get_focus_owner()):
					problem = "the focus is not on the card of %s" % rival
				if problem == "":
					problem = _on_a_badge()
			main.handle("close_card", [])
		if problem != "":
			problem = "%s: %s" % [row[0], problem]
			break
	_screen._close(main)
	return problem


## Two pages can be one scene, and then a badge that had the focus is still there.
func test_em6_also_when_a_badge_had_the_focus() -> String:
	var main := await _screen._open(GameFixtures.game("C", {"motion": "archive"}))
	_screen._shown(main).get_node(TABLE + "/Upper/verum/Lines/First/Badge").grab_focus()
	await Wide.frames(2)
	main.handle("vote", ["for"])
	await Wide.frames(3)
	var problem := _on_a_badge()
	if _screen._page(main) != "council_result":
		problem = "the page is %s" % _screen._page(main)
	_screen._close(main)
	return problem


func _on_a_badge() -> String:
	var focused := Alone.root().gui_get_focus_owner()
	if focused == null:
		return "nothing has the focus"
	return "the focus is on a badge" if focused is OrderBadge else ""


# --- EM7 ---

func test_em7_no_tag_is_left_on_the_next_page() -> String:
	var problem := ""
	for with_mouse: bool in [true, false]:
		for path: String in ["Seats/vendex/Plate", "Seats/indago/Lines/Parts/First/Badge",
				"heading", "table", "sides"]:
			var main := await _screen._open(GameFixtures.game("C", {"motion": "archive", "scrutiny": 6}))
			if path.begins_with("Seats"):
				# From a page with the strip to another with the same strip.
				await _screen._use(main, GameFixtures.game("G", {"step": "delegate", "aether": 0}))
			var badge: Control
			match path:
				"heading":
					badge = _badges_in(main._arenas.get_node("Parts/Heading"))[0]
				"table":
					badge = _screen._shown(main).get_node(TABLE + "/Lower/rutilis/Lines/First/Badge")
				"sides":
					badge = _badges_in(main._wizard.get_node(WARNING))[0]
				_:
					badge = main.get_node(path)
			if with_mouse:
				await _move_mouse(badge.get_global_rect().get_center())
			else:
				badge.grab_focus()
				await Wide.frames(2)
			var before := _tags(main)
			var page := _screen._page(main)
			if path.begins_with("Seats"):
				main.handle("delegate", ["aether"])
			else:
				main.handle("vote", ["for"])
			await Wide.frames(3)
			if problem == "" and (before.size() != 1 or _screen._page(main) == page):
				problem = "the tags were %s, and the page is %s" % [before, _screen._page(main)]
			if problem == "" and not _tags(main).is_empty():
				problem = "the tags are %s" % [_tags(main)]
			if problem != "" and not problem.begins_with("at "):
				problem = "at %s, with the %s: %s" % [path, "mouse" if with_mouse else "focus", problem]
			await _move_mouse(AWAY)
			_screen._close(main)
	return problem


func test_em7_no_tag_lies_over_a_card() -> String:
	var main := await _screen._open(GameFixtures.game("G", {"step": "delegate"}))
	var seat: Button = main.get_node("Seats/vendex/Plate")
	await _move_mouse(seat.get_global_rect().get_center())
	var before := _tags(main)
	await Alone.click(seat)
	await Wide.frames(2)
	var during := _tags(main)
	var problem := "" if main._card.visible else "the card is not open"
	await Wide.press(KEY_ESCAPE)
	await _move_mouse(AWAY)
	var after := _tags(main)
	_screen._close(main)
	# The seat has the focus again.
	if problem == "" and [before, during, after] != [["Ordo Vendex"], [], ["Ordo Vendex"]]:
		problem = "the tags are %s, then %s, then %s" % [before, during, after]
	return problem


## The heading of the arenas panel makes new badges each time.
func test_em7_a_tag_goes_with_its_badge() -> String:
	var main := await _screen._open(GameFixtures.game("G", {"step": "delegate"}))
	var problem := ""
	var nodes := {}
	for turn in 4:
		var badge: OrderBadge = _badges_in(main._arenas.get_node("Parts/Heading"))[turn]
		badge.grab_focus()
		await Wide.frames(2)
		if _tags(main).size() != 1:
			problem = "there is no tag"
		main.show_page()
		await Wide.frames(3)
		if is_instance_valid(badge):
			problem = "the badge is still there"
		if not _tags(main).is_empty():
			problem = "the tags are %s" % [_tags(main)]
		nodes[main.get_tree().get_node_count()] = true
	_screen._close(main)
	if problem == "" and nodes.size() != 1:
		problem = "the numbers of nodes are %s" % [nodes.keys()]
	return problem


# --- EM8 ---

func test_em8_a_whole_name_has_no_emblem() -> String:
	var main := await _full._open()
	await _show(main, _shows("ars").filter(func(row: Array) -> bool: return row[0] == "card")[0])
	var problem := ""
	for plate: OrderBadge in [main._wizard.get_node("Scroll/Parts/Origin/OrderPlate"),
			main._card.get_node("Parts/Body/Lines/Origin/Order")]:
		for order: String in Badges.EXPECTED:
			var full_name: String = Badges.EXPECTED[order][3]
			# Nothing may be left of what the badge was before.
			for first: bool in [false, true]:
				if first:
					plate.show_order(order)
					plate.say_name(full_name, plate)
					plate.grab_focus()
				plate.show_order(order, full_name)
				await Wide.frames(2)
				if problem == "":
					problem = _wrong_plate(plate, full_name)
				await _move_mouse(plate.get_global_rect().get_center())
				if problem == "" and not _tags(main).is_empty():
					problem = "%s: the tags are %s" % [full_name, _tags(main)]
				await _move_mouse(AWAY)
	_screen._close(main)
	return problem


static func _wrong_plate(plate: OrderBadge, full_name: String) -> String:
	var label: Label = plate.get_node("Text")
	if label.text != full_name or label.self_modulate.a != 1.0 or not label.is_visible_in_tree():
		return "expected %s, got '%s'" % [full_name, label.text]
	if plate.get_node("Emblem").visible:
		return "%s has an emblem" % full_name
	if plate.focus_mode != Control.FOCUS_NONE or plate.has_focus():
		return "%s takes the focus" % full_name
	var wide := label.get_combined_minimum_size().x + 10
	return "" if plate.size.x == wide else "%s is %f wide, not %f" % [full_name, plate.size.x, wide]


# --- what a badge is not ---

func test_a_badge_beside_its_name_takes_nothing() -> String:
	var main := await _full._open()
	var problem := ""
	var seen := 0
	for row: Array in _shows("ars"):
		await _show(main, row)
		var places := _places(main, row[0])
		for place: String in places:
			if place not in BESIDE_ITS_NAME:
				continue
			for badge: OrderBadge in places[place].values():
				seen += 1
				await _move_mouse(badge.get_global_rect().get_center())
				if badge.focus_mode != Control.FOCUS_NONE or not _tags(main).is_empty():
					problem = "at %s: the tags are %s" % [place, _tags(main)]
		await _move_mouse(AWAY)
		await _leave(main)
	_screen._close(main)
	return problem if problem != "" or seen > 0 else "no badge was looked at"


func test_enter_and_space_on_a_badge_send_nothing() -> String:
	var main := await _full._open()
	var sent := []
	for part: Control in [main._top_bar, main._seats, main._wizard, main._arenas, main._log,
			main._card] + main._pages.values():
		part.connect("command", func(id: String, args: Array) -> void: sent.append([id, args]))
	var problem := ""
	var seen := 0
	for row: Array in _shows("ars"):
		await _show(main, row)
		for badge: OrderBadge in Alone.badges(main):
			if _asked(main, badge) != badge or badge.get_focus_mode_with_override() != Control.FOCUS_ALL:
				continue
			seen += 1
			badge.grab_focus()
			for key: Key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				await Wide.press(key)
			if Alone.root().gui_get_focus_owner() != badge or not sent.is_empty():
				problem = "on %s, %s: it sent %s" % [row[0], badge.get_node("Text").text, sent]
		await _leave(main)
	_screen._close(main)
	return problem if problem != "" or seen > 0 else "no badge had the focus"


## Nothing of a tag takes the mouse, and a click where one lies goes to what is under it.
func test_a_click_goes_through_a_tag() -> String:
	var main := await _screen._open(GameFixtures.game("G", {"step": "delegate"}))
	var badge: OrderBadge = main.get_node("Seats/verum/Lines/Parts/First/Badge")
	main.get_node("Seats/verum/Plate").grab_focus()
	await Wide.frames(2)
	var place := (badge.get_node("Tag") as Control).get_global_rect().get_center()
	var under: Control = main.get_node("Seats/verum/Plate")
	var problem := "" if under.get_global_rect().has_point(place) else "the tag is not over the seat"
	await _move_mouse(place)
	if problem == "" and Alone.root().gui_get_hovered_control() != under:
		problem = "the mouse is over %s" % Alone.root().gui_get_hovered_control()
	await _move_mouse(AWAY)
	_screen._close(main)
	return problem


func test_a_badge_of_the_warning_brings_the_top_of_stance_into_sight() -> String:
	var main := await _full._open()
	await _show(main, _shows("ars")[0])
	var page := _screen._shown(main)
	var body: ScrollContainer = page.get_node("Parts/Body")
	var problem := ""
	for badge: OrderBadge in _badges_in(page.get_node("Parts/Body/Content/Warning")):
		body.scroll_vertical = 10000
		await Wide.frames(2)
		if body.scroll_vertical == 0:
			problem = "the page does not scroll"
		badge.grab_focus()
		await Wide.frames(2)
		if problem == "" and (body.scroll_vertical != 0
				or not body.get_global_rect().encloses(badge.get_global_rect())):
			problem = "it is scrolled to %d" % body.scroll_vertical
	_screen._close(main)
	return problem


# --- what is shown ---

## What has to be shown to see every place, with the player in that Order: a name, the
## picture, and the rival whose card is open or "".
func _shows(own: String) -> Array:
	var order := {"order": own}
	var state := Full._full({"step": "stance"}.merged(order))
	var council := {"step": "council", "motion": "archive"}.merged(order)
	var tribunal := {"step": "council", "sitting": true}.merged(order)
	var over := Full._full({"season": 8, "step": "rivals"}.merged(order))
	over.finish("expelled")
	var councilor := Fixtures.state("N", {"agenda": "grand_councilor", "steps": 4}.merged(order))
	return [
		["stance", Full._picture_of(state), ""],
		["council", Full._picture_of(Full._full(council)), ""],
		["council_result", Full._after(Full._full(council), "vote", ["for"]), ""],
		["tribunal", Full._picture_of(Full._full(tribunal)), ""],
		["tribunal_result", Full._after(Full._full(tribunal), "call_vote", []), ""],
		["councilor", Full._picture_of(councilor), ""],
		["ending", Full._picture_of(over), ""],
		["card", Full._picture_of(state), Balance.RIVALS[1]],
		["order", _full._picture_at("order"), ""],
	]


func _show(main: Main, row: Array) -> void:
	await _full._show(main, row[1])
	if row[0] == "councilor":
		var problem := await _full._press(main, "further_agenda")
		if problem != "":
			push_error(problem)
	if row[2] != "":
		main.handle("open_card", [row[2]])
		await Wide.frames(2)


func _leave(main: Main) -> void:
	main.handle("close_card", [])
	var focused := Alone.root().gui_get_focus_owner()
	if focused != null:
		focused.release_focus()
	await Wide.frames(1)


## The places of 2.1 to look at while that is shown, each with its badges by their Order.
func _places(main: Main, shown: String) -> Dictionary:
	var page := _screen._shown(main)
	var found := {}
	match shown:
		"stance":
			found = {
				"strip": main._seats, "heading": main._arenas.get_node("Parts/Heading"),
				"row": main._arenas.get_node("Parts/Rows"),
				"panel sides": main._wizard.get_node(WARNING),
				"stance sides": page.get_node("Parts/Body/Content/Warning"),
			}
		"card":
			found = {"card": main._card.get_node("Parts/Head")}
		"ending":
			found = {"ending": page.get_node("Parts/Body/Lines/Colleagues")}
		"councilor":
			found = {"councilor": page.find_children("*", "VoteTable", true, false).filter(
					func(table: Control) -> bool: return table.is_visible_in_tree())[0]}
		"order":
			found = {"order": page.get_node("Parts/Body/Cards")}
		_:
			found = {shown: page.get_node(TABLE)}
	for place: String in found:
		var by_order := {}
		for badge: OrderBadge in _badges_in(found[place]):
			for order: String in Badges.EXPECTED:
				if badge.get_node("Text").text == Badges.EXPECTED[order][2]:
					by_order[order] = badge
		found[place] = by_order
	return found


static func _badges_in(part: Node) -> Array:
	return Alone.in_sight(part).filter(
			func(control: Control) -> bool: return control is OrderBadge)


## What takes the hover and the focus for that badge: the button of a rival's seat, or
## the badge.
static func _asked(main: Main, badge: OrderBadge) -> Control:
	for rival in Balance.RIVALS:
		if main._seats.get_node(rival).is_ancestor_of(badge):
			return main._seats.get_node(rival + "/Plate")
	return badge


## The badges of 2.2 in sight that can be reached now. Under a card there are none.
static func _sayers(main: Main) -> Array:
	return _badges_in(main).filter(func(badge: OrderBadge) -> bool:
			return _asked(main, badge).get_focus_mode_with_override() == Control.FOCUS_ALL)


## The text of every tag in sight.
static func _tags(part: Node) -> Array:
	return part.find_children("Tag", "PanelContainer", true, false).filter(
			func(tag: Control) -> bool: return tag.is_visible_in_tree()).map(
			func(tag: Control) -> String: return tag.get_node("Name").text)


static func _bring_into_sight(control: Control) -> void:
	var around := control.get_parent()
	while around != null:
		if around is ScrollContainer:
			around.ensure_control_visible(control)
		around = around.get_parent()
	await Wide.frames(2)


## To a place in the units of the layout.
static func _move_mouse(place: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = Alone.root().get_final_transform() * place
	event.global_position = event.position
	Alone.root().push_input(event)
	await Wide.frames(2)

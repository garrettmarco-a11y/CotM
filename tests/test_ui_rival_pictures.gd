extends RefCounted
## The portrait on a rival's card, the face in their seat, and the number icons of both:
## RP1 to RP7, RP9 and, for seats and card, NI1 to NI3 of hub/specs/art-on-screen.md.
## RP8 is in test_ui_art.gd. RP10 and NI6 are for a person.

const Alone := preload("res://tests/test_ui_agenda_page.gd")
const Card := preload("res://tests/test_ui_rival_card.gd")
const Full := preload("res://tests/test_ui_heading_font.gd")
const Screen := preload("res://tests/test_ui_main.gd")
const Wide := preload("res://tests/test_ui_wizard_panel.gd")
const SeatsScene := preload("res://scenes/ui/seats.tscn")

const STRIP := Vector2(660, 52)
const PICTURE := Vector2i(640, 800)
const PORTRAIT := Vector2(160, 200)
const PORTRAIT_GAP := 12.0
const HEAD_GAP := 8.0
const FACE := Vector2(44, 44)
const FACE_AT := Vector2(3, 4)
const CUT := Rect2(160, 40, 320, 320)
const ICON := Vector2(16, 16)
const ICON_ROOM := 20.0
const TEXT := 16
const SMALL_TEXT := 14
const WORDS := Color("#ECE8DE")
const QUIET := Color("#A9ABB2")
const BANDS: Array[String] = ["low", "middling", "high"]
## One Regard in each band, in the order of BANDS.
const REGARDS: Array[int] = [-3, 0, 3]
const NAMES := {"verum": "Ilvaren", "vendex": "Hesh-Karu", "rutilis": "Casimir"}
const FULL_NAMES := {"verum": "Ordo Verum", "vendex": "Ordo Vendex", "rutilis": "Ordo Rutilis"}
## Word to icon in the card's table of numbers.
const CARD_ICONS := {
	"RegardName": "regard", "EvidenceName": "evidence", "InfluenceName": "influence",
}
const ALL: Array[String] = ["verum", "vendex", "rutilis"]
## The rivals who have a picture in RP3, RP4 and RP5.
const WHO_HAS_ONE := [ALL, [], ["vendex"]]

var _card := Card.new()
var _screen := Screen.new()


# --- the card ---

func test_rp1_the_portrait_is_on_the_card() -> String:
	return await _with_fixtures(_rp1)


func _rp1() -> String:
	_add(ALL, ["middling"])
	for rival in ALL:
		# Regard 0, so that the file is the one of the band.
		var card := await _open_card(_card._full(rival, "canto_magica", 0, 1), rival)
		var problem := _with_portrait(card, rival + "_middling")
		if problem == "":
			problem = await _stays_while_scrolling(card)
		card.free()
		if problem != "":
			return "%s: %s" % [rival, problem]
	return ""


func test_rp2_without_a_file_the_text_has_the_whole_card() -> String:
	return await _with_fixtures(_rp2)


func _rp2() -> String:
	for rival in ALL:
		var card := await _open_card(_card._full(rival, "canto_magica", 0, 1), rival)
		var problem := _without_portrait(card)
		card.free()
		if problem != "":
			return "%s: %s" % [rival, problem]
	return ""


func test_a_portrait_of_another_shape_is_shown_whole() -> String:
	return await _with_fixtures(_other_shape)


func _other_shape() -> String:
	ArtFixtures.add("rivals", "verum_middling", "png", Vector2i(400, 200), Color.RED)
	var card := await _open_card(Fixtures.state("V", {"regard": [0, 0, 0]}), "verum")
	var problem := _with_portrait(card, "verum_middling")
	card.free()
	return problem


# --- the strip ---

func test_rp3_three_faces() -> String:
	return await _with_fixtures(_strip_with.bind(ALL))


func test_rp4_no_face() -> String:
	return await _with_fixtures(_strip_with.bind([]))


func test_rp5_one_face() -> String:
	return await _with_fixtures(_strip_with.bind(["vendex"]))


func _strip_with(having: Array) -> String:
	_add_small()
	_add(having, ["middling"])
	var strip := await _open_strip(Fixtures.state("G", {"regard": [0, 0, 0]}))
	var problem := _right_strip(strip, having)
	_close_strip(strip)
	return problem


func test_rp6_the_longest_strip_fits_in_every_window() -> String:
	return await _with_fixtures(_rp6)


func _rp6() -> String:
	for having: Array in WHO_HAS_ONE:
		ArtFixtures.begin()
		_add_small()
		_add(having, ["middling"])
		var main: Main = await _screen._open(Game.from_state(_longest("ars")))
		var problem := ""
		for order in Balance.PLAYER_ORDERS:
			main.session.use_game(Game.from_state(_longest(order)))
			main.show_page()
			for window in Full.WINDOWS:
				Alone.root().size = window
				await Wide.frames(3)
				var wrong := _right_strip(main._seats, having)
				if wrong == "" and not _votes_twice(main._seats):
					wrong = "a second vote is not there"
				if wrong != "" and problem == "":
					problem = "%s in %s with %s: %s" % [order, window, having, wrong]
		_screen._close(main)
		if problem != "":
			return problem
	return ""


func test_rp7_the_file_of_the_band_on_card_and_seat() -> String:
	return await _with_fixtures(_rp7)


func _rp7() -> String:
	# The files there are, and the one wanted in each band.
	var rows := [
		[BANDS, ["verum_low", "verum_middling", "verum_high"]],
		[["middling"], ["verum_middling", "verum_middling", "verum_middling"]],
		[["low"], ["verum_low", "", ""]],
	]
	for row: Array in rows:
		ArtFixtures.begin()
		_add(["verum"], row[0])
		# The same card and the same strip go through all three bands.
		var first := Fixtures.state("V")
		var card := await _open_card(first, "verum")
		var strip := await _open_strip(first)
		var problem := ""
		for i in BANDS.size():
			var state := Fixtures.state("V", {"regard": [REGARDS[i], 0, 0]})
			if state.rivals.band("verum") != BANDS[i]:
				problem = "Regard %d is not %s" % [REGARDS[i], BANDS[i]]
			card.present(_card._picture(state, "verum"))
			strip.present(_strip_picture(state))
			await Wide.frames(2)
			var on_card: TextureRect = card.get_node("Parts/Portrait")
			var in_seat: TextureRect = strip.get_node("verum/Face/Picture")
			var got := [_file(on_card.texture) if on_card.is_visible_in_tree() else "",
				_file(in_seat.texture.atlas) if in_seat.is_visible_in_tree() else ""]
			if problem == "" and got != [row[1][i], row[1][i]]:
				problem = "with %s in the band %s: card and seat have %s" % [row[0], BANDS[i], got]
		card.free()
		_close_strip(strip)
		if problem != "":
			return problem
	return ""


func test_rp9_a_click_on_face_or_badge_opens_the_card_once() -> String:
	return await _with_fixtures(_rp9)


func _rp9() -> String:
	_add(ALL, ["middling"])
	var sent := []
	var strip := await _open_strip(Fixtures.state("G"), sent)
	var want := []
	for rival in ALL:
		for part: String in ["Face/Picture", "Lines/Parts/First/Badge"]:
			await _click(strip.get_node(rival).get_node(part).get_global_rect().get_center())
			want.append(["open_card", [rival]])
	_close_strip(strip)
	return "" if sent == want else "expected %s, it sent %s" % [want, sent]


func test_a_badge_on_a_face_still_says_its_name() -> String:
	return await _with_fixtures(_says_its_name)


func _says_its_name() -> String:
	_add(ALL, ["middling"])
	var strip := await _open_strip(Fixtures.state("G"))
	var problem := ""
	for rival in ALL:
		var tag: Control = strip.get_node(rival + "/Lines/Parts/First/Badge/Tag")
		var seen := [tag.is_visible_in_tree()]
		await _move_mouse(strip.get_node(rival + "/Face/Picture").get_global_rect().get_center())
		seen.append(tag.is_visible_in_tree())
		await _move_mouse(Vector2(700, 400))
		seen.append(tag.is_visible_in_tree())
		strip.get_node(rival + "/Plate").grab_focus()
		await Wide.frames(1)
		seen.append(tag.is_visible_in_tree())
		strip.get_node(rival + "/Plate").release_focus()
		await Wide.frames(1)
		seen.append(tag.is_visible_in_tree())
		if seen != [false, true, false, true, false]:
			problem = "%s: the tag was in sight: %s" % [rival, seen]
		if tag.get_node("Name").text != FULL_NAMES[rival]:
			problem = "%s: the tag says '%s'" % [rival, tag.get_node("Name").text]
	_close_strip(strip)
	return problem


## With portraits, then without, then with them again.
func test_pictures_come_and_go_and_no_node_is_added() -> String:
	return await _with_fixtures(_come_and_go)


func _come_and_go() -> String:
	var state := _longest("ars")
	var strip := await _open_strip(state)
	var card := await _open_card(state, "verum")
	var plain := [_layout(strip), _layout(card)]
	_close_strip(strip)
	card.free()

	_add(ALL, BANDS)
	strip = await _open_strip(state)
	card = await _open_card(state, "verum")
	var nodes := [_count(strip), _count(card)]
	var pictured := [_layout(strip), _layout(card)]
	var problem := _right_strip(strip, ALL)
	if problem == "":
		problem = _with_portrait(card, "verum_low")
	for there: bool in [false, true, false]:
		ArtFixtures.begin()
		if there:
			_add(ALL, BANDS)
		strip.present(_strip_picture(state))
		card.present(_card._picture(state, "verum"))
		await Wide.frames(3)
		var want: Array = pictured if there else plain
		var got := [_layout(strip), _layout(card)]
		for i in want.size():
			for path: String in want[i].merged(got[i]):
				if problem == "" and want[i].get(path) != got[i].get(path):
					problem = "pictures %s: %s is %s, not %s" % [
							there, path, got[i].get(path), want[i].get(path)]
		if problem == "" and [_count(strip), _count(card)] != nodes:
			problem = "there were %s nodes, now %s" % [nodes, [_count(strip), _count(card)]]
	_close_strip(strip)
	card.free()
	return problem


# --- the number icons ---

func test_ni1_seats_and_card_have_their_icons() -> String:
	# The real icons. A portrait that arrives later takes the seat's icon away, as it should.
	var state := Fixtures.state("G")
	var strip := await _open_strip(state)
	var problem := ""
	for rival in ALL:
		var note: Label = strip.get_node(rival + "/Lines/Parts/Second/Note")
		if not strip.get_node(rival + "/Face").visible:
			problem = _icon_fault(note, "regard", WORDS) if problem == "" else problem
		if not note.text.begins_with("Regard "):
			problem = "the seat of %s says '%s'" % [rival, note.text]
	_close_strip(strip)
	var card := await _open_card(state, "verum")
	for word: String in CARD_ICONS:
		var label: Label = card.get_node("Parts/Body/Lines/Numbers/" + word)
		if problem == "":
			problem = _icon_fault(label, CARD_ICONS[word], QUIET)
		if label.text.to_lower() != CARD_ICONS[word]:
			problem = "%s says '%s'" % [word, label.text]
	var others := card.find_children("NumberIcon", "", true, false).size()
	if problem == "" and others != CARD_ICONS.size():
		problem = "the card has %d icons" % others
	card.free()
	return problem


func test_ni2_without_files_the_words_begin_at_the_edge() -> String:
	var widths := await _word_widths()
	ArtFixtures.begin()
	# Given the icons alone, the widths are those with an icon whatever portraits there are.
	for id: String in CARD_ICONS.values():
		ArtFixtures.add("icons", id, "svg", Vector2i(64, 64), Color.WHITE)
	var with_icons: Variant = await _word_widths()
	ArtFixtures.begin()
	var without: Variant = await _word_widths()
	ArtFixtures.end()
	if not with_icons is Array or not without is Array:
		return "the words could not be measured"
	# The last three are the card's, where no portrait matters.
	if widths.slice(3) != with_icons.slice(3):
		return "real icons give %s, stand-ins %s" % [widths, with_icons]
	for i in with_icons.size():
		if without[i][1] != 0.0 or without[i][2]:
			return "without files word %d has %s" % [i, without[i]]
		if with_icons[i][0] - without[i][0] != ICON_ROOM or not with_icons[i][2]:
			return "word %d has %s, and without files %s" % [i, with_icons[i], without[i]]
	return ""


func test_ni3_the_widest_strip_fits_with_and_without_icons() -> String:
	return await _with_fixtures(_ni3)


func _ni3() -> String:
	for icons: bool in [true, false]:
		ArtFixtures.begin()
		if icons:
			_add_small()
		for order in Balance.PLAYER_ORDERS:
			var strip := await _open_strip(_longest(order))
			var problem := _right_strip(strip, [])
			_close_strip(strip)
			if problem != "":
				return "%s, icons %s: %s" % [order, icons, problem]
	return ""


# --- what is right ---

func _with_portrait(card: RivalCard, file: String) -> String:
	var portrait: TextureRect = card.get_node("Parts/Portrait")
	var head: Control = card.get_node("Parts/Head")
	var body: Control = card.get_node("Parts/Body")
	if not portrait.is_visible_in_tree() or _file(portrait.texture) != file:
		return "the portrait is not in sight, or not %s" % file
	var place := portrait.get_global_rect()
	if place.size != PORTRAIT:
		return "the portrait is %s" % place.size
	if place.position != Vector2(head.global_position.x, head.get_global_rect().end.y + HEAD_GAP):
		return "the portrait is at %s, the head at %s" % [place, head.get_global_rect()]
	if portrait.stretch_mode != TextureRect.STRETCH_KEEP_ASPECT_CENTERED:
		return "a portrait of another shape would not be whole"
	var text := body.get_global_rect()
	if text.position != Vector2(place.end.x + PORTRAIT_GAP, place.position.y):
		return "the text begins at %s, the portrait is at %s" % [text.position, place]
	if text.end != head.get_parent_control().get_global_rect().end:
		return "the text ends at %s" % text.end
	for control: Control in Alone.in_sight(body):
		if control.get_global_rect().intersects(place):
			return "%s lies under the portrait" % control.name
	return _card._unfit(card)


func _without_portrait(card: RivalCard) -> String:
	var portrait: TextureRect = card.get_node("Parts/Portrait")
	if portrait.is_visible_in_tree() or portrait.texture != null:
		return "there is a portrait"
	var head: Control = card.get_node("Parts/Head")
	var body: Control = card.get_node("Parts/Body")
	var want := Rect2(head.position.x, head.get_rect().end.y + HEAD_GAP, head.size.x,
			head.get_parent_control().size.y - head.size.y - HEAD_GAP)
	if body.get_rect() != want:
		return "the text is at %s, not %s" % [body.get_rect(), want]
	return _card._unfit(card)


func _stays_while_scrolling(card: RivalCard) -> String:
	var portrait: Control = card.get_node("Parts/Portrait")
	var body: ScrollContainer = card.get_node("Parts/Body")
	var before := portrait.get_global_rect()
	body.scroll_vertical = 100000
	await Wide.frames(2)
	if body.scroll_vertical == 0:
		return "there was nothing to scroll"
	if portrait.get_global_rect() != before:
		return "the portrait has moved to %s" % portrait.get_global_rect()
	var last: Control = card.get_node("Parts/Body/Lines/Seen")
	if last.get_global_rect().end.y > body.get_global_rect().end.y + 0.5:
		return "the end cannot be scrolled to"
	return _card._unfit(card)


## The strip with a face for each of `having`, and for nobody else.
func _right_strip(strip: Seats, having: Array) -> String:
	var least := strip.get_combined_minimum_size()
	if least.x > STRIP.x or strip.size.y != STRIP.y:
		return "the strip needs %s and is %s" % [least, strip.size]
	var size := TEXT if having.is_empty() else SMALL_TEXT
	var right := 0.0
	for seat: Control in strip.get_children():
		if seat.position.x < right or seat.get_rect().end.x > strip.size.x:
			return "the seat of %s is at %s" % [seat.name, seat.get_rect()]
		right = seat.get_rect().end.x
		var problem := _overlap(seat)
		for label: Label in _labels(seat):
			if label.get_theme_font_size("font_size") != size:
				problem = "'%s' is written at %d" % [
						label.text, label.get_theme_font_size("font_size")]
			if label.text == "":
				problem = "%s is empty" % label.name
		if problem == "" and str(seat.name) in ALL:
			problem = _right_seat(seat, str(seat.name) in having)
		if problem != "":
			return "%s: %s" % [seat.name, problem]
	return ""


func _right_seat(seat: Control, has_face: bool) -> String:
	var picture: TextureRect = seat.get_node("Face/Picture")
	var badge: Control = seat.get_node("Lines/Parts/First/Badge")
	var title: Label = seat.get_node("Lines/Parts/First/Title")
	var note: Label = seat.get_node("Lines/Parts/Second/Note")
	if not badge.is_visible_in_tree() or title.text != NAMES[seat.name]:
		return "badge or name is missing"
	if not note.is_visible_in_tree() or not note.text.begins_with("Regard "):
		return "Regard is missing"
	if note.global_position.y < title.get_global_rect().end.y:
		return "Regard is not on line 2"
	var icon_wanted := not has_face and Art.find("icons", "regard") != null
	if note.get_node("NumberIcon").visible != icon_wanted:
		return "Regard has its icon: %s" % (not icon_wanted)
	if picture.is_visible_in_tree() != has_face:
		return "the face is in sight: %s" % picture.is_visible_in_tree()
	var votes: Array = _labels(seat).filter(func(label: Label) -> bool: return "×" in label.text)
	for label: Label in votes:
		var line := title if has_face else note
		if absf(label.get_global_rect().get_center().y - line.get_global_rect().get_center().y) > 1:
			return "the second vote is not beside '%s'" % line.text
	if not has_face:
		if badge.global_position.x != seat.global_position.x + FACE_AT.x:
			return "the badge is at %s" % badge.global_position
		if title.global_position.y > badge.get_global_rect().end.y:
			return "the badge is not on line 1"
		return ""
	var face := picture.get_global_rect()
	if face != Rect2(seat.global_position + FACE_AT, FACE):
		return "the face is at %s in the seat at %s" % [face, seat.get_global_rect()]
	var cut := picture.texture as AtlasTexture
	if cut == null or cut.region != CUT or not _file(cut.atlas).begins_with(seat.name):
		return "the face is not cut from the portrait"
	var on := badge.get_global_rect()
	if not face.encloses(on) or on.position.x != face.position.x or on.end.y != face.end.y:
		return "the badge is at %s, the face at %s" % [on, face]
	if title.global_position.x != face.end.x + 4 or note.global_position.x != face.end.x + 4:
		return "the text begins at %s, the face is at %s" % [title.global_position, face]
	# Later in the tree is drawn over what comes before.
	return "" if badge.is_greater_than(picture) else "the badge is under the face"


## Two things in a seat that lie on each other, but for badge and face, or one that is
## not wholly in the seat.
func _overlap(seat: Control) -> String:
	# The letters in a badge are part of the badge.
	var parts := _labels(seat).filter(
			func(label: Label) -> bool: return not label.get_parent() is OrderBadge)
	parts.append_array(seat.find_children("Badge", "OrderBadge", true, false))
	var badge: Control = parts.back()
	var face: Control = seat.get_node_or_null("Face/Picture")
	if face != null and face.is_visible_in_tree():
		parts.append(face)
	for i in parts.size():
		if not seat.get_global_rect().encloses(parts[i].get_global_rect()):
			return "%s is at %s" % [parts[i].name, parts[i].get_global_rect()]
		for j in i:
			if [parts[j], parts[i]] != [badge, face] and parts[i].get_global_rect().intersects(
					parts[j].get_global_rect()):
				return "%s lies on %s" % [parts[i].name, parts[j].name]
	return ""


func _votes_twice(strip: Seats) -> bool:
	return ALL.all(func(rival: String) -> bool:
			return _labels(strip.get_node(rival)).filter(
					func(label: Label) -> bool: return label.text == "×2").size() == 1)


func _icon_fault(label: Label, id: String, colour: Color) -> String:
	var icon: TextureRect = label.get_node("NumberIcon")
	if not icon.is_visible_in_tree() or icon.texture != Art.find("icons", id):
		return "'%s' has no icon" % label.text
	if icon.size != ICON or not icon.modulate.is_equal_approx(colour):
		return "the icon of '%s' is %s in %s" % [label.text, icon.size, icon.modulate]
	if not label.get_theme_color("font_color").is_equal_approx(colour):
		return "'%s' is in %s" % [label.text, label.get_theme_color("font_color")]
	var margin := label.get_theme_stylebox("normal").get_margin(SIDE_LEFT)
	return "" if margin == ICON_ROOM and icon.position.x == 0 else "the word begins at %s" % margin


# --- helpers ---

## The safe way of art_fixtures.gd: whatever the test does, the real pictures come back.
func _with_fixtures(test: Callable) -> String:
	ArtFixtures.begin()
	var problem: Variant = await test.call()
	ArtFixtures.end()
	return str(problem)


## A portrait for each of the rivals in each of the bands, every one in its own colour.
func _add(rivals: Array, bands: Array) -> void:
	for rival: String in rivals:
		for band: String in bands:
			var place := ALL.find(rival) * BANDS.size() + BANDS.find(band)
			ArtFixtures.add("rivals", "%s_%s" % [rival, band], "png", PICTURE,
					Color.from_hsv(place / 9.0, 1, 1))


## The emblems and the icon of a seat, which are in the game and take up room there.
func _add_small() -> void:
	ArtFixtures.add("icons", "regard", "svg", Vector2i(64, 64), Color.WHITE)
	for order: String in OrderStyle.ORDERS:
		ArtFixtures.add("orders", order, "svg", Vector2i(64, 64), Color.WHITE)


## The name of the picture's file without its ending.
static func _file(picture: Texture2D) -> String:
	return "" if picture == null else picture.resource_path.get_file().get_basename()


## Regard -3 and a second vote for every rival, with the other two Orders unled.
static func _longest(order: String) -> GameState:
	return Fixtures.state("G",
			{"order": order, "regard": [-3, -3, -3], "finished": [true, true, true]})


func _open_card(state: GameState, rival: String) -> RivalCard:
	return await _card._open(_card._picture(state, rival))


static func _strip_picture(state: GameState) -> Dictionary:
	return {
		"view": {"rivals": state.rivals.public_part(state)}, "library": Wide.library(),
		"meeting": Council.meeting(state), "tribunal": Tribunal.read(state),
	}


## At the place it has in the main scene.
func _open_strip(state: GameState, sent: Array = []) -> Seats:
	Alone.root().size = Screen.OPENS_AT
	var strip: Seats = SeatsScene.instantiate()
	strip.command.connect(func(id: String, args: Array) -> void: sent.append([id, args]))
	Alone.root().add_child(strip)
	strip.position = Vector2(270, 36)
	strip.size = STRIP
	strip.present(_strip_picture(state))
	await Wide.frames(3)
	return strip


func _close_strip(strip: Seats) -> void:
	strip.free()
	Alone.root().size = Vector2i(64, 64)


static func _labels(part: Node) -> Array:
	return part.find_children("*", "Label", true, false).filter(
			func(label: Label) -> bool: return label.is_visible_in_tree())


## The words with an icon, three in the strip and three on the card: each with the least
## width of its label, where it begins in it, and whether an icon is in sight.
func _word_widths() -> Array:
	var state := Fixtures.state("G")
	var strip := await _open_strip(state)
	var found := ALL.map(func(rival: String) -> Array:
			return _word(strip.get_node(rival + "/Lines/Parts/Second/Note")))
	_close_strip(strip)
	var card := await _open_card(state, "verum")
	for word: String in CARD_ICONS:
		found.append(_word(card.get_node("Parts/Body/Lines/Numbers/" + word)))
	card.free()
	return found


static func _word(label: Label) -> Array:
	return [label.get_combined_minimum_size().x,
		label.get_theme_stylebox("normal").get_margin(SIDE_LEFT),
		label.get_node("NumberIcon").is_visible_in_tree()]


## Path to place and size of everything in sight.
static func _layout(part: Control) -> Dictionary:
	var found := {}
	for control: Control in Alone.in_sight(part):
		found[str(part.get_path_to(control))] = control.get_global_rect()
	return found


static func _count(part: Node) -> int:
	return part.find_children("*", "", true, false).size()


func _click(place: Vector2) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = Alone.root().get_final_transform() * place
		event.global_position = event.position
		Alone.root().push_input(event)
	await Wide.frames(1)


func _move_mouse(place: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = Alone.root().get_final_transform() * place
	event.global_position = event.position
	Alone.root().push_input(event)
	await Wide.frames(2)

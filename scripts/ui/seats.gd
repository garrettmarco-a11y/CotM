class_name Seats
extends HBoxContainer
## The council table as a strip: six seats, one for each Order. Section 6.1 of
## hub/specs/play-screen.md. Clicking a rival's seat asks for their card.
##
## While at least one rival has a portrait, the whole strip is written smaller, and the
## seat of each rival who has one shows their face: section 6.2 of
## hub/specs/art-on-screen.md.

signal command(id: String, args: Array)

const PLAYER := "player"
const RIVAL := "rival"
const FOLLOWS := "follows"
const YOU := "You"
const NO_LEADER := "No leader"
const WITH_YOU := "With you"
const VOTES := "×%d"
const REGARD_ICON := "regard"

## The size of all text in the strip while there is a face in it.
const SMALL_TEXT := 14
## Left of the text in a seat, and between a face and the text.
const MARGIN := 3
const FACE_GAP := 4

var _small := Theme.new()


func _ready() -> void:
	_small.set_font_size("font_size", "Label", SMALL_TEXT)
	for seat in get_children():
		var button := seat.get_node("Plate") as Button
		if button != null:
			button.pressed.connect(_open_card.bind(str(seat.name)))
			seat.get_node("Lines/Parts/First").sort_children.connect(_put_badge_on_face.bind(seat))
			NumberIcon.put(seat.get_node("Lines/Parts/Second/Note"), "")


## Reads `view.rivals`, and `meeting` or `tribunal` for the part each Order has. The
## seats stay and only their contents change, so the focus is kept.
func present(picture: Dictionary) -> void:
	var roles := _roles(picture)
	var faces := _faces(picture, roles)
	var wanted: Theme = null if faces.is_empty() else _small
	if theme != wanted:
		theme = wanted
	for seat: Control in get_children():
		# Each seat has the id of its Order as its name.
		var order := str(seat.name)
		seat.visible = roles.has(order)
		if not seat.visible:
			continue
		var badge: OrderBadge = seat.get_node("Lines/Parts/First/Badge")
		badge.show_order(order)
		var button := seat.get_node("Plate") as Button
		badge.say_name(picture["library"].name_of(order), badge if button == null else button)
		var title := NO_LEADER
		var note := ""
		var votes := ""
		match roles[order]:
			PLAYER:
				title = YOU
			RIVAL:
				var rival := _rival(picture, order)
				title = picture["library"].rival_short(order)
				note = "%s %d" % [Words.term("regard"), rival["regard"]]
				if rival["votes"] > Balance.ORDER_VOTES:
					votes = VOTES % rival["votes"]
			FOLLOWS:
				note = WITH_YOU
		_show(seat.get_node("Lines/Parts/First/Title"), title)
		_show(seat.get_node("Lines/Parts/Second/Note"), note)
		var face: Texture2D = faces.get(order)
		_show(seat.get_node("Lines/Parts/Second/Votes"), votes if face == null else "")
		if roles[order] == RIVAL:
			_show(seat.get_node("Lines/Parts/First/Votes"), "" if face == null else votes)
			NumberIcon.put(seat.get_node("Lines/Parts/Second/Note"),
					REGARD_ICON if face == null else "")
			_show_face(seat, face)


## Order to role, as the rules report it: for the open meeting, or else at any time.
static func _roles(picture: Dictionary) -> Dictionary:
	var source: Dictionary = picture.get("meeting", {})
	if source.is_empty():
		source = picture.get("tribunal", {})
	var roles := {}
	for entry: Dictionary in source.get("orders", []):
		roles[entry["order"]] = entry["role"]
	return roles


## Rival to face, for those who have a portrait.
static func _faces(picture: Dictionary, roles: Dictionary) -> Dictionary:
	var faces := {}
	for order: String in roles:
		if roles[order] == RIVAL:
			var face := Art.face(Art.rival(order, _rival(picture, order)["band"]))
			if face != null:
				faces[order] = face
	return faces


## The badge stays the first thing in line 1, whether or not there is a face. With one,
## the lines begin so far to the left that the room for the badge ends with the face, and
## _put_badge_on_face() then moves the badge. Line 2 keeps the same room free.
static func _show_face(seat: Control, face: Texture2D) -> void:
	var place: Control = seat.get_node("Face")
	place.get_node("Picture").texture = face
	place.visible = face != null
	var first: BoxContainer = seat.get_node("Lines/Parts/First")
	var room: Control = seat.get_node("Lines/Parts/Second/BadgeRoom")
	room.visible = face != null
	var margin := MARGIN
	if face != null:
		room.custom_minimum_size.x = first.get_node("Badge").get_combined_minimum_size().x
		margin = int(place.get_combined_minimum_size().x + FACE_GAP
				- room.custom_minimum_size.x - first.get_theme_constant("separation"))
	seat.get_node("Lines").add_theme_constant_override("margin_left", margin)
	first.queue_sort()


## Onto the lower left corner of the face, each time line 1 has been laid out. Line 1
## begins where the margins of the seat end.
static func _put_badge_on_face(seat: Control) -> void:
	var place: Control = seat.get_node("Face")
	if not place.visible:
		return
	var lines: Control = seat.get_node("Lines")
	var badge: Control = lines.get_node("Parts/First/Badge")
	var corner := Vector2(place.get_theme_constant("margin_left"),
			place.get_combined_minimum_size().y - place.get_theme_constant("margin_bottom"))
	var start := Vector2(
			lines.get_theme_constant("margin_left"), lines.get_theme_constant("margin_top"))
	badge.position = corner - Vector2(0, badge.size.y) - start


static func _rival(picture: Dictionary, id: String) -> Dictionary:
	for rival: Dictionary in picture["view"]["rivals"]:
		if rival["id"] == id:
			return rival
	push_error("Seats: the picture has no rival '%s'" % id)
	return {"regard": 0, "votes": 0, "band": ""}


static func _show(label: Label, text: String) -> void:
	label.text = text
	label.visible = text != ""


func _open_card(rival: String) -> void:
	command.emit("open_card", [rival])

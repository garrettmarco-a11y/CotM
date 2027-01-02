class_name Seats
extends HBoxContainer
## The council table as a strip: six seats, one for each Order. Section 6.1 of
## hub/specs/play-screen.md. Clicking a rival's seat asks for their card.

signal command(id: String, args: Array)

const PLAYER := "player"
const RIVAL := "rival"
const FOLLOWS := "follows"
const YOU := "You"
const NO_LEADER := "No leader"
const WITH_YOU := "With you"
const VOTES := "×%d"


func _ready() -> void:
	for seat in get_children():
		var button := seat.get_node("Plate") as Button
		if button != null:
			button.pressed.connect(_open_card.bind(str(seat.name)))


## Reads `view.rivals`, and `meeting` or `tribunal` for the part each Order has. The
## seats stay and only their contents change, so the focus is kept.
func present(picture: Dictionary) -> void:
	var roles := _roles(picture)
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
		_show(seat.get_node("Lines/Parts/Second/Votes"), votes)


## Order to role, as the rules report it: for the open meeting, or else at any time.
static func _roles(picture: Dictionary) -> Dictionary:
	var source: Dictionary = picture.get("meeting", {})
	if source.is_empty():
		source = picture.get("tribunal", {})
	var roles := {}
	for entry: Dictionary in source.get("orders", []):
		roles[entry["order"]] = entry["role"]
	return roles


static func _rival(picture: Dictionary, id: String) -> Dictionary:
	for rival: Dictionary in picture["view"]["rivals"]:
		if rival["id"] == id:
			return rival
	push_error("Seats: the picture has no rival '%s'" % id)
	return {"regard": 0, "votes": 0}


static func _show(label: Label, text: String) -> void:
	label.text = text
	label.visible = text != ""


func _open_card(rival: String) -> void:
	command.emit("open_card", [rival])

class_name VoteTable
extends VBoxContainer
## The council table, large: six seats in two rows, and between them the question that
## is put. Sections 6.3, 6.4 and 6.7 of hub/specs/play-screen.md. It does not know what
## is voted on. The page that has it gives every word and every command.
##
## It is given, in present(picture):
##     library    a Library
##     question   what stands in the middle
##     seats      one for each Order, in any order:
##         order     the Order's id, which is also that of the rival who leads it
##         role      player, rival, follows or unled, as the rules report it
##         side      how it votes, in words, or "" if that is not settled
##         votes     how many votes it has. 0 is not shown
##         why       the reasons in words, or ""
##         options   the buttons at this seat, or []:
##             text        what the button says
##             id, args    the command it asks for
##             available   false if it cannot be pressed
##             reason      then why not, as a sentence. One that the options of a seat
##                         share is shown once, under all of them
##
## It sends command(id, args) with what the pressed option has.

signal command(id: String, args: Array)

const YOU := "You"
const NO_LEADER := "No leader"

## Order to the options now at its seat.
var _options: Dictionary = {}


## Seats and buttons stay where they can, so that the focus is kept.
func present(picture: Dictionary) -> void:
	var library: Library = picture["library"]
	$Question/Text.text = picture["question"]
	for given: Dictionary in picture["seats"]:
		var order: String = given["order"]
		var lines := _seat(order)
		var badge: OrderBadge = lines.get_node("First/Badge")
		badge.show_order(order)
		badge.say_name(library.name_of(order), badge)
		lines.get_node("First/Title").text = _title(library, given)
		_put(lines.get_node("Side"), _side(given))
		_put(lines.get_node("Why"), given["why"])
		_show_options(lines, order, given["options"])


## Each seat has the id of its Order as its name.
func _seat(order: String) -> Node:
	for row: Node in [$Upper, $Lower]:
		if row.has_node(order):
			return row.get_node(order + "/Lines")
	push_error("VoteTable: no seat for '%s'" % order)
	return null


static func _title(library: Library, given: Dictionary) -> String:
	match given["role"]:
		"player":
			return YOU
		"rival":
			return library.rival_short(given["order"])
	return NO_LEADER


## "For, 2 votes"
static func _side(given: Dictionary) -> String:
	var parts: Array[String] = []
	if given["side"] != "":
		parts.append(given["side"])
	var votes: int = given["votes"]
	if votes != 0:
		parts.append("%d %s" % [votes, "vote" if votes == 1 else "votes"])
	return ", ".join(parts)


func _show_options(lines: Node, order: String, options: Array) -> void:
	_options[order] = options
	var row: Container = lines.get_node("Options")
	while row.get_child_count() > options.size():
		var last := row.get_child(-1)
		row.remove_child(last)
		# Not freed at once, because it may be the button that was pressed.
		last.queue_free()
	while row.get_child_count() < options.size():
		row.add_child(_button(order, row.get_child_count()))
	row.visible = not options.is_empty()
	var reasons: Array[String] = []
	for place in options.size():
		var option: Dictionary = options[place]
		var button: Button = row.get_child(place)
		button.text = option["text"]
		button.disabled = not option["available"]
		if not option["available"] and option["reason"] not in reasons:
			reasons.append(option["reason"])
	_put(lines.get_node("Reasons"), "\n".join(reasons))


func _button(order: String, place: int) -> Button:
	var button := Button.new()
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.pressed.connect(func() -> void:
			var option: Dictionary = _options[order][place]
			command.emit(option["id"], option["args"]))
	return button


## A label without text takes no room.
static func _put(label: Label, text: String) -> void:
	label.text = text
	label.visible = text != ""

class_name ArenasPanel
extends PanelContainer
## The panel on the right: every magus's Influence in all twelve arenas, what changed
## last season, what leading gives and who leads. Section 7.2 of
## hub/specs/play-screen.md. It sends nothing.

@warning_ignore("unused_signal")
signal command(id: String, args: Array)

const BadgeScene := preload("res://scenes/ui/order_badge.tscn")
const PLAYER := "player"
const FOLLOWS := "follows"
## Between regions, Affiliations and Orders.
const GROUP_GAP := 8
## Each of the four columns has a number and, beside it, what changed.
const NUMBER_WIDTH := 16
const CHANGE_WIDTH := 33
const COLUMN_GAP := 2
const COLUMN_WIDTH := NUMBER_WIDTH + COLUMN_GAP + CHANGE_WIDTH
const YOU := "You"
const EACH_SEASON := "%s each season"
const NO_BENEFIT := "No benefit"
const YOU_LEAD := "You lead"
const RIVAL_LEADS := "%s leads"
const VOTES_WITH_YOU := "Votes with you"

## Around the leader's number. It is drawn outside the number and takes no room.
@export var leader_style: StyleBox
## Sets the second line of an arena in from the first.
@export var note_style: StyleBox


## Reads `arenas`, and `meeting` or `tribunal` for the part each Order has.
func present(picture: Dictionary) -> void:
	var roles := _roles(picture)
	_fill_heading(picture["library"], roles)
	var rows: Container = $Parts/Rows
	for row in rows.get_children():
		rows.remove_child(row)
		row.queue_free()
	var kind := ""
	for report: Dictionary in picture["arenas"]:
		if kind != "" and report["kind"] != kind:
			var gap := Control.new()
			gap.custom_minimum_size.y = GROUP_GAP
			rows.add_child(gap)
		kind = report["kind"]
		rows.add_child(_row(picture["library"], report, roles.get(report["id"], "") == FOLLOWS))


## Order to role, as the rules report it: for the open meeting, or else at any time.
static func _roles(picture: Dictionary) -> Dictionary:
	var source: Dictionary = picture.get("meeting", {})
	if source.is_empty():
		source = picture.get("tribunal", {})
	var roles := {}
	for entry: Dictionary in source.get("orders", []):
		roles[entry["order"]] = entry["role"]
	return roles


func _fill_heading(library: Library, roles: Dictionary) -> void:
	var heading: Container = $Parts/Heading
	for column in heading.get_children():
		heading.remove_child(column)
		column.queue_free()
	# Beside the first column, so that all four badges stand above their numbers.
	var you := _label(YOU)
	you.size_flags_horizontal = SIZE_EXPAND_FILL
	you.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	heading.add_child(you)
	var own: Variant = roles.find_key(PLAYER)
	for order: Variant in [own] + Balance.RIVALS:
		var column := HBoxContainer.new()
		column.custom_minimum_size.x = COLUMN_WIDTH
		if order != null:
			var badge := _badge(order)
			badge.say_name(library.name_of(order), badge)
			column.add_child(badge)
		heading.add_child(column)


func _row(library: Library, report: Dictionary, follows: bool) -> Control:
	var row := VBoxContainer.new()
	row.name = report["id"]
	row.add_theme_constant_override("separation", 0)
	var line := HBoxContainer.new()
	if report["kind"] == "order":
		line.add_child(_badge(report["id"]))
	var title := _label(library.name_of(report["id"]))
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	line.add_child(title)
	for magus: String in [PLAYER] + Balance.RIVALS:
		line.add_child(_column(report["influence"][magus], report["last_season"][magus],
				report["leader"] == magus))
	row.add_child(line)
	var note := _label(_note(library, report, follows), &"QuietLabel")
	note.add_theme_stylebox_override("normal", note_style)
	row.add_child(note)
	return row


func _column(number: int, change: int, leads: bool) -> Control:
	var column := HBoxContainer.new()
	column.add_theme_constant_override("separation", COLUMN_GAP)
	column.custom_minimum_size.x = COLUMN_WIDTH
	var shown := _label(str(number))
	shown.custom_minimum_size.x = NUMBER_WIDTH
	shown.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if leads:
		shown.add_theme_stylebox_override("normal", leader_style)
	column.add_child(shown)
	if change != 0:
		column.add_child(_label("(%+d)" % change, &"QuietLabel"))
	return column


static func _note(library: Library, report: Dictionary, follows: bool) -> String:
	var parts := PackedStringArray([_benefit(library, report["benefit"])])
	var leader: String = report["leader"]
	if leader == PLAYER:
		parts.append(YOU_LEAD)
	elif leader != "":
		parts.append(RIVAL_LEADS % library.rival_short(leader))
	if follows:
		parts.append(VOTES_WITH_YOU)
	return ". ".join(parts) + "."


## Dice are there at every roll. Anything else arrives once a season.
static func _benefit(library: Library, benefit: Dictionary) -> String:
	if benefit.is_empty():
		return NO_BENEFIT
	var parts := PackedStringArray()
	for id: String in benefit:
		var words := Words.amount(library, id, benefit[id])
		if id == "influence":
			# Shorter than the usual words, which do not fit beside a leader's name.
			words = "%+d %s" % [benefit[id], Words.term(id)]
		parts.append(words if Words.DICE_TRAITS.has(id) else EACH_SEASON % words)
	return ", ".join(parts)


static func _badge(order: String) -> OrderBadge:
	var badge: OrderBadge = BadgeScene.instantiate()
	badge.show_order(order)
	return badge


static func _label(text: String, variation: StringName = &"") -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	return label

class_name ResultPanel
extends PanelContainer
## What has come of one thing the player did: every die, the count, the story and what
## changed. Section 6.9 of hub/specs/play-screen.md.
##
## present(picture) takes:
##   library    a Library
##   log        the whole public log
##   places     the places in it to tell of, in order. The dice of a `roll` among them
##              are drawn. Every other entry is a line in the words of the log
## and, where there is one:
##   title      what was done
##   text       the story
##
## It sends nothing. What moves on is for the page around it.

## Every page and panel has it. This one has nothing to ask for.
@warning_ignore("unused_signal")
signal command(id: String, args: Array)

const MAGERY := "magery"
const DIE_SIZE := Vector2(32, 32)
const UNDERLINE_SIZE := Vector2(14, 2)

## A die that is a success, and the colour of its number.
@export var success_style: StyleBox
@export var success_ink: Color
## Any other die.
@export var other_style: StyleBox


func present(picture: Dictionary) -> void:
	var library: Library = picture["library"]
	var entries: Array = picture["log"]
	WizardPanel.clear($Lines/Changes)
	var roll := {}
	for place: int in picture["places"]:
		if entries[place]["kind"] == "roll":
			roll = entries[place]
		else:
			$Lines/Changes.add_child(_line(LogLines.line(library, entries, place)))
	_put($Lines/Title, picture.get("title", ""))
	_put($Lines/Story, picture.get("text", ""))
	_show_roll(library, roll)


func _show_roll(library: Library, roll: Dictionary) -> void:
	WizardPanel.clear($Lines/Yours)
	WizardPanel.clear($Lines/Theirs)
	var result: Dictionary = roll.get("result", {})
	var opposed: bool = result.get("kind", "") == "opposed"
	$Lines/Yours.visible = not result.is_empty()
	$Lines/Theirs.visible = opposed
	_put($Lines/Count, "")
	_put($Lines/Backlash, "")
	if result.is_empty():
		return
	var rival := library.rival_short(roll["opponent"]) if opposed else ""
	if opposed:
		$Lines/Yours.add_child(_word("You"))
		$Lines/Theirs.add_child(_word(rival))
		for face: int in result["opponent_dice"]:
			$Lines/Theirs.add_child(_die(face, false))
	var dice: Array = result["dice"]
	var pool: int = dice.size() - result["boosts"]
	for i in dice.size():
		if i == pool:
			$Lines/Yours.add_child(_word("Boosts"))
		$Lines/Yours.add_child(_die(dice[i], result["trait_id"] == MAGERY and dice[i] == 1))
	var successes: int = result["successes"]
	$Lines/Count.text = "%d %s %s: %s." % [
		successes, "success" if successes == 1 else "successes",
		"to %s's %d" % [rival, result["difficulty"]] if opposed
				else "of %d needed" % result["difficulty"],
		"it works" if result["success"] else "it fails",
	]
	$Lines/Count.visible = true
	if result["backlash"]:
		_put($Lines/Backlash, library.tribunal_text("backlash"))


func _die(face: int, underlined: bool) -> Control:
	var success := face >= Balance.SUCCESS_FACE
	var die := PanelContainer.new()
	die.custom_minimum_size = DIE_SIZE
	die.add_theme_stylebox_override("panel", success_style if success else other_style)
	var number := Label.new()
	number.text = str(face)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	number.size_flags_vertical = Control.SIZE_FILL
	if success:
		number.add_theme_color_override("font_color", success_ink)
	die.add_child(number)
	if underlined:
		var underline := ColorRect.new()
		underline.name = "Underline"
		underline.color = number.get_theme_color("font_color")
		underline.custom_minimum_size = UNDERLINE_SIZE
		underline.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		underline.size_flags_vertical = Control.SIZE_SHRINK_END
		die.add_child(underline)
	return die


static func _word(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return label


static func _line(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


## A label without text takes no room.
static func _put(label: Label, text: String) -> void:
	label.text = text
	label.visible = text != ""

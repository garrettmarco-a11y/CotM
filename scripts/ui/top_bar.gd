class_name TopBar
extends Panel
## The top bar: season, steps, the numbers of now, and Start over with its
## question. Sections 2.2 and 2.3 of hub/specs/play-screen.md. The icons of the numbers:
## section 3 of hub/specs/art-on-screen.md.

signal command(id: String, args: Array)

## Around the name of the present step, and around the others.
@export var present_style: StyleBox
@export var other_style: StyleBox

@onready var _start_over: Button = $Bar/StartOver
@onready var _go_on: Button = $Question/GoOn


func _ready() -> void:
	_start_over.pressed.connect(_ask)
	_go_on.pressed.connect(_stop_asking)
	$Question/Confirm.pressed.connect(_confirm)
	_put_icons()


## Season and step are those of the page in the picture, the numbers those of
## `view`. A page that belongs to no season has only Start over. A question that
## was open is closed.
func present(picture: Dictionary) -> void:
	_stop_asking()
	var page: String = picture["page"]
	var in_season := page == Pages.ENDING or Pages.STEP_OF.has(page)
	$Bar/Now.visible = in_season
	if not in_season:
		return
	var view: Dictionary = picture["view"]
	var step: String = view["ending_step"] if page == Pages.ENDING else Pages.STEP_OF[page]
	$Bar/Now/SeasonText.text = "Season %d of %d" % [picture["page_season"], Balance.SEASONS]
	for label: Label in $Bar/Now/Steps.get_children():
		# Each label has the id of its step as its name.
		var id := str(label.name)
		label.text = Words.step(id)
		label.theme_type_variation = &"" if id == step else &"QuietLabel"
		label.add_theme_stylebox_override("normal", present_style if id == step else other_style)
	$Bar/Now/ActionsText.text = "Actions left %d" % view["actions_left"]
	$Bar/Now/InfluenceText.text = "%s %d" % [Words.term("influence"), view["influence"]]
	$Bar/Now/ScrutinyText.text = "%s %d of %d" % [
			Words.term("scrutiny"), view["scrutiny"]["value"], Balance.SCRUTINY_MAX]
	_put_icons()


func _put_icons() -> void:
	NumberIcon.put($Bar/Now/ActionsText, "actions")
	NumberIcon.put($Bar/Now/InfluenceText, "influence")
	NumberIcon.put($Bar/Now/ScrutinyText, "scrutiny")


## The question takes the place of the bar. Go on playing is where Start over was, so
## a double click or a second Enter does not leave the game.
func _ask() -> void:
	$Question.show()
	_go_on.grab_focus()
	$Bar.hide()


func _stop_asking() -> void:
	$Bar.show()
	var focused := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	if focused != null and $Question.is_ancestor_of(focused):
		$Bar/StartOver.grab_focus()
	$Question.hide()


func _confirm() -> void:
	_stop_asking()
	command.emit("start_over", [])

class_name ActionsChoices
extends VBoxContainer
## A question of the actions page with a button for each answer, such as the twelve
## arenas. An answer that leads to nothing that can be done is dimmed, and can still be
## looked at. Its reason stands under them all, once if several share it.
##
## present(picture) takes:
##   prompt    the question
##   columns   how many buttons stand side by side
##   chosen    the key of the one that is chosen, or ""
##   options   a list of {key, text, reason}. The reason is "" for one that can be done
##
## command: `choose` with [key].

signal command(id: String, args: Array)

const FONT_COLORS: Array[StringName] = [
	&"font_color", &"font_focus_color", &"font_hover_color", &"font_pressed_color",
	&"font_hover_pressed_color",
]

@onready var _options: GridContainer = $Options


func present(picture: Dictionary) -> void:
	$Prompt.text = picture["prompt"]
	WizardPanel.clear(_options)
	_options.columns = picture["columns"]
	var group := ButtonGroup.new()
	var reasons := PackedStringArray()
	for option: Dictionary in picture["options"]:
		var button := Button.new()
		button.name = option["key"]
		button.text = option["text"]
		button.toggle_mode = true
		button.button_group = group
		button.button_pressed = option["key"] == picture["chosen"]
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_vertical = Control.SIZE_FILL
		button.pressed.connect(func() -> void: command.emit("choose", [option["key"]]))
		if option["reason"] != "":
			for color in FONT_COLORS:
				button.add_theme_color_override(color, get_theme_color(&"font_color", &"QuietLabel"))
			if option["reason"] not in reasons:
				reasons.append(option["reason"])
		_options.add_child(button)
	$Reasons.text = "\n".join(reasons)
	$Reasons.visible = not reasons.is_empty()


## Takes back what was chosen, and puts the focus where it was.
func unchoose() -> void:
	for button: Button in _options.get_children():
		if button.button_pressed:
			button.set_pressed_no_signal(false)
			button.grab_focus()

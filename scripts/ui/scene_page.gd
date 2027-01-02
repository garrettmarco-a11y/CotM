class_name ScenePage
extends PanelContainer
## One scene of an origin: its picture if there is one, its title and text with the
## choices, and after a choice its closing text with Continue. Section 5.1 of
## hub/specs/play-screen.md.

signal command(id: String, args: Array)

const CONTINUE := "Continue"
## The step at which the closing text is read.
const AFTER := "after"
## A choice, how much it raises a trait, and the trait.
const CHOICE := "%s (%+d %s)"
const PARAGRAPH_BREAK := "\n\n"


func _ready() -> void:
	$Parts/Foot/Continue.pressed.connect(func() -> void: command.emit("continue_origin", []))


## The closing text comes under the text of the scene, where the choices were.
func present(picture: Dictionary) -> void:
	var library: Library = picture["library"]
	var setup: Dictionary = picture["setup"]
	var scene: String = setup["scene"]
	var closing: bool = setup["step"] == AFTER
	$Parts/Picture.show_story("origins", scene)
	$Parts/Title.text = library.scene_title(scene)
	var paragraphs := library.scene_text(scene)
	if closing:
		paragraphs.append_array(library.scene_after(scene))
	# The body can have the focus, so that a long text can be read with the keyboard.
	var body: RichTextLabel = $Parts/Body
	body.text = PARAGRAPH_BREAK.join(paragraphs)
	body.scroll_to_line(0)
	var choices: Container = $Parts/Foot/Choices
	# Not freed at once, because the button that was pressed may be among them.
	for button in choices.get_children():
		choices.remove_child(button)
		button.queue_free()
	for choice: Dictionary in setup["choices"]:
		choices.add_child(_button(library, scene, choice))
	choices.visible = not closing
	$Parts/Foot/Continue.text = CONTINUE
	$Parts/Foot/Continue.visible = closing


func _button(library: Library, scene: String, choice: Dictionary) -> Button:
	var id: String = choice["id"]
	var button := Button.new()
	button.text = CHOICE % [
			library.choice_text(id, scene), choice["amount"], library.name_of(choice["trait_id"])]
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.add_to_group("forward")
	button.pressed.connect(func() -> void: command.emit("choose", [id]))
	return button

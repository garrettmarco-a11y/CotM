class_name FaultPage
extends PanelContainer
## Takes the place of the title when the data has faults: every message, and Quit.
## Section 5.1 of hub/specs/play-screen.md.

signal command(id: String, args: Array)


func _ready() -> void:
	$Parts/Foot/Quit.pressed.connect(func() -> void: command.emit("quit", []))


## `faults` in the picture is the list of messages. The list can have the focus, so
## that a long one can be read with the keyboard too.
func present(picture: Dictionary) -> void:
	var list: RichTextLabel = $Parts/Faults
	list.text = "\n\n".join(PackedStringArray(picture["faults"]))
	list.scroll_to_line(0)

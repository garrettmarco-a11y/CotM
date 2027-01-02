class_name TitlePage
extends PanelContainer
## The first page: the game's title, the wizard's name, Begin and Quit. Section 5.1
## of hub/specs/play-screen.md. The background is in section 7 of
## hub/specs/art-on-screen.md.

signal command(id: String, args: Array)

const NAME_LEAD := "Your wizard's name"
const BEGIN := "Begin"
const QUIT := "Quit"

## How much larger than what lies on it each veil is, on every side.
const VEIL_OF_BODY := 24.0
const VEIL_OF_FOOT := 8.0

@onready var _backdrop: Backdrop = $Backdrop


func _ready() -> void:
	_backdrop.add_veil([$Parts/Body/Title, $Parts/Body/NameLead, $Parts/Body/NameField],
			VEIL_OF_BODY)
	_backdrop.add_veil([$Parts/Foot/Begin, $Parts/Foot/Quit], VEIL_OF_FOOT)
	$Parts/Foot/Begin.pressed.connect(func() -> void:
			command.emit("begin", [$Parts/Body/NameField.text]))
	$Parts/Foot/Quit.pressed.connect(func() -> void: command.emit("quit", []))


## The field has `typed_name` if the picture has it, even if it is empty, and
## otherwise the default name. What the rules make of it is theirs to say.
func present(picture: Dictionary) -> void:
	_backdrop.show_picture("title", "background")
	$Parts/Body/Title.text = ProjectSettings.get_setting("application/config/name")
	$Parts/Body/NameLead.text = NAME_LEAD
	$Parts/Foot/Begin.text = BEGIN
	$Parts/Foot/Quit.text = QUIT
	var field: LineEdit = $Parts/Body/NameField
	field.max_length = Balance.NAME_MAX_LENGTH
	field.text = picture.get("typed_name", picture["setup"]["default_name"])

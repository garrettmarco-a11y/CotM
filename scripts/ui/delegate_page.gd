class_name DelegatePage
extends PanelContainer
## Step 4 of a season: a free Apprenti may earn something, or the player skips.
## Section 6.6 of hub/specs/play-screen.md.

signal command(id: String, args: Array)

## Where the reasons of this page are found in Words.
const PLACE := "delegate"

var _choices: Array[String] = []

@onready var _options: Array[Node] = $Parts/Body/Lines/Options.get_children()


func _ready() -> void:
	for place in _options.size():
		_options[place].get_node("Earn").pressed.connect(_earn.bind(place))
	$Parts/Foot/Skip.pressed.connect(func() -> void: command.emit("skip_delegate", []))


func present(picture: Dictionary) -> void:
	var library: Library = picture["library"]
	$Parts/Title.text = Words.step("delegate")
	$Parts/Body/Lines/Lead.text = ("One free %s can earn you something this season."
			+ " It costs no action.") % library.name_of("apprenti")
	_choices.clear()
	for place in _options.size():
		var entry: Dictionary = picture["delegate"][place]
		_choices.append(entry["choice"])
		_fill(_options[place], library, entry)
	$Parts/Body.scroll_vertical = 0


func _earn(place: int) -> void:
	command.emit("delegate", [_choices[place]])


func _fill(option: Node, library: Library, entry: Dictionary) -> void:
	var available: bool = entry["available"]
	var earn: Button = option.get_node("Earn")
	earn.text = _result(library, entry)
	earn.disabled = not available
	var reason: Label = option.get_node("Reason")
	reason.visible = not available
	reason.text = "" if available else Words.reason(
			library, entry["reason"], PLACE, {"what": entry["choice"]})


## "+1 Æther, 3 to 4". An option that is refused and would end at the limit may be there
## already, so it says only what is earned.
static func _result(library: Library, entry: Dictionary) -> String:
	var what: String = entry["choice"]
	var gain: int = entry["gives"][what]
	var after: int = entry["after"][what]
	var words := Words.amount(library, what, gain)
	if not entry["available"] and after >= Balance.BACKGROUND_MAX:
		return words
	return "%s, %d to %d" % [words, after - gain, after]

class_name IncomePage
extends PanelContainer
## The page on which a season begins: the Stance in force and what Income brought.
## Section 6.2 of hub/specs/play-screen.md. `page_from` in the picture is the place in
## `view.log` of the first of `page_entries`.

signal command(id: String, args: Array)

const TITLE := "Season %d begins"
const NO_MOTION := "There is no motion this season. It is about you."
const TO_THE_COUNCIL := "To the Council"
const SEE_HOW_IT_ENDS := "See how it ends"
const STANCE := "stance"

@onready var _body: RichTextLabel = $Parts/Body
@onready var _continue: Button = $Parts/Foot/Continue


func _ready() -> void:
	_continue.pressed.connect(func() -> void: command.emit("next_page", []))


func present(picture: Dictionary) -> void:
	var view: Dictionary = picture["view"]
	$Parts/Title.text = TITLE % picture["page_season"]
	_body.text = "\n".join(_lines(picture))
	_body.scroll_to_line(0)
	$Parts/NoMotion.text = NO_MOTION
	$Parts/NoMotion.visible = view["scrutiny"]["sitting"]
	_continue.text = SEE_HOW_IT_ENDS if picture["ends_next"] else TO_THE_COUNCIL


## The Stance comes first, also when no entry tells of it, and then each entry in the
## order and the words of the log.
static func _lines(picture: Dictionary) -> Array[String]:
	var library: Library = picture["library"]
	var view: Dictionary = picture["view"]
	var entries: Array = picture["page_entries"]
	var lines: Array[String] = [
		LogLines.line(library, [{"kind": STANCE, "stance": view["stance"]}], 0)]
	for i in entries.size():
		if entries[i]["kind"] != STANCE:
			lines.append(LogLines.line(library, view["log"], picture["page_from"] + i))
	return lines

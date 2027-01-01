class_name RivalsPage
extends PanelContainer
## The page on which a season ends: what could be seen of each rival, what was lost with
## the season, and where the lead passed on. Section 6.8 of hub/specs/play-screen.md.
## `page_from` in the picture is the place in `view.log` of the first of `page_entries`.
##
## It tells only what the public log and the arenas' reports have. It never says why a
## rival did something, or that there is more to know.

signal command(id: String, args: Array)

const TITLE := "How season %d ended"
const ALREADY_NEXT := "The numbers at the sides are already those of season %d."
const CONTINUE := "Continue"
const SEE_HOW_IT_ENDS := "See how it ends"

const PLAYER := "player"
## Who led before and who leads now, each as the one sentence that fits them.
const YOU_LED := "You no longer lead %s."
const RIVAL_LED := "%s no longer leads %s."
const YOU_DO := "You do."
const RIVAL_DOES := "%s does."
const NOBODY_DOES := "Nobody does."
## Where nobody led before.
const YOU_LEAD := "You now lead %s. Nobody did before."
const RIVAL_LEADS := "%s now leads %s. Nobody did before."

@onready var _body: RichTextLabel = $Parts/Body
@onready var _continue: Button = $Parts/Foot/Continue


func _ready() -> void:
	_continue.pressed.connect(func() -> void: command.emit("next_page", []))


func present(picture: Dictionary) -> void:
	var season: int = picture["page_season"]
	# Once the game has ended, no new season has begun.
	var goes_on: bool = picture["view"]["ending"] == ""
	$Parts/Title.text = TITLE % season
	var lines := _seen(picture)
	if goes_on:
		lines.append_array(_leads(picture["library"], picture["arenas"]))
	_body.text = "\n".join(lines)
	_body.scroll_to_line(0)
	$Parts/AlreadyNext.text = ALREADY_NEXT % (season + 1) if goes_on else ""
	$Parts/AlreadyNext.visible = goes_on
	_continue.text = SEE_HOW_IT_ENDS if picture["ends_next"] else CONTINUE


## Each entry in the order and the words of the log. The ending has its own page.
static func _seen(picture: Dictionary) -> Array[String]:
	var library: Library = picture["library"]
	var entries: Array = picture["page_entries"]
	var lines: Array[String] = []
	for i in entries.size():
		var entry: Dictionary = entries[i]
		if entry["kind"] == "ending":
			continue
		lines.append(LogLines.line(library, picture["view"]["log"], picture["page_from"] + i))
		if entry["kind"] == "agenda_finished":
			lines.append(library.agenda_completed(entry["agenda"], "rival"))
	return lines


## A line for each arena that had another leader when this season began than when the
## last one did.
static func _leads(library: Library, reports: Array) -> Array[String]:
	var lines: Array[String] = []
	for report: Dictionary in reports:
		var before: String = report["leader_from"]
		var after: String = report["leader_to"]
		if before != after:
			lines.append(_lead(library, library.in_text(report["id"]), before, after))
	return lines


static func _lead(library: Library, arena: String, before: String, after: String) -> String:
	if before == "":
		if after == PLAYER:
			return YOU_LEAD % arena
		return RIVAL_LEADS % [library.rival_short(after), arena]
	var lost := (YOU_LED % arena if before == PLAYER
			else RIVAL_LED % [library.rival_short(before), arena])
	var now := NOBODY_DOES
	if after == PLAYER:
		now = YOU_DO
	elif after != "":
		now = RIVAL_DOES % library.rival_short(after)
	return "%s %s" % [lost, now]

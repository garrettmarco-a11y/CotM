class_name OpportunityPage
extends PanelContainer
## An opportunity that has just arrived, to read only. Section 6.5 of
## hub/specs/play-screen.md.
##
## present(picture) takes `library`, `page_entries` with the entry `challenge_drawn`,
## `table` with the opportunities on the table, and `ends_next`.
##
## command: `next_page` with [].

signal command(id: String, args: Array)

@onready var _body: ScrollContainer = $Parts/Body


func _ready() -> void:
	EventPage.scroll_with_keys(_body)
	$Parts/Foot/Continue.pressed.connect(func() -> void: command.emit("next_page", []))


func present(picture: Dictionary) -> void:
	var library: Library = picture["library"]
	var arrived := _arrived(picture)
	$Parts/Body/Lines/Picture.show_story("challenges", arrived["id"])
	$Parts/Body/Lines/Title.text = library.challenge_title(arrived["id"])
	EventPage.describe($Parts/Body/Lines/About, library, arrived)
	$Parts/Body/Lines/Approaches.present({
		"library": library,
		"approaches": EventPage.approaches(library, arrived),
		"read_only": true,
	})
	var seasons: int = arrived["seasons_left"]
	$Parts/Body/Lines/Stays.text = ("This stays on the table for %d %s, counting this one."
			+ " Take it when you take your actions.") % [
				seasons, "season" if seasons == 1 else "seasons"]
	$Parts/Foot/Continue.text = EventPage.continue_text(picture)
	_body.scroll_vertical = 0


## The one on the table that the page tells of.
static func _arrived(picture: Dictionary) -> Dictionary:
	for entry: Dictionary in picture["page_entries"]:
		for opportunity: Dictionary in picture["table"]:
			if entry["kind"] == "challenge_drawn" and entry["challenge"] == opportunity["id"]:
				return opportunity
	push_error("OpportunityPage: what was drawn is not on the table")
	return {}

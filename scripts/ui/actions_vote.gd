class_name ActionsVote
extends VBoxContainer
## The Grand Councilor vote before it is held: the table with each side and why, the
## count, and what follows. Section 6.7 of hub/specs/play-screen.md, and G7 of
## hub/specs/agendas.md. A vote that would fail can be held too.
##
## present(picture) takes:
##   library   a Library
##   view      what the rules give to read
##   entry     the entry of Further your Agenda, with its `vote`
##   reason    why it cannot be held, or ""
##
## command: `commit` with [0], as from a RollPanel.

signal command(id: String, args: Array)

const NEEDS := "%s. It needs at least %d for, and more for than against. It would %s."
const FOLLOWS := "If it passes, your Agenda is completed and the game ends. If it fails: %s."
const PUT := "Put it to the table: %s, %s"


func _ready() -> void:
	$Foot/Commit.pressed.connect(func() -> void: command.emit("commit", [0]))


func present(picture: Dictionary) -> void:
	var library: Library = picture["library"]
	var view: Dictionary = picture["view"]
	var entry: Dictionary = picture["entry"]
	var vote: Dictionary = entry["vote"]
	var seats: Array[Dictionary] = []
	for ballot: Dictionary in vote["ballots"]:
		seats.append(_seat(view, ballot))
	$Table.present({
		"library": library,
		"question": library.agenda_title(view["agenda"]["id"]),
		"seats": seats,
	})
	var count := "%d to %d" % [vote["votes_for"], vote["votes_against"]]
	if vote["votes_for"] == vote["votes_against"]:
		count += ", a tie"
	$Count.text = NEEDS % [count, vote["needed_for"], "pass" if vote["passes"] else "fail"]
	$Follows.text = FOLLOWS % _if_it_fails(library, entry)
	$Price.text = "Price: %s" % Words.price(library, {}, Balance.ACTION_COST)
	$Foot/Commit.text = PUT % [count, "passes" if vote["passes"] else "fails"]
	$Foot/Commit.disabled = not entry["available"]
	$Foot/Reason.text = picture["reason"]
	$Foot/Reason.visible = picture["reason"] != ""


## An Order that nobody leads votes only if it follows the player.
static func _seat(view: Dictionary, ballot: Dictionary) -> Dictionary:
	var order: String = ballot["who"]
	var seat := {
		"order": order, "role": "unled", "side": CouncilPage.SIDES[ballot["side"]],
		"votes": ballot["votes"], "why": "", "options": [],
	}
	if order == view["wizard"]["order"]:
		seat["role"] = "player"
		return seat
	for rival: Dictionary in view["rivals"]:
		if rival["id"] == order:
			seat["role"] = "rival"
			seat["why"] = "%s %d" % [Words.term("regard"), rival["regard"]]
			return seat
	if ballot["side"] != "abstain":
		seat["role"] = "follows"
	seat["why"] = CouncilPage.WHY[seat["role"]]
	return seat


## In the words of the roll panel, which knows what a limit cuts off.
static func _if_it_fails(library: Library, entry: Dictionary) -> String:
	var shown := {"preview": {"on_success": entry["on_success"], "on_failure": entry["on_failure"]}}
	var outcomes: Variant = entry.get("outcomes")
	if outcomes is Array and outcomes[0].has("success") and outcomes[0].has("failure"):
		shown["outcomes"] = outcomes
	return RollPanel.outcome_rows(library, {"entry": shown}, 0)[1][1]

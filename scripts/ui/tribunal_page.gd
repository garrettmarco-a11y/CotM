class_name TribunalPage
extends PanelContainer
## The Council's vote on expelling the player, and what came of it: the pages
## `tribunal` and `tribunal_result`. Section 6.4 of hub/specs/play-screen.md, with V2
## and V3 of hub/specs/scrutiny-and-tribunals.md. The player has no vote here.
##
## Everything about the vote is read from `tribunal`, and on the result from the log's
## entry `verdict`.

signal command(id: String, args: Array)

const RESULT := "tribunal_result"
## The ballot for the tribunals survived before, which belongs to no Order.
const SURVIVED := "survived"
const AGAINST := "against"

const SIDES := {
	"for": "To expel you",
	"against": "Against it",
	"abstain": "Abstains",
	"no_vote": "No vote",
}
const WHY := {
	"player": "It is about you",
	"follows": "Follows you",
	"unled": "Nobody leads it",
}
const SWAYED := "You have swayed them"

const QUESTION := "Shall %s be expelled?"
const MAKE_ABSTAIN := "Make them abstain"
const LAST_TIME := "Last time still counts: %d %s to expel you."
const SWAY := "Make a colleague abstain for %s: %d left. You have %s."
const RESULTS := "If you are expelled, the game ends. If you stay: %s."

var _subject: Array = []

@onready var _body: ScrollContainer = $Parts/Body
@onready var _lines: Node = $Parts/Body/Lines
@onready var _table: VoteTable = $Parts/Body/Lines/Table


func _ready() -> void:
	_table.command.connect(func(id: String, args: Array) -> void: command.emit(id, args))
	_body.gui_input.connect(CouncilPage.scroll_with_keys.bind(_body))
	$Parts/Foot/Call.pressed.connect(func() -> void: command.emit("call_vote", []))
	$Parts/Foot/Continue.pressed.connect(func() -> void: command.emit("next_page", []))


func present(picture: Dictionary) -> void:
	var result: bool = picture["page"] == RESULT
	for part: String in ["Opening", "Sway", "Results"]:
		_lines.get_node(part).visible = not result
	_lines.get_node("Result").visible = result
	$Parts/Foot/Call.visible = not result
	$Parts/Foot/Continue.visible = result
	if result:
		_show_result(picture)
	else:
		_show_tribunal(picture)
	# After a sway the player is still reading the same page.
	var subject := [picture["page"], picture["page_season"]]
	if subject != _subject:
		_body.scroll_vertical = 0
	_subject = subject


func _show_tribunal(picture: Dictionary) -> void:
	var library: Library = picture["library"]
	var tribunal: Dictionary = picture["tribunal"]
	var again: bool = picture["view"]["scrutiny"]["survived"] > 0
	_lines.get_node("Opening").text = library.tribunal_text("opening_again" if again else "opening")
	var rivals := {}
	for rival: Dictionary in tribunal["rivals"]:
		rivals[rival["rival"]] = rival
	var options := {}
	for option: Dictionary in tribunal["sway_options"]:
		options[option["rival"]] = [CouncilPage.sway_option(
				library, option, MAKE_ABSTAIN, AGAINST, "tribunal")]
	var seats: Array[Dictionary] = []
	for order: Dictionary in tribunal["orders"]:
		var id: String = order["order"]
		var rival: bool = order["role"] == "rival"
		seats.append({
			"order": id,
			"role": order["role"],
			"side": SIDES[order["side"]],
			"votes": order["votes"],
			"why": _regard(rivals[id]) if rival else WHY[order["role"]],
			"options": options.get(id, []),
		})
	_show_table(picture, seats, tribunal["survived_votes"])

	var unused: int = picture["view"]["influence"]
	_lines.get_node("Sway").text = SWAY % [
			Words.price(library, {"influence": Balance.SWAY_PRICE}), tribunal["sways_left"],
			Words.price(library, {"influence": unused}) if unused != 0 else "none"]
	_lines.get_node("Results").text = RESULTS % CouncilPage.changes_in_words(
			library, tribunal["changes"])
	$Parts/Foot/Call.text = "Call the vote: %s" % _outcome(tribunal)


static func _regard(rival: Dictionary) -> String:
	var regard := "%s %d" % [Words.term("regard"), rival["regard"]]
	return "%s. %s" % [regard, SWAYED] if rival["swayed"] else regard


func _show_result(picture: Dictionary) -> void:
	var verdict := CouncilPage.entry_of(picture, "verdict")
	var survived_votes := 0
	for ballot: Dictionary in verdict["ballots"]:
		if ballot["who"] == SURVIVED:
			survived_votes = ballot["votes"]
	_show_table(picture, CouncilPage.seats_after(picture, verdict["ballots"], SIDES, WHY),
			survived_votes)
	_lines.get_node("Result/Outcome").text = _outcome(verdict)
	_lines.get_node("Result/Text").text = picture["library"].tribunal_text(
			"expelled" if verdict["expelled"] else "survived")
	_lines.get_node("Result/Changes").text = CouncilPage.changed_since(picture, "verdict")
	CouncilPage.show_continue($Parts/Foot/Continue, picture)


func _show_table(picture: Dictionary, seats: Array[Dictionary], survived_votes: int) -> void:
	_table.present({
		"library": picture["library"],
		"question": QUESTION % picture["view"]["wizard"]["name"],
		"seats": seats,
	})
	var last_time: Label = _lines.get_node("LastTime")
	last_time.visible = survived_votes > 0
	last_time.text = "" if survived_votes == 0 else LAST_TIME % [
			survived_votes, "vote" if survived_votes == 1 else "votes"]


## "2 to 1, you are expelled". `count` is `tribunal` or the entry `verdict`.
static func _outcome(count: Dictionary) -> String:
	var outcome := "you stay"
	if count["expelled"]:
		outcome = "you are expelled"
	elif count["votes_for"] == count["votes_against"]:
		outcome = "a tie does not expel you"
	return "%d to %d, %s" % [count["votes_for"], count["votes_against"], outcome]

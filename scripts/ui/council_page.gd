class_name CouncilPage
extends PanelContainer
## The Council's vote on a motion, and what came of it: the pages `council` and
## `council_result`. Section 6.3 of hub/specs/play-screen.md, with C10 and C11 of
## hub/specs/council-and-motions.md. The functions under "for both pages of votes" are
## used by TribunalPage too, which has no background.
##
## Everything about the vote is read from `meeting`, and on the result from the log's
## entry `vote`. Whether the terms of a Censure are open is known only here.

signal command(id: String, args: Array)

const RESULT := "council_result"
const CENSURE := "censure"
const CENSURE_OF := "Censure of %s"
const PLAN := "plan"

const SIDES := {"for": "For", "against": "Against", "abstain": "Abstains", "undecided": ""}
## The ways to vote, each with its button in the foot.
const CHOICES := {"for": "Vote for", "against": "Vote against", "abstain": "Abstain"}
const WHY := {"follows": "Votes as you do", "unled": "Nobody leads it"}
## The parts of a lean, as `meeting` names them.
const LEAN_PARTS := {
	"start": "%+d on this",
	"voted_with": "%+d you voted together",
	"sway": "%+d from sway",
}

const IF_IT_PASSES := "If it passes: %s."
const NO_CHANGE := "Now: nothing would change."
const SWAY := "Sway a colleague for %s: %d left. You have %s."
const INSTEAD := "Instead, for %s:"
const TERMS := "It costs %s and uses %d %s on %s, also if it fails."
const TERMS_LEANS := "They would lean: %s. Above 0 is a vote for it, below 0 a vote against."
const PASSES := "The motion passes"
const FAILS := "The motion fails"
const NOTHING_CHANGED := "Nothing changed."

## How far a key scrolls when the body of a page has the focus.
const KEY_STEPS := {"ui_up": -40, "ui_down": 40, "ui_page_up": -360, "ui_page_down": 360}

var _picture: Dictionary = {}
## The rival whose Censure is being looked at, or "".
var _looked_at := ""
## What the page was about when it was last shown.
var _subject: Array = []

@onready var _backdrop: Backdrop = $Backdrop
@onready var _body: ScrollContainer = $Parts/Body
@onready var _lines: Node = $Parts/Body/Lines
@onready var _table: VoteTable = $Parts/Body/Lines/Table
@onready var _terms: Node = $Parts/Body/Lines/Terms


func _ready() -> void:
	_backdrop.add_veil()
	_table.command.connect(func(id: String, args: Array) -> void: command.emit(id, args))
	_body.gui_input.connect(scroll_with_keys.bind(_body))
	# The buttons of Censure have the rival's id as their place's name, those of the
	# votes the side.
	for place in _lines.get_node("Censures").get_children():
		place.get_node("Open").pressed.connect(_look_at.bind(str(place.name)))
	for button: Button in $Parts/Foot/Choices.get_children():
		button.pressed.connect(_vote.bind(str(button.name)))
	_terms.get_node("Buttons/Bring").pressed.connect(_bring)
	_terms.get_node("Buttons/Back").pressed.connect(_back)
	$Parts/Foot/Continue.pressed.connect(func() -> void: command.emit("next_page", []))


func present(picture: Dictionary) -> void:
	_picture = picture
	_backdrop.show_picture("places", "council")
	var result: bool = picture["page"] == RESULT
	_close_terms()
	for part: String in ["Motion", "Sway", "Instead", "Censures"]:
		_lines.get_node(part).visible = not result
	_lines.get_node("Result").visible = result
	$Parts/Foot/Choices.visible = not result
	$Parts/Foot/Continue.visible = result
	var about: Dictionary
	if result:
		about = entry_of(picture, "vote")
		_show_result(about)
	else:
		about = picture["meeting"]
		_show_meeting(about)
	# After a sway the player is still reading the same page.
	var subject := [picture["page"], picture["page_season"], about["motion"], about["target"]]
	if subject != _subject:
		_body.scroll_vertical = 0
	_subject = subject


# --- before the vote ---

func _show_meeting(meeting: Dictionary) -> void:
	var library: Library = _picture["library"]
	var leans := {}
	for lean: Dictionary in meeting["leans"]:
		leans[lean["rival"]] = lean
	var seats: Array[Dictionary] = []
	for order: Dictionary in meeting["orders"]:
		var id: String = order["order"]
		var rival: bool = order["role"] == "rival"
		seats.append({
			"order": id,
			"role": order["role"],
			"side": SIDES[order["side"]],
			"votes": order["votes"],
			"why": _lean(leans[id]) if rival else WHY.get(order["role"], ""),
			"options": _sways(library, meeting, id) if rival else [],
		})
	_table.present({
		"library": library,
		"question": _question(library, meeting["motion"], meeting["target"]),
		"seats": seats,
	})

	_lines.get_node("Motion/Text").text = library.motion_text(meeting["motion"])
	_lines.get_node("Motion/Effects").text = "%s %s" % [
			IF_IT_PASSES % _effects(library, meeting), _changes_now(library, meeting["changes"])]
	_lines.get_node("Sway").text = SWAY % [
			Words.price(library, {"influence": Balance.SWAY_PRICE}), meeting["sways_left"],
			Words.price(library, {"influence": _picture["view"]["influence"]})
					if _picture["view"]["influence"] != 0 else "none"]
	_lines.get_node("Instead").text = INSTEAD % Words.price(
			library, {"prestige": Balance.CENSURE_PRICE})
	for option: Dictionary in meeting["censure_options"]:
		_show_censure(library, option)
	for side: String in CHOICES:
		$Parts/Foot/Choices.get_node(side).text = _vote_words(side, meeting["counts"])


## "Lean +2: +1 on this, +1 you voted together"
static func _lean(lean: Dictionary) -> String:
	var parts: Array[String] = []
	for part: String in LEAN_PARTS:
		if lean[part] != 0:
			parts.append(LEAN_PARTS[part] % lean[part])
	var words := "Lean %s" % _signed(lean["lean"])
	return words if parts.is_empty() else "%s: %s" % [words, ", ".join(parts)]


static func _sways(library: Library, meeting: Dictionary, rival: String) -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	for option: Dictionary in meeting["sway_options"]:
		if option["rival"] == rival:
			options.append(sway_option(library, option, SIDES[option["side"]], option["side"], "motion"))
	return options


func _show_censure(library: Library, option: Dictionary) -> void:
	var rival: String = option["rival"]
	var place := _lines.get_node("Censures/" + rival)
	place.get_node("Open").text = "Censure %s" % library.rival_short(rival)
	place.get_node("Open").disabled = not option["available"]
	place.get_node("Reason").visible = not option["available"]
	place.get_node("Reason").text = "" if option["available"] else Words.reason(
			library, option["reason"], CENSURE, {"rival": rival, "have": _evidence(rival)})


func _evidence(rival: String) -> int:
	for entry: Dictionary in _picture["view"]["rivals"]:
		if entry["id"] == rival:
			return entry["evidence"]
	push_error("CouncilPage: the picture has no rival '%s'" % rival)
	return 0


static func _effects(library: Library, meeting: Dictionary) -> String:
	if meeting["motion"] == CENSURE:
		return Words.censure_effects(library, meeting["target"])
	return Words.motion_effects(library, meeting["effects"])


static func _changes_now(library: Library, changes: Array) -> String:
	# How far a plan would go back is not told, so its entry has no numbers.
	var known := changes.filter(
			func(change: Dictionary) -> bool: return change["what"] != PLAN)
	if known.is_empty():
		return NO_CHANGE
	# What a limit takes away is in the log afterwards, so it is foretold too.
	if known.all(func(change: Dictionary) -> bool: return change["amount"] == 0):
		return "%s %s." % [NO_CHANGE, changes_in_words(library, known)]
	return "Now: %s." % changes_in_words(library, known)


static func _vote_words(side: String, counts: Dictionary) -> String:
	var count: Dictionary = counts[side]
	return "%s: %s, %s" % [CHOICES[side], _count(count), "passes" if count["passes"] else "fails"]


## "2 to 1", and for a tie "1 to 1, a tie"
static func _count(count: Dictionary) -> String:
	var words := "%d to %d" % [count["votes_for"], count["votes_against"]]
	return words + ", a tie" if count["votes_for"] == count["votes_against"] else words


static func _question(library: Library, motion: String, target: String) -> String:
	if motion == CENSURE:
		return CENSURE_OF % library.rival_short(target)
	return library.motion_title(motion)


static func _signed(number: int) -> String:
	return "0" if number == 0 else "%+d" % number


func _vote(side: String) -> void:
	command.emit("vote", [side])


# --- the terms of a Censure ---

## Shows the terms in place of the motion's text. Nothing is paid and nothing sent.
func _look_at(rival: String) -> void:
	_looked_at = rival
	_lines.get_node("Motion").hide()
	_terms.get_node("Text").text = _terms_of(rival)
	_terms.show()
	# Not on the button that pays, so that a second press does not bring it.
	_terms.get_node("Buttons/Back").grab_focus()
	# The terms have their size only after the next frame.
	await get_tree().process_frame
	_body.ensure_control_visible(_terms)


func _terms_of(rival: String) -> String:
	var library: Library = _picture["library"]
	var short := library.rival_short(rival)
	var option: Dictionary = {}
	for entry: Dictionary in _picture["meeting"]["censure_options"]:
		if entry["rival"] == rival:
			option = entry
	# `leans` has no sides, so the rule for them is told with the numbers.
	var leans := PackedStringArray()
	for lean: Dictionary in option["leans"]:
		leans.append("%s %s" % [library.rival_short(lean["rival"]), _signed(lean["lean"])])
	var votes := PackedStringArray()
	for side: String in CHOICES:
		votes.append(_vote_words(side, option["counts"]) + ".")
	return "\n".join([
		"%s. %s" % [CENSURE_OF % short, library.motion_text(CENSURE)],
		TERMS % [Words.price(library, option["price"]), Balance.CENSURE_EVIDENCE,
				Words.term("evidence"), short],
		TERMS_LEANS % ", ".join(leans),
		" ".join(votes),
		IF_IT_PASSES % Words.censure_effects(library, rival),
	])


func _bring() -> void:
	command.emit("bring_censure", [_looked_at])


func _back() -> void:
	_close_terms()
	_lines.get_node("Motion").show()


## The focus goes back to the button that opened the terms, if they had it.
func _close_terms() -> void:
	if _looked_at == "":
		return
	var focused := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	if focused != null and _terms.is_ancestor_of(focused):
		_lines.get_node("Censures/%s/Open" % _looked_at).grab_focus()
	_looked_at = ""
	_terms.hide()
	_terms.get_node("Text").text = ""


# --- after the vote ---

func _show_result(vote: Dictionary) -> void:
	var library: Library = _picture["library"]
	_table.present({
		"library": library,
		"question": _question(library, vote["motion"], vote["target"]),
		"seats": seats_after(_picture, vote["ballots"], SIDES, WHY),
	})
	_lines.get_node("Result/Count").text = _count(vote)
	_lines.get_node("Result/Outcome").text = PASSES if vote["passes"] else FAILS
	_lines.get_node("Result/Changes").text = changed_since(_picture, "vote")
	show_continue($Parts/Foot/Continue, _picture)


# --- for both pages of votes ---

## An option to sway as the table takes it. `place` is where Words finds its reason.
static func sway_option(library: Library, option: Dictionary, text: String, side: String,
		place: String) -> Dictionary:
	var rival: String = option["rival"]
	return {
		"text": text,
		"id": "sway",
		"args": [rival, side],
		"available": option["available"],
		"reason": "" if option["available"] else Words.reason(
				library, option["reason"], place, {"rival": rival}),
	}


## "Æther 4 to 6, Your Influence in Roth 9 to 10 (+1 of +2)". `changes` are those the
## rules foresee, in the form of the log.
static func changes_in_words(library: Library, changes: Array) -> String:
	var parts := PackedStringArray()
	for change: Dictionary in changes:
		var thing := _thing(library, change)
		if change["amount"] == 0:
			parts.append("%s stays %d (0 of %+d)" % [thing, change["after"], change["due"]])
			continue
		var words := "%s %d to %d" % [thing, change["before"], change["after"]]
		if change["amount"] != change["due"]:
			words += " (%+d of %+d)" % [change["amount"], change["due"]]
		parts.append(words)
	return ", ".join(parts)


static func _thing(library: Library, change: Dictionary) -> String:
	var what: String = change["what"]
	var who: String = change["who"]
	if what in Words.BACKGROUNDS:
		return library.name_of(what)
	match what:
		"influence":
			return "%s %s in %s" % [
				"Your" if who == "player" else library.rival_short(who) + "'s",
				Words.term(what), library.in_text(change["where"])]
		"regard":
			return "%s of %s" % [Words.term(what), library.rival_short(who)]
	return Words.term(what)


## The seats of a vote that is over. Sides and votes are those of the ballots, and an
## Order without a ballot had no vote. The ballots do not say who leads an Order, so
## that is read from `tribunal`, which the rules give at any time.
static func seats_after(picture: Dictionary, ballots: Array, sides: Dictionary,
		why: Dictionary) -> Array[Dictionary]:
	var cast := {}
	for ballot: Dictionary in ballots:
		cast[ballot["who"]] = ballot
	var seats: Array[Dictionary] = []
	for order: Dictionary in picture["tribunal"]["orders"]:
		var ballot: Dictionary = cast.get(order["order"], {"side": "no_vote", "votes": 0})
		seats.append({
			"order": order["order"],
			"role": order["role"],
			"side": sides[ballot["side"]],
			"votes": ballot["votes"],
			"why": why.get(order["role"], ""),
			"options": [],
		})
	return seats


## The first of the page's entries of that kind.
static func entry_of(picture: Dictionary, kind: String) -> Dictionary:
	for entry: Dictionary in picture["page_entries"]:
		if entry["kind"] == kind:
			return entry
	push_error("CouncilPage: the page has no entry '%s'" % kind)
	return {}


## The lines of the log for each number that changed after the entry of that kind.
static func changed_since(picture: Dictionary, kind: String) -> String:
	var lines := PackedStringArray()
	var entries: Array = picture["page_entries"]
	var counted := false
	for i in entries.size():
		if counted and entries[i]["kind"] == "change":
			lines.append(LogLines.line(
					picture["library"], picture["view"]["log"], picture["page_from"] + i))
		counted = counted or entries[i]["kind"] == kind
	return NOTHING_CHANGED if lines.is_empty() else "\n".join(lines)


static func show_continue(button: Button, picture: Dictionary) -> void:
	button.text = "See how it ends" if picture["ends_next"] else "Continue"


## A ScrollContainer can have the focus but does nothing with the keys.
static func scroll_with_keys(event: InputEvent, body: ScrollContainer) -> void:
	for action: String in KEY_STEPS:
		if event.is_action_pressed(action, true):
			body.scroll_vertical += KEY_STEPS[action]
			body.accept_event()

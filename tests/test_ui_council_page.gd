extends RefCounted
## The Council page alone: 6.3, and E1 to E5 and B6, of hub/specs/play-screen.md, with
## C10 of hub/specs/council-and-motions.md. test_ui_tribunal_page.gd uses the picture and
## the helpers at the end.

const PageScene := preload("res://scenes/ui/council_page.tscn")
const Alone := preload("res://tests/test_ui_agenda_page.gd")
const LibraryTest := preload("res://tests/test_ui_library.gd")
const SIZE := Vector2(660, 544)
const SEATS := {
	"indago": "Upper", "verum": "Upper", "ars": "Upper",
	"vendex": "Lower", "aedilis": "Lower", "rutilis": "Lower",
}
const SIDES: Array[String] = ["for", "against", "abstain"]
const TABLE := "Parts/Body/Lines/Table/"
const LINES := "Parts/Body/Lines/"
const SWAYED_BEFORE := "Censure has to be brought before you sway anyone."
const ALREADY := "You have already brought Censure."

static var _library: Library = null

var _sent: Array = []


func test_e1_the_page_before_anything() -> String:
	var page := await _open(_council({"motion": "archive"}))
	var problem := _first([
		_seat_is(page, "indago", ["In", "No leader", "Abstains, 1 vote", "Nobody leads it"]),
		_seat_is(page, "verum", ["Ve", "Ilvaren", "For, 1 vote", "Lean +1: +1 on this",
				"For", "Against", "Ilvaren already leans that way."]),
		_seat_is(page, "ars", ["Ar", "You", "1 vote"]),
		_seat_is(page, "vendex", ["Vx", "Hesh-Karu", "Against, 1 vote", "Lean -1: -1 on this",
				"For", "Against", "Hesh-Karu already leans that way."]),
		_seat_is(page, "aedilis", ["Ae", "No leader", "Abstains, 1 vote", "Nobody leads it"]),
		_seat_is(page, "rutilis", ["Ru", "Casimir", "Abstains, 1 vote", "Lean 0", "For", "Against"]),
		differs("the votes", _votes(page), ["Vote for: 2 to 1, passes",
				"Vote against: 1 to 2, fails", "Abstain: 1 to 1, a tie, fails"]),
		differs("the question", said(page, TABLE + "Question/Text"), "Open the archive"),
		differs("the text", said(page, LINES + "Motion/Text"), library().motion_text("archive")),
		differs("the effects", said(page, LINES + "Motion/Effects"),
				"If it passes: +2 Æther. Now: Æther 4 to 6."),
		differs("swaying", said(page, LINES + "Sway"), "Sway a colleague for 1 unused Influence:"
				+ " 2 left. You have 3 unused Influence."),
		differs("the price", said(page, LINES + "Instead"), "Instead, for 1 Prestige:"),
		_censures_are(page, ["You need 2 Evidence on Ilvaren. You have 0.",
				"You need 2 Evidence on Hesh-Karu. You have 0.",
				"You need 2 Evidence on Casimir. You have 0."]),
	])
	page.free()
	return problem


func test_e2_a_sway() -> String:
	var state := _council({"motion": "archive"})
	var page := await _open(state)
	await click(page, _sway(page, "rutilis", "For"))
	if _sent != [["sway", ["rutilis", "for"]]]:
		page.free()
		return "it sent %s" % [_sent]
	obey(state, _sent)
	page.present(picture(state, "council"))
	await Alone.frame()
	await Alone.frame()
	var problem := _first([
		_seat_is(page, "rutilis", ["Ru", "Casimir", "For, 1 vote", "Lean +1: +1 from sway",
				"For", "Against", "Casimir already leans that way."]),
		differs("the votes", _votes(page), ["Vote for: 3 to 1, passes",
				"Vote against: 2 to 2, a tie, fails", "Abstain: 2 to 1, passes"]),
		differs("swaying", said(page, LINES + "Sway"), "Sway a colleague for 1 unused Influence:"
				+ " 1 left. You have 2 unused Influence."),
		_censures_are(page, [SWAYED_BEFORE, SWAYED_BEFORE, SWAYED_BEFORE]),
	])
	page.free()
	return problem


func test_e3_every_motion_and_way_to_vote() -> String:
	# Influence in Roth and Ithgar, so that `roads` and `envoys` change something.
	var arenas := {"roth": [1, 0, 4, 10], "ithgar": [2, 0, 1, 10]}
	for motion: Dictionary in Fixtures.data().motions["motions"]:
		for side: String in SIDES:
			var changes := {"motion": motion["id"]}
			changes.merge(arenas)
			var state := _council(changes)
			var meeting := Council.meeting(state)
			var page := await _open(state)
			var button: String = said(page, "Parts/Foot/Choices/" + side)
			var effects: String = said(page, LINES + "Motion/Effects")
			var from := state.game_log.public_count()
			await click(page, page.get_node("Parts/Foot/Choices/" + side))
			obey(state, _sent)
			page.present(result_picture(state, "council_result", from))
			var problem := _first([
				differs("it sent", _sent, [["vote", [side]]]),
				_result_follows(page, button, effects, meeting, side),
			])
			page.free()
			if problem != "":
				return "%s, %s: %s" % [motion["id"], side, problem]
	return ""


func test_e4_a_motion_that_would_change_nothing() -> String:
	var page := await _open(_council({"motion": "inquiry", "scrutiny": 1}))
	var got := said(page, LINES + "Motion/Effects")
	page.free()
	return differs("the effects", got,
			"If it passes: +1 Scrutiny if you have 2 or more. Now: nothing would change.")


func test_e5_censure() -> String:
	var state := _council({"motion": "archive", "evidence": [0, 2, 0], "plan": [0, 3, 0]})
	var before := state.snapshot()
	var page := await _open(state)
	var closed := Alone.texts(page)
	await click(page, page.get_node(LINES + "Censures/vendex/Open"))
	var terms := said(page, LINES + "Terms/Text")
	var hidden: bool = not page.get_node(LINES + "Motion").visible
	await click(page, page.get_node(LINES + "Terms/Buttons/Back"))
	var problem := _first([
		differs("after Back it sent", _sent, []),
		differs("after Back", Alone.texts(page), closed),
		"" if state.snapshot() == before else "the state changed by looking",
		"" if hidden else "the motion's text is still there",
		differs("the terms", terms, "\n".join([
			"Censure of Hesh-Karu. " + library().motion_text("censure"),
			"It costs 1 Prestige and uses 2 Evidence on Hesh-Karu, also if it fails.",
			"They would lean: Ilvaren +1, Hesh-Karu -1, Casimir +1."
					+ " Above 0 is a vote for it, below 0 a vote against.",
			"Vote for: 3 to 1, passes. Vote against: 2 to 2, a tie, fails. Abstain: 2 to 1, passes.",
			"If it passes: Their plan goes back by up to 2. +2 Prestige. -2 Regard with Hesh-Karu.",
		])),
	])
	if problem == "":
		await click(page, page.get_node(LINES + "Censures/vendex/Open"))
		await click(page, page.get_node(LINES + "Terms/Buttons/Bring"))
		problem = differs("it sent", _sent, [["bring_censure", ["vendex"]]])
	if problem == "":
		obey(state, _sent)
		page.present(picture(state, "council"))
		await Alone.frame()
		await Alone.frame()
		problem = _first([
			differs("the question", said(page, TABLE + "Question/Text"), "Censure of Hesh-Karu"),
			"" if not page.get_node(LINES + "Terms").visible else "the terms are still open",
			differs("the effects", said(page, LINES + "Motion/Effects"),
					"If it passes: Their plan goes back by up to 2. +2 Prestige. -2 Regard with"
					+ " Hesh-Karu. Now: Prestige 1 to 3, Regard of Hesh-Karu -1 to -3."),
			differs("the votes", _votes(page)[0], "Vote for: 3 to 1, passes"),
			_censures_are(page, [ALREADY, ALREADY, ALREADY]),
			"" if "Hesh-Karu is the one being censured, and will not be moved." in Alone.texts(page)
					else "no reason at the target",
		])
	page.free()
	return problem


## Two states that differ only in how far the plan is look the same, before and after.
func test_a_plan_is_not_told() -> String:
	var seen := []
	for plan: int in [0, 4]:
		var state := _council({"motion": "archive", "evidence": [0, 2, 0], "plan": [0, plan, 0]})
		var page := await _open(state)
		page.get_node(LINES + "Censures/vendex/Open").pressed.emit()
		var texts := [Alone.texts(page)]
		Council.bring_censure(state, "vendex")
		page.present(picture(state, "council"))
		texts.append(Alone.texts(page))
		var from := state.game_log.public_count()
		Council.vote(state, "for")
		page.present(result_picture(state, "council_result", from))
		texts.append(Alone.texts(page))
		page.free()
		seen.append(texts)
	return differs("with plan 4", seen[1], seen[0])


func test_a_second_vote_and_a_follower() -> String:
	# W4 and C10c: Hesh-Karu has two votes, and Indago follows the player.
	var state := _council({
		"motion": "inquiry", "finished": [false, true, false], "indago": [2, 0, 0, 0],
	})
	var page := await _open(state)
	var problem := _first([
		_seat_is(page, "indago", ["In", "No leader", "1 vote", "Votes as you do"]),
		_seat_is(page, "vendex", ["Vx", "Hesh-Karu", "For, 2 votes", "Lean +1: +1 on this",
				"For", "Against", "Hesh-Karu already leans that way."]),
		differs("the votes", _votes(page), ["Vote for: 4 to 0, passes",
				"Vote against: 2 to 2, a tie, fails", "Abstain: 2 to 0, passes"]),
	])
	Council.vote(state, "against")
	page.present(result_picture(state, "council_result", 0))
	problem = _first([problem,
		_seat_is(page, "indago", ["In", "No leader", "Against, 1 vote", "Votes as you do"]),
		_seat_is(page, "ars", ["Ar", "You", "Against, 1 vote"]),
		_seat_is(page, "vendex", ["Vx", "Hesh-Karu", "For, 2 votes"]),
		differs("the count", said(page, LINES + "Result/Count"), "2 to 2, a tie"),
		differs("the outcome", said(page, LINES + "Result/Outcome"), "The motion fails"),
		differs("the changes", said(page, LINES + "Result/Changes"), "Nothing changed."),
	])
	page.free()
	return problem


func test_every_part_of_a_lean() -> String:
	var state := _council({"motion": "archive", "voted_with": ["verum"]})
	Council.sway(state, "verum", "against")
	var page := await _open(state)
	var got := said(page, TABLE + "Upper/verum/Lines/Why")
	page.free()
	return differs("the lean", got, "Lean +1: +1 on this, +1 you voted together, -1 from sway")


func test_a_change_cut_by_its_limit() -> String:
	# Rows of: the changes to C, what would happen now.
	var rows := [
		[{"motion": "archive", "aether": 9}, "Now: Æther 9 to 10 (+1 of +2)."],
		[{"motion": "archive", "aether": 10},
				"Now: nothing would change. Æther stays 10 (0 of +2)."],
		[{"motion": "levy", "resources": 0},
				"Now: Resources stays 0 (0 of -1), Prestige 2 to 3."],
		[{"motion": "roads", "roth": [3, 1, 0, 3]},
				"Now: Your Influence in Roth 3 to 4, Casimir's Influence in Roth 3 to 4."],
		[{"motion": "honour"}, "Now: Regard of Ilvaren 1 to 2, Prestige 2 to 3."],
	]
	for row: Array in rows:
		var page := await _open(_council(row[0]))
		var got := said(page, LINES + "Motion/Effects")
		page.free()
		if not got.ends_with(" " + row[1]):
			return "%s: expected '%s', got '%s'" % [row[0], row[1], got]
	return ""


## B6, for each reason a sway or a Censure can have at a meeting.
func test_b6_every_reason_is_shown_and_nothing_is_sent() -> String:
	var rows := [
		[{"influence": 0}, "You have no unused Influence.", 3],
		[{"evidence": [2, 2, 2], "prestige": 0}, "Censure costs 1 Prestige, and you have none.", 3],
		[{"evidence": [2, 2, 2], "finished": [false, true, false]},
				"Hesh-Karu has finished. It is too late for Censure.", 1],
		[{"evidence": [1, 0, 0]}, "You need 2 Evidence on Ilvaren. You have 1.", 1],
		[{"motion": "censure", "target": "vendex"},
				"Hesh-Karu is the one being censured, and will not be moved.", 1],
		[{"motion": "censure", "target": "vendex"}, ALREADY, 3],
		[{"swayed": 1}, SWAYED_BEFORE, 3],
		[{"swayed": 2}, "You have swayed twice, which is all there is time for.", 3],
		[{}, "Ilvaren already leans that way.", 1],
	]
	for row: Array in rows:
		var changes: Dictionary = {"motion": "archive"}
		changes.merge(row[0], true)
		var sways: int = changes.get("swayed", 0)
		changes.erase("swayed")
		var state := _council(changes)
		for i in sways:
			Council.sway(state, "rutilis", ["for", "against"][i])
		var before := state.snapshot()
		var page := await _open(state)
		var problem := await refused(page)
		if problem == "" and Alone.texts(page).count(row[1]) != row[2]:
			problem = "'%s' is not there %d times: %s" % [row[1], row[2], Alone.texts(page)]
		page.free()
		if problem == "":
			problem = differs("it sent", _sent, [])
		if problem != "" or state.snapshot() != before:
			return "%s: %s" % [row[0], problem]
	return ""


func test_the_ways_forward() -> String:
	var state := _council({"motion": "archive"})
	var page := await _open(state)
	var problem := differs("the ways forward", forward(page), _votes(page))
	Council.vote(state, "for")
	for ends: bool in [false, true]:
		page.present(result_picture(state, "council_result", 0, ends))
		problem = _first([problem, differs("the way forward", forward(page),
				["See how it ends" if ends else "Continue"])])
	await click(page, page.get_node("Parts/Foot/Continue"))
	page.free()
	return _first([problem, differs("it sent", _sent, [["next_page", []]])])


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var open := _council({"motion": "archive", "evidence": [0, 2, 0]})
	var other := _council({"motion": "levy", "evidence": [0, 2, 0], "influence": 1})
	var voted := _council({"motion": "levy"})
	Council.vote(voted, "for")
	var pictures := [picture(open, "council"), picture(other, "council"),
			result_picture(voted, "council_result", 0)]
	for first: Dictionary in pictures:
		for second: Dictionary in pictures:
			var page := await open_page(PageScene, first, _sent)
			var once := Alone.texts(page)
			page.present(first)
			var twice := Alone.texts(page)
			# The terms are open when the next picture comes.
			if first["page"] == "council":
				await click(page, page.get_node(LINES + "Censures/vendex/Open"))
			page.present(second)
			var got := Alone.texts(page)
			page.free()
			var fresh := await open_page(PageScene, second, _sent)
			var want := Alone.texts(fresh)
			fresh.free()
			if once != twice:
				return "the same picture gave %s, then %s" % [once, twice]
			if got != want:
				return "expected %s, got %s" % [want, got]
	return ""


## The longest motion, and every option with the longest reason it can have.
func test_the_longest_page_fits() -> String:
	var longest := ""
	for motion: Dictionary in Fixtures.data().motions["motions"]:
		if longest == "" or library().motion_text(motion["id"]).length() > library().motion_text(longest).length():
			longest = motion["id"]
	var shown := picture(_council({"motion": longest, "influence": 10}), "council")
	for option: Dictionary in shown["meeting"]["sway_options"]:
		option.merge({"available": false, "reason": "is_target"}, true)
	for option: Dictionary in shown["meeting"]["censure_options"]:
		option.merge({"available": false, "reason": "finished"}, true)
	for count: Dictionary in shown["meeting"]["counts"].values():
		count.merge({"votes_for": 4, "votes_against": 4, "passes": false}, true)
	var page := await open_page(PageScene, shown, _sent)
	var problem := await fits(page)
	page.free()
	# And with the terms of a Censure open.
	page = await _open(_council({"motion": longest, "evidence": [2, 2, 2]}))
	await click(page, page.get_node(LINES + "Censures/vendex/Open"))
	await Alone.frame()
	problem = _first([problem, await fits(page)])
	page.free()
	return problem


## Opened with a click, the terms and their buttons are in sight at once.
func test_open_terms_are_in_sight() -> String:
	var page := await _open(_council({"motion": "apprentices", "evidence": [2, 2, 2]}))
	await click(page, page.get_node(LINES + "Censures/rutilis/Open"))
	await Alone.frame()
	var terms: Control = page.get_node(LINES + "Terms")
	var body: Control = page.get_node("Parts/Body")
	var problem := ""
	if not body.get_global_rect().grow(0.5).encloses(terms.get_global_rect()):
		problem = "the terms are at %s, outside %s" % [terms.get_global_rect(), body.get_global_rect()]
	if Alone.root().gui_get_focus_owner() != page.get_node(LINES + "Terms/Buttons/Back"):
		problem = "the focus is at %s" % Alone.root().gui_get_focus_owner()
	page.free()
	return problem


func test_tab_reaches_every_enabled_button() -> String:
	var state := _council({"motion": "archive", "evidence": [2, 2, 2]})
	var page := await _open(state)
	var problem := await unreached(page)
	await click(page, page.get_node(LINES + "Censures/verum/Open"))
	problem = _first([problem, await unreached(page)])
	Council.vote(state, "for")
	page.present(result_picture(state, "council_result", 0))
	problem = _first([problem, await unreached(page)])
	page.free()
	return problem


## After a sway the player is where they were; on another page, at its top.
func test_where_the_page_is_scrolled_to() -> String:
	var state := _council({"motion": "archive"})
	var page := await _open(state)
	var body: ScrollContainer = page.get_node("Parts/Body")
	body.scroll_vertical = 60
	var start := body.scroll_vertical
	Council.sway(state, "rutilis", "for")
	page.present(picture(state, "council"))
	await Alone.frame()
	var after_sway := body.scroll_vertical
	page.present(picture(_council({"motion": "levy"}), "council"))
	var after := body.scroll_vertical
	page.free()
	if start == 0 or after_sway != start or after != 0:
		return "scrolled to %d, then %d, then %d" % [start, after_sway, after]
	return ""


# --- helpers ---

func _council(changes: Dictionary) -> GameState:
	return Fixtures.state("C", changes)


func _open(state: GameState) -> CouncilPage:
	return await open_page(PageScene, picture(state, "council"), _sent)


static func _votes(page: Node) -> Array:
	return SIDES.map(func(side: String) -> String: return said(page, "Parts/Foot/Choices/" + side))


static func _sway(page: Node, rival: String, text: String) -> Button:
	for button: Button in Alone.buttons(page.get_node(TABLE + SEATS[rival] + "/" + rival)):
		if button.text == text:
			return button
	return null


static func _seat_is(page: Node, order: String, want: Array) -> String:
	return differs(order, Alone.texts(page.get_node(TABLE + SEATS[order] + "/" + order)), want)


## All three are disabled, each with its own reason under it.
static func _censures_are(page: Node, reasons: Array) -> String:
	for i in Balance.RIVALS.size():
		var rival := Balance.RIVALS[i]
		var open: Button = page.get_node(LINES + "Censures/%s/Open" % rival)
		var reason: Label = page.get_node(LINES + "Censures/%s/Reason" % rival)
		if open.text != "Censure " + library().rival_short(rival) or not open.disabled:
			return "the button '%s' is wrong" % open.text
		if reason.text != reasons[i] or not reason.is_visible_in_tree():
			return "%s: expected '%s', got '%s'" % [rival, reasons[i], reason.text]
		if reason.get_global_rect().position.y < open.get_global_rect().end.y:
			return "the reason of %s is not under its button" % rival
	return ""


## The result has the count of the button, and each change that the page foretold.
static func _result_follows(page: Node, button: String, effects: String, meeting: Dictionary,
		side: String) -> String:
	var count: String = said(page, LINES + "Result/Count")
	var passes: bool = said(page, LINES + "Result/Outcome") == "The motion passes"
	var counted: Dictionary = meeting["counts"][side]
	var want := "%d to %d" % [counted["votes_for"], counted["votes_against"]]
	if count.get_slice(",", 0) != want or not button.contains(": %s," % want):
		return "expected %s, the button '%s', the result '%s'" % [want, button, count]
	if passes != counted["passes"] or passes != button.ends_with("passes"):
		return "the button '%s', and passes is %s" % [button, passes]
	var lines: PackedStringArray = said(page, LINES + "Result/Changes").split("\n")
	if not passes or meeting["changes"].is_empty():
		return differs("the changes", lines, PackedStringArray(["Nothing changed."]))
	if lines.size() != meeting["changes"].size():
		return "%d changes were foretold, and there are %s" % [meeting["changes"].size(), lines]
	for i in lines.size():
		var change: Dictionary = meeting["changes"][i]
		var numbers := "%d to %d" % [change["before"], change["after"]]
		if change["amount"] == 0:
			numbers = "stays %d" % change["after"]
		var line := lines[i]
		var thing := line.left(line.find(" " + numbers))
		if not line.contains(numbers) or not effects.contains(thing + " " + numbers):
			return "'%s' is not in '%s'" % [line, effects]
	return ""


# --- helpers for both pages of votes ---

static func library() -> Library:
	if _library == null:
		_library = Library.make(LibraryTest.shipped_data())
	return _library


## What the session will give these pages, made from the classes of the rules.
static func picture(state: GameState, page: String) -> Dictionary:
	return {
		"library": library(),
		"page": page,
		"page_season": state.season,
		"page_entries": [],
		"page_from": 0,
		"ends_next": false,
		"view": {
			"influence": state.influence,
			"wizard": state.wizard.snapshot(),
			"scrutiny": state.scrutiny.snapshot(),
			"rivals": state.rivals.public_part(state),
			"log": state.game_log.public_entries(),
		},
		"meeting": Council.meeting(state),
		"tribunal": Tribunal.read(state),
	}


## The page that tells of the entries from place `from` on.
static func result_picture(state: GameState, page: String, from: int,
		ends_next: bool = false) -> Dictionary:
	var shown := picture(state, page)
	shown["page_entries"] = state.game_log.public_entries().slice(from)
	shown["page_from"] = from
	shown["ends_next"] = ends_next
	return shown


## Carries out what a page sent.
static func obey(state: GameState, sent: Array) -> void:
	for command: Array in sent:
		var args: Array = command[1]
		match command[0]:
			"vote":
				Council.vote(state, args[0])
			"bring_censure":
				Council.bring_censure(state, args[0])
			"call_vote":
				Tribunal.call_vote(state)
			"sway":
				if state.scrutiny.sitting:
					Tribunal.sway(state, args[0], args[1])
				else:
					Council.sway(state, args[0], args[1])


static func open_page(scene: PackedScene, shown: Dictionary, sent: Array) -> Control:
	sent.clear()
	return await Alone.open(scene, SIZE, shown, sent)


static func said(page: Node, path: String) -> String:
	return page.get_node(path).text


## Through the window, after it is brought into sight.
static func click(page: Node, button: Button) -> void:
	var body: ScrollContainer = page.get_node("Parts/Body")
	if body.is_ancestor_of(button):
		body.ensure_control_visible(button)
		await Alone.frame()
	await Alone.click(button)


## Clicks every disabled button, which must each have a reason in sight.
static func refused(page: Node) -> String:
	var found := false
	for button: Button in Alone.buttons(page):
		if button.disabled:
			found = true
			await click(page, button)
	return "" if found else "no button is disabled"


static func forward(page: Node) -> Array:
	return Alone.buttons(page).filter(func(button: Button) -> bool:
			return button.is_in_group("forward") and not button.disabled
	).map(func(button: Button) -> String: return button.text)


## Nothing is wider than the page or cut off, and the foot is in sight.
static func fits(page: Control) -> String:
	if page.size != SIZE:
		return "the page is %s" % page.size
	var body: ScrollContainer = page.get_node("Parts/Body")
	if body.get_h_scroll_bar().visible:
		return "it scrolls sideways"
	for control: Control in Alone.in_sight(page):
		var rect := control.get_global_rect()
		var part: Control = body if body.is_ancestor_of(control) else page
		var room := part.get_global_rect().grow(0.5)
		if rect.position.x < room.position.x or rect.end.x > room.end.x:
			return "%s is at %s, outside %s" % [control.name, rect, room]
		if part == page and not room.encloses(rect):
			return "%s is at %s, out of sight" % [control.name, rect]
		if control is Label and control.get_visible_line_count() < control.get_line_count():
			return "'%s' is cut off" % control.text
		if control is Label and control.clip_text and control.get_theme_font("font").get_string_size(
				control.text, 0, -1, control.get_theme_font_size("font_size")).x > rect.size.x:
			return "'%s' is clipped" % control.text
	return ""


## Tab stops at the body too. Each button is in sight when it has the focus.
static func unreached(page: Control) -> String:
	var left := Alone.buttons(page).filter(
			func(button: Button) -> bool: return not button.disabled)
	var body: Control = page.get_node("Parts/Body")
	for i in Alone.buttons(page).size() + Alone.badges(page).size() + 1:
		for pressed: bool in [true, false]:
			var event := InputEventKey.new()
			event.keycode = KEY_TAB
			event.pressed = pressed
			Alone.root().push_input(event)
		await Alone.frame()
		var focused := Alone.root().gui_get_focus_owner()
		left.erase(focused)
		if body.is_ancestor_of(focused) and not body.get_global_rect().grow(0.5).encloses(
				focused.get_global_rect()):
			return "'%s' has the focus out of sight" % focused.name
	return "" if left.is_empty() else "Tab does not reach '%s'" % left[0].text


static func differs(what: String, got: Variant, want: Variant) -> String:
	return "" if got == want else "%s: expected %s, got %s" % [what, want, got]


static func _first(problems: Array) -> String:
	for problem: String in problems:
		if problem != "":
			return problem
	return ""

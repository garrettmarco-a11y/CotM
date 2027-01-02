extends RefCounted
## The page of an event and that of its result: 4.3, 6.5, E7 and E8 of
## hub/specs/play-screen.md, with H10 of hub/specs/challenges.md.

const PageScene := preload("res://scenes/ui/event_page.tscn")
const Alone := preload("res://tests/test_ui_agenda_page.gd")
const Wide := preload("res://tests/test_ui_wizard_panel.gd")
const Parts := preload("res://tests/test_ui_roll_panel.gd")
const Approaches := preload("res://tests/test_ui_approach_list.gd")
const Shared := preload("res://tests/test_ui_library.gd")
## The centre of the screen under the table.
const SIZE := Vector2(660, 492)

var _library: Library = Library.make(Shared.shipped_data())
var _sent: Array = []


## Every approach of every event, both ways, through one page.
func test_e7_every_approach_of_every_event() -> String:
	var seen := 0
	for challenge: Dictionary in Fixtures.data().challenges:
		if challenge["kind"] != "event":
			continue
		for place: int in challenge["approaches"].size():
			for face: int in [Approaches.WIN, Approaches.LOSE]:
				if face == Approaches.LOSE and challenge["approaches"][place]["trait"] == "none":
					continue
				seen += 1
				var problem := await _plays(challenge, place, face)
				if problem != "":
					return "%s:%d with %d: %s" % [challenge["id"], place, face, problem]
	return "" if seen > 20 else "only %d were played" % seen


func test_the_whole_of_one_event_and_its_result() -> String:
	var state := Parts.with_challenge("sealed_granary")
	var page := await _open(_event(state))
	var before := _texts(page)
	page.present(_result(state, 0, 1))
	var after := _texts(page)
	page.free()
	var want := [
		"The Sealed Granary", "Where: Kemish Lowlands", _library.challenge_text("sealed_granary"),
		"Unpick whatever is in the walls", "Magery, 50%", "Price: 1 action, 1 Æther",
		"If it works: +1 Prestige, +2 Influence in the Kemish Lowlands", "If it fails: +1 Scrutiny",
		"Carry the grain out yourselves, quickly", "Potence, 50%", "Price: 1 action",
		"If it works: +1 Resource, +1 Influence in the Kemish Lowlands", "If it fails: -1 Apprenti",
		"Decline: costs nothing",
	]
	if before != want:
		return "expected %s, got %s" % [want, before]
	want = [
		"The Sealed Granary", "Unpick whatever is in the walls", "1", "1", "1",
		"0 successes of 2 needed: it fails.", _library.tribunal_text("backlash"),
		"You forget why you came. The city remembers for you, in writing.",
		"Actions left 3 to 2 (-1): The Sealed Granary.", "Æther 3 to 2 (-1): The Sealed Granary.",
		"Scrutiny 2 to 3 (+1): Backlash, two or more 1s.", "Scrutiny 3 to 4 (+1): The Sealed Granary.",
		"Continue",
	]
	return "" if after == want else "expected %s, got %s" % [want, after]


func test_who_it_is_about() -> String:
	var page := await _open(_event(Parts.with_challenge("colleague_dines")))
	var texts := _texts(page)
	page.free()
	for want: String in ["Where: Ordo Ars", "Who: Hesh-Karu", "If it works: +2 Regard with Hesh-Karu",
			"If it works: +1 Evidence on Hesh-Karu"]:
		if want not in texts:
			return "there is no '%s' in %s" % [want, texts]
	return ""


func test_e8_decline_is_always_possible() -> String:
	for changes: Dictionary in [{}, {"actions": 0}, Parts.poorest()]:
		var state := Parts.with_challenge("sealed_granary", changes)
		var before := state.snapshot()
		var page := await _open(_event(state))
		var decline: Button = page.get_node("Parts/Foot/Decline")
		var problem := "" if _forward(page) == [decline] else "the ways forward are %s" % [_forward(page)]
		await Alone.click(decline)
		page.free()
		if problem == "" and (_sent != [["decline_event", []]] or state.snapshot() != before):
			problem = "it sent %s" % [_sent]
		if problem != "":
			return "%s: %s" % [changes, problem]
	return ""


func test_continue() -> String:
	for ends: bool in [false, true]:
		var picture := _result(Parts.with_challenge("ocelot_contract"), 0, Approaches.WIN)
		picture["ends_next"] = ends
		var page := await _open(picture)
		var way: Button = page.get_node("Parts/Foot/Continue")
		var right := (_forward(page) == [way]
				and way.text == ("See how it ends" if ends else "Continue"))
		await Alone.click(way)
		page.free()
		if not right or _sent != [["next_page", []]]:
			return "with %s the way forward is wrong, or it sent %s" % [ends, _sent]
	return ""


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var pictures := [
		_event(Parts.with_challenge("colleague_dines")),
		_event(Parts.with_challenge("ocelot_contract", {"resources": 0})),
		_result(Parts.with_challenge("sealed_granary"), 0, 1),
		_result(Parts.with_challenge("ocelot_contract"), 0, Approaches.WIN),
	]
	var fresh := []
	for picture: Dictionary in pictures:
		var alone := await _open(picture)
		fresh.append(Alone.texts(alone))
		alone.free()
	for first in pictures.size():
		for second in pictures.size():
			var page := await _open(pictures[first])
			var list: ApproachList = page.get_node("Parts/Body/Lines/Approaches")
			if list.visible:
				await _bring_into_sight(page, Approaches._rows(list)[1])
				await Approaches._choose(list, 1, 1 if first == 0 else 0)
			page.present(pictures[second])
			var got := Alone.texts(page)
			page.free()
			if got != fresh[second]:
				return "%d after %d: expected %s, got %s" % [second, first, fresh[second], got]
	return ""


## With each row open in turn, by a click and by the keyboard. The button that commits
## comes into sight by itself.
func test_it_fits_and_everything_can_be_reached() -> String:
	for challenge: Dictionary in Fixtures.data().challenges:
		# The longest texts of either kind.
		if challenge["kind"] != "event":
			continue
		for changes: Dictionary in [Parts.fullest(), Parts.poorest()]:
			var page := await _open(_event(Parts.with_challenge(challenge["id"], changes)))
			var list: ApproachList = page.get_node("Parts/Body/Lines/Approaches")
			var problem := misfit(page)
			for row: Control in Approaches._rows(list):
				row.get_node("Press").grab_focus()
				await Wide.press(KEY_ENTER)
				await Wide.frames(3)
				if problem == "":
					problem = misfit(page)
				var back: Button = list.get_node("RollPanel/Lines/Foot/Back")
				if problem == "" and not _body(page).get_global_rect().encloses(back.get_global_rect()):
					problem = "the open panel ends out of sight"
				if problem == "":
					problem = await Parts.unreached(page)
			page.free()
			if problem != "":
				return "%s with %s: %s" % [challenge["id"], changes, problem]
	return ""


func test_every_result_fits() -> String:
	for challenge: Dictionary in Fixtures.data().challenges:
		for place: int in challenge["approaches"].size():
			if challenge["approaches"][place]["trait"] == "none":
				continue
			for face: int in [1, 6]:
				var state := Parts.with_challenge(challenge["id"], Parts.fullest().merged(
						{"aether": 10, "influence": 5}, true))
				var page := await _open(_result(state, place, face, 2))
				var problem := misfit(page)
				if problem == "":
					problem = await Parts.unreached(page)
				page.free()
				if problem != "":
					return "%s:%d: %s" % [challenge["id"], place, problem]
	return ""


## More than the page can hold is scrolled with the keyboard too.
func test_a_long_result_can_be_scrolled_with_keys() -> String:
	var picture := _result(Parts.with_challenge("sealed_granary"), 0, 1)
	var log_entries: Array = picture["view"]["log"]
	for i in 5:
		log_entries.append_array(picture["page_entries"].slice(0, 2))
	picture["page_entries"] = log_entries.slice(picture["page_from"])
	var page := await _open(picture)
	await Wide.press(KEY_TAB)
	var problem := "" if Alone.root().gui_get_focus_owner() == _body(page) else "the body has no focus"
	for i in 20:
		await Wide.press(KEY_DOWN)
	var bar := _body(page).get_v_scroll_bar()
	if bar.value == 0.0 or bar.value < bar.max_value - bar.page - 1.0:
		problem = "it is at %f of %f" % [bar.value, bar.max_value]
	page.free()
	return problem


# --- helpers ---

func _event(state: GameState) -> Dictionary:
	return {"page": "event", "library": _library, "event": Challenges.event(state)}


## Takes the approach with every die showing one face, and tells of it. Something else
## was logged before.
func _result(state: GameState, place: int, face: int, boosts: int = 0) -> Dictionary:
	state.change_influence(1, "stance:wary")
	var from := state.game_log.public_count()
	Approaches.resolve(state, place, boosts, face)
	var entries := state.game_log.public_entries()
	return {
		"page": "event_result", "library": _library, "ends_next": false,
		"view": {"log": entries}, "page_entries": entries.slice(from), "page_from": from,
	}


func _plays(challenge: Dictionary, place: int, face: int) -> String:
	var choice := "%s:%d" % [challenge["id"], place]
	var state := Parts.with_challenge(challenge["id"])
	var page := await _open(_event(state))
	var list: ApproachList = page.get_node("Parts/Body/Lines/Approaches")
	var problem := Approaches.before(
			Approaches._rows(list)[place], challenge, place, state, _library)
	if problem == "":
		await _bring_into_sight(page, Approaches._rows(list)[place])
		problem = await Approaches.rolls(list, place, 0)
	if problem == "" and _sent != [["answer_event", [choice, 0]]]:
		problem = "it sent %s" % [_sent]
	if problem == "":
		var picture := _result(state, place, face)
		page.present(picture)
		var got := Alone.texts(page.get_node("Parts/Body/Lines/Result"))
		problem = Approaches.after(got, challenge, place, face == Approaches.WIN,
				picture["page_entries"], _library)
		if problem == "" and (got[0] != challenge["approaches"][place]["label"]
				or page.get_node("Parts/Body/Lines/Title").text != challenge["title"]):
			problem = "the titles are wrong: %s" % [_texts(page)]
	page.free()
	return problem


func _open(picture: Dictionary) -> EventPage:
	_sent = []
	return await Alone.open(PageScene, SIZE, picture, _sent)


static func _body(page: Control) -> ScrollContainer:
	return page.get_node("Parts/Body")


## Scrolls to a row, so that it can be clicked.
static func _bring_into_sight(page: Control, row: Control) -> void:
	_body(page).ensure_control_visible(row)
	await Wide.frames(1)


## Every text in sight, without the empty ones of the buttons under the rows.
func _texts(page: EventPage) -> Array:
	return Alone.texts(page).filter(func(text: String) -> bool: return text != "")


func _forward(page: EventPage) -> Array:
	return Alone.buttons(page).filter(func(button: Button) -> bool:
			return button.is_in_group("forward") and not button.disabled)


## Names what is wider than a page or its body, cut off, or out of sight in the foot.
static func misfit(page: Control) -> String:
	if page.size != SIZE:
		return "the page is %s" % page.size
	if _body(page).get_h_scroll_bar().visible:
		return "it scrolls sideways"
	for part: Control in [page, _body(page)]:
		if Wide.too_wide(part) != "":
			return Wide.too_wide(part)
	for control: Control in Alone.in_sight(page.get_node("Parts/Foot")):
		if not page.get_global_rect().encloses(control.get_global_rect()):
			return "%s in the foot is at %s" % [control.name, control.get_global_rect()]
	for control: Control in Alone.in_sight(page):
		if control is Label and control.get_visible_line_count() < control.get_line_count():
			return "'%s' is cut off" % control.text
	return ""

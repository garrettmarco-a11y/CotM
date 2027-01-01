extends RefCounted
## The card of one rival alone: section 7.3 of hub/specs/play-screen.md, F4, F7 and the
## card's part of F5 in 7.4, with K1, K2 and K4 of hub/specs/rivals.md.

const Shared := preload("res://tests/test_ui_library.gd")
const Alone := preload("res://tests/test_ui_agenda_page.gd")
const CardScene := preload("res://scenes/ui/rival_card.tscn")
const AgendaScene := preload("res://scenes/ui/agenda_page.tscn")
const SIZE := Vector2(660, 544)

const NOTHING := "You do not know what they want."
const SCHEMES := "Likes you least. As things stand they will scheme against you at the end of this season."
const PLAN_RULE := "Each season they may come one step nearer to what they want. It takes them 5."
const DEALS := [
	["canto_magica", "grand_councilor", "forbidden_arts"],
	["canto_magica", "forbidden_arts", "grand_councilor"],
	["grand_councilor", "canto_magica", "forbidden_arts"],
	["grand_councilor", "forbidden_arts", "canto_magica"],
	["forbidden_arts", "canto_magica", "grand_councilor"],
	["forbidden_arts", "grand_councilor", "canto_magica"],
]
const PLANS := [[0, 0, 0], [4, 4, 4], [1, 2, 3]]

var _library: Library = Library.make(Shared.shipped_data())
var _sent: Array = []


func test_everything_on_a_card() -> String:
	var state := Fixtures.state("V", {"kem": [0, 0, 0, 3]})
	state.change_arena("rutilis", "koinon", 1, "rival:rutilis")
	var card := await _open(_picture(state, "rutilis"))
	var got := Alone.texts(card)
	card.free()
	return _differs("the card", got, [
		"Ru", "Casimir Drault", "Close", "Human, of Roth", "Ordo Rutilis",
		"Knows every ambassador's children by name. Asks after them.",
		"\"You look well. The ambassador's youngest has a cough, since you did not ask.\"",
		"Regard", "0, from -3 to 3", "Evidence", "0", "Votes", "1",
		"Influence", "3 in the Kemish Lowlands, 1 in the Koinon, 2 in Ordo Rutilis",
		"What you know", NOTHING, PLAN_RULE,
		"What you have seen them do", "Season 3: 1 Influence into the Koinon",
	])


func test_without_a_home_influence_or_deeds() -> String:
	var state := Fixtures.state("V", {"vendex": [0, 0, 0, 0]})
	var card := await _open(_picture(state, "vendex"))
	var got := [_text(card, "Origin/People"), _text(card, "Numbers/Influence"), _text(card, "Seen")]
	card.free()
	return _differs("the card", got, ["Suaruken", "None", "Nothing yet."])


func test_the_line_follows_regard_and_season() -> String:
	var state := Fixtures.state("V")
	var card := await _open(_picture(state, "vendex"))
	var got := [_text(card, "Says")]
	state.change_regard("vendex", 1, "action:court")
	card.present(_picture(state, "vendex"))
	got.append(_text(card, "Says"))
	card.present(_picture(Fixtures.state("V", {"season": 4}), "vendex"))
	got.append(_text(card, "Says"))
	card.free()
	return _differs("the lines", got, [
		"\"You need not speak up. I heard you the first time.\"",
		"\"The lower vault is shut. Was there something else?\"",
		"\"I have counted the keys again. I do that when you visit.\"",
	])


func test_f4_each_row_of_the_table() -> String:
	var text := _library.agenda_rival_text("canto_magica")
	var rows := [
		["nothing", {}, "", [NOTHING, PLAN_RULE]],
		["the kind", {"known": [1, 0, 0]}, "", ["What they want is Scholarly.", PLAN_RULE]],
		["the other kind", {"known": [1, 0, 0], "agendas": DEALS[2]}, "",
			["What they want is Actuative.", PLAN_RULE]],
		["the Agenda", {"known": [2, 0, 0], "evidence": [2, 0, 0]}, "",
			["They are working on Canto Magica.", text, PLAN_RULE]],
		["Evidence used", {"known": [2, 0, 0]}, "",
			["They are working on Canto Magica.", text, PLAN_RULE]],
		["finished", {"finished": [true, false, false]}, "",
			["They have finished Canto Magica. They have 2 votes."]],
		["over, unfinished", {"plan": [3, 0, 0]}, "time_up",
			["Canto Magica, 3 of 5.", PLAN_RULE]],
		["over, known", {"plan": [0, 0, 0], "known": [2, 0, 0]}, "time_up",
			["Canto Magica, 0 of 5.", PLAN_RULE]],
		["over, finished", {"finished": [true, false, false]}, "time_up",
			["Canto Magica, completed."]],
	]
	for row: Array in rows:
		var state := Fixtures.state("V", row[1])
		state.ending = row[2]
		var problem := _differs(row[0], await _known(state, "verum"), row[3])
		if problem != "":
			return problem
	return ""


## For each Agenda, once known, the card tells of the rival and never speaks to the player.
func test_f4_a_known_agenda_is_told_of_the_rival() -> String:
	var you := RegEx.create_from_string("(?i)\\byou(r|rs|rself)?\\b")
	var raw := _raw_texts()
	if raw.size() != Balance.AGENDAS.size():
		return "the file has %s" % [raw.keys()]
	for agenda: String in raw:
		for rival in Balance.RIVALS:
			var card := await _open(_picture(_holding(agenda, {"known": [2, 2, 2]}), rival))
			var got := Alone.texts(card)
			card.free()
			var from := got.find("They are working on %s." % _library.agenda_title(agenda))
			if from == -1 or got[from + 1] != raw[agenda]["rival_text"]:
				return "%s, %s: the rival_text is not after the title: %s" % [rival, agenda, got]
			if "\n".join(got).contains(raw[agenda]["text"]):
				return "%s, %s: the card has the text for the player" % [rival, agenda]
			for line: String in got.slice(from, from + 2):
				if you.search(line) != null:
					return "%s, %s: it speaks to the player: %s" % [rival, agenda, line]
	return ""


func test_the_rival_text_is_only_with_a_known_unfinished_agenda() -> String:
	var rows := [
		["nothing known", {}, ""],
		["the kind known", {"known": [1, 1, 1]}, ""],
		["finished", {"known": [2, 2, 2], "finished": [true, true, true]}, ""],
		["over", {"known": [2, 2, 2], "plan": [3, 3, 3]}, "time_up"],
		["over, finished", {"finished": [true, true, true]}, "time_up"],
	]
	var raw := _raw_texts()
	for row: Array in rows:
		for agenda: String in raw:
			var state := _holding(agenda, row[1])
			state.ending = row[2]
			var card := await _open(_picture(state, "verum"))
			var all := "\n".join(Alone.texts(card))
			card.free()
			for field: String in raw[agenda]:
				if all.contains(raw[agenda][field]):
					return "%s, %s: the card has its %s" % [row[0], agenda, field]
	return ""


func test_the_agenda_page_shows_text_and_never_rival_text() -> String:
	var raw := _raw_texts()
	for offered: Array in [["canto_magica", "imperium"], ["forbidden_arts", "grand_councilor"]]:
		var page := await Alone.open(AgendaScene, Alone.SIZE, {"page": "agenda",
			"library": _library, "view": {"agenda": {"id": "", "offered": offered}}}, [])
		var all := "\n".join(Alone.texts(page))
		page.free()
		for agenda: String in offered:
			if not all.contains(raw[agenda]["text"]):
				return "the text of %s is not there" % agenda
		for agenda: String in raw:
			if all.contains(raw[agenda]["rival_text"]):
				return "the rival_text of %s is there" % agenda
	return ""


## K1a to K1i. Each has the Evidence given one after another, and then what the cards
## of verum, vendex and rutilis say.
func test_f4_k1a_to_k1i() -> String:
	var kind := "What they want is Actuative."
	var agenda := "They are working on Grand Councilor."
	var twelve := []
	twelve.resize(12)
	twelve.fill(["vendex", 1])
	var rows := [
		["K1a", [["vendex", 1]], [NOTHING, kind, NOTHING], 1],
		["K1b", [["verum", 1]], ["What they want is Scholarly.", NOTHING, NOTHING], 0],
		["K1c", [["vendex", 1], ["vendex", 1]], [NOTHING, agenda, NOTHING], 2],
		["K1d", [["vendex", 1], ["vendex", 1], ["vendex", -2]], [NOTHING, agenda, NOTHING], 0],
		["K1e", [["vendex", 1], ["vendex", 1], ["vendex", -2], ["vendex", 1]],
			[NOTHING, agenda, NOTHING], 1],
		["K1f", [["vendex", 2]], [NOTHING, agenda, NOTHING], 2],
		["K1g", twelve, [NOTHING, agenda, NOTHING], 12],
		["K1h", [["vendex", 2]], [NOTHING, agenda, NOTHING], 2],
		["K1i", [["vendex", 2], ["verum", 2]],
			["They are working on Canto Magica.", agenda, NOTHING], 2],
	]
	for row: Array in rows:
		var state := Fixtures.state("V", {"plan": [0, 3, 0]} if row[0] == "K1h" else {})
		for gain: Array in row[1]:
			state.change_evidence(gain[0], gain[1],
					"motion:censure" if gain[1] < 0 else "action:assess")
		var got := []
		for rival in Balance.RIVALS:
			got.append((await _known(state, rival))[0])
		var card := await _open(_picture(state, "vendex"))
		var evidence := _text(card, "Numbers/Evidence")
		var all := "\n".join(Alone.texts(card))
		card.free()
		var problem := _differs(row[0], [got, evidence], [row[2], str(row[3])])
		if problem == "" and all.contains("of 5"):
			problem = "%s: the card tells of the plan: %s" % [row[0], all]
		if problem != "":
			return problem
	return ""


## For K1i nothing at all on the card of rutilis differs from before the Evidence.
func test_k1i_says_nothing_new_of_rutilis() -> String:
	var state := Fixtures.state("V")
	var card := await _open(_picture(state, "rutilis"))
	var before := Alone.texts(card)
	state.change_evidence("vendex", 2, "action:assess")
	state.change_evidence("verum", 2, "action:assess")
	card.present(_picture(state, "rutilis"))
	var after := Alone.texts(card)
	card.free()
	return _differs("the card of rutilis", after, before)


## K4a to K4e. Within a set only what is hidden differs.
func test_f5_hidden_agendas_and_plans_change_nothing() -> String:
	var sets := {
		"K4a": [{}, DEALS, PLANS],
		"K4b": [{"known": [0, 1, 0], "evidence": [0, 1, 0]},
			[DEALS[1], DEALS[2], DEALS[3], DEALS[4]], PLANS],
		"K4c": [{"known": [0, 1, 0], "evidence": [0, 1, 0]}, [DEALS[0], DEALS[5]], PLANS],
		"K4d": [{"known": [0, 2, 0]}, [DEALS[2], DEALS[4]], PLANS],
		"K4e": [{"finished": [false, true, false]}, [DEALS[2], DEALS[4]],
			[[0, 5, 0], [4, 5, 4], [0, 5, 4]]],
	}
	var card := await _open(_picture(Fixtures.state("V"), "verum"))
	var problem := ""
	for name: String in sets:
		for rival in Balance.RIVALS:
			var first := []
			for deal: Array in sets[name][1]:
				for plan: Array in sets[name][2]:
					var changes: Dictionary = sets[name][0].duplicate()
					changes.merge({"agendas": deal, "plan": plan})
					card.present(_picture(Fixtures.state("V", changes), rival))
					var got := Alone.texts(card)
					if first.is_empty():
						first = got
					if problem == "":
						problem = _differs("%s, %s with %s at %s" % [name, rival, deal, plan],
								got, first)
	card.free()
	return problem


## Other entries about the same rival are not what they were seen to do.
func test_f7_three_seasons_are_three_lines() -> String:
	var state := Fixtures.state("V", {"season": 1})
	var places := ["verum", "indago", "kem"]
	for season in [1, 2, 3]:
		state.enter(season, "rivals")
		state.change_arena("vendex", "roth", 1, "rival:vendex")
		if season == 2:
			state.change_arena("verum", "ars", 1, "motion:roads")
			state.change_regard("verum", 1, "action:court")
		state.change_arena("verum", places[season - 1], 1, "rival:verum")
	state.enter(4, "actions")
	var card := await _open(_picture(state, "verum"))
	var got := _text(card, "Seen").split("\n")
	card.free()
	return _differs("the lines", Array(got), [
		"Season 1: 1 Influence into Ordo Verum",
		"Season 2: 1 Influence into Ordo Indago",
		"Season 3: 1 Influence into the Kemish Lowlands",
	])


func test_an_investment_at_the_limit_is_seen() -> String:
	var state := Fixtures.state("V", {"kem": [0, 10, 0, 0]})
	state.change_arena("verum", "kem", 1, "rival:verum")
	var card := await _open(_picture(state, "verum"))
	var got := _text(card, "Seen")
	card.free()
	return _differs("the line", got, "Season 3: 1 Influence into the Kemish Lowlands")


## Who would scheme, who would not, and who has finished; now and after the game.
func test_the_schemer_and_the_finished() -> String:
	# The rival, whether the game is over, and then whether the scheme and the rule about
	# plans are said.
	var rows := [
		["vendex", false, true, true], ["verum", false, false, true], ["rutilis", false, false, false],
		["vendex", true, false, true], ["verum", true, false, true], ["rutilis", true, false, false],
	]
	for row: Array in rows:
		var state := Fixtures.state("V", {"finished": [false, false, true]})
		state.ending = "time_up" if row[1] else ""
		var card := await _open(_picture(state, row[0]))
		var got := Alone.texts(card)
		card.free()
		var problem := _differs("%s, over %s" % [row[0], row[1]],
				[SCHEMES in got, PLAN_RULE in got], [row[2], row[3]])
		if problem != "":
			return problem
	return ""


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var state := Fixtures.state("V", {"known": [0, 2, 0], "evidence": [0, 2, 0]})
	state.change_arena("vendex", "koinon", 1, "rival:vendex")
	var first := _picture(state, "vendex")
	var untouched := first.duplicate(true)
	var second := _picture(Fixtures.state("V", {"finished": [false, false, true]}), "rutilis")
	var fresh := await _open(second)
	var want := Alone.texts(fresh)
	fresh.free()
	var card := await _open(first)
	var once := Alone.texts(card)
	card.present(first)
	var twice := Alone.texts(card)
	card.present(second)
	var got := Alone.texts(card)
	card.free()
	if first["view"] != untouched["view"]:
		return "the picture was changed"
	var problem := _differs("the same picture again", twice, once)
	return problem if problem != "" else _differs("another picture", got, want)


## With every line and Agenda of the data, Influence everywhere and eight seasons seen.
func test_it_fits_and_scrolls_only_down() -> String:
	var scrolled := false
	for rival in Balance.RIVALS:
		for agenda: String in Balance.AGENDAS:
			for regard: int in [-3, 0, 3]:
				for season: int in [1, 2]:
					var state := _full(rival, agenda, regard, season)
					var card := await _open(_picture(state, rival))
					var problem := _unfit(card)
					var body: ScrollContainer = card.get_node("Parts/Body")
					var bar := body.get_v_scroll_bar()
					if bar.max_value > bar.page:
						scrolled = true
						body.scroll_vertical = ceili(bar.max_value)
						await Alone.frame()
						if problem == "":
							problem = _unfit(card)
						var end: float = card.get_node("Parts/Body/Lines/Seen").get_global_rect().end.y
						if problem == "" and end > body.get_global_rect().end.y + 0.5:
							problem = "the end cannot be scrolled to"
					card.free()
					if problem != "":
						return "%s with %s at %d: %s" % [rival, agenda, regard, problem]
	return "" if scrolled else "nothing was long enough to scroll"


func test_another_rival_begins_at_the_top_and_the_same_one_stays() -> String:
	var card := await _open(_picture(_full("verum", "canto_magica", 0, 1), "verum"))
	var body: ScrollContainer = card.get_node("Parts/Body")
	body.scroll_vertical = 30
	card.present(_picture(_full("verum", "canto_magica", 0, 1), "verum"))
	await Alone.frame()
	var same := body.scroll_vertical
	card.present(_picture(_full("vendex", "canto_magica", 0, 1), "vendex"))
	await Alone.frame()
	var other := body.scroll_vertical
	card.free()
	return _differs("scrolled to", [same, other], [30, 0])


func test_the_keyboard_scrolls() -> String:
	var card := await _open(_picture(_full("verum", "canto_magica", 0, 1), "verum"))
	var body: ScrollContainer = card.get_node("Parts/Body")
	body.grab_focus()
	await _press(KEY_DOWN)
	var moved := body.scroll_vertical
	card.free()
	return "" if moved > 0 else "the down key does not scroll"


func test_close_and_escape_send_close_card() -> String:
	var card := await _open(_picture(Fixtures.state("V"), "verum"))
	var problem := await Alone.unreached(card)
	var opened := _sent.duplicate()
	await Alone.click(Alone.buttons(card)[0])
	var clicked := _sent.duplicate()
	await _press(KEY_ESCAPE)
	var escaped := _sent.duplicate()
	card.hide()
	await _press(KEY_ESCAPE)
	var hidden := _sent.duplicate()
	card.free()
	if problem != "":
		return problem
	var close := ["close_card", []]
	return _differs("it sent", [opened, clicked, escaped, hidden],
			[[], [close], [close, close], [close, close]])


# --- helpers ---

## What the card needs of a picture.
func _picture(state: GameState, rival: String) -> Dictionary:
	return {
		"library": _library, "card": rival,
		"view": {
			"season": state.season, "step": state.step, "ending": state.ending,
			"rivals": state.rivals.public_part(state),
			"schemer": state.rivals.schemer() if state.ending == "" else "",
			"arenas": state.arenas.snapshot(),
			"log": state.game_log.public_entries(),
		},
	}


## The `text` and `rival_text` of each Agenda as in the file, with the one token they use
## replaced, so that the library is not asked what it should give.
func _raw_texts() -> Dictionary:
	var file := FileAccess.get_file_as_string("res://assets/data/agendas.json")
	var found := {}
	for agenda: Dictionary in JSON.parse_string(file)["agendas"]:
		found[agenda["id"]] = {}
		for field: String in ["text", "rival_text"]:
			found[agenda["id"]][field] = agenda[field].replace("{citadel}", "Citadel")
	return found


## Every rival has the same Agenda, so that each can be seen with each.
func _holding(agenda: String, changes: Dictionary) -> GameState:
	var all := changes.duplicate()
	all["agendas"] = [agenda, agenda, agenda]
	return Fixtures.state("V", all)


## A rival of whom there is as much to show as there can be.
func _full(rival: String, agenda: String, regard: int, season: int) -> GameState:
	var changes := {"season": season, "known": [2, 2, 2], "evidence": [99, 99, 99],
		"regard": [regard, regard, regard], "agendas": [agenda, agenda, agenda]}
	for arena in Balance.ARENAS:
		changes[arena] = [0, 10, 10, 10]
	var state := Fixtures.state("V", changes)
	for past in range(1, Balance.SEASONS + 1):
		state.enter(past, "rivals")
		state.change_arena(rival, "ocelots", 1, "rival:" + rival)
	state.enter(season, "actions")
	return state


func _open(picture: Dictionary) -> RivalCard:
	_sent = []
	return await Alone.open(CardScene, SIZE, picture, _sent)


func _text(card: RivalCard, line: String) -> String:
	return card.get_node("Parts/Body/Lines/" + line).text


## What is in sight under What you know.
func _known(state: GameState, rival: String) -> Array:
	var card := await _open(_picture(state, rival))
	var texts := Alone.texts(card)
	card.free()
	return texts.slice(texts.find("What you know") + 1, texts.find("What you have seen them do"))


func _unfit(card: RivalCard) -> String:
	if card.size != SIZE:
		return "the card is %s" % card.size
	var body: ScrollContainer = card.get_node("Parts/Body")
	for control: Control in Alone.in_sight(card):
		var rect := control.get_global_rect()
		var inside := card.get_global_rect()
		if body.is_ancestor_of(control):
			inside = body.get_global_rect()
			rect = Rect2(rect.position.x, inside.position.y, rect.size.x, 0)
		if not inside.grow(0.5).encloses(rect):
			return "%s is at %s, outside %s" % [control.name, rect, inside]
		if control is Label and control.get_visible_line_count() < control.get_line_count():
			return "'%s' is cut off" % control.text
	return ""


func _press(key: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = pressed
		Alone.root().push_input(event)
	await Alone.frame()


func _differs(what: String, got: Variant, want: Variant) -> String:
	return "" if got == want else "%s: expected %s, got %s" % [what, want, got]

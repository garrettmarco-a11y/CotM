extends RefCounted
## The page of an opportunity that has arrived: 4.3 and 6.5 of
## hub/specs/play-screen.md, with H3 and H10 of hub/specs/challenges.md.

const PageScene := preload("res://scenes/ui/opportunity_page.tscn")
const Alone := preload("res://tests/test_ui_agenda_page.gd")
const Wide := preload("res://tests/test_ui_wizard_panel.gd")
const Parts := preload("res://tests/test_ui_roll_panel.gd")
const Approaches := preload("res://tests/test_ui_approach_list.gd")
const Events := preload("res://tests/test_ui_event_page.gd")
const Shared := preload("res://tests/test_ui_library.gd")

var _library: Library = Library.make(Shared.shipped_data())
var _sent: Array = []


func test_the_whole_page() -> String:
	var page := await _open(_picture("alisei_ledger", {"resources": 0}))
	var got := Alone.texts(page)
	page.free()
	var want := [
		"The Second Ledger", "Where: i Alisei", _library.challenge_text("alisei_ledger"),
		"Return the ledger, and name your price", "Charisma, 50%", "Price: 1 action, 1 unused Influence",
		"If it works: +2 Resources, +2 Influence in i Alisei",
		"If it fails: -1 Resource (it can go no lower)",
		"Find what they have been hiding", "Foresight, 13%", "Price: 1 action, 1 unused Influence",
		"If it works: +4 Influence in i Alisei, +1 Resource", "If it fails: Nothing",
		"This stays on the table for 3 seasons, counting this one. Take it when you take your actions.",
		"Continue",
	]
	return "" if got == want else "expected %s, got %s" % [want, got]


## The one that was drawn is shown, and not another on the table.
func test_every_opportunity_to_read_only() -> String:
	for challenge: Dictionary in Fixtures.data().challenges:
		if challenge["kind"] != "opportunity":
			continue
		for changes: Dictionary in [{}, Parts.poorest(), Parts.fullest()]:
			var picture := _picture(challenge["id"], changes)
			var page := await _open(picture)
			var texts := Alone.texts(page)
			var problem := "" if texts[0] == challenge["title"] else "the title is '%s'" % texts[0]
			for place: int in challenge["approaches"].size():
				var row: Control = Approaches._rows(
						page.get_node("Parts/Body/Lines/Approaches"))[place]
				if changes.is_empty() and problem == "":
					problem = Approaches.before(row, challenge, place, _state(challenge["id"]), _library)
			if problem == "" and texts.any(func(text: String) -> bool:
					return text.begins_with("You can do this")):
				problem = "it says that it cannot be done now"
			if problem == "":
				problem = Events.misfit(page)
			if problem == "" and Alone.buttons(page).size() != 1:
				problem = "there are %d buttons" % Alone.buttons(page).size()
			if problem == "":
				problem = await Parts.unreached(page)
			page.free()
			if problem != "":
				return "%s with %s: %s" % [challenge["id"], changes, problem]
	return ""


func test_seasons_left_and_the_way_forward() -> String:
	for row: Array in [[1, true, "1 season,", "See how it ends"], [2, false, "2 seasons,", "Continue"]]:
		var picture := _picture("alisei_ledger")
		picture["table"][-1]["seasons_left"] = row[0]
		picture["ends_next"] = row[1]
		var page := await _open(picture)
		var stays: String = page.get_node("Parts/Body/Lines/Stays").text
		var way: Button = page.get_node("Parts/Foot/Continue")
		var right: bool = row[2] in stays and way.text == row[3] and way.is_in_group("forward")
		await Alone.click(way)
		page.free()
		if not right or _sent != [["next_page", []]]:
			return "%s: '%s', sent %s" % [row, stays, _sent]
	return ""


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var first := _picture("ithgar_restrictions", Parts.poorest())
	var second := _picture("alisei_ledger")
	var fresh := await _open(second)
	var want := Alone.texts(fresh)
	fresh.free()
	var page := await _open(first)
	var once := Alone.texts(page)
	page.present(first)
	var twice := Alone.texts(page)
	page.present(second)
	var got := Alone.texts(page)
	page.free()
	if once != twice:
		return "the same picture gave %s, then %s" % [once, twice]
	return "" if got == want else "expected %s, got %s" % [want, got]


func _state(id: String, changes: Dictionary = {}) -> GameState:
	var other := "koinon_price" if id != "koinon_price" else "legions_unpaid"
	return Fixtures.state("K", {"table": [other, id], "step": "delegate"}.merged(changes))


func _picture(id: String, changes: Dictionary = {}) -> Dictionary:
	return {
		"page": "opportunity", "library": _library, "ends_next": false,
		"table": Challenges.table(_state(id, changes)),
		"page_entries": [{"kind": "challenge_drawn", "season": 2, "step": "diplomacy",
				"who": "player", "why": "challenge:" + id, "challenge": id}],
	}


func _open(picture: Dictionary) -> OpportunityPage:
	_sent = []
	return await Alone.open(PageScene, Events.SIZE, picture, _sent)

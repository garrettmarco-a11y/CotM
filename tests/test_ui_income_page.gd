extends RefCounted
## The page on which a season begins, alone: sections 4.3, 6.2, 8.1 and 12.1 of
## hub/specs/play-screen.md.

const Shared := preload("res://tests/test_ui_library.gd")
const Alone := preload("res://tests/test_ui_agenda_page.gd")
const Reading := preload("res://tests/test_ui_rivals_page.gd")
const PageScene := preload("res://scenes/ui/income_page.tscn")

const NO_MOTION := "There is no motion this season. It is about you."
const COUNCIL := "To the Council"

var _library: Library = Library.make(Shared.shipped_data())
var _sent: Array = []


## Every Stance, with a place led, busy Apprenti and a lasting gain that no longer fits.
func test_each_stance_and_a_gain_lost_at_the_limit() -> String:
	var rows := {
		"respite": ["Actions left 0 to 2 (+2): Respite.", "Unused Influence 0 to 2 (+2): Respite.",
			"Æther 8 to 10 (+2): Respite.", "Allies 1 to 2 (+1): Respite.",
			"Scrutiny 2 to 1 (-1): Respite."],
		"studious": ["Actions left 0 to 3 (+3): Studious.", "Unused Influence 0 to 2 (+2): Studious.",
			"Æther 8 to 10 (+2 of +3): Studious."],
		"guarded": ["Actions left 0 to 3 (+3): Guarded.", "Unused Influence 0 to 3 (+3): Guarded.",
			"Æther 8 to 9 (+1): Guarded."],
		"wary": ["Actions left 0 to 3 (+3): Wary.", "Unused Influence 0 to 3 (+3): Wary.",
			"Æther 8 to 9 (+1): Wary."],
		"aggressive": ["Actions left 0 to 4 (+4): Aggressive.",
			"Unused Influence 0 to 2 (+2): Aggressive.", "Æther 8 to 9 (+1): Aggressive."],
	}
	if rows.keys() != Balance.STANCES.keys():
		return "the Stances are %s" % [Balance.STANCES.keys()]
	for stance: String in rows:
		var state := _income({
			"season": 3, "stance": stance, "gift": "allies" if stance == "respite" else "",
			"aether": 8, "apprenti": 2, "busy": 1, "aether_income": 1, "kem": [3, 0, 0, 0],
		})
		var full: bool = state.game_log.public_entries()[-1]["amount"] == 0
		var want: Array = ["Your Stance is %s." % stance.capitalize(),
			"Busy Apprenti 1 to 0 (-1): they are back."]
		want.append_array(rows[stance])
		want.append("Resources 2 to 3 (+1): you lead the Kemish Lowlands.")
		want.append("Æther stays 10 (0 of +1): a lasting gain." if full
				else "Æther 9 to 10 (+1): a lasting gain.")
		var problem := await _shows(_picture(state), ["Season 3 begins", "\n".join(want), COUNCIL])
		if problem != "":
			return "%s: %s" % [stance, problem]
	return ""


## The page finds its lines by their place in the whole log.
func test_what_came_before_in_the_log_is_not_told() -> String:
	var state := Fixtures.state("F", {"season": 2, "influence": 2})
	state.change_background("aether", 2, "action:gather")
	var from := _begin(state)
	return await _shows(_picture(state, from), ["Season 2 begins", "\n".join([
		"Your Stance is Wary.",
		"Actions left 0 to 3 (+3): Wary.",
		"Unused Influence 2 to 3 (+1): Wary.",
		"Æther 5 to 6 (+1): Wary.",
	]), COUNCIL])


func test_a_tribunal_comes_next() -> String:
	var state := _income({"season": 4, "scrutiny": 5})
	state.enter(4, "council")
	Tribunal.begin(state)
	var page := await _open(_picture(state))
	var got := Alone.texts(page)
	page.free()
	if got.size() != 4 or got[2] != NO_MOTION or got[3] != COUNCIL:
		return "it says %s" % [got]
	return "the tribunal itself is told" if str(got).contains("expelled") else ""


func test_without_entries_and_with_the_ending_next() -> String:
	var picture := _picture(_income({"season": 3}))
	picture["page_entries"] = []
	picture["ends_next"] = true
	return await _shows(picture, ["Season 3 begins", "Your Stance is Wary.", "See how it ends"])


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var first := _income({"season": 4, "scrutiny": 5, "stance": "respite", "gift": "resources"})
	first.enter(4, "council")
	Tribunal.begin(first)
	return await Reading.presents_anew(PageScene, _picture(first),
			_picture(_income({"season": 5, "stance": "studious"})))


## Everything that Income can change at once, and all of it lost at a limit.
func test_the_longest_page_fits() -> String:
	var led := [10, 0, 0, 0]
	var state := _income({
		"season": 8, "stance": "respite", "gift": "resources", "aether": 10, "resources": 10,
		"apprenti": 10, "busy": 10, "aether_income": 10, "scrutiny": 6, "kem": led, "roth": led,
		"ithgar": led, "koinon": led, "ocelots": led, "alisei": led,
	})
	state.scrutiny.sitting = true
	var page := await _open(_picture(state))
	var problem := Reading.misfit(page)
	var body: RichTextLabel = page.get_node("Parts/Body")
	if problem == "" and body.get_content_height() > body.size.y:
		problem = "%d of text in %f" % [body.get_content_height(), body.size.y]
	page.free()
	return problem


func test_continue_is_reached_and_sends_next_page_once() -> String:
	return await Reading.goes_on(PageScene, _picture(_income({"season": 3})))


# --- helpers ---

## Fixture F with the changes, after the season has begun as the rules begin it.
func _income(changes: Dictionary) -> GameState:
	var state := Fixtures.state("F", changes)
	_begin(state)
	return state


## Gives the place of the first entry.
func _begin(state: GameState) -> int:
	var from := state.game_log.public_count()
	state.game_log.add("stance", "player", "stance:" + state.stance, {"stance": state.stance})
	Income.run(state)
	return from


func _picture(state: GameState, from: int = 0) -> Dictionary:
	return Reading.picture(_library, state, "income", state.season, from)


func _open(picture: Dictionary) -> IncomePage:
	_sent = []
	return await Alone.open(PageScene, Reading.SIZE, picture, _sent)


func _shows(picture: Dictionary, want: Array) -> String:
	var page := await _open(picture)
	var got := Alone.texts(page)
	page.free()
	return "" if got == want else "expected %s, got %s" % [want, got]

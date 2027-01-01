extends RefCounted
## The Delegate page alone: sections 3.3 (B6), 4.3, 6.6, 6.10 (E9) and 12.1 of
## hub/specs/play-screen.md, with S4c to S4e of hub/specs/season-and-stances.md.

const Shared := preload("res://tests/test_ui_library.gd")
const Alone := preload("res://tests/test_ui_agenda_page.gd")
const PageScene := preload("res://scenes/ui/delegate_page.tscn")
## The centre of the screen under the table.
const SIZE := Vector2(660, 492)
const LEAD := "One free Apprenti can earn you something this season. It costs no action."
const NOTE := "They are busy until next season, and cannot boost a roll."
const BUSY := "All your Apprenti are busy until next season."
const NONE := "You have no Apprenti."
const FULL := "You have 10 %s, and can have no more."
## Changes to fixture F, then what the two options show.
const ROWS := [
	[{}, ["+1 Æther, 3 to 4", "+1 Resource, 2 to 3"]],
	[{"apprenti": 2, "busy": 2}, ["+1 Æther, 3 to 4", BUSY, "+1 Resource, 2 to 3", BUSY]],
	[{"apprenti": 0}, ["+1 Æther, 3 to 4", NONE, "+1 Resource, 2 to 3", NONE]],
	[{"aether": 10}, ["+1 Æther", FULL % "Æther", "+1 Resource, 2 to 3"]],
	[{"resources": 10}, ["+1 Æther, 3 to 4", "+1 Resource", FULL % "Resources"]],
	[{"aether": 10, "resources": 10},
			["+1 Æther", FULL % "Æther", "+1 Resource", FULL % "Resources"]],
	[{"aether": 9, "resources": 9}, ["+1 Æther, 9 to 10", "+1 Resource, 9 to 10"]],
	[{"aether": 10, "resources": 10, "apprenti": 2, "busy": 2},
			["+1 Æther", BUSY, "+1 Resource", BUSY]],
]

var _library: Library = Library.make(Shared.shipped_data())
var _sent: Array = []


## E9, B6 and A2. Every button is clicked. Only the enabled ones send, and Skip always does.
func test_e9_each_state_shows_its_reasons_and_can_be_skipped() -> String:
	for row: Array in ROWS:
		var state := _state(row[0])
		var before := state.snapshot()
		var page := await _open(_picture(state))
		var want: Array = ["Delegate", LEAD] + row[1] + [NOTE, "Skip"]
		var got := Alone.texts(page)
		var problem := "" if got == want else "expected %s, got %s" % [want, got]
		if problem == "":
			problem = Alone.outside(page, SIZE)
		if problem == "":
			problem = await Alone.unreached(page)
		var due := []
		for entry in Delegate.entries(state):
			if entry["available"]:
				due.append(["delegate", [entry["choice"]]])
		due.append(["skip_delegate", []])
		for button: Button in Alone.buttons(page):
			await Alone.click(button)
		page.free()
		if problem == "" and _sent != due:
			problem = "expected to send %s, sent %s" % [due, _sent]
		if problem == "" and state.snapshot() != before:
			problem = "the state has changed"
		if problem != "":
			return "%s: %s" % [row[0], problem]
	return ""


func test_only_skip_is_a_way_forward() -> String:
	var page := await _open(_picture(_state({"apprenti": 0})))
	var forward := Alone.buttons(page).filter(
			func(button: Button) -> bool: return button.is_in_group("forward"))
	var right: bool = forward.size() == 1 and forward[0].text == "Skip" and not forward[0].disabled
	page.free()
	return "" if right else "the ways forward are not Skip alone"


func test_presenting_again_leaves_nothing_of_the_first() -> String:
	var problem := ""
	for first: Array in ROWS:
		var page := await _open(_picture(_state(first[0])))
		var once := Alone.texts(page)
		page.present(_picture(_state(first[0])))
		if Alone.texts(page) != once:
			problem = "the same picture gave %s, then %s" % [once, Alone.texts(page)]
		for second: Array in ROWS:
			page.present(_picture(_state(second[0])))
			var want: Array = ["Delegate", LEAD] + second[1] + [NOTE, "Skip"]
			if Alone.texts(page) != want:
				problem = "%s after %s gave %s" % [second[0], first[0], Alone.texts(page)]
		page.free()
	return problem


func _state(changes: Dictionary) -> GameState:
	return Fixtures.state("F", changes.merged({"step": "delegate"}))


func _picture(state: GameState) -> Dictionary:
	return {"page": "delegate", "library": _library, "delegate": Delegate.entries(state)}


func _open(picture: Dictionary) -> DelegatePage:
	_sent = []
	return await Alone.open(PageScene, SIZE, picture, _sent)

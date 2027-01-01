extends RefCounted
## Which pages follow a command: C1 to C4 of hub/specs/play-screen.md, with entries
## and views made by hand. "Before" in a log is what an earlier command wrote.


# --- C1, the first table ---

func test_c1_each_entry_brings_its_pages() -> String:
	# What was added, the view, the pages.
	var rows := [
		[[_done(3, "diplomacy")], _view(3, "delegate"), ["event_result", "delegate"]],
		[[_vote(3, "council", "archive")], _view(3, "diplomacy"), ["council_result", "event"]],
		[[_vote(3, "council", "censure")], _view(3, "diplomacy"), ["council_result", "event"]],
		[[_verdict(3, false)], _view(3, "diplomacy"), ["tribunal_result", "event"]],
		[[_drawn(3)], _view(3, "delegate"), ["opportunity", "delegate"]],
		[[_stance(1)], _view(1, "council"), ["income", "council"]],
		[[_stance(2)], _view(2, "council"), ["rivals", "income", "council"]],
		[[_stance(8)], _view(8, "council"), ["rivals", "income", "council"]],
		[[_completed(3)], _view(3, "actions"), ["action_result", "actions"]],
		[[_ending(3, "actions", "agenda_completed")], _over(3, "actions", "agenda_completed"),
				["ending"]],
		[[_ending(3, "council", "expelled")], _over(3, "council", "expelled"), ["ending"]],
		[[_ending(8, "rivals", "time_up_rival")], _over(8, "rivals", "time_up_rival"),
				["rivals", "ending"]],
		[[_ending(8, "rivals", "time_up_seated")], _over(8, "rivals", "time_up_seated"),
				["rivals", "ending"]],
	]
	for row: Array in rows:
		var problem := _differs(row[0], row[1], row[2])
		if problem != "":
			return problem
	return ""


func test_entries_that_bring_no_page() -> String:
	for entry: Dictionary in [
		_change(3, "actions", "aether"),
		_entry("roll", 3, "actions"),
		_entry("motion", 3, "council"),
		_entry("sway", 3, "council"),
		_entry("tribunal", 3, "council"),
		_entry("challenge_declined", 3, "diplomacy", {"challenge": "x"}),
		_entry("challenge_lost", 3, "rivals", {"challenge": "x"}),
		_entry("agenda_finished", 3, "rivals"),
		_entry("learned", 3, "actions"),
		_vote(3, "actions", "grand_councilor"),
		_done(3, "actions"),
	]:
		var problem := _differs([entry], _view(3, "actions"), ["actions"])
		if problem != "":
			return problem
	return ""


func test_an_event_that_waits_is_no_opportunity() -> String:
	var view := _view(3, "diplomacy")
	view["challenges"]["event"] = "x"
	return _differs([_vote(3, "council", "archive"), _drawn(3)], view, ["council_result", "event"])


# --- C1, the second table ---

func test_c1_each_step_has_its_choice_page() -> String:
	var sitting := _view(4, "council")
	sitting["scrutiny"]["sitting"] = true
	# The view, the page.
	var rows := [
		[_setup("choose_origin"), "title"],
		[_setup("scene"), "scene"],
		[_setup("after"), "scene"],
		[_setup("choose_order"), "order"],
		[_setup("done"), "agenda"],
		[_view(4, "council"), "council"],
		[sitting, "tribunal"],
		[_view(4, "diplomacy"), "event"],
		[_view(4, "delegate"), "delegate"],
		[_view(4, "actions"), "actions"],
		[_view(4, "stance"), "stance"],
	]
	for row: Array in rows:
		var view: Dictionary = row[0]
		var want := [{
			"page": row[1], "page_season": view["season"], "page_entries": [], "ends_next": false,
		}]
		var got := Pages.after([], 0, view)
		if got != want:
			return "expected %s, got %s" % [want, got]
	return ""


func test_c1_no_choice_page_when_the_game_is_over() -> String:
	return _differs([], _over(8, "rivals", "time_up_seated"), [])


# --- C2 to C4 ---

func test_c2_a_vote_then_an_opportunity() -> String:
	var vote := _vote(3, "council", "archive")
	var gain := _change(3, "council", "aether")
	var drawn := _drawn(3)
	return _tells([vote, gain, drawn], _view(3, "delegate"), [
		["council_result", 3, [vote, gain], false],
		["opportunity", 3, [drawn], false],
		["delegate", 3, [], false],
	])


func test_c3_a_stance_with_nothing_seen_of_the_rivals() -> String:
	var stance := _stance(3)
	var gain := _change(3, "income", "aether")
	var motion := _entry("motion", 3, "council")
	var problem := _tells([stance, gain, motion], _view(3, "council"), [
		["rivals", 2, [], false],
		["income", 3, [stance, gain], false],
		["council", 3, [], false],
	])
	if problem != "":
		return problem
	var view := _view(3, "council")
	view["scrutiny"]["sitting"] = true
	return _differs([stance, gain, _entry("tribunal", 3, "council")], view,
			["rivals", "income", "tribunal"])


func test_rivals_has_what_was_seen_of_them() -> String:
	var seen := _change(2, "rivals", "influence")
	var lost := _change(2, "rivals", "influence")
	var stance := _stance(3)
	return _tells([seen, lost, stance], _view(3, "council"), [
		["rivals", 2, [seen, lost], false],
		["income", 3, [stance], false],
		["council", 3, [], false],
	])


func test_c4_both_endings_when_time_runs_out() -> String:
	for id: String in ["time_up_seated", "time_up_rival"]:
		var ended := _change(8, "actions", "actions")
		var seen := _change(8, "rivals", "influence")
		var ending := _ending(8, "rivals", id)
		var problem := _tells([ended, seen, ending], _over(8, "rivals", id), [
			["rivals", 8, [seen, ending], true],
			["ending", 8, [ending], false],
		])
		if problem != "":
			return problem
	return ""


# --- the other endings ---

func test_expelled() -> String:
	var verdict := _verdict(5, true)
	var ending := _ending(5, "council", "expelled")
	return _tells([verdict, ending], _over(5, "council", "expelled"), [
		["tribunal_result", 5, [verdict, ending], true],
		["ending", 5, [ending], false],
	])


func test_agenda_completed_by_roll_and_by_vote() -> String:
	for how: Dictionary in [
		_entry("roll", 6, "actions"), _vote(6, "actions", "grand_councilor"),
	]:
		var spent := _change(6, "actions", "actions")
		var completed := _completed(6)
		var ending := _ending(6, "actions", "agenda_completed")
		var problem := _tells([spent, how, completed, ending],
				_over(6, "actions", "agenda_completed"), [
			["action_result", 6, [spent, how, completed, ending], true],
			["ending", 6, [ending], false],
		])
		if problem != "":
			return problem
	return ""


# --- what is given stays as it is ---

func test_nothing_given_is_changed() -> String:
	var entries := [_change(2, "rivals", "influence"), _stance(3), _drawn(3)]
	var view := _view(3, "delegate")
	var entries_before := entries.duplicate(true)
	var view_before := view.duplicate(true)
	var pages := Pages.after(entries, 0, view)
	if entries != entries_before or view != view_before:
		return "after() changed what it was given"
	for page in pages:
		for entry: Dictionary in page["page_entries"]:
			entry["kind"] = "changed"
		page["page_entries"].clear()
	return "" if entries == entries_before else "a page shares its entries with the log"


# --- helpers ---

func _differs(added: Array, view: Dictionary, names: Array) -> String:
	var got := _after(added, view).map(func(page: Dictionary) -> String: return page["page"])
	return "" if got == names else "after %s: expected %s, got %s" % [added, names, got]


## `want` has a row for each page: its name, season, entries and whether the ending is next.
func _tells(added: Array, view: Dictionary, want: Array) -> String:
	var pages := want.map(func(row: Array) -> Dictionary: return {
		"page": row[0], "page_season": row[1], "page_entries": row[2], "ends_next": row[3],
	})
	var got := _after(added, view)
	return "" if got == pages else "expected %s, got %s" % [pages, got]


## Behind entries of an earlier command, which would bring pages of their own and have
## the season and step of the added ones.
func _after(added: Array, view: Dictionary) -> Array[Dictionary]:
	var before := [_stance(1), _stance(2), _vote(3, "council", "before"), _done(3, "diplomacy")]
	for entry: Dictionary in added:
		before.append(_change(entry["season"], entry["step"], "before"))
	return Pages.after(before + added, before.size(), view)


func _view(season: int, step: String) -> Dictionary:
	return {
		"season": season, "step": step, "ending": "",
		"setup": {"step": "done", "origin": "x", "scene": 2},
		"agenda": {"offered": ["canto_magica", "imperium"], "id": "imperium", "steps": 0,
				"completed": false},
		"scrutiny": {"value": 2, "survived": 0, "sitting": false},
		"challenges": {"drawn": [], "event": "", "table": [], "aether_income": 0},
	}


func _setup(origin_step: String) -> Dictionary:
	var view := _view(0, "setup")
	view["setup"]["step"] = origin_step
	view["agenda"]["id"] = ""
	return view


func _over(season: int, step: String, ending: String) -> Dictionary:
	var view := _view(season, step)
	view["ending"] = ending
	return view


func _entry(kind: String, season: int, step: String, extra: Dictionary = {}) -> Dictionary:
	var entry := {"kind": kind, "season": season, "step": step, "who": "player", "why": "x"}
	entry.merge(extra)
	return entry


func _change(season: int, step: String, what: String) -> Dictionary:
	return _entry("change", season, step, {"what": what, "before": 1, "after": 2})


func _done(season: int, step: String) -> Dictionary:
	return _entry("challenge_done", season, step,
			{"challenge": "x", "approach": 0, "success": true})


func _drawn(season: int) -> Dictionary:
	return _entry("challenge_drawn", season, "diplomacy", {"challenge": "x"})


func _vote(season: int, step: String, motion: String) -> Dictionary:
	return _entry("vote", season, step, {"motion": motion, "passes": true})


func _verdict(season: int, expelled: bool) -> Dictionary:
	return _entry("verdict", season, "council", {"expelled": expelled})


func _stance(season: int) -> Dictionary:
	return _entry("stance", season, "income", {"stance": "wary"})


func _completed(season: int) -> Dictionary:
	return _entry("agenda_completed", season, "actions", {"agenda": "imperium", "region": "kem"})


func _ending(season: int, step: String, ending: String) -> Dictionary:
	return _entry("ending", season, step, {"ending": ending})

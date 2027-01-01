extends RefCounted
## An ordinary meeting of the Council: C1 to C11, D3d and W1 to W10 of
## hub/specs/council-and-motions.md, and R5c of arenas-and-influence.md.
##
## C1d waits for Season and C3n belongs to tribunals. C7a to C7o are in test_votes.gd.

const OK := {"ok": true, "reason": ""}
const RIVALS: Array[String] = ["verum", "vendex", "rutilis"]
const ORDERS: Array[String] = ["indago", "verum", "ars", "vendex", "aedilis", "rutilis"]
const SIDES: Array[String] = ["for", "against", "abstain"]
const AGENDAS: Array[String] = ["canto_magica", "forbidden_arts", "imperium", "grand_councilor"]

## The motions in the order of the file, with the leans of C3.
const LEANS := {
	"envoys": [0, -1, 1],
	"levy": [-1, 1, 1],
	"inquiry": [0, 1, 0],
	"archive": [1, -1, 0],
	"roads": [-1, 0, 1],
	"apprentices": [1, 0, -1],
	"vault": [1, -1, 0],
	"honour": [0, 0, 0],
}

## C7q. Votes for and against, for each way the player can vote, in the order of SIDES.
const COUNTS := {
	"envoys": [[2, 1], [1, 2], [1, 1]],
	"levy": [[3, 1], [2, 2], [2, 1]],
	"inquiry": [[2, 0], [1, 1], [1, 0]],
	"archive": [[2, 1], [1, 2], [1, 1]],
	"roads": [[2, 1], [1, 2], [1, 1]],
	"apprentices": [[2, 1], [1, 2], [1, 1]],
	"vault": [[2, 1], [1, 2], [1, 1]],
	"honour": [[1, 0], [0, 1], [0, 0]],
}


# --- C1 ---

func test_c1a_the_draw() -> String:
	var state := Fixtures.state("C", {"seed": 1})
	var second := RandomNumberGenerator.new()
	second.seed = 1
	Council.begin(state)
	var place := second.randi_range(0, 7)
	return _compare([
		["motion", state.council.motion, LEANS.keys()[place]],
		["drawn", state.council.drawn, [LEANS.keys()[place]]],
		["generator", state.rng.state, second.state],
		["step over", state.step_over, false],
	])


func test_c1b_eight_meetings_without_repeats() -> String:
	for seed_value in range(1, 21):
		var state := Fixtures.state("C", {"season": 1, "seed": seed_value})
		var second := RandomNumberGenerator.new()
		second.seed = seed_value
		var left := LEANS.keys()
		for meeting in 8:
			state.scrutiny.value = 0
			state.enter(meeting + 1, "council")
			Council.begin(state)
			var expected: String = left.pop_at(second.randi_range(0, 7 - meeting))
			var problem := _compare([
				["motion", state.council.motion, expected],
				["generator", state.rng.state, second.state],
				["vote", Council.vote(state, "abstain"), OK],
			])
			if problem != "":
				return "seed %d, meeting %d: %s" % [seed_value, meeting + 1, problem]
		if state.council.drawn.size() != 8 or not left.is_empty():
			return "seed %d: drawn %s" % [seed_value, state.council.drawn]
	return ""


func test_c1c_censure_uses_the_motion_up() -> String:
	var state := _opened("archive", {"evidence": [0, 2, 0]})
	var drawn := state.council.drawn.duplicate()
	var generator := state.rng.state
	return _compare([
		["Censure", Council.bring_censure(state, "vendex"), OK],
		["motion", [state.council.motion, state.council.target], ["censure", "vendex"]],
		["archive is drawn", "archive" in state.council.drawn, true],
		["drawn", state.council.drawn, drawn],
		["generator", state.rng.state, generator],
	])


# --- C2 ---

func test_c2a_and_c2c_one_vote() -> String:
	var state := _opened("archive")
	return _first([
		_compare([
			["C2a", Council.vote(state, "for"), OK],
			["C2a at diplomacy", Fixtures.at(state, "diplomacy"), true],
			["C2a no meeting is open", Council.meeting(state), {}],
		]),
		_refused(state, Council.vote.bind("for"), "wrong_step"),
	])


func test_c2b_censure_comes_before_swaying() -> String:
	var state := _opened("archive", {"evidence": [0, 2, 0]})
	return _first([
		_compare([["sway", Council.sway(state, "vendex", "for"), OK]]),
		_refused(state, Council.bring_censure.bind("vendex"), "already_swayed"),
		_compare([
			["Prestige", state.wizard.prestige, 2],
			["Evidence", _of_rivals(state, "evidence"), [0, 2, 0]],
			["motion", state.council.motion, "archive"],
		]),
	])


func test_c2d_unknown() -> String:
	var state := _opened("archive")
	return _first([
		_refused(state, Council.vote.bind("maybe"), "unknown"),
		_refused(state, Council.sway.bind("indago", "for"), "unknown"),
		_refused(state, Council.sway.bind("verum", "abstain"), "unknown"),
		_refused(state, Council.bring_censure.bind("ars"), "unknown"),
	])


func test_c2e_tribunal() -> String:
	var state := Fixtures.state("C", {"scrutiny": 5, "sitting": true, "evidence": [0, 2, 0]})
	return _first([
		_refused(state, Council.bring_censure.bind("vendex"), "tribunal"),
		_refused(state, Council.vote.bind("for"), "tribunal"),
		_refused(state, Council.sway.bind("vendex", "against"), "tribunal"),
		_refused(state, Council.vote.bind("maybe"), "unknown"),
		_compare([["meeting", Council.meeting(state), {}]]),
	])


## The general reasons come first, whatever else is true.
func test_refused_outside_the_meeting() -> String:
	var over := _opened("archive")
	over.ending = "expelled"
	var elsewhere := Fixtures.state("C", {"step": "actions", "evidence": [0, 2, 0]})
	var not_begun := Fixtures.state("C", {"evidence": [0, 2, 0]})
	var problems := []
	for row: Array in [
		[over, "game_over"], [elsewhere, "wrong_step"], [not_begun, "wrong_step"],
	]:
		problems.append(_refused(row[0], Council.vote.bind("for"), row[1]))
		problems.append(_refused(row[0], Council.sway.bind("vendex", "for"), row[1]))
		problems.append(_refused(row[0], Council.bring_censure.bind("vendex"), row[1]))
	problems.append(_refused(over, Council.vote.bind("maybe"), "game_over"))
	problems.append(_refused(elsewhere, Council.sway.bind("nobody", "for"), "wrong_step"))
	problems.append(_compare([
		["meeting elsewhere", Council.meeting(elsewhere), {}],
		["meeting not begun", Council.meeting(not_begun), {}],
	]))
	return _first(problems)


## Where several reasons are true, the first in the tables of C5 and C8 is given.
func test_order_of_the_reasons() -> String:
	var brought := _opened("archive", {"evidence": [0, 2, 0], "finished": [true, false, false]})
	Council.bring_censure(brought, "vendex")
	Council.sway(brought, "rutilis", "against")
	Council.sway(brought, "rutilis", "against")
	brought.influence = 0
	var swayed := _opened("archive", {"finished": [true, false, false], "prestige": 0})
	Council.sway(swayed, "vendex", "for")
	Council.sway(swayed, "vendex", "for")
	swayed.influence = 0
	var poor := _opened("archive", {"influence": 0, "prestige": 0, "finished": [true, false, false]})
	return _first([
		_refused(brought, Council.bring_censure.bind("verum"), "already_brought"),
		_refused(brought, Council.sway.bind("vendex", "against"), "is_target"),
		_refused(brought, Council.sway.bind("verum", "for"), "no_sways_left"),
		_refused(swayed, Council.bring_censure.bind("verum"), "already_swayed"),
		_refused(swayed, Council.sway.bind("verum", "for"), "no_sways_left"),
		_refused(poor, Council.bring_censure.bind("verum"), "finished"),
		_refused(poor, Council.bring_censure.bind("vendex"), "no_evidence"),
		_refused(poor, Council.sway.bind("verum", "for"), "no_influence"),
	])


# --- C3 ---

func test_c3a_leans_of_each_motion() -> String:
	var rows := []
	for motion: String in LEANS:
		rows.append(["C3a " + motion, _leans(_opened(motion)), LEANS[motion]])
	return _compare(rows)


func test_c3b_to_c3f_having_voted_together() -> String:
	var rows := []
	for row: Array in [
		["C3b", "honour", RIVALS, [1, -1, 0], [1, 0, 0]],
		["C3c", "honour", RIVALS, [3, 1, 0], [1, 1, 0]],
		["C3d", "archive", ["verum"], [1, -1, 0], [2, -1, 0]],
		["C3e", "levy", ["verum"], [1, -1, 0], [0, 1, 1]],
		["C3f", "archive", ["verum"], [0, -1, 0], [1, -1, 0]],
	]:
		var state := _opened(row[1], {"voted_with": row[2], "regard": row[3]})
		rows.append([row[0], _leans(state), row[4]])
	return _compare(rows)


func test_c3g_to_c3l_who_is_remembered() -> String:
	var rows := []
	for row: Array in [
		["C3g", "archive", [], "for", ["verum"]],
		["C3h", "archive", [], "against", ["vendex"]],
		["C3i", "archive", [], "abstain", []],
		["C3j", "honour", [], "abstain", []],
		["C3k", "archive", [["rutilis", "for"]], "for", ["verum", "rutilis"]],
		["C3l", "archive", [["vendex"]], "for", ["verum", "rutilis"]],
	]:
		# Somebody is remembered from before, and must be forgotten.
		var state := _opened(row[1], {"evidence": [0, 2, 0], "voted_with": ["rutilis"]})
		rows.append([row[0] + " commands", _play(state, row[2] + [row[3]]), ""])
		rows.append([row[0], state.council.voted_with, row[4]])
	return _compare(rows)


func test_c3m_only_the_last_meeting_counts() -> String:
	var state := _opened("archive")
	Council.vote(state, "for")
	_open_next(state, "honour")
	var second := _leans(state)
	Council.vote(state, "against")
	_open_next(state, "inquiry")
	return _compare([
		["second meeting", second, [1, 0, 0]],
		["third meeting", _leans(state), [0, 1, 0]],
	])


# --- C4 ---

func test_c4_from_a_lean_to_a_side() -> String:
	var rows := []
	for row: Array in [
		[-3, "against"], [-1, "against"], [0, "abstain"], [1, "for"], [4, "for"],
	]:
		var state := _opened("honour")
		state.council.sways["verum"] = row[0]
		var meeting := Council.meeting(state)
		rows.append(["lean", meeting["leans"][0]["lean"], row[0]])
		rows.append(["side at %d" % row[0], _order(meeting, "verum")["side"], row[1]])
	return _compare(rows)


# --- C5 ---

func test_c5a_to_c5d_sway_vendex() -> String:
	var state := _opened("archive")
	var poor := _opened("archive", {"influence": 1})
	return _first([
		_compare([
			["C5a", Council.sway(state, "vendex", "for"), OK],
			["C5a leans", _leans(state), [1, 0, 0]],
			["C5a side", _order(Council.meeting(state), "vendex")["side"], "abstain"],
			["C5a Influence", state.influence, 2],
			["C5a left", Council.meeting(state)["sways_left"], 1],
			["C5b", Council.sway(state, "vendex", "for"), OK],
			["C5b leans", _leans(state), [1, 1, 0]],
			["C5b side", _order(Council.meeting(state), "vendex")["side"], "for"],
			["C5b Influence", state.influence, 1],
		]),
		_refused(state, Council.sway.bind("rutilis", "for"), "no_sways_left"),
		_compare([
			["C5c Influence", state.influence, 1],
			["C5d", Council.sway(poor, "vendex", "for"), OK],
		]),
		_refused(poor, Council.sway.bind("vendex", "for"), "no_influence"),
		_compare([["C5d leans", _leans(poor), [1, 0, 0]]]),
	])


func test_c5e_already_convinced() -> String:
	var state := _opened("archive")
	return _first([
		_refused(state, Council.sway.bind("verum", "for"), "no_effect"),
		_refused(state, Council.sway.bind("vendex", "against"), "no_effect"),
		_compare([["Influence", state.influence, 3]]),
	])


func test_c5f_a_strong_lean() -> String:
	var state := _opened("archive", {"voted_with": ["verum"]})
	var seen := []
	for i in 3:
		seen.append([_leans(state)[0], _order(Council.meeting(state), "verum")["side"]])
		if i < 2:
			Council.sway(state, "verum", "against")
	return _compare([["verum", seen, [[2, "for"], [1, "for"], [0, "abstain"]]]])


func test_c5g_there_and_back() -> String:
	var state := _opened("archive")
	var seen := [_leans(state)[2]]
	for side: String in ["for", "against"]:
		Council.sway(state, "rutilis", side)
		seen.append(_leans(state)[2])
	return _compare([
		["rutilis", seen, [0, 1, 0]],
		["Influence", state.influence, 1],
		["left", Council.meeting(state)["sways_left"], 0],
	])


func test_c5h_the_target_cannot_be_swayed() -> String:
	var state := _opened("archive", {"evidence": [0, 2, 0]})
	Council.bring_censure(state, "vendex")
	return _first([
		_refused(state, Council.sway.bind("vendex", "for"), "is_target"),
		_compare([["another", Council.sway(state, "verum", "against"), OK]]),
	])


func test_c5i_sways_are_for_one_meeting() -> String:
	var state := _opened("archive")
	Council.sway(state, "vendex", "for")
	Council.sway(state, "vendex", "for")
	Council.vote(state, "abstain")
	_open_next(state, "vault")
	state.influence = 3
	return _compare([
		["leans", _leans(state), [1, -1, 0]],
		["left", Council.meeting(state)["sways_left"], 2],
	])


## Regard and Influence in arenas stay as they were.
func test_a_sway_costs_influence_and_nothing_else() -> String:
	var state := _opened("archive")
	var expected := _numbers(state)
	expected["player influence"] = 2
	Council.sway(state, "vendex", "for")
	return _compare([["numbers", _numbers(state), expected]])


# --- C6 ---

func test_c6_abstaining() -> String:
	var state := _opened("honour")
	var before := _numbers(state)
	return _compare([
		["answer", Council.vote(state, "abstain"), OK],
		["count", _count(state), [0, 0, false]],
		["Regard", _of_rivals(state, "regard"), [1, -1, 0]],
		["numbers", _numbers(state), before],
	])


# --- C7 ---

func test_c7p_the_players_order_votes_as_they_say() -> String:
	var state := _opened("honour", {"ars": [2, 5, 0, 0]})
	Council.vote(state, "for")
	return _compare([
		["Ars", _ballots(state)[2], ["for", 1]],
		["count", _count(state), [1, 0, true]],
	])


## C7q and C9u: every motion, voted on in every way.
func test_c7q_every_result() -> String:
	for motion: String in COUNTS:
		for i in SIDES.size():
			var state := _opened(motion)
			var before := _numbers(state)
			Council.vote(state, SIDES[i])
			var expected: Array = COUNTS[motion][i]
			var passes: bool = expected[0] > expected[1]
			var problem := _compare([["count", _count(state), expected + [passes]]])
			if problem == "" and not passes:
				problem = _compare([["C9u numbers", _numbers(state), before]])
			if problem != "":
				return "%s, %s: %s" % [motion, SIDES[i], problem]
	return ""


# --- C8 ---

func test_c8a_censure_passes() -> String:
	var state := _opened("archive", {"evidence": [0, 2, 0], "plan": [0, 3, 0]})
	var expected := _numbers(state)
	expected.merge({
		"vendex plan": 1, "player prestige": 3, "vendex regard": -3, "vendex evidence": 0,
	}, true)
	return _compare([
		["commands", _play(state, [["vendex"], "for"]), ""],
		["rivals", _sides_of_rivals(state), ["for", "against", "for"]],
		["count", _count(state), [3, 1, true]],
		["numbers", _numbers(state), expected],
		["Prestige", _changes_of(state, "prestige"), [[2, 1, -1], [1, 3, 2]]],
	])


func test_c8b_censure_fails() -> String:
	var state := _opened("archive", {"evidence": [0, 0, 2], "plan": [0, 0, 3]})
	var expected := _numbers(state)
	expected.merge({"player prestige": 1, "rutilis evidence": 0}, true)
	return _compare([
		["commands", _play(state, [["rutilis"], "for"]), ""],
		["rivals", _sides_of_rivals(state), ["for", "against", "against"]],
		["count", _count(state), [2, 2, false]],
		["numbers", _numbers(state), expected],
	])


func test_c8c_censure_with_a_sway() -> String:
	var state := _opened("archive", {"evidence": [0, 0, 2], "plan": [0, 0, 1]})
	return _compare([
		["commands", _play(state, [["rutilis"], ["vendex", "for"], "for"]), ""],
		["rivals", _sides_of_rivals(state), ["for", "abstain", "against"]],
		["count", _count(state), [2, 1, true]],
		["plans", _of_rivals(state, "plan"), [0, 0, 0]],
		["Prestige", state.wizard.prestige, 3],
		["Regard", _of_rivals(state, "regard"), [1, -1, -2]],
		["Influence", state.influence, 2],
	])


func test_c8d_to_c8g() -> String:
	var more := _opened("archive", {"evidence": [2, 3, 0]})
	_play(more, [["vendex"], "for"])
	var rich := _opened("archive", {"evidence": [0, 2, 0], "prestige": 10})
	_play(rich, [["vendex"], "for"])
	var together := _opened("archive", {"evidence": [0, 2, 0], "voted_with": ["verum"]})
	_play(together, [["vendex"]])
	var abstained := _opened("archive", {"evidence": [0, 2, 0], "plan": [0, 3, 0]})
	_play(abstained, [["vendex"], "abstain"])
	return _compare([
		["C8d", _of_rivals(more, "evidence"), [2, 1, 0]],
		["C8e", _changes_of(rich, "prestige"), [[10, 9, -1], [9, 10, 2]]],
		["C8f", _leans(together), [1, -1, 1]],
		["C8g count", _count(abstained), [2, 1, true]],
		["C8g Prestige", abstained.wizard.prestige, 3],
		["C8g plans", _of_rivals(abstained, "plan"), [0, 1, 0]],
		["C8g Regard", _of_rivals(abstained, "regard"), [1, -3, 0]],
	])


func test_c8h_to_c8k_refused() -> String:
	var brought := _opened("archive", {"evidence": [0, 4, 0]})
	Council.bring_censure(brought, "vendex")
	var thin := _opened("archive", {"evidence": [0, 1, 0]})
	var disliked := _opened("archive", {"evidence": [0, 2, 0], "prestige": 0})
	var late := _opened("archive", {"evidence": [0, 2, 0], "finished": [false, true, false]})
	return _first([
		_refused(brought, Council.bring_censure.bind("vendex"), "already_brought"),
		_compare([["C8h Prestige", brought.wizard.prestige, 1]]),
		_refused(thin, Council.bring_censure.bind("vendex"), "no_evidence"),
		_refused(disliked, Council.bring_censure.bind("vendex"), "no_prestige"),
		_compare([["C8j Evidence", _of_rivals(disliked, "evidence"), [0, 2, 0]]]),
		_refused(late, Council.bring_censure.bind("vendex"), "finished"),
	])


# --- C9 ---

## Every number that is not named stays as it was.
func test_c9a_to_c9t_and_c9v_effects() -> String:
	for row: Array in [
		["C9a", "envoys", {"ithgar": [1, 0, 3, 10]},
				{"player influence ithgar": 2, "vendex influence ithgar": 4}],
		["C9b", "envoys", {}, {}],
		["C9c", "levy", {}, {"player resources": 1, "player prestige": 3}],
		["C9d", "levy", {"resources": 0}, {"player prestige": 3}],
		["C9e", "inquiry", {}, {"player scrutiny": 3}],
		["C9f", "inquiry", {"scrutiny": 1}, {}],
		["C9g", "inquiry", {"scrutiny": 4}, {"player scrutiny": 5}],
		["C9h", "archive", {}, {"player aether": 6}],
		["C9i", "archive", {"aether": 9}, {"player aether": 10}],
		["C9j", "roads", {"roth": [3, 0, 2, 0]}, {"player influence roth": 4}],
		["C9k", "roads", {"roth": [3, 1, 0, 3]},
				{"player influence roth": 4, "rutilis influence roth": 4}],
		["C9l", "roads", {"roth": [1, 0, 4, 0]}, {"vendex influence roth": 5}],
		["C9m", "roads", {}, {}],
		["C9n", "apprentices", {}, {"player apprenti": 2}],
		["C9o", "apprentices", {"apprenti": 10}, {}],
		["C9p", "vault", {}, {"player aether": 5, "player scrutiny": 3}],
		["C9q", "vault", {"aether": 10}, {"player scrutiny": 3}],
		["C9r", "honour", {}, {"verum regard": 2, "player prestige": 3}],
		["C9s", "honour", {"regard": [-1, 2, 2]}, {"vendex regard": 3, "player prestige": 3}],
		["C9t", "honour", {"regard": [3, 2, 2]}, {"player prestige": 3}],
		["C9v", "levy", {}, {"player resources": 1, "player prestige": 3}, "abstain"],
	]:
		var state := _opened(row[1], row[2])
		var expected := _numbers(state)
		for name: String in row[3]:
			if not expected.has(name):
				return "%s: no number '%s'" % [row[0], name]
		expected.merge(row[3], true)
		var side: String = row[4] if row.size() > 4 else "for"
		var problem := _compare([
			["answer", Council.vote(state, side), OK],
			["passes", _count(state)[2], true],
			["numbers", _numbers(state), expected],
			["at diplomacy", Fixtures.at(state, "diplomacy"), true],
		])
		if problem != "":
			return "%s: %s" % [row[0], problem]
	return ""


## C9a and C9i: what does not fit is lost, and logged as due.
func test_c9_due_and_gained() -> String:
	var envoys := _opened("envoys", {"ithgar": [1, 0, 3, 10]})
	Council.vote(envoys, "for")
	var archive := _opened("archive", {"aether": 9})
	Council.vote(archive, "for")
	return _compare([
		["C9a", _changes_of(envoys, "influence"), [[1, 2, 1], [3, 4, 1], [10, 10, 1]]],
		["C9i", _changes_of(archive, "aether"), [[9, 10, 2]]],
	])


## R5c in arenas-and-influence.md: what a motion gives is never contested.
func test_r5c_envoys_are_not_contested() -> String:
	var state := Fixtures.state("G", {
		"step": "council", "ithgar": [1, 0, 0, 3], "motions_drawn": _all_but("envoys"),
	})
	Council.begin(state)
	var generator := state.rng.state
	Council.vote(state, "for")
	return _compare([
		["Ithgar", state.arenas.influence["ithgar"],
				{"player": 2, "verum": 0, "vendex": 0, "rutilis": 4}],
		["Regard", _of_rivals(state, "regard"), [1, -1, 0]],
		["entries", Fixtures.entries(state, 1), [
			"vote motion:envoys",
			"influence ithgar 1 to 2 motion:envoys",
			"rutilis influence ithgar 3 to 4 motion:envoys",
		]],
		["generator", state.rng.state, generator],
	])


# --- C10 ---

func test_c10a_and_c10b_what_is_shown() -> String:
	var state := _opened("archive")
	var first := Council.meeting(state)
	Council.sway(state, "rutilis", "for")
	var second := Council.meeting(state)
	return _compare([
		["C10a motion", [first["motion"], first["target"]], ["archive", ""]],
		["C10a orders", first["orders"], [
			{"order": "indago", "role": "unled", "side": "abstain", "votes": 1},
			{"order": "verum", "role": "rival", "side": "for", "votes": 1},
			{"order": "ars", "role": "player", "side": "undecided", "votes": 1},
			{"order": "vendex", "role": "rival", "side": "against", "votes": 1},
			{"order": "aedilis", "role": "unled", "side": "abstain", "votes": 1},
			{"order": "rutilis", "role": "rival", "side": "abstain", "votes": 1},
		]],
		["C10a counts", _shown_counts(first), [[2, 1, true], [1, 2, false], [1, 1, false]]],
		["C10a effects", first["effects"], [{"what": "aether", "amount": 2}]],
		["C10a changes", first["changes"], [{
			"who": "player", "what": "aether", "where": "",
			"before": 4, "after": 6, "amount": 2, "due": 2,
		}]],
		["C10a sways left", first["sways_left"], 2],
		["C10a sway options", first["sway_options"], [
			{"rival": "verum", "side": "for", "available": false, "reason": "no_effect"},
			{"rival": "verum", "side": "against", "available": true, "reason": ""},
			{"rival": "vendex", "side": "for", "available": true, "reason": ""},
			{"rival": "vendex", "side": "against", "available": false, "reason": "no_effect"},
			{"rival": "rutilis", "side": "for", "available": true, "reason": ""},
			{"rival": "rutilis", "side": "against", "available": true, "reason": ""},
		]],
		["C10a Censure", first["censure_options"], _no_censure("no_evidence")],
		["C10b rutilis", second["leans"][2],
				{"rival": "rutilis", "start": 0, "voted_with": 0, "sway": 1, "lean": 1}],
		["C10b side", _order(second, "rutilis")["side"], "for"],
		["C10b counts", _shown_counts(second), [[3, 1, true], [2, 2, false], [2, 1, true]]],
		["C10b Censure", second["censure_options"], _no_censure("already_swayed")],
	])


func test_c10c_an_order_that_follows() -> String:
	var meeting := Council.meeting(_opened("archive", {"indago": [2, 0, 0, 0]}))
	return _compare([
		["indago", _order(meeting, "indago"),
				{"order": "indago", "role": "follows", "side": "undecided", "votes": 1}],
		["aedilis", _order(meeting, "aedilis"),
				{"order": "aedilis", "role": "unled", "side": "abstain", "votes": 1}],
		["counts", _shown_counts(meeting), [[3, 1, true], [1, 3, false], [1, 1, false]]],
	])


func test_c10d_nothing_would_change() -> String:
	var meeting := Council.meeting(_opened("inquiry", {"scrutiny": 1}))
	return _compare([
		["effects", meeting["effects"], [{"what": "scrutiny", "amount": 1, "at_least": 2}]],
		["changes", meeting["changes"], []],
	])


func test_c10e_what_censure_would_be() -> String:
	var state := _opened("archive", {"evidence": [0, 2, 0], "plan": [0, 3, 0]})
	var option: Dictionary = Council.meeting(state)["censure_options"][1]
	Council.bring_censure(state, "vendex")
	var after := Council.meeting(state)
	return _compare([
		["available", [option["rival"], option["available"], option["reason"]], ["vendex", true, ""]],
		["price", option["price"], {"prestige": 1}],
		["leans", option["leans"].map(_lean_of), [1, -1, 1]],
		["counts", _shown_counts(option), [[3, 1, true], [2, 2, false], [2, 1, true]]],
		["leans once brought", after["leans"], option["leans"]],
		["counts once brought", after["counts"], option["counts"]],
		["motion", [after["motion"], after["target"]], ["censure", "vendex"]],
		["effects", after["effects"], [
			{"what": "plan", "who": "vendex", "amount": -2},
			{"what": "prestige", "amount": 2},
			{"what": "regard", "who": "vendex", "amount": -2},
		]],
		["changes", after["changes"], [
			{"who": "vendex", "what": "plan", "where": "", "due": -2},
			{"who": "player", "what": "prestige", "where": "",
					"before": 1, "after": 3, "amount": 2, "due": 2},
			{"who": "vendex", "what": "regard", "where": "",
					"before": -1, "after": -3, "amount": -2, "due": -2},
		]],
		["Censure options", after["censure_options"], _no_censure("already_brought")],
	])


## The motions of C10f, and Censure of each rival too.
func test_c10f_what_is_shown_is_what_happens() -> String:
	var openings := []
	for motion: String in LEANS:
		openings.append([motion, []])
	for rival in RIVALS:
		openings.append(["archive", [[rival]]])
	for opening: Array in openings:
		for side in SIDES:
			var state := _opened(opening[0], {
				"evidence": [2, 2, 2], "plan": [3, 3, 3], "ithgar": [1, 0, 3, 10], "roth": [3, 1, 0, 3],
			})
			_play(state, opening[1])
			var shown := Council.meeting(state)
			var from := state.game_log.public_count()
			Council.vote(state, side)
			var entries := state.game_log.public_entries().slice(from)
			var count: Dictionary = shown["counts"][side]
			var changes := []
			if count["passes"]:
				changes = shown["changes"].filter(
						func(change: Dictionary) -> bool: return change["what"] != "plan")
			var found := entries.slice(1).map(_only_the_change)
			var problem := _compare([
				["count", _count(state), count.values()],
				["changes", found, changes],
				["plan entries", state.game_log.secret_entries().size(),
						1 if count["passes"] and not opening[1].is_empty() else 0],
			])
			if problem != "":
				return "%s, %s: %s" % [opening, side, problem]
	return ""


func test_c10g_reading_changes_and_draws_nothing() -> String:
	var states := [
		_opened("archive", {"evidence": [2, 2, 2]}),
		_opened("vault", {"evidence": [2, 2, 2]}),
	]
	Council.bring_censure(states[1], "vendex")
	for state: GameState in states:
		var before := state.snapshot()
		var first := Council.meeting(state)
		for i in 9:
			if Council.meeting(state) != first:
				return "reading %d differs" % (i + 2)
		# What is given is a copy, the effects from the data included.
		for effect: Dictionary in Council.meeting(state)["effects"]:
			effect["amount"] = 99
		for lean: Dictionary in Council.meeting(state)["leans"]:
			lean["lean"] = 99
		var problem := _compare([
			["state", state.snapshot(), before],
			["step over", state.step_over, false],
			["meeting", Council.meeting(state), first],
		])
		if problem != "":
			return problem
	return ""


## States that differ only in what is secret give the same meeting, before Censure and
## after it, and no Agenda or plan is in it.
func test_no_secret_in_the_meeting() -> String:
	for agenda in AGENDAS:
		var others := AGENDAS.duplicate()
		others.erase(agenda)
		var seen := []
		for deal: Array in _orderings(others):
			for plans: Array in [[0, 0, 0], [4, 4, 4], [1, 2, 3]]:
				var state := _opened("archive", {
					"evidence": [2, 2, 2], "agenda": agenda, "agendas": deal, "plan": plans,
				})
				var meetings := [Council.meeting(state)]
				Council.bring_censure(state, "vendex")
				meetings.append(Council.meeting(state))
				seen.append(meetings)
		if seen.size() != 18:
			return "%d copies" % seen.size()
		for meetings: Array in seen:
			if meetings != seen[0]:
				return "a secret changes the meeting: %s and %s" % [seen[0], meetings]
			var text := JSON.stringify(meetings)
			for word: String in AGENDAS + ["agenda", "scholarly", "actuative"]:
				if word in text:
					return "'%s' is in %s" % [word, text]
			if "plan" in JSON.stringify(meetings[0]):
				return "the plan is in %s" % [meetings[0]]
			# The rule itself is public: once as an effect, once as what is due.
			var mentions := _dictionaries(meetings[1]).filter(
					func(part: Dictionary) -> bool: return "plan" in part or "plan" in part.values())
			if mentions != [
				{"what": "plan", "who": "vendex", "amount": -2},
				{"who": "vendex", "what": "plan", "where": "", "due": -2},
			]:
				return "the plan is in %s" % [mentions]
	return ""


## Each option says what its command then answers.
func test_options_and_commands_agree() -> String:
	var openings := [
		{}, {"influence": 0}, {"prestige": 0, "evidence": [2, 2, 2]},
		{"evidence": [2, 1, 2], "finished": [true, false, false]},
	]
	var before_it := [[], [["vendex", "for"]], [["vendex", "for"], ["vendex", "for"]], [["rutilis"]]]
	for changes: Dictionary in openings:
		for commands: Array in before_it:
			var open := func() -> GameState:
				var state := _opened("archive", changes)
				_play(state, commands)
				return state
			var meeting := Council.meeting(open.call())
			for option: Dictionary in meeting["sway_options"]:
				var answer := Council.sway(open.call(), option["rival"], option["side"])
				if answer != {"ok": option["available"], "reason": option["reason"]}:
					return "%s %s: %s, answered %s" % [changes, commands, option, answer]
			for option: Dictionary in meeting["censure_options"]:
				var answer := Council.bring_censure(open.call(), option["rival"])
				if answer != {"ok": option["available"], "reason": option["reason"]}:
					return "%s %s: %s, answered %s" % [changes, commands, option, answer]
	return ""


# --- C11 ---

func test_c11_state() -> String:
	var state := _opened("archive", {"evidence": [0, 2, 0]})
	_play(state, [["vendex"], ["verum", "against"]])
	var during := state.council.snapshot()
	Council.vote(state, "for")
	return _compare([
		["during", during, {
			"drawn": _all_but("archive") + ["archive"], "motion": "censure", "target": "vendex",
			"sways": {"verum": -1, "vendex": 0, "rutilis": 0}, "sways_used": 1, "voted_with": [],
		}],
		["after", state.council.snapshot(), {
			"drawn": _all_but("archive") + ["archive"], "motion": "", "target": "",
			"sways": {"verum": 0, "vendex": 0, "rutilis": 0}, "sways_used": 0,
			"voted_with": ["rutilis"],
		}],
	])


func test_c11a_log_of_a_swayed_vote() -> String:
	var state := _opened("vault")
	_play(state, [["vendex", "for"], "for"])
	var entries := state.game_log.public_entries()
	return _compare([
		["lines", Fixtures.entries(state), [
			"motion motion:vault",
			"influence 3 to 2 sway:vendex",
			"sway vendex sway:vendex",
			"vote motion:vault",
			"aether 4 to 5 motion:vault",
			"scrutiny 2 to 3 motion:vault",
		]],
		["motion", entries[0], {
			"kind": "motion", "season": 2, "step": "council", "who": "", "why": "motion:vault",
			"motion": "vault", "target": "",
		}],
		["sway", entries[2], {
			"kind": "sway", "season": 2, "step": "council", "who": "vendex", "why": "sway:vendex",
			"before": -1, "after": 0,
		}],
		["vote", entries[3], {
			"kind": "vote", "season": 2, "step": "council", "who": "", "why": "motion:vault",
			"motion": "vault", "target": "",
			"ballots": [
				{"who": "indago", "side": "abstain", "votes": 1},
				{"who": "verum", "side": "for", "votes": 1},
				{"who": "ars", "side": "for", "votes": 1},
				{"who": "vendex", "side": "abstain", "votes": 1},
				{"who": "aedilis", "side": "abstain", "votes": 1},
				{"who": "rutilis", "side": "abstain", "votes": 1},
			],
			"votes_for": 2, "votes_against": 0, "passes": true,
		}],
	])


func test_c11b_log_of_censure() -> String:
	var state := _opened("archive", {"evidence": [0, 2, 0], "plan": [0, 3, 0]})
	_play(state, [["vendex"], "for"])
	var entries := state.game_log.public_entries()
	return _compare([
		["lines", Fixtures.entries(state), [
			"motion motion:archive",
			"motion motion:censure",
			"prestige 2 to 1 motion:censure",
			"vendex evidence 2 to 0 motion:censure",
			"vote motion:censure",
			"prestige 1 to 3 motion:censure",
			"vendex regard -1 to -3 motion:censure",
		]],
		["Censure", [entries[1]["who"], entries[1]["motion"], entries[1]["target"]],
				["player", "censure", "vendex"]],
		["vote", [entries[4]["motion"], entries[4]["target"]], ["censure", "vendex"]],
		["secret", state.game_log.secret_entries(), [{
			"kind": "change", "season": 2, "step": "council", "who": "vendex", "why": "motion:censure",
			"what": "plan", "where": "", "before": 3, "after": 1, "amount": -2, "due": -2,
		}]],
		["the plan is in the log", "plan" in JSON.stringify(entries), false],
	])


func test_c11c_log_of_a_failed_motion() -> String:
	var state := _opened("archive")
	Council.vote(state, "against")
	var last: Dictionary = state.game_log.public_entries()[-1]
	return _compare([["last entry", [last["kind"], last["step"], last["passes"]],
			["vote", "council", false]]])


# --- D3d ---

func test_d3d_a_new_motion_needs_only_data() -> String:
	var file: Dictionary = JSON.parse_string(
			FileAccess.get_file_as_string("res://assets/data/motions.json"))
	file["motions"].append({
		"id": "test", "title": "A test", "text": "A motion for a test.",
		"leans": {"verum": 0, "vendex": 0, "rutilis": 0},
		"effects": [{"what": "allies", "amount": 1}],
	})
	var data := Fixtures.data({"motions": JSON.stringify(file)})
	if not data.faults.is_empty():
		return str(data.faults)
	var state := _opened("test", {"data": data})
	var drawn := state.council.motion
	Council.vote(state, "for")
	return _compare([
		["motion", drawn, "test"],
		["count", _count(state), [1, 0, true]],
		["Allies", state.wizard.allies, 2],
	])


# --- W1 to W10 ---

## Each row: the motion, what differs from C, the commands, the ballots in the order of
## the seats, the count, and the numbers that change.
func test_w1_to_w10_worked_counts() -> String:
	var two_votes := {"finished": [false, true, false]}
	for row: Array in [
		["W1", "apprentices", {}, ["for"], "- F1 F1 - - A1", [2, 1, true], {"player apprenti": 2}],
		["W2", "levy", {}, ["against"], "- A1 A1 F1 - F1", [2, 2, false], {}],
		["W3", "vault", {
			"order": "indago", "indago": [2, 0, 0, 0], "ars": [3, 0, 0, 0], "aedilis": [2, 0, 2, 0],
		}, ["against"], "A1 F1 A1 A1 - -", [1, 3, false], {}],
		["W4", "inquiry", two_votes, ["against"], "- - A1 F2 - -", [2, 1, true],
				{"player scrutiny": 3}],
		["W5", "inquiry", two_votes, [["vendex", "against"], "against"], "- - A1 - - -",
				[0, 1, false], {"player influence": 2}],
		["W6", "inquiry", two_votes, [["vendex", "against"], ["vendex", "against"], "against"],
				"- - A1 A2 - -", [0, 3, false], {"player influence": 1}],
		["W7", "envoys", {"voted_with": ["verum"]}, ["against"], "- F1 A1 A1 - F1",
				[2, 2, false], {}],
		["W8", "archive", {"indago": [3, 0, 0, 0]}, ["abstain"], "- F1 - A1 - -",
				[1, 1, false], {}],
		["W9", "archive", {"evidence": [0, 2, 0], "plan": [0, 3, 0]}, [["vendex"], "for"],
				"- F1 F1 A1 - F1", [3, 1, true], {
					"vendex plan": 1, "player prestige": 3, "vendex regard": -3, "vendex evidence": 0,
				}],
		["W10", "archive", {
			"evidence": [2, 0, 0], "plan": [3, 0, 0], "finished": [false, false, true],
			"regard": [1, -1, -1], "aedilis": [2, 0, 0, 0],
		}, [["verum"], "for"], "- A1 F1 A1 F1 A2", [2, 4, false],
				{"player prestige": 1, "verum evidence": 0}],
	]:
		var state := _opened(row[1], row[2])
		var expected := _numbers(state)
		expected.merge(row[6], true)
		var problem := _compare([
			["commands", _play(state, row[3]), ""],
			["ballots", " ".join(_ballots(state).map(_short)), row[4]],
			["count", _count(state), row[5]],
			["numbers", _numbers(state), expected],
		])
		if problem != "":
			return "%s: %s" % [row[0], problem]
	return ""


# --- Helpers ---

## Fixture C with that motion on the table.
func _opened(motion: String, changes: Dictionary = {}) -> GameState:
	var with_motion := {"motions_drawn": _all_but(motion)}
	with_motion.merge(changes)
	var state := Fixtures.state("C", with_motion)
	Council.begin(state)
	return state


## The Council of the next season, with that motion on the table.
func _open_next(state: GameState, motion: String) -> void:
	state.council.drawn.assign(_all_but(motion))
	state.enter(state.season + 1, "council")
	Council.begin(state)


func _all_but(motion: String) -> Array:
	return LEANS.keys().filter(func(id: String) -> bool: return id != motion)


## Sends commands: [rival] brings Censure, [rival, side] sways, and a side votes.
## Gives "" if all are accepted.
func _play(state: GameState, commands: Array) -> String:
	for command: Variant in commands:
		var answer := {}
		if command is String:
			answer = Council.vote(state, command)
		elif command.size() == 1:
			answer = Council.bring_censure(state, command[0])
		else:
			answer = Council.sway(state, command[0], command[1])
		if answer != OK:
			return "%s: %s" % [command, answer]
	return ""


func _leans(state: GameState) -> Array:
	return Council.meeting(state)["leans"].map(_lean_of)


func _lean_of(lean: Dictionary) -> int:
	return lean["lean"]


func _order(meeting: Dictionary, order: String) -> Dictionary:
	return meeting["orders"][ORDERS.find(order)]


func _shown_counts(shown: Dictionary) -> Array:
	return SIDES.map(func(side: String) -> Array: return [
		shown["counts"][side]["votes_for"],
		shown["counts"][side]["votes_against"],
		shown["counts"][side]["passes"],
	])


func _no_censure(reason: String) -> Array:
	return RIVALS.map(func(rival: String) -> Dictionary:
		return {"rival": rival, "available": false, "reason": reason})


## The entry of the last vote.
func _vote_entry(state: GameState) -> Dictionary:
	var votes := state.game_log.public_entries().filter(
			func(entry: Dictionary) -> bool: return entry["kind"] == "vote")
	return votes[-1]


func _count(state: GameState) -> Array:
	var entry := _vote_entry(state)
	return [entry["votes_for"], entry["votes_against"], entry["passes"]]


## [side, votes] of each Order in the last vote.
func _ballots(state: GameState) -> Array:
	return _vote_entry(state)["ballots"].map(
			func(ballot: Dictionary) -> Array: return [ballot["side"], ballot["votes"]])


func _sides_of_rivals(state: GameState) -> Array:
	var ballots := _ballots(state)
	return RIVALS.map(func(rival: String) -> String: return ballots[ORDERS.find(rival)][0])


func _short(ballot: Array) -> String:
	return {"for": "F%d", "against": "A%d"}[ballot[0]] % ballot[1] if ballot[0] != "abstain" else "-"


func _of_rivals(state: GameState, field: String) -> Array:
	return RIVALS.map(func(rival: String) -> int: return state.rivals.of(rival)[field])


## [before, after, due] of each public change to a number of that name.
func _changes_of(state: GameState, what: String) -> Array:
	return state.game_log.public_entries().filter(func(entry: Dictionary) -> bool:
		return entry["kind"] == "change" and entry["what"] == what
	).map(func(entry: Dictionary) -> Array:
		return [entry["before"], entry["after"], entry["due"]])


## A change entry without when and why.
func _only_the_change(entry: Dictionary) -> Dictionary:
	var change := entry.duplicate()
	for field: String in ["kind", "season", "step", "why"]:
		change.erase(field)
	return change


## Every number of the game, each under "who what where".
func _numbers(state: GameState) -> Dictionary:
	var numbers := {}
	for what: String in Wizard.TRAITS + Wizard.BACKGROUNDS + [
		"busy", "scrutiny", "influence", "actions", "agenda_steps", "aether_income",
	]:
		numbers["player " + what] = state.value("player", what, "")
	for rival in RIVALS:
		for what: String in ["regard", "evidence", "plan", "known"]:
			numbers["%s %s" % [rival, what]] = state.value(rival, what, "")
	for arena in Balance.ARENAS:
		for who: String in ["player"] + RIVALS:
			numbers["%s influence %s" % [who, arena]] = state.arenas.of(who, arena)
	return numbers


## The six orders of three things.
func _orderings(three: Array) -> Array:
	var found := []
	for first: Variant in three:
		for second: Variant in three:
			for third: Variant in three:
				if first != second and second != third and first != third:
					found.append([first, second, third])
	return found


## Every dictionary within a value, itself included.
func _dictionaries(value: Variant) -> Array:
	var found := []
	if value is Dictionary:
		found.append(value)
		for part: Variant in value.values():
			found.append_array(_dictionaries(part))
	elif value is Array:
		for part: Variant in value:
			found.append_array(_dictionaries(part))
	return found


## "" if the command, given the state, is refused for that reason and changes nothing.
## The snapshot has both logs and the state of the generator.
func _refused(state: GameState, command: Callable, reason: String) -> String:
	var before := state.snapshot()
	var over := state.step_over
	var answer: Dictionary = command.call(state)
	var name := "%s%s" % [command.get_method(), command.get_bound_arguments()]
	return _compare([
		["answer of " + name, answer, {"ok": false, "reason": reason}],
		["state after " + name, state.snapshot(), before],
		["step_over after " + name, state.step_over, over],
	])


func _first(problems: Array) -> String:
	for problem: String in problems:
		if problem != "":
			return problem
	return ""


## Each row is what it is about, what was found and what was expected.
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: %s, expected %s" % row
	return ""

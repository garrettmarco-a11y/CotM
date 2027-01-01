extends RefCounted
## The tribunal: T2a, T2d, T3a to T3k, T4a to T4i, T5a to T5e, T5g to T5i, V2a to V2c,
## V2e to V2g, V3a to V3c and W1 to W11 of hub/specs/scrutiny-and-tribunals.md, and C3n
## of hub/specs/council-and-motions.md.

const OK := {"ok": true, "reason": ""}
## The rows of "Worked tribunals": the change to T, the sways, the side and votes of
## verum, vendex, rutilis, indago and aedilis ("-" for abstaining), the votes for
## tribunals survived, the count, and whether the player is expelled.
const WORKED := {
	"W1": [{}, [], ["A1", "F1", "F1", "-", "-"], 0, [2, 1], true],
	"W2": [{}, ["vendex"], ["A1", "-", "F1", "-", "-"], 0, [1, 1], false],
	"W3": [{"indago": [2, 0, 0, 0]}, [], ["A1", "F1", "F1", "A1", "-"], 0, [2, 2], false],
	"W4": [{"survived": 1}, ["vendex"], ["A1", "-", "F1", "-", "-"], 1, [2, 1], true],
	"W5": [{"survived": 1}, ["vendex", "rutilis"], ["A1", "-", "-", "-", "-"], 1, [1, 1], false],
	"W6": [{"finished": [false, true, false]}, ["rutilis"],
			["A1", "F2", "-", "-", "-"], 0, [2, 1], true],
	"W7": [{"finished": [false, true, false]}, ["vendex"],
			["A1", "-", "F1", "-", "-"], 0, [1, 1], false],
	"W8": [{"finished": [true, false, false]}, [],
			["A2", "F1", "F1", "-", "-"], 0, [2, 2], false],
	"W9": [{"regard": [0, -1, 0]}, ["verum", "vendex"],
			["-", "-", "F1", "-", "-"], 0, [1, 0], true],
	"W10": [{"survived": 2, "finished": [true, false, false], "regard": [2, -1, 0],
			"indago": [3, 0, 0, 0], "aedilis": [2, 0, 2, 0]}, ["rutilis"],
			["A2", "F1", "-", "A1", "-"], 2, [3, 3], false],
	"W11": [{"scrutiny": 6, "prestige": 0, "regard": [1, 1, 1]}, [],
			["A1", "A1", "A1", "-", "-"], 0, [0, 3], false],
}
## Scrutiny, Prestige, unused Influence and survived afterwards, where one stays.
const AFTER_WORKED := {
	"W2": [2, 1, 2, 1],
	"W3": [2, 1, 3, 1],
	"W5": [2, 1, 1, 2],
	"W7": [2, 1, 2, 1],
	"W8": [2, 1, 3, 1],
	"W10": [2, 1, 2, 3],
	"W11": [2, 0, 3, 1],
}


# --- T2 ---

func test_t2a_replaces_the_motion() -> String:
	var state := Fixtures.state("T", {"motion": "levy", "target": "vendex"})
	state.council.sways["vendex"] = 1
	state.council.sways_used = 1
	var rng_state := state.rng.state
	Tribunal.begin(state)
	return _compare([
		["sitting", state.scrutiny.sitting, true],
		["council", state.council.snapshot(), {
			"drawn": ["honour", "levy", "roads"], "motion": "", "target": "",
			"sways": {"verum": 0, "vendex": 0, "rutilis": 0}, "sways_used": 0, "voted_with": [],
		}],
		["generator", state.rng.state, rng_state],
		["waits", Fixtures.at(state, "council"), true],
	])


func test_t2d_nobody_has_voted_with_the_player() -> String:
	var state := _sitting({"voted_with": ["verum"]})
	return _compare([
		["sway", Tribunal.sway(state, "vendex", "against"), OK],
		["vote", Tribunal.call_vote(state), OK],
		["survived", state.scrutiny.survived, 1],
		["voted with", state.council.voted_with, [] as Array[String]],
		["step", Fixtures.at(state, "diplomacy"), true],
		["actions", state.actions_left, 3],
	])


## C3n of council-and-motions.md.
func test_c3n_nobody_is_remembered_after_a_tribunal() -> String:
	var state := Fixtures.state("C", {"scrutiny": 5, "voted_with": ["verum"]})
	Tribunal.begin(state)
	Tribunal.sway(state, "vendex", "against")
	return _compare([
		["vote", Tribunal.call_vote(state), OK],
		["ending", state.ending, ""],
		["voted with", state.council.snapshot()["voted_with"], []],
	])


# --- T3 ---

func test_t3a_to_t3k_sides_and_count() -> String:
	var rows := []
	# The change to T; verum, vendex, rutilis, indago, aedilis; survived; the count.
	for row: Array in [
		["T3a", {}, ["A1", "F1", "F1", "-", "-"], 0, [2, 1]],
		["T3b", {"regard": [1, 1, 1]}, ["A1", "A1", "A1", "-", "-"], 0, [0, 3]],
		["T3c", {"regard": [0, 0, 0]}, ["F1", "F1", "F1", "-", "-"], 0, [3, 0]],
		["T3d", {"regard": [-3, 3, 1]}, ["F1", "A1", "A1", "-", "-"], 0, [1, 2]],
		["T3e", {"finished": [false, true, false]}, ["A1", "F2", "F1", "-", "-"], 0, [3, 1]],
		["T3f", {"finished": [true, false, false]}, ["A2", "F1", "F1", "-", "-"], 0, [2, 2]],
		["T3g", {"indago": [2, 0, 0, 0]}, ["A1", "F1", "F1", "A1", "-"], 0, [2, 2]],
		["T3h", {"indago": [2, 2, 0, 0]}, ["A1", "F1", "F1", "-", "-"], 0, [2, 1]],
		["T3i", {"survived": 1}, ["A1", "F1", "F1", "-", "-"], 1, [3, 1]],
		["T3j", {"survived": 3}, ["A1", "F1", "F1", "-", "-"], 3, [5, 1]],
		["T3k", {"ars": [10, 0, 0, 0]}, ["A1", "F1", "F1", "-", "-"], 0, [2, 1]],
	]:
		var shown := Tribunal.read(_sitting(row[1]))
		rows.append([row[0] + " sides", _sides(shown), row[2]])
		rows.append([row[0] + " survived", shown["survived_votes"], row[3]])
		rows.append([row[0] + " count", _count(shown), row[4]])
		rows.append([row[0] + " player", shown["orders"][2],
				{"order": "ars", "role": "player", "side": "no_vote", "votes": 0}])
	return _compare(rows)


# --- T4 ---

func test_t4a_sway_one() -> String:
	var state := _sitting()
	return _compare([
		["answer", Tribunal.sway(state, "vendex", "against"), OK],
		["sides", _sides(Tribunal.read(state)), ["A1", "-", "F1", "-", "-"]],
		["after", _after_sway(state), [2, 1, [1, 1]]],
		["regard", state.rivals.of("vendex")["regard"], -1],
		["sways", state.council.sways, {"verum": 0, "vendex": -1, "rutilis": 0}],
		["used", state.council.sways_used, 1],
	])


func test_t4b_sway_two() -> String:
	var state := _sitting()
	return _compare([
		["first", Tribunal.sway(state, "vendex", "against"), OK],
		["second", Tribunal.sway(state, "rutilis", "against"), OK],
		["after", _after_sway(state), [1, 0, [0, 1]]],
	])


func test_t4c_the_same_rival_twice() -> String:
	var state := _sitting()
	Tribunal.sway(state, "vendex", "against")
	var problem := _sway_refused(state, "vendex", "against", "no_effect")
	return problem if problem != "" else _compare([["after", _after_sway(state), [2, 1, [1, 1]]]])


func test_t4d_a_rival_who_votes_against() -> String:
	var state := _sitting()
	var problem := _sway_refused(state, "verum", "against", "no_effect")
	return problem if problem != "" else _compare([["influence", state.influence, 3]])


func test_t4e_towards_expulsion() -> String:
	return _sway_refused(_sitting(), "vendex", "for", "no_effect")


func test_t4f_an_order_without_a_rival() -> String:
	return _sway_refused(_sitting(), "indago", "against", "unknown")


func test_t4g_influence_runs_out() -> String:
	var state := _sitting({"influence": 1})
	Tribunal.sway(state, "vendex", "against")
	var problem := _sway_refused(state, "rutilis", "against", "no_influence")
	return problem if problem != "" else _compare([["after", _after_sway(state), [0, 1, [1, 1]]]])


func test_t4h_sways_run_out() -> String:
	var state := _sitting({"regard": [0, -1, 0]})
	Tribunal.sway(state, "verum", "against")
	Tribunal.sway(state, "vendex", "against")
	var problem := _sway_refused(state, "rutilis", "against", "no_sways_left")
	return problem if problem != "" else _compare([["after", _after_sway(state), [1, 0, [1, 0]]]])


func test_t4i_a_finished_rival() -> String:
	var state := _sitting({"finished": [false, true, false], "regard": [1, -3, 0]})
	return _compare([
		["answer", Tribunal.sway(state, "vendex", "against"), OK],
		["after", _after_sway(state), [2, 1, [1, 1]]],
	])


# --- T5 ---

func test_t5a_expelled() -> String:
	var state := _sitting()
	return _compare([
		["shown", _count(Tribunal.read(state)), [2, 1]],
		["answer", Tribunal.call_vote(state), OK],
		["ending", [state.ending, state.ending_season, state.ending_step], ["expelled", 4, "council"]],
		["numbers", _numbers(state), [5, 2, 3, 0]],
		["challenges", state.challenges.drawn, [] as Array[String]],
		["over", state.step_over, false],
		["cleared", _is_cleared(state), true],
	])


func test_t5b_a_tie_does_not_expel() -> String:
	var state := _sitting()
	Tribunal.sway(state, "vendex", "against")
	return _compare([
		["answer", Tribunal.call_vote(state), OK],
		["ending", state.ending, ""],
		["numbers", _numbers(state), [2, 1, 2, 1]],
		["over", state.step_over, true],
		["cleared", _is_cleared(state), true],
	])


func test_t5c_from_scrutiny_6() -> String:
	var state := _sitting({"regard": [1, 1, 1], "scrutiny": 6})
	Tribunal.call_vote(state)
	var entry := _change_of(state, "scrutiny")
	return _compare([
		["verdict", _count(_entry(state, "verdict")), [0, 3]],
		["scrutiny", state.scrutiny.value, 2],
		["due and amount", [entry["due"], entry["amount"]], [-4, -4]],
	])


func test_t5d_no_prestige_to_lose() -> String:
	var state := _sitting({"regard": [1, 1, 1], "prestige": 0})
	Tribunal.call_vote(state)
	var entry := _change_of(state, "prestige")
	return _compare([
		["ending", state.ending, ""],
		["numbers", _numbers(state), [2, 0, 3, 1]],
		["due and amount", [entry["due"], entry["amount"]], [-1, 0]],
	])


func test_t5e_an_ordinary_meeting() -> String:
	return _vote_refused(Fixtures.state("T", {"scrutiny": 4, "motion": "vault"}), "no_tribunal")


func test_t5g_no_votes_at_all() -> String:
	return _compare([["count", Votes.count([{"who": "indago", "side": "abstain", "votes": 1}]),
			{"votes_for": 0, "votes_against": 0, "passes": false}]])


func test_t5h_a_second_tribunal() -> String:
	var state := _sitting()
	Tribunal.sway(state, "vendex", "against")
	Tribunal.call_vote(state)
	state.change_scrutiny(3, "test")
	state.enter(5, "council")
	Tribunal.begin(state)
	var shown := Tribunal.read(state)
	return _compare([
		["sitting", shown["sitting"], true],
		["sides", _sides(shown), ["A1", "F1", "F1", "-", "-"]],
		["survived", shown["survived_votes"], 1],
		["count", _count(shown), [3, 1]],
		["sways left", shown["sways_left"], 2],
		["logged", state.game_log.public_entries()[-1]["survived"], 1],
	])


## Every Regard, finished or not, unled Orders following, and tribunals survived. One
## state serves all the Regards, put back before each vote: 65,856 fixtures are slow.
func test_t5i_every_vote() -> String:
	for survived in range(0, 8):
		for following in range(0, 3):
			var unled := {}
			for order: String in ["indago", "aedilis"].slice(0, following):
				unled[order] = [2, 0, 0, 0]
			for finished in range(0, 8):
				var done := [finished & 1 != 0, finished & 2 != 0, finished & 4 != 0]
				var changes := {"finished": done, "survived": survived}
				var state := Fixtures.state("T", changes.merged(unled))
				for place in range(0, 343):
					var regard := [place % 7 - 3, place / 7 % 7 - 3, place / 49 - 3]
					var votes_for := survived
					var votes_against := following
					for i in 3:
						var votes := 2 if done[i] else 1
						if regard[i] <= 0:
							votes_for += votes
						else:
							votes_against += votes
						state.rivals.records[i]["regard"] = regard[i]
					state.ending = ""
					state.scrutiny.value = 5
					state.scrutiny.survived = survived
					state.game_log = GameLog.new()
					state.enter(4, "council")
					Tribunal.begin(state)
					if Tribunal.call_vote(state) != OK:
						return "%s: the vote was refused" % changes
					if (state.ending == "expelled") != (votes_for > votes_against):
						return "%s, Regard %s, %d following: %d to %d, ending '%s'" % [
							changes, regard, following, votes_for, votes_against, state.ending]
	return ""


# --- The worked tribunals ---

func test_w1_to_w11_and_v2f_shown_is_what_happens() -> String:
	var rows := []
	for id: String in WORKED:
		var row: Array = WORKED[id]
		var state := _worked(id)
		var shown := Tribunal.read(state)
		rows.append([id + " sides", _sides(shown), row[2]])
		rows.append([id + " survived before", shown["survived_votes"], row[3]])
		rows.append([id + " count", _count(shown), row[4]])
		rows.append([id + " shown", shown["expelled"], row[5]])
		var before := _numbers(state)
		rows.append([id + " answer", Tribunal.call_vote(state), OK])
		# V2f: the verdict is what was shown, and so are the changes.
		var verdict := _entry(state, "verdict")
		rows.append([id + " verdict", _count(verdict), row[4]])
		rows.append([id + " expelled", [verdict["expelled"], state.ending],
				[row[5], "expelled" if row[5] else ""]])
		rows.append([id + " numbers", _numbers(state), before if row[5] else AFTER_WORKED[id]])
		if not row[5]:
			var changes := []
			for what: String in ["scrutiny", "prestige"]:
				var entry := _change_of(state, what)
				for field: String in ["kind", "season", "step", "why"]:
					entry.erase(field)
				changes.append(entry)
			rows.append([id + " changes", Array(shown["changes"]), changes])
	return _compare(rows)


# --- V2 ---

func test_v2a_as_it_opens() -> String:
	return _compare([["read", Tribunal.read(_sitting()), {
		"sitting": true,
		"orders": [
			{"order": "indago", "role": "unled", "side": "abstain", "votes": 1},
			{"order": "verum", "role": "rival", "side": "against", "votes": 1},
			{"order": "ars", "role": "player", "side": "no_vote", "votes": 0},
			{"order": "vendex", "role": "rival", "side": "for", "votes": 1},
			{"order": "aedilis", "role": "unled", "side": "abstain", "votes": 1},
			{"order": "rutilis", "role": "rival", "side": "for", "votes": 1},
		] as Array[Dictionary],
		"rivals": [
			{"rival": "verum", "regard": 1, "lean": -1, "swayed": false},
			{"rival": "vendex", "regard": -1, "lean": 1, "swayed": false},
			{"rival": "rutilis", "regard": 0, "lean": 1, "swayed": false},
		] as Array[Dictionary],
		"survived_votes": 0,
		"votes_for": 2,
		"votes_against": 1,
		"expelled": true,
		"changes": [
			{"who": "player", "what": "scrutiny", "where": "", "before": 5, "after": 2,
					"amount": -3, "due": -3},
			{"who": "player", "what": "prestige", "where": "", "before": 2, "after": 1,
					"amount": -1, "due": -1},
		] as Array[Dictionary],
		"sways_left": 2,
		"sway_options": [
			{"rival": "verum", "available": false, "reason": "no_effect"},
			{"rival": "vendex", "available": true, "reason": ""},
			{"rival": "rutilis", "available": true, "reason": ""},
		] as Array[Dictionary],
	}]])


func test_v2b_after_a_sway() -> String:
	var state := _sitting()
	Tribunal.sway(state, "vendex", "against")
	var shown := Tribunal.read(state)
	return _compare([
		["vendex", shown["rivals"][1],
				{"rival": "vendex", "regard": -1, "lean": 0, "swayed": true}],
		["side", shown["orders"][3]["side"], "abstain"],
		["count", _count(shown), [1, 1]],
		["expelled", shown["expelled"], false],
		["sways left", shown["sways_left"], 1],
	])


func test_v2c_votes_for_survived() -> String:
	var shown := Tribunal.read(_sitting({"survived": 2}))
	return _compare([
		["survived", shown["survived_votes"], 2],
		["count", _count(shown), [4, 1]],
	])


func test_v2e_no_influence() -> String:
	var shown := Tribunal.read(_sitting({"influence": 0}))
	return _compare([["reasons", shown["sway_options"].map(
			func(option: Dictionary) -> String: return option["reason"]),
			["no_influence", "no_influence", "no_influence"]]])


## `view()` belongs to Join. What it holds of a tribunal is the warning.
func test_v2g_reading_changes_and_draws_nothing() -> String:
	var swayed := _sitting()
	Tribunal.sway(swayed, "vendex", "against")
	var over := _sitting()
	Tribunal.call_vote(over)
	for state: GameState in [
		_sitting(), swayed, over, Fixtures.state("T", {"step": "actions"}),
		GameState.make(Fixtures.data(), RandomNumberGenerator.new()),
	]:
		# The snapshot holds the generator's state and both logs.
		var before := state.snapshot()
		var step_over := state.step_over
		var first := Tribunal.read(state)
		for i in 10:
			state.scrutiny.warning(state)
			if Tribunal.read(state) != first:
				return "read %d differs" % i
		var problem := _compare([
			["state", state.snapshot(), before],
			["over", state.step_over, step_over],
		])
		if problem != "":
			return problem
	return ""


## What is read is a copy.
func test_changing_what_was_read_changes_nothing() -> String:
	var state := _sitting()
	var before := state.snapshot()
	var shown := Tribunal.read(state)
	for field: String in ["orders", "rivals", "changes", "sway_options"]:
		for item: Dictionary in shown[field]:
			item.clear()
	return _compare([
		["state", state.snapshot(), before],
		["read again", Tribunal.read(state), Tribunal.read(_sitting())],
	])


## With none sitting, it says how one would go today.
func test_read_when_none_sits() -> String:
	var state := Fixtures.state("T", {"step": "actions"})
	var shown := Tribunal.read(state)
	var rows := [
		["sitting", shown["sitting"], false],
		["count", _count(shown), [2, 1]],
		["changes", shown["changes"].size(), 2],
		["sways left", shown["sways_left"], 0],
		["options", shown["sway_options"], [] as Array[Dictionary]],
	]
	state.change_regard("rutilis", 1, "test")
	rows.append(["after courting", _count(Tribunal.read(state)), [1, 2]])
	return _compare(rows)


## A lean moved on a motion is not a rival swayed in a tribunal.
func test_read_ignores_the_sways_of_an_ordinary_meeting() -> String:
	var state := Fixtures.state("T", {"scrutiny": 4, "motion": "vault"})
	state.council.sways["vendex"] = -1
	state.council.sways["rutilis"] = 1
	state.council.sways_used = 2
	var shown := Tribunal.read(state)
	return _compare([
		["sides", _sides(shown), ["A1", "F1", "F1", "-", "-"]],
		["leans", shown["rivals"].map(func(rival: Dictionary) -> Array:
				return [rival["lean"], rival["swayed"]]), [[-1, false], [1, false], [1, false]]],
		["sways left", shown["sways_left"], 0],
	])


## Staying never raises Scrutiny, so below 2 only Prestige would change.
func test_read_at_low_scrutiny() -> String:
	var shown := Tribunal.read(Fixtures.state("T", {"step": "actions", "scrutiny": 1}))
	return _compare([["changes", shown["changes"].map(
			func(change: Dictionary) -> String: return change["what"]), ["prestige"]]])


func test_read_before_the_player_has_an_order() -> String:
	var state := GameState.make(Fixtures.data(), RandomNumberGenerator.new())
	var without_wizard := Tribunal.read(state)
	state.wizard = Wizard.new()
	return _compare([["no wizard", without_wizard, {}], ["no Order", Tribunal.read(state), {}]])


# --- V3 ---

func test_v3a_the_log_of_w2() -> String:
	var state := _worked("W2")
	Tribunal.call_vote(state)
	var log := state.game_log.public_entries()
	return _compare([
		["lines", Fixtures.entries(state), [
			"tribunal tribunal",
			"influence 3 to 2 sway:vendex",
			"sway vendex sway:vendex",
			"verdict tribunal",
			"scrutiny 5 to 2 tribunal",
			"prestige 2 to 1 tribunal",
		] as Array[String]],
		["tribunal", log[0], {"kind": "tribunal", "season": 4, "step": "council",
				"who": "player", "why": "tribunal", "survived": 0}],
		["sway", log[2], {"kind": "sway", "season": 4, "step": "council",
				"who": "vendex", "why": "sway:vendex", "before": 1, "after": 0}],
		["verdict", log[3], {"kind": "verdict", "season": 4, "step": "council",
				"who": "player", "why": "tribunal", "ballots": [
					{"who": "indago", "side": "abstain", "votes": 1},
					{"who": "verum", "side": "against", "votes": 1},
					{"who": "vendex", "side": "abstain", "votes": 1},
					{"who": "aedilis", "side": "abstain", "votes": 1},
					{"who": "rutilis", "side": "for", "votes": 1},
				] as Array[Dictionary], "votes_for": 1, "votes_against": 1, "expelled": false}],
		["secret", state.game_log.secret_entries(), []],
	])


func test_v3b_the_log_of_w1() -> String:
	var state := _worked("W1")
	Tribunal.call_vote(state)
	var verdict := _entry(state, "verdict")
	return _compare([
		["lines", Fixtures.entries(state),
				["tribunal tribunal", "verdict tribunal", "ending ending:expelled"] as Array[String]],
		["count", _count(verdict), [2, 1]],
		["expelled", verdict["expelled"], true],
		["ending", _entry(state, "ending")["ending"], "expelled"],
	])


func test_v3c_the_ballots_of_w4() -> String:
	var state := _worked("W4")
	Tribunal.call_vote(state)
	var ballots: Array = _entry(state, "verdict")["ballots"]
	return _compare([
		["number", ballots.size(), 6],
		["last", ballots[-1], {"who": "survived", "side": "for", "votes": 1}],
	])


# --- Refusals ---

## The first reason in the order of T4 and T5, each where later ones are true as well.
func test_refused_commands_change_nothing() -> String:
	var over := _sitting({"influence": 0})
	Tribunal.call_vote(over)
	var finished := _sitting({"regard": [1, 1, 1], "influence": 0})
	Tribunal.call_vote(finished)
	var no_sways := _sitting({"regard": [0, 0, 1], "influence": 2})
	Tribunal.sway(no_sways, "verum", "against")
	Tribunal.sway(no_sways, "vendex", "against")
	for row: Array in [
		[over, "ars", "against", "game_over"],
		[finished, "ars", "against", "wrong_step"],
		[Fixtures.state("T", {"step": "actions"}), "ars", "against", "wrong_step"],
		[Fixtures.state("T", {"influence": 0}), "ars", "against", "unknown"],
		[Fixtures.state("T", {"influence": 0}), "verum", "for", "no_tribunal"],
		[no_sways, "ars", "against", "unknown"],
		[no_sways, "rutilis", "abstain", "unknown"],
		[no_sways, "rutilis", "for", "no_sways_left"],
		[_sitting({"influence": 0}), "verum", "for", "no_influence"],
		[_sitting(), "verum", "for", "no_effect"],
	]:
		var problem := _sway_refused(row[0], row[1], row[2], row[3])
		if problem != "":
			return problem
	for row: Array in [
		[over, "game_over"],
		[finished, "wrong_step"],
		[Fixtures.state("T", {"step": "actions"}), "wrong_step"],
		[Fixtures.state("T"), "no_tribunal"],
	]:
		var problem := _vote_refused(row[0], row[1])
		if problem != "":
			return problem
	return ""


# --- Helpers ---

func _sitting(changes: Dictionary = {}) -> GameState:
	var state := Fixtures.state("T", changes)
	Tribunal.begin(state)
	return state


## A worked tribunal with its sways made, before the vote.
func _worked(id: String) -> GameState:
	var state := _sitting(WORKED[id][0])
	for rival: String in WORKED[id][1]:
		if Tribunal.sway(state, rival, "against") != OK:
			push_error("%s: %s was not swayed" % [id, rival])
	return state


## verum, vendex, rutilis, indago and aedilis, each as "F1", "A2" or "-".
func _sides(shown: Dictionary) -> Array:
	var sides := {}
	for entry: Dictionary in shown["orders"]:
		var letter: String = {"for": "F", "against": "A"}.get(entry["side"], "-")
		sides[entry["order"]] = letter if letter == "-" else letter + str(entry["votes"])
	return ["verum", "vendex", "rutilis", "indago", "aedilis"].map(
			func(order: String) -> String: return sides[order])


func _count(from: Dictionary) -> Array:
	return [from["votes_for"], from["votes_against"]]


## Unused Influence, sways left and the count.
func _after_sway(state: GameState) -> Array:
	var shown := Tribunal.read(state)
	return [state.influence, shown["sways_left"], _count(shown)]


## Scrutiny, Prestige, unused Influence and survived.
func _numbers(state: GameState) -> Array:
	return [state.scrutiny.value, state.wizard.prestige, state.influence, state.scrutiny.survived]


func _is_cleared(state: GameState) -> bool:
	return (not state.scrutiny.sitting and state.council.sways_used == 0
			and state.council.sways.values() == [0, 0, 0])


## The first public entry of that kind, or {}.
func _entry(state: GameState, kind: String) -> Dictionary:
	for entry: Dictionary in state.game_log.public_entries():
		if entry["kind"] == kind:
			return entry
	return {}


func _change_of(state: GameState, what: String) -> Dictionary:
	for entry: Dictionary in state.game_log.public_entries():
		if entry["kind"] == "change" and entry["what"] == what:
			return entry
	return {}


func _sway_refused(state: GameState, rival: String, side: String, reason: String) -> String:
	return _refused(state, Tribunal.sway.bind(rival, side), reason)


func _vote_refused(state: GameState, reason: String) -> String:
	return _refused(state, Tribunal.call_vote, reason)


## "" if the command is refused with that reason and nothing has changed: the snapshot
## holds the generator's state and both logs.
func _refused(state: GameState, command: Callable, reason: String) -> String:
	var before := state.snapshot()
	var over := state.step_over
	return _compare([
		["answer", command.call(state), {"ok": false, "reason": reason}],
		["state after " + reason, state.snapshot(), before],
		["over after " + reason, state.step_over, over],
	])


## Each row is what it is about, what was found and what was expected.
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: %s, expected %s" % row
	return ""

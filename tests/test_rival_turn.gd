extends RefCounted
## Step 7, the rivals act: V2i, S2a to S2e, S3a to S3g, S4g to S4v, S5 and K3c to K3e of
## hub/specs/rivals.md; R5d, R7g and R8g of hub/specs/arenas-and-influence.md.

const SEEDS := 200
const AGENDA_ARENAS := {
	"canto_magica": ["indago", "ars"],
	"forbidden_arts": ["vendex", "ocelots"],
	"imperium": ["roth", "kem", "ithgar"],
	"grand_councilor": ["aedilis", "koinon"],
}
const GOOD := [4, 5, 1, 2]
const BAD := [6, 1, 2, 3]
const LAST_STEP := [4, 4, 1, 1]
## The dice of S4g: 2 successes against 1.
const WORKS := [[4, 5, 1, 2], [6, 1, 2]]


# --- V2 and S1 ---

func test_v2i_step_7_leaves_regard_alone() -> String:
	var play := func(seed_value: int) -> GameState:
		var state := _state({"seed": seed_value})
		RivalTurn.run(state)
		return state
	var found := Fixtures.seed_where(func(seed_value: int) -> bool:
		return play.call(seed_value).scrutiny.value == 3)
	var state: GameState = play.call(found)
	return _compare([
		["the scheme works", _of_kind(state, "roll")[0]["result"]["success"], true],
		["Regard", _records(state, "regard"), [1, -1, 0]],
	])


## The same draws by hand, in the order of S1, then act() and scheme().
func test_run_draws_in_the_order_of_s1() -> String:
	var rows := []
	for changes: Dictionary in [
		{},
		{"finished": [false, true, false]},
		{"regard": [0, 0, 0]},
		{"stance": "guarded", "agendas": ["imperium", "canto_magica", "grand_councilor"]},
		{"plan": [4, 4, 4], "regard": [-1, -1, -1]},
	]:
		for seed_value in range(1, 11):
			var seeded := changes.merged({"seed": seed_value})
			var played := _state(seeded)
			RivalTurn.run(played)
			var by_hand := _state(seeded)
			var rng := by_hand.rng
			for record in by_hand.rivals.records:
				if record["finished"]:
					continue
				var arenas: Array = AGENDA_ARENAS[record["agenda"]]
				var arena: String = arenas[rng.randi_range(0, arenas.size() - 1)]
				RivalTurn.act(by_hand, record["id"], arena, _faces(rng, 4))
			if by_hand.rivals.schemer() != "":
				var dice := _faces(rng, 4)
				RivalTurn.scheme(by_hand, by_hand.rivals.schemer(), dice,
						_faces(rng, 5 if changes.has("stance") else 3))
			rows.append([str(seeded), played.snapshot(), by_hand.snapshot()])
			rows.append(["over", [played.step_over, by_hand.step_over], [true, false]])
	return _compare(rows)


func test_nothing_is_drawn_when_nobody_acts() -> String:
	var state := _state({"regard": [0, 0, 0], "finished": [true, true, true]})
	var before := state.snapshot()
	RivalTurn.run(state)
	return _compare([
		["state", state.snapshot(), before],
		["over", state.step_over, true],
		["step", [state.season, state.step], [3, "rivals"]],
	])


## Whatever the seed and the deal: rivals invest only where their Agenda says, and no
## public entry gives away an Agenda or a plan.
func test_200_seeds_keep_to_the_agenda_and_the_secret() -> String:
	var deals := [
		["canto_magica", "grand_councilor", "forbidden_arts"],
		["canto_magica", "forbidden_arts", "grand_councilor"],
		["grand_councilor", "canto_magica", "forbidden_arts"],
		["grand_councilor", "forbidden_arts", "canto_magica"],
		["forbidden_arts", "canto_magica", "grand_councilor"],
		["forbidden_arts", "grand_councilor", "canto_magica"],
	]
	var revealed := 0
	var hidden := 0
	for seed_value in range(1, SEEDS + 1):
		var state := _state({
			"seed": seed_value, "agendas": deals[seed_value % deals.size()], "plan": [4, 0, 4],
			"known": [0, 2, 0], "evidence": [0, 2, 0],
		})
		RivalTurn.run(state)
		var entries := state.game_log.public_entries()
		for record in state.rivals.records:
			var at := "seed %d, %s" % [seed_value, record["id"]]
			var invested := entries.filter(func(entry: Dictionary) -> bool:
				return entry["kind"] == "change" and entry["who"] == record["id"])
			if invested.size() != 1 or invested[0]["where"] not in AGENDA_ARENAS[record["agenda"]]:
				return "%s: %s" % [at, invested]
			if record["finished"]:
				revealed += 1
			elif record["known"] < 2:
				hidden += 1
				if str(entries).contains(record["agenda"]):
					return "%s: %s is in %s" % [at, record["agenda"], entries]
		if str(entries).contains("plan"):
			return "seed %d: a plan in %s" % [seed_value, entries]
		for entry: Dictionary in entries:
			if entry["kind"] == "roll" and not entry["why"].begins_with("scheme:"):
				return "seed %d: %s" % [seed_value, entry]
	return _compare([["both were seen", [revealed > 0, hidden > 0], [true, true]]])


# --- S2 ---

func test_s2a_an_investment() -> String:
	var state := _acted({}, "verum", "indago", BAD)
	return _compare([["S2a", _influence(state, "verum", ["indago", "ars", "verum"]), [1, 0, 2]]])


func test_s2b_up_to_the_limit() -> String:
	var state := _acted({"indago": [0, 9, 0, 0]}, "verum", "indago", BAD)
	return _compare([["S2b", state.arenas.of("verum", "indago"), 10]])


func test_s2c_at_the_limit() -> String:
	var state := _acted({"indago": [0, 10, 0, 0]}, "verum", "indago", GOOD)
	var entry: Dictionary = state.game_log.public_entries()[0]
	return _compare([
		["S2c", _influence(state, "verum", ["indago", "ars"]), [10, 0]],
		["plan", _records(state, "plan"), [1, 0, 0]],
		["entry", [entry["due"], entry["amount"]], [1, 0]],
	])


func test_s2d_never_contested() -> String:
	var state := _acted({"ars": [5, 0, 0, 0]}, "verum", "ars", BAD)
	return _compare([
		["S2d", [state.arenas.of("player", "ars"), state.arenas.of("verum", "ars")], [5, 1]],
		["Regard", _records(state, "regard"), [1, -1, 0]],
		["log", Fixtures.entries(state), ["verum influence ars 0 to 1 rival:verum"]],
	])


func test_s2e_only_the_arenas_of_the_agenda() -> String:
	for agenda: String in AGENDA_ARENAS:
		var risen := {"verum": {}, "vendex": {}, "rutilis": {}}
		for seed_value in range(1, SEEDS + 1):
			var state := _state({"seed": seed_value, "agendas": [agenda, agenda, agenda]})
			var before: Dictionary = state.arenas.influence.duplicate(true)
			RivalTurn.run(state)
			for arena: String in before:
				for rival: String in risen:
					if state.arenas.of(rival, arena) > before[arena][rival]:
						risen[rival][arena] = true
		for rival: String in risen:
			var found: Array = risen[rival].keys()
			var expected: Array = AGENDA_ARENAS[agenda].duplicate()
			found.sort()
			expected.sort()
			if found != expected:
				return "%s with %s: %s, expected %s" % [rival, agenda, found, expected]
	return ""


func test_r5d_a_rival_invests_where_the_player_is_strong() -> String:
	var state := Fixtures.state("G", {
		"step": "rivals", "kem": [5, 0, 1, 0],
		"agendas": ["canto_magica", "imperium", "forbidden_arts"],
	})
	RivalTurn.act(state, "vendex", "kem", BAD)
	return _compare([
		["Kem", state.arenas.influence["kem"],
				{"player": 5, "verum": 0, "vendex": 2, "rutilis": 0}],
		["log", Fixtures.entries(state), ["vendex influence kem 1 to 2 rival:vendex"]],
		["Regard", _records(state, "regard"), [1, -1, 0]],
	])


# --- S3 ---

func test_s3a_to_s3c_the_plan() -> String:
	var rows := []
	for row: Array in [["S3a", GOOD, 1], ["S3b", BAD, 0], ["S3c", [6, 6, 6, 6], 1]]:
		var state := _acted({}, "verum", "indago", row[1])
		rows.append([row[0], _records(state, "plan"), [row[2], 0, 0]])
		rows.append([row[0] + " public", Fixtures.entries(state),
				["verum influence indago 0 to 1 rival:verum"]])
		var secret := [["roll", "verum", "rival:verum"]]
		if row[2] == 1:
			secret.append(["change", "verum", "rival:verum", "plan", 0, 1])
		rows.append([row[0] + " secret", _secret(state), secret])
	return _compare(rows)


func test_s3d_a_rival_finishes() -> String:
	var state := _acted({"plan": [4, 0, 0]}, "verum", "indago", LAST_STEP)
	return _compare([
		["plans", _records(state, "plan"), [5, 0, 0]],
		["finished", _records(state, "finished"), [true, false, false]],
		["Prestige", state.wizard.prestige, 1],
		["Regard, Evidence", [_records(state, "regard"), _records(state, "evidence")],
				[[1, -1, 0], [0, 0, 0]]],
		["votes", state.rivals.ids().map(func(id: String) -> int: return Votes.rival_votes(state, id)),
				[2, 1, 1]],
		["public", Fixtures.entries(state), [
			"verum influence indago 0 to 1 rival:verum",
			"agenda_finished verum rival:verum",
			"prestige 2 to 1 rival:verum",
		]],
		["Agenda", _of_kind(state, "agenda_finished")[0]["agenda"], "canto_magica"],
		["secret", _secret(state),
				[["roll", "verum", "rival:verum"], ["change", "verum", "rival:verum", "plan", 4, 5]]],
	])


func test_s3e_not_yet() -> String:
	var state := _acted({"plan": [4, 0, 0]}, "verum", "indago", [4, 3, 1, 1])
	return _compare([
		["S3e", [_records(state, "plan"), _records(state, "finished")],
				[[4, 0, 0], [false, false, false]]],
		["Prestige", state.wizard.prestige, 2],
	])


func test_s3f_no_prestige_to_lose() -> String:
	var state := _acted({"plan": [4, 0, 0], "prestige": 0}, "verum", "indago", LAST_STEP)
	var entry: Dictionary = state.game_log.public_entries().back()
	return _compare([
		["finished", _records(state, "finished"), [true, false, false]],
		["Prestige", state.wizard.prestige, 0],
		["entry", [entry["what"], entry["due"], entry["amount"]], ["prestige", -1, 0]],
	])


func test_s3g_two_finish() -> String:
	var state := _acted({"plan": [4, 0, 4]}, "verum", "indago", LAST_STEP)
	RivalTurn.act(state, "rutilis", "ocelots", LAST_STEP)
	return _compare([
		["finished", _records(state, "finished"), [true, false, true]],
		["Prestige", state.wizard.prestige, 0],
	])


# --- S4 ---

## Each row: the change, the dice of both sides, whether it works, Scrutiny after, and
## the player's Influence that is not as before.
func test_s4g_to_s4p_the_result() -> String:
	var three := [3, 0, 0, 0]
	var four := [4, 0, 0, 0]
	var rows := []
	for row: Array in [
		["S4g", {}, WORKS, true, 3, {"ars": 1}],
		["S4h", {}, [[4, 1, 1, 2], [6, 1, 2]], true, 3, {"ars": 1}],
		["S4i", {}, [[1, 1, 2, 3], [1, 2, 3]], true, 3, {"ars": 1}],
		["S4j", {}, [[1, 1, 2, 3], [4, 2, 3]], false, 2, {}],
		["S4k", {}, [[4, 1, 1, 2], [6, 5, 2]], false, 2, {}],
		["S4l", {"kem": three, "ars": three, "aedilis": three}, WORKS, true, 3, {"kem": 2}],
		["S4m", {"kem": [1, 0, 0, 0], "ars": four, "aedilis": four}, WORKS, true, 3, {"ars": 3}],
		["S4n", {"roth": [4, 0, 0, 6], "ars": three}, WORKS, true, 3, {"roth": 3}],
		["S4o", {"ars": [0, 0, 0, 0]}, WORKS, true, 3, {}],
		["S4p", {"scrutiny": 6}, WORKS, true, 6, {"ars": 1}],
	]:
		var state := _state(row[1])
		var expected: Dictionary = state.arenas.influence.duplicate(true)
		var log := ["roll vendex scheme:vendex"]
		for arena: String in row[5]:
			log.append("influence %s %d to %d scheme:vendex" % [
				arena, expected[arena]["player"], row[5][arena]])
			expected[arena]["player"] = row[5][arena]
		if row[3]:
			log.append("scrutiny %d to %d scheme:vendex" % [state.scrutiny.value, row[4]])
		RivalTurn.scheme(state, "vendex", row[2][0], row[2][1])
		rows.append([row[0], _of_kind(state, "roll")[0]["result"]["success"], row[3]])
		rows.append([row[0] + " Scrutiny", state.scrutiny.value, row[4]])
		rows.append([row[0] + " arenas", state.arenas.influence, expected])
		rows.append([row[0] + " log", Fixtures.entries(state), log])
		if row[0] == "S4p":
			var entry: Dictionary = state.game_log.public_entries().back()
			rows.append(["S4p entry", [entry["due"], entry["amount"]], [1, 0]])
	return _compare(rows)


## run() draws as many dice for the player as the parts add up to.
func test_s4q_to_s4v_the_players_dice() -> String:
	var foresight := {"source": "foresight", "amount": 3}
	var guarded := {"source": "stance:guarded", "amount": 2}
	var koinon := {"source": "arena:koinon", "amount": 1}
	var rows := []
	for row: Array in [
		["S4q", {}, [foresight], 3],
		["S4r", {"stance": "guarded", "next_stance": "wary"}, [foresight, guarded], 5],
		["S4s", {"stance": "wary", "next_stance": "guarded"}, [foresight], 3],
		["S4t", {"stance": "guarded", "koinon": [3, 0, 0, 0]}, [foresight, guarded, koinon], 6],
		["S4v", {"order": "indago", "apprenti": 5}, [foresight], 3],
	]:
		# Finished rivals do not invest, so nobody can take the lead from the player.
		var state := _state(row[1].merged({"finished": [true, true, true]}))
		RivalTurn.run(state)
		var roll: Dictionary = _of_kind(state, "roll")[0]
		rows.append([row[0], roll["opponent_parts"], row[2]])
		rows.append([row[0] + " dice", roll["result"]["opponent_dice"].size(), row[3]])
		rows.append([row[0] + " busy", state.wizard.busy, 0])
	return _compare(rows)


func test_s4u_the_lead_is_lost_first() -> String:
	var state := _acted({"koinon": [3, 0, 2, 0]}, "vendex", "koinon", BAD)
	RivalTurn.scheme(state, "vendex", WORKS[0], WORKS[1])
	return _compare([["parts", _of_kind(state, "roll")[0]["opponent_parts"],
			[{"source": "foresight", "amount": 3}]]])


func test_r7g_the_koinon_against_a_scheme() -> String:
	var rows := []
	for row: Array in [["led", 3, 4], ["not led", 2, 3]]:
		var state := Fixtures.state("G", {
			"step": "rivals", "koinon": [row[1], 0, 0, 0], "finished": [true, true, true],
		})
		RivalTurn.run(state)
		rows.append([row[0], _of_kind(state, "roll")[0]["result"]["opponent_dice"].size(), row[2]])
	return _compare(rows)


func test_r8g_the_lead_as_it_is_after_the_investment() -> String:
	var state := Fixtures.state("G", {"step": "rivals", "koinon": [3, 0, 2, 0]})
	RivalTurn.act(state, "vendex", "koinon", BAD)
	var numbers: Dictionary = state.arenas.influence["koinon"].duplicate()
	RivalTurn.scheme(state, "vendex", [1, 1, 1, 1], [4, 1, 1])
	return _compare([
		["Koinon", numbers, {"player": 3, "verum": 0, "vendex": 3, "rutilis": 0}],
		["dice", _of_kind(state, "roll")[0]["result"]["opponent_dice"], [4, 1, 1]],
	])


# --- S5 ---

func test_s5_one_worked_step_7() -> String:
	var state := _state({
		"season": 5, "stance": "guarded", "agenda": "grand_councilor",
		"agendas": ["forbidden_arts", "imperium", "canto_magica"],
		"plan": [4, 2, 3], "regard": [-1, -1, 1], "prestige": 3, "scrutiny": 2,
		"kem": [3, 0, 1, 0], "roth": [0, 0, 2, 0], "ithgar": [0, 0, 1, 0],
		"koinon": [2, 0, 0, 0], "ocelots": [0, 3, 0, 0], "indago": [0, 0, 0, 2],
		"verum": [0, 2, 0, 0], "ars": [3, 0, 0, 2], "vendex": [0, 1, 2, 0],
		"rutilis": [0, 0, 0, 2],
	})
	var expected := state.snapshot()
	RivalTurn.act(state, "verum", "ocelots", [4, 6, 2, 5])
	RivalTurn.act(state, "vendex", "kem", [1, 4, 3, 2])
	RivalTurn.act(state, "rutilis", "indago", [5, 5, 1, 3])
	var schemer := state.rivals.schemer()
	RivalTurn.scheme(state, schemer, [4, 2, 6, 1], [5, 3, 1, 4, 2])

	expected["rivals"][0]["plan"] = 5
	expected["rivals"][0]["finished"] = true
	expected["rivals"][2]["plan"] = 4
	var influence: Dictionary = expected["arenas"]["influence"]
	influence["ocelots"]["verum"] = 4
	influence["kem"]["vendex"] = 2
	influence["indago"]["rutilis"] = 3
	influence["kem"]["player"] = 2
	expected["wizard"]["prestige"] = 2
	expected["scrutiny"]["value"] = 3
	var found := state.snapshot()
	for list: String in ["log", "secret_log"]:
		expected.erase(list)
		found.erase(list)

	var roll: Dictionary = _of_kind(state, "roll")[0]
	var shown := state.rivals.public_part(state)
	return _compare([
		["schemer", schemer, "verum"],
		["state", found, expected],
		["public", Fixtures.entries(state), [
			"verum influence ocelots 3 to 4 rival:verum",
			"agenda_finished verum rival:verum",
			"prestige 3 to 2 rival:verum",
			"vendex influence kem 1 to 2 rival:vendex",
			"rutilis influence indago 2 to 3 rival:rutilis",
			"roll verum scheme:verum",
			"influence kem 3 to 2 scheme:verum",
			"scrutiny 2 to 3 scheme:verum",
		]],
		["Agenda", _of_kind(state, "agenda_finished")[0]["agenda"], "forbidden_arts"],
		["roll", [roll["result"]["success"], roll["result"]["successes"], roll["result"]["difficulty"],
				roll["opponent"]], [true, 2, 2, "player"]],
		["secret", _secret(state), [
			["roll", "verum", "rival:verum"],
			["change", "verum", "rival:verum", "plan", 4, 5],
			["roll", "vendex", "rival:vendex"],
			["roll", "rutilis", "rival:rutilis"],
			["change", "rutilis", "rival:rutilis", "plan", 3, 4],
		]],
		["shown", shown.map(func(rival: Dictionary) -> String: return rival["agenda"]),
				["forbidden_arts", "", ""]],
		["no plan", shown.any(func(rival: Dictionary) -> bool: return rival.has("plan")), false],
	])


# --- K3 ---

func test_k3c_the_public_log_does_not_depend_on_the_plans() -> String:
	var states := []
	for dice: Array in [[6, 6, 6, 6], [1, 1, 1, 1]]:
		var state := _acted({}, "verum", "indago", dice)
		RivalTurn.act(state, "vendex", "koinon", dice)
		RivalTurn.act(state, "rutilis", "ocelots", dice)
		RivalTurn.scheme(state, "vendex", WORKS[0], WORKS[1])
		states.append(state)
	return _compare([
		["plans", [_records(states[0], "plan"), _records(states[1], "plan")], [[1, 1, 1], [0, 0, 0]]],
		["public", states[0].game_log.public_entries(), states[1].game_log.public_entries()],
		["secret", states[0].game_log.secret_entries() == states[1].game_log.secret_entries(), false],
	])


func test_k3d_the_parts_are_logged() -> String:
	var state := _state({"stance": "guarded", "next_stance": "wary"})
	RivalTurn.scheme(state, "vendex", GOOD, [5, 3, 1, 4, 2])
	var roll: Dictionary = _of_kind(state, "roll")[0]
	return _compare([
		["parts", roll["opponent_parts"],
				[{"source": "foresight", "amount": 3}, {"source": "stance:guarded", "amount": 2}]],
		["faces", roll["result"]["opponent_dice"], [5, 3, 1, 4, 2]],
		["who", [roll["who"], roll["opponent"], roll["why"]], ["vendex", "player", "scheme:vendex"]],
	])


func test_k3e_a_scheme_that_fails() -> String:
	var state := _state()
	RivalTurn.scheme(state, "vendex", [1, 1, 2, 3], [4, 2, 3])
	return _compare([
		["log", Fixtures.entries(state), ["roll vendex scheme:vendex"]],
		["success", _of_kind(state, "roll")[0]["result"]["success"], false],
	])


# --- Helpers ---

## Fixture V at the step in which the rivals act.
func _state(changes: Dictionary = {}) -> GameState:
	return Fixtures.state("V", {"step": "rivals"}.merged(changes, true))


## The same after one rival has acted.
func _acted(changes: Dictionary, rival: String, arena: String, dice: Array) -> GameState:
	var state := _state(changes)
	RivalTurn.act(state, rival, arena, dice)
	return state


func _faces(rng: RandomNumberGenerator, count: int) -> Array:
	var faces := []
	for i in count:
		faces.append(rng.randi_range(1, 6))
	return faces


## One field of all three rivals.
func _records(state: GameState, field: String) -> Array:
	return state.rivals.records.map(func(record: Dictionary) -> Variant: return record[field])


func _influence(state: GameState, who: String, arenas: Array) -> Array:
	return arenas.map(func(arena: String) -> int: return state.arenas.of(who, arena))


## The public entries of one kind.
func _of_kind(state: GameState, kind: String) -> Array:
	return state.game_log.public_entries().filter(
			func(entry: Dictionary) -> bool: return entry["kind"] == kind)


## The secret entries, as kind, who and why, and for a change what, before and after.
func _secret(state: GameState) -> Array:
	return state.game_log.secret_entries().map(func(entry: Dictionary) -> Array:
		var short := [entry["kind"], entry["who"], entry["why"]]
		if entry["kind"] == "change":
			short.append_array([entry["what"], entry["before"], entry["after"]])
		return short)


## Each row is what it is about, what was found and what was expected.
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: %s, expected %s" % row
	return ""

extends RefCounted
## The list of actions, and actions across the rules: A1c, A1d, A2a, A2c, A2e and A2f of
## hub/specs/season-and-stances.md; G7j of agendas.md; H7e of challenges.md; V1b and V1c
## of rivals.md.

const OK := {"ok": true, "reason": ""}
const ACTIONS: Array[String] = [
	"invest", "take_opportunity", "further_agenda", "assess", "court", "gather",
	"gather_allies", "public_service", "lie_low",
]


func test_a1c_once_a_season() -> String:
	var rows := []
	for success: bool in [true, false]:
		var game := _found(func(seed_value: int) -> Game:
			# More than the foundation needs, so that no scheme can take it away.
			var made := GameFixtures.game("F", {
				"step": "actions", "agenda": "canto_magica", "seed": seed_value,
				"indago": [4, 0, 0, 0], "aedilis": [4, 0, 0, 0],
			})
			made.act("further_agenda")
			return made,
			func(made: Game) -> bool: return (made.view()["agenda"]["steps"] == 1) == success)
		rows.append(["first", game.view()["done_this_season"], ["further_agenda"]])
		rows.append(["second", game.act("further_agenda"), _refused("already_done")])
		rows.append(["shown", _entry(game, "further_agenda")["reason"], "already_done"])
		for sent: Array in [["end_actions"], ["choose_stance", "wary"], ["vote", "abstain"]]:
			rows.append([sent[0], game.callv(sent[0], sent.slice(1)), OK])
		if game.view()["step"] == "diplomacy":
			rows.append(["decline", game.decline_event(), OK])
		rows.append(["skip", game.skip_delegate(), OK])
		rows.append(["next season", _entry(game, "further_agenda")["available"], true])
		rows.append(["again", game.act("further_agenda"), OK])
	return _compare(rows)


func test_a1d_nine_actions_in_order() -> String:
	var ids := []
	for entry in GameFixtures.game("F", {"step": "actions"}).actions():
		if ids.is_empty() or ids[-1] != entry["id"]:
			ids.append(entry["id"])
	return _compare([["actions", ids, ACTIONS]])


## Reading with `foresee` false leaves out two fields of each entry and changes nothing else.
func test_without_what_is_foreseen() -> String:
	var rows := []
	for changes: Dictionary in [
		{}, {"step": "stance"}, {"table": ["legions_unpaid", "koinon_price"]},
		{"agenda": "canto_magica", "foundation": true}, {"agenda": "forbidden_arts"},
		{"agenda": "imperium", "foundation": true, "steps": 4, "influence": 1},
		{"agenda": "grand_councilor", "steps": 2, "scrutiny": 0},
	]:
		var game := GameFixtures.game("N", changes)
		var before := game.snapshot()
		rows.append(["actions %s" % changes, game.actions(false), _not_foreseen(game.actions())])
		for with_all in game.table():
			with_all["entries"] = _not_foreseen(with_all["entries"])
			rows.append(["table %s" % changes, with_all in game.table(false), true])
		rows.append(["as many", game.table(false).size(), game.table().size()])
		rows.append(["state", game.snapshot(), before])
	for id: String in ["sealed_granary", "child_from_lothren"]:
		var game := GameFixtures.game("N", {"step": "diplomacy", "event": id})
		var event := game.event()
		event["entries"] = _not_foreseen(event["entries"])
		rows.append(["event " + id, game.event(false), event])
	return _compare(rows)


func test_a2a_a2e_a2f_one_reason_for_all() -> String:
	var over := GameFixtures.game("F", {"step": "actions"})
	over._state.finish("time_up_seated")
	return _compare([
		["A2a", _reasons(GameFixtures.game("F", {"step": "actions", "actions": 0})), ["no_actions"]],
		["A2e", _reasons(GameFixtures.game("F", {"step": "stance"})), ["wrong_step"]],
		["A2f", _reasons(over), ["game_over"]],
		["A2f gather", over.act("gather", "aether"), _refused("game_over")],
	])


func test_a2c_unknown() -> String:
	var game := GameFixtures.game("F", {"step": "actions"})
	var before := game.snapshot()
	return _compare([
		["prestige", game.act("gather", "prestige"), _refused("unknown")],
		["dance", game.act("dance"), _refused("unknown")],
		["state", game.snapshot(), before],
	])


## What is shown as available is accepted, and what is not is refused for that reason.
func test_the_list_and_the_command_agree() -> String:
	var changes := {
		"table": ["alisei_ledger", "device_of_ars"], "foundation": true, "agenda": "canto_magica",
		"allies": 0, "influence": 2, "resources": 10, "regard": [3, -1, 0],
	}
	var rows := []
	for entry in GameFixtures.game("K", changes).actions():
		var game := GameFixtures.game("K", changes)
		rows.append(["%s %s" % [entry["id"], entry["choice"]],
				game.act(entry["id"], entry["choice"]),
				{"ok": entry["available"], "reason": entry["reason"]}])
	return _compare(rows)


func test_agendas_g7j_no_sway_in_the_vote() -> String:
	var game := GameFixtures.game("N", {"agenda": "grand_councilor", "steps": 2})
	var before := game.snapshot()
	return _compare([
		["sway", game.sway("vendex", "for"), _refused("wrong_step")],
		["state", game.snapshot(), before],
	])


func test_challenges_h7e_the_rival_concerned_is_found_late() -> String:
	var regards := [[]]
	var game := _found(func(seed_value: int) -> Game:
		var made := GameFixtures.game("K", {"table": ["koinon_price"], "seed": seed_value})
		made.act("court", "vendex")
		made.act("court", "vendex")
		regards[0] = made.view()["rivals"].map(
				func(rival: Dictionary) -> int: return rival["regard"])
		return made,
		func(_made: Game) -> bool: return regards[0][1] == 1)
	return _compare([
		["Regard", regards[0], [1, 1, 0]],
		["take", game.act("take_opportunity", "koinon_price:0"), OK],
		["Evidence", game.view()["rivals"].map(
				func(rival: Dictionary) -> int: return rival["evidence"]), [0, 0, 1]],
	])


func test_rivals_v1b_v1c_four_dice_for_everything() -> String:
	var rows := []
	for changes: Dictionary in [{}, {"koinon": [0, 0, 3, 0], "ocelots": [0, 0, 3, 0]}]:
		var game := GameFixtures.game("V", changes)
		rows.append(["invest", game.act("invest", "vendex:1"), OK])
		game.end_actions()
		game.choose_stance("wary")
		var contest := _rolls(game.view()["log"], "action:invest")
		var scheme := _rolls(game.view()["log"], "scheme:vendex")
		var plan := _rolls(game.snapshot()["secret_log"], "rival:vendex")
		rows.append(["rolls", [contest.size(), plan.size(), scheme.size()], [1, 1, 1]])
		rows.append(["who contests", contest[0]["opponent"], "vendex"])
		rows.append(["dice", [
			contest[0]["result"]["opponent_dice"].size(),
			plan[0]["result"]["dice"].size(),
			scheme[0]["result"]["dice"].size(),
		], [4, 4, 4]])
	return _compare(rows)


# --- Helpers ---

func _not_foreseen(entries: Array) -> Array:
	for entry: Dictionary in entries:
		entry.erase("outcomes")
		entry.erase("after")
	return entries


func _entry(game: Game, id: String) -> Dictionary:
	return game.actions().filter(func(entry: Dictionary) -> bool: return entry["id"] == id)[0]


## Every reason in the list, each once. "" if something is available.
func _reasons(game: Game) -> Array:
	var reasons := {}
	for entry in game.actions():
		reasons["" if entry["available"] else entry["reason"]] = true
	return reasons.keys()


func _rolls(log: Array, why: String) -> Array:
	return log.filter(func(entry: Dictionary) -> bool:
		return entry["kind"] == "roll" and entry["why"] == why)


## What `make` gives for the first seed for which `wanted` is true of it, or null.
func _found(make: Callable, wanted: Callable) -> Game:
	var found: Array[Game] = [null]
	Fixtures.seed_where(func(seed_value: int) -> bool:
		var made: Game = make.call(seed_value)
		if wanted.call(made):
			found[0] = made
		return found[0] != null)
	return found[0]


func _refused(reason: String) -> Dictionary:
	return {"ok": false, "reason": reason}


## Each row is [what, found, expected].
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: expected %s, got %s" % [row[0], row[2], row[1]]
	return ""

extends RefCounted
## G1 and G2 of hub/specs/play-screen.md: the line for every kind of log entry. The
## entries are made up, with the fields that the specs of the rules give them.

const Shared := preload("res://tests/test_ui_library.gd")

const GATHER := "Gather Æther or Resources"

var _library: Library = Library.make(Shared.shipped_data())


# --- G1, the tables of 8.1 ---

func test_g1_things() -> String:
	var why := "action:gather"
	return _lines([
		[_change("player", "actions", 3, 2, why), "Actions left 3 to 2 (-1): %s." % GATHER],
		[_change("player", "influence", 0, 3, why), "Unused Influence 0 to 3 (+3): %s." % GATHER],
		[_change("player", "influence", 1, 4, why, "kem"),
			"Your Influence in the Kemish Lowlands 1 to 4 (+3): %s." % GATHER],
		[_change("player", "influence", 1, 2, why, "koinon"),
			"Your Influence in the Koinon 1 to 2 (+1): %s." % GATHER],
		[_change("verum", "influence", 2, 3, "motion:roads", "kem"),
			"Ilvaren's Influence in the Kemish Lowlands 2 to 3 (+1): Protect the roads of Roth."],
		[_change("player", "aether", 3, 4, why), "Æther 3 to 4 (+1): %s." % GATHER],
		[_change("player", "allies", 1, 0, why), "Allies 1 to 0 (-1): %s." % GATHER],
		[_change("player", "apprenti", 1, 2, why), "Apprenti 1 to 2 (+1): %s." % GATHER],
		[_change("player", "prestige", 2, 1, why), "Prestige 2 to 1 (-1): %s." % GATHER],
		[_change("player", "resources", 2, 4, why), "Resources 2 to 4 (+2): %s." % GATHER],
		[_change("player", "potence", 2, 3, why), "Potence 2 to 3 (+1): %s." % GATHER],
		[_change("player", "charisma", 2, 3, why), "Charisma 2 to 3 (+1): %s." % GATHER],
		[_change("player", "foresight", 2, 3, why), "Foresight 2 to 3 (+1): %s." % GATHER],
		[_change("player", "scrutiny", 2, 0, why), "Scrutiny 2 to 0 (-2): %s." % GATHER],
		[_change("player", "busy", 0, 1, why), "Busy Apprenti 0 to 1 (+1): %s." % GATHER],
		[_change("verum", "regard", 0, -1, why), "Regard of Ilvaren 0 to -1 (-1): %s." % GATHER],
		[_change("verum", "evidence", 0, 1, why), "Evidence on Ilvaren 0 to 1 (+1): %s." % GATHER],
		[_change("player", "agenda_steps", 1, 2, why),
			"Steps of your Agenda 1 to 2 (+1): %s." % GATHER],
		[_change("player", "aether_income", 0, 1, why),
			"Lasting Æther each season 0 to 1 (+1): %s." % GATHER],
	])


func test_g1_reasons() -> String:
	var rows := [
		["origin:haggle", "Haggle"],
		["order:aedilis", "Ordo Aedilis"],
		["stance:wary", "Wary"],
		["arena:kem", "you lead the Kemish Lowlands"],
		["arena:koinon", "you lead the Koinon"],
		["apprenti_return", "they are back"],
		["aether_income", "a lasting gain"],
		["motion:archive", "Open the archive"],
		["sway:verum", "you sway Ilvaren"],
		["tribunal", "the tribunal"],
		["challenge:sealed_granary", "The Sealed Granary"],
		["action:gather", GATHER],
		["action:lie_low", "Lie low"],
		["boost:gather_allies", "a boost for Gather Allies"],
		["boost:sealed_granary", "a boost for The Sealed Granary"],
		["backlash", "Backlash, two or more 1s"],
		["delegate", "an Apprenti at work"],
		["actions_ended", "you end your actions"],
		["season_end", "the season is over"],
		["rival:verum", "Ilvaren has finished"],
		["scheme:verum", "Ilvaren's scheme"],
	]
	return _lines(rows.map(func(row: Array) -> Array:
		return [_change("player", "prestige", 2, 1, row[0]), "Prestige 2 to 1 (-1): %s." % row[1]]))


func test_g1_censure_names_its_target() -> String:
	return _log_lines([
		[_motion("censure", "verum"), "You bring Censure of Ilvaren."],
		[_change("player", "prestige", 2, 1, "motion:censure"),
			"Prestige 2 to 1 (-1): Censure of Ilvaren."],
	])


func test_two_censures_each_name_their_own_target() -> String:
	return _log_lines([
		[_motion("archive"), "On the table: Open the archive."],
		[_motion("censure", "verum"), "You bring Censure of Ilvaren."],
		[_change("verum", "evidence", 2, 0, "motion:censure"),
			"Evidence on Ilvaren 2 to 0 (-2): Censure of Ilvaren."],
		[_vote("censure", 3, 1, true, "verum"), "Censure of Ilvaren: 3 for, 1 against. It passes."],
		[_change("player", "prestige", 1, 3, "motion:censure"),
			"Prestige 1 to 3 (+2): Censure of Ilvaren."],
		[_motion("levy"), "On the table: Levy the Orders."],
		[_motion("censure", "vendex"), "You bring Censure of Hesh-Karu."],
		[_change("player", "prestige", 3, 2, "motion:censure"),
			"Prestige 3 to 2 (-1): Censure of Hesh-Karu."],
		[_vote("censure", 1, 2, false, "vendex"), "Censure of Hesh-Karu: 1 for, 2 against. It fails."],
	])


func test_g1_less_than_was_due() -> String:
	return _lines([
		[_change("player", "aether", 10, 10, "aether_income", "", 1),
			"Æther stays 10 (0 of +1): a lasting gain."],
		[_change("player", "scrutiny", 0, 0, "stance:respite", "", -1),
			"Scrutiny stays 0 (0 of -1): Respite."],
		[_change("verum", "regard", -2, -3, "motion:honour", "", -2),
			"Regard of Ilvaren -2 to -3 (-1 of -2): Honour a colleague."],
	])


func test_g1_a_rivals_own_investment() -> String:
	return _lines([
		[_change("verum", "influence", 2, 3, "rival:verum", "indago"),
			"Ilvaren puts 1 Influence into Ordo Indago: 2 to 3."],
		[_change("verum", "influence", 10, 10, "rival:verum", "indago", 1),
			"Ilvaren puts 1 Influence into Ordo Indago, where they can have no more: 10."],
	])


# --- G1, the table of 8.2 ---

func test_g1_rolls() -> String:
	var scheme := {"opponent": "player", "opponent_parts": [{"source": "foresight", "amount": 3}]}
	var helped := {"opponent": "player", "opponent_parts": [
		{"source": "foresight", "amount": 1}, {"source": "stance:guarded", "amount": 2},
		{"source": "arena:koinon", "amount": 1},
	]}
	var least := {"opponent": "player", "opponent_parts": [
		{"source": "foresight", "amount": 1}, {"source": "order:ars", "amount": -2},
		{"source": "minimum", "amount": 2},
	]}
	return _lines([
		[_roll("player", "action:court", "charisma", [4, 5, 1], 2, 0.5),
			"You roll Charisma: 4, 5, 1. 2 successes of 2 needed, a chance of 50%: it works."],
		[_roll("player", "action:court", "magery", [4, 1, 1], 2, 0.005),
			"You roll Magery: 4, 1, 1. 1 success of 2 needed, a chance of <1%: it fails."],
		[_roll("player", "action:invest", "charisma", [4, 5, 1], 1, 0.5, [6, 2, 1, 1],
				{"opponent": "rutilis"}),
			"You roll Charisma: 4, 5, 1, against Casimir's 6, 2, 1, 1."
				+ " 2 successes to 1, a chance of 50%: it works."],
		[_roll("player", "action:invest", "charisma", [3, 2, 1], 1, 0.5, [6, 2, 1, 1],
				{"opponent": "rutilis"}),
			"You roll Charisma: 3, 2, 1, against Casimir's 6, 2, 1, 1."
				+ " 0 successes to 1, a chance of 50%: it fails."],
		[_roll("vendex", "scheme:vendex", "", [4, 5, 1, 2], 1, 0.77, [6, 1, 2], scheme),
			"Hesh-Karu schemes against you: 4, 5, 1, 2, against your 6, 1, 2 (Foresight 3)."
				+ " 2 successes to 1: it works."],
		[_roll("vendex", "scheme:vendex", "", [4, 1, 1, 2], 2, 0.64, [6, 5, 2, 1], helped),
			"Hesh-Karu schemes against you: 4, 1, 1, 2, against your 6, 5, 2, 1"
				+ " (Foresight 1, Guarded +2, the Koinon +1). 1 success to 2: it fails."],
		[_roll("vendex", "scheme:vendex", "", [1, 1, 1, 2], 0, 0.97, [1], least),
			"Hesh-Karu schemes against you: 1, 1, 1, 2, against your 1"
				+ " (Foresight 1, Ordo Ars -2, at least one die +2). 0 successes to 0: it works."],
	])


func test_g1_investments() -> String:
	return _lines([
		[_invest("roth", 3, "", true, 3, 0), "You invest 3 in Roth: 3 go in."],
		[_invest("koinon", 3, "", true, 1, 2), "You invest 3 in the Koinon: 1 goes in, 2 are wasted."],
		[_invest("roth", 3, "rutilis", false, 1, 2),
			"You invest 3 in Roth, against Casimir, and lose: 1 goes in, 2 are wasted."],
		[_invest("roth", 1, "rutilis", false, 0, 1),
			"You invest 1 in Roth, against Casimir, and lose: 0 go in, 1 is wasted."],
		[_invest("roth", 3, "rutilis", true, 3, 0),
			"You invest 3 in Roth, against Casimir, and win: 3 go in."],
	])


func test_g1_the_council() -> String:
	return _lines([
		[_motion("archive"), "On the table: Open the archive."],
		[_motion("censure", "verum"), "You bring Censure of Ilvaren."],
		[_vote("archive", 2, 1, true), "Open the archive: 2 for, 1 against. It passes."],
		[_vote("archive", 1, 1, false), "Open the archive: 1 for, 1 against. It fails."],
		[_entry("tribunal", "player", "tribunal", {"survived": 0}),
			"A tribunal: shall you be expelled?"],
		[_verdict(1, 1, false), "The Council votes 1 to 1 on expelling you. You stay."],
		[_verdict(2, 1, true), "The Council votes 2 to 1 to expel you."],
	])


func test_a_vote_for_grand_councilor() -> String:
	var why := "action:further_agenda"
	return _lines([
		[_vote("grand_councilor", 4, 1, true, "", why),
			"Grand Councilor: 4 for, 1 against. It passes."],
		[_vote("grand_councilor", 3, 0, false, "", why),
			"Grand Councilor: 3 for, 0 against. It fails."],
	])


## The same sway is told differently at a motion and at a tribunal.
func test_g1_sways() -> String:
	return _log_lines([
		[_motion("archive"), "On the table: Open the archive."],
		[_sway("verum", 0, 1), "Ilvaren's lean 0 to +1."],
		[_entry("tribunal", "player", "tribunal", {"survived": 0}),
			"A tribunal: shall you be expelled?"],
		[_change("player", "influence", 3, 2, "sway:verum"),
			"Unused Influence 3 to 2 (-1): you sway Ilvaren."],
		[_sway("verum", 1, 0), "Ilvaren will abstain."],
		[_motion("levy"), "On the table: Levy the Orders."],
		[_sway("verum", 1, 0), "Ilvaren's lean +1 to 0."],
		[_sway("vendex", -1, -2), "Hesh-Karu's lean -1 to -2."],
	])


func test_g1_challenges() -> String:
	return _lines([
		[_challenge("challenge_drawn", "sealed_granary"), "The Sealed Granary."],
		[_challenge("challenge_declined", "sealed_granary"), "You decline: The Sealed Granary."],
		[_challenge("challenge_done", "sealed_granary", {"approach": 0, "success": true}),
			"The Sealed Granary, \"Unpick whatever is in the walls\": it works."],
		[_challenge("challenge_done", "sealed_granary", {"approach": 1, "success": false}),
			"The Sealed Granary, \"Carry the grain out yourselves, quickly\": it fails."],
		[_challenge("challenge_lost", "alisei_ledger"), "Gone from the table: The Second Ledger."],
	])


func test_g1_stance_agendas_and_ending() -> String:
	var why := "action:further_agenda"
	return _lines([
		[_entry("stance", "player", "stance:wary", {"stance": "wary"}), "Your Stance is Wary."],
		[_entry("agenda_offered", "player", "agenda:offer", {"offered": ["canto_magica", "imperium"]}),
			"You are offered Canto Magica and Imperium."],
		[_entry("agenda_chosen", "player", "agenda:offer", {"agenda": "imperium"}),
			"You choose Imperium."],
		[_entry("agenda_completed", "player", why, {"agenda": "imperium", "region": "roth"}),
			"You complete Imperium, in Roth."],
		[_entry("agenda_completed", "player", why, {"agenda": "canto_magica", "region": ""}),
			"You complete Canto Magica."],
		[_entry("learned", "verum", "action:assess", {"what": "agenda_kind", "value": "scholarly"}),
			"What Ilvaren wants is Scholarly."],
		[_entry("learned", "verum", "action:assess", {"what": "agenda", "value": "canto_magica"}),
			"Ilvaren is working on Canto Magica."],
		[_entry("agenda_finished", "verum", "rival:verum", {"agenda": "canto_magica"}),
			"Ilvaren has finished what they were doing. It was Canto Magica."
				+ " They have a second vote."],
		[_entry("ending", "player", "ending:time_up_seated", {"ending": "time_up_seated"}),
			"The game ends: Still at the table."],
	])


# --- G2 ---

func test_g2_gathering_at_nine_aether() -> String:
	return _log_lines([
		[_change("player", "actions", 3, 2, "action:gather"),
			"Actions left 3 to 2 (-1): Gather Æther or Resources."],
		[_change("player", "aether", 9, 10, "action:gather", "", 3),
			"Æther 9 to 10 (+1 of +3): Gather Æther or Resources."],
	])


# --- the rest ---

func test_headings() -> String:
	for row: Array in [[0, "Before the first season"], [1, "Season 1"], [8, "Season 8"]]:
		if LogLines.heading(row[0]) != row[1]:
			return _differs("season %d" % row[0], LogLines.heading(row[0]), row[1])
	return ""


func test_unknown_ids_are_shown_and_reported() -> String:
	# Entry, the id, the line.
	var rows := [
		[_entry("odd_kind", "player", "tribunal"), "odd_kind", "odd_kind"],
		[_change("player", "odd_what", 1, 2, "tribunal"), "odd_what",
			"odd_what 1 to 2 (+1): the tribunal."],
		[_change("player", "aether", 1, 2, "odd_why"), "odd_why", "Æther 1 to 2 (+1): odd_why."],
		[_change("player", "aether", 1, 2, "odd_group:kem"), "odd_group:kem",
			"Æther 1 to 2 (+1): odd_group:kem."],
		[_change("player", "aether", 1, 2, "challenge:odd_id"), "odd_id", "Æther 1 to 2 (+1): odd_id."],
		[_change("player", "aether", 1, 2, "action:odd_id"), "odd_id", "Æther 1 to 2 (+1): odd_id."],
		[_change("player", "aether", 1, 2, "boost:odd_id"), "odd_id",
			"Æther 1 to 2 (+1): a boost for odd_id."],
		[_entry("learned", "verum", "action:assess", {"what": "odd_what", "value": 3}),
			"odd_what", "odd_what"],
		[_roll("verum", "odd_why", "", [4], 1, 0.5), "odd_why", "odd_why"],
	]
	for row: Array in rows:
		var got := [""]
		var errors := Shared.errors_of(func() -> void:
			got[0] = LogLines.line(_library, [row[0]], 0))
		if got[0] != row[2]:
			return _differs(row[1], got[0], row[2])
		if errors.size() != 1 or not errors[0].contains(row[1]):
			return "%s: expected one error with the id, got %s" % [row[1], errors]
	return ""


func test_a_censure_that_was_never_brought_is_reported() -> String:
	var entries := [_change("player", "prestige", 2, 1, "motion:censure")]
	var errors := Shared.errors_of(func() -> void: LogLines.line(_library, entries, 0))
	return "" if errors.any(func(text: String) -> bool: return text.contains("no Censure")) \
			else "no error, got %s" % [errors]


# --- helpers ---

## Each row is an entry and its line, each in a log of its own.
func _lines(rows: Array) -> String:
	for row: Array in rows:
		var failure := _log_lines([row])
		if failure != "":
			return failure
	return ""


## The rows together are one log. Also looks for errors, for what no line may have,
## and for any change to the entries.
func _log_lines(rows: Array) -> String:
	var entries := rows.map(func(row: Array) -> Dictionary: return row[0])
	var before := entries.duplicate(true)
	var got: Array[String] = []
	var errors := Shared.errors_of(func() -> void:
		for i in entries.size():
			got.append(LogLines.line(_library, entries, i)))
	if errors != []:
		return "errors: %s" % [errors]
	if entries != before:
		return "the entries were changed: %s" % [entries]
	for i in rows.size():
		if got[i] != rows[i][1]:
			return _differs("entry %d" % i, got[i], rows[i][1])
		for forbidden: String in ["{", "}", "_", ": .", "  "]:
			if got[i].contains(forbidden):
				return "'%s' has '%s'" % [got[i], forbidden]
	return ""


func _differs(what: String, got: Variant, wanted: Variant) -> String:
	return "%s: expected %s, got %s" % [what, wanted, got]


func _entry(kind: String, who: String, why: String, extra: Dictionary = {}) -> Dictionary:
	var entry := {"kind": kind, "season": 2, "step": "actions", "who": who, "why": why}
	entry.merge(extra)
	return entry


## Without `due`, all that was due happened.
func _change(who: String, what: String, before: int, after: int, why: String,
		where: String = "", due: int = 0) -> Dictionary:
	return _entry("change", who, why, {
		"what": what, "where": where, "before": before, "after": after,
		"amount": after - before, "due": due if due != 0 else after - before,
	})


## The result has the fields of R10 in dice-and-boosts.md. It is opposed if there are
## dice against it.
func _roll(who: String, why: String, trait_id: String, dice: Array, difficulty: int,
		chance: float, opponent_dice: Array = [], extra: Dictionary = {}) -> Dictionary:
	var successes := dice.filter(func(face: int) -> bool: return face >= 4).size()
	var ones := dice.count(1)
	var fields := {"result": {
		"kind": "ordinary" if opponent_dice.is_empty() else "opposed", "trait_id": trait_id,
		"success": successes >= difficulty, "dice": dice, "successes": successes,
		"difficulty": difficulty, "opponent_dice": opponent_dice, "ones": ones,
		"backlash": trait_id == "magery" and ones >= 2, "chance": chance,
		"boosts": 0, "boost_background": "", "spent": 0, "made_busy": 0,
	}}
	fields.merge(extra)
	return _entry("roll", who, why, fields)


func _invest(arena: String, amount: int, contested_by: String, won: bool, goes_in: int,
		wasted: int) -> Dictionary:
	return _entry("invest", "player", "action:invest", {
		"arena": arena, "amount": amount, "contested_by": contested_by, "won": won,
		"goes_in": goes_in, "wasted": wasted,
	})


func _motion(motion: String, target: String = "") -> Dictionary:
	return _entry("motion", "player" if motion == "censure" else "", "motion:" + motion,
		{"motion": motion, "target": target})


func _vote(motion: String, votes_for: int, votes_against: int, passes: bool,
		target: String = "", why: String = "") -> Dictionary:
	return _entry("vote", "", why if why != "" else "motion:" + motion, {
		"motion": motion, "target": target, "ballots": [],
		"votes_for": votes_for, "votes_against": votes_against, "passes": passes,
	})


func _sway(rival: String, before: int, after: int) -> Dictionary:
	return _entry("sway", rival, "sway:" + rival, {"before": before, "after": after})


func _verdict(votes_for: int, votes_against: int, expelled: bool) -> Dictionary:
	return _entry("verdict", "player", "tribunal", {
		"ballots": [], "votes_for": votes_for, "votes_against": votes_against, "expelled": expelled,
	})


func _challenge(kind: String, challenge: String, extra: Dictionary = {}) -> Dictionary:
	var fields := {"challenge": challenge}
	fields.merge(extra)
	return _entry(kind, "player", "challenge:" + challenge, fields)

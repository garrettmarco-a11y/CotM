extends RefCounted
## B4 and B5 of hub/specs/play-screen.md: amounts, effects and reasons in words.
## What the rules would report is written out by hand.

const Shared := preload("res://tests/test_ui_library.gd")

var _library: Library = Library.make(Shared.shipped_data())


# --- B4 ---

func test_b4_amounts() -> String:
	# Id, number, arena, rival, words. -1 is left out where the id cannot be a loss.
	var rows := [
		["aether", 1, "", "", "+1 Æther"],
		["aether", 2, "", "", "+2 Æther"],
		["aether", -1, "", "", "-1 Æther"],
		["prestige", 1, "", "", "+1 Prestige"],
		["prestige", 2, "", "", "+2 Prestige"],
		["prestige", -1, "", "", "-1 Prestige"],
		["apprenti", 1, "", "", "+1 Apprenti"],
		["apprenti", 2, "", "", "+2 Apprenti"],
		["apprenti", -1, "", "", "-1 Apprenti"],
		["allies", 1, "", "", "+1 Ally"],
		["allies", 2, "", "", "+2 Allies"],
		["allies", -1, "", "", "-1 Ally"],
		["allies", -2, "", "", "-2 Allies"],
		["resources", 1, "", "", "+1 Resource"],
		["resources", 2, "", "", "+2 Resources"],
		["resources", -1, "", "", "-1 Resource"],
		["influence", 1, "", "", "+1 unused Influence"],
		["influence", 2, "", "", "+2 unused Influence"],
		["influence", -1, "", "", "-1 unused Influence"],
		["invest", 1, "kem", "", "+1 Influence in the Kemish Lowlands"],
		["invest", 2, "koinon", "", "+2 Influence in the Koinon"],
		["invest", 3, "vendex", "", "+3 Influence in Ordo Vendex"],
		["invest", -1, "ithgar", "", "-1 Influence in Ithgar"],
		["scrutiny", 1, "", "", "+1 Scrutiny"],
		["scrutiny", 2, "", "", "+2 Scrutiny"],
		["scrutiny", -1, "", "", "-1 Scrutiny"],
		["regard", 1, "", "verum", "+1 Regard with Ilvaren"],
		["regard", 2, "", "vendex", "+2 Regard with Hesh-Karu"],
		["regard", -1, "", "rutilis", "-1 Regard with Casimir"],
		["clue", 1, "", "verum", "+1 Evidence on Ilvaren"],
		["clue", 2, "", "verum", "+2 Evidence on Ilvaren"],
		["aether_income", 1, "", "", "+1 Æther every season from now on"],
		["aether_income", 2, "", "", "+2 Æther every season from now on"],
		["agenda_steps", 1, "", "", "1 step of your Agenda done"],
		["agenda_steps", 2, "", "", "2 steps of your Agenda done"],
		["agenda_completed", 1, "", "", "Your Agenda is completed, and the game ends"],
		["foresight_dice", 1, "", "", "+1 die on Foresight"],
		["foresight_dice", 2, "", "", "+2 dice on Foresight"],
		["foresight_dice", -1, "", "", "-1 die on Foresight"],
		["potence_dice", 1, "", "", "+1 die on Potence"],
		["potence_dice", 2, "", "", "+2 dice on Potence"],
		["potence_dice", -1, "", "", "-1 die on Potence"],
	]
	return _without_errors(func() -> String:
		for row: Array in rows:
			var got := Words.amount(_library, row[0], row[1], row[2], row[3])
			if got != row[4]:
				return _differs("%s %d" % [row[0], row[1]], got, row[4])
		return "")


func test_b4_prices_and_what_is_given() -> String:
	return _rows_without_errors(func() -> Array: return [
		["3 Influence", Words.price(_library, {"influence": 3}), "3 unused Influence"],
		["1 Influence", Words.price(_library, {"influence": 1}), "1 unused Influence"],
		["1 action", Words.price(_library, {}, 1), "1 action"],
		["2 actions", Words.price(_library, {}, 2), "2 actions"],
		["whole price", Words.price(_library, {"influence": 2, "allies": 1, "aether": 1}, 1),
			"1 action, 2 unused Influence, 1 Ally, 1 Æther"],
		["plural", Words.price(_library, {"allies": 2, "resources": 2}), "2 Allies, 2 Resources"],
		["singular", Words.price(_library, {"resources": 1, "prestige": 1}),
			"1 Resource, 1 Prestige"],
		["Scrutiny is gained", Words.price(_library, {"aether": 1, "scrutiny": 2}),
			"1 Æther, +2 Scrutiny"],
		["no price", Words.price(_library, {}), "Nothing"],
		["effects", Words.effects(_library, {"prestige": 1, "invest": 2}, "kem"),
			"+1 Prestige, +2 Influence in the Kemish Lowlands"],
		["effects with a rival", Words.effects(_library, {"clue": 1, "regard": -1}, "", "verum"),
			"+1 Evidence on Ilvaren, -1 Regard with Ilvaren"],
		["no effects", Words.effects(_library, {}), "Nothing"],
		["an effect of 0", Words.effects(_library, {"aether": 0}), "Nothing"],
		["dice", Words.dice_on(_library, "charisma", -1), "-1 die on Charisma"],
	])


func test_b4_effects_of_motions() -> String:
	var in_ithgar := {"what": "influence", "where": "ithgar", "who": "present"}
	var in_roth := {"what": "influence", "where": "roth", "who": "most"}
	var careful := {"what": "scrutiny", "at_least": 2}
	var highest := {"what": "regard", "who": "highest"}
	# Effect, amount, words.
	var rows := [
		[in_ithgar, 1, "Everyone with Influence in Ithgar gains 1 there"],
		[in_ithgar, 2, "Everyone with Influence in Ithgar gains 2 there"],
		[in_ithgar, -1, "Everyone with Influence in Ithgar loses 1 there"],
		[in_roth, 1, "Whoever has most Influence in Roth gains 1 there"],
		[in_roth, 2, "Whoever has most Influence in Roth gains 2 there"],
		[in_roth, -1, "Whoever has most Influence in Roth loses 1 there"],
		[careful, 1, "+1 Scrutiny if you have 2 or more"],
		[careful, 2, "+2 Scrutiny if you have 2 or more"],
		[careful, -1, "-1 Scrutiny if you have 2 or more"],
		[highest, 1, "+1 Regard with the colleague who likes you most"],
		[highest, 2, "+2 Regard with the colleague who likes you most"],
		[highest, -1, "-1 Regard with the colleague who likes you most"],
		[{"what": "scrutiny"}, 1, "+1 Scrutiny"],
		[{"what": "allies"}, 1, "+1 Ally"],
		[{"what": "resources"}, -1, "-1 Resource"],
		[{"what": "aether"}, 2, "+2 Æther"],
	]
	return _rows_without_errors(func() -> Array:
		var results := []
		for row: Array in rows:
			var effect: Dictionary = row[0].merged({"amount": row[1]})
			results.append([str(effect), Words.motion_effects(_library, [effect]), row[2]])
		return results)


func test_b4_the_shipped_motions_and_censure() -> String:
	var expected := {
		"envoys": "Everyone with Influence in Ithgar gains 1 there",
		"levy": "-1 Resource, +1 Prestige",
		"inquiry": "+1 Scrutiny if you have 2 or more",
		"archive": "+2 Æther",
		"roads": "Whoever has most Influence in Roth gains 1 there",
		"apprentices": "+1 Apprenti",
		"vault": "+1 Æther, +1 Scrutiny",
		"honour": "+1 Regard with the colleague who likes you most, +1 Prestige",
	}
	var motions: Array = Shared.shipped_data()["motions"]["motions"]
	if motions.size() != expected.size():
		return "there are %d motions" % motions.size()
	return _rows_without_errors(func() -> Array:
		var results := [["censure", Words.censure_effects(_library, "verum"),
			"Their plan goes back by up to 2. +2 Prestige. -2 Regard with Ilvaren"]]
		for motion: Dictionary in motions:
			results.append([motion["id"], Words.motion_effects(_library, motion["effects"]),
				expected[motion["id"]]])
		return results)


# --- B5 ---

## Id, place, facts, sentence.
const REASON_ROWS := [
	["game_over", "", {}, "The game is over."],
	["wrong_step", "", {}, "You can do this when you take your actions."],
	["no_actions", "", {}, "You have no actions left this season."],
	["already_done", "", {}, "You have already worked on your Agenda this season."],
	["at_limit", "gather", {"what": "aether"}, "You have 10 Æther, and can have no more."],
	["at_limit", "gather", {"what": "resources"}, "You have 10 Resources, and can have no more."],
	["at_limit", "gather_allies", {"what": "allies"}, "You have 10 Allies, and can have no more."],
	["at_limit", "public_service", {"what": "prestige"},
		"You have 10 Prestige, and can have no more."],
	["at_limit", "delegate", {"what": "aether"}, "You have 10 Æther, and can have no more."],
	["at_limit", "delegate", {"what": "resources"},
		"You have 10 Resources, and can have no more."],
	["at_limit", "invest", {"arena": "kem"}, "You have 10 Influence in the Kemish Lowlands, and can have no more."],
	["at_limit", "invest", {"arena": "ocelots"},
		"You have 10 Influence in the Obsidian Ocelots, and can have no more."],
	["at_limit", "court", {"rival": "verum"}, "Ilvaren could not like you better."],
	["no_scrutiny", "", {}, "Nobody is watching you. Your Scrutiny is 0."],
	["no_influence", "", {}, "You have no unused Influence."],
	["not_enough", "", {"have": 2, "need": 3}, "You have 2 unused Influence, and this is 3."],
	["cannot_pay", "", {"missing": {"allies": 1, "influence": 2}},
		"You are short of 1 Ally and 2 unused Influence."],
	["cannot_pay", "", {"missing": {"aether": 1}}, "You are short of 1 Æther."],
	["cannot_pay", "", {"missing": {"influence": 2, "allies": 1, "aether": 1}},
		"You are short of 2 unused Influence, 1 Ally and 1 Æther."],
	["none_on_table", "", {}, "There is no opportunity on the table."],
	["finished", "assess", {"rival": "verum"},
		"Ilvaren has finished. There is nothing left to find out."],
	["finished", "censure", {"rival": "verum"},
		"Ilvaren has finished. It is too late for Censure."],
	# As `foundation` is reported, with more in it than is needed.
	["no_foundation", "canto_magica", {"met": false, "have": 1, "need": 2, "where": ["verum"]},
		"You need 2 Influence in each of 2 Orders besides your own. You have that in 1."],
	["no_foundation", "forbidden_arts", {"have": 2, "need": 3},
		"You need 3 Influence in Ordo Vendex. You have 2."],
	["no_foundation", "imperium", {"have": 3, "need": 4},
		"You need 4 Influence in one region. The most you have in any is 3."],
	["no_foundation", "grand_councilor", {"have": 3, "need": 4},
		"You need 4 Prestige. You have 3."],
	["no_foundation", "grand_councilor", {"have": 0, "need": 4},
		"You need 4 Prestige. You have 0."],
	["no_aether", "", {}, "This step costs 1 Æther, and you have none."],
	["no_resources", "", {}, "This step costs 1 Resource, and you have none."],
	["no_allies", "", {}, "This step costs 1 Ally, and you have none."],
	["no_evidence", "", {"rival": "verum", "have": 1},
		"You need 2 Evidence on Ilvaren. You have 1."],
	["no_prestige", "", {}, "Censure costs 1 Prestige, and you have none."],
	["already_brought", "", {}, "You have already brought Censure."],
	["already_swayed", "", {}, "Censure has to be brought before you sway anyone."],
	["tribunal", "", {}, "There is a tribunal this season, and no motion."],
	["no_tribunal", "", {}, "There is no tribunal this season."],
	["is_target", "", {"rival": "verum"},
		"Ilvaren is the one being censured, and will not be moved."],
	["no_sways_left", "", {}, "You have swayed twice, which is all there is time for."],
	["no_effect", "motion", {"rival": "verum"}, "Ilvaren already leans that way."],
	["no_effect", "tribunal", {"rival": "verum"}, "Ilvaren does not vote to expel you."],
	["none_held", "delegate", {}, "You have no Apprenti."],
	["none_held", "boost", {"what": "allies"}, "You have no Allies to add."],
	["none_held", "boost", {"what": "apprenti"}, "You have no Apprenti to add."],
	["all_busy", "delegate", {}, "All your Apprenti are busy until next season."],
	["all_busy", "boost", {}, "All your Apprenti are busy until next season."],
	["needed_for_price", "boost", {"what": "aether"}, "What Æther you have goes on the price."],
	["needed_for_price", "boost", {"what": "allies"}, "What Allies you have go on the price."],
	["not_allowed", "boost", {}, "Nothing can be added to this roll."],
]


func test_b5_every_reason_in_every_place() -> String:
	return _without_errors(func() -> String:
		for row: Array in REASON_ROWS:
			var what := "%s at '%s'" % [row[0], row[1]]
			var got := Words.reason(_library, row[0], row[1], row[2])
			if got != row[3]:
				return _differs(what, got, row[3])
			if got.contains("{") or got.contains("}") or got.contains("_"):
				return "%s has a brace or an id: %s" % [what, got]
			# "tribunal" and "finished" are also ordinary words of their sentences.
			if row[0] not in ["tribunal", "finished"] and got.contains(row[0]):
				return "%s has the id in it: %s" % [what, got]
		return "")


## Every id in the table of 3.3 of the spec, and every place in words.gd, has a row.
func test_b5_no_reason_is_left_out() -> String:
	var ids := {}
	var places := {}
	for row: Array in REASON_ROWS:
		ids[row[0]] = true
		places["%s/%s" % [row[0], row[1]]] = true
	var spec := FileAccess.get_file_as_string(Shared.SCREEN_SPEC)
	var table := spec.get_slice("### 3.3", 1).get_slice("| Reason id |", 1).get_slice("\n\n", 0)
	var in_spec := 0
	var id_pattern := RegEx.create_from_string("`(\\w+)`")
	for line in table.split("\n"):
		for found in id_pattern.search_all(line.get_slice("|", 1)):
			var id := found.get_string(1)
			in_spec += 1
			if not ids.has(id) and not places.has("no_foundation/" + id):
				return "%s is in the spec and has no row" % id
	if in_spec < 35:
		return "only %d ids were found in the spec" % in_spec
	for id: String in Words.REASONS:
		if not ids.has(id):
			return "%s is in words.gd and has no row" % id
		if Words.REASONS[id] is Dictionary:
			for place: String in Words.REASONS[id]:
				if not places.has("%s/%s" % [id, place]):
					return "%s at %s is in words.gd and has no row" % [id, place]
	return ""


# --- names and chances ---

func test_names_that_are_in_no_data_file() -> String:
	return _rows_without_errors(func() -> Array: return [
		["Stances", Balance.STANCES.keys().map(Words.stance),
			["Respite", "Studious", "Guarded", "Wary", "Aggressive"]],
		["steps", ["income", "council", "diplomacy", "delegate", "actions", "stance", "rivals"]
				.map(Words.step),
			["Income", "Council", "Diplomacy", "Delegate", "Actions", "Stance", "Rivals"]],
		["actions", ["invest", "take_opportunity", "further_agenda", "assess", "court", "gather",
				"gather_allies", "public_service", "lie_low"].map(Words.action),
			["Invest", "Take an opportunity", "Further your Agenda", "Assess a rival",
				"Court a rival", "Gather Æther or Resources", "Gather Allies",
				"Do a public service", "Lie low"]],
		["kinds", ["scholarly", "actuative"].map(Words.agenda_kind), ["Scholarly", "Actuative"]],
		["terms", ["influence", "scrutiny", "regard", "evidence", "clue"].map(Words.term),
			["Influence", "Scrutiny", "Regard", "Evidence", "Evidence"]],
	])


func test_chances() -> String:
	return _rows_without_errors(func() -> Array: return [
		["none", Words.chance(0.0), "0%"],
		["tiny", Words.chance(0.001), "<1%"],
		["5 of 16", Words.chance(0.3125), "31%"],
		["a half", Words.chance(0.5), "50%"],
		["nearly all", Words.chance(0.999), ">99%"],
		["all", Words.chance(1.0), "100%"],
	])


# --- mistakes of the caller ---

func test_an_id_without_words_is_shown_and_reported() -> String:
	var calls := {
		"stance": Words.stance,
		"step": Words.step,
		"action": Words.action,
		"agenda_kind": Words.agenda_kind,
		"term": Words.term,
		"amount": func(id: String) -> String: return Words.amount(_library, id, 1),
		"effects": func(id: String) -> String: return Words.effects(_library, {id: 1}),
		"price": func(id: String) -> String: return Words.price(_library, {id: 1}),
		"motion": func(id: String) -> String:
			return Words.motion_effects(_library, [{"what": id, "amount": 1}]),
		"reason": func(id: String) -> String: return Words.reason(_library, id),
	}
	for what: String in calls:
		var failure := _expect_id(what, calls[what].bind("no_such"), "no_such")
		if failure != "":
			return failure
	for id: String in ["unknown", "bad_boosts"]:
		var failure := _expect_id(id, Words.reason.bind(_library, id), id)
		if failure != "":
			return failure
	return ""


func test_a_reason_without_its_place_or_facts_is_reported() -> String:
	var failures := [
		_expect_id("no place", Words.reason.bind(_library, "at_limit"), "at_limit"),
		_expect_id("wrong place", Words.reason.bind(_library, "finished", "court"), "finished"),
		_expect_id("no fact", Words.reason.bind(_library, "not_enough", "", {"have": 2}),
			"not_enough"),
		_expect_id("nothing missing", Words.reason.bind(_library, "cannot_pay", "",
			{"missing": {}}), "cannot_pay"),
	]
	for failure: String in failures:
		if failure != "":
			return failure
	return ""


## Section 11: no arrows, stars, triangles or ticks.
func test_the_default_font_has_every_character() -> String:
	var font := ThemeDB.fallback_font
	if font.has_char("★".unicode_at(0)):
		return "the font has a star, so this test shows nothing"
	for path: String in ["res://scripts/ui/library.gd", "res://scripts/ui/words.gd"]:
		for character in FileAccess.get_file_as_string(path):
			if character.unicode_at(0) >= 32 and not font.has_char(character.unicode_at(0)):
				return "%s has %s, which the font lacks" % [path, character]
	return ""


# --- helpers ---

func _differs(what: String, got: Variant, wanted: Variant) -> String:
	return "%s: expected %s, got %s" % [what, wanted, got]


## Runs a check that gives "" or a failure. An error that is reported fails too.
func _without_errors(check: Callable) -> String:
	var failure := [""]
	var errors := Shared.errors_of(func() -> void: failure[0] = check.call())
	if failure[0] == "" and errors != []:
		return "errors: %s" % [errors]
	return failure[0]


## `make_rows` gives rows of what it is, what was found and what was expected.
func _rows_without_errors(make_rows: Callable) -> String:
	return _without_errors(func() -> String:
		for row: Array in make_rows.call():
			if row[1] != row[2]:
				return _differs(row[0], row[1], row[2])
		return "")


func _expect_id(what: String, read: Callable, id: String) -> String:
	var got := [""]
	var errors := Shared.errors_of(func() -> void: got[0] = read.call())
	if got[0] != id:
		return _differs(what, got[0], id)
	if errors.size() != 1 or not errors[0].contains(id):
		return "%s: expected one error with the id, got %s" % [what, errors]
	return ""

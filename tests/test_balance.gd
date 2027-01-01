extends RefCounted
## Every constant of scripts/sim/balance.gd against the value in its spec.
## The values are written out here on purpose, and never read from Balance.

const BALANCE_PATH := "res://scripts/sim/balance.gd"


func test_wizard_and_origins() -> String:
	return _check({
		"TRAIT_START": 2,
		"TRAIT_MIN": 1,
		"TRAIT_MAX": 10,
		"BACKGROUND_MIN": 0,
		"BACKGROUND_MAX": 10,
		"START_AETHER": 3,
		"START_ALLIES": 1,
		"START_APPRENTI": 1,
		"START_PRESTIGE": 2,
		"START_RESOURCES": 2,
		"ORIGIN_SCENES": 3,
		"ORIGIN_TRAIT_GAIN": 1,
		"PLAYER_ORDERS": ["indago", "ars", "aedilis"],
		"INDAGO_MAGERY_DICE": 1,
		"ARS_GATHER_AETHER": 1,
		"AEDILIS_APPRENTI": 2,
		"NAME_MAX_LENGTH": 24,
	})


func test_dice_and_boosts() -> String:
	return _check({
		"DIE_SIDES": 6,
		"SUCCESS_FACE": 4,
		"MIN_DICE": 1,
		"BOOST_LIMIT": 2,
		"CULMINATION_BOOST_LIMIT": 3,
		"BACKLASH_ONES": 2,
		"BOOST_BACKGROUND": {
			"charisma": "allies",
			"magery": "aether",
			"potence": "resources",
			"foresight": "apprenti",
		},
	})


func test_season_and_stances() -> String:
	return _check({
		"SEASONS": 8,
		"FIRST_STANCE": "wary",
		"STANCES": {
			"respite": _stance(2, 2, 2, 1, -1, {}, 0, 0),
			"studious": _stance(3, 2, 3, 0, 0, {"magery": 1, "charisma": -1}, 0, 0),
			"guarded": _stance(3, 3, 1, 0, 0, {"potence": -1, "magery": -1}, 2, 0),
			"wary": _stance(3, 3, 1, 0, 0, {}, 0, 2),
			"aggressive": _stance(4, 2, 1, 0, 0, {"potence": 1, "charisma": -1}, 0, 0),
		},
		"DELEGATE_GAIN": 1,
		"ACTION_COST": 1,
		"EVENT_ACTION_COST": 1,
		"GATHER_GAIN": 2,
		"GATHER_ALLIES_DIFFICULTY": 1,
		"GATHER_ALLIES_GAIN": 2,
		"PUBLIC_SERVICE_DIFFICULTY": 2,
		"PUBLIC_SERVICE_GAIN": 1,
		"LIE_LOW_SCRUTINY": 2,
	})


func test_arenas_and_influence() -> String:
	return _check({
		"ARENAS": [
			"kem", "roth", "ithgar", "koinon", "ocelots", "alisei",
			"indago", "verum", "ars", "vendex", "aedilis", "rutilis",
		],
		"ARENA_MIN": 0,
		"ARENA_MAX": 10,
		"ARENA_START": 2,
		"INVEST_MAX": 3,
		"CONTEST_MIN": 1,
		"CONTEST_LOSS_DIVISOR": 2,
		"CONTEST_REGARD": -1,
		"LEAD_MIN": 3,
		"ARENA_BENEFITS": {
			"kem": {"income": {"resources": 1}, "dice": {}},
			"alisei": {"income": {"resources": 1}, "dice": {}},
			"roth": {"income": {"influence": 1}, "dice": {}},
			"ithgar": {"income": {"scrutiny": -1}, "dice": {}},
			"koinon": {"income": {}, "dice": {"foresight": 1}},
			"ocelots": {"income": {}, "dice": {"potence": 1}},
		},
	})


func test_council_and_motions() -> String:
	return _check({
		"ORDER_VOTES": 1,
		"FINISHED_RIVAL_VOTES": 2,
		"FOLLOW_INFLUENCE": 2,
		"VOTED_WITH_LEAN": 1,
		"VOTED_WITH_REGARD": 1,
		"SWAYS_PER_COUNCIL": 2,
		"SWAY_PRICE": 1,
		"SWAY_LEAN": 1,
		"CENSURE_PRICE": 1,
		"CENSURE_EVIDENCE": 2,
		"CENSURE_REGARD_FOR": 0,
		"CENSURE_PLAN_LOSS": 2,
		"CENSURE_PRESTIGE": 2,
		"CENSURE_REGARD_LOSS": 2,
	})


func test_rivals() -> String:
	return _check({
		"RIVALS": ["verum", "vendex", "rutilis"],
		"RIVAL_DICE": 4,
		"REGARD_MIN": -3,
		"REGARD_MAX": 3,
		"RIVAL_INVEST": 1,
		"PLAN_DIFFICULTY": 2,
		"PLAN_GAIN": 1,
		"PLAN_GOAL": 5,
		"FINISHED_RIVAL_PRESTIGE": -1,
		"SCHEME_REGARD": -1,
		"SCHEME_INFLUENCE": -1,
		"SCHEME_SCRUTINY": 1,
		"ASSESS_DIFFICULTY": 2,
		"ASSESS_GAIN": 1,
		"COURT_DIFFICULTY": 2,
		"COURT_GAIN": 1,
		"EVIDENCE_KIND": 1,
		"EVIDENCE_AGENDA": 2,
		"REGARD_LOW": -1,
		"REGARD_HIGH": 2,
	})


func test_agendas() -> String:
	return _check({
		"AGENDAS": {
			"canto_magica": {
				"foundation": {"orders": 2, "influence": 2},
				"traits": ["magery"],
				"price": {"aether": 1},
				"step_scrutiny": 0,
				"steps": 4,
			},
			"forbidden_arts": {
				"foundation": {"arena": "vendex", "influence": 3},
				"traits": ["magery"],
				"price": {"aether": 1},
				"step_scrutiny": 2,
				"steps": 4,
			},
			"imperium": {
				"foundation": {"influence": 4},
				"traits": ["charisma", "potence"],
				"price": {"resources": 1},
				"step_scrutiny": 0,
				"steps": 4,
			},
			"grand_councilor": {
				"foundation": {"prestige": 4},
				"traits": ["charisma"],
				"price": {"allies": 1},
				"step_scrutiny": 0,
				"steps": 2,
			},
		},
		"CANTO_ORDERS": 2,
		"CANTO_INFLUENCE": 2,
		"FORBIDDEN_INFLUENCE": 3,
		"IMPERIUM_INFLUENCE": 4,
		"COUNCILOR_PRESTIGE": 4,
		"AGENDA_STEP_DIFFICULTY": 2,
		"AGENDA_CULMINATION_DIFFICULTY": 4,
		"AGENDA_STEP_PRICE": 1,
		"FORBIDDEN_STEP_SCRUTINY": 2,
		"AGENDA_STEPS": 4,
		"COUNCILOR_STEPS": 2,
		"CULMINATION_FAIL_SCRUTINY": 1,
		"COUNCILOR_VOTES_NEEDED": 4,
		"COUNCILOR_REGARD_FOR": 2,
		"COUNCILOR_REGARD_AGAINST": 0,
		"COUNCILOR_FAIL_PRESTIGE": -1,
	})


func test_scrutiny_and_tribunals() -> String:
	return _check({
		"SCRUTINY_MIN": 0,
		"SCRUTINY_MAX": 6,
		"SCRUTINY_START": 0,
		"BACKLASH_SCRUTINY": 1,
		"TRIBUNAL_SCRUTINY": 5,
		"TRIBUNAL_EXPEL_REGARD": 0,
		"TRIBUNAL_SURVIVED_VOTES": 1,
		"TRIBUNAL_SCRUTINY_AFTER": 2,
		"TRIBUNAL_PRESTIGE_LOSS": 1,
	})


func test_challenges() -> String:
	return _check({
		"OPPORTUNITY_SEASONS": 3,
		"APPROACHES_MIN": 2,
		"APPROACHES_MAX": 3,
		"CHALLENGE_AMOUNT_MAX": 10,
		"CHALLENGE_BOOST_LIMIT_MAX": 10,
	})


func _stance(actions: int, influence: int, aether: int, gift: int, scrutiny: int,
		dice: Dictionary, scheme_dice: int, assess_dice: int) -> Dictionary:
	return {
		"actions": actions, "influence": influence, "aether": aether, "gift": gift,
		"scrutiny": scrutiny, "dice": dice, "scheme_dice": scheme_dice,
		"assess_dice": assess_dice,
	}


## Compares as text too, which also fails on a different order of keys and on a
## whole number written as a fraction.
func _check(expected: Dictionary) -> String:
	var script: Script = load(BALANCE_PATH)
	var constants := script.get_script_constant_map()
	var wrong := PackedStringArray()
	for constant_name in expected:
		if not constants.has(constant_name):
			wrong.append("%s is missing" % constant_name)
			continue
		var value = constants[constant_name]
		var wanted = expected[constant_name]
		if typeof(value) != typeof(wanted) or value != wanted or str(value) != str(wanted):
			wrong.append("%s: expected %s, got %s" % [constant_name, wanted, value])
	return "; ".join(wrong)

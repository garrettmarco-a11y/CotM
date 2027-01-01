class_name Balance
## Every number of the rules, as named constants, so the owner can tune them.
## The spec that owns each group is named above it. Rules read these numbers and
## add none of their own.

# --- hub/specs/wizard-and-origins.md ---

const TRAIT_START := 2
const TRAIT_MIN := 1
const TRAIT_MAX := 10
const BACKGROUND_MIN := 0
const BACKGROUND_MAX := 10
const START_AETHER := 3
const START_ALLIES := 1
const START_APPRENTI := 1
const START_PRESTIGE := 2
const START_RESOURCES := 2
const ORIGIN_SCENES := 3
const ORIGIN_TRAIT_GAIN := 1
const PLAYER_ORDERS: Array[String] = ["indago", "ars", "aedilis"]
const INDAGO_MAGERY_DICE := 1
const ARS_GATHER_AETHER := 1
## Added to START_APPRENTI.
const AEDILIS_APPRENTI := 2
const NAME_MAX_LENGTH := 24

# --- hub/specs/dice-and-boosts.md ---

const DIE_SIDES := 6
## This face or higher is a success.
const SUCCESS_FACE := 4
const MIN_DICE := 1
const BOOST_LIMIT := 2
const CULMINATION_BOOST_LIMIT := 3
## This many 1s, or more, on a Magery roll is Backlash.
const BACKLASH_ONES := 2
## Trait id to the Background that boosts it.
const BOOST_BACKGROUND := {
	"charisma": "allies",
	"magery": "aether",
	"potence": "resources",
	"foresight": "apprenti",
}

# --- hub/specs/season-and-stances.md ---

const SEASONS := 8
const FIRST_STANCE := "wary"
## `gift` is how many of the player's choice of Ally or Resource arrive.
## `dice` is by trait id, for every roll with that trait. `scheme_dice` is only
## for defending against a scheme, and `assess_dice` only for Assess.
const STANCES := {
	"respite": {
		"actions": 2, "influence": 2, "aether": 2, "gift": 1, "scrutiny": -1,
		"dice": {}, "scheme_dice": 0, "assess_dice": 0,
	},
	"studious": {
		"actions": 3, "influence": 2, "aether": 3, "gift": 0, "scrutiny": 0,
		"dice": {"magery": 1, "charisma": -1}, "scheme_dice": 0, "assess_dice": 0,
	},
	"guarded": {
		"actions": 3, "influence": 3, "aether": 1, "gift": 0, "scrutiny": 0,
		"dice": {"potence": -1, "magery": -1}, "scheme_dice": 2, "assess_dice": 0,
	},
	"wary": {
		"actions": 3, "influence": 3, "aether": 1, "gift": 0, "scrutiny": 0,
		"dice": {}, "scheme_dice": 0, "assess_dice": 2,
	},
	"aggressive": {
		"actions": 4, "influence": 2, "aether": 1, "gift": 0, "scrutiny": 0,
		"dice": {"potence": 1, "charisma": -1}, "scheme_dice": 0, "assess_dice": 0,
	},
}
const DELEGATE_GAIN := 1
const ACTION_COST := 1
const EVENT_ACTION_COST := 1
const GATHER_GAIN := 2
const GATHER_ALLIES_DIFFICULTY := 1
const GATHER_ALLIES_GAIN := 2
const PUBLIC_SERVICE_DIFFICULTY := 2
const PUBLIC_SERVICE_GAIN := 1
## How much Scrutiny falls.
const LIE_LOW_SCRUTINY := 2

# --- hub/specs/arenas-and-influence.md ---

const ARENAS: Array[String] = [
	"kem", "roth", "ithgar",
	"koinon", "ocelots", "alisei",
	"indago", "verum", "ars", "vendex", "aedilis", "rutilis",
]
const ARENA_MIN := 0
const ARENA_MAX := 10
const ARENA_START := 2
const INVEST_MAX := 3
## A rival needs this much Influence in an arena to contest an investment.
const CONTEST_MIN := 1
const CONTEST_LOSS_DIVISOR := 2
const CONTEST_REGARD := -1
const LEAD_MIN := 3
## What leading an arena gives. An arena that is not here gives nothing.
const ARENA_BENEFITS := {
	"kem": {"income": {"resources": 1}, "dice": {}},
	"alisei": {"income": {"resources": 1}, "dice": {}},
	"roth": {"income": {"influence": 1}, "dice": {}},
	"ithgar": {"income": {"scrutiny": -1}, "dice": {}},
	"koinon": {"income": {}, "dice": {"foresight": 1}},
	"ocelots": {"income": {}, "dice": {"potence": 1}},
}

# --- hub/specs/council-and-motions.md ---

const ORDER_VOTES := 1
const FINISHED_RIVAL_VOTES := 2
const FOLLOW_INFLUENCE := 2
const VOTED_WITH_LEAN := 1
const VOTED_WITH_REGARD := 1
const SWAYS_PER_COUNCIL := 2
const SWAY_PRICE := 1
const SWAY_LEAN := 1
const CENSURE_PRICE := 1
const CENSURE_EVIDENCE := 2
## A rival with this Regard or higher votes for Censure.
const CENSURE_REGARD_FOR := 0
const CENSURE_PLAN_LOSS := 2
const CENSURE_PRESTIGE := 2
const CENSURE_REGARD_LOSS := 2

# --- hub/specs/rivals.md ---

const RIVALS: Array[String] = ["verum", "vendex", "rutilis"]
const RIVAL_DICE := 4
const REGARD_MIN := -3
const REGARD_MAX := 3
const RIVAL_INVEST := 1
const PLAN_DIFFICULTY := 2
const PLAN_GAIN := 1
const PLAN_GOAL := 5
const FINISHED_RIVAL_PRESTIGE := -1
## A rival with this Regard or lower can scheme.
const SCHEME_REGARD := -1
const SCHEME_INFLUENCE := -1
const SCHEME_SCRUTINY := 1
const ASSESS_DIFFICULTY := 2
const ASSESS_GAIN := 1
const COURT_DIFFICULTY := 2
const COURT_GAIN := 1
const EVIDENCE_KIND := 1
const EVIDENCE_AGENDA := 2
## This or lower is low Regard.
const REGARD_LOW := -1
## This or higher is high Regard.
const REGARD_HIGH := 2

# --- hub/specs/agendas.md ---

const CANTO_ORDERS := 2
const CANTO_INFLUENCE := 2
const FORBIDDEN_INFLUENCE := 3
const IMPERIUM_INFLUENCE := 4
const COUNCILOR_PRESTIGE := 4
const AGENDA_STEP_DIFFICULTY := 2
const AGENDA_CULMINATION_DIFFICULTY := 4
const AGENDA_STEP_PRICE := 1
const FORBIDDEN_STEP_SCRUTINY := 2
const AGENDA_STEPS := 4
const COUNCILOR_STEPS := 2
const CULMINATION_FAIL_SCRUTINY := 1
const COUNCILOR_VOTES_NEEDED := 4
## A rival with this Regard or higher votes for the player.
const COUNCILOR_REGARD_FOR := 2
## A rival with Regard below this votes against the player.
const COUNCILOR_REGARD_AGAINST := 0
const COUNCILOR_FAIL_PRESTIGE := -1
## `traits` are the ones a step can be rolled with, and `price` is for each step.
const AGENDAS := {
	"canto_magica": {
		"foundation": {"orders": CANTO_ORDERS, "influence": CANTO_INFLUENCE},
		"traits": ["magery"],
		"price": {"aether": AGENDA_STEP_PRICE},
		"step_scrutiny": 0,
		"steps": AGENDA_STEPS,
	},
	"forbidden_arts": {
		"foundation": {"arena": "vendex", "influence": FORBIDDEN_INFLUENCE},
		"traits": ["magery"],
		"price": {"aether": AGENDA_STEP_PRICE},
		"step_scrutiny": FORBIDDEN_STEP_SCRUTINY,
		"steps": AGENDA_STEPS,
	},
	"imperium": {
		"foundation": {"influence": IMPERIUM_INFLUENCE},
		"traits": ["charisma", "potence"],
		"price": {"resources": AGENDA_STEP_PRICE},
		"step_scrutiny": 0,
		"steps": AGENDA_STEPS,
	},
	"grand_councilor": {
		"foundation": {"prestige": COUNCILOR_PRESTIGE},
		"traits": ["charisma"],
		"price": {"allies": AGENDA_STEP_PRICE},
		"step_scrutiny": 0,
		"steps": COUNCILOR_STEPS,
	},
}

# --- hub/specs/scrutiny-and-tribunals.md ---

const SCRUTINY_MIN := 0
const SCRUTINY_MAX := 6
const SCRUTINY_START := 0
const BACKLASH_SCRUTINY := 1
## A tribunal is due at this Scrutiny or higher.
const TRIBUNAL_SCRUTINY := 5
## A rival with this Regard or lower votes to expel.
const TRIBUNAL_EXPEL_REGARD := 0
## Votes to expel for each tribunal already survived.
const TRIBUNAL_SURVIVED_VOTES := 1
const TRIBUNAL_SCRUTINY_AFTER := 2
const TRIBUNAL_PRESTIGE_LOSS := 1

# --- hub/specs/challenges.md ---

const OPPORTUNITY_SEASONS := 3
const APPROACHES_MIN := 2
const APPROACHES_MAX := 3
## The largest amount, and the largest boost limit, the loader accepts.
const CHALLENGE_AMOUNT_MAX := 10
const CHALLENGE_BOOST_LIMIT_MAX := 10

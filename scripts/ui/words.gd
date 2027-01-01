class_name Words
extends RefCounted
## The one place that turns ids and numbers into words. Spec:
## hub/specs/play-screen.md, 3.2, 3.3 and 12.1. It works nothing out: counts,
## limits reached and reasons come from the caller, who has them from the rules.
## Numbers that are the same in every game are read from Balance.
##
## An id without words is given back as it is, and an error is reported.
## `library` is always a Library. `arena` and `rival` are ids, and are needed only
## for what happens in an arena or to a rival.
##
## Names that are in no data file:
## stance(id)         wary: "Wary"
## step(id)           council: "Council", one of the seven steps of a season
## action(id)         lie_low: "Lie low"
## agenda_kind(id)    scholarly: "Scholarly"
## term(id)           influence, scrutiny, regard, and evidence or clue
##
## Amounts and prices:
## amount(library, id, number, arena = "", rival = "")
##                    "+2 Allies", "-1 Regard with Ilvaren"
## effects(library, given, arena = "", rival = "")
##                    `given` is {id: number}, such as `on_success`, `gives` or an
##                    Order's gain: "+1 Prestige, +2 Influence in the Kemish Lowlands", or "Nothing"
## price(library, cost, actions = 0)
##                    `cost` is {id: number}: "1 action, 3 unused Influence", or
##                    "Nothing". Scrutiny in a price is gained: "1 Æther, +2 Scrutiny"
## dice_on(library, trait_id, number)
##                    "+1 die on Magery"
## motion_effects(library, list)
##                    `list` is the `effects` of a motion, as in motions.json
## censure_effects(library, rival)
##                    what Censure of that rival does if it passes
##
## Chances:
## chance(value)      "31%", for any chance or Backlash the rules give
##
## Why something cannot be done:
## reason(library, id, place = "", facts = {})
##     `place` tells apart the sentences of one id, and is ignored for any other:
##         at_limit       gather, gather_allies, public_service, delegate, invest, court
##         finished       assess, censure
##         no_effect      motion, tribunal
##         none_held      delegate, boost
##         no_foundation  the id of the Agenda
##     `facts` has what the sentence names, and may have more:
##         at_limit          what, the id of the Background; for invest, arena; for court, rival
##         not_enough        have, need: the unused Influence, and the amount asked
##         cannot_pay        missing: {id: number}
##         no_foundation     have, need: as in the `foundation` the rules report
##         no_evidence       rival, have
##         none_held         for boost: what
##         needed_for_price  what
##         finished, is_target, no_effect   rival

const STANCES := {
	"respite": "Respite",
	"studious": "Studious",
	"guarded": "Guarded",
	"wary": "Wary",
	"aggressive": "Aggressive",
}
const STEPS := {
	"income": "Income",
	"council": "Council",
	"diplomacy": "Diplomacy",
	"delegate": "Delegate",
	"actions": "Actions",
	"stance": "Stance",
	"rivals": "Rivals",
}
const ACTIONS := {
	"invest": "Invest",
	"take_opportunity": "Take an opportunity",
	"further_agenda": "Further your Agenda",
	"assess": "Assess a rival",
	"court": "Court a rival",
	"gather": "Gather Æther or Resources",
	"gather_allies": "Gather Allies",
	"public_service": "Do a public service",
	"lie_low": "Lie low",
}
const AGENDA_KINDS := {
	"scholarly": "Scholarly",
	"actuative": "Actuative",
}
## `clue` is Evidence in what a roll gives.
const TERMS := {
	"influence": "Influence",
	"scrutiny": "Scrutiny",
	"regard": "Regard",
	"evidence": "Evidence",
	"clue": "Evidence",
}

const NOTHING := "Nothing"
const BACKGROUNDS: Array[String] = ["aether", "allies", "apprenti", "prestige", "resources"]
## For 1 of it. names.json has only the plural.
const SINGULAR := {"allies": "Ally", "resources": "Resource"}
const DICE_TRAITS := {"foresight_dice": "foresight", "potence_dice": "potence"}

const AT_BACKGROUND_LIMIT := "You have {background_max} {what}, and can have no more."
const ALL_BUSY := "All your {apprenti} are busy until next season."
## The sentence for each reason, or one for each place. _fact() fills the tokens.
const REASONS := {
	"game_over": "The game is over.",
	"wrong_step": "You can do this when you take your actions.",
	"no_actions": "You have no actions left this season.",
	"already_done": "You have already worked on your Agenda this season.",
	"at_limit": {
		"gather": AT_BACKGROUND_LIMIT,
		"gather_allies": AT_BACKGROUND_LIMIT,
		"public_service": AT_BACKGROUND_LIMIT,
		"delegate": AT_BACKGROUND_LIMIT,
		"invest": "You have {arena_max} Influence in {arena}, and can have no more.",
		"court": "{rival} could not like you better.",
	},
	"no_scrutiny": "Nobody is watching you. Your Scrutiny is {scrutiny_min}.",
	"no_influence": "You have no unused Influence.",
	"not_enough": "You have {have} unused Influence, and this is {need}.",
	"cannot_pay": "You are short of {missing}.",
	"none_on_table": "There is no opportunity on the table.",
	"finished": {
		"assess": "{rival} has finished. There is nothing left to find out.",
		"censure": "{rival} has finished. It is too late for Censure.",
	},
	"no_foundation": {
		"canto_magica": "You need {canto_influence} Influence in each of {need} Orders"
				+ " besides your own. You have that in {have}.",
		"forbidden_arts": "You need {need} Influence in {forbidden_arena}. You have {have}.",
		"imperium": "You need {need} Influence in one region. The most you have in any is {have}.",
		"grand_councilor": "You need {need} {prestige}. You have {have}.",
	},
	"no_aether": "This step costs {aether_price}, and you have none.",
	"no_resources": "This step costs {resources_price}, and you have none.",
	"no_allies": "This step costs {allies_price}, and you have none.",
	"no_evidence": "You need {censure_evidence} Evidence on {rival}. You have {have}.",
	"no_prestige": "Censure costs {censure_price}, and you have none.",
	"already_brought": "You have already brought Censure.",
	"already_swayed": "Censure has to be brought before you sway anyone.",
	"tribunal": "There is a tribunal this season, and no motion.",
	"no_tribunal": "There is no tribunal this season.",
	"is_target": "{rival} is the one being censured, and will not be moved.",
	"no_sways_left": "You have swayed {sways}, which is all there is time for.",
	"no_effect": {
		"motion": "{rival} already leans that way.",
		"tribunal": "{rival} does not vote to expel you.",
	},
	"none_held": {
		"delegate": "You have no {apprenti}.",
		"boost": "You have no {what} to add.",
	},
	"all_busy": ALL_BUSY,
	"needed_for_price": "What {what} you have {goes} on the price.",
	"not_allowed": "Nothing can be added to this roll.",
}


# --- names ---

static func stance(id: String) -> String:
	return _named(STANCES, id, "a Stance")


static func step(id: String) -> String:
	return _named(STEPS, id, "a step")


static func action(id: String) -> String:
	return _named(ACTIONS, id, "an action")


static func agenda_kind(id: String) -> String:
	return _named(AGENDA_KINDS, id, "a kind of Agenda")


static func term(id: String) -> String:
	return _named(TERMS, id, "a term")


# --- amounts ---

static func amount(library: Library, id: String, number: int, arena: String = "",
		rival: String = "") -> String:
	if id in BACKGROUNDS:
		return "%+d %s" % [number, _background(library, id, number)]
	if DICE_TRAITS.has(id):
		return dice_on(library, DICE_TRAITS[id], number)
	match id:
		"influence":
			return "%+d unused Influence" % number
		"invest":
			return "%+d Influence in %s" % [number, library.in_text(arena)]
		"scrutiny":
			return "%+d Scrutiny" % number
		"regard":
			return "%+d Regard with %s" % [number, library.rival_short(rival)]
		"clue":
			return "%+d Evidence on %s" % [number, library.rival_short(rival)]
		"aether_income":
			return "%+d %s every season from now on" % [number, library.name_of("aether")]
		"agenda_steps":
			return "%d %s of your Agenda done" % [number, _plural(number, "step", "steps")]
		"agenda_completed":
			return "Your Agenda is completed, and the game ends"
	return _no_words(id, "an amount")


static func effects(library: Library, given: Dictionary, arena: String = "",
		rival: String = "") -> String:
	var parts: Array[String] = []
	for id: String in given:
		if given[id] != 0:
			parts.append(amount(library, id, given[id], arena, rival))
	return NOTHING if parts.is_empty() else ", ".join(parts)


static func price(library: Library, cost: Dictionary, actions: int = 0) -> String:
	var parts: Array[String] = []
	if actions != 0:
		parts.append("%d %s" % [actions, _plural(actions, "action", "actions")])
	for id: String in cost:
		if cost[id] != 0:
			parts.append(_price_part(library, id, cost[id]))
	return NOTHING if parts.is_empty() else ", ".join(parts)


static func dice_on(library: Library, trait_id: String, number: int) -> String:
	return "%+d %s on %s" % [number, _plural(number, "die", "dice"), library.name_of(trait_id)]


static func motion_effects(library: Library, list: Array) -> String:
	var parts: Array[String] = []
	for effect: Dictionary in list:
		parts.append(_motion_effect(library, effect))
	return NOTHING if parts.is_empty() else ", ".join(parts)


static func censure_effects(library: Library, rival: String) -> String:
	return "Their plan goes back by up to %d. %s. %s" % [
		Balance.CENSURE_PLAN_LOSS,
		amount(library, "prestige", Balance.CENSURE_PRESTIGE),
		amount(library, "regard", -Balance.CENSURE_REGARD_LOSS, "", rival),
	]


# --- chances ---

static func chance(value: float) -> String:
	return Dice.percent_text(value)


# --- reasons ---

static func reason(library: Library, id: String, place: String = "",
		facts: Dictionary = {}) -> String:
	var sentence: Variant = REASONS.get(id)
	if sentence is Dictionary:
		sentence = sentence.get(place)
	if sentence == null:
		return _no_words(id, "a reason at '%s'" % place)
	var values := {}
	for token in RegEx.create_from_string("\\{(\\w+)\\}").search_all(sentence):
		var key := token.get_string(1)
		var value := _fact(library, key, facts)
		if value == "":
			push_error("Words: the reason '%s' at '%s' needs the fact for '%s'" % [id, place, key])
			return id
		values[key] = value
	return sentence.format(values)


## What a token of REASONS stands for, or "" if the caller did not give it.
static func _fact(library: Library, token: String, facts: Dictionary) -> String:
	match token:
		"background_max":
			return str(Balance.BACKGROUND_MAX)
		"arena_max":
			return str(Balance.ARENA_MAX)
		"scrutiny_min":
			return str(Balance.SCRUTINY_MIN)
		"canto_influence":
			return str(Balance.CANTO_INFLUENCE)
		"forbidden_arena":
			return library.in_text(Balance.AGENDAS["forbidden_arts"]["foundation"]["arena"])
		"censure_evidence":
			return str(Balance.CENSURE_EVIDENCE)
		"censure_price":
			return _price_part(library, "prestige", Balance.CENSURE_PRICE)
		"aether_price":
			return _price_part(library, "aether", Balance.AGENDA_STEP_PRICE)
		"resources_price":
			return _price_part(library, "resources", Balance.AGENDA_STEP_PRICE)
		"allies_price":
			return _price_part(library, "allies", Balance.AGENDA_STEP_PRICE)
		"sways":
			return _times(Balance.SWAYS_PER_COUNCIL)
		"apprenti", "prestige":
			return library.name_of(token)
	# The rest comes from the caller.
	var key := "what" if token == "goes" else token
	if not facts.has(key):
		return ""
	match token:
		"what":
			return library.name_of(facts["what"])
		"goes":
			return "go" if SINGULAR.has(facts["what"]) else "goes"
		"arena":
			return library.in_text(facts["arena"])
		"rival":
			return library.rival_short(facts["rival"])
		"missing":
			return _missing(library, facts["missing"])
	return str(int(facts[token]))


static func _missing(library: Library, missing: Dictionary) -> String:
	var parts: Array[String] = []
	for id: String in missing:
		parts.append(_price_part(library, id, missing[id]))
	if parts.size() < 2:
		return "".join(parts)
	var last: String = parts.pop_back()
	return "%s and %s" % [", ".join(parts), last]


# --- parts ---

static func _price_part(library: Library, id: String, number: int) -> String:
	if id in BACKGROUNDS:
		return "%d %s" % [number, _background(library, id, number)]
	match id:
		"influence":
			return "%d unused Influence" % number
		"scrutiny":
			return amount(library, id, number)
	return _no_words(id, "a price")


static func _motion_effect(library: Library, effect: Dictionary) -> String:
	var what: String = effect["what"]
	var number: int = effect["amount"]
	var who: String = effect.get("who", "")
	match what:
		"influence":
			var arena := library.in_text(effect["where"])
			var change := "%s %d there" % ["gains" if number > 0 else "loses", absi(number)]
			if who == "present":
				return "Everyone with Influence in %s %s" % [arena, change]
			if who == "most":
				return "Whoever has most Influence in %s %s" % [arena, change]
			return _no_words(who, "who a motion is for")
		"regard":
			if who == "highest":
				return "%+d Regard with the colleague who likes you most" % number
			return _no_words(who, "who a motion is for")
		"scrutiny":
			if effect.has("at_least"):
				return "%s if you have %d or more" % [
					amount(library, what, number), effect["at_least"]]
	return amount(library, what, number)


static func _background(library: Library, id: String, number: int) -> String:
	return _plural(number, SINGULAR.get(id, library.name_of(id)), library.name_of(id))


static func _plural(number: int, one: String, more: String) -> String:
	return one if absi(number) == 1 else more


static func _times(number: int) -> String:
	match number:
		1:
			return "once"
		2:
			return "twice"
	return "%d times" % number


static func _named(names: Dictionary, id: String, what: String) -> String:
	return names[id] if names.has(id) else _no_words(id, what)


static func _no_words(id: String, what: String) -> String:
	push_error("Words: no words for '%s' as %s" % [id, what])
	return id

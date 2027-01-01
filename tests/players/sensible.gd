class_name SensiblePlayer
extends RefCounted
## The simple sensible headless player (H2 and H3 in hub/specs/agendas.md).
##
##   var player := SensiblePlayer.new("imperium")
##   var wanted := player.answer(Sight.of(game))
##
## It is made with the Agenda being measured. answer() is the one function of every
## player: it is given what Sight.of() gives and answers with one command,
## {command, args}. It remembers nothing between decisions.
##
## In the functions for a decision, {} means that a rule does not apply and the next one
## is to be tried.

# --- The wizard it always makes ---

const ORIGIN := "urchin"
const SCENE_CHOICES: Array[String] = ["company", "haggle", "examiners"]
const ORDER := "indago"

# --- The numbers of H2 ---

## It wants this much of the stock, and keeps it when it boosts anything but its Agenda.
const STOCK_WANTED := 3
const GOOD_CHANCE := 0.8
## What one point of each effect counts.
const WORTH := {
	"aether": 0.4,
	"allies": 0.8,
	"apprenti": 0.6,
	"resources": 0.6,
	"prestige": 0.5,
	"scrutiny": -0.9,
	"regard": 0.5,
	"clue": 0.4,
	"aether_income": 1.5,
	"influence": 0.25,
	"invest": 0.25,
}
const WORTH_PRESTIGE_COUNCILOR := 1.2
const WORTH_INVEST_GOAL := 0.9

# --- The numbers of H3 ---

const CENSURE_FROM_SEASON := 3
const CENSURE_EVIDENCE := 2
const EVENT_VALUE := 0.7
const OPPORTUNITY_VALUE := 1.2
const DELEGATE_RESOURCES := 2
## With this much Scrutiny after a step there would be a tribunal.
const STEP_SCRUTINY := 5
const LIE_LOW_SCRUTINY := 3
const RESPITE_SCRUTINY := 4
const CULMINATION_BOOSTS := 3
const CANTO_INFLUENCE := 2
const FRIEND_REGARD := 2
const ENEMY_REGARD := -1
const EVIDENCE_WANTED := 2

## Values this close are equal: they are sums of fractions.
const CLOSE := 0.000001

var _agenda: String


func _init(agenda: String) -> void:
	_agenda = agenda


func answer(seen: Dictionary) -> Dictionary:
	match seen["decision"]:
		Sight.ORIGIN:
			return _command("choose_origin", ["", ORIGIN])
		Sight.SCENE:
			for choice: Dictionary in seen["setup"]["choices"]:
				if choice["id"] in SCENE_CHOICES:
					return _command("choose", [choice["id"]])
		Sight.AFTER_SCENE:
			return _command("continue_origin")
		Sight.ORDER:
			return _command("choose_order", [ORDER])
		Sight.AGENDA:
			return _command("choose_agenda", [_agenda])
		Sight.COUNCIL:
			return _council(seen)
		Sight.TRIBUNAL:
			return _tribunal(seen)
		Sight.EVENT:
			return _event(seen)
		Sight.DELEGATE:
			return _delegate(seen)
		Sight.ACTIONS:
			return _action(seen)
		Sight.STANCE:
			return _stance(seen)
	return {}


# --- The Council ---

func _council(seen: Dictionary) -> Dictionary:
	var meeting: Dictionary = seen["meeting"]
	# Only the player can have brought it.
	if meeting["motion"] == "censure":
		return _command("vote", ["for"])
	var censure := _censure(seen)
	if not censure.is_empty():
		return censure

	var gain := 0.0
	for change: Dictionary in meeting["changes"]:
		if change["who"] == "player" or change["what"] == "regard":
			gain += change["amount"] * _worth_of(seen, _effect(change), change["where"])
	if absf(gain) < CLOSE:
		return _command("vote", ["abstain"])
	var side := "for" if gain > 0.0 else "against"
	if seen["view"]["agenda"]["foundation"]["met"]:
		if meeting["counts"][side]["passes"] != (side == "for"):
			var sway := _sway(meeting, side)
			if not sway.is_empty():
				return sway
	return _command("vote", [side])


func _censure(seen: Dictionary) -> Dictionary:
	if seen["view"]["season"] < CENSURE_FROM_SEASON:
		return {}
	var can_pass: Array = seen["meeting"]["censure_options"].filter(
			func(option: Dictionary) -> bool:
				return (option["available"] and option["counts"]["for"]["passes"]
						and _rival(seen, option["rival"])["evidence"] >= CENSURE_EVIDENCE))
	if can_pass.is_empty():
		return {}
	var option: Dictionary = _first_best(can_pass, func(each: Dictionary) -> int:
			return _rival(seen, each["rival"])["evidence"])
	return _command("bring_censure", [option["rival"]])


## Sways the rival who is nearest to changing what they do for the player: one who leans
## the other way by 1, then one who is undecided, then one further away.
func _sway(meeting: Dictionary, side: String) -> Dictionary:
	var leans := {}
	for lean: Dictionary in meeting["leans"]:
		leans[lean["rival"]] = lean["lean"] if side == "for" else -lean["lean"]
	var can_sway: Array = meeting["sway_options"].filter(func(option: Dictionary) -> bool:
			return option["available"] and option["side"] == side and leans[option["rival"]] <= 0)
	if can_sway.is_empty():
		return {}
	var option: Dictionary = _first_best(can_sway, func(each: Dictionary) -> int:
			return {-1: 2, 0: 1}.get(leans[each["rival"]], 0))
	return _command("sway", [option["rival"], side])


func _tribunal(seen: Dictionary) -> Dictionary:
	var tribunal: Dictionary = seen["tribunal"]
	# Only those who would vote to expel can be swayed.
	var can_sway := _available(tribunal["sway_options"])
	if not tribunal["expelled"] or can_sway.is_empty():
		return _command("call_vote")
	var option: Dictionary = _first_best(can_sway, func(each: Dictionary) -> int:
			return int(_rival(seen, each["rival"])["finished"]))
	return _command("sway", [option["rival"], "against"])


# --- Diplomacy, Delegate and Stance ---

func _event(seen: Dictionary) -> Dictionary:
	var best := _best_approach(seen, [seen["event"]])
	if best.is_empty() or not _above(best["value"], EVENT_VALUE):
		return _command("decline_event")
	return _command("answer_event", [best["choice"], best["boosts"]])


func _delegate(seen: Dictionary) -> Dictionary:
	var order := ["aether", "resources"]
	if _agenda == "imperium" or seen["view"]["wizard"]["resources"] < DELEGATE_RESOURCES:
		order.reverse()
	for what: String in order:
		for option: Dictionary in _available(seen["delegate"]):
			if option["choice"] == what:
				return _command("delegate", [what])
	return _command("skip_delegate")


func _stance(seen: Dictionary) -> Dictionary:
	var view: Dictionary = seen["view"]
	if view["scrutiny"]["value"] >= RESPITE_SCRUTINY:
		var gift := "allies" if view["wizard"]["allies"] < STOCK_WANTED else "resources"
		return _command("choose_stance", ["respite", gift])
	if _agenda in ["canto_magica", "forbidden_arts"] and view["agenda"]["foundation"]["met"]:
		return _command("choose_stance", ["studious", ""])
	if _least_liking(view)["regard"] <= ENEMY_REGARD:
		return _command("choose_stance", ["guarded", ""])
	return _command("choose_stance", ["wary", ""])


# --- The actions ---

## The first of the twelve rules that applies.
func _action(seen: Dictionary) -> Dictionary:
	var view: Dictionary = seen["view"]
	if view["actions_left"] == 0:
		return _command("end_actions")
	for rule: Callable in [_advance, _calm_down, _earn_prestige, _take_opportunity,
			_invest_in_goal, _win_a_vote, _fill_stock, _soothe, _assess,
			_invest_at_home, _gather_anything]:
		var wanted: Dictionary = rule.call(seen)
		if not wanted.is_empty():
			return wanted
	return _command("end_actions")


## 1.
func _advance(seen: Dictionary) -> Dictionary:
	var view: Dictionary = seen["view"]
	if not view["agenda"]["foundation"]["met"] or "further_agenda" in view["done_this_season"]:
		return {}
	var entries := _entries(seen, "further_agenda")
	match view["agenda"]["next"]:
		"step":
			return _step(seen, entries)
		"roll":
			return _culminate(seen, entries)
		"vote":
			if entries[0]["vote"]["passes"]:
				return _act(seen, entries)
	return {}


func _step(seen: Dictionary, entries: Array) -> Dictionary:
	var view: Dictionary = seen["view"]
	# Every choice has the same price.
	var price: Dictionary = entries[0]["preview"]["price"]
	for what: String in price:
		if entries[0]["reason"] == "no_" + what:
			var gathered := _gather(seen, what)
			if not gathered.is_empty():
				return gathered
	if view["scrutiny"]["value"] + price.get("scrutiny", 0) >= STEP_SCRUTINY:
		var lower := _lie_low(seen)
		if not lower.is_empty():
			return lower
	return _act(seen, entries)


func _culminate(seen: Dictionary, entries: Array) -> Dictionary:
	# The best chance is that with every boost available, which is the last option.
	var entry: Dictionary = _first_best(entries, func(each: Dictionary) -> float:
			return each["preview"]["options"][-1]["chance"])
	var preview: Dictionary = entry["preview"]
	if preview["boosts_available"] < CULMINATION_BOOSTS and seen["view"]["actions_left"] >= 2:
		var gathered := _gather(seen, preview["boost_background"])
		if not gathered.is_empty():
			return gathered
	if preview["options"][-1]["chance"] == 0.0:
		return {}
	return _act(seen, [entry])


## 2.
func _calm_down(seen: Dictionary) -> Dictionary:
	return _lie_low(seen) if seen["view"]["scrutiny"]["value"] >= LIE_LOW_SCRUTINY else {}


## 3. The foundation of Grand Councilor is the Prestige it needs.
func _earn_prestige(seen: Dictionary) -> Dictionary:
	if _agenda != "grand_councilor" or seen["view"]["agenda"]["foundation"]["met"]:
		return {}
	return _act(seen, _entries(seen, "public_service"))


## 4.
func _take_opportunity(seen: Dictionary) -> Dictionary:
	var best := _best_approach(seen, seen["table"])
	if best.is_empty() or not _above(best["value"], OPPORTUNITY_VALUE):
		return {}
	return _command("act", ["take_opportunity", best["choice"], best["boosts"]])


## 5.
func _invest_in_goal(seen: Dictionary) -> Dictionary:
	return _invest(seen, _goal_arena(seen))


## 6.
func _win_a_vote(seen: Dictionary) -> Dictionary:
	if _agenda != "grand_councilor" or _vote_would_pass(seen):
		return {}
	var others: Array = seen["view"]["rivals"].filter(
			func(rival: Dictionary) -> bool: return rival["regard"] < FRIEND_REGARD)
	if others.is_empty():
		return {}
	var rival: Dictionary = _first_best(others, func(each: Dictionary) -> Array:
			return [int(each["finished"]), each["regard"]])
	return _act(seen, _entries(seen, "court", rival["id"]))


## 7.
func _fill_stock(seen: Dictionary) -> Dictionary:
	var stock := _stock(seen)
	return _gather(seen, stock) if seen["view"]["wizard"][stock] < STOCK_WANTED else {}


## 8.
func _soothe(seen: Dictionary) -> Dictionary:
	var rival := _least_liking(seen["view"])
	return (_act(seen, _entries(seen, "court", rival["id"]))
			if rival["regard"] <= ENEMY_REGARD else {})


## 9.
func _assess(seen: Dictionary) -> Dictionary:
	if _is_last_season(seen):
		return {}
	var unknown: Array = seen["view"]["rivals"].filter(func(rival: Dictionary) -> bool:
			return not rival["finished"] and rival["evidence"] < EVIDENCE_WANTED)
	if unknown.is_empty():
		return {}
	var rival: Dictionary = _first_best(unknown, func(each: Dictionary) -> int:
			return each["evidence"])
	return _act(seen, _entries(seen, "assess", rival["id"]))


## 10.
func _invest_at_home(seen: Dictionary) -> Dictionary:
	return _invest(seen, seen["view"]["wizard"]["order"])


## 11.
func _gather_anything(seen: Dictionary) -> Dictionary:
	var gathered := _gather(seen, "aether")
	return gathered if not gathered.is_empty() else _gather(seen, "resources")


func _lie_low(seen: Dictionary) -> Dictionary:
	return {} if _is_last_season(seen) else _act(seen, _entries(seen, "lie_low"))


func _gather(seen: Dictionary, what: String) -> Dictionary:
	if what == "allies":
		return _act(seen, _entries(seen, "gather_allies"))
	return _act(seen, _entries(seen, "gather", what))


## All the unused Influence that one action can put there. {} without an arena.
func _invest(seen: Dictionary, arena: String) -> Dictionary:
	var amount := mini(seen["view"]["influence"], Balance.INVEST_MAX)
	return _act(seen, _entries(seen, "invest", "%s:%d" % [arena, amount]))


## Does the one of these entries that has the best chance with its boosts. {} if none is
## available. Only those of a roll can be more than one.
func _act(seen: Dictionary, entries: Array) -> Dictionary:
	var available := _available(entries)
	if available.is_empty():
		return {}
	var entry: Dictionary = available[0]
	if available.size() > 1:
		entry = _first_best(available, func(each: Dictionary) -> float:
				return each["preview"]["options"][_boosts(seen, each)]["chance"])
	return _command("act", [entry["id"], entry["choice"], _boosts(seen, entry)])


# --- The words of H2 ---

## Where it wants Influence now, or "".
func _goal_arena(seen: Dictionary) -> String:
	var orders: Array = seen["tribunal"]["orders"]
	var influence := {}
	var regions: Array[String] = []
	for arena: Dictionary in seen["arenas"]:
		influence[arena["id"]] = arena["influence"]
		if arena["kind"] == "region":
			regions.append(arena["id"])

	var wanted: Array[String] = []
	if _agenda == "grand_councilor":
		for order: Dictionary in orders:
			if order["role"] == "unled":
				wanted.append(order["order"])
	elif seen["view"]["agenda"]["foundation"]["met"]:
		return ""
	elif _agenda == "canto_magica":
		for order: Dictionary in orders:
			if order["role"] != "player" and influence[order["order"]]["player"] < CANTO_INFLUENCE:
				wanted.append(order["order"])
	elif _agenda == "forbidden_arts":
		wanted.append("vendex")
	else:
		wanted = regions
	if wanted.is_empty():
		return ""
	return _first_best(wanted, func(arena: String) -> Array:
			var own: int = influence[arena]["player"]
			var strongest := 0
			for rival in Balance.RIVALS:
				strongest = maxi(strongest, influence[arena][rival])
			return [own - strongest if _agenda == "imperium" else -strongest, own])


## The Background it saves for its Agenda.
func _stock(seen: Dictionary) -> String:
	match _agenda:
		"grand_councilor":
			return "allies"
		"imperium":
			return "resources" if seen["view"]["agenda"]["next"] == "step" else "allies"
	return "aether"


## The most boosts it may use for an entry.
func _boost_limit(seen: Dictionary, entry: Dictionary) -> int:
	var preview: Dictionary = entry["preview"]
	var available: int = preview["boosts_available"]
	var background: String = preview["boost_background"]
	if entry["id"] == "further_agenda" or background != _stock(seen):
		return available
	var spare: int = (seen["view"]["wizard"][background] - preview["price"].get(background, 0)
			- STOCK_WANTED)
	return clampi(spare, 0, available)


## The fewest boosts with a good chance, or as many as it may use. 0 without a roll.
func _boosts(seen: Dictionary, entry: Dictionary) -> int:
	if not entry.has("preview"):
		return 0
	var limit := _boost_limit(seen, entry)
	for boosts in limit:
		if entry["preview"]["options"][boosts]["chance"] >= GOOD_CHANCE:
			return boosts
	return limit


## What one point of an effect counts. `where` is the arena of `invest`.
func _worth_of(seen: Dictionary, effect: String, where: String = "") -> float:
	if effect == "prestige" and _agenda == "grand_councilor":
		return WORTH_PRESTIGE_COUNCILOR
	if effect == "invest" and where == _goal_arena(seen):
		return WORTH_INVEST_GOAL
	return WORTH[effect]


func _worth(seen: Dictionary, effects: Dictionary, where: String) -> float:
	var total := 0.0
	for effect: String in effects:
		total += effects[effect] * _worth_of(seen, effect, where)
	return total


## The approach and the number of boosts with the highest value among these challenges,
## as {choice, boosts, value}. {} if none can be paid for.
func _best_approach(seen: Dictionary, challenges: Array) -> Dictionary:
	var best := {}
	for challenge: Dictionary in challenges:
		for entry: Dictionary in _available(challenge["entries"]):
			if entry["id"] == "decline_event":
				continue
			for boosts in (_boost_limit(seen, entry) if entry.has("preview") else 0) + 1:
				var value := _value(seen, entry, boosts, challenge["place"])
				if best.is_empty() or _above(value, best["value"]):
					best = {"choice": entry["choice"], "boosts": boosts, "value": value}
	return best


func _value(seen: Dictionary, entry: Dictionary, boosts: int, place: String) -> float:
	var price := _worth(seen, entry["price"], place)
	if not entry.has("preview"):
		return _worth(seen, entry["gives"], place) - price
	var preview: Dictionary = entry["preview"]
	var chance: float = preview["options"][boosts]["chance"]
	var background: String = preview["boost_background"]
	# Apprenti come back.
	var boost_worth := 0.0 if background == "apprenti" else _worth_of(seen, background)
	return (chance * _worth(seen, preview["on_success"], place)
			+ (1.0 - chance) * _worth(seen, preview["on_failure"], place)
			- price - boosts * boost_worth)


## Whether the vote for Grand Councilor would pass as things stand. Its entry says so
## only once the steps are done; before that the sides of G7 are counted here.
func _vote_would_pass(seen: Dictionary) -> bool:
	var entry: Dictionary = _entries(seen, "further_agenda")[0]
	if entry.has("vote"):
		return entry["vote"]["passes"]
	var ballots: Array[Dictionary] = []
	for order: Dictionary in seen["tribunal"]["orders"]:
		var side := "for"
		var votes: int = order["votes"]
		match order["role"]:
			"player":
				votes = Balance.ORDER_VOTES
			"unled":
				side = "abstain"
			"rival":
				var regard: int = _rival(seen, order["order"])["regard"]
				if regard < Balance.COUNCILOR_REGARD_AGAINST:
					side = "against"
				elif regard < Balance.COUNCILOR_REGARD_FOR:
					side = "abstain"
		ballots.append({"who": order["order"], "side": side, "votes": votes})
	return Votes.count(ballots, Balance.COUNCILOR_VOTES_NEEDED)["passes"]


# --- Reading what is seen ---

## The entries of an action, or the one for a choice.
static func _entries(seen: Dictionary, id: String, choice: Variant = null) -> Array:
	return seen["actions"].filter(func(entry: Dictionary) -> bool:
			return entry["id"] == id and (choice == null or entry["choice"] == choice))


static func _available(options: Array) -> Array:
	return options.filter(func(option: Dictionary) -> bool: return option["available"])


static func _rival(seen: Dictionary, id: String) -> Dictionary:
	for rival: Dictionary in seen["view"]["rivals"]:
		if rival["id"] == id:
			return rival
	return {}


static func _least_liking(view: Dictionary) -> Dictionary:
	return _first_best(view["rivals"], func(rival: Dictionary) -> int: return -rival["regard"])


static func _is_last_season(seen: Dictionary) -> bool:
	return seen["view"]["season"] == Balance.SEASONS


## What a change in the log's words is called in WORTH.
static func _effect(change: Dictionary) -> String:
	if change["what"] == "influence" and change["where"] != "":
		return "invest"
	return "clue" if change["what"] == "evidence" else change["what"]


## The item with the highest score, the first on a tie.
static func _first_best(items: Array, score: Callable) -> Variant:
	var best: Variant = items[0]
	var highest: Variant = score.call(best)
	for item: Variant in items.slice(1):
		var its: Variant = score.call(item)
		if its > highest:
			best = item
			highest = its
	return best


static func _above(value: float, limit: float) -> bool:
	return value > limit + CLOSE


static func _command(command: String, args: Array = []) -> Dictionary:
	return {"command": command, "args": args}

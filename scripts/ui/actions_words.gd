class_name ActionsWords
extends RefCounted
## What the actions page says of an entry of the rules before it is done, and of what was
## logged afterwards. Sections 6.7 and 6.9 of hub/specs/play-screen.md, with R9 of
## hub/specs/arenas-and-influence.md. Nothing is worked out here: who would lead, what is
## wasted and what a limit cuts off are in the entry.
##
## `picture` is always that of the page.
##
## panel(picture, entry)    the picture for a RollPanel, for any action but an opportunity
##                          and the vote
## reason(picture, entry)   why it cannot be done, or ""
## known(library, rival)    what is known of what a rival wants
## done(picture, places)    what was done, from those places in the log: {id, title, text},
##                          the text being the story, or ""

const INVEST := "invest"
const TAKE := "take_opportunity"
const FURTHER := "further_agenda"
const ASSESS := "assess"
const COURT := "court"
const GATHER := "gather"
const LIE_LOW := "lie_low"
const PLAYER := "player"

const INVEST_IN := "Invest %d in %s"
const ASSESS_THEM := "Assess %s"
const COURT_THEM := "Court %s"
const GATHER_IT := "Gather %s"
const NEXT_STEP := "Step %d of %d"
const LAST_ROLL := "The last roll"

const CONTESTED := "Contested by %s, who has %d there"
const IF_WON := "If you win"
const IF_LOST := "If you lose"
const EITHER_WAY := "Either way"
const YOU_LEAD := "You lead %s"
const THEY_LEAD := "%s leads %s"
const NOBODY_LEADS := "Nobody leads %s"


static func panel(picture: Dictionary, entry: Dictionary) -> Dictionary:
	var library: Library = picture["library"]
	var view: Dictionary = picture["view"]
	var id: String = entry["id"]
	var choice: String = entry["choice"]
	var shown := {
		"library": library, "entry": entry, "title": Words.action(id),
		"actions": Balance.ACTION_COST,
	}
	match id:
		INVEST:
			var arena := choice.get_slice(":", 0)
			var amount := choice.get_slice(":", 1).to_int()
			shown["title"] = INVEST_IN % [amount, library.in_text(arena)]
			shown["rival"] = entry["contested_by"]
			shown["lines"] = _investment(picture, entry, arena)
			shown["facts"] = {"arena": arena, "have": view["influence"], "need": amount}
			if not RollPanel.has_roll(entry):
				shown["entry"] = entry.merged({"price": {"influence": amount}})
		FURTHER:
			var agenda: Dictionary = view["agenda"]
			shown["title"] = LAST_ROLL
			if agenda["next"] == "step":
				shown["title"] = NEXT_STEP % [agenda["steps"] + 1, agenda["steps_needed"]]
			shown["place"] = agenda["id"]
			shown["facts"] = entry["foundation"]
		ASSESS, COURT:
			shown["title"] = (ASSESS_THEM if id == ASSESS else COURT_THEM) % library.rival_short(choice)
			shown["rival"] = choice
			shown["facts"] = {"rival": choice}
		GATHER:
			shown["title"] = GATHER_IT % library.name_of(choice)
			shown["lines"] = _gains(library, view, entry)
			shown["facts"] = {"what": choice}
		LIE_LOW:
			shown["lines"] = _gains(library, view, entry)
		"gather_allies", "public_service":
			shown["facts"] = {"what": entry["preview"]["on_success"].keys()[0]}
	return shown


static func reason(picture: Dictionary, entry: Dictionary) -> String:
	return "" if entry["available"] else RollPanel.reason_text(
			picture["library"], panel(picture, entry))


static func known(library: Library, rival: Dictionary) -> String:
	if rival["agenda"] != "":
		var title := library.agenda_title(rival["agenda"])
		if rival["finished"]:
			return RivalCard.KNOW_FINISHED % [title, rival["votes"]]
		return RivalCard.KNOW_AGENDA % title
	if rival["agenda_kind"] != "":
		return RivalCard.KNOW_KIND % Words.agenda_kind(rival["agenda_kind"])
	return RivalCard.KNOW_NOTHING


## The one of `list` with that id.
static func by_id(list: Array, id: String) -> Dictionary:
	for item: Dictionary in list:
		if item["id"] == id:
			return item
	push_error("ActionsWords: the picture has no '%s'" % id)
	return {}


# --- something without a roll ---

## "+3 Æther (only 1 fits), 9 to 10"
static func _gains(library: Library, view: Dictionary, entry: Dictionary) -> Array:
	var changes: Array = []
	if entry.get("outcomes") is Array:
		changes = entry["outcomes"][0]["success"]
	else:
		for id: String in entry["gives"]:
			var before: int = view["scrutiny"]["value"] if id == "scrutiny" else view["wizard"][id]
			var after: int = entry["after"][id]
			changes.append({
				"who": PLAYER, "what": id, "where": "", "before": before, "after": after,
				"amount": after - before, "due": entry["gives"][id],
			})
	var parts := PackedStringArray()
	for change: Dictionary in changes:
		var rows := RollPanel.outcome_rows(
				library, {"entry": {"outcomes": [{"success": [change]}]}}, 0)
		parts.append("%s, %d to %d" % [rows[0][1], change["before"], change["after"]])
	return [[RollPanel.IT_GIVES, "; ".join(parts)]]


# --- an investment ---

static func _investment(picture: Dictionary, entry: Dictionary, arena: String) -> Array:
	var library: Library = picture["library"]
	var report := by_id(picture["arenas"], arena)
	var success: Dictionary = entry["outcomes"]["success"]
	var rival: String = entry["contested_by"]
	if rival == "":
		var leads := _leads(library, report, success)
		return [[RollPanel.IT_GIVES, "%s. %s" % [_goes_in(report, success),
				leads if leads != "" else NOBODY_LEADS % library.in_text(arena)]]]
	var lines := [["", CONTESTED % [library.rival_short(rival), report["influence"][rival]]]]
	for way: Array in [[IF_WON, "success"], [IF_LOST, "failure"]]:
		var outcome: Dictionary = entry["outcomes"][way[1]]
		var leads := _leads(library, report, outcome)
		var text := _goes_in(report, outcome)
		lines.append([way[0], text if leads == "" else "%s. %s" % [text, leads]])
	var before: int = by_id(picture["view"]["rivals"], rival)["regard"]
	var after: int = success["regard_after"]
	lines.append([EITHER_WAY, "%s's %s %s" % [library.rival_short(rival), Words.term("regard"),
			"stays %d" % after if after == before else "falls from %d to %d" % [before, after]]])
	return lines


## "1 goes in, 1 becomes 2. 2 are wasted"
static func _goes_in(report: Dictionary, outcome: Dictionary) -> String:
	var goes_in: int = outcome["goes_in"]
	var wasted: int = outcome["wasted"]
	var before: int = report["influence"][PLAYER]
	var text := "%d %s in, %s" % [goes_in, "goes" if goes_in == 1 else "go",
			"it stays %d" % before if goes_in == 0
			else "%d becomes %d" % [before, outcome["arena_after"]]]
	if wasted != 0:
		text += ". %d %s wasted" % [wasted, "is" if wasted == 1 else "are"]
	return text


## Who would lead, and what it gives the player if it is them. "" for nobody.
static func _leads(library: Library, report: Dictionary, outcome: Dictionary) -> String:
	var leader: String = outcome["leader_after"]
	var arena := library.in_text(report["id"])
	if leader == "":
		return ""
	if leader != PLAYER:
		return THEY_LEAD % [library.rival_short(leader), arena]
	var text := YOU_LEAD % arena
	return text if report["benefit"].is_empty() else "%s: %s" % [
			text, _benefit(library, report["benefit"])]


## Dice are there at every roll. Anything else arrives once a season.
static func _benefit(library: Library, benefit: Dictionary) -> String:
	var parts := PackedStringArray()
	for id: String in benefit:
		if Words.DICE_TRAITS.has(id):
			parts.append(Words.amount(library, id, benefit[id]))
		elif id == "influence":
			# As in the arenas panel, and in 6.7.
			parts.append(ArenasPanel.EACH_SEASON % "%+d %s" % [benefit[id], Words.term(id)])
		else:
			parts.append(ArenasPanel.EACH_SEASON % Words.amount(library, id, benefit[id]))
	return ", ".join(parts)


# --- afterwards ---

static func done(picture: Dictionary, places: Array) -> Dictionary:
	var library: Library = picture["library"]
	var agenda: Dictionary = picture["view"]["agenda"]
	var told := {"id": "", "title": "", "text": ""}
	for place: int in places:
		var entry: Dictionary = picture["view"]["log"][place]
		if entry["why"].begins_with("action:"):
			told["id"] = entry["why"].get_slice(":", 1)
		if entry["kind"] == "challenge_done":
			var challenge: String = entry["challenge"]
			told["id"] = TAKE
			told["title"] = "%s: %s" % [library.challenge_title(challenge),
					library.approach_label(challenge, entry["approach"])]
			told["text"] = library.approach_result(challenge, entry["approach"], entry["success"])
		elif entry["kind"] == "agenda_completed":
			told["text"] = library.agenda_completed(entry["agenda"], PLAYER)
		elif entry["kind"] == "change" and entry["what"] == "agenda_steps":
			told["text"] = library.agenda_step(agenda["id"], entry["before"], "success")
	if told["title"] == "" and told["id"] != "":
		told["title"] = Words.action(told["id"])
	if told["id"] == FURTHER and told["text"] == "":
		# It failed, so what was tried is still what comes next.
		told["text"] = (library.agenda_step(agenda["id"], agenda["steps"], "failure")
				if agenda["next"] == "step" else library.agenda_culmination(agenda["id"], "failure"))
	return told

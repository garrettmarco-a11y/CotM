class_name LogLines
extends RefCounted
## Turns the entries of the public log into the lines the player reads. Spec:
## hub/specs/play-screen.md, 8. Nothing is worked out here, and the entries are
## only read.
##
## line(library, entries, index)
##     The line for the entry at that place, such as
##     "Æther 9 to 10 (+1 of +3): Gather Æther or Resources."
##     `entries` is the whole public log, in order, because some entries do not say
##     everything themselves: the target of a Censure stands in the `motion` before
##     its changes, and whether a sway was at a tribunal follows from what was
##     opened before it. `library` is a Library.
## heading(season)
##     What stands over the lines of one season: "Before the first season" for 0,
##     otherwise "Season 1" and so on.
##
## An unknown `kind`, `what` or `why` is shown as its id, and an error is reported.
## Names come from Library; chances and the names of Stances, actions and the like
## from Words. Phrases that only the log uses are here.

const PLAYER := "player"
const CENSURE := "censure"
const GRAND_COUNCILOR := "grand_councilor"

## Causes that stand alone. Those with an id after a colon are in _reason().
const REASONS := {
	"apprenti_return": "they are back",
	"aether_income": "a lasting gain",
	"tribunal": "the tribunal",
	"backlash": "Backlash, two or more 1s",
	"delegate": "an Apprenti at work",
	"actions_ended": "you end your actions",
	"season_end": "the season is over",
}


static func heading(season: int) -> String:
	return "Before the first season" if season == 0 else "Season %d" % season


static func line(library: Library, entries: Array, index: int) -> String:
	var entry: Dictionary = entries[index]
	match entry["kind"]:
		"change":
			return _change(library, entries, index)
		"stance":
			return "Your Stance is %s." % Words.stance(entry["stance"])
		"roll":
			return _roll(library, entry)
		"invest":
			return _invest(library, entry)
		"motion":
			var motion := _motion(library, entry["motion"], entry["target"])
			return ("You bring %s." if entry["motion"] == CENSURE else "On the table: %s.") % motion
		"sway":
			return _sway(library, entries, index)
		"vote":
			return "%s: %d for, %d against. %s." % [
				_motion(library, entry["motion"], entry["target"]),
				entry["votes_for"], entry["votes_against"],
				"It passes" if entry["passes"] else "It fails",
			]
		"tribunal":
			return "A tribunal: shall you be expelled?"
		"verdict":
			return ("The Council votes %d to %d to expel you." if entry["expelled"]
					else "The Council votes %d to %d on expelling you. You stay.") % [
				entry["votes_for"], entry["votes_against"]]
		"challenge_drawn":
			return "%s." % library.challenge_title(entry["challenge"])
		"challenge_declined":
			return "You decline: %s." % library.challenge_title(entry["challenge"])
		"challenge_done":
			return "%s, \"%s\": %s." % [
				library.challenge_title(entry["challenge"]),
				library.approach_label(entry["challenge"], entry["approach"]),
				_outcome(entry["success"]),
			]
		"challenge_lost":
			return "Gone from the table: %s." % library.challenge_title(entry["challenge"])
		"agenda_offered":
			return "You are offered %s." % " and ".join(entry["offered"].map(library.agenda_title))
		"agenda_chosen":
			return "You choose %s." % library.agenda_title(entry["agenda"])
		"agenda_completed":
			var region := ""
			if entry["region"] != "":
				region = ", in %s" % library.in_text(entry["region"])
			return "You complete %s%s." % [library.agenda_title(entry["agenda"]), region]
		"learned":
			return _learned(library, entry)
		"agenda_finished":
			return ("%s has finished what they were doing. It was %s. They have a second vote." % [
				library.rival_short(entry["who"]), library.agenda_title(entry["agenda"])])
		"ending":
			return "The game ends: %s." % library.ending_title(entry["ending"])
	return _unknown(entry["kind"], "kind")


# --- a changed number (8.1) ---

static func _change(library: Library, entries: Array, index: int) -> String:
	var entry: Dictionary = entries[index]
	var before: int = entry["before"]
	var after: int = entry["after"]
	var amount: int = entry["amount"]
	var due: int = entry["due"]
	var who: String = entry["who"]
	if who != PLAYER and entry["what"] == "influence" and entry["why"] == "rival:" + who:
		var invested := "%s puts %d %s into %s" % [
			library.rival_short(who), due, Words.term("influence"), library.in_text(entry["where"])]
		if amount == 0:
			return "%s, where they can have no more: %d." % [invested, after]
		return "%s: %d to %d." % [invested, before, after]

	var thing := _thing(library, entry)
	var reason := _reason(library, entries, index)
	if amount == 0:
		return "%s stays %d (0 of %+d): %s." % [thing, after, due, reason]
	var size := "%+d" % amount if amount == due else "%+d of %+d" % [amount, due]
	return "%s %d to %d (%s): %s." % [thing, before, after, size, reason]


static func _thing(library: Library, entry: Dictionary) -> String:
	var what: String = entry["what"]
	var who: String = entry["who"]
	if what in Words.BACKGROUNDS or Balance.BOOST_BACKGROUND.has(what):
		return library.name_of(what)
	match what:
		"actions":
			return "Actions left"
		"influence":
			if entry["where"] == "":
				return "Unused %s" % Words.term(what)
			var whose := "Your" if who == PLAYER else library.rival_short(who) + "'s"
			return "%s %s in %s" % [whose, Words.term(what), library.in_text(entry["where"])]
		"scrutiny":
			return Words.term(what)
		"busy":
			return "Busy %s" % library.name_of("apprenti")
		"regard":
			return "%s of %s" % [Words.term(what), library.rival_short(who)]
		"evidence":
			return "%s on %s" % [Words.term(what), library.rival_short(who)]
		"agenda_steps":
			return "Steps of your Agenda"
		"aether_income":
			return "Lasting %s each season" % library.name_of("aether")
	return _unknown(what, "what")


static func _reason(library: Library, entries: Array, index: int) -> String:
	var why: String = entries[index]["why"]
	if REASONS.has(why):
		return REASONS[why]
	var id := why.get_slice(":", 1)
	match why.get_slice(":", 0) if why.contains(":") else "":
		"origin":
			return library.choice_text(id)
		"order":
			return library.name_of(id)
		"stance":
			return Words.stance(id)
		"arena":
			return "you lead %s" % library.in_text(id)
		"motion":
			return _motion(library, id, _censured(entries, index) if id == CENSURE else "")
		"sway":
			return "you sway %s" % library.rival_short(id)
		"challenge":
			return library.challenge_title(id)
		"action":
			return Words.action(id)
		"boost":
			return "a boost for %s" % (
					Words.action(id) if Words.ACTIONS.has(id) else library.challenge_title(id))
		"rival":
			return "%s has finished" % library.rival_short(id)
		"scheme":
			return "%s's scheme" % library.rival_short(id)
	return _unknown(why, "why")


# --- everything else (8.2) ---

static func _roll(library: Library, entry: Dictionary) -> String:
	var result: Dictionary = entry["result"]
	var who: String = entry["who"]
	var dice := _faces(result["dice"])
	var opponent_dice := _faces(result["opponent_dice"])
	var successes: int = result["successes"]
	var counted := "%d %s" % [successes, "success" if successes == 1 else "successes"]
	var outcome := _outcome(result["success"])
	if who != PLAYER:
		if entry["why"] != "scheme:" + who:
			return _unknown(entry["why"], "why")
		var parts: Array = entry["opponent_parts"].map(_dice_part.bind(library))
		return "%s schemes against you: %s, against your %s (%s). %s to %d: %s." % [
			library.rival_short(who), dice, opponent_dice, ", ".join(parts),
			counted, result["difficulty"], outcome]

	var rolled := "You roll %s: %s" % [library.name_of(result["trait_id"]), dice]
	var chance := Words.chance(result["chance"])
	if result["kind"] == "opposed":
		return "%s, against %s's %s. %s to %d, a chance of %s: %s." % [
			rolled, library.rival_short(entry["opponent"]), opponent_dice,
			counted, result["difficulty"], chance, outcome]
	return "%s. %s of %d needed, a chance of %s: %s." % [
		rolled, counted, result["difficulty"], chance, outcome]


## Where some of the dice came from: "Foresight 3", "Guarded +2", "the Koinon +1".
static func _dice_part(part: Dictionary, library: Library) -> String:
	var source: String = part["source"]
	var amount: int = part["amount"]
	if Balance.BOOST_BACKGROUND.has(source):
		return "%s %d" % [library.name_of(source), amount]
	var id := source.get_slice(":", 1)
	var title := ""
	match source.get_slice(":", 0):
		"order":
			title = library.name_of(id)
		"stance":
			title = Words.stance(id)
		"arena":
			title = library.in_text(id)
		"minimum":
			title = "at least one die"
		_:
			title = _unknown(source, "source of dice")
	return "%s %+d" % [title, amount]


static func _invest(library: Library, entry: Dictionary) -> String:
	var contest := ""
	if entry["contested_by"] != "":
		contest = ", against %s, and %s" % [
			library.rival_short(entry["contested_by"]), "win" if entry["won"] else "lose"]
	var goes_in: int = entry["goes_in"]
	var wasted: int = entry["wasted"]
	var outcome := "%d %s in" % [goes_in, "goes" if goes_in == 1 else "go"]
	if wasted != 0:
		outcome += ", %d %s wasted" % [wasted, "is" if wasted == 1 else "are"]
	return "You invest %d in %s%s: %s." % [
		entry["amount"], library.in_text(entry["arena"]), contest, outcome]


static func _sway(library: Library, entries: Array, index: int) -> String:
	var entry: Dictionary = entries[index]
	var rival := library.rival_short(entry["who"])
	if _last_before(entries, index, _opens_a_council).get("kind", "") == "tribunal":
		return "%s will abstain." % rival
	return "%s's lean %s to %s." % [rival, _lean(entry["before"]), _lean(entry["after"])]


static func _learned(library: Library, entry: Dictionary) -> String:
	var rival := library.rival_short(entry["who"])
	match entry["what"]:
		"agenda_kind":
			return "What %s wants is %s." % [rival, Words.agenda_kind(entry["value"])]
		"agenda":
			return "%s is working on %s." % [rival, library.agenda_title(entry["value"])]
	return _unknown(entry["what"], "what")


# --- parts ---

## What a vote is about. `target` is needed only for Censure.
static func _motion(library: Library, motion: String, target: String) -> String:
	match motion:
		CENSURE:
			return "Censure of %s" % library.rival_short(target)
		GRAND_COUNCILOR:
			return library.agenda_title(motion)
	return library.motion_title(motion)


## The rival named by the last Censure that was brought before this entry.
static func _censured(entries: Array, index: int) -> String:
	var brought := _last_before(entries, index, _brings_censure)
	if brought.is_empty():
		push_error("LogLines: no Censure was brought before entry %d" % index)
	return brought.get("target", "")


## The nearest earlier entry that `fits`, or {} if there is none.
static func _last_before(entries: Array, index: int, fits: Callable) -> Dictionary:
	for i in range(index - 1, -1, -1):
		if fits.call(entries[i]):
			return entries[i]
	return {}


static func _brings_censure(entry: Dictionary) -> bool:
	return entry["kind"] == "motion" and entry["motion"] == CENSURE


static func _opens_a_council(entry: Dictionary) -> bool:
	return entry["kind"] in ["motion", "tribunal"]


static func _faces(dice: Array) -> String:
	return ", ".join(dice.map(str))


static func _outcome(success: bool) -> String:
	return "it works" if success else "it fails"


static func _lean(number: int) -> String:
	return "0" if number == 0 else "%+d" % number


static func _unknown(id: String, field: String) -> String:
	push_error("LogLines: unknown %s '%s'" % [field, id])
	return id

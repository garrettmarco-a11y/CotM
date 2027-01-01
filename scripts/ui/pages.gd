class_name Pages
extends RefCounted
## Which pages follow a command: the two tables of section 4.1 of
## hub/specs/play-screen.md. It only reads the public log and `view()`.
##
## Moving between `title` and `origin` is for the main scene. Here it is `title`
## until an origin is chosen.

## The step of a season that each page belongs to. Pages that are not here belong
## to none: `ending` has the step at which the game ended, the others come before
## the first season.
const STEP_OF := {
	"income": "income",
	"council": "council",
	"council_result": "council",
	"tribunal": "council",
	"tribunal_result": "council",
	"event": "diplomacy",
	"event_result": "diplomacy",
	"opportunity": "diplomacy",
	"delegate": "delegate",
	"actions": "actions",
	"action_result": "actions",
	"stance": "stance",
	"rivals": "rivals",
}
const ENDING := "ending"
const TIME_UP: Array[String] = ["time_up_rival", "time_up_seated"]

## The origin's step to its choice page.
const SETUP_PAGES := {
	"choose_origin": "title",
	"scene": "scene",
	"after": "scene",
	"choose_order": "order",
}
## The season's step to its choice page. `council` has two and is not here.
const STEP_PAGES := {
	"diplomacy": "event",
	"delegate": "delegate",
	"actions": "actions",
	"stance": "stance",
}


## The reading pages that the entries from place `from` on bring, in order, then the
## choice page if the game goes on. Each is {page, page_season, page_entries,
## ends_next}. `entries` is the whole public log and `view` is what `view()` gives.
##
## `page_entries` has every added entry of the page's season and step, so that of the
## last page before `ending` has the entry `ending` too.
static func after(entries: Array, from: int, view: Dictionary) -> Array[Dictionary]:
	var added := entries.slice(from)
	var pages: Array[Dictionary] = []
	for entry: Dictionary in added:
		pages.append_array(_brought_by(entry, added, view))
	for i in range(1, pages.size()):
		pages[i - 1]["ends_next"] = pages[i]["page"] == ENDING
	if view["ending"] == "":
		var page := _choice_page(view)
		if page != "":
			pages.append(_page(page, view["season"], []))
	return pages


static func _brought_by(entry: Dictionary, added: Array, view: Dictionary) -> Array[Dictionary]:
	var season: int = entry["season"]
	match entry["kind"]:
		"challenge_done":
			# In the step `actions` it is an opportunity that was taken.
			if entry["step"] != "actions":
				return [_telling("event_result", season, added)]
		"vote":
			# In the step `actions` it is the Grand Councilor vote.
			if entry["step"] != "actions":
				return [_telling("council_result", season, added)]
		"verdict":
			return [_telling("tribunal_result", season, added)]
		"challenge_drawn":
			# An event waits for its answer. An opportunity does not.
			if view["challenges"]["event"] != entry["challenge"]:
				return [_page("opportunity", season, [entry])]
		"stance":
			var income := _telling("income", season, added)
			if season == 1:
				return [income]
			return [_telling("rivals", season - 1, added), income]
		"agenda_completed":
			return [_telling("action_result", season, added)]
		"ending":
			var ending := _page(ENDING, season, [entry])
			if entry["ending"] in TIME_UP:
				return [_telling("rivals", season, added), ending]
			return [ending]
	return []


## The page of the step the rules are at, or "" if they stopped where nobody chooses.
static func _choice_page(view: Dictionary) -> String:
	var step: String = view["step"]
	if step == "council":
		return "tribunal" if view["scrutiny"]["sitting"] else "council"
	if STEP_PAGES.has(step):
		return STEP_PAGES[step]
	var origin_step: String = view["setup"]["step"]
	if step == "setup":
		if SETUP_PAGES.has(origin_step):
			return SETUP_PAGES[origin_step]
		if origin_step == "done" and view["agenda"]["id"] == "":
			return "agenda"
	push_error("Pages: no choice page at step '%s', origin '%s'" % [step, origin_step])
	return ""


## A page that tells of everything added in its season and step.
static func _telling(page: String, season: int, added: Array) -> Dictionary:
	return _page(page, season, added.filter(func(entry: Dictionary) -> bool:
			return entry["season"] == season and entry["step"] == STEP_OF[page]))


static func _page(page: String, season: int, entries: Array) -> Dictionary:
	return {
		"page": page,
		"page_season": season,
		"page_entries": entries.duplicate(true),
		"ends_next": false,
	}

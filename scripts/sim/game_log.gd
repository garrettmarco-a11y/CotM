class_name GameLog
extends RefCounted
## Everything that has happened in one game: every change to a number and every
## event, in order. Entries are never changed or removed, and only copies leave.
## Secret entries are kept in a list of their own, and the public list gives no
## sign of them. Spec: hub/specs/season-and-stances.md, L1 and L2.

## When things happen now. The season rules set both; an entry copies them.
var season: int = 0
var step: String = "setup"

var _public: Array[Dictionary] = []
var _secret: Array[Dictionary] = []


## Records a change to a number. `due` is what the rule asked for before any
## limit; if it is 0 there is nothing to record.
func change(who: String, what: String, where: String, before: int, after: int,
		due: int, why: String, secret: bool = false) -> void:
	if due == 0:
		return
	add("change", who, why, {
		"what": what,
		"where": where,
		"before": before,
		"after": after,
		"amount": after - before,
		"due": due,
	}, secret)


## Records anything else. `extra` holds the fields that only this kind has; it
## cannot replace the common ones.
func add(kind: String, who: String, why: String, extra: Dictionary = {},
		secret: bool = false) -> void:
	var entry := {
		"kind": kind,
		"season": season,
		"step": step,
		"who": who,
		"why": why,
	}
	var copied := extra.duplicate(true)
	for field in copied:
		if entry.has(field):
			push_error("GameLog: extra field '%s' of a '%s' entry would replace a common field" % [field, kind])
		else:
			entry[field] = copied[field]
	if secret:
		_secret.append(entry)
	else:
		_public.append(entry)


func public_entries() -> Array:
	return _public.duplicate(true)


func secret_entries() -> Array:
	return _secret.duplicate(true)


## How many public entries there are, so a caller can find those added since.
func public_count() -> int:
	return _public.size()

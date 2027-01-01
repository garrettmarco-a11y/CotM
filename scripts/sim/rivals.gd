class_name Rivals
extends RefCounted
## The records of the rivals, and what may be known of them (V1, V2, K1, K2 and D3
## in hub/specs/rivals.md). Whether a rival's secrets may be read is decided in
## public_part() and nowhere else.
##
## The functions that change a number hold it to its limits, log nothing and give
## {ok, amount}. In a game only GameState calls them.

const LOW := "low"
const MIDDLING := "middling"
const HIGH := "high"

## One for each rival, in table order, with the fields of V1.
var records: Array[Dictionary] = []


func _init() -> void:
	for id in Balance.RIVALS:
		records.append({
			"id": id,
			"regard": 0,
			"evidence": 0,
			"known": 0,
			"agenda": "",
			"plan": 0,
			"finished": false,
		})


func ids() -> Array[String]:
	return Balance.RIVALS.duplicate()


## The record itself, not a copy. Empty for an unknown id.
func of(id: String) -> Dictionary:
	for record in records:
		if record["id"] == id:
			return record
	return {}


## V2. Who likes the player least. The first in table order on a tie.
func least() -> String:
	var lowest := records[0]
	for record in records:
		if record["regard"] < lowest["regard"]:
			lowest = record
	return lowest["id"]


## V2. Who likes the player most.
func most() -> String:
	var regards := {}
	for record in records:
		regards[record["id"]] = record["regard"]
	return first_with_most(regards)


## The rule of most() for given numbers, rival to Regard, in table order.
static func first_with_most(regards: Dictionary) -> String:
	var highest := ""
	for id: String in regards:
		if highest == "" or regards[id] > regards[highest]:
			highest = id
	return highest


## S4. Who would scheme if the rivals acted now, or "".
func schemer() -> String:
	var id := least()
	return id if of(id)["regard"] <= Balance.SCHEME_REGARD else ""


## D3. The band of Regard a rival is in.
func band(id: String) -> String:
	var regard: int = of(id)["regard"]
	if regard <= Balance.REGARD_LOW:
		return LOW
	return HIGH if regard >= Balance.REGARD_HIGH else MIDDLING


## D3. The place of the line a rival says now within their band, counting from 0.
func line(state: GameState, id: String) -> int:
	for entry: Dictionary in state.data.rivals["rivals"]:
		if entry["id"] == id:
			return posmod(state.season - 1, entry["lines"][band(id)].size())
	return 0


## K2. Everything the interface may know of each rival. A hidden value looks the
## same whatever it is.
func public_part(state: GameState) -> Array[Dictionary]:
	var over := state.ending != ""
	var part: Array[Dictionary] = []
	for record in records:
		var id: String = record["id"]
		var revealed: bool = over or record["finished"]
		var kind_known: bool = revealed or record["known"] >= Balance.EVIDENCE_KIND
		var agenda_known: bool = revealed or record["known"] >= Balance.EVIDENCE_AGENDA
		var shown := {
			"id": id,
			"regard": record["regard"],
			"evidence": record["evidence"],
			"known": record["known"],
			"finished": record["finished"],
			"votes": Votes.rival_votes(state, id),
			"band": band(id),
			"line": line(state, id),
			"agenda_kind": state.data.agenda_kind(record["agenda"]) if kind_known else "",
			"agenda": record["agenda"] if agenda_known else "",
		}
		if over:
			shown["plan"] = record["plan"]
		part.append(shown)
	return part


func change_regard(id: String, amount: int) -> Dictionary:
	return _change(id, "regard", amount, Balance.REGARD_MIN, Balance.REGARD_MAX)


## K1. A rise also raises `known`, unless the rival is finished. `known` never falls.
func change_evidence(id: String, amount: int) -> Dictionary:
	var record := of(id)
	var result := _change(id, "evidence", amount, 0, maxi(0, record.get("evidence", 0) + amount))
	if result["amount"] > 0 and not record["finished"]:
		for level: int in [Balance.EVIDENCE_KIND, Balance.EVIDENCE_AGENDA]:
			if record["evidence"] >= level:
				record["known"] = maxi(record["known"], level)
	return result


func change_plan(id: String, amount: int) -> Dictionary:
	return _change(id, "plan", amount, 0, Balance.PLAN_GOAL)


## The records, in table order. It has secrets.
func snapshot() -> Array[Dictionary]:
	return records.duplicate(true)


func _change(id: String, field: String, amount: int, lowest: int, highest: int) -> Dictionary:
	var record := of(id)
	if record.is_empty():
		return {"ok": false, "amount": 0}
	var before: int = record[field]
	record[field] = clampi(before + amount, lowest, highest)
	return {"ok": true, "amount": record[field] - before}

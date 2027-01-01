class_name ChallengeState
extends RefCounted
## Which challenges came, which wait, and lasting income (H11 in
## hub/specs/challenges.md).

## Challenges drawn so far, in that order.
var drawn: Array[String] = []
## The event that waits for an answer, or "".
var event: String = ""
## Opportunities as {id, seasons_left}, in the order of arrival.
var table: Array[Dictionary] = []
## Æther gained in every later Income.
var aether_income: int = 0


func snapshot() -> Dictionary:
	return {
		"drawn": drawn.duplicate(),
		"event": event,
		"table": table.duplicate(true),
		"aether_income": aether_income,
	}

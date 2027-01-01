class_name AgendaState
extends RefCounted
## The player's Agenda and how far it is (G10 in hub/specs/agendas.md).

## The two offered, Scholarly first. Empty before the offer.
var offered: Array[String] = []
## "" until one is chosen.
var id: String = ""
## Steps done.
var steps: int = 0
var completed: bool = false


func snapshot() -> Dictionary:
	return {
		"offered": offered.duplicate(),
		"id": id,
		"steps": steps,
		"completed": completed,
	}

class_name CouncilState
extends RefCounted
## What the Council remembers (C11 in hub/specs/council-and-motions.md).

## Motions drawn so far, in that order.
var drawn: Array[String] = []
## "" when no motion is on the table.
var motion: String = ""
var target: String = ""
## Rival to the sum of the sways in this meeting, with zeros.
var sways: Dictionary = _no_sways()
var sways_used: int = 0
## The rivals who voted with the player in the last meeting, in table order.
var voted_with: Array[String] = []


## Clears what belongs to one meeting. What was drawn and who voted together stay.
func clear_meeting() -> void:
	motion = ""
	target = ""
	sways = _no_sways()
	sways_used = 0


func snapshot() -> Dictionary:
	return {
		"drawn": drawn.duplicate(),
		"motion": motion,
		"target": target,
		"sways": sways.duplicate(),
		"sways_used": sways_used,
		"voted_with": voted_with.duplicate(),
	}


static func _no_sways() -> Dictionary:
	var none := {}
	for rival in Balance.RIVALS:
		none[rival] = 0
	return none

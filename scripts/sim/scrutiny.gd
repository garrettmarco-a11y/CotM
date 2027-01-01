class_name Scrutiny
extends RefCounted
## How closely the Council watches the player, when a tribunal is due, and the
## warning (S1, T1 and V1 in hub/specs/scrutiny-and-tribunals.md).

const DUE := "due"
const NEAR := "near"

var value: int = Balance.SCRUTINY_START
## Tribunals in which the player was not expelled.
var survived: int = 0
## True while a tribunal has begun and its votes have not been counted.
var sitting: bool = false


func is_due() -> bool:
	return value >= Balance.TRIBUNAL_SCRUTINY


## V1. {level, to_lose}: how near a tribunal is, and how much Scrutiny must go
## before the next Council begins.
func warning(state: GameState) -> Dictionary:
	var highest_safe := Balance.TRIBUNAL_SCRUTINY - 1
	var council_follows := (state.season > 0 and state.season < Balance.SEASONS
			and state.ending == "" and not sitting)
	if council_follows and is_due():
		return {"level": DUE, "to_lose": value - highest_safe}
	if council_follows and value == highest_safe:
		return {"level": NEAR, "to_lose": 0}
	return {"level": "", "to_lose": 0}


## Holds to the limits, logs nothing and gives {ok, amount}. In a game only
## GameState calls it.
func change(amount: int) -> Dictionary:
	var before := value
	value = clampi(before + amount, Balance.SCRUTINY_MIN, Balance.SCRUTINY_MAX)
	return {"ok": true, "amount": value - before}


func snapshot() -> Dictionary:
	return {"value": value, "survived": survived, "sitting": sitting}

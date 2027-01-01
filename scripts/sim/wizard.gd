class_name Wizard
extends RefCounted
## The player's wizard: traits, Backgrounds, Apprenti and what the Order gives
## (W1 to W5 and W7 in hub/specs/wizard-and-origins.md).
##
## The functions that change a number hold it to its limits, log nothing and give
## {ok, amount}: whether it was accepted, and what really changed, after - before.
## In a game only GameState calls them.

const TRAITS: Array[String] = ["potence", "charisma", "foresight"]
const MAGERY := "magery"
const BACKGROUNDS: Array[String] = ["aether", "allies", "apprenti", "prestige", "resources"]
## The one Background that is made busy and never paid.
const APPRENTI := "apprenti"

var name: String = ""
var people: String = ""
var order: String = ""
var potence: int = Balance.TRAIT_START
var charisma: int = Balance.TRAIT_START
var foresight: int = Balance.TRAIT_START
var aether: int = Balance.START_AETHER
var allies: int = Balance.START_ALLIES
## All of them, the busy ones included.
var apprenti: int = Balance.START_APPRENTI
var prestige: int = Balance.START_PRESTIGE
var resources: int = Balance.START_RESOURCES
var busy: int = 0


## A trait without any bonus, Magery included. 0 for an unknown id.
func value(trait_id: String) -> int:
	if trait_id == MAGERY:
		return magery()
	return get(trait_id) if trait_id in TRAITS else 0


## W3. The average of the other traits, rounded to the nearest whole number.
func magery() -> int:
	@warning_ignore("integer_division")
	return (potence + charisma + foresight + 1) / TRAITS.size()


## How many there are of a Background. 0 for an unknown id.
func held(id: String) -> int:
	return get(id) if id in BACKGROUNDS else 0


func free_apprenti() -> int:
	return apprenti - busy


## W7. The bonus dice of the Order on rolls with a trait.
func order_dice(trait_id: String) -> int:
	return Balance.INDAGO_MAGERY_DICE if order == "indago" and trait_id == MAGERY else 0


## W7. How much more Æther the Order gives when gathering it.
func gather_bonus() -> int:
	return Balance.ARS_GATHER_AETHER if order == "ars" else 0


## Whether all of a price in Backgrounds is there. Apprenti cannot be paid.
func can_pay(price: Dictionary) -> bool:
	for id: String in price:
		if id not in BACKGROUNDS or id == APPRENTI or price[id] < 0 or price[id] > held(id):
			return false
	return true


func change_trait(id: String, amount: int) -> Dictionary:
	if id not in TRAITS:
		return _refused()
	return _put(id, clampi(get(id) + amount, Balance.TRAIT_MIN, Balance.TRAIT_MAX))


func gain(id: String, amount: int) -> Dictionary:
	if id not in BACKGROUNDS or amount < 0:
		return _refused()
	return _put(id, mini(get(id) + amount, Balance.BACKGROUND_MAX))


## Free Apprenti are lost first, so the number busy falls only if too few are left.
func lose(id: String, amount: int) -> Dictionary:
	if id not in BACKGROUNDS or amount < 0:
		return _refused()
	var result := _put(id, maxi(get(id) - amount, Balance.BACKGROUND_MIN))
	busy = mini(busy, apprenti)
	return result


## Pays all of it or nothing. `amount` is the sum over all Backgrounds.
func pay(price: Dictionary) -> Dictionary:
	if not can_pay(price):
		return _refused()
	var total := 0
	for id: String in price:
		total += _put(id, get(id) - price[id])["amount"]
	return {"ok": true, "amount": total}


func make_busy(count: int) -> Dictionary:
	if count < 0 or count > free_apprenti():
		return _refused()
	return _put("busy", busy + count)


func return_all() -> Dictionary:
	return _put("busy", 0)


func snapshot() -> Dictionary:
	return {
		"name": name,
		"people": people,
		"order": order,
		"potence": potence,
		"charisma": charisma,
		"foresight": foresight,
		"aether": aether,
		"allies": allies,
		"apprenti": apprenti,
		"prestige": prestige,
		"resources": resources,
		"busy": busy,
	}


func _put(field: String, after: int) -> Dictionary:
	var before: int = get(field)
	set(field, after)
	return {"ok": true, "amount": after - before}


static func _refused() -> Dictionary:
	return {"ok": false, "amount": 0}

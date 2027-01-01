class_name Dice
extends RefCounted
## Every roll of the game: its chance, its preview, the draw and the result.
## The rules are hub/specs/dice-and-boosts.md, and R1 to R10 below are its rules.
## Nothing here changes a wizard. The result says what the caller has to pay.

const RIVAL_SOURCE := "rival"
const MINIMUM_SOURCE := "minimum"
const BACKLASH_TRAIT := "magery"
## The one Background that is made busy by a boost instead of being spent.
const BUSY_BACKGROUND := "apprenti"

## Pools and difficulties below this have their chances worked out beforehand, since
## every list of actions asks for the same few again.
const TABLE_SIZE := 20

## By dice and difficulty, and by dice and the opponent's dice. Made when the class is
## loaded and never changed, so games may be played in several threads at once.
static var _chances := _table(_ordinary)
static var _opposed_chances := _table(_opposed)


## R7. The chance that `dice` dice give at least `difficulty` successes.
static func chance(dice: int, difficulty: int) -> float:
	return (_chances[dice][difficulty] if _in_table(dice, difficulty)
			else _ordinary(dice, difficulty))


## R7. The chance that the roller reaches the opponent's successes.
static func opposed_chance(dice: int, opponent_dice: int) -> float:
	return (_opposed_chances[dice][opponent_dice] if _in_table(dice, opponent_dice)
			else _opposed(dice, opponent_dice))


## R7. The chance of enough 1s for Backlash on a Magery roll.
static func backlash_chance(dice: int) -> float:
	return _at_least(dice, Balance.BACKLASH_ONES, 1.0 / Balance.DIE_SIDES)


## R8. "0%" always means impossible and "100%" always means certain.
static func percent_text(chance_value: float) -> String:
	if chance_value == 0.0:
		return "0%"
	if chance_value == 1.0:
		return "100%"
	if chance_value < 0.01:
		return "<1%"
	if chance_value > 0.99:
		return ">99%"
	# The small amount keeps a half that is stored slightly too low rounding up.
	return "%d%%" % floori(chance_value * 100.0 + 0.5 + 0.000000001)


## R8. What the player is shown before committing. The fields of `request` are in
## R9. Returns an empty dictionary if the request is a mistake.
static func preview(request: Dictionary) -> Dictionary:
	var opposed := request.has("opponent")
	if opposed == request.has("difficulty") or not request.has("base"):
		return {}
	if opposed and not request["opponent"].has("base"):
		return {}
	if not opposed and int(request["difficulty"]) < 0:
		return {}

	var trait_id: String = request.get("trait_id", "")
	var price: Dictionary = request.get("price", {})
	var parts := _parts(request)
	var base_dice := _sum(parts)
	var made := {
		"kind": "opposed" if opposed else "ordinary",
		"trait_id": trait_id,
		"parts": parts,
		"base_dice": base_dice,
	}
	if opposed:
		made["opponent_parts"] = _parts(request["opponent"])
		made["opponent_dice"] = _sum(made["opponent_parts"])
	else:
		made["difficulty"] = int(request["difficulty"])

	made.merge(_boosts(trait_id, request, price))

	var options: Array[Dictionary] = []
	for boosts in range(made["boosts_available"] + 1):
		var dice: int = base_dice + boosts
		options.append({
			"boosts": boosts,
			"dice": dice,
			"chance": opposed_chance(dice, made["opponent_dice"]) if opposed
					else chance(dice, made["difficulty"]),
			"backlash_chance": backlash_chance(dice) if trait_id == BACKLASH_TRAIT else 0.0,
		})
	made["options"] = options
	made["price"] = price.duplicate(true)
	made["on_success"] = request.get("on_success", {}).duplicate(true)
	made["on_failure"] = request.get("on_failure", {}).duplicate(true)
	return made


## R9. Draws `count` faces, one call to the generator for each.
static func draw(count: int, rng: RandomNumberGenerator) -> Array[int]:
	var faces: Array[int] = []
	for i in range(count):
		faces.append(rng.randi_range(1, Balance.DIE_SIDES))
	return faces


## R2, R3 and R10. The result of given faces. Returns an empty dictionary if the
## boosts are not available or the number of faces does not match the pool.
static func resolve(made: Dictionary, boosts: int, dice: Array, opponent_dice: Array = []) -> Dictionary:
	if not _can_boost(made, boosts):
		return {}
	if dice.size() != made["base_dice"] + boosts:
		return {}
	if opponent_dice.size() != made.get("opponent_dice", 0):
		return {}

	var successes := _successes(dice)
	var difficulty: int = (_successes(opponent_dice) if made["kind"] == "opposed"
			else made["difficulty"])
	var ones := dice.count(1)
	var makes_busy: bool = made["boost_background"] == BUSY_BACKGROUND
	return {
		"kind": made["kind"],
		"trait_id": made["trait_id"],
		"success": successes >= difficulty,
		"dice": dice.duplicate(),
		"successes": successes,
		"difficulty": difficulty,
		"opponent_dice": opponent_dice.duplicate(),
		"ones": ones,
		"backlash": made["trait_id"] == BACKLASH_TRAIT and ones >= Balance.BACKLASH_ONES,
		"chance": made["options"][boosts]["chance"],
		"boosts": boosts,
		"boost_background": made["boost_background"],
		"spent": 0 if makes_busy else boosts,
		"made_busy": boosts if makes_busy else 0,
	}


## R9. Draws the roller's dice, then the opponent's, and resolves them. Draws
## nothing and returns an empty dictionary if the boosts are not available.
static func roll(made: Dictionary, boosts: int, rng: RandomNumberGenerator) -> Dictionary:
	if not _can_boost(made, boosts):
		return {}
	var dice := draw(made["base_dice"] + boosts, rng)
	var opponent_dice := draw(made.get("opponent_dice", 0), rng)
	return resolve(made, boosts, dice, opponent_dice)


## R1, steps 1 to 3, for either side. The amounts add up to the dice of the pool.
static func _parts(side: Dictionary) -> Array[Dictionary]:
	var trait_id: String = side.get("trait_id", "")
	var parts: Array[Dictionary] = [{
		"source": RIVAL_SOURCE if trait_id == "" else trait_id,
		"amount": int(side["base"]),
	}]
	for modifier in side.get("modifiers", []):
		if int(modifier["amount"]) != 0:
			parts.append({"source": modifier["source"], "amount": int(modifier["amount"])})
	var missing := Balance.MIN_DICE - _sum(parts)
	if missing > 0:
		parts.append({"source": MINIMUM_SOURCE, "amount": missing})
	return parts


static func _sum(parts: Array[Dictionary]) -> int:
	var total := 0
	for part in parts:
		total += part["amount"]
	return total


## R4 and R5. Which Background boosts the roll, how many boosts are available,
## and why there are none.
static func _boosts(trait_id: String, request: Dictionary, price: Dictionary) -> Dictionary:
	var background: String = Balance.BOOST_BACKGROUND.get(trait_id, "")
	var limit := int(request.get("boost_limit", Balance.BOOST_LIMIT))
	var held := int(request.get("held", 0))
	var busy := int(request.get("busy", 0)) if background == BUSY_BACKGROUND else 0
	var free := maxi(0, held - busy)
	var available := 0
	var blocked := ""
	if limit <= 0 or background == "":
		blocked = "not_allowed"
	elif held <= 0:
		blocked = "none_held"
	elif free == 0:
		blocked = "all_busy"
	else:
		available = maxi(0, mini(limit, free - int(price.get(background, 0))))
		if available == 0:
			blocked = "needed_for_price"
	return {
		"boost_background": background,
		"boost_limit": limit,
		"boosts_available": available,
		"boost_blocked": blocked,
	}


static func _can_boost(made: Dictionary, boosts: int) -> bool:
	return not made.is_empty() and boosts >= 0 and boosts <= made["boosts_available"]


static func _successes(dice: Array) -> int:
	var total := 0
	for face in dice:
		if face >= Balance.SUCCESS_FACE:
			total += 1
	return total


## The share of a die's faces that are a success.
static func _success_share() -> float:
	return float(Balance.DIE_SIDES - Balance.SUCCESS_FACE + 1) / Balance.DIE_SIDES


static func _ordinary(dice: int, difficulty: int) -> float:
	return _at_least(dice, difficulty, _success_share())


static func _opposed(dice: int, opponent_dice: int) -> float:
	var total := 0.0
	for successes in range(opponent_dice + 1):
		total += _exactly(opponent_dice, successes, _success_share()) * chance(dice, successes)
	return total


## What `work_out` gives for every two numbers below TABLE_SIZE.
static func _table(work_out: Callable) -> Array[PackedFloat64Array]:
	var table: Array[PackedFloat64Array] = []
	for dice in TABLE_SIZE:
		var row := PackedFloat64Array()
		for other in TABLE_SIZE:
			row.append(work_out.call(dice, other))
		table.append(row)
	return table


static func _in_table(dice: int, other: int) -> bool:
	return dice >= 0 and dice < TABLE_SIZE and other >= 0 and other < TABLE_SIZE


## The chance that at least `wanted` of `dice` dice show a face whose share is
## `share`.
static func _at_least(dice: int, wanted: int, share: float) -> float:
	if wanted <= 0:
		return 1.0
	var total := 0.0
	for count in range(wanted, dice + 1):
		total += _exactly(dice, count, share)
	return total


static func _exactly(dice: int, count: int, share: float) -> float:
	var ways := 1.0
	for i in range(count):
		ways = ways * (dice - i) / (i + 1)
	return ways * pow(share, count) * pow(1.0 - share, dice - count)

extends RefCounted
## Finds a seed that gives a wanted outcome, so that a test can play a whole
## action both ways. See "How a test fixes an outcome" in
## hub/specs/dice-and-boosts.md.
##
##   const FindSeed := preload("res://tests/find_seed.gd")
##   rng.seed = FindSeed.find(preview, 1, {"success": false})

const LAST_SEED := 10000


## The first seed from 1 to LAST_SEED whose result has every field of `wanted`,
## such as {"success": true, "backlash": false}. Returns 0 if there is none.
## If the action draws anything before its roll, `draw_before` is called with
## the generator and makes the same draws.
static func find(preview: Dictionary, boosts: int, wanted: Dictionary,
		draw_before := Callable()) -> int:
	if preview.is_empty():
		return 0
	for seed_value in range(1, LAST_SEED + 1):
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		if draw_before.is_valid():
			draw_before.call(rng)
		var dice := Dice.draw(preview["base_dice"] + boosts, rng)
		var opponent_dice := Dice.draw(preview.get("opponent_dice", 0), rng)
		var result := Dice.resolve(preview, boosts, dice, opponent_dice)
		if result.is_empty():
			return 0
		if _matches(result, wanted):
			return seed_value
	return 0


static func _matches(result: Dictionary, wanted: Dictionary) -> bool:
	for field in wanted:
		if result[field] != wanted[field]:
			return false
	return true

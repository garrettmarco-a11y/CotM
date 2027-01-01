class_name Votes
extends RefCounted
## Counting votes, apart from who votes how, so that a motion, a tribunal and the
## Grand Councilor vote share it (C7 in hub/specs/council-and-motions.md).

const FOR := "for"
const AGAINST := "against"


## Each ballot is {who, side, votes}. A tie does not pass.
static func count(ballots: Array, needed_for: int = 0) -> Dictionary:
	var votes_for := 0
	var votes_against := 0
	for ballot: Dictionary in ballots:
		if ballot["side"] == FOR:
			votes_for += ballot["votes"]
		elif ballot["side"] == AGAINST:
			votes_against += ballot["votes"]
	return {
		"votes_for": votes_for,
		"votes_against": votes_against,
		"passes": votes_for > votes_against and votes_for >= needed_for,
	}


## Whether an Order that nobody leads votes with the player. False for any other.
static func follows_player(state: GameState, order: String) -> bool:
	if state.wizard == null or state.wizard.order == "" or order == state.wizard.order:
		return false
	if order in Balance.RIVALS or order not in state.arenas.ids_of_kind(state, "order"):
		return false
	var own := state.arenas.of(Arenas.PLAYER, order)
	if own < Balance.FOLLOW_INFLUENCE:
		return false
	for rival in Balance.RIVALS:
		if state.arenas.of(rival, order) >= own:
			return false
	return true


static func rival_votes(state: GameState, rival: String) -> int:
	return Balance.FINISHED_RIVAL_VOTES if state.rivals.of(rival)["finished"] else Balance.ORDER_VOTES


## player, rival, follows or unled.
static func role(state: GameState, order: String) -> String:
	if state.wizard != null and order == state.wizard.order:
		return "player"
	if order in Balance.RIVALS:
		return "rival"
	return "follows" if follows_player(state, order) else "unled"

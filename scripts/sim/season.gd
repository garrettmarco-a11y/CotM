class_name Season
extends RefCounted
## Which step comes next, the Stance, and the end of a season and of the game (S1, S2,
## S5, S6, E1 and E2 in hub/specs/season-and-stances.md; section 4.1 of
## hub/specs/rules-code.md).
##
## A rule class only says that its step is over. Nothing else moves the game on.

const ACTIONS_STEP := "actions"
const STANCE_STEP := "stance"
const CHOOSE_STANCE := "choose_stance"
const WHY_ACTIONS_ENDED := "actions_ended"
const WHY_SEASON_END := "season_end"
## What a Stance with a gift can bring, in the order shown.
const GIFTS: Array[String] = ["allies", "resources"]

const TIME_UP_RIVAL := "time_up_rival"
const TIME_UP_SEATED := "time_up_seated"


## Goes on from step to step until the player has to choose, or the game has ended.
static func run_on(state: GameState) -> void:
	while state.step_over and state.ending == "":
		_go_on(state)


## Command. What is left of the actions is lost.
static func end_actions(state: GameState) -> Dictionary:
	var reason := Answers.general(state, ACTIONS_STEP, true)
	if reason != "":
		return Answers.refuse(reason)
	state.set_actions(0, WHY_ACTIONS_ENDED)
	state.step_over = true
	return Answers.ok()


## S5. Command. The Stance comes into force when the next season begins. `gift` is one
## of GIFTS for a Stance that brings one, and "" for any other.
static func choose_stance(state: GameState, stance: String, gift: String) -> Dictionary:
	var known := Balance.STANCES.has(stance) and gift in _gifts(stance)
	var reason := Answers.general(state, STANCE_STEP, known)
	if reason != "":
		return Answers.refuse(reason)
	state.next_stance = stance
	state.next_gift = gift
	state.step_over = true
	return Answers.ok()


## One entry for each Stance, and for one with a gift one for each gift, as
## "<stance>:<gift>".
static func stance_entries(state: GameState) -> Array[Dictionary]:
	var reason := Answers.general(state, STANCE_STEP, true)
	var list: Array[Dictionary] = []
	for stance: String in Balance.STANCES:
		for gift in _gifts(stance):
			var choice := stance if gift == "" else "%s:%s" % [stance, gift]
			list.append(Answers.entry(CHOOSE_STANCE, choice, reason))
	return list


## The gifts that can be chosen with a Stance: only "" for one that brings none.
static func _gifts(stance: String) -> Array[String]:
	return GIFTS if Balance.STANCES[stance]["gift"] > 0 else [""] as Array[String]


## Does what follows the step that is over.
static func _go_on(state: GameState) -> void:
	var season := state.season
	match state.step:
		GameState.SETUP:
			if state.agenda.id == "":
				state.step_over = false
				Agenda.offer(state)
			else:
				_begin_season(state, 1, Balance.FIRST_STANCE, "")
		"income":
			state.enter(season, "council")
			if state.scrutiny.is_due():
				Tribunal.begin(state)
			else:
				Council.begin(state)
		"council":
			state.enter(season, "diplomacy")
			Challenges.begin(state)
		"diplomacy":
			state.enter(season, "delegate")
		"delegate":
			state.enter(season, ACTIONS_STEP)
		ACTIONS_STEP:
			# In the last season there is no Stance to choose.
			if season < Balance.SEASONS:
				state.enter(season, STANCE_STEP)
			else:
				_rivals_act(state)
		STANCE_STEP:
			_rivals_act(state)
		"rivals":
			_end_season(state)


static func _rivals_act(state: GameState) -> void:
	state.enter(state.season, "rivals")
	RivalTurn.run(state)


## S6.
static func _end_season(state: GameState) -> void:
	state.set_influence(0, WHY_SEASON_END)
	Challenges.end_season(state)
	if state.season < Balance.SEASONS:
		_begin_season(state, state.season + 1, state.next_stance, state.next_gift)
	else:
		state.finish(_last_ending(state))


static func _begin_season(state: GameState, season: int, stance: String, gift: String) -> void:
	state.enter(season, "income")
	state.stance = stance
	state.gift = gift
	state.next_stance = ""
	state.next_gift = ""
	state.done_this_season.clear()
	state.arenas.begin_season()
	state.game_log.add("stance", GameState.PLAYER, "stance:" + stance, {"stance": stance})
	Income.run(state)


## E1. The ending when time has run out.
static func _last_ending(state: GameState) -> String:
	for rival in state.rivals.ids():
		if state.rivals.of(rival)["finished"]:
			return TIME_UP_RIVAL
	return TIME_UP_SEATED

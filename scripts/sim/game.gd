class_name Game
extends RefCounted
## One whole game, as the interface and the headless players use it: the commands, and
## everything that can be read (section 5 of hub/specs/rules-code.md).
##
## Each command gives {ok, reason}. One that is accepted also carries the game on to the
## next point where the player has to choose. Reading changes and draws nothing, and
## gives copies. A reading with `foresee` leaves out the entries' `outcomes` and `after`
## when it is false, and then takes far less time.

## Every command, by name.
const COMMANDS: Array[String] = [
	"choose_origin", "choose", "continue_origin", "choose_order", "choose_agenda",
	"bring_censure", "sway", "vote", "call_vote",
	"answer_event", "decline_event",
	"delegate", "skip_delegate",
	"act", "end_actions",
	"choose_stance",
]

## Only tests touch it.
var _state: GameState
var _log_from: int = 0


## A new game, or null if the data has faults. The caller has set the generator's seed.
static func start(data: GameData, rng: RandomNumberGenerator) -> Game:
	if not data.faults.is_empty():
		return null
	return from_state(GameState.make(data, rng))


## Wraps a state that already exists. For tests.
static func from_state(state: GameState) -> Game:
	var game := Game.new()
	game._state = state
	return game


# --- Commands ---

func choose_origin(name: String, origin: String) -> Dictionary:
	return _command(OriginFlow.choose_origin.bind(name, origin))


func choose(choice: String) -> Dictionary:
	return _command(OriginFlow.choose.bind(choice))


func continue_origin() -> Dictionary:
	return _command(OriginFlow.continue_on)


func choose_order(order: String) -> Dictionary:
	return _command(OriginFlow.choose_order.bind(order))


func choose_agenda(id: String) -> Dictionary:
	return _command(Agenda.choose.bind(id))


func bring_censure(rival: String) -> Dictionary:
	return _command(Council.bring_censure.bind(rival))


## In a tribunal as in an ordinary meeting.
func sway(rival: String, side: String) -> Dictionary:
	if _state.scrutiny.sitting:
		return _command(Tribunal.sway.bind(rival, side))
	return _command(Council.sway.bind(rival, side))


func vote(side: String) -> Dictionary:
	return _command(Council.vote.bind(side))


func call_vote() -> Dictionary:
	return _command(Tribunal.call_vote)


func answer_event(choice: String, boosts: int = 0) -> Dictionary:
	return _command(Challenges.answer.bind(choice, boosts))


func decline_event() -> Dictionary:
	return _command(Challenges.decline)


func delegate(what: String) -> Dictionary:
	return _command(Delegate.run.bind(what))


func skip_delegate() -> Dictionary:
	return _command(Delegate.skip)


func act(id: String, choice: String = "", boosts: int = 0) -> Dictionary:
	return _command(Actions.act.bind(id, choice, boosts))


func end_actions() -> Dictionary:
	return _command(Season.end_actions)


func choose_stance(stance: String, gift: String = "") -> Dictionary:
	return _command(Season.choose_stance.bind(stance, gift))


# --- Reading ---

func setup() -> Dictionary:
	return OriginFlow.read(_state)


## Without `with_log` it has no `log` and no `secret_log`, which grow all game.
func view(with_log: bool = true) -> Dictionary:
	return GameView.read(_state, with_log)


func arenas() -> Array[Dictionary]:
	return ArenaReport.read(_state)


## {} if no ordinary meeting is open.
func meeting() -> Dictionary:
	return Council.meeting(_state)


func tribunal() -> Dictionary:
	return Tribunal.read(_state)


## {} if no event waits.
func event(foresee: bool = true) -> Dictionary:
	return Challenges.event(_state, foresee)


func table(foresee: bool = true) -> Array[Dictionary]:
	return Challenges.table(_state, foresee)


func delegate_options() -> Array[Dictionary]:
	return Delegate.entries(_state)


func stances() -> Array[Dictionary]:
	return Season.stance_entries(_state)


func actions(foresee: bool = true) -> Array[Dictionary]:
	return Actions.list(_state, foresee)


## How many public entries there were before the last accepted command. What it added
## is view().log from there on.
func log_from() -> int:
	return _log_from


## For tests only: it has secrets.
func snapshot() -> Dictionary:
	return _state.snapshot()


## The one form of every command. `rule` is a command of a rule class, which is given
## the state.
func _command(rule: Callable) -> Dictionary:
	var before := _state.game_log.public_count()
	var answer: Dictionary = rule.call(_state)
	if answer["ok"]:
		_log_from = before
		Season.run_on(_state)
	return answer

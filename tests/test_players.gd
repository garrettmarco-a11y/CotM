extends RefCounted
## The two headless players: H1, H3a to H3p and H4a to H4c of hub/specs/agendas.md, and
## whole games by both. How often they succeed is not asked here.

const AGENDAS: Array[String] = ["canto_magica", "forbidden_arts", "imperium", "grand_councilor"]
const SENSIBLE := "sensible"
const RANDOM := "random"
const PLAYERS: Array[String] = [SENSIBLE, RANDOM]
const ENDINGS: Array[String] = ["agenda_completed", "time_up_seated", "time_up_rival", "expelled"]
const GAMES := 5
const MOST_COMMANDS := 300
## Added to the seed of the game for the generator of the random player.
const RANDOM_SEED := 1000000
const H1_SEEDS := 8
const DEALS := [[0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]]
const PLANS := [[0, 0, 0], [4, 4, 4], [1, 2, 3]]


# --- H1 ---

func test_h1_hidden_numbers_change_no_answer() -> String:
	# Each: the decision, what makes the game, and the commands that may answer it.
	var states := [
		["choose_origin", _before_season_1.bind(0), ["choose_origin"]],
		["scene", _before_season_1.bind(1), ["choose"]],
		["after", _before_season_1.bind(4), ["continue_origin"]],
		["choose_order", _before_season_1.bind(5), ["choose_order"]],
		["choose_agenda", _before_season_1.bind(6), ["choose_agenda"]],
	]
	var council := ["bring_censure", "sway", "vote"]
	for agenda in AGENDAS:
		for row: Array in [
			["council", {"step": "council", "motion": "vault", "foundation": true}, council],
			["council", {"step": "council", "motion": "archive", "evidence": [2, 2, 0]}, council],
			["council", {"step": "council", "motion": "censure", "target": "vendex"}, council],
			["tribunal", {"step": "council", "sitting": true, "scrutiny": 5}, ["sway", "call_vote"]],
			["diplomacy", {"step": "diplomacy", "event": "child_from_lothren"},
				["answer_event", "decline_event"]],
			["diplomacy", {"step": "diplomacy", "event": "colleague_dines"},
				["answer_event", "decline_event"]],
			["delegate", {"step": "delegate"}, ["delegate", "skip_delegate"]],
			["actions", {}, ["act"]],
			["actions", {"foundation": true}, ["act"]],
			["actions", {"foundation": true, "steps": Balance.AGENDAS[agenda]["steps"]}, ["act"]],
			["actions", {"table": ["legions_unpaid", "koinon_price"]}, ["act"]],
			["actions", {"foundation": true, "done": ["further_agenda"], "influence": 0}, ["act"]],
			["actions", {"actions": 0}, ["end_actions"]],
			["stance", {"step": "stance"}, ["choose_stance"]],
			["stance", {"step": "stance", "scrutiny": 4}, ["choose_stance"]],
		]:
			var changes: Dictionary = row[1].merged({"agenda": agenda})
			states.append([row[0], GameFixtures.game.bind("N", changes), row[2], agenda])

	for state: Array in states:
		var agenda: String = state[3] if state.size() > 3 else "imperium"
		var others := AGENDAS.filter(func(id: String) -> bool: return id != agenda)
		var first_seen := {}
		var first_answers := []
		var first_secrets: Array = []
		for deal: Array in DEALS:
			for plans: Array in PLANS:
				var game: Game = state[1].call()
				for i in 3:
					game._state.rivals.records[i]["agenda"] = others[deal[i]]
					game._state.rivals.records[i]["plan"] = plans[i]
				var seen := Sight.of(game)
				var answers := [_player(SENSIBLE, agenda, 0).answer(seen)]
				for seed_value in range(1, H1_SEEDS + 1):
					answers.append(_player(RANDOM, agenda, seed_value).answer(seen))
				if first_seen.is_empty():
					first_seen = seen
					first_answers = answers
					first_secrets = game.snapshot()["rivals"]
					if seen["decision"] != state[0]:
						return "expected the decision %s, got %s" % [state[0], seen["decision"]]
					for wanted: Dictionary in answers:
						if wanted["command"] not in state[2]:
							return "%s, %s: %s" % [state[0], agenda, wanted]
						var again: Game = state[1].call()
						if not again.callv(wanted["command"], wanted["args"])["ok"]:
							return "%s, %s: refused %s" % [state[0], agenda, wanted]
				elif game.snapshot()["rivals"] == first_secrets:
					return "%s: two copies are the same" % state[0]
				if seen != first_seen or answers != first_answers:
					return "%s, %s: differs with the deal %s and the plans %s" % [
						state[0], agenda, deal, plans]
	return ""


func test_h1_only_what_a_person_could_see() -> String:
	var rows := []
	for changes: Dictionary in [
		{"step": "council", "motion": "vault"}, {"step": "diplomacy", "event": "sealed_granary"},
		{"step": "delegate"}, {"table": ["legions_unpaid"]}, {"step": "stance"},
	]:
		var game := GameFixtures.game("N", changes)
		var before := game.snapshot()
		var seen := Sight.of(game)
		rows.append(["plain", _fault_in(seen), ""])
		_spoil(seen)
		rows.append(["a copy", game.snapshot(), before])
	# With everything told at the end, nothing is given.
	var over := GameFixtures.game("N")
	over._state.finish("time_up_seated")
	rows.append(["over", Sight.of(over), {}])
	for file: String in ["sensible", "random"]:
		var text := FileAccess.get_file_as_string("res://tests/players/%s.gd" % file)
		rows.append([file + " is there", text != "", true])
		for word: String in ["snapshot", "secret_log", "_state", "GameState", "Fixtures", "rng_state"]:
			rows.append([file + " names " + word, text.contains(word), false])
	return _compare(rows)


# --- H3 ---

func test_h3a_to_h3c_the_agenda_and_its_boosts() -> String:
	var ready := {"foundation": true}
	var last := {"foundation": true, "steps": 4, "aether": 2}
	var chances := []
	for option: Dictionary in GameFixtures.game("N", {"agenda": "canto_magica", "foundation": true}
			).actions().filter(func(entry: Dictionary) -> bool:
				return entry["id"] == "further_agenda")[0]["preview"]["options"]:
		chances.append(Dice.percent_text(option["chance"]))
	return _compare([
		["H3a", _asked("canto_magica", ready), ["act", "further_agenda", "", 2]],
		["H3a chances", chances, ["50%", "69%", "81%"]],
		["H3b", _asked("canto_magica", last), ["act", "gather", "aether", 0]],
		["H3c", _asked("canto_magica", last.merged({"actions": 1})),
			["act", "further_agenda", "", 2]],
	])


func test_h3d_lie_low_before_a_dangerous_step() -> String:
	var near := {"foundation": true, "scrutiny": 3}
	return _compare([
		["H3d", _asked("forbidden_arts", near), ["act", "lie_low", "", 0]],
		["H3d, season 8", _asked("forbidden_arts", near.merged({"season": 8})),
			["act", "further_agenda", "", 2]],
	])


func test_h3e_h3f_invest_in_the_goal_arena() -> String:
	return _compare([
		["H3e", _asked("canto_magica"), ["act", "invest", "indago:3", 0]],
		["H3f", _asked("imperium"), ["act", "invest", "kem:3", 0]],
	])


func test_h3g_to_h3i_grand_councilor() -> String:
	var g7b := {"steps": 4, "indago": [2, 0, 0, 0], "regard": [2, 0, 0]}
	return _compare([
		["H3g", _asked("grand_councilor", {"prestige": 3}), ["act", "public_service", "charisma", 2]],
		["H3h", _asked("grand_councilor", {
			"steps": 4, "indago": [2, 0, 0, 0], "aedilis": [2, 0, 0, 0], "regard": [2, -1, 2],
		}), ["act", "further_agenda", "", 0]],
		["H3i", _asked("grand_councilor", g7b), ["act", "invest", "aedilis:3", 0]],
		["H3i, no Influence", _asked("grand_councilor", g7b.merged({"influence": 0})),
			["act", "court", "vendex", 2]],
	])


func test_h3j_to_h3l_challenges() -> String:
	var legions := {"roth": [1, 0, 0, 0], "table": ["legions_unpaid"]}
	var granary := {"step": "diplomacy", "event": "sealed_granary"}
	var child := {"step": "diplomacy", "event": "child_from_lothren"}
	return _compare([
		["H3j", _asked("imperium", legions), ["act", "take_opportunity", "legions_unpaid:0", 0]],
		["H3j value", _value("imperium", legions), "legions_unpaid:0 0 1.900"],
		["H3k", _asked("canto_magica", granary), ["decline_event"]],
		["H3k value", _value("canto_magica", granary), "sealed_granary:1 0 0.125"],
		["H3l", _asked("grand_councilor", child), ["answer_event", "child_from_lothren:1", 0]],
		["H3l value", _value("grand_councilor", child), "child_from_lothren:1 0 0.900"],
	])


func test_h3m_h3n_the_council() -> String:
	var archive := {"step": "council", "motion": "archive", "evidence": [0, 2, 0]}
	var game := GameFixtures.game("N", archive.merged({"agenda": "canto_magica"}))
	var player := SensiblePlayer.new("canto_magica")
	var censure := _flat(player.answer(Sight.of(game)))
	game.bring_censure("vendex")
	return _compare([
		["H3m", _asked("canto_magica", {"step": "council", "motion": "vault"}), ["vote", "against"]],
		["H3n", censure, ["bring_censure", "vendex"]],
		["H3n, then", _flat(player.answer(Sight.of(game))), ["vote", "for"]],
		["H3n, season 2", _asked("canto_magica", archive.merged({"season": 2})), ["vote", "for"]],
	])


func test_h3o_stances() -> String:
	var stance := {"step": "stance"}
	return _compare([
		["H3o, Scrutiny 4", _asked("canto_magica", stance.merged({"scrutiny": 4})),
			["choose_stance", "respite", "resources"]],
		["H3o, foundation", _asked("canto_magica", stance.merged({"foundation": true})),
			["choose_stance", "studious", ""]],
		["H3o, imperium", _asked("imperium", stance), ["choose_stance", "guarded", ""]],
		["H3o, Regard 0", _asked("imperium", stance.merged({"regard": [0, 0, 0]})),
			["choose_stance", "wary", ""]],
		["few Allies", _asked("imperium", stance.merged({"scrutiny": 4, "allies": 2})),
			["choose_stance", "respite", "allies"]],
	])


func test_h3p_delegate() -> String:
	var delegate := {"step": "delegate"}
	return _compare([
		["H3p, canto_magica", _asked("canto_magica", delegate), ["delegate", "aether"]],
		["H3p, imperium", _asked("imperium", delegate), ["delegate", "resources"]],
		["H3p, no Apprenti", _asked("canto_magica", delegate.merged({"apprenti": 0})),
			["skip_delegate"]],
		["1 Resource", _asked("canto_magica", delegate.merged({"resources": 1})),
			["delegate", "resources"]],
		["at the limit", _asked("canto_magica", delegate.merged({"aether": 10})),
			["delegate", "resources"]],
	])


func test_h3_before_the_seasons() -> String:
	var game := _new_game(1)
	var player := SensiblePlayer.new("imperium")
	var sent := []
	while true:
		var seen := Sight.of(game)
		var wanted := player.answer(seen)
		sent.append(_flat(wanted))
		if seen["decision"] == Sight.AGENDA:
			break
		game.callv(wanted["command"], wanted["args"])
	var wizard: Dictionary = game.view()["wizard"]
	return _compare([
		["commands", sent, [
			["choose_origin", "", "urchin"], ["choose", "company"], ["choose", "haggle"],
			["choose", "examiners"], ["continue_origin"], ["choose_order", "indago"],
			["choose_agenda", "imperium"],
		]],
		["traits", [wizard["potence"], wizard["charisma"], wizard["foresight"]], [2, 4, 3]],
	])


func test_h3_sways() -> String:
	# The vault: verum 1, vendex -1, rutilis 0. The player wants it to fail.
	var vault := {"step": "council", "motion": "vault", "foundation": true}
	var tribunal := {"step": "council", "sitting": true, "scrutiny": 5}
	var two_friends := {"indago": [2, 0, 0, 0], "aedilis": [2, 0, 0, 0]}
	return _compare([
		# 2 to 1 against it without a sway.
		["nothing to do", _asked("canto_magica", vault), ["vote", "against"]],
		["without a foundation", _asked("imperium", {"step": "council", "motion": "levy",
			"voted_with": []}), ["vote", "against"]],
		# The levy: verum -1, vendex 1, rutilis 1. 2 to 2 already fails.
		["a tie is enough", _asked("imperium", {"step": "council", "motion": "levy",
			"foundation": true}), ["vote", "against"]],
		# With a second vote for rutilis it would pass. The first who leans by 1 is swayed.
		["by exactly 1", _asked("imperium", {"step": "council", "motion": "levy",
			"foundation": true, "finished": [false, false, true]}), ["sway", "vendex", "against"]],
		# vendex leans by 2 now, so rutilis comes first.
		["further away comes later", _asked("imperium", {"step": "council", "motion": "levy",
			"foundation": true, "finished": [false, false, true], "regard": [1, 1, 0],
			"voted_with": ["vendex"]}), ["sway", "rutilis", "against"]],
		# The archive with a second vote for vendex: 2 to 2, so it would not pass.
		["before one who is undecided", _asked("imperium", {"step": "council", "motion": "archive",
			"foundation": true, "finished": [false, true, false]}), ["sway", "vendex", "for"]],
		# The inquiry: only vendex leans, by 2, and has two votes.
		["undecided before further away", _asked("imperium", {"step": "council",
			"motion": "inquiry", "foundation": true, "finished": [false, true, false],
			"regard": [1, 1, 0], "voted_with": ["vendex"], "scrutiny": 2}),
			["sway", "verum", "against"]],
		["no Influence", _asked("imperium", {"step": "council", "motion": "levy",
			"foundation": true, "finished": [false, false, true], "influence": 0}),
			["vote", "against"]],
		# Nobody has Influence in Ithgar, so nothing would change.
		["nothing to gain", _asked("imperium", {"step": "council", "motion": "envoys"}),
			["vote", "abstain"]],
		# 1 against, by verum; 2 to expel.
		["tribunal", _asked("imperium", tribunal), ["sway", "vendex", "against"]],
		["a finished one first", _asked("imperium",
			tribunal.merged({"finished": [false, false, true]})), ["sway", "rutilis", "against"]],
		["tribunal is safe", _asked("imperium", tribunal.merged(two_friends)), ["call_vote"]],
		["tribunal is lost", _asked("imperium", tribunal.merged({"influence": 0})), ["call_vote"]],
	])


func test_h3_the_later_actions() -> String:
	# Each leaves out what the rules before it would do.
	var idle := {"influence": 0}
	var calm := idle.merged({"regard": [0, 0, 0]})
	var known := calm.merged({"evidence": [2, 2, 2]})
	var agenda_done := {"foundation": true, "done": ["further_agenda"], "regard": [0, 0, 0],
			"evidence": [2, 2, 2]}
	return _compare([
		["2", _asked("imperium", {"scrutiny": 3}), ["act", "lie_low", "", 0]],
		["2, season 8", _asked("imperium", {"scrutiny": 3, "season": 8}),
			["act", "invest", "kem:3", 0]],
		["1, no price", _asked("imperium", {"foundation": true, "resources": 0}),
			["act", "gather", "resources", 0]],
		["1, no Allies", _asked("grand_councilor", {"allies": 0}), ["act", "gather_allies", "", 0]],
		["1, the better trait", _asked("imperium", {"foundation": true, "potence": 6}),
			["act", "further_agenda", "potence", 0]],
		["1, a tie", _asked("imperium", {"foundation": true}),
			["act", "further_agenda", "charisma", 2]],
		["1, no chance", _asked("imperium", {"foundation": true, "steps": 4, "allies": 0,
			"resources": 0, "actions": 1, "influence": 0}), ["act", "gather_allies", "", 0]],
		["6, a finished one first", _asked("grand_councilor", {"influence": 0, "done":
			["further_agenda"], "finished": [false, true, false]}), ["act", "court", "vendex", 2]],
		["6, the highest Regard", _asked("grand_councilor", {"influence": 0, "done":
			["further_agenda"]}), ["act", "court", "verum", 2]],
		["7", _asked("canto_magica", idle.merged({"aether": 2})), ["act", "gather", "aether", 0]],
		["7, all steps done", _asked("imperium", {"foundation": true, "steps": 4, "allies": 2,
			"done": ["further_agenda"]}), ["act", "gather_allies", "", 0]],
		["8", _asked("canto_magica", idle), ["act", "court", "vendex", 2]],
		["9", _asked("canto_magica", calm.merged({"evidence": [0, 1, 1]})),
			["act", "assess", "vendex", 0]],
		["9, not a finished one", _asked("canto_magica", calm.merged(
			{"evidence": [0, 1, 0], "finished": [false, true, false]})),
			["act", "assess", "verum", 0]],
		["10", _asked("imperium", agenda_done), ["act", "invest", "ars:3", 0]],
		["11", _asked("imperium", known), ["act", "gather", "aether", 0]],
		["11, at the limit", _asked("imperium", known.merged({"aether": 10})),
			["act", "gather", "resources", 0]],
		["12", _asked("imperium", known.merged({"aether": 10, "resources": 10})), ["end_actions"]],
		["no action left", _asked("imperium", {"actions": 0}), ["end_actions"]],
	])


# --- H4 ---

func test_h4a_every_stance_as_often() -> String:
	var seen := Sight.of(GameFixtures.game("N", {"step": "stance"}))
	var player: RandomPlayer = _player(RANDOM, "imperium", 1)
	var counts := {}
	for i in 1000:
		var args: Array = player.answer(seen)["args"]
		counts[args[0]] = counts.get(args[0], 0) + 1
		if (args[1] != "") != (args[0] == "respite"):
			return "H4a: the gift of %s" % [args]
	for stance: String in Balance.STANCES:
		if counts.get(stance, 0) < 150 or counts.get(stance, 0) > 250:
			return "H4a: %s" % counts
	return ""


func test_h4b_no_action_for_its_many_choices() -> String:
	var seen := Sight.of(GameFixtures.game("N"))
	var player: RandomPlayer = _player(RANDOM, "imperium", 1)
	var counts := {}
	for i in 1000:
		var id: String = player.answer(seen)["args"][0]
		counts[id] = counts.get(id, 0) + 1
	if counts.get("gather", 0) == 0 or counts.get("invest", 0) == 0:
		return "H4b: %s" % counts
	return "" if counts["invest"] <= 2 * counts["gather"] else "H4b: %s" % counts


func test_h4c_the_same_seeds_the_same_game() -> String:
	var seed_value := _seeds("imperium", 1)[0]
	var first := _play(RANDOM, "imperium", seed_value, 7)
	var again := _play(RANDOM, "imperium", seed_value, 7)
	var other := _play(RANDOM, "imperium", seed_value, 8)
	return _compare([
		["H4c faults", [first["fault"], again["fault"], other["fault"]], ["", "", ""]],
		["H4c commands", first["sent"], again["sent"]],
		["H4c", first["snapshot"] == again["snapshot"], true],
		["another seed for the player", first["sent"] == other["sent"], false],
	])


# --- Whole games ---

func test_whole_games_canto_magica() -> String:
	return _whole_games("canto_magica")


func test_whole_games_forbidden_arts() -> String:
	return _whole_games("forbidden_arts")


func test_whole_games_imperium() -> String:
	return _whole_games("imperium")


func test_whole_games_grand_councilor() -> String:
	return _whole_games("grand_councilor")


## Each player plays GAMES games with the Agenda, twice.
func _whole_games(agenda: String) -> String:
	var seeds := _seeds(agenda, GAMES)
	if seeds.size() != GAMES:
		return "only %d seeds" % seeds.size()
	for kind in PLAYERS:
		for seed_value in seeds:
			var first := _play(kind, agenda, seed_value, seed_value + RANDOM_SEED)
			if first["fault"] != "":
				return "%s, seed %d: %s" % [kind, seed_value, first["fault"]]
			var again := _play(kind, agenda, seed_value, seed_value + RANDOM_SEED)
			if first["sent"] != again["sent"] or first["snapshot"] != again["snapshot"]:
				return "%s, seed %d: another game the second time" % [kind, seed_value]
	return ""


## A game from the name to its ending: {fault, sent, snapshot}.
func _play(kind: String, agenda: String, seed_value: int, player_seed: int) -> Dictionary:
	var game := _new_game(seed_value)
	var player: RefCounted = _player(kind, agenda, player_seed)
	var played := {"fault": "", "sent": [], "snapshot": {}}
	var seen := Sight.of(game)
	while not seen.is_empty():
		if played["sent"].size() == MOST_COMMANDS:
			played["fault"] = "not over after %d commands" % MOST_COMMANDS
			return played
		var wanted: Dictionary = player.answer(seen)
		played["sent"].append(wanted)
		if wanted.get("command", "") not in Game.COMMANDS:
			played["fault"] = "no command at %s: %s" % [seen["decision"], wanted]
			return played
		var answer: Dictionary = game.callv(wanted["command"], wanted["args"])
		if not answer["ok"]:
			played["fault"] = "season %d, %s: %s" % [seen["view"]["season"], wanted, answer["reason"]]
			return played
		seen = Sight.of(game)
	played["snapshot"] = game.snapshot()
	if played["snapshot"]["ending"] not in ENDINGS:
		played["fault"] = "the ending is '%s'" % played["snapshot"]["ending"]
	elif played["snapshot"]["agenda"]["id"] != agenda:
		played["fault"] = "played %s" % played["snapshot"]["agenda"]["id"]
	return played


## The first seeds at which the Agenda is offered. The offer depends on nothing else.
func _seeds(agenda: String, count: int) -> Array[int]:
	var found: Array[int] = []
	for seed_value in range(1, 200):
		if found.size() < count and agenda in _offer(seed_value):
			found.append(seed_value)
	return found


func _offer(seed_value: int) -> Array:
	var game := _new_game(seed_value)
	var player := SensiblePlayer.new("")
	var seen := Sight.of(game)
	while seen["decision"] != Sight.AGENDA:
		var wanted := player.answer(seen)
		game.callv(wanted["command"], wanted["args"])
		seen = Sight.of(game)
	return seen["view"]["agenda"]["offered"]


# --- Helpers ---

func _new_game(seed_value: int) -> Game:
	return Game.start(Fixtures.data(), _rng(seed_value))


## A new game once the sensible player has given that many commands.
func _before_season_1(commands: int) -> Game:
	var game := _new_game(_seeds("imperium", 1)[0])
	var player := SensiblePlayer.new("imperium")
	for i in commands:
		var wanted := player.answer(Sight.of(game))
		game.callv(wanted["command"], wanted["args"])
	return game


func _player(kind: String, agenda: String, seed_value: int) -> RefCounted:
	if kind == SENSIBLE:
		return SensiblePlayer.new(agenda)
	return RandomPlayer.new(agenda, _rng(seed_value))


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## What the sensible player answers on fixture N, as the command and its arguments. The
## command must be accepted.
func _asked(agenda: String, changes: Dictionary = {}) -> Array:
	var game := GameFixtures.game("N", changes.merged({"agenda": agenda}))
	var wanted := SensiblePlayer.new(agenda).answer(Sight.of(game))
	var answer: Dictionary = game.callv(wanted["command"], wanted["args"])
	return _flat(wanted) if answer["ok"] else [answer["reason"], wanted]


func _flat(wanted: Dictionary) -> Array:
	return [wanted["command"]] + wanted["args"]


## The best approach to the one challenge that waits, its boosts and its value.
func _value(agenda: String, changes: Dictionary) -> String:
	var seen := Sight.of(GameFixtures.game("N", changes.merged({"agenda": agenda})))
	var challenges: Array = seen["table"] if seen.has("table") else [seen["event"]]
	var best := SensiblePlayer.new(agenda)._best_approach(seen, challenges)
	return "%s %d %.3f" % [best["choice"], best["boosts"], best["value"]]


## The first thing in what is seen that is an object, or that is a secret by its name.
func _fault_in(value: Variant) -> String:
	if value is Object or value is Callable:
		return str(value)
	if value is Dictionary:
		for key: Variant in value:
			if key in ["plan", "secret_log", "rng_state"]:
				return str(key)
			var fault := _fault_in(value[key])
			if fault != "":
				return fault
	elif value is Array:
		for item: Variant in value:
			var fault := _fault_in(item)
			if fault != "":
				return fault
	return ""


## Empties everything, from the inside out.
func _spoil(value: Variant) -> void:
	if value is Dictionary:
		for key: Variant in value:
			_spoil(value[key])
		value.clear()
	elif value is Array:
		for item: Variant in value:
			_spoil(item)
		value.clear()


func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: expected %s, got %s" % [row[0], row[2], row[1]]
	return ""

extends RefCounted
## What is shown of each arena: R10b to R10g of hub/specs/arenas-and-influence.md.

const KINDS := {
	"kem": "region", "roth": "region", "ithgar": "region",
	"koinon": "affiliation", "ocelots": "affiliation", "alisei": "affiliation",
	"indago": "order", "verum": "order", "ars": "order",
	"vendex": "order", "aedilis": "order", "rutilis": "order",
}
const FIELDS: Array[String] = [
	"id", "kind", "influence", "leader", "benefit", "last_season", "leader_from", "leader_to",
]


func test_r10_reports_and_fields() -> String:
	var reports := ArenaReport.read(Fixtures.state("G"))
	var rows := [["arenas", _all(reports, "id"), KINDS.keys()], ["kinds", _all(reports, "kind"), KINDS.values()]]
	for report in reports:
		rows.append([report["id"], report.keys(), FIELDS])
	rows.append(["Ars", _numbers(reports[8]["influence"]), [2, 0, 0, 0]])
	rows.append(["Verum", _numbers(reports[7]["influence"]), [0, 2, 0, 0]])
	return _compare(rows)


func test_r10b_to_r10d_over_three_seasons() -> String:
	# Season 2. What the rivals do in step 7 is made directly.
	var state := Fixtures.state("G")
	Invest.act(state, "invest", "roth:3", 0)
	var during := _report(state, "roth")
	state.change_arena("rutilis", "roth", 1, "rival:rutilis")
	state.change_arena("player", "roth", -1, "scheme:vendex")
	_next_season(state)
	var b := _report(state, "roth")

	Invest.act(state, "invest", "roth:2", 0)
	var c := _report(state, "roth")

	_next_season(state)
	var d := _report(state, "roth")
	return _compare([
		["while season 2 is played", _numbers(during["last_season"]), [0, 0, 0, 0]],
		["R10b influence", _numbers(b["influence"]), [2, 0, 0, 1]],
		["R10b leader", b["leader"], ""],
		["R10b last season", _numbers(b["last_season"]), [2, 0, 0, 1]],
		["R10b leaders", [b["leader_from"], b["leader_to"]], ["", ""]],
		["R10c player", c["influence"]["player"], 4],
		["R10c leader", c["leader"], "player"],
		["R10c last season", c["last_season"], b["last_season"]],
		["R10c leaders", [c["leader_from"], c["leader_to"]], ["", ""]],
		["R10d last season", _numbers(d["last_season"]), [2, 0, 0, 0]],
		["R10d leaders", [d["leader_from"], d["leader_to"]], ["", "player"]],
	])


func test_r10e_change_after_limits() -> String:
	var state := Fixtures.state("G", {"ocelots": [0, 0, 9, 0]})
	state.change_arena("vendex", "ocelots", 1, "test")
	state.change_arena("vendex", "ocelots", 1, "test")
	_next_season(state)
	var report := _report(state, "ocelots")
	return _compare([
		["last season", _numbers(report["last_season"]), [0, 0, 1, 0]],
		["leaders", [report["leader_from"], report["leader_to"]], ["vendex", "vendex"]],
	])


func test_r10f_benefits() -> String:
	var expected := {
		"kem": {"resources": 1}, "alisei": {"resources": 1}, "roth": {"influence": 1},
		"ithgar": {"scrutiny": -1}, "koinon": {"foresight_dice": 1},
		"ocelots": {"potence_dice": 1},
	}
	var rows := []
	for report in ArenaReport.read(Fixtures.state("G")):
		rows.append([report["id"], report["benefit"], expected.get(report["id"], {})])
	return _compare(rows)


func test_r10g_agendas_do_not_show() -> String:
	var one := Fixtures.state("G", {
		"agendas": ["canto_magica", "grand_councilor", "forbidden_arts"]})
	var other := Fixtures.state("G", {
		"agendas": ["forbidden_arts", "canto_magica", "grand_councilor"]})
	return _compare([
		["the games differ", one.snapshot() != other.snapshot(), true],
		["reports", ArenaReport.read(one), ArenaReport.read(other)],
	])


func test_reading_changes_nothing() -> String:
	var state := Fixtures.state("G", {"roth": [4, 0, 0, 2]})
	state.change_arena("player", "kem", 3, "test")
	_next_season(state)
	var before := state.snapshot()
	var generator := state.rng.state
	var reports := ArenaReport.read(state)
	var kept := reports.duplicate(true)
	for report in reports:
		for field: String in ["influence", "benefit", "last_season"]:
			report[field]["player"] = 99
		report.clear()
	return _compare([
		["state", state.snapshot(), before],
		["generator", state.rng.state, generator],
		["read again", ArenaReport.read(state), kept],
	])


## What Season will do, as far as arenas are concerned.
func _next_season(state: GameState) -> void:
	state.enter(state.season + 1, "actions")
	state.arenas.begin_season()
	state.set_actions(3, "test")
	state.set_influence(3, "test")


func _report(state: GameState, arena: String) -> Dictionary:
	return ArenaReport.read(state)[KINDS.keys().find(arena)]


func _all(reports: Array[Dictionary], field: String) -> Array:
	return reports.map(func(report: Dictionary) -> String: return report[field])


## By magus: the player, Verum, Vendex, Rutilis.
func _numbers(by_magus: Dictionary) -> Array:
	return ["player", "verum", "vendex", "rutilis"].map(
			func(magus: String) -> int: return by_magus[magus])


## Each row is [what, found, expected].
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: expected %s, got %s" % [row[0], row[2], row[1]]
	return ""

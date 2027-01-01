extends RefCounted
## T1 to T11 and T21 to T23 of hub/specs/wizard-and-origins.md.

const TRAITS: Array[String] = ["potence", "charisma", "foresight"]
const BACKGROUNDS: Array[String] = ["aether", "allies", "apprenti", "prestige", "resources"]


func test_t1_new_wizard() -> String:
	return _compare([["a new wizard", Wizard.new().snapshot(), {
		"name": "", "people": "", "order": "",
		"potence": 2, "charisma": 2, "foresight": 2,
		"aether": 3, "allies": 1, "apprenti": 1, "prestige": 2, "resources": 2, "busy": 0,
	}], ["Magery", Wizard.new().magery(), 2], ["free", Wizard.new().free_apprenti(), 1]])


func test_t2_magery() -> String:
	var rows := []
	for row: Array in [[2, 2, 2, 2], [3, 2, 2, 2], [3, 3, 2, 3], [3, 3, 3, 3], [5, 2, 2, 3],
			[4, 3, 3, 3], [4, 4, 3, 4], [1, 1, 1, 1], [10, 10, 10, 10]]:
		var wizard := _with_traits(row[0], row[1], row[2])
		rows.append([str(row), wizard.magery(), row[3]])
		rows.append(["value of %s" % [row], wizard.value("magery"), row[3]])
	return _compare(rows)


func test_t3_magery_follows_the_traits() -> String:
	var wizard := Wizard.new()
	wizard.change_trait("potence", 1)
	var first := wizard.magery()
	wizard.change_trait("charisma", 1)
	return _compare([["first", first, 2], ["second", wizard.magery(), 3]])


func test_t4_magery_cannot_be_changed() -> String:
	var wizard := Wizard.new()
	var before := wizard.snapshot()
	return _compare([
		["answer", wizard.change_trait("magery", 1), {"ok": false, "amount": 0}],
		["wizard", wizard.snapshot(), before],
		["Magery", wizard.magery(), 2],
	])


func test_t5_limits_of_traits() -> String:
	var rows := []
	for id in TRAITS:
		var wizard := _with_traits(10, 10, 10)
		rows.append([id + " up", wizard.change_trait(id, 1), {"ok": true, "amount": 0}])
		rows.append([id + " at the top", wizard.value(id), 10])
		wizard = _with_traits(1, 1, 1)
		rows.append([id + " down", wizard.change_trait(id, -1), {"ok": true, "amount": 0}])
		rows.append([id + " at the bottom", wizard.value(id), 1])
	return _compare(rows)


func test_t6_limits_of_backgrounds() -> String:
	var rows := []
	for id in BACKGROUNDS:
		var wizard := Wizard.new()
		wizard.set(id, 9)
		rows.append([id + " gain", wizard.gain(id, 3), {"ok": true, "amount": 1}])
		rows.append([id + " full", wizard.held(id), 10])
		rows.append([id + " lose", wizard.lose(id, 12), {"ok": true, "amount": -10}])
		rows.append([id + " empty", wizard.held(id), 0])
	return _compare(rows)


func test_t7_pay_exactly_and_too_much() -> String:
	var wizard := Wizard.new()
	return _compare([
		["pay 3", wizard.pay({"aether": 3}), {"ok": true, "amount": -3}],
		["left", wizard.aether, 0],
		["pay 1", wizard.pay({"aether": 1}), {"ok": false, "amount": 0}],
		["still", wizard.aether, 0],
	])


func test_t8_all_or_nothing() -> String:
	var wizard := Wizard.new()
	wizard.aether = 0
	return _compare([
		["pay", wizard.pay({"allies": 1, "aether": 1}), {"ok": false, "amount": 0}],
		["allies", wizard.allies, 1],
		["aether", wizard.aether, 0],
	])


func test_t9_negative_amounts() -> String:
	var wizard := Wizard.new()
	var refused := {"ok": false, "amount": 0}
	return _compare([
		["gain", wizard.gain("aether", -1), refused],
		["lose", wizard.lose("aether", -1), refused],
		["pay", wizard.pay({"aether": -1}), refused],
		["busy", wizard.make_busy(-1), refused],
		["aether", wizard.aether, 3],
	])


## W4: Apprenti are never paid, and only the five Backgrounds can be.
func test_what_cannot_be_paid_or_gained() -> String:
	var wizard := Wizard.new()
	var before := wizard.snapshot()
	var refused := {"ok": false, "amount": 0}
	return _compare([
		["apprenti", wizard.pay({"apprenti": 1}), refused],
		["influence", wizard.pay({"influence": 1}), refused],
		["name", wizard.gain("name", 1), refused],
		["busy", wizard.lose("busy", 1), refused],
		["wizard", wizard.snapshot(), before],
	])


func test_t10_apprenti() -> String:
	var rows := []
	# Total and busy before, the change, its argument, then the answer, total and busy.
	for row: Array in [
		[3, 0, "make_busy", 2, true, 2, 3, 2],
		[3, 2, "make_busy", 2, false, 0, 3, 2],
		[3, 2, "gain", 1, true, 1, 4, 2],
		[3, 2, "lose", 1, true, -1, 2, 2],
		[3, 2, "lose", 2, true, -2, 1, 1],
		[1, 1, "lose", 1, true, -1, 0, 0],
		[1, 1, "lose", 2, true, -1, 0, 0],
		[9, 4, "gain", 2, true, 1, 10, 4],
		[3, 2, "return_all", 0, true, -2, 3, 0],
	]:
		var wizard := Wizard.new()
		wizard.apprenti = row[0]
		wizard.busy = row[1]
		var answer: Dictionary
		match row[2]:
			"make_busy": answer = wizard.make_busy(row[3])
			"gain": answer = wizard.gain("apprenti", row[3])
			"lose": answer = wizard.lose("apprenti", row[3])
			"return_all": answer = wizard.return_all()
		rows.append(["%s answer" % [row], answer, {"ok": row[4], "amount": row[5]}])
		rows.append(["%s after" % [row], [wizard.apprenti, wizard.busy, wizard.free_apprenti()],
				[row[6], row[7], row[6] - row[7]]])
		if not (0 <= wizard.busy and wizard.busy <= wizard.apprenti and wizard.apprenti <= 10):
			return "%s: out of bounds" % [row]
	return _compare(rows)


func test_t11_busy_then_lost_then_returned() -> String:
	var wizard := Wizard.new()
	wizard.apprenti = 3
	wizard.make_busy(1)
	wizard.lose("apprenti", 1)
	var middle := [wizard.apprenti, wizard.busy, wizard.free_apprenti()]
	wizard.return_all()
	return _compare([
		["before they return", middle, [2, 1, 1]],
		["after", [wizard.apprenti, wizard.busy, wizard.free_apprenti()], [2, 0, 2]],
	])


func test_t21_indago() -> String:
	return _order_gives("indago", [0, 0, 0, 1], 0)


func test_t22_ars() -> String:
	return _order_gives("ars", [0, 0, 0, 0], 1)


func test_t23_aedilis() -> String:
	var state := GameState.make(Fixtures.data(), RandomNumberGenerator.new())
	state.wizard = Wizard.new()
	state.take_order("aedilis")
	return _compare([
		["Apprenti", state.wizard.apprenti, 3],
		["busy", state.wizard.busy, 0],
		["dice", state.wizard.order_dice("magery"), 0],
		["gathering", state.wizard.gather_bonus(), 0],
		["log", Fixtures.entries(state), ["apprenti 1 to 3 order:aedilis"]],
	])


func _order_gives(order: String, dice: Array, gathering: int) -> String:
	var wizard := _with_traits(3, 3, 3)
	wizard.order = order
	var found := []
	for id: String in TRAITS + ["magery"]:
		found.append(wizard.order_dice(id))
	return _compare([
		["Magery", wizard.magery(), 3],
		["dice", found, dice],
		["gathering", wizard.gather_bonus(), gathering],
	])


func _with_traits(potence: int, charisma: int, foresight: int) -> Wizard:
	var wizard := Wizard.new()
	wizard.potence = potence
	wizard.charisma = charisma
	wizard.foresight = foresight
	return wizard


## Each row is what it is about, what was found and what was expected.
func _compare(rows: Array) -> String:
	for row: Array in rows:
		if row[1] != row[2]:
			return "%s: %s, expected %s" % row
	return ""

extends RefCounted
## The colours and letters of the Orders, and their badge: B1 and B2 of
## hub/specs/play-screen.md, and its section 3.1.

const BadgeScene := preload("res://scenes/ui/order_badge.tscn")

## 3.1, written out again so that a change to the script is noticed.
const EXPECTED := {
	"indago": ["#D9A92F", "#14151A", "In", "Ordo Indago"],
	"verum": ["#F4F1E8", "#14151A", "Ve", "Ordo Verum"],
	"ars": ["#2C7A48", "#FFFFFF", "Ar", "Ordo Ars"],
	"vendex": ["#0B0B0D", "#FFFFFF", "Vx", "Ordo Vendex"],
	"aedilis": ["#8E9297", "#14151A", "Ae", "Ordo Aedilis"],
	"rutilis": ["#B3312C", "#FFFFFF", "Ru", "Ordo Rutilis"],
}
const EDGE := "#C9C3B4"


## Keeps the errors that were reported while it is registered.
class ErrorLog extends Logger:
	var messages: Array[String] = []

	func _log_error(
			_function: String, _file: String, _line: int, code: String, rationale: String,
			_editor_notify: bool, _error_type: int, _backtraces: Array[ScriptBacktrace]
	) -> void:
		messages.append(code + rationale)


func test_wcag_formula() -> String:
	if not is_equal_approx(_contrast(Color.BLACK, Color.WHITE), 21.0):
		return "black on white is 21 to 1, got %f" % _contrast(Color.BLACK, Color.WHITE)
	var gray := _contrast(Color("#767676"), Color.WHITE)
	return "" if absf(gray - 4.54) < 0.01 else "#767676 on white is 4.54 to 1, got %f" % gray


func test_b1_contrast() -> String:
	if OrderStyle.ORDERS.keys() != EXPECTED.keys():
		return "the Orders are %s" % str(OrderStyle.ORDERS.keys())
	for order: String in EXPECTED:
		var style := OrderStyle.of(order)
		var ink := _contrast(style["ink"], style["plate"])
		if ink < 4.5:
			return "%s: ink on plate is %.2f to 1" % [order, ink]
	var edge := _contrast(OrderStyle.EDGE, OrderStyle.PANEL)
	return "" if edge >= 3.0 else "the edge on the panel is %.2f to 1" % edge


func test_b2_letters_differ() -> String:
	var seen: Array[String] = []
	for order: String in EXPECTED:
		var letters: String = OrderStyle.of(order)["letters"]
		if letters.length() != 2 or letters in seen:
			return "%s has '%s', after %s" % [order, letters, str(seen)]
		seen.append(letters)
	return ""


func test_unknown_order_is_shown_and_reported() -> String:
	var badge: OrderBadge = BadgeScene.instantiate()
	var log := ErrorLog.new()
	OS.add_logger(log)
	badge.show_order("nowhere")
	OS.remove_logger(log)
	var text: String = badge.get_node("Text").text
	badge.free()
	if text != "nowhere":
		return "expected nowhere, got '%s'" % text
	if log.messages.size() != 1 or not log.messages[0].contains("nowhere"):
		return "expected one error naming nowhere, got %s" % str(log.messages)
	return ""


func test_a_scene_is_ready_after_a_frame() -> String:
	var readied: Array[bool] = []
	var badge: OrderBadge = BadgeScene.instantiate()
	badge.ready.connect(func() -> void: readied.append(true))
	_root().add_child(badge)
	await _tree().process_frame
	var problem := "" if badge.is_node_ready() and readied == [true] else "_ready has not run"
	badge.free()
	return problem


## One badge shows everything in turn, so anything left over from the Order or
## the name before would be found.
func test_each_badge_with_letters_and_with_a_name() -> String:
	var badge: OrderBadge = BadgeScene.instantiate()
	badge.show_order("ars")
	_root().add_child(badge)
	var problem := _differs(badge, "ars", false)
	for order: String in EXPECTED:
		for named: bool in [true, false]:
			badge.show_order(order, EXPECTED[order][3] if named else "")
			await _tree().process_frame
			if problem == "":
				problem = _differs(badge, order, named)
	badge.free()
	return problem


func test_two_badges_do_not_share_a_plate() -> String:
	var first: OrderBadge = BadgeScene.instantiate()
	var second: OrderBadge = BadgeScene.instantiate()
	first.show_order("indago")
	second.show_order("vendex")
	var problem := _differs(first, "indago", false)
	first.free()
	second.free()
	return problem


func _differs(badge: OrderBadge, order: String, named: bool) -> String:
	var want: Array = EXPECTED[order]
	var label: Label = badge.get_node("Text")
	var plate: StyleBoxFlat = badge.get_theme_stylebox("panel")
	var text: String = want[3] if named else want[2]
	if label.text != text:
		return "%s: expected '%s', got '%s'" % [order, text, label.text]
	if plate.bg_color != Color(want[0]):
		return "%s: the plate is %s" % [order, plate.bg_color.to_html(false)]
	if label.get_theme_color("font_color") != Color(want[1]):
		return "%s: the ink is %s" % [order, label.get_theme_color("font_color").to_html(false)]
	if plate.border_color != Color(EDGE):
		return "%s: the edge is %s" % [order, plate.border_color.to_html(false)]
	for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		if plate.get_border_width(side) != 1:
			return "%s: an edge is %d wide" % [order, plate.get_border_width(side)]
	if badge.is_inside_tree() and badge.size != badge.get_combined_minimum_size():
		return "%s: the plate is %s, and needs %s" % [
				order, badge.size, badge.get_combined_minimum_size()]
	return ""


## The contrast ratio of WCAG 2: (lighter + 0.05) / (darker + 0.05).
func _contrast(a: Color, b: Color) -> float:
	var first := _luminance(a)
	var second := _luminance(b)
	return (maxf(first, second) + 0.05) / (minf(first, second) + 0.05)


func _luminance(color: Color) -> float:
	return 0.2126 * _linear(color.r) + 0.7152 * _linear(color.g) + 0.0722 * _linear(color.b)


func _linear(channel: float) -> float:
	return channel / 12.92 if channel <= 0.04045 else pow((channel + 0.055) / 1.055, 2.4)


func _tree() -> SceneTree:
	return Engine.get_main_loop()


func _root() -> Window:
	return _tree().root

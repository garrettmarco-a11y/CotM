extends RefCounted
## The window of section 2.1 of hub/specs/play-screen.md, and the theme that
## every page shares: sizes of 2.2 and colours of 3.1.

const THEME_PATH := "res://assets/ui/theme.tres"
const SMALLEST := 14
const BODY := 16
const VARIATIONS: Array[String] = ["SideLabel", "QuietLabel", "WarningLabel", "TitleLabel"]


func test_window_settings() -> String:
	var expected := {
		"display/window/size/viewport_width": 1280,
		"display/window/size/viewport_height": 720,
		"display/window/stretch/mode": "canvas_items",
		"display/window/stretch/aspect": "expand",
		"gui/theme/custom": THEME_PATH,
	}
	for key: String in expected:
		if ProjectSettings.get_setting(key) != expected[key]:
			return "%s is %s" % [key, str(ProjectSettings.get_setting(key))]
	var clear: Color = ProjectSettings.get_setting("rendering/environment/defaults/default_clear_color")
	return _colour("the background", clear, "#17181C")


func test_screen_colours() -> String:
	return _first([
		_colour("PANEL", OrderStyle.PANEL, "#23252B"),
		_colour("BACKGROUND", OrderStyle.BACKGROUND, "#17181C"),
		_colour("TEXT", OrderStyle.TEXT, "#ECE8DE"),
		_colour("QUIET_TEXT", OrderStyle.QUIET_TEXT, "#A9ABB2"),
		_colour("WARNING", OrderStyle.WARNING, "#F0B35A"),
		_colour("EDGE", OrderStyle.EDGE, "#C9C3B4"),
	])


func test_font_sizes() -> String:
	var theme: Theme = load(THEME_PATH)
	if theme.default_font_size != BODY:
		return "body text is %d" % theme.default_font_size
	for type in theme.get_font_size_type_list():
		for item in theme.get_font_size_list(type):
			if theme.get_font_size(item, type) < SMALLEST:
				return "%s of %s is %d" % [item, type, theme.get_font_size(item, type)]
	return _first([
		_size(Label.new(), "", BODY),
		_size(Button.new(), "", BODY),
		_size(LineEdit.new(), "", BODY),
		_size(Label.new(), "SideLabel", SMALLEST),
		_size(Label.new(), "QuietLabel", BODY),
		_size(Label.new(), "WarningLabel", BODY),
		"" if theme.get_font_size("font_size", "TitleLabel") > BODY else "a title is not larger",
	])


func test_label_variations() -> String:
	var theme: Theme = load(THEME_PATH)
	for variation in VARIATIONS:
		if theme.get_type_variation_base(variation) != "Label":
			return "%s is not a variation of Label" % variation
	return _first([
		_ink("", "#ECE8DE"),
		_ink("SideLabel", "#ECE8DE"),
		_ink("QuietLabel", "#A9ABB2"),
		_ink("WarningLabel", "#F0B35A"),
		_ink("TitleLabel", "#ECE8DE"),
	])


func test_panels() -> String:
	for panel: Control in [Panel.new(), PanelContainer.new()]:
		var box: StyleBoxFlat = _in_tree(panel).get_theme_stylebox("panel")
		var problem := _colour(panel.get_class(), box.bg_color, "#23252B")
		panel.free()
		if problem != "":
			return problem
	return ""


func test_focus_has_a_frame() -> String:
	for control: Control in [Button.new(), CheckBox.new(), LineEdit.new()]:
		var kind := control.get_class()
		var box: StyleBoxFlat = _in_tree(control).get_theme_stylebox("focus")
		control.free()
		if box.draw_center:
			return "%s: the frame hides what is in it" % kind
		if box.get_border_width_min() < 2:
			return "%s: the frame is %d wide" % [kind, box.get_border_width_min()]
		var problem := _colour(kind, box.border_color, "#ECE8DE")
		if problem != "":
			return problem
	return ""


func _size(control: Control, variation: String, expected: int) -> String:
	control.theme_type_variation = variation
	var got := _in_tree(control).get_theme_font_size("font_size")
	var kind := control.get_class() if variation == "" else variation
	control.free()
	return "" if got == expected else "%s is %d units high, not %d" % [kind, got, expected]


func _ink(variation: String, expected: String) -> String:
	var label := Label.new()
	label.theme_type_variation = variation
	var got := _in_tree(label).get_theme_color("font_color")
	label.free()
	return _colour("Label " + variation, got, expected)


func _colour(what: String, got: Color, expected: String) -> String:
	if got.to_html() == Color(expected).to_html():
		return ""
	return "%s is #%s, not %s" % [what, got.to_html(), expected]


func _in_tree(control: Control) -> Control:
	(Engine.get_main_loop() as SceneTree).root.add_child(control)
	return control


func _first(problems: Array) -> String:
	for problem: String in problems:
		if problem != "":
			return problem
	return ""

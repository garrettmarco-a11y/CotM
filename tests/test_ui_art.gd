extends RefCounted
## Finding a picture, the cut of a face, and the icon in a label: PF1 to PF7 and RP8 of
## hub/specs/art-on-screen.md, and its sections 3 and 6.1. PF8 is for a person.

const ORDERS: Array[String] = ["indago", "verum", "ars", "vendex", "aedilis", "rutilis"]
const ICONS: Array[String] = [
	"actions", "influence", "scrutiny", "aether", "allies", "apprenti", "prestige",
	"resources", "regard", "evidence",
]
const SMALL := Vector2i(8, 8)
const WORDS := "Scrutiny 2 of 6"
## The only script that may name the folder of the pictures or their endings.
const FINDER := "res://scripts/ui/art.gd"
const PICTURE_WORDS: Array[String] = ["assets/art", ".png", ".webp", ".svg"]
const PICTURE_ENDINGS: Array[String] = [
	"svg", "png", "webp", "jpg", "jpeg", "bmp", "tga", "dds", "ktx", "exr", "hdr", "gif",
]


## Keeps the errors that were reported while it is registered.
class ErrorLog extends Logger:
	var messages: Array[String] = []

	func _log_error(
			_function: String, _file: String, _line: int, code: String, rationale: String,
			_editor_notify: bool, _error_type: int, _backtraces: Array[ScriptBacktrace]
	) -> void:
		messages.append(code + rationale)


func test_pf1_each_ending_alone() -> String:
	return await _with_fixtures(_pf1)


func _pf1() -> String:
	for ending: String in ["svg", "png", "webp"]:
		var id := "only_" + ending
		var picture := ArtFixtures.add("origins", id, ending, SMALL, Color.RED)
		if Art.find("origins", id) != picture:
			return "the %s was not found" % ending
		if Art.find("challenges", id) != null:
			return "the %s was found in another folder" % ending
	return ""


func test_pf2_a_png_wins_over_a_webp() -> String:
	return await _with_fixtures(_pf2)


func _pf2() -> String:
	# The order in which they come does not matter.
	for endings: Array in [["png", "webp"], ["webp", "png"]]:
		var id := "first_" + str(endings[0])
		for ending: String in endings:
			ArtFixtures.add(
					"origins", id, ending, SMALL, Color.GREEN if ending == "png" else Color.BLUE)
		var colour := Art.find("origins", id).get_image().get_pixel(0, 0)
		if colour != Color.GREEN:
			return "%s: expected the green PNG, got %s" % [id, colour]
	return ""


func test_pf3_a_missing_picture_is_no_error() -> String:
	var log := ErrorLog.new()
	OS.add_logger(log)
	var found: Array[Texture2D] = [
		Art.find("orders", "nobody"), Art.find("orders", ""), Art.find("nowhere", "ars"),
		Art.find("", ""), Art.rival("nobody", "low"), Art.face(null),
	]
	OS.remove_logger(log)
	for i in found.size():
		if found[i] != null:
			return "question %d: expected nothing, got %s" % [i, found[i].resource_path]
	return "" if log.messages.is_empty() else "errors were reported: %s" % str(log.messages)


func test_pf4_what_is_no_picture_is_passed_over() -> String:
	return await _with_fixtures(_pf4)


func _pf4() -> String:
	ArtFixtures.add_broken("origins", "odd", "png")
	if not ResourceLoader.exists("res://tests/no_art/origins/odd.png"):
		return "the broken file is not there, so this proves nothing"
	if Art.find("origins", "odd") != null:
		return "something that is not a picture was given"
	var picture := ArtFixtures.add("origins", "odd", "webp", SMALL, Color.BLUE)
	return "" if Art.find("origins", "odd") == picture else "the WebP was not found"


func test_pf5_nothing_is_left_after_the_end() -> String:
	ArtFixtures.begin()
	# Held here past the end, as by a page that is not yet freed.
	var picture := ArtFixtures.add("orders", "ars", "svg", SMALL, Color.RED)
	var during := Art.find("orders", "ars")
	ArtFixtures.end()
	ArtFixtures.begin()
	var again := Art.find("orders", "ars")
	ArtFixtures.end()
	if during != picture:
		return "the stand-in was not found"
	if again != null:
		return "the stand-in was found after the end"
	var real := Art.find("orders", "ars")
	if real == null or real.resource_path != "res://assets/art/orders/ars.svg":
		return "the real emblem was not found again, but %s" % real
	return ""


func test_pf6_every_emblem_and_icon() -> String:
	for id in ORDERS:
		if Art.find("orders", id) == null:
			return "there is no emblem %s" % id
	for id in ICONS:
		if Art.find("icons", id) == null:
			return "there is no icon %s" % id
	return ""


func test_pf7_only_one_script_names_pictures() -> String:
	if _picture_words_in(FINDER) == []:
		return "the search finds nothing even in %s" % FINDER
	var paths := _files_in("res://scripts") + _files_in("res://scenes")
	for needed: String in [FINDER, "res://scenes/main.tscn", "res://scenes/ui/top_bar.tscn"]:
		if needed not in paths:
			return "%s was not searched" % needed
	for path in paths:
		if path != FINDER and _picture_words_in(path) != []:
			return "%s has %s" % [path, ", ".join(_picture_words_in(path))]
	for path in _files_in("res://tests"):
		if path.trim_suffix(".import").get_extension().to_lower() in PICTURE_ENDINGS:
			return "%s is a picture" % path
	return ""


func test_rp8_the_square_of_the_face() -> String:
	return await _with_fixtures(_rp8)


func _rp8() -> String:
	# The size of the picture, and the square.
	var rows := [
		[Vector2i(640, 800), Rect2(160, 40, 320, 320)],
		[Vector2i(400, 400), Rect2(100, 20, 200, 200)],
		[Vector2i(800, 300), Rect2(250, 0, 300, 300)],
	]
	for row: Array in rows:
		var portrait := ArtFixtures.add("rivals", "verum_low", "png", row[0], Color.RED)
		var face := Art.face(portrait)
		if face.atlas != portrait or face.region != row[1]:
			return "%s: expected %s, got %s" % [row[0], row[1], face.region]
	return ""


func test_a_rival_has_the_file_of_the_band_or_middling() -> String:
	return await _with_fixtures(_rival_files)


func _rival_files() -> String:
	var low := ArtFixtures.add("rivals", "verum_low", "png", SMALL, Color.RED)
	# Without middling, only the low band has a picture.
	for row: Array in [["low", low], ["middling", null], ["high", null]]:
		if Art.rival("verum", row[0]) != row[1]:
			return "with only low, the band %s is wrong" % row[0]
	var middling := ArtFixtures.add("rivals", "verum_middling", "webp", SMALL, Color.GREEN)
	for row: Array in [["low", low], ["middling", middling], ["high", middling]]:
		if Art.rival("verum", row[0]) != row[1]:
			return "without high, the band %s is wrong" % row[0]
	var high := ArtFixtures.add("rivals", "verum_high", "svg", SMALL, Color.BLUE)
	if Art.rival("verum", "high") != high:
		return "the band high has not its own file"
	return "" if Art.rival("vendex", "low") == null else "another rival has a picture"


func test_an_icon_in_a_label() -> String:
	for colour: Color in [Color("#ECE8DE"), Color("#A9ABB2")]:
		var label := await _label()
		label.add_theme_color_override("font_color", colour)
		var problem: Variant = await _icon_comes_and_goes(label, colour)
		ArtFixtures.end()
		label.get_parent().free()
		if problem is not String or problem != "":
			return "%s: %s" % [colour.to_html(false), problem]
	return ""


func _icon_comes_and_goes(label: Label, colour: Color) -> String:
	var width := label.size.x
	var word := label.get_character_bounds(0)
	for time in 2:
		NumberIcon.put(label, "scrutiny")
		await _settled()
		var icon: NumberIcon = label.get_node("NumberIcon")
		if label.get_child_count() != 1:
			return "the label has %d children" % label.get_child_count()
		if not icon.is_visible_in_tree() or icon.texture != Art.find("icons", "scrutiny"):
			return "the icon is not in sight"
		if icon.size != Vector2(16, 16) or icon.modulate != colour:
			return "the icon is %s and %s" % [icon.size, icon.modulate.to_html(false)]
		if icon.mouse_filter != Control.MOUSE_FILTER_IGNORE:
			return "the icon takes mouse clicks"
		if label.text != WORDS or label.size.x != width + 20:
			return "'%s' is %s wide, and was %s" % [label.text, label.size.x, width]
		var moved := label.get_character_bounds(0)
		if icon.position.x != word.position.x or moved.position.x != icon.position.x + 20:
			return "the icon is at %s and the word at %s" % [icon.position.x, moved.position.x]
		if absf(icon.position.y + 8 - moved.get_center().y) > 1:
			return "the icon is not level with the word: %s, %s" % [icon.position.y, moved]
	ArtFixtures.begin()
	NumberIcon.put(label, "scrutiny")
	await _settled()
	return _bare(label, width)


func test_a_label_without_a_file() -> String:
	return await _with_fixtures(_no_file)


func _no_file() -> String:
	var label := await _label()
	var width := label.size.x
	NumberIcon.put(label, "scrutiny")
	await _settled()
	var problem := _bare(label, width)
	label.get_parent().free()
	return problem


## The icon follows a label that changes, and gives back a style that the label had.
func test_an_icon_follows_its_label() -> String:
	var label := await _label()
	var style := StyleBoxEmpty.new()
	style.content_margin_left = 6
	style.content_margin_top = 2
	label.add_theme_stylebox_override("normal", style)
	var icon := NumberIcon.put(label, "regard")
	label.add_theme_color_override("font_color", Color.RED)
	label.add_theme_font_size_override("font_size", 28)
	await _settled()
	var word := label.get_character_bounds(0)
	var problem := ""
	if icon.modulate != Color.RED:
		problem = "the icon has not the label's new colour"
	elif icon.position.x != 6 or word.position.x != 26:
		problem = "the icon is at %s and the word at %s" % [icon.position.x, word.position.x]
	elif absf(icon.position.y + 8 - word.get_center().y) > 1:
		problem = "the icon is not level with the larger word"
	NumberIcon.put(label, "")
	if problem == "" and (icon.visible or label.get_theme_stylebox("normal") != style):
		problem = "the label did not get its own style back"
	if problem == "" and style.content_margin_left != 6:
		problem = "the label's own style was changed"
	label.get_parent().free()
	return problem


func _bare(label: Label, width: float) -> String:
	if label.get_child_count() != 1 or label.get_child(0).visible:
		return "without a file: expected one hidden icon"
	if label.text != WORDS or label.size.x != width:
		return "without a file: '%s' is %s wide, and was %s" % [label.text, label.size.x, width]
	return ""


## A label in a row, which keeps it as narrow as it can be.
func _label() -> Label:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = WORDS
	row.add_child(label)
	_tree().root.add_child(row)
	await _settled()
	return label


## Runs a check with no real picture, and always brings them back. A check that stops at
## a script error gives no text, and so fails.
func _with_fixtures(check: Callable) -> String:
	ArtFixtures.begin()
	var problem: Variant = await check.call()
	ArtFixtures.end()
	return str(problem)


func _picture_words_in(path: String) -> Array[String]:
	var text := FileAccess.get_file_as_string(path)
	return PICTURE_WORDS.filter(func(word: String) -> bool: return text.contains(word))


func _files_in(folder: String) -> Array[String]:
	var paths: Array[String] = []
	for file in DirAccess.get_files_at(folder):
		paths.append(folder.path_join(file))
	for inner in DirAccess.get_directories_at(folder):
		paths.append_array(_files_in(folder.path_join(inner)))
	return paths


func _settled() -> void:
	await _tree().process_frame
	await _tree().process_frame


func _tree() -> SceneTree:
	return Engine.get_main_loop()

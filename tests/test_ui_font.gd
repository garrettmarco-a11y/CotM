extends RefCounted
## The font has every letter of the game: K1 and K2 of hub/specs/play-screen.md,
## and the font part of D4g in hub/specs/challenges.md.

const FOLDERS: Array[String] = ["res://assets/data", "res://scripts/ui", "res://scenes"]
## Files that must be among those read, one from each folder and one from a subfolder.
const SURELY_READ: Array[String] = [
	"res://assets/data/challenges.json",
	"res://scripts/ui/order_style.gd",
	"res://scenes/main.tscn",
	"res://scenes/ui/order_badge.tscn",
]
const FIRST_PRINTABLE := 32


func test_k1_every_character_can_be_drawn() -> String:
	var texts := {"Æ and æ": "Ææ"}
	for folder in FOLDERS:
		_read_folder(folder, texts)
	for path in SURELY_READ:
		if not texts.has(path):
			return "%s was not read" % path
		if texts[path] == "":
			return "%s is empty or could not be read" % path
	return ", ".join(_missing(texts))


func test_k2_a_star_is_missed_and_named() -> String:
	for text: String in ["Æther ★", "Æther \\u2605"]:
		var missing := _missing({"a_text.json": text})
		if missing.is_empty():
			return "the star in '%s' was not missed" % text
		for line in missing:
			if not (line.contains("★") and line.contains("a_text.json")):
				return "'%s' does not name the star and the file" % line
	return ""


## One line for each character that a font lacks: the character, the kind of
## control and the file. `texts` is file to text.
func _missing(texts: Dictionary) -> PackedStringArray:
	var lines := PackedStringArray()
	var root: Window = (Engine.get_main_loop() as SceneTree).root
	for control: Control in [Label.new(), Button.new(), LineEdit.new()]:
		root.add_child(control)
		var font := control.get_theme_font("font")
		for file: String in texts:
			for code: int in _codes(texts[file]):
				if not font.has_char(code):
					lines.append("%s has no '%s' (U+%04X), which is in %s" % [
							control.get_class(), String.chr(code), code, file])
		control.free()
	return lines


## Every character of the text once, those written as \uXXXX included.
func _codes(text: String) -> Array:
	var codes := {}
	for i in text.length():
		if text.unicode_at(i) >= FIRST_PRINTABLE:
			codes[text.unicode_at(i)] = true
	for found in RegEx.create_from_string("\\\\u([0-9a-fA-F]{4})").search_all(text):
		var code := found.get_string(1).hex_to_int()
		if code >= FIRST_PRINTABLE:
			codes[code] = true
	return codes.keys()


func _read_folder(folder: String, texts: Dictionary) -> void:
	for file in DirAccess.get_files_at(folder):
		var path := folder.path_join(file)
		texts[path] = FileAccess.get_file_as_string(path)
	for inner in DirAccess.get_directories_at(folder):
		_read_folder(folder.path_join(inner), texts)

extends RefCounted
## No text of the game has a name that must not be in it: the spellings that
## hub/decisions.md replaced, and the people under "Use with care" in
## hub/reference/setting-notes.md. Reads every file that is in the folders when it
## runs. Ids and comments are not text.

const AgendaTests := preload("res://tests/test_agenda_data.gd")
const Shared := preload("res://tests/test_ui_library.gd")

const FOLDERS: Array[String] = ["res://assets/data", "res://scripts/ui", "res://scenes"]
const FORBIDDEN: Array[String] = [
	"Saurokin", "Seral", "Gao Atua", "Wren Tallis",
	"Sonal", "Salazar", "Ogden", "Firrak", "Hermilien", "Kairen", "Roland Grey",
]
## The fields of the data files that hold ids. A field that is not here counts as text.
const ID_FIELDS: Array[String] = [
	"id", "kind", "people", "home", "order", "arena", "rival_arenas", "scenes", "trait",
	"what", "where", "who",
]
## A text of each kind of file, which must be among those read.
const SURELY_READ := {
	"res://assets/data/agendas.json": "Borrow the list.",
	"res://assets/data/challenges.json": "The Sealed Granary",
	"res://assets/data/endings.json": "Still at the table",
	"res://assets/data/motions.json": "Levy the Orders",
	"res://assets/data/names.json": "the Kemish Lowlands",
	"res://assets/data/origins.json": "Maren Tallis",
	"res://assets/data/rivals.json": "Ilvaren Tisk",
	"res://assets/data/tribunal.json":
		"Somebody has put your name down for the next Council. It is in pencil.",
	"res://scripts/ui/rival_card.gd": "You do not know what they want.",
	"res://scenes/ui/rival_card.tscn": "What you have seen them do",
}


func test_no_forbidden_name_is_in_any_text() -> String:
	var texts := {}
	for folder in FOLDERS:
		_read_folder(folder, texts)
	for path: String in SURELY_READ:
		if SURELY_READ[path] not in texts.get(path, []):
			return "%s was not read, or not all of it" % path
	return "\n".join(_found_in(texts))


func test_kem_is_shown_as_the_kemish_lowlands() -> String:
	var library := Library.make(Shared.shipped_data())
	var got := [library.name_of("kem"), library.in_text("kem"),
		Words.effects(library, {"invest": 2}, "kem")]
	var want := ["Kemish Lowlands", "the Kemish Lowlands",
		"+2 Influence in the Kemish Lowlands"]
	return "" if got == want else "expected %s, got %s" % [want, got]


## Each name is found in each kind of file, in any case, and the file is named.
func test_the_search_finds_a_name_and_names_the_file() -> String:
	var sources := {
		"a.json": "{\"list\": [{\"id\": \"x\", \"text\": [\"Ask %s's cat.\"]}]}",
		"a.gd": "var a := \"Ask %s's cat.\" # nobody",
		"a.tscn": "[node name=\"A\" type=\"Label\"]\ntext = \"Ask\n[b]%s's[/b] cat.\"\n",
	}
	for file: String in sources:
		for name in FORBIDDEN:
			for written: String in [name, name.to_lower(), name.to_upper()]:
				var found := _found_in({file: texts_of(file, sources[file] % written)})
				if found.size() != 1 or not (found[0].contains(name) and found[0].contains(file)):
					return "%s in %s: got %s" % [written, file, found]
	return ""


## File, content, how many forbidden names are in its texts.
func test_what_counts_as_text() -> String:
	var rows := [
		["a.json", "{\"text\": \"Serral, Serral's, Seralian, Wren, Roland, a grey cat\"}", 0],
		["a.json", "{\"seral\": {\"kind\": \"place\", \"name\": \"Serral\"}}", 0],
		["a.json", "{\"people\": \"saurokin\", \"text\": \"{seral} and {gao_atua}\"}", 0],
		["a.json", "{\"people\": \"A Saurokin\"}", 1],
		["a.json", "{\"name\": \"seral\"}", 1],
		["a.json", "{\"text\": \"Gao\\nAtua\"}", 1],
		["a.json", "{\"text\": \"S\\u0065ral\"}", 1],
		["a.gd", "## Seral\nvar seral := \"Serral\" # \"Seral\"", 0],
		["a.gd", "var a := name_of(\"seral\") + \"{seral}\"", 0],
		["a.gd", "var a := \"# Seral\"", 1],
		["a.gd", "var a := (\"The port of Gao\"\n\t\t+ \" Atua\")", 1],
		["a.tscn", "; \"Seral\"\n[node name=\"Seral\" type=\"Label\" groups=[\"a\"]]\ntext = \"b\"", 0],
		["a.tscn", "[node name=\"A\"]\ntooltip_text = \"Seral\"\nwords = [\"a\", \"Sonal\"]", 2],
	]
	for row: Array in rows:
		var found := _found_in({row[0]: texts_of(row[0], row[1])})
		if found.size() != row[2]:
			return "%s: expected %d, got %s" % [row[1], row[2], found]
	return ""


# --- helpers ---

## One line for each name in each text. `texts` is file to its texts.
func _found_in(texts: Dictionary) -> PackedStringArray:
	var lines := PackedStringArray()
	for name in FORBIDDEN:
		var pattern := RegEx.create_from_string("(?i)\\b%s\\b" % name.replace(" ", "\\s+"))
		for file: String in texts:
			for text: String in texts[file]:
				if pattern.search(text) != null:
					lines.append("%s has the name %s: %s" % [file, name, text])
	return lines


func _read_folder(folder: String, texts: Dictionary) -> void:
	for file in DirAccess.get_files_at(folder):
		if file.get_extension() in ["json", "gd", "tscn", "tres"]:
			var path := folder.path_join(file)
			texts[path] = texts_of(path, FileAccess.get_file_as_string(path))
	for inner in DirAccess.get_directories_at(folder):
		_read_folder(folder.path_join(inner), texts)


## The texts in the content of a file, by the kind of file, each once.
static func texts_of(file: String, content: String) -> Array[String]:
	var found: Array[String] = []
	match file.get_extension():
		"json":
			_collect(JSON.parse_string(content), "", found)
		"gd":
			# A long text is written in parts with + between them, and is also read whole.
			var joined := RegEx.create_from_string("\"\\s*\\+\\s*\"").sub(content, "", true)
			for literal in (AgendaTests.string_literals(content)
					+ AgendaTests.string_literals(joined)):
				# In code an id stands alone, in quotes.
				if not Names.is_id(literal):
					found.append(literal)
		_:
			found = _scene_strings(content)
	# A token is an id too. What is shown for it is read in names.json.
	var token := RegEx.create_from_string("\\{[a-z0-9_]+\\}")
	var texts: Array[String] = []
	for text in found:
		var without := token.sub(text, "{}", true)
		if without not in texts:
			texts.append(without)
	return texts


## Every string in parsed JSON but the ids. Keys are ids as well.
static func _collect(value: Variant, field: String, into: Array[String]) -> void:
	if value is String:
		if not (field in ID_FIELDS and Names.is_id(value)):
			into.append(value)
	elif value is Array:
		for entry: Variant in value:
			_collect(entry, field, into)
	elif value is Dictionary:
		for key: String in value:
			_collect(value[key], key, into)


## The strings among the properties of a scene. What is in the square brackets that
## begin a part, such as the name of a node, is not text, and neither is a comment.
static func _scene_strings(content: String) -> Array[String]:
	var quoted := "\"(?:\\\\.|[^\"\\\\])*\""
	var inner := "\\[(?:%s|[^\\[\\]\"])*\\]" % quoted
	var pattern := RegEx.create_from_string("(?ms)^;[^\\n]*|^\\[(?:%s|%s|[^\\[\\]\"])*\\]|(%s)"
			% [quoted, inner, quoted])
	var strings: Array[String] = []
	for found in pattern.search_all(content):
		var text := found.get_string(1)
		if text != "":
			strings.append(text.substr(1, text.length() - 2).c_unescape())
	return strings

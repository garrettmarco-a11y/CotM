extends RefCounted
## Every picture and font has a maker and a licence: CR1 to CR3 of
## hub/specs/art-on-screen.md, and its section 9.

const ASSETS := "res://assets"
const CREDITS := "res://assets/CREDITS.md"
const FOLDERS: Array[String] = ["art", "fonts"]
const COLUMNS := 4
## Files that must be among those looked at.
const SURELY_THERE: Array[String] = [
	"art/orders/ars.svg", "art/icons/regard.svg", "fonts/im_fell_english.ttf",
	"fonts/im_fell_english_OFL.txt",
]


func test_cr1_every_file_has_a_line() -> String:
	var files := _files()
	for needed in SURELY_THERE:
		if needed not in files:
			return "%s was not looked at" % needed
	var missing := _uncovered(files, _credits())
	return "" if missing.is_empty() else "not in CREDITS.md: %s" % ", ".join(missing)


## The table is made up too, so that the test still holds when such files have arrived.
func test_cr2_a_file_without_a_line_is_named() -> String:
	var credits := "| Files | Maker | Licence | How |\n|---|---|---|---|\n" \
			+ "| `art/orders/*.svg`, `art/icons/regard.svg` | Somebody | Ours | Drawn |\n" \
			+ "\nNot in the table: `art/title/background.png`\n"
	var files: Array[String] = ["art/orders/ars.svg", "art/icons/regard.svg"]
	if _uncovered(files, credits) != []:
		return "files with a line are named: %s" % str(_uncovered(files, credits))
	files.append_array([
		"art/orders/new/x.svg", "art/title/background.png", "art/orders/ars.svg.import"])
	var wanted: Array[String] = ["art/orders/new/x.svg", "art/title/background.png"]
	var missing := _uncovered(files, credits)
	return "" if missing == wanted else "expected %s, got %s" % [wanted, missing]


func test_cr3_every_line_is_whole_and_true() -> String:
	return ", ".join(_faults(_credits()))


func test_cr3_finds_an_empty_column_and_a_missing_file() -> String:
	# A row, and a piece of what is said about it. "" is for nothing.
	var rows := [
		["| `art/orders/*.svg` | Somebody | Ours | Drawn |", ""],
		["| `art/orders/ars.svg`, `art/icons/*.svg` | Somebody | Ours | Drawn |", ""],
		["| `art/orders/*.svg` | | Ours | Drawn |", "column 2"],
		["| `art/orders/*.svg` | Somebody | Ours |", "column 4"],
		["| `art/orders/nobody.svg` | Somebody | Ours | Drawn |", "art/orders/nobody.svg"],
		["| `fonts/im_fell_english.ttf` | Somebody | In `fonts/none.txt` | As it was |", "fonts/none.txt"],
	]
	for row: Array in rows:
		var faults := _faults("| Files | Maker | Licence | How |\n|---|---|---|---|\n" + row[0])
		var right := faults.is_empty() if row[1] == "" \
				else faults.size() == 1 and faults[0].contains(row[1])
		if not right:
			return "%s gave %s" % [row[0], faults]
	return ""


## The files that no path in the table covers. Files that Godot makes are left out.
func _uncovered(files: Array[String], credits: String) -> Array[String]:
	var patterns: Array[RegEx] = []
	for row in _rows(credits):
		for path in _paths(row):
			patterns.append(_pattern(path))
	return files.filter(func(file: String) -> bool:
		return not file.ends_with(".import") and not patterns.any(
				func(pattern: RegEx) -> bool: return pattern.search(file) != null))


## What is wrong with the rows that have a path: an empty column, or a file that is not there.
func _faults(credits: String) -> Array[String]:
	var faults: Array[String] = []
	for row in _rows(credits):
		var paths := _paths(row)
		if paths.is_empty():
			continue
		var cells := row.trim_prefix("|").trim_suffix("|").split("|")
		for i in COLUMNS:
			if i >= cells.size() or cells[i].strip_edges() == "":
				faults.append("column %d is empty in: %s" % [i + 1, row])
		for path in paths:
			if not path.contains("*") and not FileAccess.file_exists(ASSETS.path_join(path)):
				faults.append("%s is not there" % path)
	return faults


func _rows(credits: String) -> Array[String]:
	var rows: Array[String] = []
	for line in credits.split("\n"):
		if line.strip_edges().begins_with("|"):
			rows.append(line.strip_edges())
	return rows


## Everything in backticks, in any column: the licence of a font is a file too.
func _paths(row: String) -> Array[String]:
	var paths: Array[String] = []
	for found in RegEx.create_from_string("`([^`]+)`").search_all(row):
		paths.append(found.get_string(1))
	return paths


## `*` is any part of a name, but never a slash.
func _pattern(path: String) -> RegEx:
	var escaped := RegEx.create_from_string("[^\\w/*]").sub(path, "\\$0", true)
	return RegEx.create_from_string("^%s$" % escaped.replace("*", "[^/]*"))


func _credits() -> String:
	return FileAccess.get_file_as_string(CREDITS)


## Seen from assets/, as in the table.
func _files() -> Array[String]:
	var files: Array[String] = []
	for folder in FOLDERS:
		_add_files(folder, files)
	return files


func _add_files(folder: String, files: Array[String]) -> void:
	for file in DirAccess.get_files_at(ASSETS.path_join(folder)):
		files.append(folder.path_join(file))
	for inner in DirAccess.get_directories_at(ASSETS.path_join(folder)):
		_add_files(folder.path_join(inner), files)

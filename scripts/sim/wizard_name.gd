class_name WizardName
extends RefCounted
## Turns what the player typed into the wizard's name (W6 in
## hub/specs/wizard-and-origins.md).

## First and last code point of each run that counts as a space: control,
## space and invisible characters.
const BLANKS := [
	[0, 32], [127, 160], [8192, 8207], [8232, 8233], [12288, 12288], [65279, 65279],
]


static func clean(typed: String, default_name: String, max_length: int) -> String:
	var spaced := ""
	for i in typed.length():
		spaced += " " if _is_blank(typed.unicode_at(i)) else typed[i]
	var trimmed := spaced.strip_edges()
	if trimmed == "":
		return default_name
	return trimmed.left(max_length).strip_edges(false, true)


static func _is_blank(code: int) -> bool:
	for run in BLANKS:
		if code >= run[0] and code <= run[1]:
			return true
	return false

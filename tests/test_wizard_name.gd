extends RefCounted
## W6: the name the rules make of what was typed.
## T12 to T20 of hub/specs/wizard-and-origins.md.

const WizardNameScript := preload("res://scripts/sim/wizard_name.gd")
const DEFAULT := "Maren Tallis"
const MAX_LENGTH := 24


func test_t12_nothing_typed_gives_the_default() -> String:
	return _expect("", DEFAULT)


func test_t13_only_blanks_give_the_default() -> String:
	return _first([
		_expect("   ", DEFAULT),
		_expect("\t\n", DEFAULT),
		_expect(String.chr(0xA0), DEFAULT),
	])


func test_t14_spaces_at_both_ends_go() -> String:
	return _expect("  Ada  ", "Ada")


func test_t15_one_character() -> String:
	return _expect("A", "A")


func test_t16_longest_name() -> String:
	return _first([
		_expect("a".repeat(24), "a".repeat(24)),
		_expect("a".repeat(25), "a".repeat(24)),
	])


func test_t17_no_space_left_at_the_cut() -> String:
	return _expect("a".repeat(23) + " b", "a".repeat(23))


func test_t18_ae_is_one_character() -> String:
	var typed := "Æthelæd"
	if typed.length() != 7:
		return "expected 7 characters, got %d" % typed.length()
	return _expect(typed, typed)


func test_t19_tokens_and_formatting_stay_as_typed() -> String:
	return _expect("{kem} [b]x[/b]", "{kem} [b]x[/b]")


func test_t20_line_break_becomes_a_space() -> String:
	return _expect("Ada\nByron", "Ada Byron")


func test_spaces_inside_are_kept() -> String:
	return _expect("Ada   Byron", "Ada   Byron")


func test_every_listed_code_point_becomes_a_space() -> String:
	# Code point 0 is left out: a Godot string cannot hold it.
	var codes := [8232, 8233, 12288, 65279]
	codes.append_array(range(1, 33))
	codes.append_array(range(127, 161))
	codes.append_array(range(8192, 8208))
	for code: int in codes:
		var problem := _expect("a" + String.chr(code) + "b", "a b")
		if problem != "":
			return "code point %d: %s" % [code, problem]
	return ""


func test_neighbouring_code_points_are_kept() -> String:
	for code: int in [33, 126, 161, 8191, 8208, 8231, 8234, 12287, 12289, 65278, 65280]:
		var typed := "a" + String.chr(code) + "b"
		var problem := _expect(typed, typed)
		if problem != "":
			return "code point %d: %s" % [code, problem]
	return ""


func test_default_and_length_come_from_the_caller() -> String:
	if WizardNameScript.clean(" ", "Other", 3) != "Other":
		return "the given default was not used"
	var cut := WizardNameScript.clean("abcdef", "Other", 3)
	return "" if cut == "abc" else "expected abc, got '%s'" % cut


func _expect(typed: String, expected: String) -> String:
	var got := WizardNameScript.clean(typed, DEFAULT, MAX_LENGTH)
	return "" if got == expected else "'%s' gave '%s', expected '%s'" % [typed, got, expected]


func _first(problems: Array) -> String:
	for problem: String in problems:
		if problem != "":
			return problem
	return ""

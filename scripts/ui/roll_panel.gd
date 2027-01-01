class_name RollPanel
extends PanelContainer
## One thing the player can do, before they commit to it: a roll with its chance, its
## dice, its boosts, its price and what can follow, or something without a roll.
## Section 6.9 of hub/specs/play-screen.md.
##
## present(picture) takes:
##   library    a Library
##   title      what it is called
##   entry      an entry of the rules. With a roll it has `preview`, and may have
##              `outcomes`, a list with the changes for each number of boosts. Without
##              one it has `gives`, and `outcomes` or `after`. An empty list, as before
##              there is a wizard, counts as none. The price in it is
##              `price`, or else that of the preview. An entry with neither costs only
##              actions, so for an investment without a contest the caller adds `price`
##   actions    the price in actions
## and, where they are needed:
##   rival      the rival who rolls against the player, or whom Regard and Evidence in
##              an entry without a list of `outcomes` concern
##   arena      the arena of `invest` in an entry without a list of `outcomes`
##   lines      a list of [name, text], in place of the lines for success and failure.
##              A name may be "". So lines can be replaced and added
##   place, facts   for Words.reason(), if the entry is not available. `place` is the
##              entry's `id` if it is left out, and `facts` are added to the entry
##
## command: `commit` with [boosts], from Roll or Do it, and `back` with []. Choosing a
## number of boosts sends nothing. The panel always opens with 0.
##
## The static functions put the same picture into words, for a list of such things.

signal command(id: String, args: Array)

const ALWAYS := "Always works"
const IT_WORKS := "If it works"
const IT_FAILS := "If it fails"
const IT_GIVES := "It gives"
## Room for the names of the lines, so that what stands behind them is aligned.
const NAME_WIDTH := 90

## Around the number of boosts that is chosen.
@export var chosen_style: StyleBox

var _picture: Dictionary = {}
var _boosts := 0

@onready var _commit: Button = $Lines/Foot/Commit
@onready var _numbers: Container = $Lines/Boosts/Numbers


func _ready() -> void:
	_commit.pressed.connect(func() -> void: command.emit("commit", [_boosts]))
	$Lines/Foot/Back.pressed.connect(func() -> void: command.emit("back", []))


func present(picture: Dictionary) -> void:
	_picture = picture
	_boosts = 0
	var library: Library = picture["library"]
	var entry: Dictionary = picture["entry"]
	var rolled := has_roll(entry)
	$Lines/Head/Title.text = picture["title"]
	for part: Control in [$Lines/Head/Chance, $Lines/Pool, $Lines/Difficulty]:
		part.visible = rolled
	$Lines/NoRoll.visible = not rolled
	WizardPanel.clear(_numbers)
	var blocked: String = entry["preview"]["boost_blocked"] if rolled else ""
	$Lines/Boosts.visible = rolled and blocked == ""
	$Lines/NoBoosts.visible = blocked != ""
	if rolled:
		_show_boosts(library, entry["preview"], blocked)
	_commit.disabled = not entry["available"]
	$Lines/Foot/Reason.text = reason_text(library, picture)
	_show_chosen()


func _show_boosts(library: Library, preview: Dictionary, blocked: String) -> void:
	$Lines/Difficulty.text = _difficulty(library, preview, _picture.get("rival", ""))
	var background: String = preview["boost_background"]
	if blocked != "":
		$Lines/NoBoosts.text = Words.reason(library, blocked, "boost", {"what": background})
		return
	$Lines/Boosts/With.text = "Boost with %s" % library.name_of(background)
	var group := ButtonGroup.new()
	for option: Dictionary in preview["options"]:
		var button := Button.new()
		button.text = str(option["boosts"])
		button.toggle_mode = true
		button.button_group = group
		button.button_pressed = option["boosts"] == _boosts
		button.add_theme_stylebox_override("pressed", chosen_style)
		button.add_theme_stylebox_override("hover_pressed", chosen_style)
		button.pressed.connect(_choose.bind(option["boosts"]))
		_numbers.add_child(button)


func _choose(boosts: int) -> void:
	_boosts = boosts
	_show_chosen()


## All that depends on the number of boosts.
func _show_chosen() -> void:
	var library: Library = _picture["library"]
	var entry: Dictionary = _picture["entry"]
	var rows: Array = [["Price", price_text(library, _picture)]]
	rows.append_array(outcome_rows(library, _picture, _boosts))
	$Lines/Hopeless.visible = false
	_commit.text = "Do it"
	if has_roll(entry):
		var preview: Dictionary = entry["preview"]
		var option: Dictionary = preview["options"][_boosts]
		var chance := Words.chance(option["chance"])
		$Lines/Head/Chance.text = "Chance %s" % chance
		$Lines/Hopeless.visible = option["chance"] == 0.0
		_commit.text = "Roll: %s" % chance
		_show_dice(library, preview, option["dice"])
		$Lines/Boosts/Cost.text = _boost_cost(library, preview["boost_background"], _boosts)
		if not preview.get("backlash_scrutiny", {}).is_empty():
			rows.append(["", _backlash(library, option, preview["backlash_scrutiny"])])
	WizardPanel.clear($Lines/Terms)
	for row: Array in rows:
		$Lines/Terms.add_child(_row(row[0], row[1]))


func _show_dice(library: Library, preview: Dictionary, dice: int) -> void:
	var parts: Container = $Lines/Pool/Parts
	WizardPanel.clear(parts)
	var texts: Array = preview["parts"].map(_dice_part.bind(library))
	if _boosts > 0:
		texts.append("%s %+d" % [library.name_of(preview["boost_background"]), _boosts])
	for text: String in texts:
		var label := Label.new()
		label.text = text
		parts.add_child(label)
	$Lines/Pool/Sum.text = _count(dice, "die", "dice")


static func _row(title: String, text: String) -> Container:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	if title != "":
		var name_label := Label.new()
		name_label.text = title
		name_label.theme_type_variation = &"QuietLabel"
		name_label.custom_minimum_size.x = NAME_WIDTH
		name_label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(name_label)
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	return row


# --- in words, also for a list ---

static func has_roll(entry: Dictionary) -> bool:
	return not entry.get("preview", {}).is_empty()


## "Magery, 50%" with no boosts, or that it always works.
static func chance_text(library: Library, picture: Dictionary) -> String:
	var entry: Dictionary = picture["entry"]
	if not has_roll(entry):
		return ALWAYS
	var preview: Dictionary = entry["preview"]
	return "%s, %s" % [
		library.name_of(preview["trait_id"]), Words.chance(preview["options"][0]["chance"])]


static func price_text(library: Library, picture: Dictionary) -> String:
	var entry: Dictionary = picture["entry"]
	var price: Dictionary = entry.get("price", entry.get("preview", {}).get("price", {}))
	return Words.price(library, price, picture["actions"])


## What can follow, as a list of [name, text].
static func outcome_rows(library: Library, picture: Dictionary, boosts: int) -> Array:
	if picture.has("lines"):
		return picture["lines"]
	var entry: Dictionary = picture["entry"]
	# Those of Invest are not a list, and are for its caller to put into words.
	var listed: bool = entry.get("outcomes") is Array and not entry["outcomes"].is_empty()
	var changes: Dictionary = entry["outcomes"][boosts] if listed else {}
	# Without a roll only the Grand Councilor vote can fail.
	if not has_roll(entry) and not changes.has("failure"):
		return [[IT_GIVES, _changes(library, changes["success"]) if listed
				else _gives(library, picture)]]
	if listed:
		return [
			[IT_WORKS, _changes(library, changes["success"])],
			[IT_FAILS, _changes(library, changes["failure"])],
		]
	var preview: Dictionary = entry["preview"]
	return [
		[IT_WORKS, _effects(library, picture, preview["on_success"])],
		[IT_FAILS, _effects(library, picture, preview["on_failure"])],
	]


## Why it cannot be done, or "".
static func reason_text(library: Library, picture: Dictionary) -> String:
	var entry: Dictionary = picture["entry"]
	if entry["available"]:
		return ""
	return Words.reason(library, entry["reason"], picture.get("place", entry["id"]),
			entry.merged(picture.get("facts", {}), true))


static func _effects(library: Library, picture: Dictionary, given: Dictionary) -> String:
	return Words.effects(library, given, picture.get("arena", ""), picture.get("rival", ""))


## "+2 Æther, making 5". The entry has the number that is left and not the one before.
static func _gives(library: Library, picture: Dictionary) -> String:
	var after: Dictionary = picture["entry"].get("after", {})
	var parts: Array[String] = []
	var given: Dictionary = picture["entry"].get("gives", {})
	for id: String in given:
		var text := _effects(library, picture, {id: given[id]})
		parts.append("%s, making %d" % [text, after[id]] if after.has(id) else text)
	return Words.NOTHING if parts.is_empty() else "; ".join(parts)


## Changes as in `outcomes`, each with what a limit leaves of it.
static func _changes(library: Library, changes: Array) -> String:
	var parts: Array[String] = []
	for change: Dictionary in changes:
		parts.append(_change(library, change))
	return Words.NOTHING if parts.is_empty() else ", ".join(parts)


static func _change(library: Library, change: Dictionary) -> String:
	var id: String = change["what"]
	# The log and the words have different ids for two things.
	if id == "influence" and change["where"] != "":
		id = "invest"
	elif id == "evidence":
		id = "clue"
	var due: int = change["due"]
	var amount: int = change["amount"]
	var text := Words.amount(library, id, due, change["where"], change["who"])
	if amount == due:
		return text
	if amount == 0:
		return "%s (it can go no %s)" % [text, "higher" if due > 0 else "lower"]
	if due > 0:
		return "%s (only %d %s)" % [text, amount, "fits" if amount == 1 else "fit"]
	return "%s (only %d can be lost)" % [text, -amount]


# --- parts of a roll ---

## "Magery 3", "Ordo Indago +1", "at least one die +1".
static func _dice_part(part: Dictionary, library: Library) -> String:
	var source: String = part["source"]
	var amount: int = part["amount"]
	if source == "minimum":
		return "at least one die %+d" % amount
	if not source.contains(":"):
		return "%s %d" % [library.name_of(source), amount]
	var id := source.get_slice(":", 1)
	var title := Words.stance(id) if source.begins_with("stance:") else library.in_text(id)
	return "%s %+d" % [title, amount]


static func _difficulty(library: Library, preview: Dictionary, rival: String) -> String:
	if preview["kind"] == "opposed":
		return "Against %s's %s. Reach their successes; a tie is yours" % [
			library.rival_short(rival), _count(preview["opponent_dice"], "die", "dice")]
	var faces: Array = range(Balance.SUCCESS_FACE, Balance.DIE_SIDES + 1)
	var last: int = faces.pop_back()
	var each := str(last) if faces.is_empty() else "%s or %d" % [", ".join(faces.map(str)), last]
	return "Needs %s. Each %s is one" % [
		_count(preview["difficulty"], "success", "successes"), each]


static func _boost_cost(library: Library, background: String, boosts: int) -> String:
	if boosts == 0:
		return ""
	var cost := Words.price(library, {background: boosts})
	return ("keeps %s busy until next season" if background == "apprenti" else "spends %s") % cost


static func _backlash(library: Library, option: Dictionary, scrutiny: Dictionary) -> String:
	var before: int = scrutiny["before"]
	var after: int = scrutiny["after"]
	var ones := "two" if Balance.BACKLASH_ONES == 2 else str(Balance.BACKLASH_ONES)
	return "Backlash %s: %s or more 1s. %s, %s" % [
		Words.chance(option["backlash_chance"]), ones,
		Words.amount(library, "scrutiny", Balance.BACKLASH_SCRUTINY),
		"but it is %d and can go no higher" % before if before == after
				else "from %d to %d, whether or not it works" % [before, after],
	]


static func _count(number: int, one: String, more: String) -> String:
	return "%d %s" % [number, one if number == 1 else more]

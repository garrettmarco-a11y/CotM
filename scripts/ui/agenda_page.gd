class_name AgendaPage
extends PanelContainer
## The two Agendas offered, each with what it needs from start to end. Section 5.1
## of hub/specs/play-screen.md, and G1 to G3 of hub/specs/agendas.md.

signal command(id: String, args: Array)

## The Agenda whose culmination is a vote.
const BY_VOTE := "grand_councilor"

var _offered: Array = []

@onready var _cards: Array[Node] = $Parts/Body/Cards.get_children()


func _ready() -> void:
	for place in _cards.size():
		_cards[place].get_node("Lines/Choose").pressed.connect(_choose.bind(place))


func present(picture: Dictionary) -> void:
	var library: Library = picture["library"]
	_offered = picture["view"]["agenda"]["offered"].duplicate()
	for place in _cards.size():
		_fill(_cards[place].get_node("Lines"), library, _offered[place])
	$Parts/Body.scroll_vertical = 0


func _choose(place: int) -> void:
	command.emit("choose_agenda", [_offered[place]])


func _fill(lines: Node, library: Library, id: String) -> void:
	var rules: Dictionary = Balance.AGENDAS[id]
	lines.get_node("Title").text = library.agenda_title(id)
	lines.get_node("Kind").text = Words.agenda_kind(_kind(id))
	lines.get_node("Text").text = library.agenda_text(id)
	lines.get_node("Foundation").text = library.agenda_foundation(id)
	lines.get_node("Numbers/Needs").text = _needs(library, id, rules["foundation"])
	lines.get_node("Numbers/StepsName").text = _count(rules["steps"], "step", "steps")
	lines.get_node("Numbers/Steps").text = _steps(library, rules)
	lines.get_node("Numbers/End").text = _end(library, id, rules)
	lines.get_node("Often").text = "Once a season, for %s" % Words.price(
			library, {}, Balance.ACTION_COST)


## The offer is always the Scholarly one and then the Actuative one.
func _kind(id: String) -> String:
	return "scholarly" if _offered.find(id) == 0 else "actuative"


static func _needs(library: Library, id: String, foundation: Dictionary) -> String:
	if id == BY_VOTE:
		return "%d %s" % [foundation["prestige"], library.name_of("prestige")]
	var influence := "%d %s in " % [foundation["influence"], Words.term("influence")]
	match id:
		"canto_magica":
			return influence + "each of %d Orders besides your own" % foundation["orders"]
		"forbidden_arts":
			return influence + library.in_text(foundation["arena"])
	return influence + "one region"


static func _steps(library: Library, rules: Dictionary) -> String:
	var price := Words.price(library, rules["price"])
	if rules["step_scrutiny"] != 0:
		price += " and " + Words.amount(library, "scrutiny", rules["step_scrutiny"])
	return "%s. Each costs %s, also if it fails" % [
			_roll(library, rules, Balance.AGENDA_STEP_DIFFICULTY), price]


static func _end(library: Library, id: String, rules: Dictionary) -> String:
	if id == BY_VOTE:
		return "A vote: at least %d for, and more for than against" % Balance.COUNCILOR_VOTES_NEEDED
	return "%s, with up to %s" % [
			_roll(library, rules, Balance.AGENDA_CULMINATION_DIFFICULTY),
			_count(Balance.CULMINATION_BOOST_LIMIT, "boost", "boosts")]


## "Charisma or Potence, 2 successes"
static func _roll(library: Library, rules: Dictionary, difficulty: int) -> String:
	var traits := PackedStringArray()
	for trait_id: String in rules["traits"]:
		traits.append(library.name_of(trait_id))
	return "%s, %s" % [" or ".join(traits), _count(difficulty, "success", "successes")]


static func _count(number: int, one: String, more: String) -> String:
	return "%d %s" % [number, one if number == 1 else more]

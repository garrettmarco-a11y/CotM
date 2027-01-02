class_name ArtFixtures
extends RefCounted
## Stand-in pictures for tests. Spec: hub/specs/art-on-screen.md, 4.3. They are only
## in memory: nothing is written and nothing is imported.
##
## begin()                                    from now on every picture is missing
## add(folder, id, ending, size, colour)      a picture of one colour, which Art then finds.
##                                            Gives the picture
## add_broken(folder, id, ending)             something that is there and is not a picture
## end()                                      the real pictures are back
##
## All tests of a run share Art.root, so a test that calls begin() must call end()
## before it returns, also when it fails. The safe way is a test in two parts:
##
##     func test_sp1_a_picture_is_shown() -> String:
##         ArtFixtures.begin()
##         var problem: Variant = await _sp1()
##         ArtFixtures.end()
##         return str(problem)
##
## Then _sp1() may return wherever it likes. Even if it stops at a script error, end()
## is called, and the test fails because what it gives back is not "".
##
## A test with the real files does not call begin().

const REAL_ROOT := "res://assets/art"
## A folder that does not exist.
const NO_ART := "res://tests/no_art"

## A path is free again once nobody holds what has it, so everything is held here.
static var _held: Array[Resource] = []


static func begin() -> void:
	_let_go()
	Art.root = NO_ART


static func add(
		folder: String, id: String, ending: String, size: Vector2i, colour: Color
) -> ImageTexture:
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	image.fill(colour)
	var picture := ImageTexture.create_from_image(image)
	_hold(picture, folder, id, ending)
	return picture


static func add_broken(folder: String, id: String, ending: String) -> void:
	_hold(Resource.new(), folder, id, ending)


static func end() -> void:
	_let_go()
	Art.root = REAL_ROOT


## The path is always in the folder that does not exist, so that a stand-in can never
## take the place of a real picture, even if begin() was forgotten.
static func _hold(thing: Resource, folder: String, id: String, ending: String) -> void:
	thing.take_over_path(NO_ART.path_join(folder).path_join("%s.%s" % [id, ending]))
	_held.append(thing)


## Takes the paths away too: a page that is not yet freed may still hold a picture, and
## the next test would find it.
static func _let_go() -> void:
	for thing in _held:
		thing.resource_path = ""
	_held.clear()

class_name Art
extends RefCounted
## The one place where the screen finds pictures. No other script opens a file in
## assets/art/. Spec: hub/specs/art-on-screen.md, 4.1, 6.1 and 6.2.
##
## A picture that is missing is an ordinary case: the answer is null, no error is
## reported, and the caller lays itself out as if there were no place for one.
## Ask each time a page or part is shown, and keep nothing: Godot keeps what it
## has loaded.
##
## find(folder, id)      the picture with that name, without an ending: find("orders", "ars")
## rival(id, band)       a rival's portrait. `band` is low, middling or high, from view().
##                       If that one is missing, the middling one
## face(portrait)        the square of a portrait that has the face, for a seat. Null gives null
##
## root                  the folder of all pictures. Only tests/art_fixtures.gd changes it

## In this order. The first that can be used is taken, so a PNG wins over a WebP.
const ENDINGS: Array[String] = ["svg", "png", "webp"]
const MIDDLING := "middling"

static var root := "res://assets/art"


static func find(folder: String, id: String) -> Texture2D:
	for ending in ENDINGS:
		var path := root.path_join(folder).path_join("%s.%s" % [id, ending])
		# In an exported game only the imported file exists, and FileAccess would say no.
		if not ResourceLoader.exists(path):
			continue
		var picture := ResourceLoader.load(path) as Texture2D
		if picture != null:
			return picture
	return null


static func rival(id: String, band: String) -> Texture2D:
	var portrait := find("rivals", "%s_%s" % [id, band])
	return portrait if portrait != null else find("rivals", "%s_%s" % [id, MIDDLING])


## Half as wide as the picture, or as high as it if that is less. In the middle from
## left to right, and a twentieth of the height from the top, or higher if it must.
static func face(portrait: Texture2D) -> AtlasTexture:
	if portrait == null:
		return null
	var whole := portrait.get_size()
	var side := minf(floorf(whole.x / 2), whole.y)
	var cut := AtlasTexture.new()
	cut.atlas = portrait
	cut.region = Rect2(
			floorf((whole.x - side) / 2), minf(floorf(whole.y / 20), whole.y - side), side, side)
	return cut

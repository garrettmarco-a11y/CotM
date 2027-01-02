class_name StoryPicture
extends TextureRect
## The picture of a story, across the top of a page. Spec: hub/specs/art-on-screen.md, 5.
##
## Put it in the page's scene as a TextureRect with this script, as the first child of
## the VBoxContainer that also has the title. Each time the page is shown, call
##
##     $Parts/Picture.show_story("origins", "urchin_city")
##
## with the folder and the name of the file. The picture is as wide as the container and
## HEIGHT high. It fills that place without being stretched, and what is too much is cut
## off equally on both sides, or above and below.
##
## If there is no such file, the picture is hidden. A container leaves no room and no gap
## for what is hidden, so the page is laid out as if this were not there. The same call
## takes away the picture that was there before. The node itself always stays.

const HEIGHT := 215


## Out of sight until there is something to show. Clicks and the wheel go to the page.
func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	custom_minimum_size = Vector2(0, HEIGHT)
	hide()


func show_story(folder: String, id: String) -> void:
	texture = Art.find(folder, id)
	visible = texture != null

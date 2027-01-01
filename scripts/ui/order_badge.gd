class_name OrderBadge
extends PanelContainer
## One Order's badge: its two letters on a plate, or its full name if the caller
## gives one. Section 3.1 of hub/specs/play-screen.md.


## May be called at any time, also before the badge is in the tree.
func show_order(order: String, full_name: String = "") -> void:
	var style := OrderStyle.of(order)
	# The plate is local to the scene, so no other badge changes with it.
	var plate: StyleBoxFlat = get_theme_stylebox("panel")
	plate.bg_color = style["plate"]
	plate.border_color = OrderStyle.EDGE
	var label: Label = $Text
	label.text = style["letters"] if full_name == "" else full_name
	label.add_theme_color_override("font_color", style["ink"])
	# A container sizes the badge itself. Elsewhere it would stay as wide as the
	# longest name it has shown.
	if is_inside_tree() and not get_parent() is Container:
		reset_size()

class_name OrderStyle
extends RefCounted
## The colours and letters of the six Orders, and the other colours of the screen:
## section 3.1 of hub/specs/play-screen.md. Scripts take every colour from here.
## Controls get the same colours from assets/ui/theme.tres.

const PANEL := Color("#23252B")
const BACKGROUND := Color("#17181C")
const TEXT := Color("#ECE8DE")
const QUIET_TEXT := Color("#A9ABB2")
const WARNING := Color("#F0B35A")
## The edge of every plate, so that black stands out from the panels.
const EDGE := Color("#C9C3B4")

const DARK_INK := Color("#14151A")
const LIGHT_INK := Color("#FFFFFF")

const ORDERS := {
	"indago": {"plate": Color("#D9A92F"), "ink": DARK_INK, "letters": "In"},
	"verum": {"plate": Color("#F4F1E8"), "ink": DARK_INK, "letters": "Ve"},
	"ars": {"plate": Color("#2C7A48"), "ink": LIGHT_INK, "letters": "Ar"},
	"vendex": {"plate": Color("#0B0B0D"), "ink": LIGHT_INK, "letters": "Vx"},
	"aedilis": {"plate": Color("#8E9297"), "ink": DARK_INK, "letters": "Ae"},
	"rutilis": {"plate": Color("#B3312C"), "ink": LIGHT_INK, "letters": "Ru"},
}


## The `plate`, `ink` and `letters` of an Order. An unknown id is reported, and
## shown as it is in the ordinary colours.
static func of(order: String) -> Dictionary:
	if not ORDERS.has(order):
		push_error("OrderStyle: no Order '%s'" % order)
		return {"plate": PANEL, "ink": TEXT, "letters": order}
	return ORDERS[order]

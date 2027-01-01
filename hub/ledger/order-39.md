# Order 39: Screen: title, origins, scenes and the choice of an Order

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/play-screen.md (2.1, 2.2, 3.1, 3.2, 4.3, 5.1, 5.2, 12.1 to 12.3, 12.5), with hub/specs/wizard-and-origins.md (W6, W7, O1 to O3)

## Goal
The four pages that lead from launch to a finished wizard exist, each as a scene that can be shown alone: `title_page`, `origin_page`, `scene_page` and `order_page`. The main scene that places them comes in a later order.

Settled for these pages:
- Each has `present(picture: Dictionary)` and `signal command(id: String, args: Array)`. The picture has the keys of 12.3 and `library`, a `Library`. `setup` is what `OriginFlow.read` gives.
- The picture may have `typed_name`, the name typed so far. The title shows it if it is there, and otherwise `setup.default_name`.
- **Begin** sends `begin` with the typed text. **Back** on the origin page sends `back` with no arguments. **Quit** sends `quit`. The main scene handles these three.
- Choosing an origin sends `choose_origin` with `typed_name` and the origin's id. The others send `choose`, `continue_origin` and `choose_order`, as in 12.3.
- `scene_page` shows the closing text and Continue when `setup.step` is `after`.
- What each Order gives is written from the numbers in `Balance`.
- Controls that are a way forward are in the node group `forward` (4.3).
- Scripts name no class of `scripts/sim/` except `Balance` (check M1). Names and texts come from `Library`, amounts from `Words`. Phrases that only one page uses are in its own script.
- A name is shown as plain text, never as markup.

## Scope
New files only: `scenes/ui/title_page.tscn`, `scenes/ui/origin_page.tscn`, `scenes/ui/scene_page.tscn`, `scenes/ui/order_page.tscn`, their scripts of the same names in `scripts/ui/`, `tests/test_ui_title_page.gd`, `tests/test_ui_origin_page.gd`, `tests/test_ui_scene_page.gd`, `tests/test_ui_order_page.gd`, and the `.uid` files Godot makes for them. Other orders are being built at the same time, so change nothing else, `library.gd`, `words.gd` and the theme included.

## Done when
- The import and the tests in the top-level README pass, M1 and the font check included.
- Tests may make the picture with `Fixtures.data`, a `GameState` and `OriginFlow`. They do not use `Game`, `GameView`, `Season` or `Actions`, which are being built at the same time.
- D1 of 5.2, as far as these pages go: with `Ada` typed, Begin sends `begin` with `Ada`; the title shown again with `typed_name` `Ada` has it in the field. An empty field can be sent. The field takes no more than `NAME_MAX_LENGTH` characters.
- D2, without the Agenda page: a test goes through both origins with `OriginFlow`, shows each page, and finds the texts of the data with tokens replaced, and the closing text where there is one.
- D4: at each scene the words on each choice name the trait and amount that choosing it raises.
- The order page shows three Orders with badge, full name and what each gives: Indago a die on Magery, Ars one more Æther when gathering, Aedilis two more Apprenti.
- For each page, a test calls `present` twice with one picture and finds the same texts, then with another picture and finds nothing left of the first.
- With the longest text in the data, no control is wider than the page and everything in the foot is in sight, at 1280 by 684 for `title` and `origin` and at 660 by 684 for the other two. Long text scrolls in the body.
- Every enabled button can be reached with Tab, and each sends its command once when clicked through the window.

# Order 24: Screen: window, theme, font check, Order badges, and tests that can wait for a frame

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/play-screen.md (2.1, 2.2, 3.1, 3.4, 11, 12.1, 12.5)

## Goal
The look that every page shares is in place, and the test runner can test scenes. The main scene keeps its placeholder for now.

- **`tests/run_tests.gd`:** the two changes of 12.5. It waits for one `process_frame` before the first test, and calls each test with `await`. Its output, the way it counts and its exit codes stay as they are, and every existing test works unchanged.
- **`project.godot`:** the window and scaling settings of 2.1, the background colour of 3.1 as the default clear colour, and the theme as `gui/theme/custom`. `run/main_scene` and the game's name stay as they are. The window's minimum size is set by the main scene in a later order.
- **`assets/ui/theme.tres`:** body text 16 units high. Panels, text, and a clearly visible frame for the control in focus, in the colours of 3.1. It has these type variations of `Label` for later pages: `SideLabel` (14 units), `QuietLabel` (quieter text), `WarningLabel` (warnings) and `TitleLabel` (larger). Nothing is smaller than 14. It uses the engine's default font, unless the font check fails; then do as section 11 says.
- **`scripts/ui/order_style.gd`**, `class_name OrderStyle`: for each of the six Orders the plate colour, the ink and the two letters of 3.1, and the other colours listed there, as the one place for them in scripts.
- **`scenes/ui/order_badge.tscn`** with `scripts/ui/order_badge.gd`: one Order's badge, a plate with an edge of 1 unit and the two letters in the Order's ink. Given a full name by its caller, it shows that name on the plate instead. It has a function `show_order(order: String, full_name: String = "")`, which may be called again at any time. It does not look names up, because `library.gd` is being built by another order at the same time.

## Scope
`tests/run_tests.gd`, `project.godot`, and new files: `assets/ui/theme.tres`, `scripts/ui/order_style.gd`, `scripts/ui/order_badge.gd`, `scenes/ui/order_badge.tscn`, `tests/test_ui_font.gd`, `tests/test_ui_order_badge.gd`, `tests/test_ui_theme.gd`, the `.uid` files Godot makes, and a font in `assets/fonts/` only if the font check fails. Other orders are being built at the same time, so change nothing else. Leave `scenes/main.tscn`, `scripts/main.gd`, `scripts/counter.gd` and `tests/test_counter.gd` alone.

## Done when
- The import and the tests in the top-level README pass, with every earlier test still run and counted.
- A test that adds a scene to the root, waits a frame with `await` and then finds that its `_ready` has run passes. In a throwaway copy, a test that fails after an `await` is counted as failed and gives exit code 1.
- B1 and B2 of 3.4 exist and pass, with the contrast worked out by the WCAG formula in the test.
- K1 and K2 of section 11 exist and pass. K1 reads the folders `assets/data/`, `scripts/ui/` and `scenes/` when it runs, subfolders included, so that it guards later files too. This covers the font part of D4g in `challenges.md`.
- A test shows each of the six badges, with letters and with a full name, and reads the text, the plate colour and the ink. Showing another Order in the same badge leaves nothing of the first.
- A test reads the window settings of 2.1 from `ProjectSettings`, and the font sizes from the theme.
- The game still launches to the placeholder scene without an error.

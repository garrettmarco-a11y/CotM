# Order 50: Screen: the main scene and the session, in place of the placeholder

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/play-screen.md (2, 4, 5, 6.1, 10, 12), with hub/specs/rules-code.md (5, 7)

## Goal
The game launches to its title and can be played. `scenes/main.tscn` places the merged pages and panels, `scripts/ui/session.gd` is the one link to the rules, and the placeholder is gone.

**`scripts/ui/session.gd`** makes the generator and the game, passes on commands, keeps the pages that wait to be read, and gives the picture of 12.3. Settled:
- It loads the data once with `GameData.load_all`, then `endings.json` with `EndingData`, and gives all faults together. For tests it can be given replaced texts for the files, as `GameData.load_all` can, `endings` included.
- It has `use_game(game)` for tests (12.5).
- Besides the keys of 12.3 the picture has the following, which the merged pages read: `library`; `typed_name`, once a name was typed; `faults`; `page_from`, the place in `view.log` of the first of `page_entries`; `added_from`, which is `Game.log_from()`. The main scene adds `card` for a rival's card.
- After each accepted command the pages come from `Pages.after`. `next_page` goes to the next one. If a command is refused, the page is shown again.
- Seeds are as in section 10: `-- --seed=123`, one more for each later game, and the seed is written to the output.
- The files in `scripts/ui/` must not contain `snapshot(`, `secret_log`, `rng_state`, `_state`, `GameState` or `secret_entries` (F6, and Q16 of `rules-code.md`).

**`scenes/main.tscn`** with **`scripts/ui/main.gd`**: the frame of section 2. Settled:
- It handles `begin`, `back`, `quit`, `next_page`, `start_over`, `open_card` and `close_card`, and passes the other commands to the session.
- The sizes of the pages are those they were built for: `title`, `origin` and `fault` 1280 by 684; `scene`, `order` and `agenda` 660 by 684 beside the wizard panel; the council and tribunal pages and their results 660 by 544; every other page 660 by 492 under the strip of seats.
- `ending` keeps the side panels and the log, as 9.1 says.
- Opening or closing a rival's card does not present the page again, so an open roll panel stays as it is. The card closes when a command changes the game.
- On starting over the log is made small with its `make_small()`.
- When a page changes, the focus goes to something in the new page, so that the keyboard alone is enough.
- **The actions page** is being built at the same time as `scenes/ui/actions_page.tscn`, with `present` and `command` like the others. It shows both `actions` and `action_result`. Pages are loaded by their path when the main scene becomes ready. If that one file is not there yet, the place of the page stays empty and nothing else fails. Do not make a stand-in. Your tests must pass both with and without that file: where a test has to get past the actions, it has the session carry out `end_actions`.

**The placeholder** goes with this order, although 12.2 leaves it to one of its own, because the new main scene is what makes it unused: delete `scripts/main.gd`, `scripts/counter.gd`, `tests/test_counter.gd` and their `.uid` files. `README.md` still speaks of it; the owner changes that.

## Scope
New files: `scripts/ui/session.gd`, `scripts/ui/main.gd`, `tests/test_ui_session.gd`, `tests/test_ui_main.gd`, and the `.uid` files Godot makes for them. Changed: `scenes/main.tscn`, and `project.godot` if the window's smallest size needs it. Deleted: the placeholder files named above. A fault in a merged page or panel that shows only when it is placed may be repaired in that file and its test, and is named in the report. Other orders are being built at the same time, so leave alone everything in `scripts/sim/`, the files named `actions_*`, `roll_panel.gd` and its test, `assets/`, and every other test file.

## Done when
- The import and the tests in the top-level README pass, M1, M2 and the font check included. `godot --headless --quit-after 60` starts the game without an error.
- No file outside `hub/`, `factory/` and `README.md` mentions `Counter` or the placeholder's `scripts/main.gd`.
- These checks of `play-screen.md` exist and pass through the main scene, each found by its id: A1, A3, A7, C2, C3, C4, D1, D2, D3, D5, J3 and J4. In J3 the open roll panel is that of an event. F6 exists and passes.
- A test plays from the title to an ending by clicking enabled buttons through the window, except that it may have the session end the actions. At every other moment a button in the group `forward` is in sight and enabled.
- A test opens a rival's card while a roll panel is open, closes it, and finds the roll panel and the chosen boosts as they were.
- A test starts two sessions with the same seed, sends both the same commands, and finds equal pictures.
- A test shows that making a picture changes neither the state nor the generator.
- On the first page after each command, what the top bar and the side panels show is what the rules say now, and the season and step are those of the page.
- C5, C6, G3 to G5, H3, H5, J1, J2 and M3 to M5 are for a later order and are not missing.
- The report says how to start the game with a seed, and how long the whole test command takes.

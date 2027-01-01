# Order 47: Screen: the ending

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/play-screen.md (4.3, 9.1, 9.2, 9.4, 12.1 to 12.3, 12.5), with hub/specs/rivals.md (K2) and hub/specs/agendas.md (G8, G10)

## Goal
When the game is over, the player reads what became of the wizard and of each rival, with every Agenda revealed, and can start over. The page exists as the scene `ending_page`, which can be shown alone. The main scene that places it comes in a later order.

Settled for this page:
- It has `present(picture: Dictionary)` and `signal command(id: String, args: Array)`. The picture has the keys of 12.3 and `library`, a `Library`.
- Everything comes from `view`, whose fields are in `hub/specs/rules-code.md` 5.3: `ending`, `ending_season`, `wizard`, `agenda` and `rivals`, which after the game have `agenda`, `agenda_kind` and `plan`. Texts come from `Library`.
- The Agenda turned down is the one of `view.agenda.offered` that is not `view.agenda.id`.
- The region of Imperium is read from the `agenda_completed` entry in `view.log`, and is never worked out.
- **Start over** sends `start_over` at once, without a question, and **Quit** sends `quit`. Start over is in the node group `forward` (4.3).
- The secret log is not shown or read.
- The script names no class of `scripts/sim/` except `Balance` (check M1). Phrases that only this page uses are in its own script. The texts of `endings.json` stand in no script or scene (H8).
- A name is shown as plain text, never as markup.

## Scope
New files only: `scenes/ui/ending_page.tscn`, `scripts/ui/ending_page.gd`, `tests/test_ui_ending_page.gd`, and the `.uid` files Godot makes for them. Other orders are being built at the same time, so change nothing else, `library.gd`, `words.gd` and the theme included.

## Done when
- The import and the tests in the top-level README pass, M1 and the font check included.
- Tests make the picture from `Fixtures.state`, `GameState.finish`, `Agenda.public_part` and `Rivals.public_part`. They do not use `Game`, `GameView`, `Season` or `Actions`, which are being built at the same time.
- H3 of 9.4, for this page: each of the four endings gives its title and text, all four Agendas are named with their holders, and each rival's plan is as in the state. Reaching the endings through the whole screen is for a later order.
- H4 exists and passes: each rival, finished and not, with each of the three Agendas left, has the right text, Agenda and number.
- H6 exists and passes: with `imperium` completed in `roth` the page has `It is Roth.` Another completed Agenda names no region.
- Tests cover an Agenda with no step done, with some, and with all steps done but not completed, and which rival had the Agenda that was turned down.
- A test calls `present` twice with one picture and finds the same texts, then with another ending and finds nothing left of the first.
- At 660 by 492, with a name of 24 letters `W` and the longest texts in the data, no control is wider than the page, the text scrolls, and Start over and Quit are in sight.
- Both buttons can be reached with Tab, and each sends its command once when clicked through the window.

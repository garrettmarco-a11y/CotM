# Order 46: Screen: how a season begins and how it ended

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/play-screen.md (2.3, 4.1, 4.3, 6.2, 6.8, 6.10, 8, 12.1 to 12.3, 12.5), with hub/specs/rivals.md (S5, K3, K4)

## Goal
The two reading pages between seasons exist, each as a scene that can be shown alone: `income_page`, which tells what Income brought, and `rivals_page`, which tells what could be seen of each rival at the end of a season. The main scene that places them comes in a later order.

Settled for these pages:
- Each has `present(picture: Dictionary)` and `signal command(id: String, args: Array)`. The picture has the keys of 12.3 and `library`, a `Library`.
- Both read `page_season` and `page_entries`. The picture of a reading page has one more key, `page_from`: the place in `view.log` of the first of `page_entries`. So a line is `LogLines.line(library, view.log, page_from + i)`. The session will supply it; tests set it by hand. `page_entries` may be empty, and the page is then shown all the same.
- The Income page says that there is no motion if `view.scrutiny.sitting` is true.
- The lead that passed from one to another is read from `leader_from` and `leader_to` in `arenas`, and is left out once the game has ended.
- A rival's completed Agenda is told with its title and its `completed.rival` text from `Library`.
- The page never says why a rival invested, that anything was left out, or how a plan is going.
- Continue sends `next_page`. It reads **To the Council** on the Income page, and **See how it ends** if `ends_next` is true. It is in the node group `forward` (4.3).
- Scripts name no class of `scripts/sim/` except `Balance` (check M1). Phrases that only one page uses are in its own script.

## Scope
New files only: `scenes/ui/income_page.tscn`, `scenes/ui/rivals_page.tscn`, `scripts/ui/income_page.gd`, `scripts/ui/rivals_page.gd`, `tests/test_ui_income_page.gd`, `tests/test_ui_rivals_page.gd`, and the `.uid` files Godot makes for them. Other orders are being built at the same time, so change nothing else, `library.gd`, `words.gd`, `log_lines.gd` and the theme included.

## Done when
- The import and the tests in the top-level README pass, M1 and the font check included.
- Tests may make pictures from `Fixtures.state` and the merged rule classes, such as `Income`, `RivalTurn` and `ArenaReport`. They do not use `Game`, `GameView`, `Season` or `Actions`, which are being built at the same time.
- E17 of 6.10 exists and passes, with the faces of S5 in `rivals.md` given to `RivalTurn.act` and `RivalTurn.scheme`, and the start of the next season made with `arenas.begin_season()`.
- A test runs Income with each Stance and with a gain lost at a limit, and finds every number that changed, in the order of the log.
- Tests cover a season in which no rival did anything that shows, unused Influence that was lost, an opportunity that left the table, a tribunal that comes next, and the last season, where the page does not speak of the season after.
- No text of the page names an Agenda that the public log does not name, or mentions a plan.
- For each page, a test calls `present` twice with one picture and finds the same texts, then with another picture and finds nothing left of the first.
- At 660 by 492, with the longest text in the data and all three rivals finishing at once, no control is wider than the page, the text scrolls and Continue is in sight.
- Continue can be reached with Tab, and sends `next_page` once when clicked through the window.

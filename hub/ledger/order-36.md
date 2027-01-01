# Order 36: Screen: which page comes next, the top bar and the fault page

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/play-screen.md (2.2, 4.1 to 4.4, 5.1, 12.1 to 12.3, 12.5)

## Goal
The screen can work out which pages follow a command, and has its top bar and the page for faulty data. The main scene and the session come in a later order, once the rules can be played.

**`scripts/ui/pages.gd`**, `class_name Pages`, without a scene: `static func after(entries: Array, from: int, view: Dictionary) -> Array[Dictionary]`.
- `entries` is the whole public log, `from` the number of entries before the command, and `view` what `view()` gives (`rules-code.md` 5.3).
- It returns the reading pages in order, then the choice page if the game goes on, by the two tables in 4.1. Each is `{page, page_season, page_entries, ends_next}`.
- `page_entries` holds the added entries with the season and step that the page tells of. For `opportunity` and `ending` it is the one entry that brought the page. For a choice page it is empty.
- `rivals` is shown even if no entry tells of it. Its season is then the one before the new `stance`, or that of the `ending`.
- A `vote` in the step `actions` is the Grand Councilor vote and brings no `council_result`. A `challenge_done` in the step `actions` is an opportunity taken and brings no `event_result`.
- Before an origin is chosen it gives `title`. Moving between `title` and `origin` is for the main scene.
- An offer is open when `setup.step` is `done` and no Agenda is chosen. A tribunal sits when `view.scrutiny.sitting` is true.

**`scenes/ui/top_bar.tscn`** with `scripts/ui/top_bar.gd`: the top bar of 2.2, with the question before starting over. Season and step are those of the page shown. The numbers are those of `view`. On setup pages it shows only Start over.

**`scenes/ui/fault_page.tscn`** with `scripts/ui/fault_page.gd`: lists every message and has **Quit**. A long list scrolls, and Quit stays in sight.

Both scenes have `present(picture: Dictionary)` and `signal command(id: String, args: Array)`, as 12.1 says. Three things the spec leaves open are settled here for all later pages:
- The picture has a key `library` with the `Library`, for pages that show names.
- For the fault page the picture has a key `faults`, a list of messages.
- Quit sends the command `quit`. The main scene closes the game.

Start over, once confirmed, sends `start_over`. Asking and going back send nothing. Buttons that are a page's way forward are in the node group `forward` (4.3). Use the theme and its variations, `Words.step`, and `Balance` for numbers that never change. Name no other class of `scripts/sim/` (check M1).

## Scope
New files only: `scripts/ui/pages.gd`, `scripts/ui/top_bar.gd`, `scripts/ui/fault_page.gd`, `scenes/ui/top_bar.tscn`, `scenes/ui/fault_page.tscn`, `tests/test_ui_pages.gd`, `tests/test_ui_top_bar.gd`, `tests/test_ui_fault_page.gd`, and the `.uid` files Godot makes for them. Other orders are being built at the same time, so change nothing else. Leave the main scene and the placeholder alone.

## Done when
- The import and the tests in the top-level README pass, M1 and the font check included.
- C1 of 4.4 exists and passes: each row of both tables in 4.1, with hand-made entries, gives the pages named, in that order.
- C2, C3 and C4 exist and pass with hand-made entries and views. Playing them through the real rules is for a later order.
- Tests cover an expulsion, a completed Agenda by roll and by the Grand Councilor vote, and both endings when time runs out. `ends_next` is true only for the page just before `ending`.
- A test shows that `Pages.after` leaves what it was given unchanged.
- For each of the two scenes, a test calls `present` twice with the same picture and finds the same texts, then with another picture and finds nothing left of the first.
- For the top bar at 1280 by 36, tests show that all its parts fit inside with every number at its highest, that the present step is marked, and that Start over followed by Go on playing sends nothing, while Start over twice sends `start_over` once.
- For the fault page, a test with 40 long messages finds every message in the page and Quit inside the page's area at 1280 by 720.
- Every enabled button in sight can be reached with Tab.

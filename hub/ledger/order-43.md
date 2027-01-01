# Order 43: Screen: a rival's card, and the log

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/play-screen.md (2.2, 3.1, 7.3, 7.4, 8, 12.1 to 12.3, 12.5), with hub/specs/rivals.md (K1, K2, K4, D1, D3)

## Goal
The card that shows one rival and what is known of them, and the log along the bottom, exist, each as a scene that can be shown alone: `rival_card` and `log_panel`. The main scene that places them comes in a later order.

**`scripts/ui/library.gd`** lacks three things and gets them, described in its comment at the top like the others:
- `rival_people(rival)`: the display name of the rival's people.
- `rival_home(rival)`: the name of where they are from, as it stands inside a sentence, or an empty text without an error if the data gives none.
- `agenda_kind(agenda)`: the kind's id from `agendas.json`, such as `scholarly`.

Settled for these scenes:
- Each has `present(picture: Dictionary)` and `signal command(id: String, args: Array)`. The picture has the keys of 12.3 and `library`, a `Library`.
- For the card, the picture has a key `card` with the rival's id. Close and Escape send `close_card` with no arguments. The main scene takes the card away.
- The card reads only what `view` gives of a rival: `agenda_kind`, `agenda` and, after the game, `plan`. It never works one of them out, and does not say so when only one Agenda is left possible.
- What the rival was seen to do comes from the public log in `view.log`.
- The log has one line for each public entry, by `LogLines.line`, under `LogLines.heading`. It jumps to the newest line when one is added. It adds only the new lines if the log has only grown, and is built afresh if it is another log.
- **Larger** and **Smaller** are the panel's own. It changes its height between 140 and 420 by moving its upper edge, and sends nothing. It has a function `make_small()`, which the main scene will call when a new game starts.
- Scripts name no class of `scripts/sim/` except `Balance` (check M1). Phrases that only one scene uses are in its own script.

## Scope
New files: `scenes/ui/rival_card.tscn`, `scenes/ui/log_panel.tscn`, `scripts/ui/rival_card.gd`, `scripts/ui/log_panel.gd`, `tests/test_ui_rival_card.gd`, `tests/test_ui_log_panel.gd`, and the `.uid` files Godot makes for them. Changed: `scripts/ui/library.gd` and `tests/test_ui_library.gd`, only for the three functions above. Other orders are being built at the same time, so change nothing else, `words.gd`, `log_lines.gd` and the theme included.

## Done when
- The import and the tests in the top-level README pass, M1 and the font check included.
- Tests read the three new functions for every rival and every Agenda in the shipped data, a rival without a home included.
- Tests may make the picture from `Fixtures.state` and the merged rule classes, such as `Rivals.public_part`. They do not use `Game`, `GameView`, `Season` or `Actions`, which are being built at the same time.
- F4 of 7.4 exists and passes: each row of the table in 7.3, and K1a to K1i of `rivals.md`. For K1i the card of `rutilis` says nothing learned.
- F5, for the card: two states that differ only in a hidden Agenda or in the plan give the same texts.
- F7 exists and passes: a rival's investments in seasons 1, 2 and 3 are three lines in that order.
- A test shows the card of the rival who would scheme now, of one who would not, of one who has finished, and of each after the game.
- For the log, a test with entries of seasons 0, 1 and 2 finds as many lines as entries, each equal to `LogLines.line`, under the right headings. Another adds entries and finds the newest line in sight. A log of 400 entries works.
- The log's lower edge stays where it is when it gets larger and smaller, and `make_small()` brings it back to 140.
- For each scene, a test calls `present` twice with one picture and finds the same texts, then with another picture and finds nothing left of the first.
- The card fits in 660 by 544 with the longest texts in the data; what is longer scrolls down and Close stays in sight. Neither scene scrolls sideways.
- Every button can be reached with Tab.

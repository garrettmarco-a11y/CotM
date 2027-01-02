# Order 67: Badges: the emblem of each Order, and its name on hover or focus

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/art-on-screen.md (2, 4.3, 11.1 to 11.3; this is order 3 of 11.2), with hub/specs/play-screen.md (2.2, 3.1, 6.1, check A4)

## Goal
Every Order badge shows its Order's emblem, tinted in the badge's ink, at the size section 2.1 gives for its place. Wherever a badge stands without its Order's name, hovering over it or giving it the focus shows a small tag with the whole name, as in 2.2. Without the emblem's file, the two letters are shown as today.

- `order_badge.tscn` and `order_badge.gd` get the emblem, the setting `emblem_size` (16 unless the place says otherwise), the tag, and `say_name(full_name, asked)`, where `asked` is the control that takes the hover and the focus: the badge itself, or the button of a rival's seat.
- Each place in the table of 2.1 sets its size, and each place in the table of 2.2 sets its name. The full name comes from the library, as every other name does.
- `main.gd` passes over badges when it chooses the first control to have the focus, on a page and on a card.
- On `stance`, a badge in the warning that gets the focus brings the top of the page into sight.

Keep in mind:
- Find the emblem with `Art.find("orders", order)` from `scripts/ui/art.gd`. No other script may name a picture file or `assets/art` (PF7 checks this).
- With an emblem, the letters' label stays, with its text, and has `self_modulate.a = 0`. It is not hidden. Present tests read these letters.
- A plate with an Order's whole name has no emblem, no tag, and does not take the focus.
- The badge is a `PanelContainer` inside other containers, some of which scroll and cut off what is outside them. The tag must not be placed or cut by any of these, and must not change the size of anything.
- The arenas heading and the tribunal's sides make new badges each time they are shown. No tag may be left behind when its badge goes, or when the page changes.
- Badges beside their Order's name (the Order rows of the arenas panel, the cards on `order`) do not take the focus and show no tag.
- Clicking a badge in a rival's seat still opens that rival's card, once.
- The number icons, portraits, faces, story pictures and backgrounds are later orders. Do not add them, and do not make the changes to gaps and widths in 3.1 and 6.2 of the spec.

## Scope
Changed:
- `scenes/ui/`: `order_badge.tscn`, `vote_table.tscn`, `rival_card.tscn`, `ending_page.tscn`
- `scripts/ui/`: `order_badge.gd`, `seats.gd`, `arenas_panel.gd`, `wizard_panel.gd`, `vote_table.gd`, `rival_card.gd`, `ending_page.gd`, `order_page.gd`, `stance_page.gd`, `main.gd`
- `tests/`, only as the rows for order 3 in 11.3 say: `test_ui_agenda_page.gd`, `test_ui_council_page.gd`, `test_ui_roll_panel.gd`, `test_ui_seats.gd`, `test_ui_stance_page.gd`

New: `tests/test_ui_badge_names.gd` and its `.uid` file.

No other present test is changed. If another one fails, the fault is in this order's work. Change no game text, rule or number, no picture, and nothing in `hub/`.

## Done when
- The import and the tests in the top-level README pass, and their output is in the report.
- EM1 to EM8 of `art-on-screen.md` exist in `tests/test_ui_badge_names.gd`, each found by its id, and pass.
- EM1 and EM2 go through all six Orders and every row of the table in 2.1, and check the emblem's size and colour. An Order that the game can never show at a place may be given to the badge there directly.
- EM3 compares all 15 pairs of emblems at 16 by 16. If a loaded texture gives no image in a headless run, the test may read the SVG file itself.
- EM4 goes through every row of the table in 2.2, with the mouse and with the focus, with the real files and without.
- EM5 passes at all five window sizes of check A1, and shows that no other control moves when a tag appears.
- EM6 covers every page and a rival's card.
- A test shows that Enter and Space on a badge that has the focus send no command.
- Every test that uses `ArtFixtures.begin()` also calls `end()`, also when it fails.
- Each change to a present test is one that 11.3 names for order 3, and what the test proves is the same. The report lists these changes.
- `git diff --stat` and `git status` show only files in the scope, and no picture file.
- EM9 and EM10 are for a person and are done after the last order of the stage. The report says that they were not done.

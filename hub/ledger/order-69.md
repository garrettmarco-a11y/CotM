# Order 69: Number icons in the top bar and the wizard panel

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/art-on-screen.md (3, 3.1, 3.2, 4.3, 11.1 to 11.3; this is order 4 of 11.2), with hub/specs/play-screen.md (2.1 to 2.3, 7.1, 9.4)

## Goal
In the top bar, actions left, Influence and Scrutiny each have their icon before the word. In the wizard panel, the five Backgrounds and Scrutiny do. The words stay as they are. Without the files, each word begins where its icon would have begun.

- Use `NumberIcon.put(label, id)` from `scripts/ui/number_icon.gd`. Its comment says how. The ids are `actions`, `influence`, `scrutiny`, `aether`, `allies`, `apprenti`, `prestige`, `resources`.
- Make the changes to gaps in the wizard panel that 3.1 gives: 12 to 6 between the two columns of Backgrounds, 6 to 5 between the panel's parts. The label of `apprenti` may wrap.

Keep in mind:
- Each icon has the colour of its word and is 16 by 16.
- Icons stand only at the places in the table of section 3. The Agenda part, the warning, the Stance and the traits get none.
- The `apprenti` icon is not dimmed when some are busy.
- The number of nodes does not change during play (J4 of `play-screen.md`).
- No script but `art.gd` may contain `assets/art`, `.svg`, `.png` or `.webp`, not even in a comment (PF7).
- Three other orders are built at the same time: the rivals' seats and card, the story pages, and the backgrounds of `title` and `council`. Do not touch their files. The icons in the seats and on the card belong to the first of them.

## Scope
Changed: `scripts/ui/top_bar.gd`, `scenes/ui/wizard_panel.tscn`, `scripts/ui/wizard_panel.gd`.
New: `tests/test_ui_number_icons.gd` and its `.uid` file.

No present test is changed (11.3). If one fails, the fault is in this order's work. Change no game text, rule or number, no picture, and nothing in `hub/`. If `number_icon.gd` seems to have a fault, do not change it, because another order uses it at the same time: say so in the report.

## Done when
- The import and the tests in the top-level README pass, and their output is in the report.
- NI1 to NI4 of `art-on-screen.md` exist in `tests/test_ui_number_icons.gd`, each found by its id, and pass, as far as they concern the top bar and the wizard panel.
- NI1 covers all nine icons here (three in the top bar, six in the panel) and checks size, colour, place beside the word, and that the word is unchanged.
- NI2 does the same without files, with `ArtFixtures.begin()` and `end()`. `end()` is also called when the test fails.
- NI3 for the top bar: with its widest content, for each of the player's three Orders, at 1280 by 720, with and without files, it is one line and at most 1280 wide.
- NI4: with every Background at 10, 10 busy Apprenti, a lasting gain and a name of 24 `W`, nothing in the panel is wider than 254. Without a warning and with the default name the panel does not scroll.
- A test shows that presenting the same part again adds no node.
- `git diff --stat` and `git status` show only files in the scope, and no picture file.
- The report says that NI5 belongs to the last order of the stage, that NI6 is for a person after it, and that neither was done. It also says that seats and card are left to the other order.

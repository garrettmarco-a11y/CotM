# Order 70: Rivals: portrait on the card, face in the seat, and the icons of both

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/art-on-screen.md (3, 3.1, 3.2, 4.3, 6, 11.1 to 11.3; this is order 5 of 11.2), with hub/specs/play-screen.md (2.1, 2.2, 6.1, 7.3, 9.4)

## Goal
When the file of a rival's portrait is there, their card shows the portrait and their seat shows the face cut from it. When it is not, card and seat have today's layout, with the number icons added.

- **Card:** the portrait as in 6.3, 160 by 200, at the left under the head, staying while the text scrolls. Regard, Evidence and Influence in the table of numbers have their icons, in the colour of the words there.
- **Strip with no portrait for any rival:** as in 3.1, text at 16, with the `regard` icon before `Regard` and the smaller gaps given there.
- **Strip with at least one portrait:** as in 6.2. All text in the strip is 14. A rival with a face has it at the left, 44 by 44, with the badge on its lower left corner, the name and `×2` on line 1, and Regard without an icon on line 2. A rival without one keeps badge, name, and Regard with its icon.
- Use `Art.rival(id, band)` and `Art.face(portrait)` from `scripts/ui/art.gd`, with the band that `view` gives, and `NumberIcon.put(label, id)` from `scripts/ui/number_icon.gd`. `put(label, "")` takes an icon away.

Keep in mind:
- Card and seat always use the same file. Ask for it each time they are shown, because the band can change and a rival can lose or gain their picture between two calls of `present`.
- Present tests find labels and badges by their paths, such as `Lines/Parts/First/Badge` in a seat and `Parts/Body/Lines` in the card. Keep these paths valid in every layout that a present test opens.
- The badge in a seat still says its Order's name when the seat is hovered over or has the focus (2.2), also when it lies on a face. A click on the face or on the badge opens the card, once.
- The number of nodes does not change during play (J4 of `play-screen.md`).
- No portrait exists in the repository. None is made or committed.
- No script but `art.gd` may contain `assets/art`, `.svg`, `.png` or `.webp`, not even in a comment (PF7).
- Three other orders are built at the same time: the icons of top bar and wizard panel, the story pages, and the backgrounds of `title` and `council`. Do not touch their files.

## Scope
Changed: `scenes/ui/seats.tscn`, `scripts/ui/seats.gd`, `scenes/ui/rival_card.tscn`, `scripts/ui/rival_card.gd`, and `tests/test_ui_seats.gd` only as the row for order 5 in 11.3 says (`_open` calls `begin()`, `_close` calls `end()`).
New: `tests/test_ui_rival_pictures.gd` and its `.uid` file.

No other present test is changed. If one fails, the fault is in this order's work. Change no game text, rule or number, no picture, and nothing in `hub/`. If `art.gd`, `number_icon.gd` or `order_badge.gd` seems to have a fault, do not change it, because other orders use it at the same time: say so in the report.

## Done when
- The import and the tests in the top-level README pass, and their output is in the report.
- RP1 to RP7 and RP9 of `art-on-screen.md` exist in `tests/test_ui_rival_pictures.gd`, each found by its id, and pass. RP8 is already in `tests/test_ui_art.gd` and still passes.
- NI1 to NI3 for the seats and the card are in the same file, each found by its id, and pass.
- The stand-ins are 640 by 800, each file in a colour of its own, made with `ArtFixtures`. Every test that calls `begin()` calls `end()`, also when it fails.
- RP6 passes for the player in each of the three Orders, with Regard -3 and a second vote for all three rivals, at the five window sizes: the strip is at most 660 wide on the smallest layout and 52 high, and nothing overlaps but badge and face.
- RP7 covers all three bands and shows that card and seat agree.
- A test shows the strip and the card with portraits, then the same ones without, and finds the layout without pictures again, with no node added.
- `git diff --stat` and `git status` show only files in the scope, and no picture file.
- RP10 and NI6 are for a person and are done after the last order of the stage. The report says that they were not done.

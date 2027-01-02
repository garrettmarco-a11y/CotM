# Order 72: Backgrounds behind the title page and the council page

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/art-on-screen.md (4.3, 7, 11.1 to 11.3; this is order 7 of 11.2), with hub/specs/play-screen.md (2.1, 2.2, 3.1, 5.1, 6.3, 9.4)

## Goal
When `title/background` is there, the title page shows it behind everything. When `places/council` is there, `council` and `council_result` do. A veil between picture and text keeps the text readable. When the file is missing, there is no picture and no veil, and the page has its panel as today.

- New `scripts/ui/backdrop.gd`, class `Backdrop`: the picture, which covers the page and is never stretched, and the veils over it, in `#17181C` with alpha 0.86 (7.2). It is a `Node2D` and the page's first child, so that the page, which is a container, gives it no place among its parts. A comment at its top says how to use it.
- `title` has two veils: one behind the title, `Your wizard's name` and the field, 24 larger on every side, and one behind Begin and Quit, 8 larger.
- `council` and `council_result` have one veil over the whole picture. Picture and veil take the place of the page's own panel.
- The picture is found with `Art.find(folder, id)` from `scripts/ui/art.gd`, each time the page is shown.

Keep in mind:
- Veils and picture follow when the window changes its size while the page is open, and when the contents move.
- Nothing in the backdrop takes mouse clicks or lies over a control.
- `tribunal` and `tribunal_result` have no background. `tribunal_page.gd` uses functions of `council_page.gd`: a change to these must not give it one.
- Top bar, strip, side panels and log keep their own background.
- The number of nodes does not change during play (J4 of `play-screen.md`).
- No background exists in the repository. None is made or committed.
- No script but `art.gd` may contain `assets/art`, `.svg`, `.png` or `.webp`, not even in a comment (PF7).
- Three other orders are built at the same time: the icons of top bar and wizard panel, the rivals' seats and card, and the story pages. Do not touch their files.

## Scope
Changed: in `scenes/ui/` and `scripts/ui/`: `title_page` and `council_page`, each `.tscn` and `.gd`.
New: `scripts/ui/backdrop.gd`, `tests/test_ui_backdrops.gd`, and their `.uid` files.

No present test is changed (11.3). If one fails, the fault is in this order's work. Change no game text, rule or number, no picture, and nothing in `hub/`.

## Done when
- The import and the tests in the top-level README pass, and their output is in the report.
- BG1 to BG6 of `art-on-screen.md` exist in `tests/test_ui_backdrops.gd`, each found by its id, and pass.
- BG1 and BG2 compare the place and size of every control with and without the picture, and find them the same.
- BG3 works out the contrast for every text in sight on the three pages, over an all white and an all black picture, with the longest content. Each is at least 4.5 to 1, and no text lies partly outside what protects it. A test shows that the check can fail: with a veil of alpha 0.5 over white it finds a text that is too weak.
- BG4 passes at the five window sizes of check A1, changing the size while the page is open.
- A test shows each page with a picture, then again without, and finds no picture, no veil and the page's panel, with no node added.
- The stand-ins are made with `ArtFixtures`. Every test that calls `begin()` calls `end()`, also when it fails.
- `git diff --stat` and `git status` show only files in the scope, and no picture file.
- BG7 is for a person and is done after the last order of the stage. The report says that it was not done.

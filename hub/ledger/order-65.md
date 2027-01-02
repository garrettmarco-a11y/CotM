# Order 65: Finding a picture: the one script that looks for art, its test helper, and the credits check

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/art-on-screen.md (3, 4, 6.1, the cut in 6.2, 9, 11.1 to 11.3; this is order 2 of 11.2)

## Goal
The shared parts that all later orders of the stage use are there and tested. Nothing on the screen changes yet.

- `scripts/ui/art.gd`, class `Art`, as in 4.1: `Art.find(folder, id)`, the static `Art.root`, `Art.rival(id, band)` as in 6.1, and `Art.face(portrait)` with the cut of 6.2.
- `scripts/ui/number_icon.gd`, class `NumberIcon`: puts one of the ten icons into a word's label, as section 3 describes. The icon is a child of the label, 16 by 16, with 4 before the word, in the word's colour. The label makes room with its left margin. Its node is made once, is hidden if there is no file, and takes no mouse clicks.
- `tests/art_fixtures.gd` as in 4.3: `begin`, `add`, `add_broken` and `end`.
- A test that every file in `assets/art/` and `assets/fonts/` is covered by `assets/CREDITS.md`, as in 9.

Each new script has a comment at its top that says how to use it, since four later orders will be built on it side by side.

Keep in mind:
- `Art` uses `ResourceLoader.exists` and never `FileAccess`, so that it works in an exported game.
- A missing file is an ordinary case: `null`, with no error in the output. Only a file that is there but cannot be read may make the engine write an error of its own.
- Stand-in pictures stay in memory. Nothing is written to disk and no picture is committed.
- `Art.root` is shared by all tests in the run. Every test that calls `begin()` calls `end()` before it returns, also when it fails.
- Do not put the icon on any page or panel. Later orders do that.
- Another order is being built at the same time. It changes `assets/ui/theme.tres`, several files in `scenes/ui/` and `scripts/ui/origin_page.gd`. Do not touch them.

## Scope
New: `scripts/ui/art.gd`, `scripts/ui/number_icon.gd`, `tests/art_fixtures.gd`, `tests/test_ui_art.gd`, `tests/test_credits.gd`, and their `.uid` files. `assets/CREDITS.md` may be changed only if CR1 or CR3 shows a real gap in it, and the report then says what was missing. Nothing else: no scene, no present script or test (11.3), and nothing in `hub/`.

## Done when
- The import and the tests in the top-level README pass, and their output is in the report.
- PF1 to PF7 and RP8 exist in `tests/test_ui_art.gd`, and CR1 to CR3 in `tests/test_credits.gd`, each found by its id, and pass.
- `Art.rival` is tested with stand-ins for one rival: the file of the present band if it is there, otherwise `middling`, otherwise `null`.
- `NumberIcon` is tested on a label that the test makes. With the file there, the icon is in sight, 16 by 16, in the label's colour, and the label is 20 wider with its text unchanged. Without the file there is no icon in sight and the label has its first width. Using it again on the same label adds no node.
- PF5 shows that after the last `end()` the real `orders/ars` is found again.
- CR2 shows that the credits check can fail, and that `*` does not stand for a `/`.
- `git diff --stat` and `git status` show only files in the scope, and no picture file.
- PF8 is for a person and is done after the last order of the stage. The report says that it was not done.

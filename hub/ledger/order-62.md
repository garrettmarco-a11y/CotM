# Order 62: Spec: art on the screen, and the lines of the play screen spec it changes

- Type: spec
- Maker: analyst-1

# Order: Spec: art on the screen, and the lines of the play screen spec it changes

- Type: spec
- Spec: writes hub/specs/art-on-screen.md and revises hub/specs/play-screen.md

## Goal
Builders can carry out all of Stage 1.5 in `hub/roadmap.md` from two specs that agree with each other: a new `hub/specs/art-on-screen.md`, and `hub/specs/play-screen.md` with the lines changed that the new one makes untrue.

Read first: Stage 1.5 in `hub/roadmap.md`, "Look" in `hub/decisions.md`, `hub/reference/assets.md`, `hub/specs/play-screen.md`, and the present `scenes/ui/`, `scripts/ui/`, `assets/ui/theme.tres` and `tests/test_ui_*.gd`.

The new spec settles at least these points. Where a default is given, use it unless it cannot work, and list it under "Open questions".

1. **Heading font.** A list of every label that is a title or heading, by page or part, with its size. All others keep the present font, and so do buttons, the whole log and the numbers. Say what happens to a number inside a heading, such as "How season 2 ended", and to a player's letter that the heading font lacks. The title page has "Council of Magi" large, as the first thing seen. The font check K1 also covers the heading font, for every text that can be shown in it.
2. **Emblems.** The badge at each place where it is used, with the emblem's size there, never under 16 units. The emblem is tinted with the badge's ink from 3.1. If its file is missing, the two letters are shown. A badge with the full name beside it or on its plate needs no more. Wherever a badge stands without its Order's name, hovering over it or giving it the focus says the name: list these places, and say what takes the focus at each (the seat's button, or the badge itself) and where the name is then shown. Say how this fits check A4 and the rule in 2.2 that nothing depends on a hover.
3. **Number icons.** For each of the ten, every place where it stands beside its word, with size and colour. Default: fixed labels in the top bar, wizard panel, seats and rival's card, and not running sentences, prices, buttons or the log. A missing icon leaves the word alone, with no gap. Show by adding up widths that the top bar still fits on one line and the seats still fit in their strip.
4. **Finding a picture.** One script finds every picture from a folder and an id, and returns nothing if there is none. Settle: PNG and WebP, and which wins if both are there; that it works in an exported build, where only the imported file exists; a file that is there but cannot be read, which counts as missing; and how a headless test supplies small pictures that it makes itself, without writing into `assets/` and without an import step. Adding a picture needs no change to a list or a script.
5. **Story pictures.** Which pages have the place: `scene`, the pages that show a challenge, and `ending`. Name each, and say for `opportunity`, `event_result` and a challenge opened on the `actions` page whether it has one. Give the file name for each by id. Give the size, and what happens to a picture of another shape and in a wider window. Show by adding up heights that the foot stays in sight with the longest text and the most choices. Without a file there is no gap, no frame and no message.
6. **Rivals.** The portrait on the card and the face in the seat: sizes, how the face is cut from the portrait, and the layout with and without. Show that the 44 by 44 face fits in the seat with its badge, name, Regard and second vote, or give the nearest size that does and say so. `assets.md` also names `low` and `high` faces for the bands of Regard. Default: the face of the present band is used if its file is there, otherwise `middling`, otherwise none.
7. **Backgrounds.** `assets/art/title/background` and `assets/art/places/council`. Say which pages have each (default for the second: `council` and `council_result`), which part of the window it fills, how it is cut in windows of other shapes, and what lies between picture and text. Text has a contrast of at least 4.5 to 1 over any picture, which a test shows with an all white and an all black one. Without a file the page looks as it does without this feature.
8. **The last pass.** A list of what is checked on every page for spacing, alignment and cut text, with and without pictures, at every window size in A1, using the longest content of 9.4. Each item can be measured by a headless test or looked at by a person with the steps given.
9. **Credits.** A test that every file in `assets/art/` and `assets/fonts/` has a line in `assets/CREDITS.md`. A line may cover several files with `*`. Say how `.import` files and the licence file are treated.
10. **Not built.** `wordmark.svg`, `app_icon.png`, sound, animation and the other icons and crests of `assets.md`.
11. **Files and order of work.** A table of the new and changed files, divided into code orders that each fit one session. Orders that can be built side by side share no file, tests included. The shared parts come first: the theme, the picture finder and the badge. For every order name the present tests that must change because the spec changed, and why. No other Stage 1 test may change.
12. **Cover.** A table that gives, for each acceptance line of Stage 1.5, the section and the checks that prove it.

In `play-screen.md`, correct every line that the new spec makes untrue, and point to the new spec there. At least: 2.2 (sizes, hover), 3.1 (the badge), 5.1 (`title`, `scene`), 6.1, 6.5, 7.1, 7.3, 9.1, 11 (it says that no font file is added), 12.2 (the files), and open question 11. Change no rule, number of the game, game text or id of a check.

## Scope
`hub/specs/art-on-screen.md` (new) and `hub/specs/play-screen.md`. Nothing else: no game file, no picture, and not `hub/reference/`. If something in `assets.md` cannot work, say so in the report.

## Done when
- `hub/specs/art-on-screen.md` exists and answers points 1 to 12. Every check in it has an id of its own that `play-screen.md` does not use, and is marked H (headless test) or P (person), with what to do and what to expect.
- Every acceptance line of Stage 1.5 is in the cover table with at least one check. For each place for a picture there is a check with the file there and one with it missing.
- Every file name and folder in the spec is the one in `hub/reference/assets.md`. Every id used is in `assets/data/` or `scripts/ui/order_style.gd`, or is one of the ten icons in `assets/art/icons/`.
- The widths and heights asked for in points 3, 5 and 6 are added up in the spec, and the sums are right.
- The two specs do not contradict each other, `hub/decisions.md` or the roadmap. A search of `play-screen.md` finds no remaining line saying that a badge is only letters or that no font file is used.
- No two code orders that the spec says can be built side by side have a file in common, and none of them needs a file outside `scenes/`, `scripts/`, `tests/`, `assets/` and `project.godot`.
- `git diff --stat` shows only the two files in the scope.
- The checks in the top-level README pass, and their output is in the report.

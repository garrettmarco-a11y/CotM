# Order 64: Heading font: titles and headings in IM FELL English, and a large Council of Magi

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/art-on-screen.md (1, 11.1 to 11.3; this is order 1 of 11.2), with hub/specs/play-screen.md (2.1, 2.2, 9.4, 11)

## Goal
Every title and heading in the table of section 1 of `art-on-screen.md` is drawn in the heading font at the size given there. Everything else keeps the font it has. "Council of Magi" is the first and by far the largest thing on the title page.

- `assets/ui/theme.tres` gives `assets/fonts/im_fell_english.ttf` to three variations of `Label` and to nothing else: `GameTitleLabel` (72, new), `TitleLabel` (28, there now in the body font) and `HeadingLabel` (20, new).
- The labels that now set a font size of 20 of their own, and are in the table, use `HeadingLabel` instead. That includes the origin names that `origin_page.gd` makes.
- The title page uses `GameTitleLabel`.

Keep in mind:
- In the roll panel only the title is a heading. The chance beside it also has size 20 today, and keeps its font and size.
- A label in the table that already uses `TitleLabel` needs no change in its scene.
- The heading font's lines are higher than those of the body font (93, 37 and 27). Check that pages still fit.
- Another order is being built at the same time. It adds `scripts/ui/art.gd`, `scripts/ui/number_icon.gd` and tests for finding pictures and for the credits. Do not make or need any of these.

## Scope
Changed: `assets/ui/theme.tres`; in `scenes/ui/`: `agenda_page.tscn`, `ending_page.tscn`, `vote_table.tscn`, `result_panel.tscn`, `roll_panel.tscn`, `title_page.tscn`; `scripts/ui/origin_page.gd`. New: `tests/test_ui_heading_font.gd` and its `.uid` file.

No present test is changed (11.3). If one fails, the fault is in this order's work. Change no game text, rule or number. Do not change `assets/CREDITS.md`, `assets/fonts/` or anything in `hub/`.

## Done when
- The import and the tests in the top-level README pass, and their output is in the report.
- HF1 to HF6 of `art-on-screen.md` exist in `tests/test_ui_heading_font.gd`, each found by its id, and pass.
- HF1 goes through every row of the table, and checks both the font and the size of each label.
- HF2 covers every page with the longest content of 9.4, a rival's card open, and the log made larger. It looks at `Label`, `Button`, `LineEdit` and `RichTextLabel`, and finds the chance in the roll panel in the body font.
- HF5 passes at all five window sizes of check A1.
- The checks can fail: a test gives a body label the heading font and HF2's search finds it, and HF4 finds and names the added star.
- `git diff --stat` shows only the files in the scope.
- HF7 is for a person and is done after the last order of the stage. The report says that it was not done.

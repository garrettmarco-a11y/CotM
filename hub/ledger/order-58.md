# Order 58: Tests: every ending, secrets and starting over, through the whole screen

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/play-screen.md (7.4, 9.1, 9.4, 10, 12.2, 12.5), with hub/specs/season-and-stances.md (E1) and hub/specs/rivals.md (K4)

## Goal
It is proved through the main scene that each of the four endings is reached and tells what became of the wizard and of each rival, that no hidden Agenda is on the screen before that, and that a new game begins clean. Any fault that this shows on the pages named in the scope is repaired.

These checks of `play-screen.md` exist, each found by its id:
- H3: E1a, E1b, E1c and E1f of `season-and-stances.md`, each through the screen.
- H5: in those games, no hidden Agenda on the page before the rules ended the game, and all of them after.
- J2: after each of the four endings, Start over and begin a game.
- F5: for each set of copies in K4a to K4e of `rivals.md`, every text on the whole screen, with each rival's card opened, is equal wherever that spec says the copies are equal.
- M3: every scene in 12.2 loads alone and is given a picture for its page twice, with the same texts both times and no error. Components get the smaller picture that the comment at their top describes.
- M4: the scenes under `scenes/` are those in 12.2. Parts named `actions_*` belong to the actions page and are allowed as well.
- M5: reading every page, panel and card without clicking changes neither the state nor the generator. Use one state for each page in the tables of 4.1. Another order plays the games of C5, so do not play them here.

Keep in mind:
- States are made with `Fixtures` and `GameFixtures` and given to the session with `use_game(game)`. Where an outcome of a roll is needed, find a seed as the merged tests do, for example in `tests/test_endings.gd`.
- The step that ends the game is clicked through the window.
- The helpers in `tests/test_ui_main.gd` and the tests of the single pages may be used by preloading them. Do not change them, except for the two pages named in the scope.

## Scope
New: `tests/test_ui_endings.gd` for H3, H5 and J2, `tests/test_ui_whole_screen.gd` for F5 and M3 to M5, and their `.uid` files. A fault that these tests show may be repaired in `scripts/ui/ending_page.gd`, `scripts/ui/tribunal_page.gd`, their two scenes and their two test files, and is named in the report. Other orders are working on the rest of `scripts/ui/` and on `scripts/sim/`: report a fault there and do not repair it. Change nothing in `assets/`. If a fault outside this scope keeps one check from passing, leave out only that case, and name the case and the fault in the report.

## Done when
- The import and the tests in the top-level README pass, M1 and the font check included.
- H3, H5, J2, F5, M3, M4 and M5 exist and pass.
- H3 finds for each ending its title and text, all four Agendas with their holders, and each rival's plan as in the state.
- H5 also looks at the card of each rival and at the log, before the end and after it.
- J2 finds the title with the default name, and then a new game with an empty log, no opportunity, Scrutiny 0, no Evidence and no Agenda chosen.
- The check for secrets can fail: a test puts the title of a hidden Agenda into a label of the main scene and the check finds it.
- Together the two files take at most 1 minute on this PC with nothing else running. The report gives their time and lists every fault found, repaired or not.

# Order 57: Tests: twenty whole games played by clicking through the screen

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/play-screen.md (4.1 to 4.4, 7, 8, 8.3, 10, 12.5)

## Goal
It is proved that a person can play from the title to an ending with nothing but the buttons on the screen, the actions page included, and can read in the log why each number changed. Any fault that this shows on the screen is repaired.

These checks of `play-screen.md` exist, each found by its id:
- C5 and C6: 20 games, seeds 1 to 20, each in a new main scene, played only by clicking, and every page seen that 4.4 names.
- G3, G4 and G5, made in those same games after every command.
- J1: seed 7 played twice, the second time after another game and Start over, with the same on the screen after every click.

Keep in mind:
- `tests/test_ui_main.gd` already has a game from the title to an ending, but there the session ends the actions. Here everything is clicked through the window, on the actions page too. Its helpers may be used by preloading it. Do not change it.
- The buttons are chosen by a generator of the test's own, as C5 says, with the buttons C5 excludes left alone.
- A game that fails names its seed, page, season and the last button clicked, so that it can be played again.
- An error or warning from a script during a game is a failure. In Godot 4.8 `OS.add_logger` can catch one.
- A test may read the rules through `main.session`. It never changes them.
- Another order adds the 500-game run to the same test command, so time is short. Play the games of C5 once and make all their checks in them.

## Scope
New: `tests/test_ui_whole_games.gd` and its `.uid` file. A fault that these tests show may be repaired in `scripts/ui/` and `scenes/`, with a test in the test file of the repaired script, and is named in the report. The exceptions are `library.gd`, `rival_card.gd`, `ending_page.gd`, `tribunal_page.gd` and their scenes and tests, which other orders are working on: report a fault in those and do not repair it. Change nothing in `scripts/sim/` or `assets/`. If a fault outside this scope keeps one check from passing, leave out only that case, and name the case and the fault in the report.

## Done when
- The import and the tests in the top-level README pass, M1 and the font check included.
- C5, C6, G3, G4, G5 and J1 exist and pass, with all 20 seeds in C5.
- At every moment of every game at least one button in the group `forward` is in sight and enabled.
- In the 20 games, each of the nine actions was carried out at least once through the page. If the clicks of C5 do not reach one of them, a further game with a fixed seed does. The report says how often each was used.
- The checks can fail: a test shows that G3 finds a made-up log line with an id or a brace in it, and that G4 finds a panel whose number differs from the last line about it.
- The new file takes at most 2 minutes on this PC with nothing else running. The report gives its time and lists every fault found, repaired or not.

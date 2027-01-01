# Order 38: Rules: join the steps into one playable game

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/rules-code.md (sections 1 to 8, 10 and 11), with hub/specs/season-and-stances.md

## Goal
The order called **Join** in section 9 of `hub/specs/rules-code.md` is built: a whole game can be played through one object, from the name to an ending, with no interface.

New files in `scripts/sim/`, with exactly the functions, arguments and return values of the spec:
- `season.gd`, `class_name Season`: which step comes next, the Stance, the end of a season and of the game (4.1).
- `actions.gd`, `class_name Actions`: the list of actions, and passing one on (4.2).
- `game_view.gd`, `class_name GameView`: `view()`, built from what may be known and never by removing things from the snapshot (5.3).
- `game.gd`, `class_name Game`: the sixteen commands, `COMMANDS`, and everything in 5.2 that can be read.

And `tests/game_fixtures.gd`, `class_name GameFixtures`, with the four functions of 10.4. Later orders use it.

Keep in mind:
- `Season` alone moves the game on, when a rule class has set `step_over`.
- Every command has the same form: note the number of public entries, call the rule class, and if it was accepted keep that number for `log_from()` and call `Season.run_on`.
- Everything that can be read is a copy. Reading changes nothing and draws nothing.
- Where specs differ, follow section 11 of `rules-code.md`.

## Scope
New files: `scripts/sim/season.gd`, `scripts/sim/actions.gd`, `scripts/sim/game_view.gd`, `scripts/sim/game.gd`, `tests/game_fixtures.gd`, `tests/test_season.gd`, `tests/test_endings.gd`, `tests/test_actions.gd`, `tests/test_game.gd`, `tests/test_game_view.gd`, and the `.uid` files Godot makes for them. A fault in another file of `scripts/sim/` that these tests show may be repaired there, and is named in the report. Orders for the screen are being built at the same time, so change nothing in `scripts/ui/`, `scenes/` or `assets/`, and no other test file. Leave the placeholder alone.

## Done when
- The import and the tests in the top-level README pass.
- These tests exist and pass, each found by its spec and id:
  - `season-and-stances.md`: S1a to S1h, S2, S5a to S5e, S6a to S6c, A1c, A1d, A2a, A2c, A2e, A2f, E1a to E1k, E2a to E2c, R1a to R1c, R2a to R2c, L1a, L1f, L2b to L2d
  - `arenas-and-influence.md`: R1f, R7n, R8a to R8c, R10a
  - `council-and-motions.md`: C1d
  - `rivals.md`: V1a to V1c, S1a to S1d
  - `agendas.md`: G2c, G7j, G8i, G10f
  - `scrutiny-and-tribunals.md`: T1a to T1i, T2b, T2c, T2e, T5f, V2d
  - `challenges.md`: H3a, H3b, H3g, H5d, H7e, H9a to H9c
  - `rules-code.md`: Q8 to Q15
- A test plays two games with the same seed and the same commands and finds equal snapshots at the end.
- A test reaches each of the four endings through `Game`.
- The report gives the time the whole test command takes.
- Tests that section 10.2 gives to Proof, Players or Run are not written and are not missing.

# Order 52: Tests: whole games, secrets and the worked season (Proof)

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/rules-code.md (9.3, 10.2 to 10.6), with the specs that hold the tests named below

## Goal
The order called **Proof** in section 9 of `hub/specs/rules-code.md` is done: tests that play many or long games show that the rules hold together, that every Agenda can be completed, that every approach of every challenge resolves both ways through a whole game, and that nothing secret can be read.

The tests, each found by its spec and id:
- `season-and-stances.md`: L1e, L2a, and the worked example
- `rivals.md`: K4a to K4i, D4c, and the two parts of K4 without ids: 100 games for each Agenda, and the search of `scripts/ui/`
- `agendas.md`: G7k, G8j, G8k
- `scrutiny-and-tribunals.md`: S2a
- `challenges.md`: H1e, H13
- `rules-code.md`: Q16

Keep in mind:
- Games are made with `Fixtures` and `GameFixtures` (10.4) and played through `Game`. Everything that can be read, which is the table of 5.2 but for `snapshot()`, is under K4.
- Where specs differ, follow section 11 of `rules-code.md`.
- The 500-game run comes later and will be part of the same test command, which has 15 minutes in all. Keep these tests quick without playing fewer games than the specs say.
- Searches of `scripts/ui/` read whatever is in the folder when they run, since other orders are adding files to it.

## Scope
New files: `tests/test_secrets.gd`, `tests/test_whole_games.gd`, `tests/test_worked_season.gd`, and the `.uid` files Godot makes for them. A fault in `scripts/sim/` that these tests show may be repaired there, and is named in the report. The exceptions are `general_actions.gd`, `rival_actions.gd`, `agenda.gd` and `effects.gd`, which another order is changing at the same time: report a fault in those and do not repair it. Change no other test file, and nothing in `scripts/ui/`, `scenes/` or `assets/`.

## Done when
- The import and the tests in the top-level README pass.
- Every test named above exists and passes, and a failing game names its seed, season, step and last command.
- In the 100 games for each Agenda, the check for secrets is made after every command.
- G8j completes each of the four Agendas through `Game`, and G8k shows each failing at the end.
- H13 covers all 26 approaches with a roll, both ways, and compares with the rows of `challenges.md`.
- A test shows that the check for secrets finds something: given a dictionary with a hidden Agenda put into it, it fails.
- The report gives the time these three files take and the time of the whole test command, and lists every fault found, repaired or not.

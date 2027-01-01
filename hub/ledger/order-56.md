# Order 56: Tests: 500 full games for each Agenda, within the time limit (Run)

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/agendas.md (H1, H5), with hub/specs/rules-code.md (5, 9.3, 10.2)

## Goal
The order called **Run** in section 9 of `hub/specs/rules-code.md` is done: the normal test command plays 500 games for each of the four Agendas with each of the two players, 4,000 in all, checks every limit of H5, and prints the eight lines of H5. It is fast enough for the checks on GitHub, which stop after 15 minutes in all.

**The time is the hard part.** Measured on this PC with nothing else running, a game takes about 155 ms for the sensible player and 192 ms for the random one. 4,000 games would take about 11.6 minutes, before the limit checks and the 80 repeated games. The other Godot tests add up to about 3.6 minutes. So playing a game must become cheaper. The number of games is not lowered, and `.github/` cannot be changed.

Where to look, to be confirmed by measuring first:
- `Sight.of` reads everything again for each decision. `Game.view()` makes a deep copy of the whole public log each time, and the log grows all game.
- `Game.actions()` builds every entry with its `outcomes` for every number of boosts. The players do not use `outcomes`.
- `tribunal()` and `arenas()` are read at every decision, also where neither player uses them.
- Games do not depend on each other, so they may also be spread over threads with `WorkerThreadPool`, if the results stay the same on every run and are printed in the fixed order. GitHub's machine may have only 2 to 4 cores, so do not rely on threads alone.

Work with a small number of games until the time per game is good, and only then run all 4,000.

Keep in mind:
- What the rules do, what every public function of `Game` gives by default, and what each player answers stay exactly as they are. What is read stays a copy (Q14). A cheaper way to read may be added beside the present one.
- A player still gets only what a person could see (H1).
- Limits are checked on the state directly after every command. `snapshot()` is taken only for the games that are played twice.
- Seeds, columns, failures and messages are those of H5. Success rates are printed and never required.
- A script error must make the run fail as well. In Godot 4.8 `OS.add_logger` can catch one.

## Scope
New: `tests/test_full_games.gd`, and if useful one helper in `tests/players/`, with their `.uid` files. Changed if needed: files in `scripts/sim/` except `agenda_data.gd`, `tests/players/sight.gd`, `tests/players/sensible.gd`, `tests/players/random.gd`, `tests/test_players.gd`, and the test file of a rule file that was changed. A fault in `scripts/sim/` that the run shows may be repaired there, and is named in the report. Other orders are being built at the same time, so change nothing in `scripts/ui/`, `scenes/` or `assets/`, and no other test file.

## Done when
- The import and the tests in the top-level README pass.
- The test command plays all 4,000 games and the 80 repeated ones, and prints the heading and the eight lines of H5 in its order. Nothing in the repository makes it play fewer, on GitHub or elsewhere.
- H5a, H5b and H5c of `agendas.md` exist and pass, each found by its id.
- Further small runs show that each of these makes the run fail and name the player, Agenda, seed, season, step and last command: a game that is not over after 300 commands, steps done that fall, and a repeated game with another end.
- Before and after the change, the same 20 seeds for each Agenda and player give the same commands and an equal `snapshot()` at the end. The report says how this was compared.
- With nothing else running on this PC, the whole Godot test command takes at most 10 minutes, and the 500-game run at most 5 of them. The report gives both times, the time per game for each player before and after, the number of threads used, and what made the difference.
- The report has the eight lines as printed, so that a later spec order can copy them.

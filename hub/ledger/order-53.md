# Order 53: Tests: the two headless players (Players)

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/agendas.md (H1 to H4), with hub/specs/rules-code.md (5, 9.3, 10.2, 10.4)

## Goal
The order called **Players** in section 9 of `hub/specs/rules-code.md` is done: a simple sensible player and a random one can play a whole game through `Game`, seeing only what a person could see. The run of 500 games for each Agenda (H5) comes in the next order and will use them.

Files in `tests/players/`:
- `sight.gd`: gathers from a `Game` what a player is given (H1), and nothing else. A player never gets the game, `snapshot()`, the generator or `secret_log`.
- `sensible.gd`: every decision of H2 and H3.
- `random.gd`: every decision of H4, with a generator of its own.

Keep in mind:
- A player is a class with one function, which is given the open decision and what can be seen and answers with one command: its name from `Game.COMMANDS` and its arguments. Both players have the same function, so that the run can use either, and so can a faulty player made for a test. A comment at the top of each file says how it is used.
- A player remembers nothing between decisions. The Agenda being measured is given to it when it is made.
- The numbers of H2 are constants in the players' files, and not in `balance.gd`.
- Chances, counts, prices and reasons are read from the entries of the rules and not worked out again.
- Another order is adding a field `outcomes` to the entries of some actions. Do not rely on it, and do not fail if it is there.
- If H2 or H3 leaves a case open, take the simplest reading and name it in the report.

## Scope
New files only: `tests/players/sight.gd`, `tests/players/sensible.gd`, `tests/players/random.gd`, `tests/test_players.gd`, and the `.uid` files Godot makes for them. Report a fault found in `scripts/sim/` and do not repair it, since other orders are working there. Change nothing else.

## Done when
- The import and the tests in the top-level README pass.
- These tests of `agendas.md` exist and pass, each found by its id: H1, H3a to H3p, H4a to H4c.
- H1 covers each decision of H2 to H4 for both players, with copies that differ only in the rivals' hidden Agendas and plans.
- For each of the four Agendas, a test has each player play 5 whole games from the name to an ending, with seeds at which that Agenda is offered. No command is refused, and no game needs more than 300 commands. Nothing is asked about how often they succeed.
- The same seeds give the same games twice.
- The report gives the time that one game takes each player on average, so that the time for 4,000 games can be foreseen, and the time of the whole test command.

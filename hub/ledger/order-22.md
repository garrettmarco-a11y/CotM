# Order 22: Rules core: one game state, its parts and the shared helpers

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/rules-code.md (sections 1 to 3, 7, 9, 10 and 11), and the rule specs it names

## Goal
The order called **Core** in section 9 of `hub/specs/rules-code.md` is built. Eight later orders, built side by side, will use it without changing it, so its function names, arguments, return values and log entries must be exactly those of the spec.

Files in `scripts/sim/`, with the classes and purposes of section 9.2:
- `game_state.gd`, `wizard.gd`, `arenas.gd`, `rivals.gd`, `scrutiny.gd`, `council_state.gd`, `agenda_state.gd`, `challenge_state.gd`: section 2.
- `answers.gd`, `rolls.gd`, `effects.gd`, `votes.gd`: section 3.
- `game_data.gd`: section 7.

Files in `tests/`:
- `fixtures.gd`, class `Fixtures`: every function, fixture (F, G, C, V, N, T, K) and change key of section 10.4. It names no class of a later order.
- `test_game_state.gd`, `test_wizard.gd`, `test_arenas.gd`, `test_rivals.gd`, `test_scrutiny.gd`, `test_rolls.gd`, `test_effects.gd`, `test_votes.gd`, `test_game_data.gd`.

Read `rules-code.md` first. Then read only the rules in other specs that section 10.1 gives to Core, and the fixtures and tests that sections 10.2 and 10.4 name. Where specs differ, follow section 11.

Keep in mind:
- State and rules are apart. A part keeps no reference to the state or to another part.
- Only `GameState` writes `change` entries. A plan's entry is always secret.
- No function may have the name of a method of `Object` or `RefCounted`.
- No script may name a class that does not exist yet (`Season`, `Game`, `Council` and so on).
- Numbers come from `Balance`. String literals in `scripts/sim/` hold ids only, no display names or texts.

## Scope
New files only: the thirteen scripts and ten test files named above, and the `.uid` files Godot makes for them. The merged files that section 9.1 calls Base are used as they are. Other orders are being built at the same time in `scripts/ui/`, `scenes/`, `assets/` and `tests/`, so change nothing else.

## Done when
- The import and the tests in the top-level README pass.
- These tests, which section 10.2 gives to Core, exist and pass:
  - `dice-and-boosts.md`: R6
  - `wizard-and-origins.md`: T1 to T11, T21 to T23
  - `season-and-stances.md`: T1g to T1k, R2d
  - `arenas-and-influence.md`: R1a to R1e, R2a, R6, R7i
  - `council-and-motions.md`: C7a to C7o
  - `rivals.md`: V2a to V2h, S4a to S4f, K1a to K1j, D3a, D3b
  - `scrutiny-and-tribunals.md`: S1a to S1h, S2b, B1a to B1j, B2a to B2c, B3a, B4a, B4b, V1a to V1d, V1f, V1g
- The tests Q1 to Q7 and Q17 of section 10.6 of `rules-code.md` exist and pass.
- Each test can be found by its spec and id, in its name or in a comment.
- Where a test speaks of `view()`, it reads `Rivals.public_part`, as section 10.5 says.
- Every function in the tables of sections 2.2, 2.3, 2.4, 3.1 to 3.4, 7 and 10.4 exists with the arguments given there.
- No file in `scripts/sim/` but `game_state.gd` contains `game_log.change(`.
- The report lists any test that section 10.2 gives to Base and that is not in `tests/`. Do not write those tests. Leave out `council-and-motions.md` D3f and the font part of `challenges.md` D4g, which other orders of this plan write.
- Tests that section 10.2 gives to another order are not written here and are not missing.

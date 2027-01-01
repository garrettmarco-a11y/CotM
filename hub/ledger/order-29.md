# Order 29: Rules: investing in arenas, contests, and the report on each arena

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/arenas-and-influence.md (R3, R4, R9, R10, R11), with hub/specs/rules-code.md (sections 1 to 4, 10 and 11)

## Goal
The order called **Invest** in section 9 of `hub/specs/rules-code.md` is built.

- `scripts/sim/invest.gd`, `class_name Invest`: `entries`, `act`, `apply` and `contested_by`.
- `scripts/sim/arena_report.gd`, `class_name ArenaReport`: `read`, the twelve reports of R10.

Names, arguments and return values are exactly those of section 4. All functions are static and take the `GameState` first. Read `rules-code.md` first. Where specs differ, follow its section 11.

Keep in mind:
- Drawing and applying are two functions (section 3.5). `act` draws, `apply` changes.
- An entry and its command call the same function for the reason, so they cannot differ.
- A contested investment shows the rival's dice and both outcomes before anything is paid.
- The `roll` entry of a contest also has `opponent`, and every investment has an `invest` entry (R11).
- Numbers change only through the functions of `GameState`. Name no class of another order.

## Scope
New files only: `scripts/sim/invest.gd`, `scripts/sim/arena_report.gd`, `tests/test_invest.gd`, `tests/test_arena_report.gd`, and the `.uid` files Godot makes for them. Other orders are being built at the same time, so change nothing else. If Core lacks something, write it in your own file and say so in the report.

## Done when
- The import and the tests in the top-level README pass.
- These tests of `arenas-and-influence.md` exist and pass, each found by its id: R2b, R3a to R3j, R4a to R4j, R8e, R9a to R9e, R10b to R10g, R11a to R11c. R4a and R9e run the worked investments W1 to W12.
- A test shows that `entries`, `contested_by` and `ArenaReport.read` change nothing and draw nothing, and that changing what they return does not change the state.
- A test shows that every refused command leaves `snapshot()`, the generator's state and the log as they were.
- No file outside the scope is changed.
- Tests that section 10.3 lists as waiting for Join are not written and are not missing.

# Order 34: Rules: challenges, as events and as opportunities

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/challenges.md (H1 to H7, H10, H11), with hub/specs/rules-code.md (sections 1 to 4, 8.1, 10 and 11)

## Goal
The order called **Challenges** in section 9 of `hub/specs/rules-code.md` is built: one challenge is drawn each season, events are answered or declined, opportunities stay on the table for three seasons, and every approach can be resolved.

`scripts/sim/challenges.gd`, `class_name Challenges`, has `begin`, `answer`, `decline`, `entries`, `act`, `apply`, `resolve`, `end_season`, `event` and `table`, with exactly the arguments and return values of section 4. All are static and take the `GameState` first. Read `rules-code.md` first. Where specs differ, follow its section 11.

Keep in mind:
- Approaches count from 0. `scrutiny-and-tribunals.md` counts from 1, and section 11, row 24 gives the code's numbers for its tests.
- The action spent has `why` `challenge:<id>`, never `action:take_opportunity`.
- The rival concerned is settled before anything is paid.
- Drawing and applying are two functions (section 3.5). Effects are applied and foreseen by `Effects`.
- The script has no challenge's id, text or special case. A new challenge needs data only.
- `answer` and `decline` set `state.step_over` and go no further, and `begin` does so unless an event waits. `Season` does not exist yet. Name no class of another order.

## Scope
New files only: `scripts/sim/challenges.gd`, `tests/test_challenges.gd`, and the `.uid` files Godot makes for them. Other orders are being built at the same time, so change nothing else. If Core lacks something, write it in your own file and say so in the report.

## Done when
- The import and the tests in the top-level README pass.
- These tests exist and pass, each found by its spec and id:
  - `challenges.md`: H1a to H1d, H2a to H2f, H3c to H3f, H3h, H4a to H4i, H5a to H5c, H5e, H6a to H6h, H7a to H7d, H7f, H8a to H8j, H9d, H10a to H10h, H11a to H11c, H12, H14, D4e, D5a to D5f
  - `scrutiny-and-tribunals.md`: B3b to B3f, B4c, B4d, V3d
  - `arenas-and-influence.md`: R2c, R5a, R5b, R7h, R8f
- A test resolves every approach in the shipped data, with a success and, where there is a roll, with a failure.
- A test shows that `event`, `table` and `entries` change nothing and draw nothing.
- A test shows that every refused command leaves `snapshot()`, the generator's state and the log as they were.
- No file outside the scope is changed.
- Tests that section 10.3 lists as waiting for Join or Proof are not written and are not missing.

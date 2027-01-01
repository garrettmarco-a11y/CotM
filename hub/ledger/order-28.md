# Order 28: Rules: Income, Delegate and the four general actions

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/season-and-stances.md (S3, S4, A2 to A6) and hub/specs/challenges.md (H9), with hub/specs/rules-code.md (sections 1 to 4, 10 and 11)

## Goal
The order called **Income** in section 9 of `hub/specs/rules-code.md` is built.

- `scripts/sim/income.gd`, `class_name Income`: `run`, step 1 of a season in the exact order of S3.
- `scripts/sim/delegate.gd`, `class_name Delegate`: `run`, `skip` and `entries`, step 4.
- `scripts/sim/general_actions.gd`, `class_name GeneralActions`: `entries`, `act` and `apply` for `gather`, `gather_allies`, `public_service` and `lie_low`.

Names, arguments and return values are exactly those of section 4. All functions are static and take the `GameState` first. Read `rules-code.md` first. Where specs differ, follow its section 11.

Keep in mind:
- Drawing and applying are two functions (section 3.5). `act` draws, `apply` changes.
- An entry and its command call the same function for the reason, so they cannot differ.
- Numbers change only through the functions of `GameState`, and the numbers of the rules come from `Balance`.
- Income and Delegate set `state.step_over` when their step is finished and go no further. `Season` does not exist yet. Name no class of another order.

## Scope
New files only: `scripts/sim/income.gd`, `scripts/sim/delegate.gd`, `scripts/sim/general_actions.gd`, `tests/test_income.gd`, `tests/test_delegate.gd`, `tests/test_general_actions.gd`, and the `.uid` files Godot makes for them. Other orders are being built at the same time, so change nothing else. If Core lacks something, write it in your own file and say so in the report.

## Done when
- The import and the tests in the top-level README pass.
- These tests exist and pass, each found by its spec and id:
  - `season-and-stances.md`: S3a to S3i, S4a to S4g, T1a to T1f, A1a, A1b, A2b, A2d, A3a to A3e, A4a to A4g, A5a to A5e, A6a to A6d, L1b to L1d
  - `wizard-and-origins.md`: T24
  - `arenas-and-influence.md`: R7a to R7e, R7j to R7m, R8d, R11d
  - `scrutiny-and-tribunals.md`: V1e
- A test shows that every refused command leaves `snapshot()`, the generator's state and the log as they were.
- Tests use `Fixtures.state` and `Fixtures.given`, as section 10.5 says, and do not play up to a position.
- No file outside the scope is changed.
- Tests that section 10.3 lists as waiting for Join or Proof are not written and are not missing.

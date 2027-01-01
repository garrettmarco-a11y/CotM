# Order 32: Rules: the rivals' turn, schemes, Assess and Court

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/rivals.md (S1 to S5, A1, A2, K3), with hub/specs/rules-code.md (sections 1 to 4, 8.2, 10 and 11)

## Goal
The order called **Rivals** in section 9 of `hub/specs/rules-code.md` is built.

- `scripts/sim/rival_turn.gd`, `class_name RivalTurn`: `run`, `act` and `scheme`, step 7 of a season.
- `scripts/sim/rival_actions.gd`, `class_name RivalActions`: `entries`, `act` and `apply` for `assess` and `court`.

Names, arguments and return values are exactly those of section 4. All functions are static and take the `GameState` first. Read `rules-code.md` first. Where specs differ, follow its section 11.

Keep in mind:
- A rival's Agenda, plan and the rolls for the plan are secret until known or finished. The roll for a plan goes only to the secret log. An investment says only `rival:<id>`.
- A rival invests only in arenas its Agenda uses.
- `run` draws in the order of S1. `act` and `scheme` are given arena and faces and draw nothing.
- In a scheme a tie goes to the rival (section 11, row 22), and the Stance still in force counts.
- `run` sets `state.step_over` and goes no further. `Season` does not exist yet. Name no class of another order.
- Numbers change only through the functions of `GameState`.

## Scope
New files only: `scripts/sim/rival_turn.gd`, `scripts/sim/rival_actions.gd`, `tests/test_rival_turn.gd`, `tests/test_rival_actions.gd`, and the `.uid` files Godot makes for them. Other orders are being built at the same time, so change nothing else. If Core lacks something, write it in your own file and say so in the report.

## Done when
- The import and the tests in the top-level README pass.
- These tests exist and pass, each found by its spec and id:
  - `rivals.md`: V2i, S2a to S2e, S3a to S3g, S4g to S4v, S5, A1a to A1i, A2a to A2h, K3a to K3e, D3c
  - `arenas-and-influence.md`: R5d, R7f, R7g, R8g
- A test runs `RivalTurn.run` with 200 seeds. No rival invests outside the arenas of its Agenda, and no public entry names an Agenda that is neither known nor finished, or mentions a plan.
- A test shows that every refused command leaves `snapshot()`, the generator's state and the log as they were.
- No file outside the scope is changed.
- Tests that section 10.3 lists as waiting for Join or Proof are not written and are not missing.

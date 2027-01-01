# Order 31: Rules: the tribunal

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/scrutiny-and-tribunals.md (T2 to T5, V2, V3), with hub/specs/rules-code.md (sections 1 to 4, 10 and 11)

## Goal
The order called **Tribunal** in section 9 of `hub/specs/rules-code.md` is built: a tribunal sits, rivals can be made to abstain, the vote is called, and the player is expelled or stays.

`scripts/sim/tribunal.gd`, `class_name Tribunal`, has `begin`, `sway`, `call_vote` and `read`, with exactly the arguments and return values of section 4. All are static and take the `GameState` first. Read `rules-code.md` first. Where specs differ, follow its section 11.

Keep in mind:
- The player has no vote. Votes are counted by `Votes.count`, which is merged.
- `call_vote` either ends the game with `GameState.finish("expelled")`, or sets `state.step_over` and goes no further. `Season` does not exist yet.
- `begin` clears the last meeting with `CouncilState.clear_meeting()`. It does not call the class `Council`, which another order is building.
- `read` also works when no tribunal sits, and then says how one would go today (V2).
- Numbers change only through the functions of `GameState`.

## Scope
New files only: `scripts/sim/tribunal.gd`, `tests/test_tribunal.gd`, and the `.uid` files Godot makes for them. Other orders are being built at the same time, so change nothing else. If Core lacks something, write it in your own file and say so in the report.

## Done when
- The import and the tests in the top-level README pass.
- These tests exist and pass, each found by its spec and id:
  - `scrutiny-and-tribunals.md`: T2a, T2d, T3a to T3k, T4a to T4i, T5a to T5e, T5g to T5i, V2a to V2c, V2e to V2g, V3a to V3c, W1 to W11
  - `council-and-motions.md`: C3n
- A test shows that `read` changes nothing and draws nothing.
- A test shows that every refused command leaves `snapshot()`, the generator's state and the log as they were.
- No file outside the scope is changed.
- Tests that section 10.3 lists as waiting for Join or Proof are not written and are not missing.

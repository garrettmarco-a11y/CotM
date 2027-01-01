# Order 30: Rules: an ordinary Council meeting, sway, votes and Censure

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/council-and-motions.md (C1 to C6, C8 to C11), with hub/specs/rules-code.md (sections 1 to 4, 10 and 11)

## Goal
The order called **Council** in section 9 of `hub/specs/rules-code.md` is built: a motion is drawn, colleagues are swayed, Censure can be brought in its place, the player votes, and the result takes effect.

`scripts/sim/council.gd`, `class_name Council`, has `begin`, `bring_censure`, `sway`, `vote` and `meeting`, with exactly the arguments and return values of section 4. All are static and take the `GameState` first. Read `rules-code.md` first. Where specs differ, follow its section 11.

Keep in mind:
- Votes are counted by `Votes.count`, and effects are applied and foreseen by `Effects`. Both are merged.
- How far Censure sets a plan back is secret. `meeting()` leaves those numbers out of `changes`, and the plan's entry is only in the secret log.
- `vote` sets `state.step_over` and goes no further. `Season` does not exist yet.
- A tribunal is another order. `Council` only answers `tribunal`, or gives `{}` from `meeting()`, when one is sitting. Name no class of another order.
- Numbers change only through the functions of `GameState`.

## Scope
New files only: `scripts/sim/council.gd`, `tests/test_council.gd`, and the `.uid` files Godot makes for them. Other orders are being built at the same time, so change nothing else. If Core lacks something, write it in your own file and say so in the report.

## Done when
- The import and the tests in the top-level README pass.
- These tests exist and pass, each found by its spec and id:
  - `council-and-motions.md`: C1a to C1c, C2a to C2e, C3a to C3m, C4, C5a to C5i, C6, C7p, C7q, C8a to C8k, C9a to C9v, C10a to C10g, C11a to C11c, D3d, W1 to W10
  - `arenas-and-influence.md`: R5c
- A test shows that `meeting()` changes nothing and draws nothing, and that no `plan` or hidden Agenda is anywhere in what it returns.
- A test shows that every refused command leaves `snapshot()`, the generator's state and the log as they were.
- No file outside the scope is changed.
- C3n belongs to the order for tribunals. Tests that section 10.3 lists as waiting for Join or Proof are not written. Neither is missing.

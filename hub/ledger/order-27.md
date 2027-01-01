# Order 27: Rules: the steps of an origin, from a name to a finished wizard

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/wizard-and-origins.md (O1, W6, W7), with hub/specs/rules-code.md (sections 1 to 4, 10 and 11)

## Goal
The order called **Origins** in section 9 of `hub/specs/rules-code.md` is built: a wizard is named, an origin is chosen and played through its three scenes, and an Order is taken.

`scripts/sim/origin_flow.gd`, `class_name OriginFlow`, has the functions that section 4 gives it, with exactly those names, arguments and return values: `choose_origin`, `choose`, `continue_on`, `choose_order` and `read`. All are static and take the `GameState` first.

Read `rules-code.md` first. Where specs differ, follow its section 11.

Keep in mind:
- A refused command changes nothing and draws nothing. Reasons are `game_over`, `wrong_step` and `unknown`, in the order section 11, row 19 gives.
- Numbers change only through the functions of `GameState`. `take_order` is already there.
- When the last step is finished, set `state.step_over` to true and go no further. `Season` does not exist yet. Name no class of another order.
- The script holds ids only, no texts or display names.

## Scope
New files only: `scripts/sim/origin_flow.gd`, `tests/test_origin_flow.gd`, and the `.uid` files Godot makes for them. Other orders are being built at the same time, so change nothing else. If Core lacks something, write it in your own file and say so in the report.

## Done when
- The import and the tests in the top-level README pass.
- T25 to T40 and T49 of `wizard-and-origins.md` exist and pass, each found by its id in the test's name or in a comment.
- A test plays both origins through every combination of choices. Each choice raises by 1 the trait it names, each raise has one log entry with `why` `origin:<choice>`, and each of the three Orders can end the last step.
- A test shows that every refused command leaves `snapshot()` and the log as they were.
- No file outside the scope is changed.
- Tests that section 10.3 lists as waiting for Join are not written and are not missing.

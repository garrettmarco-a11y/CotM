# Order 20: Challenges: data file and loader

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/challenges.md (D1 to D5)

## Goal
The twelve challenges are a data file, with a loader that finds every fault and lets a new challenge be added with data alone. Drawing and resolving challenges comes in a later order.

- `assets/data/challenges.json`: copied unchanged from `hub/reference/challenges.json`.
- `scripts/sim/challenge_data.gd`, `class_name ChallengeData`, static functions `parse(text, names, limits)` and `load_file(path, names, limits)`, returning `{data, faults}`, and `check(data, names, limits)`, returning the list of faults: L1 to L13 of D4, with messages in the form shown there.

`names` is the parsed content of `names.json`: a dictionary from id to `{kind, name, in_text}`, as in D1 of `hub/specs/wizard-and-origins.md`. `limits` has `seasons`, `approaches_min`, `approaches_max`, `amount_max` and `boost_limit_max`.

`data` is the list of challenges in the order of the file. Whole numbers that JSON gives as floats are integers in it. An approach without `boost_limit` is left without one, because the usual limit belongs to the dice rules. With any fault `data` is empty. `check` changes nothing. A missing file is a fault and not a crash.

`scripts/sim/balance.gd`, `scripts/sim/names.gd` and `assets/data/names.json` are being built by other orders at the same time and are not there yet. Do not create them or refer to them. The tests pass the limits (8, 2, 3, 10, 10) and a dictionary of names written in the test, taken from D1 of `wizard-and-origins.md`.

## Scope
New files only: `assets/data/challenges.json`, `scripts/sim/challenge_data.gd`, `tests/test_challenge_data.gd`, and the `.uid` files Godot makes. Change nothing else.

## Done when
- The import and the tests in the top-level README pass.
- These tests of the spec exist and pass: D4a, D4b, D4c (the two messages), D4d, D4f. For D4e, a copy with every difficulty written as a float loads without a fault, and its `data` is equal to that of the shipped file. Previews are for a later order.
- D4f searches the string literals in all files of `scripts/sim/`.
- A copy with the challenge of D5 added at the end loads without a fault. Playing it is for a later order.
- Each fault in D4b is tested with its own faulty copy, and the message names the file, the challenge (except for L1 and L4), the field and the fault.
- The font part of D4g is not part of this order; it belongs to the order that builds the frame of the screen.

# Order 18: Motions and rivals: data files and loaders

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/council-and-motions.md (D1 to D3) and hub/specs/rivals.md (D1 to D4)

## Goal
The eight motions, the text of Censure and the three rivals are data files, with loaders that find every fault. What the motions and rivals do comes in later orders.

- `assets/data/motions.json`: exactly D2 of `council-and-motions.md`.
- `assets/data/rivals.json`: D1, D2 and D3 of `rivals.md`, all three rivals complete.
- `scripts/sim/motion_data.gd`, `class_name MotionData`, and `scripts/sim/rival_data.gd`, `class_name RivalData`. Both have static functions `parse(text, names, limits)` and `load_file(path, names, limits)`, returning `{data, faults}`, and `check(data, names, limits)`, returning the list of faults. They make the checks of D3 in `council-and-motions.md` and of D4 in `rivals.md`.

`names` is the parsed content of `names.json`: a dictionary from id to `{kind, name, in_text}`, as in D1 of `hub/specs/wizard-and-origins.md`. `limits` for motions has `seasons` and `rivals`; for rivals it has `rivals`, `regard_min` and `regard_max`. `rivals` is the list of rival ids in table order.

`faults` is a list of strings, one for each fault, with the file, the id and what is wrong. With any fault `data` is empty. `check` changes nothing. A missing file is a fault and not a crash. Whole numbers that JSON gives as floats are integers in `data`.

`scripts/sim/balance.gd`, `scripts/sim/names.gd` and `assets/data/names.json` are being built by other orders at the same time and are not there yet. Do not create them or refer to them. The tests pass the limits (8 seasons, `verum`, `vendex`, `rutilis`, -3, 3) and a dictionary of names written in the test, taken from D1 of `wizard-and-origins.md`. Each loader checks tokens itself.

## Scope
New files only: `assets/data/motions.json`, `assets/data/rivals.json`, `scripts/sim/motion_data.gd`, `scripts/sim/rival_data.gd`, `tests/test_motion_data.gd`, `tests/test_rival_data.gd`, and the `.uid` files Godot makes. Change nothing else.

## Done when
- The import and the tests in the top-level README pass.
- These tests of `council-and-motions.md` exist and pass: D3a, D3b, D3c, D3e. For D3d, a copy with the ninth motion loads without a fault; playing it is for a later order.
- These tests of `rivals.md` exist and pass: D3d, D4a, D4b, D4d. D3a to D3c and D4c need the rules and are for a later order.
- D3e and D4d search the string literals in all files of `scripts/sim/`.
- Each fault in D3b and D4b is tested with its own faulty copy, and the message names the file and the fault.
- All text is the spec's, character for character.

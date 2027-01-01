# Order 17: Names, the two origins, and their loaders

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/wizard-and-origins.md

## Goal
The display names and the two origins are data files with loaders that find every fault, and a typed name is turned into the wizard's name as W6 says. The wizard itself and the steps of an origin (W1 to W5, W7, O1) come in a later order.

- `assets/data/names.json`: exactly D1.
- `assets/data/origins.json`: D2 and D3, with all five scenes. Text comes unchanged from `hub/reference/stage-1-origins.md`, ids and traits from O3, and names become tokens where D3 says so.
- `scripts/sim/names.gd`, `class_name Names`, static functions: `parse(text: String)` and `load_file(path: String)`, both returning `{data, faults}`; `check(data)`, returning the list of faults; `display(names, id)` and `in_text(names, id)`, which return the id and report an error when it is unknown; `fill(names, text)`, which replaces tokens as in D3. Here `names` is the parsed file. The ids and kinds that L4 requires may be a constant in this file.
- `scripts/sim/wizard_name.gd`, `class_name WizardName`, static `clean(typed: String, default_name: String, max_length: int) -> String`: W6.
- `scripts/sim/origin_data.gd`, `class_name OriginData`, static functions `parse(text, names, limits)` and `load_file(path, names, limits)`, returning `{data, faults}`, and `check(data, names, limits)`, returning the list of faults: L1 to L11 of D4. `limits` has `origin_scenes` and `name_max_length`.

`faults` is a list of strings, one for each fault, with the file, the id and what is wrong. With any fault `data` is empty. `check` changes nothing. A missing file is a fault and not a crash.

`scripts/sim/balance.gd` is being built by another order at the same time and is not there yet. Do not create it or refer to it. The numbers come in through `limits` and `max_length`, and the tests pass 3 and 24.

## Scope
New files only: `assets/data/names.json`, `assets/data/origins.json`, `scripts/sim/names.gd`, `scripts/sim/wizard_name.gd`, `scripts/sim/origin_data.gd`, `tests/test_names.gd`, `tests/test_wizard_name.gd`, `tests/test_origin_data.gd`, and the `.uid` files Godot makes. Change nothing else.

## Done when
- The import and the tests in the top-level README pass.
- These tests of section 7 exist and pass: T12 to T20 (for T19, the rules part only), T41 to T48, and T50. For T45, showing a scene means `Names.fill` on its text.
- For T49, a copy with a third origin loads without a fault. Playing it is for the order that builds the steps of an origin.
- T50 searches the string literals in all files of `scripts/sim/`.
- Each fault in T47 is tested with its own faulty copy, and the message names the file and the fault.

# Order 25: Ending texts: data file and loader

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/play-screen.md (9.2, 9.3 and 9.4)

## Goal
The texts of the four endings and of what became of each rival are a data file, with a loader that finds every fault. The ending page comes in a later order.

- `assets/data/endings.json`: exactly the file in 9.2, character for character.
- `scripts/ui/ending_data.gd`, `class_name EndingData`, a `RefCounted` with static functions `parse(text: String, names: Dictionary)` and `load_file(path: String, names: Dictionary)`, both returning `{data, faults}`, and `check(data: Variant, names: Dictionary)`, returning the list of faults. They make the checks L1 to L3 of 9.3.

`names` is the parsed content of `names.json`, as `Names.load_file` gives it in `data`. `faults` is a list of strings, one for each fault, with the file, the id and what is wrong. With any fault `data` is empty. `check` changes nothing. A missing file is a fault and not a crash.

Check M1 in 12.5 of the spec forbids `scripts/ui/` to name classes of `scripts/sim/` other than `Balance`, with exceptions that do not include this file. So `ending_data.gd` reads its JSON and checks tokens itself, and does not name `Names`. The ids of the rivals may come from `Balance.RIVALS`; the four ending ids may be a constant in this file. The test may use `Names`.

## Scope
New files only: `assets/data/endings.json`, `scripts/ui/ending_data.gd`, `tests/test_ui_ending_data.gd`, and the `.uid` files Godot makes. Other orders are being built at the same time, so change nothing else.

## Done when
- The import and the tests in the top-level README pass.
- H1, H2, H7 and H8 of 9.4 exist and pass. H3 to H6 need the ending page and are for a later order.
- For H1, the test compares the shipped file with the JSON block in `hub/specs/play-screen.md`, or a verifier can do so with a short script and finds them equal.
- Each fault in H2 is tested with its own faulty copy, and the message names the file and the fault. The copy with two faults gives both messages.
- A test loads a path that does not exist and gets one fault and empty data.
- A test shows that `check` leaves the data it was given unchanged.

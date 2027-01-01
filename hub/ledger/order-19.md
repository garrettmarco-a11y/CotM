# Order 19: Agendas and tribunal text: data files and loaders

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/agendas.md (D1 to D3) and hub/specs/scrutiny-and-tribunals.md (D1 and D2)

## Goal
The four Agendas and the texts of the tribunal are data files, with loaders that find every fault. The rules of Agendas and tribunals come in later orders.

- `assets/data/agendas.json`: exactly D2 of `agendas.md`.
- `assets/data/tribunal.json`: exactly D1 of `scrutiny-and-tribunals.md`.
- `scripts/sim/agenda_data.gd`, `class_name AgendaData`, and `scripts/sim/tribunal_text.gd`, `class_name TribunalText`. Both have static functions `parse(text, names, limits)` and `load_file(path, names, limits)`, returning `{data, faults}`, and `check(data, names, limits)`, returning the list of faults. They make the checks of D3 in `agendas.md` and of D2 in `scrutiny-and-tribunals.md`.

`names` is the parsed content of `names.json`: a dictionary from id to `{kind, name, in_text}`, as in D1 of `hub/specs/wizard-and-origins.md`. `limits` for Agendas has `agenda_steps`, a dictionary from Agenda id to its number of steps, and `rivals`, the list of rival ids. The ids in `agenda_steps` are the ones L3 allows. For the tribunal `limits` is empty.

`faults` is a list of strings, one for each fault, with the file, the id or key and what is wrong. With any fault `data` is empty. `check` changes nothing. A missing file is a fault and not a crash.

`scripts/sim/balance.gd`, `scripts/sim/names.gd` and `assets/data/names.json` are being built by other orders at the same time and are not there yet. Do not create them or refer to them. The tests pass the limits (steps 4, 4, 4 and 2; `verum`, `vendex`, `rutilis`) and a dictionary of names written in the test, taken from D1 of `wizard-and-origins.md`. Each loader checks tokens itself.

## Scope
New files only: `assets/data/agendas.json`, `assets/data/tribunal.json`, `scripts/sim/agenda_data.gd`, `scripts/sim/tribunal_text.gd`, `tests/test_agenda_data.gd`, `tests/test_tribunal_text.gd`, and the `.uid` files Godot makes. Change nothing else.

## Done when
- The import and the tests in the top-level README pass.
- These tests of `agendas.md` exist and pass: D3a to D3e.
- These tests of `scrutiny-and-tribunals.md` exist and pass: D2a to D2d.
- D3d and D2d search the string literals in all files of `scripts/sim/`.
- Each fault in D3b and D2b is tested with its own faulty copy, and the message names the file and the fault. Where one change breaks two checks, both messages are there.
- All text is the spec's, character for character.

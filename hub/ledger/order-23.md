# Order 23: Screen: names, amounts, effects and reasons in words

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/play-screen.md (3.2, 3.3, 3.4, 6.9 and 12.1)

## Goal
The screen has one place that finds names and texts by id, and one place that turns ids and numbers into words. Every later page, panel and log line uses them. Both are scripts without a scene.

**`scripts/ui/library.gd`**, `class_name Library`, a `RefCounted`:
- `static func make(data: Dictionary) -> Library`. `data` has the keys `names`, `origins`, `motions`, `rivals`, `agendas`, `tribunal`, `challenges` and, if given, `endings`. Each value is the `data` that the matching loader in `scripts/sim/` returns. `endings` may be missing, because its loader is being built by another order.
- It gives display names, names as used in running text, a rival's full name and `short_name`, and the titles and texts of origins, motions, Censure, Agendas, challenges and their approaches, the tribunal and the endings. All are found by id, with tokens replaced through `Names.fill`.
- An unknown id gives the id itself and reports an error.
- It changes nothing in the data it was given.

**`scripts/ui/words.gd`**, `class_name Words`:
- Every row of both tables in 3.2: amounts with the right sign, singular and plural, prices, and the effects of a motion and of Censure.
- Every row of the table in 3.3, in each place where that reason can be given. The numbers and names in a sentence are passed in by the caller from what the rules report. `words.gd` never works out a count, a limit or a reason.
- The names that are in no data file: Stances, the seven steps, actions, traits if `names.json` lacks them, `Scrutiny`, `Regard`, `Evidence`, `Influence`. They are here and nowhere else in `scripts/ui/`.
- Every written chance, by `Dice.percent_text` and nothing else of `Dice`.
- An id without words is shown as the id, and an error is reported.
- A comment at the top lists the public functions with their arguments, so that later orders can use them without reading the code.

Numbers that are the same in every game are read from `Balance`. Use only characters that section 11 says the default font has: no arrows, stars, triangles or ticks.

`GameState`, `GameData` and other rule classes are being built by another order at the same time and are not there yet. Do not create them or name them. The tests load the data with the loaders in `scripts/sim/` and pass hand-made values for what the rules would report. Lines of the log (section 8) are for a later order.

## Scope
New files only: `scripts/ui/library.gd`, `scripts/ui/words.gd`, `tests/test_ui_library.gd`, `tests/test_ui_words.gd`, `tests/test_ui_rules.gd`, and the `.uid` files Godot makes. Other orders are being built at the same time, so change nothing else.

## Done when
- The import and the tests in the top-level README pass.
- B4 of 3.4 exists and passes: each row of the tables in 3.2, with amounts 1, 2 and -1 where allowed.
- B5 of 3.4 exists and passes: every reason id in the table of 3.3, in each place listed there, gives the sentence of the table, with no id and no brace in it.
- `tests/test_ui_rules.gd` has M1 and M2 of 12.5, over all files that are in the folders when it runs. In M1, `Names` counts as one of the loaders that `library.gd` may name. The test also shows, on a made-up text, that a forbidden class name is found.
- D3f of `council-and-motions.md` exists and passes: the title of `envoys` is "Send envoys to Ithgar".
- A test reads through `Library` every name, title and text it offers from the shipped data, and finds no brace in any.
- A test shows that an unknown id gives the id.

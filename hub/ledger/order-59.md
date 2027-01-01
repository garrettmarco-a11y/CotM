# Order 59: A rival's card speaks about the rival, and no forbidden name is in any text

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/agendas.md (D1 to D3), with hub/specs/play-screen.md (7.3, F4 in 7.4, 12.2)

## Goal
Once the player has found out which Agenda a rival has, the rival's card describes what the rival is doing. Now it shows the text written for the player, so the card says things like "You mean to finish it" about somebody else.

- `assets/data/agendas.json` has the field `rival_text` in all four Agendas, and is the block in D2 of `agendas.md`.
- The loader requires it and checks it like the other texts (D3).
- `Library` has `agenda_rival_text(agenda)`, described in its comment at the top like the others.
- The rival's card shows it directly after `They are working on <title>.` The page where the player chooses an Agenda still shows `text`.

Also, one test reads all of the game's text for names that must not be in it. These are two acceptance lines of the stage, and until now only some of the files are searched.

## Scope
Changed: `assets/data/agendas.json`, `scripts/sim/agenda_data.gd`, `scripts/ui/library.gd`, `scripts/ui/rival_card.gd`, `scenes/ui/rival_card.tscn` if needed, `tests/test_agenda_data.gd`, `tests/test_ui_library.gd`, `tests/test_ui_rival_card.gd`, and any other test that holds its own copy of an Agenda's data and fails without the new field. New: `tests/test_all_text.gd` and its `.uid` file. If that test finds a forbidden name in a file of `assets/data/`, correct it there as `hub/decisions.md` spells it. If the test of that file compares it with a copy written out in the test, correct the copy too, and name it in the report. Other orders are being built at the same time, so change nothing else.

## Done when
- The import and the tests in the top-level README pass, M1 and the font check included.
- D3a passes with the file equal to D2 as it now stands in the spec. D3b has a case for `rival_text` missing, and tests cover it being empty, being a number, and having an unknown token or a stray brace.
- D3d and D3e cover the new texts as well.
- F4 of `play-screen.md` passes as it is now written: for each of the four Agendas, once known, the card has its `rival_text` and not its `text`, and there is no "you" or "your" from `They are working on` to the end of the `rival_text`. The texts of the card are compared with tokens replaced.
- The new text is not on the card when only the kind is known, when nothing is known, when the rival has finished, or when the game is over.
- With the longest `rival_text` the card still fits and scrolls only down, as its present test asks.
- The Agenda page shows `text` and never `rival_text`.
- `tests/test_all_text.gd` reads every text in all files of `assets/data/`, every string in `scripts/ui/` and every text in `scenes/`. Ids and comments do not count. It finds none of: Saurokin, Seral, Gao Atua, Wren Tallis, and the people under "Use with care" in `hub/reference/setting-notes.md` (Sonal, Salazar, Ogden, Firrak, Hermilien, Kairen, Roland Grey), as whole words in any case. It also finds that the arena `kem` is shown as `Kemish Lowlands`, and as `the Kemish Lowlands` inside a sentence.
- The same test shows that the search works: given a text with one of these names, it finds it and names the file. It does not take `Serral` for `Seral`.

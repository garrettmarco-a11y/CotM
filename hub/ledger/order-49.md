# Order 49: Screen: the actions page

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/play-screen.md (3.2, 3.3, 4.3, 6.7, 6.9, 6.10, 12.1 to 12.3, 12.5), with hub/specs/season-and-stances.md (A1, A2), hub/specs/arenas-and-influence.md (R9, W4) and hub/specs/agendas.md (G4 to G7, G9, G10)

## Goal
The player can take every one of the nine actions, seeing its chance, price and consequences first and its result afterwards. The page exists as the scene `actions_page`, which shows `actions` and `action_result` and can be shown alone. The main scene that places it is being built at the same time.

Settled for this page:
- It has `present(picture: Dictionary)` and `signal command(id: String, args: Array)`. The picture has the keys of 12.3 and `library`, a `Library`. `actions` is what `Game.actions()` gives, `table` what `Game.table()` gives, `arenas` what `Game.arenas()` gives.
- It is built from the merged scenes `roll_panel`, `result_panel`, `approach_list` and `vote_table`. The comment at the top of each says what it is given. They are not changed. For opportunities, `EventPage.describe` and `EventPage.approaches` are there to use.
- It sends `act` with [id, choice, boosts], `end_actions` with [], and on `action_result` `next_page` with []. Choosing an action, an arena, a rival, an amount or boosts sends nothing.
- **The result.** The picture has one more key, `added_from`: the number of public entries before the last accepted command, as `Game.log_from()` gives it. If `page` is `actions` and the entries of `view.log` from there on belong to the step `actions` of this season, they are the result of the last action, and it takes the right column until another action is chosen. If there are none, the right column asks the player to choose. What was done is read from these entries. The session will supply the key; tests set it by hand.
- On `action_result`, which comes only when the Agenda is completed, the picture has `page_entries` and `page_from`, the place in `view.log` of the first of them, as on the other reading pages. The page shows the result and Continue, which reads **See how it ends** if `ends_next` is true. No action can be chosen.
- **Gather and Lie low** are written with the number before and after, as in 6.7, through `lines` of the roll panel. Another order, built at the same time, adds `outcomes` in the form of H10 in `challenges.md` to the entries of Gather, Gather Allies, public service, Lie low, Assess, Court and the Agenda. If an entry has such a list, read the change from it, and say what a limit cuts off as 6.9 does. If it has none, use `gives`, `after` and `view`. The page must work with both, and its tests must pass with both.
- The `outcomes` of Invest are a dictionary (R9), and this page puts them into words as in 6.7. Who would lead and what is wasted are read from the entry and never worked out.
- Controls that are a way forward are in the node group `forward` (4.3). End your actions is always enabled.
- The script names no class of `scripts/sim/` except `Balance` (check M1). Phrases that only this page uses are in its own script.
- If one script becomes too long to read well, parts of the page may be scenes or scripts of their own, named `actions_*`.

## Scope
New files only: `scenes/ui/actions_page.tscn`, `scripts/ui/actions_page.gd`, `tests/test_ui_actions_page.gd`, parts named `actions_*` in the same folders if needed, and the `.uid` files Godot makes for them. Other orders are being built at the same time, so change nothing else, the merged components, `library.gd`, `words.gd` and the theme included.

## Done when
- The import and the tests in the top-level README pass, M1 and the font check included.
- Tests may use `Fixtures`, `GameFixtures`, `Game` and every merged rule class.
- E10, E11 and E12 of 6.10 exist and pass, each found by its id.
- E7 for opportunities and E13 for every kind of roll exist for this page: what stands on the page before is what the entry says, and looking leaves the state and the generator's `state` unchanged.
- Each of the nine actions is taken through the page: the test clicks through the window, carries out the command that was sent with `Game.act`, shows the new picture, and finds the changes that were logged. Cover a success and a failure for the actions with a roll.
- Tests cover an uncontested investment with an amount cut off at the limit, a contested one that is won and one that is lost, Imperium with both traits, a step, a culmination, and a Grand Councilor vote that passes and one that fails.
- Tests cover Gather Æther at 9 Æther as Ordo Ars with a made-up entry that has `outcomes`: the page says that only 1 fits, and 9 to 10.
- An action that is not available is dimmed with the reason of its first choice, can be opened, and sends nothing when its button is clicked through the window (B6). With 0 actions left every row has that reason.
- When the page is entered from Delegate, no result is shown.
- A test calls `present` twice with one picture and finds the same texts, then with another picture and finds nothing left of the first, an open action and a chosen boost included.
- At 660 by 492, with the longest texts in the data and each action open in turn, no control is wider than the page and the foot is in sight. What is longer scrolls down.
- Every enabled button can be reached with Tab.

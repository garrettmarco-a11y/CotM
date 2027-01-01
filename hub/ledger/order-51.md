# Order 51: Rules: every action says what it would really change

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/play-screen.md (6.9), with the form of hub/specs/challenges.md (H10), hub/specs/season-and-stances.md (A2), hub/specs/rivals.md (A1, A2, K4) and hub/specs/agendas.md (G5, G6, G10)

## Goal
Before committing, the player is told when a limit cuts a change short, for every action and not only for challenges. Now Gather Allies at 9 Allies says `+2 Allies` although only 1 fits, a culmination that fails at Scrutiny 6 says `+1 Scrutiny`, and Gather Æther at 9 as Ordo Ars says `+3 Æther, making 10`.

The entries of `GeneralActions.entries`, `RivalActions.entries` and `Agenda.entries` get a field `outcomes` in the form of H10:
- With a roll: a list with one item for each number of boosts from 0 to those available, each `{success, failure}`. Each of these is a list of changes `{who, what, where, before, after, amount, due}`, counted from the numbers after the price and those boosts are paid.
- Without a roll: a list with one item, which has `success` only.
- For the Grand Councilor vote, which has no roll but can fail: a list with one item, which has `success` and `failure`.
- Before there is a wizard, or before an Agenda is chosen: an empty list.
- `Effects.foresee` makes the changes, and `Challenges._entry` shows how it is used. A price of Forbidden Arts raises Scrutiny and is counted first. Completing the Agenda is no number of the state, so that change is written as `{who: "player", what: "agenda_completed", where: "", before: 0, after: 1, amount: 1, due: 1}`.
- Backlash is not part of it. It is in the preview already.
- The fields that are there now stay as they are.
- Nothing secret is added: for Assess, the change is that of Evidence and says nothing of what it teaches.

`roll_panel.gd` already shows such a list. Change it only if a test shows that it puts one of the new changes into words wrongly or cannot show an empty list. The actions page, which will show all this, is being built at the same time.

## Scope
Changed: `scripts/sim/general_actions.gd`, `scripts/sim/rival_actions.gd`, `scripts/sim/agenda.gd`, `tests/test_general_actions.gd`, `tests/test_rival_actions.gd`, `tests/test_agenda.gd`, `tests/test_ui_roll_panel.gd`, and if needed `scripts/ui/roll_panel.gd`. If `Effects.foresee` has a fault that these tests show, it may be repaired in `scripts/sim/effects.gd` with a test in `tests/test_effects.gd`. Other orders are being built at the same time, so change nothing else.

## Done when
- The import and the tests in the top-level README pass.
- For every action and choice of the three classes, and for each number of boosts, a test compares `outcomes` with the changes that are logged after the price and the boosts when the action is carried out through `apply`, both for a success and for a failure. `learned`, Backlash and the completion of the Agenda are left out of the comparison. It does so at ordinary numbers, with every number at its highest and at its lowest.
- Tests on the roll panel find `+2 Allies (only 1 fits)` for Gather Allies with 9 Allies, `+3 Æther (only 1 fits)` for Gather Æther at 9 as Ordo Ars, and for a culmination at Scrutiny 6 that a failure can raise it no higher.
- A test covers Gather Allies with 9 Allies and 1 boost: the Ally spent is counted first, so that both fit.
- A test covers a step of Forbidden Arts at Scrutiny 5 and the Grand Councilor vote with 0 Prestige, as far as the rules allow them to be read.
- Reading the entries leaves the state and the generator as they were.
- For K4a to K4e of `rivals.md`, the entries of all three classes are equal within each set of copies.

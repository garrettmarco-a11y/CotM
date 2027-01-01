# Order 9: Spec: Scrutiny, Backlash and tribunals

- Type: spec
- Maker: analyst-1

- Type: spec

## Goal
`hub/specs/scrutiny-and-tribunals.md` defines how the Council's suspicion of the player rises, falls and is judged. Sources: `hub/decisions.md` (Scrutiny and tribunals; Backlash under Rolls), which wins, and `hub/gdd.md`.

It covers:
- Scrutiny from 0 to 6, starting at 0, what happens at both limits, and a list of every source that raises or lowers it with the spec that owns each.
- Backlash: exactly which rolls can cause it, how 1s are counted with boosts and modifiers included, that it applies on success and on failure, and its order relative to the roll's other effects. Give the chance of Backlash by number of dice, and say whether it is shown before the player commits.
- When a tribunal is due: checked as a Council begins, after Income, and replacing the motion. State what happens to the season's motion and that the player's own motion is unavailable.
- The tribunal vote: how each rival votes by Regard, the two Orders without a rival, the player having no vote, a second vote for a rival who has completed their Agenda, and one more vote to expel for each tribunal already survived.
- Swaying in a tribunal: its price, its limit, that it makes a rival abstain, and which rivals can be swayed.
- The result: expelled only if more vote to expel than not, otherwise Scrutiny falls to 2 and 1 Prestige is lost, including at 0 Prestige.
- What the player is shown: the warning before a tribunal is due, each expected vote, and the count as it stands.
- Short text for the tribunal opening, survival, expulsion and Backlash, with the JSON file under `assets/data/` that holds it. The rules contain none of it. Text must not state what gods or magic really are and must name nobody from the timeline; see `hub/reference/setting-notes.md`.

Leave to other specs, naming the file and not restating the rule: dice pools and chance (`dice-and-boosts.md`), general vote counting and ordinary sway (`council-and-motions.md`), the Lie low action and endings (`season-and-stances.md`), schemes (`rivals.md`). These are being written at the same time and may not exist yet.

Ids: Orders `indago`, `verum`, `ars`, `vendex`, `aedilis`, `rutilis`. Rules live in `scripts/sim/` and numbers in `scripts/sim/balance.gd`.

## Scope
`hub/specs/scrutiny-and-tribunals.md` only.

## Done when
- Only that file is changed.
- Every bullet under Scrutiny and tribunals, and the Backlash bullet, in `hub/decisions.md` is covered and none is contradicted.
- The table of Backlash chances covers 1 to 8 dice, and a verifier can reproduce it by calculation.
- At least five worked tribunals are given, including a tie, a swayed rival, a second tribunal, and a rival with two votes.
- Every rule has a test description with fixed inputs and an expected result, including Scrutiny of 4 and 5 as a Council begins.
- Choices the owner did not settle are listed under "Open questions" with the default taken.

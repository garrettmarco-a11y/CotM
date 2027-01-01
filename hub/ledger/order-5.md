# Order 5: Spec: arenas and Influence

- Type: spec
- Maker: analyst-1

- Type: spec

## Goal
`hub/specs/arenas-and-influence.md` defines the twelve arenas and how Influence works in them. Sources: `hub/decisions.md` (Arenas and Influence; the Invest action), which wins, and `hub/gdd.md`.

It covers:
- The twelve arenas, their kinds, the limits of 0 to 10, and starting Influence for the player and each rival.
- The difference between unused Influence this season and Influence invested in an arena.
- Invest: up to 3 unused Influence into one arena, and what happens to any part that would pass 10.
- Contested investment: when it applies, who the strongest rival is when several tie, the opposed Charisma roll, the result of winning and losing, the rounding, and the loss of Regard. State whether boosts may be used, and what the player is shown before committing.
- Which gains are investments that can be contested, and which are direct changes that cannot, such as those from challenges and motions.
- Leading an arena: the exact condition, each benefit, when it arrives or applies, and what happens when the lead is gained or lost during a season.
- What the rules report about each arena: the player's and every rival's Influence, who leads, and what changed last season.

Leave to other specs, naming the file and not restating the rule: rolls (`dice-and-boosts.md`), when income arrives and unused Influence is lost (`season-and-stances.md`), how Orders without rivals vote (`council-and-motions.md`), how rivals choose arenas (`rivals.md`). These are being written at the same time and may not exist yet.

Ids: `kem`, `roth`, `ithgar`, `koinon`, `ocelots`, `alisei`, `indago`, `verum`, `ars`, `vendex`, `aedilis`, `rutilis`. Display names come from `assets/data/names.json`. Rules live in `scripts/sim/` and numbers in `scripts/sim/balance.gd`.

## Scope
`hub/specs/arenas-and-influence.md` only.

## Done when
- Only that file is changed.
- Every bullet and every benefit row under Arenas and Influence in `hub/decisions.md` is covered and none is contradicted.
- A table of at least eight worked investments gives the player's and rivals' Influence before, whether it is contested, and the result for a win and a loss. It includes investing 1 and losing, a tie between rivals, and an arena near 10.
- Every rule has a test description with fixed inputs and an expected result, including one for each arena benefit.
- Choices the owner did not settle are listed under "Open questions" with the default taken.

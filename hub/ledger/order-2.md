# Order 2: Spec: dice, boosts and the chance shown

- Type: spec
- Maker: analyst-1

- Type: spec

## Goal
`hub/specs/dice-and-boosts.md` defines every roll in the game exactly enough to build and test it without further questions. Sources: `hub/decisions.md` (Rolls), which wins over everything else, and `hub/gdd.md` (Dice).

It covers:
- Dice pool: trait, modifiers, boosts, the minimum of 1 die, and the order these are applied in.
- Success on 4, 5 or 6; ordinary difficulty; opposed rolls, where the difficulty is the other side's successes. State what happens on a tie and when either side rolls no successes.
- Boosts: which Background matches which trait, the usual limit of 2, how a caller gives another limit (3 for a culmination, 5 for one challenge approach), what is spent, and how Apprenti become busy instead.
- The exact chance for ordinary and opposed rolls: formulas, and a table of worked values.
- What a roll preview contains before the player commits: chance, each part of the pool by source, difficulty or the opponent's dice, and the boosts available. Say how a caller adds rewards and prices to it.
- What a roll result contains, including the count of 1s on a Magery roll, so that Backlash can be applied.
- The injected `RandomNumberGenerator`, the order in which dice are drawn from it, and how a test fixes an outcome.

Leave to other specs, naming the file and not restating the rule: how traits are set (`wizard-and-origins.md`), Stance modifiers (`season-and-stances.md`), arena bonuses (`arenas-and-influence.md`), the effect of Backlash (`scrutiny-and-tribunals.md`). These are being written at the same time and may not exist yet.

Ids: traits `potence`, `charisma`, `foresight`, `magery`; Backgrounds `aether`, `allies`, `apprenti`, `prestige`, `resources`. Rules live in `scripts/sim/` and numbers in `scripts/sim/balance.gd`.

## Scope
`hub/specs/dice-and-boosts.md` only.

## Done when
- Only that file is changed.
- Every bullet under Rolls in `hub/decisions.md` is covered and none is contradicted. The effect of Backlash may be a reference.
- The worked values include at least four ordinary rolls and two opposed rolls, and a verifier can reproduce each by calculation.
- Every rule has a test description with fixed inputs and an expected result, including the 10,000 seeded rolls check to within two points.
- Edge cases covered: a pool reduced below 1 die, a difficulty above the pool size, no Background to boost with, and all Apprenti busy.
- Choices the owner did not settle are listed under "Open questions" with the default taken.

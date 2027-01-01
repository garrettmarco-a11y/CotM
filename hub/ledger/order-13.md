# Order 13: All balance numbers, and the dice

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/dice-and-boosts.md

## Goal
`scripts/sim/balance.gd` holds every number of the rules, and `scripts/sim/dice.gd` does every roll, chance, preview and result as the spec says. Later orders read these numbers and do not add their own.

**`scripts/sim/balance.gd`**, `class_name Balance`, constants only. It has every constant in these tables, with exactly the names and values given there:
- section 2 of `hub/specs/wizard-and-origins.md`
- the section "Numbers in `scripts/sim/balance.gd`" of `dice-and-boosts.md`, `season-and-stances.md`, `arenas-and-influence.md`, `council-and-motions.md`, `rivals.md`, `agendas.md`, `scrutiny-and-tribunals.md` and `challenges.md`

Four constants are tables. Use these shapes, with the keys in the order of the spec's own table:
- `STANCES[id]`: `{actions, influence, aether, gift, scrutiny, dice, scheme_dice, assess_dice}`. `gift` is 1 for `respite` and 0 for the rest. `scrutiny` is -1 for `respite` and 0 for the rest. `dice` is a dictionary from trait id to amount, empty when there is none. The values are in T1 of `season-and-stances.md`.
- `ARENA_BENEFITS[id]`: `{income, dice}`, both dictionaries from id to amount, either of which may be empty. Example: `kem` has income `{resources: 1}`, `ithgar` has income `{scrutiny: -1}`, `koinon` has dice `{foresight: 1}`. Only the six arenas with a benefit are in it. The values are in R7 of `arenas-and-influence.md`.
- `AGENDAS[id]`: `{foundation, traits, price, step_scrutiny, steps}`. `foundation` is `{orders: 2, influence: 2}` for `canto_magica`, `{arena: vendex, influence: 3}` for `forbidden_arts`, `{influence: 4}` for `imperium` and `{prestige: 4}` for `grand_councilor`. `traits` is a list of trait ids, `price` a dictionary from Background id to amount.
- `BOOST_BACKGROUND[trait id]`: the Background id.

Where a table repeats a number that also has a constant of its own, write it once and refer to it.

**`scripts/sim/dice.gd`**, `class_name Dice`, a `RefCounted` with static functions: R1 to R10 of `dice-and-boosts.md`, with the function names and fields of R8, R9 and R10. It takes its numbers from `Balance`.

**`tests/find_seed.gd`**: the helper of R9 that finds a seed for a wanted outcome.

R6 is about the order in which a caller pays. Here, test only what `Dice` reports for it: `spent`, `made_busy`, and the refusal of too many boosts with the generator unchanged. Changing a wizard comes in a later order.

In string literals under `scripts/sim/` use ids only, never a display name or title.

## Scope
New files only: `scripts/sim/balance.gd`, `scripts/sim/dice.gd`, `tests/find_seed.gd`, `tests/test_balance.gd`, `tests/test_dice.gd`, and the `.uid` files Godot makes for them. Other orders are being built at the same time, so change nothing else.

## Done when
- The import and the tests in the top-level README pass.
- `tests/test_balance.gd` checks every constant in the nine tables against the value in its spec.
- `tests/test_dice.gd` has every test in R1 to R5 and R7 to R10 of `dice-and-boosts.md`, including every row of the worked values and the 10,000 seeded rolls.
- `scripts/sim/dice.gd` contains no `randi()`, `randf()`, `randomize`, `.shuffle(`, `.pick_random(` or `RandomNumberGenerator.new`.
- Changing `SUCCESS_FACE` in a throwaway copy changes the chances, which shows that the formula uses the constants.

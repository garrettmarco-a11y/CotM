# Dice, boosts and the chance shown

How every roll in the game is built, previewed, rolled and reported. The sources
are "Rolls" in `hub/decisions.md`, which wins over this file, and "Dice" in
`hub/gdd.md`.

Rules owned by other specs, and only named here:

| Rule | Spec |
|---|---|
| Trait values, how Magery is worked out, what an Order gives, limits of Backgrounds | `wizard-and-origins.md` |
| Stance modifiers, and the season step in which busy Apprenti return | `season-and-stances.md` |
| Dice from leading an arena, contested investments | `arenas-and-influence.md` |
| What Backlash does | `scrutiny-and-tribunals.md` |

## What the player sees and does

1. The player looks at something that needs a roll. Nothing has been spent yet. They see the chance, every part of the dice pool by source, the difficulty or the other side's dice, the price, and what success and failure bring. A Magery roll also shows the chance of Backlash.
2. They choose how many boosts to add, from 0 up to the number available. The chance changes with each one. If no boost is available, the reason is shown.
3. They commit, or back out at no cost.
4. On commit the price and the boosts are paid, the dice are rolled, and every die is shown with the result.

Example, a player with Charisma 3 in the Aggressive Stance and 2 Allies, with one boost chosen:

```
Win over the officers                         Chance 13%
Charisma 3   Aggressive -1   Allies +1        3 dice
Needs 3 successes (each 4, 5 or 6)
Boost with Allies: 1 of 2 chosen
```

## Terms

- **Roller:** the side whose success is being tested. It is the player for everything the player attempts, and the rival for everything a rival attempts.
- **Opponent:** the other side of an opposed roll.
- **Held:** how many of a Background the player has. For Apprenti this includes the busy ones.
- **Free:** held, minus busy. Only Apprenti can be busy.
- **Price:** what the attempt itself costs, apart from boosts.

## Rules

Each rule ends with its test. "3 dice, difficulty 2" means a finished pool of 3.
Dice written `[4, 1, 6]` are given faces, passed to `resolve` (see R9).

### R1. The dice pool

The pool is worked out in this order:

1. Start with the trait's value.
2. Add all modifiers together, positive and negative. The caller supplies them, and passes only those that apply to this roll. Their order makes no difference.
3. If the total is below 1, raise it to 1.
4. Add 1 die for each boost used.

Raising to 1 comes before boosts, so a boost always adds a die. There is no upper limit on the pool. The opponent's pool uses steps 1 to 3 and never has boosts.

A rival has no traits. Its pool has a base number of dice, set by the rivals' rules (4 in Stage 1), in place of step 1.

**Test:**

| Trait value | Modifiers | Boosts | Dice |
|---|---|---|---|
| 3 | none | 0 | 3 |
| 3 | +1, -1, +2 | 0 | 5 |
| 3 | +1 | 2 | 6 |
| 2 | -1 | 0 | 1 |
| 1 | -1 | 0 | 1 |
| 1 | -3 | 0 | 1 |
| 1 | -3, +1 | 0 | 1 |
| 1 | -3 | 2 | 3 |

### R2. Successes and an ordinary roll

Dice have six sides. Each 4, 5 or 6 is one success; 1, 2 and 3 are none. An ordinary roll succeeds if the number of successes is equal to or greater than the difficulty.

- Extra successes have no effect.
- A difficulty above the number of dice cannot be reached. The chance is 0, and the player may still commit. The dice are rolled and the roll fails.
- A difficulty of 0 always succeeds, and the dice are still rolled. A negative difficulty is a caller's mistake; see R9.
- An approach with `"trait": "none"` in the challenge data is not a roll. The caller applies its success without using these rules, and nothing is drawn from the generator.

**Test:**

| Dice | Difficulty | Successes | Result |
|---|---|---|---|
| `[4, 5, 6]` | 3 | 3 | success |
| `[1, 2, 3]` | 1 | 0 | failure |
| `[3, 4, 6]` | 2 | 2 | success |
| `[3, 4, 2]` | 2 | 1 | failure |
| `[6, 6]` | 3 | 2 | failure |
| `[1]` | 0 | 0 | success |

### R3. An opposed roll

Both sides roll. The roller's difficulty is the opponent's number of successes, and the roller succeeds under R2.

- **Tie: the roller wins,** because their successes reach the difficulty. This holds whichever side is the roller. When a rival is the roller against the player, the rival wins ties.
- **The opponent rolls no successes:** the difficulty is 0, so the roller wins, even with no successes of their own.
- **The roller rolls no successes** and the opponent rolls at least one: the roller fails.

**Test:**

| Roller | Opponent | Result for the roller |
|---|---|---|
| `[4, 5, 1]` | `[6, 2, 1, 1]` | 2 against 1, success |
| `[4, 5, 1]` | `[6, 4, 1, 1]` | 2 against 2, success |
| `[4, 1, 1]` | `[6, 4, 1, 1]` | 1 against 2, failure |
| `[1, 2, 3]` | `[1, 1, 2, 3]` | 0 against 0, success |
| `[1, 2, 3]` | `[4, 1, 2, 3]` | 0 against 1, failure |

### R4. Which Background boosts which trait

| Trait | Background |
|---|---|
| `charisma` | `allies` |
| `magery` | `aether` |
| `potence` | `resources` |
| `foresight` | `apprenti` |

`prestige` never boosts a roll. Each point used gives 1 die, so 2 Allies give 2 dice. Only the player boosts, and only as the roller.

**Test:** a preview for each of the four traits, with 5 of the matching Background held and none busy, names the Background above and has 2 boosts available. A rival's roll has no Background and 0 available.

### R5. How many boosts are available

```
free      = max(0, held - busy)              busy is 0 except for Apprenti
available = max(0, min(limit, free - price in that same Background))
```

- The **limit** is 2 unless the caller gives another. A given limit replaces 2 and is not added to it. An Agenda culmination gives 3. A challenge approach gives the `boost_limit` in its data; one approach, "Seek an audience with the King", has 5.
- The price is set aside first, so a player with 1 Æther facing a price of 1 Æther has nothing left to boost with.
- When none is available, the preview gives the first of these reasons that is true:

| Reason id | When |
|---|---|
| `not_allowed` | the limit is 0, or the roll has no Background |
| `none_held` | held is 0 |
| `all_busy` | the Background is Apprenti and none is free |
| `needed_for_price` | what is free all goes on the price |

Whether the price itself can be paid is for the caller to check. A price that cannot be paid leaves 0 boosts.

**Test:**

| Trait | Held | Busy | Price | Limit given | Available | Reason |
|---|---|---|---|---|---|---|
| charisma | 5 | 0 | none | none | 2 | |
| charisma | 1 | 0 | none | none | 1 | |
| magery | 5 | 0 | 1 Æther | 3 | 3 | |
| magery | 3 | 0 | 1 Æther | 3 | 2 | |
| charisma | 7 | 0 | none | 5 | 5 | |
| charisma | 4 | 0 | none | 5 | 4 | |
| charisma | 1 | 0 | 1 Resource | none | 1 | |
| potence | 0 | 0 | none | none | 0 | `none_held` |
| magery | 1 | 0 | 1 Æther | none | 0 | `needed_for_price` |
| foresight | 3 | 1 | none | none | 2 | |
| foresight | 3 | 2 | none | none | 1 | |
| foresight | 2 | 2 | none | none | 0 | `all_busy` |
| charisma | 5 | 0 | none | 0 | 0 | `not_allowed` |

### R6. Paying for boosts

On commit, things happen in this order:

1. The number of boosts is checked against the number available. If it is negative or too high, nothing is paid or rolled.
2. The caller pays the price.
3. The boosts are paid. Allies, Æther and Resources fall by 1 for each boost. Apprenti stay the same, and the number busy rises by 1 for each boost.
4. The dice are rolled.
5. The caller applies Backlash, if any, and then the success or failure.

Boosts are paid whether or not the roll succeeds, and are never given back. Backing out before commit pays nothing.

Apprenti who are busy, from a boost or from being delegated, cannot boost or be delegated until they return next season. An Apprenti gained during a season is free. If Apprenti are lost, free ones go first, and the number busy is never more than the number held.

**Test:**

| Before | Commit | After |
|---|---|---|
| 3 Æther | Magery, price 1 Æther, 2 boosts | 0 Æther |
| 2 Allies | Charisma, 0 boosts | 2 Allies |
| 3 Resources | Potence, 1 boost, dice all 1 (failure) | 2 Resources |
| 3 Apprenti, 1 busy | Foresight, 2 boosts | 3 Apprenti, 3 busy; the next Foresight preview has 0 boosts, `all_busy` |
| 2 Apprenti, 2 busy | lose 1 Apprenti | 1 Apprenti, 1 busy |
| 3 Apprenti, 1 busy | lose 1 Apprenti | 2 Apprenti, 1 busy |
| 1 Ally | Charisma, 2 boosts | refused: 1 Ally, and the generator's `state` is unchanged |
| 10 Æther | Magery, price 1, 2 boosts, success gives 5 Æther | 10 Æther (10 - 3 + 5, held to the maximum of 10) |

### R7. The exact chance

With `n` dice and `C(n, k)` the number of ways to choose `k` from `n`:

**Ordinary, difficulty `d`:**

```
chance(n, d) = [ C(n, d) + C(n, d+1) + ... + C(n, n) ] / 2^n
chance is 1 when d = 0, and 0 when d > n
```

**Opposed, roller has `n` dice and opponent has `m`:**

```
opposed(n, m) = sum for j = 0..m of  C(m, j) / 2^m * chance(n, j)
```

With a success on 4, 5 or 6 this equals `chance(n + m, m)`, which is a quick way to check it by hand.

**Backlash, two or more 1s on `n` dice** (Magery rolls only):

```
backlash(n) = 1 - (5/6)^n - n * (1/6) * (5/6)^(n-1)
```

The chance of Backlash does not depend on the difficulty, and is 0 with 1 die.

The code works from the constants in `balance.gd`, so that the chance stays exact if the owner changes them. With `p` the share of faces that succeed, now 3/6, the chance of exactly `k` successes is `C(n, k) * p^k * (1-p)^(n-k)`. The shortcut `chance(n + m, m)` is only true for `p` = 1/2, so it belongs in the tests and not in the rules.

The chance is never estimated by rolling, and working it out draws nothing from the generator. It must be right for up to 30 dice in all.

**Worked values, ordinary:**

| Example | Dice | Difficulty | Fraction | Chance | Shown |
|---|---|---|---|---|---|
| Trait 2, difficulty 2 | 2 | 2 | 1/4 | 25% | 25% |
| Trait 3, difficulty 2 | 3 | 2 | 4/8 | 50% | 50% |
| Trait 3, difficulty 3 | 3 | 3 | 1/8 | 12.5% | 13% |
| Trait 3, 1 boost, difficulty 2 | 4 | 2 | 11/16 | 68.75% | 69% |
| Trait 3, 2 boosts, difficulty 2 | 5 | 2 | 26/32 | 81.25% | 81% |
| Trait 3, 2 boosts, difficulty 3 | 5 | 3 | 16/32 | 50% | 50% |
| Culmination: Magery 3, Indago +1, Studious +1, 3 boosts | 8 | 4 | 163/256 | 63.671875% | 64% |
| The King: Charisma 3, 5 boosts | 8 | 5 | 93/256 | 36.328125% | 36% |
| The King: Charisma 3, no boosts | 3 | 5 | 0/8 | 0% | 0% |
| A rival's 4 dice, difficulty 2 | 4 | 2 | 11/16 | 68.75% | not shown |

**Worked values, opposed:**

| Example | Roller | Opponent | Fraction | Chance | Shown |
|---|---|---|---|---|---|
| Contest: Charisma 2 | 2 | 4 | 22/64 | 34.375% | 34% |
| Contest: Charisma 3 | 3 | 4 | 64/128 | 50% | 50% |
| Contest: Charisma 3, 1 boost | 4 | 4 | 163/256 | 63.671875% | 64% |
| Contest: Charisma 3, 2 boosts | 5 | 4 | 382/512 | 74.609375% | 75% |
| Scheme: a rival against Foresight 3, Guarded +2 | 4 | 5 | 256/512 | 50% | not shown |

**Worked values, Backlash:**

| Magery dice | Fraction | Chance |
|---|---|---|
| 1 | 0 | 0% |
| 2 | 1/36 | 2.7778% |
| 3 | 2/27 | 7.4074% |
| 4 | 19/144 | 13.1944% |
| 5 | 763/3888 | 19.6245% |
| 8 | 663991/1679616 | 39.5323% |

**Tests:**

- Every row of the three tables, to within 0.000001 of its fraction.
- For every `n` and `m` from 1 to 10, `opposed(n, m)` equals `chance(n + m, m)` to within 0.000001.
- **10,000 seeded rolls.** For each row below, make one generator with `seed = 1` and make 10,000 rolls in a row through `roll`, without setting the seed again. The count must be in the range, which is the exact chance plus or minus two points.

| Roll | Counted | Expected | Range |
|---|---|---|---|
| 3 dice, difficulty 2 | successes | 5,000 | 4,800 to 5,200 |
| 5 dice, difficulty 2 | successes | 8,125 | 7,925 to 8,325 |
| 8 dice, difficulty 4 | successes | 6,367.2 | 6,168 to 6,567 |
| 8 dice, difficulty 5 | successes | 3,632.8 | 3,433 to 3,832 |
| 3 dice against 4 | successes | 5,000 | 4,800 to 5,200 |
| 5 dice against 4 | successes | 7,460.9 | 7,261 to 7,660 |
| 4 Magery dice, difficulty 2 | Backlash | 1,319.4 | 1,120 to 1,519 |

### R8. The preview

The preview is made before the player commits. Making it changes nothing and draws nothing from the generator.

| Field | Contents |
|---|---|
| `kind` | `ordinary` or `opposed` |
| `trait_id` | the trait rolled, or `""` for a rival |
| `parts` | a list of `{source, amount}`: the trait first, then each modifier that is not 0, in the order given. If R1 raised the pool to 1, a last part `minimum` holds the dice added. The amounts add up to `base_dice` |
| `base_dice` | the dice before boosts |
| `difficulty` | for an ordinary roll |
| `opponent_dice`, `opponent_parts` | for an opposed roll, in the same form as the roller's |
| `boost_background` | the matching Background, or `""` for a rival |
| `boost_limit`, `boosts_available`, `boost_blocked` | from R5. `boost_blocked` is the reason id, or `""` when a boost is available |
| `options` | one entry for each number of boosts from 0 to `boosts_available`: `{boosts, dice, chance, backlash_chance}` |
| `price`, `on_success`, `on_failure` | from the caller, below |

- Sources are ids, for example `charisma`, `order:indago`, `stance:aggressive`, `arena:koinon`, `rival`. The interface looks up the display names. When boosts are chosen, it adds a part for the Background.
- `chance` and `backlash_chance` run from 0 to 1 and are not rounded. `backlash_chance` is 0 when the trait is not Magery.
- **Rewards and prices.** The caller passes `price`, `on_success` and `on_failure` as dictionaries from an id to an amount, with the same ids as `hub/reference/challenges.json`, for example `{"allies": 1, "aether": 1}`. Any of them may be empty. They are copied into the preview unchanged. The roll rules read only one thing from them: the price in the boosting Background, for R5.
- A change to the wizard, an arena or a Stance makes a preview out of date. The caller makes a new one.
- **Rolls the player does not choose,** such as a rival's plan or scheme, use the same rules, and no preview is shown for them.

**How a chance is written.** Exactly 0 is `0%` and exactly 1 is `100%`. Otherwise, below 0.01 is `<1%`, above 0.99 is `>99%`, and anything else is rounded to the nearest whole percent, halves up. So `0%` always means impossible and `100%` always means certain.

**Tests:**

- Charisma 3, modifiers `stance:aggressive` -1 and `arena:roth` 0, 2 Allies held, difficulty 3, price `{"resources": 1}`, `on_success` `{"invest": 4, "allies": 1}`, `on_failure` `{"prestige": -1}`. Expect parts `charisma` 3 and `stance:aggressive` -1; `base_dice` 2; `boost_background` `allies`; `boosts_available` 2; `boost_blocked` `""`; options with 2, 3 and 4 dice and chances 0, 0.125 and 0.3125; `backlash_chance` 0 in each; and the three dictionaries unchanged.
- Charisma 1, `stance:studious` -3, 0 Allies, difficulty 1. Expect parts 1, -3 and `minimum` 3; `base_dice` 1; one option, with chance 0.5; `boost_blocked` `none_held`.
- Magery 3, 2 Æther, difficulty 2. Expect chances 0.5, 0.6875 and 0.8125, and Backlash chances 2/27, 19/144 and 763/3888.
- Opposed, Charisma 3 with 2 Allies against a rival with 4 dice. Expect `opponent_dice` 4, `opponent_parts` with `rival` 4, and chances 0.5, 0.63671875 and 0.74609375.
- Making a preview leaves the generator's `state` and all the caller's inputs unchanged.
- Written chances: 0 is `0%`; 1/128 is `<1%`; 0.125 is `13%`; 0.6875 is `69%`; 0.99 is `99%`; 255/256 is `>99%`; 1 is `100%`.

### R9. Rolling, and what can be called

The rules are in `scripts/sim/dice.gd`, a `RefCounted` class named `Dice` with static functions. It knows nothing about the wizard, rivals or scenes.

| Function | Does |
|---|---|
| `chance(dice, difficulty)`, `opposed_chance(dice, opponent_dice)`, `backlash_chance(dice)` | R7 |
| `percent_text(chance)` | writes a chance as in R8 |
| `preview(request)` | makes the preview |
| `draw(count, rng)` | draws `count` faces |
| `resolve(preview, boosts, dice, opponent_dice)` | works out the result from given faces, with no randomness |
| `roll(preview, boosts, rng)` | checks the boosts, draws the dice, and returns what `resolve` returns |

The request is a dictionary:

| Field | Contents | If left out |
|---|---|---|
| `trait_id` | the trait, or `""` for a rival | `""` |
| `base` | the trait's value, or a rival's dice | required |
| `modifiers` | a list of `{source, amount}` | none |
| `difficulty` | for an ordinary roll | one of these two, and only one, is required |
| `opponent` | for an opposed roll: `{trait_id, base, modifiers}` | |
| `held`, `busy` | of the matching Background | 0 |
| `boost_limit` | another limit | 2 |
| `price`, `on_success`, `on_failure` | R8 | empty |

When `trait_id` is `""`, the first part's source is `rival`.

`trait` is a reserved word in GDScript, so variables and fields are named `trait_id`.

**Mistakes by the caller.** `preview` returns an empty dictionary if the difficulty is negative, or if both or neither of `difficulty` and `opponent` are given. `resolve` returns one if the number of boosts is not available or the number of faces does not match the pool. `roll` returns one if the number of boosts is not available. In every case nothing is drawn.

**The generator.** One `RandomNumberGenerator` is passed in. The rules never make their own, never set its seed, and never use the global random functions.

- Each die is one call to `rng.randi_range(1, 6)`.
- The roller's dice are drawn first, then the opponent's.
- In the roller's pool, the dice from the trait and modifiers come first and the boost dice last. The faces are kept in the order drawn.
- Every die is drawn, even when the result is already certain.

**Tests:**

- With `seed = 1`, `roll` on 3 dice against 4 gives the faces that seven direct calls to `randi_range(1, 6)` give on a second generator with `seed = 1`: the first three are the roller's and the last four are the opponent's. Both generators end with the same `state`.
- With `seed = 1` each time, a roll with base 3 and no boosts, and one with 2 boosts, have the same first three faces.
- 1 die at difficulty 3 still draws one die. 3 dice at difficulty 0 still draw three.
- The same seed and the same requests, 100 times in a row, give identical results in two runs.
- `preview` with difficulty -1, with both `difficulty` and `opponent`, and with neither, gives an empty dictionary each time.
- `resolve` with 2 faces for a pool of 3 gives an empty dictionary.

**How a test fixes an outcome.**

- *To test rules on given dice,* call `resolve` with the faces. No generator is needed. This is the usual way.
- *To test a whole action both ways,* find a seed. A helper in `tests/` tries seeds 1, 2, 3 and so on up to 10,000. For each it makes a new generator, draws the roller's dice and then the opponent's with `draw`, passes them to `resolve`, and stops at the first seed with the wanted outcome. The test sets `rng.seed` to it just before the action's roll. If the action draws anything else first, the helper makes the same draws first.
- An outcome with a chance of 0 cannot be found this way. The test gives the wizard enough dice for both outcomes to be possible.
- Tests do not extend `RandomNumberGenerator` to return chosen numbers, because Godot 4.8 refuses to load a script that replaces `randi_range` (a warning it treats as an error).

### R10. The result

| Field | Contents |
|---|---|
| `kind`, `trait_id` | as in the preview |
| `success` | true or false, for the roller |
| `dice` | the roller's faces, in the order drawn |
| `successes` | how many are 4, 5 or 6 |
| `difficulty` | the number needed. For an opposed roll, the opponent's successes |
| `opponent_dice` | the opponent's faces, or empty |
| `ones` | how many of the roller's faces are 1. Counted for every trait |
| `backlash` | true if `trait_id` is `magery` and `ones` is 2 or more, whether or not the roll succeeded |
| `chance` | the chance in the preview for the boosts used |
| `boosts` | how many were used |
| `boost_background` | what they were paid with |
| `spent` | how much that Background falls. 0 for Apprenti |
| `made_busy` | how many Apprenti become busy. 0 for the others |

The result reports and does not act. The caller takes `spent` and `made_busy` from the wizard, and applies Backlash (`scrutiny-and-tribunals.md`) and the outcome, so that the state is as if done in the order in R6. All dice in the pool count towards `ones`, boost dice included. The opponent's dice never do, and a rival's roll never causes Backlash.

**Test:**

| Roll | Dice | Expect |
|---|---|---|
| Magery, difficulty 2 | `[1, 1, 5, 6]` | success, `ones` 2, `backlash` true |
| Magery, difficulty 2 | `[1, 1, 1]` | failure, `ones` 3, `backlash` true |
| Magery, difficulty 2 | `[1, 3, 5]` | failure, `ones` 1, `backlash` false |
| Magery, base 2, 2 boosts, difficulty 1 | `[1, 4, 1, 2]` | success, `backlash` true, `spent` 2, `made_busy` 0 |
| Charisma, difficulty 2 | `[1, 1, 5]` | failure, `ones` 2, `backlash` false |
| Foresight, base 2, 1 boost, difficulty 2 | `[4, 2, 6]` | success, `spent` 0, `made_busy` 1, `chance` 0.5 |
| Charisma 3 against a rival's 4 | `[4, 5, 2]`, `[1, 1, 6, 2]` | success, `successes` 2, `difficulty` 1, `ones` 0, `backlash` false |
| A rival's 4, difficulty 2 | `[1, 1, 4, 4]` | success, `ones` 2, `backlash` false |

## Numbers in `scripts/sim/balance.gd`

| Constant | Value |
|---|---|
| `DIE_SIDES` | 6 |
| `SUCCESS_FACE` (this or higher) | 4 |
| `MIN_DICE` | 1 |
| `BOOST_LIMIT` | 2 |
| `CULMINATION_BOOST_LIMIT` | 3 |
| `BACKLASH_ONES` | 2 |
| `BOOST_BACKGROUND` | the table in R4 |

The limit of 5 for the King is in the challenge data, not here.

**Test:** the constants have these values.

## Open questions

Each has a default, which is what this spec says above.

1. **Is a pool raised to 1 die before or after boosts?** Default: before, so a boost is never wasted. It cannot matter with the Stage 1 numbers, where a trait is at least 2 and no Stance takes more than 1.
2. **Who wins a tie when a rival schemes against the player?** Default: the rival, because they are the roller and `hub/decisions.md` says a roll succeeds when successes reach the difficulty. The simulation gave that tie to the player, so schemes will work somewhat more often than in its results.
3. **Can the player boost when defending,** as with Foresight against a scheme? Default: no. The rival acts and the player commits to nothing.
4. **Can the player commit to a roll with a chance of 0?** Default: yes, shown as `0%`.
5. **Which Apprenti are lost first, free or busy?** Default: free.
6. **How finely is the chance shown?** Default: to a whole percent. The exact value is in the preview if the owner wants a decimal.
7. **Is the chance of Backlash shown?** Default: yes, for Magery rolls, because consequences are shown before the player commits.

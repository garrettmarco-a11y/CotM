# Arenas and Influence

The twelve arenas, how Influence gets into them, when an investment is contested,
and what leading an arena gives. The authority is `hub/decisions.md` (Arenas and
Influence; Actions, Invest), which wins over this file.

Rules owned by other specs, and only named here:

| Rule | Spec |
|---|---|
| Dice pools, ties, boosts, chances, previews, how a test fixes a roll | `dice-and-boosts.md` |
| Display names and kinds of arenas, limits of Backgrounds | `wizard-and-origins.md` |
| The steps of a season, when Income happens, how much Influence a Stance gives, when unused Influence is lost, Stance dice, the log, the list of actions | `season-and-stances.md` |
| How an Order without a rival votes, swaying, what each motion does | `council-and-motions.md` |
| Which arenas rivals choose, schemes, limits of Regard | `rivals.md` |
| Foundations of Agendas | `agendas.md` |
| What each challenge costs and gives | `challenges.md` |
| Limits of Scrutiny | `scrutiny-and-tribunals.md` |
| Layout and wording | `play-screen.md` |

## What the player sees and does

1. All twelve arenas are always visible, with the player's Influence and every rival's in each, who leads, what leading gives, and what changed last season.
2. Each season some Influence arrives. What is not used by the end of the season is lost.
3. For 1 action, the player puts 1, 2 or 3 of it into one arena, where it stays.
4. Where a rival is at least as strong as the player, that is a contest. The player sees who will oppose them, the chance, and both results, and can add Allies or back out.
5. With 3 or more in an arena, and more than every rival, the player leads it and gets its benefit.

Example, a player with Charisma 3 and 2 Allies, who has 1 in Roth where Casimir has 2:

```
Invest 3 in Roth                 Contested by Casimir Drault
Charisma 3                       3 dice against 4      Chance 50%
Boost with Allies: 0 of 2 chosen
If you win:   3 go in, 1 becomes 4. You lead Roth: +1 Influence each season
If you lose:  1 goes in, 1 becomes 2. 2 are wasted
Either way:   Casimir's Regard falls from 0 to -1
```

## Terms

- **Unused Influence:** what the player has this season to spend. It is one number and belongs to no arena.
- **Influence in an arena** (or *invested*): a number for each magus in each arena.
- **Magus:** the player or a rival. In the rules the ids are `player`, `verum`, `vendex` and `rutilis`; a rival has the id of the Order they lead.
- **Amount:** how much unused Influence the player commits to one investment.
- **Goes in:** how much of the amount is added to the arena. **Wasted:** the rest of it.
- **Table order:** `verum`, `vendex`, `rutilis`, the order of the rivals in `hub/decisions.md`.

## The fixture

Tests use fixture **G** and change only what they name. "Roth 1; 0, 0, 2" means the player has 1 in Roth, and Verum, Vendex and Rutilis have 0, 0 and 2.

**Fixture G.** Season 2, step `actions`, 3 actions left, 3 unused Influence. Order `ars`. Potence, Charisma and Foresight 3, so Magery 3. 3 Æther, 2 Allies, 1 Apprenti (free), 2 Prestige, 2 Resources. Scrutiny 2. Stance `wary`. Influence in arenas and Regard are as at the start of the game (R1): Regard is 1 for `verum`, -1 for `vendex`, 0 for `rutilis`.

"Win" and "lose" are fixed as `dice-and-boosts.md` R9 says: try seeds 1, 2, 3 and so on, each on a fresh copy of the state, and keep the first that gives the wanted outcome.

## Rules

### R1. The arenas and their limits

There are twelve, always listed in this order:

| | Id | Kind | Player at start | Rivals at start |
|---|---|---|---|---|
| 1 | `kem` | `region` | 0 | 0 |
| 2 | `roth` | `region` | 0 | 0 |
| 3 | `ithgar` | `region` | 0 | 0 |
| 4 | `koinon` | `affiliation` | 0 | 0 |
| 5 | `ocelots` | `affiliation` | 0 | 0 |
| 6 | `alisei` | `affiliation` | 0 | 0 |
| 7 | `indago` | `order` | 2 if it is their Order | 0 |
| 8 | `verum` | `order` | 0 | `verum` 2 |
| 9 | `ars` | `order` | 2 if it is their Order | 0 |
| 10 | `vendex` | `order` | 0 | `vendex` 2 |
| 11 | `aedilis` | `order` | 2 if it is their Order | 0 |
| 12 | `rutilis` | `order` | 0 | `rutilis` 2 |

- The player receives their 2 when they choose their Order.
- Influence in an arena is a whole number from 0 to 10, for every magus separately. One magus gaining never takes from another.
- A change that would pass 10 stops at 10, and one that would pass 0 stops at 0. What does not fit is lost. Nothing is taken or given elsewhere instead.
- It stays from season to season. The player cannot take it back or move it.
- Kind and display name come from `assets/data/names.json`. An Order and its arena are the same entry.

**Tests:**

| | Do | Expect |
|---|---|---|
| R1a | Start a game with `indago`; with `ars`; with `aedilis` | The player has 2 in that Order and 0 in the other eleven. Each rival has 2 in their own Order and 0 in the other eleven |
| R1b | G: list the arenas | The ids above in that order. Each has the kind above, and the same kind in `names.json` |
| R1c | Player at 9 in `kem`: direct change of +3 | 10; 1 reported as gained |
| R1d | Player at 2 in `ithgar`: direct change of -4 | 0; 2 reported as lost |
| R1e | `vendex` at 10 in `ocelots`: direct change of +1 | 10; 0 gained |
| R1f | G with Roth 2; 0, 0, 1: end the season with no scheme and no rival investing in Roth | Roth is still 2; 0, 0, 1 |

### R2. Unused and invested Influence

| | Unused | In an arena |
|---|---|---|
| Who has it | Only the player | The player and each rival |
| Comes from | The Stance, and leading Roth | Investing, and direct changes (R5) |
| Used for | Invest, swaying, the price of some challenges | Leading, contests, Order votes, Agenda foundations |
| Spent when used | Yes | No |
| At the end of the season | Lost | Kept |
| Maximum | None | 10 |

- Unused Influence counts for nothing in any arena. Invested Influence can pay for nothing.
- Influence paid as the price of a challenge is spent. It does not go into the challenge's arena. Only what the challenge's result gives does.

**Tests:**

| | Do | Expect |
|---|---|---|
| R2a | G with Kem 2; 0, 0, 0 and 3 unused | The player does not lead Kem |
| R2b | G with Kem 5; 0, 0, 0 and 0 unused: invest 1 in `roth` | Refused with `no_influence`; Kem still 5 |
| R2c | G with `legions_unpaid` on the table: take it by paying the arrears | 1 unused Influence, 0 Resources, 4 in Roth, 2 actions left |

### R3. Invest

Costs 1 action. The player names one arena and an amount of 1, 2 or 3, no more than their unused Influence.

- Any of the twelve arenas can be chosen: the player's own Order and the rivals' Orders too.
- The whole amount is taken from unused Influence, whatever happens next.
- If the investment is not contested (R4), there is no roll and the whole amount goes in.
- **Passing 10:** what would pass 10 is wasted. It is not returned. The player is shown this first. An investment that would be partly wasted is allowed.
- It may be done as often as actions and unused Influence allow, in the same arena or another. Each one is checked for a contest again, on the numbers at that moment.

The list of actions has one entry for each arena and amount, 36 in all, in the order of R1 and then by amount. Its `choice` is `<arena>:<amount>`, such as `roth:3`. After the general reasons in `season-and-stances.md`, an entry is unavailable for the first of these that is true:

| Reason id | When |
|---|---|
| `no_influence` | the player has 0 unused Influence |
| `not_enough` | the amount is more than they have |
| `at_limit` | they already have 10 in that arena |

An amount below 1 or above 3, or an arena that does not exist, is refused with `unknown`. A refused investment changes nothing and draws nothing.

**Tests**, each from G:

| | Change to G | Do | Expect |
|---|---|---|---|
| R3a | | invest 2 in `kem` | Kem 2; 1 unused; 2 actions left; the generator's `state` and every Regard unchanged |
| R3b | | invest 1 in `kem`, three times | Kem 3; 0 unused; 0 actions left |
| R3c | Aedilis 9; 0, 5, 0 | invest 3 in `aedilis` | Aedilis 10; 0 unused; 2 wasted |
| R3d | Kem 10; 0, 0, 0 | invest 1 in `kem` | Refused with `at_limit`; 3 unused, 3 actions left |
| R3e | 2 unused | invest 3 in `kem` | Refused with `not_enough` |
| R3f | 0 unused | invest 1 in `kem` | Refused with `no_influence` |
| R3g | 5 unused | invest 4, 0 and -1 in `kem`; invest 1 in `solei` | Each refused with `unknown` |
| R3h | 0 actions left | invest 1 in `kem` | Refused with `no_actions` |
| R3i | | invest 1 in `kem` with 1 boost | Refused with `bad_boosts`: there is no roll to boost. 2 Allies |
| R3j | | invest 2 in `ars` | Ars 4, no roll |

### R4. Contested investments

**When.** An investment by the player is contested if at least one rival has, in that arena, **1 or more** and **at least as much as the player**. The numbers are those before the investment. The amount makes no difference. A rival whose Agenda is completed counts like any other.

**Against whom.** The strongest such rival: the one with the most Influence there. If several have equally much, it is the first of them in table order. Only this rival rolls, and only their Regard changes, however many others are there.

**The roll.** An opposed roll with the player as the roller, so the player wins a tie.

- The player rolls Charisma, with the Stance's dice for Charisma. No arena or Order adds to it in Stage 1.
- The rival rolls the dice every rival rolls (4; `rivals.md`). Their Influence in the arena adds nothing.
- **Boosts may be used:** Allies, with the usual limit of 2.

**The result.**

| | Goes in | Wasted |
|---|---|---|
| Win | the whole amount | nothing |
| Lose | half the amount, rounded down: 3 gives 1, 2 gives 1, 1 gives 0 | the rest |

Halving comes first and the limit of 10 second. What passes 10 is wasted too. So at 9, an amount of 3 reaches 10 even when the contest is lost.

**Regard.** Win or lose, that rival's Regard falls by 1, also when nothing goes in, and not below its limit. Backing out before committing costs no Regard.

**Order of events** once the player commits:

1. Actions left falls by 1.
2. Unused Influence falls by the amount.
3. Boosts are paid.
4. The dice are rolled, the player's first.
5. What goes in is added to the arena.
6. The rival's Regard falls by 1.

**Worked investments.** "Leads" is who leads afterwards. Regard starts as in G. In every contested row that rival's Regard falls by 1, win or lose.

| | Arena | Before: player; Verum, Vendex, Rutilis | Amount | Contested by | Win | Lose |
|---|---|---|---|---|---|---|
| W1 | `kem` | 0; 0, 0, 0 | 2 | nobody | 2 in Kem, nobody leads | no roll |
| W2 | `indago` | 3; 2, 0, 0 | 1 | nobody: the player has more | 4, player leads | no roll |
| W3 | `verum` | 0; 2, 0, 0 | **1** | `verum`, Regard 1 to 0 | 1, nobody leads | **0**, 1 wasted, nobody leads |
| W4 | `roth` | 1; 0, 0, 2 | 3 | `rutilis`, Regard 0 to -1 | 4, player leads | 2, 2 wasted, nobody leads |
| W5 | `indago` | 2; 2, 0, 0 (equal) | 2 | `verum`, Regard 1 to 0 | 4, player leads | 3, 1 wasted, player leads |
| W6 | `ithgar` | 1; **2, 0, 2** (rivals tie) | 2 | `verum`, first in table order, Regard 1 to 0. `rutilis` stays at 0 | 3, player leads | 2, 1 wasted, nobody leads |
| W7 | `koinon` | 1; 1, 3, 0 | 3 | `vendex`, the strongest, Regard -1 to -2. `verum` stays at 1 | 4, player leads | 2, 2 wasted, `vendex` leads |
| W8 | `ocelots` | 0; 0, 0, 4 | 3 | `rutilis`, Regard 0 to -1 | 3, `rutilis` leads | 1, 2 wasted, `rutilis` leads |
| W9 | `aedilis` | **9**; 0, 5, 0 | 3 | nobody | 10, 2 wasted, player leads | no roll |
| W10 | `ars` | **8**; 8, 0, 0 | 3 | `verum`, Regard 1 to 0 | 10, 1 wasted, player leads | 9, 2 wasted, player leads |
| W11 | `ars` | **9**; 9, 0, 0 | 3 | `verum`, Regard 1 to 0 | 10, 2 wasted, player leads | 10, 2 wasted, player leads |
| W12 | `ars` | **9**; 10, 0, 0 | 1 | `verum`, Regard 1 to 0 | 10, nobody leads | 9, 1 wasted, `verum` leads |

**Tests:**

| | Do | Expect |
|---|---|---|
| R4a | Each row of the table, from G with that arena set: once with a win and once with a loss where it is contested, no boosts | The numbers in the row. Unused Influence falls by the amount and actions left by 1, every time. Regard of the other rivals, and every other arena, are unchanged |
| R4b | W4 on G: read the preview | 3 dice against 4; 2 boosts available; chances 1/2, 163/256 and 382/512 (`50%`, `64%`, `75%`) |
| R4c | W4 on G with `aggressive`; then with `studious` | Each time 2 dice against 4, chance 22/64 with no boosts |
| R4d | W4 on G with 0 Allies | One option, 50%; `boost_blocked` is `none_held`. It can be committed |
| R4e | W4 on G, 2 boosts, a loss | 0 Allies, Roth 2, `rutilis` at Regard -1 |
| R4f | W4 with given dice `[4, 5, 1]` against `[6, 4, 1, 1]`; then `[4, 1, 1]` against `[6, 4, 1, 1]`; then `[1, 2, 3]` against `[1, 1, 2, 3]` | Win (2 against 2); lose (1 against 2); win (0 against 0) |
| R4g | W4 with `rutilis` at Regard -3, a win | Roth 4, Regard still -3 |
| R4h | G with Roth 0; 0, 0, 1: invest 1 and win, then invest 1 again and win | Both are contested, since after the first it is 1 against 1. Roth 2, Regard of `rutilis` 0, then -1, then -2, 1 unused |
| R4i | W4, and `rutilis` has completed their Agenda | Contested by `rutilis` as before |
| R4j | W4: read the preview, and do not commit | The state is the same, Regard and the generator's `state` included |

### R5. What can be contested, and what cannot

**Only the player's Invest action can be contested.** Everything else is a *direct change*: it happens in full, with no roll against a rival and no loss of Regard, whoever is stronger there. Only the limits of 0 and 10 apply.

| Source | Whose Influence | Contested? |
|---|---|---|
| The Invest action | the player's | Yes, under R4 |
| The result of a challenge, event or opportunity, up or down. The data calls this `invest`, but it is not an investment in the sense of R4 | the player's | No. The challenge's own roll was the risk |
| A motion, such as `envoys` or `roads` | any magus's, as the motion says | No |
| A rival's investment each season | that rival's | No, also where the player is stronger |
| A rival's scheme | the player's | Not by this spec. It has its own roll in `rivals.md` |
| Starting Influence | each magus's | No |

- Influence paid to attempt a challenge does not make its result an investment.
- A challenge set in the player's own Order changes Influence in that Order (`challenges.md`).

**Tests:**

| | Do | Expect |
|---|---|---|
| R5a | G with Roth 0; 0, 0, 5, and `legions_unpaid` on the table: pay the arrears | Roth 4; 0, 0, 5. No dice, Regard of `rutilis` still 0 |
| R5b | G with Ithgar 2; 0, 0, 6: apply the result of `ithgar_restrictions` by the King, success; on a fresh copy, failure | 8; then 0. No roll apart from the challenge's own, and no Regard changes |
| R5c | Ithgar 1; 0, 0, 3: the motion `envoys` passes | Ithgar 2; 0, 0, 4. Every Regard unchanged |
| R5d | Kem 5; 0, 1, 0: `vendex` invests 1 in `kem` in step `rivals` | Kem 5; 0, 2, 0. No contest roll, Regard of `vendex` unchanged |

### R6. Leading

A magus leads an arena when they have **3 or more** there and **more than every other magus**. For the player that means more than each rival. At most one magus leads an arena. With a tie for the most, or nobody at 3, nobody leads.

- It is worked out whenever it is asked for and never stored, so it changes in the same moment as the numbers.
- Rivals can lead. It is shown, and gives them nothing. It only means the player does not lead there.
- An arena where a rival has 10 cannot be led by the player.
- Leading an Order is shown like any other, and gives no benefit. How an Order votes does not depend on leading. It has its own condition in `council-and-motions.md`.

**Test:**

| Player; Verum, Vendex, Rutilis | Leads |
|---|---|
| 0; 0, 0, 0 | nobody |
| 2; 0, 0, 0 | nobody |
| 3; 0, 0, 0 | player |
| 3; 2, 2, 2 | player |
| 3; 0, 3, 0 | nobody |
| 4; 0, 3, 0 | player |
| 2; 0, 0, 3 | `rutilis` |
| 1; 4, 4, 0 | nobody |
| 10; 10, 0, 0 | nobody |

### R7. Benefits

| Arena | Benefit to the player | Kind |
|---|---|---|
| `kem` | +1 Resource each season | income |
| `alisei` | +1 Resource each season | income |
| `roth` | +1 unused Influence each season | income |
| `ithgar` | 1 less Scrutiny each season | income |
| `koinon` | +1 die on Foresight | dice |
| `ocelots` | +1 die on Potence | dice |
| the six Orders | none | |

- More Influence than is needed to lead gives no more benefit. Different arenas add up: leading both Kem and i Alisei gives 2 Resources.
- **Income benefits** arrive during Income, for each arena the player leads at that moment. The place and order within Income are in `season-and-stances.md`. A gain at 10 Resources is lost, and so is the benefit of Ithgar at Scrutiny 0. Roth's Influence is ordinary unused Influence: it is lost like the rest if not used.
- **Dice benefits** are never stored in a trait. They are passed to the roll as a modifier, `{source: "arena:koinon", amount: 1}` or `{source: "arena:ocelots", amount: 1}`, after the Order's and the Stance's. They are not boosts, cost nothing, and do not count toward the limit on boosts.
- They apply to **every** roll the player makes with that trait: actions, challenges, Agendas and, for the Koinon, defending against a rival's scheme. They do not change Magery, which is an average of traits and not of dice.

**Tests.** Income tests run one Income with `wary`, from the end of a season in which the numbers were as in G, with 0 actions left and 0 unused Influence. "Led" means 3; 0, 0, 0 in that arena, and "not led" 2; 0, 0, 0.

| | Arena | Do | Led | Not led |
|---|---|---|---|---|
| R7a | `kem` | Income | 3 Resources | 2 |
| R7b | `alisei` | Income | 3 Resources | 2 |
| R7c | `roth` | Income | 4 unused Influence | 3 |
| R7d | `ithgar` | Income | Scrutiny 1 | 2 |
| R7e | `koinon` | Preview a public service with Foresight, difficulty 2 | Parts `foresight` 3 and `arena:koinon` 1; 4 dice, 11/16 | 3 dice, 1/2 |
| R7f | `koinon` | Preview Assess, difficulty 2, in `wary` | Parts `foresight` 3, `stance:wary` 2, `arena:koinon` 1; 6 dice, 57/64 | 5 dice, 26/32 |
| R7g | `koinon` | `vendex` schemes against the player | The player rolls 4 dice | 3 dice |
| R7h | `ocelots` | Preview `sealed_granary` with Potence, difficulty 2 | Parts `potence` 3 and `arena:ocelots` 1; 4 dice, 11/16; 2 boosts available | 3 dice, 1/2; 2 boosts available |

| | Do | Expect |
|---|---|---|
| R7i | Lead `koinon` and `ocelots`: read Magery, and preview a Magery and a Charisma roll | Magery 3; 3 dice for each; no `arena:` part |
| R7j | Lead `kem` and `alisei`, 2 Resources: Income | 4 Resources |
| R7k | Lead `kem` with 10 in place of 3: Income | 3 Resources |
| R7l | Lead `kem` with 10 Resources; separately, lead `ithgar` with Scrutiny 0: Income | 10 Resources; Scrutiny 0 |
| R7m | Each of the six Orders in turn at 5, with every rival at 0 there: Income, then preview a roll with each trait | The player leads that Order. Every number is the same as with 0 there |
| R7n | `rutilis` leads `kem` and `ocelots`: Income, then a roll by `rutilis` | The player gets nothing from either. `rutilis` rolls 4 dice |

### R8. Gaining or losing the lead during a season

| | Income benefit | Dice benefit |
|---|---|---|
| Lead gained | Nothing now. The first one arrives at the next Income, if the player still leads then | From the next roll on |
| Lead lost | What has arrived is kept. None arrives at the next Income, unless the lead is regained first | Gone from the next roll on |

- A lead gained by a challenge does not help the roll that gained it.
- There is no other effect of gaining or losing a lead, and no penalty.
- Rivals act between the player's last action and the next Income. So a lead gained in step 5 can be gone before it has given any income, because a rival invested there or a scheme took 1 away.
- In step 7 the rivals invest before any scheme. The defence therefore uses the lead as it is after they have invested. A scheme that succeeds lowers Influence after its roll, so it can only affect later rolls.

**Tests:**

| | Do | Expect |
|---|---|---|
| R8a | G: invest 3 in `kem`. Then run an Income with the lead unchanged | 2 Resources after investing, 3 after Income |
| R8b | G: invest 3 in `kem`; `vendex` has 2 there and gains 1 in step 7, and no scheme succeeds; run Income | First contested, with a win: the player leads, 3 to 2. Then 3 to 3, nobody leads, and there are still 2 Resources |
| R8c | G: invest 3 in `ithgar`; a scheme takes 1 from `ithgar`; run Income | Ithgar 2, no lead. The scheme's 1 Scrutiny stays: 3 |
| R8d | Lead `roth` with 3 through an Income, then a direct change of -1 in `roth` | Unused Influence stays 4 |
| R8e | G with Koinon 2; 0, 0, 0: preview a Foresight roll, invest 1 in `koinon`, preview again, direct change of -1, preview again | 3 dice, 4 dice, 3 dice |
| R8f | G with Ocelots 2; 0, 0, 0: `ocelot_contract` with Potence, and it succeeds | That roll had 3 dice. Ocelots 5, and the next Potence roll has 4 |
| R8g | Koinon 3; 0, 2, 0. In step 7 `vendex` invests in `koinon` and then schemes | Koinon 3; 0, 3, 0. The player defends with 3 dice |

### R9. What the player is shown before committing

The entry for an investment has the fields of `season-and-stances.md` and these:

| Field | Contents |
|---|---|
| `contested_by` | the rival's id, or `""` |
| `outcomes` | `{success, failure}`. Without a contest only `success` is there |

Each outcome has `goes_in`, `wasted`, `arena_after` and `leader_after`, all with the limit of 10 already applied, and for a contest `regard_after`. `goes_in` and `wasted` always add up to the amount.

- **Contested:** `preview` is the opposed roll from `dice-and-boosts.md` R8, with `price` `{"influence": amount}`, `on_success` `{"invest": amount, "regard": -1}` and `on_failure` `{"invest": half, "regard": -1}`. These are the amounts before limits. A half of 0 is given as 0.
- **Not contested:** there is no `preview`. `gives` is `{"invest": amount}`, and `after` is `{"invest": arena_after, "influence": what is left}`.
- So the player always sees before committing: the rival who opposes them, both pools, the chance with each number of boosts, what goes in and what is wasted either way, the loss of Regard, and whether they would lead.

**Tests:**

| | Do | Expect |
|---|---|---|
| R9a | W4 on G: read the entry `roth:3` | `contested_by` `rutilis`. `price` `{"influence": 3}`, `on_success` `{"invest": 3, "regard": -1}`, `on_failure` `{"invest": 1, "regard": -1}`. Success: `goes_in` 3, `wasted` 0, `arena_after` 4, `leader_after` `player`, `regard_after` -1. Failure: 1, 2, 2, `""`, -1 |
| R9b | W3 on G: read `verum:1` | `on_failure` `{"invest": 0, "regard": -1}`. Failure: `goes_in` 0, `wasted` 1, `arena_after` 0 |
| R9c | W9 on G: read `aedilis:3` | `contested_by` `""`, no `preview`, `gives` `{"invest": 3}`, `after` `{"invest": 10, "influence": 0}`. Success: `goes_in` 1, `wasted` 2 |
| R9d | W10 on G: read `ars:3` | Success: `goes_in` 2, `wasted` 1, `arena_after` 10. Failure: 1, 2, 9 |
| R9e | For every row of R4's table, compare the entry with what then happens | Equal |

### R10. What the rules report about each arena

One report for each arena, in the order of R1:

| Field | Contents |
|---|---|
| `id`, `kind` | R1 |
| `influence` | the Influence of all four magi now, by id, with zeros |
| `leader` | `player`, a rival's id, or `""` |
| `benefit` | what leading gives the player, as an id and an amount, such as `{"resources": 1}`. Empty for an Order |
| `last_season` | how much each magus's Influence changed last season, by id, with zeros |
| `leader_from`, `leader_to` | who led when last season began, and when this one began |

- The ids for `benefit` are `resources`, `influence`, `scrutiny` (with -1), `foresight_dice` and `potence_dice`.
- **Last season** runs from just before its Income to just before this season's Income, so it includes what the rivals did in step 7. `last_season` is the difference between those two moments, after limits, and does not change while this season is played. In season 1 every change is 0 and both leaders are `""`.
- Gains and losses in the same season are added together here. Each one, with its cause, is in the log.
- **Nothing here is secret.** Every rival's Influence in every arena is always shown, and that a rival invested. Why they chose that arena is never in the report, nor is it marked as one their Agenda uses.
- Reading the report changes nothing and draws nothing.

**Tests:**

| | Do | Expect |
|---|---|---|
| R10a | New game with `ars`, at the first choice of season 1 | Twelve reports. `ars` has `player` 2, and the three rivals 0. `verum` has `verum` 2. No leaders, every `last_season` 0 |
| R10b | Season 2 with Roth 0; 0, 0, 0 at its start: invest 3 in `roth`; in step 7 `rutilis` gains 1 there, and a scheme takes 1 from the player there. Read `roth` in season 3 | `influence`: player 2, `rutilis` 1, others 0. `leader` `""`. `last_season`: player 2, `rutilis` 1, others 0. `leader_from` and `leader_to` `""` |
| R10c | Then invest 2 in `roth` in season 3, and read it | Player 4, `leader` `player`. `last_season`, `leader_from` and `leader_to` as in R10b |
| R10d | Then play to season 4 with no other change in Roth, and read it | `last_season`: player 2, others 0. `leader_from` `""`, `leader_to` `player` |
| R10e | G with `vendex` at 9 in `ocelots` at the start of the season, and at 10 after two gains of 1. Read it next season | `last_season` has `vendex` 1 |
| R10f | Read the benefit of each arena | `kem` and `alisei` `{"resources": 1}`, `roth` `{"influence": 1}`, `ithgar` `{"scrutiny": -1}`, `koinon` `{"foresight_dice": 1}`, `ocelots` `{"potence_dice": 1}`, the six Orders empty |
| R10g | G: compare the whole report for two games that differ only in which rival holds which Agenda | Equal |

### R11. The log

Entries follow `season-and-stances.md`. A change in an arena has `what` `influence` and `where` the arena's id. Unused Influence has `where` `""`.

| Cause | `why` |
|---|---|
| Invest: the action, unused Influence, the arena, Regard | `action:invest` |
| Allies spent as boosts | `boost:invest` |
| An income benefit | `arena:<id>` |

Direct changes have the cause their own spec gives. For an investment's change in the arena, `due` is the whole amount, or half of it after a loss, before the limit of 10.

Each investment also has one entry of kind `invest`, which comes after the roll and before the change in the arena. Without a roll it comes after unused Influence is paid. It has `arena`, `amount`, `contested_by`, `won` (true without a contest), `goes_in` and `wasted`. So the log can tell of waste even when nothing went in.

**Tests:**

| | Do | Expect, in order |
|---|---|---|
| R11a | W4 on G, 1 boost, a loss | `actions` 3 to 2; `influence` 3 to 0; `allies` 2 to 1, `why` `boost:invest`; `roll`; `invest` with `won` false, `goes_in` 1, `wasted` 2; `influence` in `roth` 1 to 2; `regard` of `rutilis` 0 to -1 |
| R11b | W3 on G, a loss | `actions`; `influence` 3 to 2; `roll`; `invest` with `goes_in` 0, `wasted` 1; `regard` of `verum` 1 to 0. No entry for the arena |
| R11c | W9 on G | `actions`; `influence` 3 to 0; `invest` with `won` true, `goes_in` 1, `wasted` 2; `influence` in `aedilis` 9 to 10, `amount` 1, `due` 3 |
| R11d | R7c, led | Unused `influence` 0 to 3, then 3 to 4 with `why` `arena:roth` |

## Numbers in `scripts/sim/balance.gd`

The names are suggestions; the values are not.

| Constant | Value |
|---|---|
| `ARENAS` | the twelve ids, in the order of R1 |
| `ARENA_MIN`, `ARENA_MAX` | 0, 10 |
| `ARENA_START` | 2 |
| `INVEST_MAX` | 3 |
| `CONTEST_MIN` (a rival needs this many) | 1 |
| `CONTEST_LOSS_DIVISOR` | 2 |
| `CONTEST_REGARD` | -1 |
| `LEAD_MIN` | 3 |
| `ARENA_BENEFITS` | the table in R7, by arena id |

**Test:** the constants have these values. `ARENAS` has exactly the ids of kind `region`, `affiliation` and `order` in `names.json`.

## Code

`scripts/sim/arenas.gd`, a `RefCounted` class that needs no scene, holds the Influence of every magus in every arena, and answers: the number for a magus and arena, a direct change (which returns how much really changed), who leads, who would contest, the dice modifiers for a trait, the income benefits due, and the report. The Invest action uses it. The interface shows the report and the entries, and works out no contest, lead or result itself. `scripts/sim/` contains no display name of an arena or a rival.

## Cover of `hub/decisions.md`

| Decision | Here |
|---|---|
| Three kinds and the twelve arenas | R1 |
| 0 to 10; the player's and each rival's 2 | R1 |
| When an investment is contested; Charisma against the strongest such rival | R4 |
| Losing: half, rounded down, the rest wasted | R4 |
| Win or lose, Regard falls by 1 | R4 |
| Leading: 3 or more, and more than every rival | R6 |
| Kem, i Alisei: +1 Resource | R7; tests R7a, R7b |
| Roth: +1 Influence | R7; test R7c |
| Ithgar: 1 less Scrutiny | R7; test R7d |
| The Koinon: +1 die on Foresight | R7; tests R7e to R7g |
| The Obsidian Ocelots: +1 die on Potence | R7; test R7h |
| Orders give no such benefit | R7; test R7m |
| Influence in an Order without a rival gives its vote | `council-and-motions.md` |
| Invest: 1 action, up to 3 unused Influence, one arena | R3 |

## Open questions

Each has a default, used above. None stops the work.

1. **Who contests when several rivals are equally strong?** Default: the first in the table, which is the owner's rule for ties in Regard.
2. **Can a contested investment be boosted with Allies?** Default: yes, up to 2, like any Charisma roll. The simulation used none, so contests are easier here than in its results.
3. **Is Influence that would pass 10 wasted or returned?** Default: wasted, and shown beforehand, as gains past a maximum are elsewhere.
4. **Is half worked out before or after the limit of 10?** Default: before. A large amount near 10 is then a safe way to reach it.
5. **Is the strength compared before or after the new Influence is added?** Default: before, so a large amount does not avoid a contest.
6. **Do several investments in the same arena in one season each cost Regard?** Default: yes, each contested one.
7. **Can Influence from challenges and motions be contested?** Default: no. The challenge or the vote was already a risk.
8. **Does a rival's investment provoke a contest with the player?** Default: no. The owner's rule is about the player's investment.
9. **Do rivals lead arenas, and gain by it?** Default: it is shown, by the same condition, and gives them nothing.
10. **Does the Koinon's die help against schemes?** Default: yes, since that is a Foresight roll. The simulation left it out.
11. **Can the player take Influence back out of an arena?** Default: no.
12. **Must an income benefit be held for a whole season first?** Default: no. Leading at the moment of Income is enough.

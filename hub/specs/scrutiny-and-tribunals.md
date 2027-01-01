# Scrutiny, Backlash and tribunals

How closely the Council is watching the player, what raises and lowers it, and
what happens when it is too much. The authority is `hub/decisions.md` (Scrutiny
and tribunals; Backlash under Rolls), which wins over this file.

Rules owned by other specs, and only named here:

| Rule | Spec |
|---|---|
| Dice pools, boosts, the chance shown, counting 1s in a result | `dice-and-boosts.md` |
| `count`, `follows_player`, `rival_votes`; ordinary sway, motions, Censure | `council-and-motions.md` |
| The steps of a season, Income, Lie low, endings, commands, `snapshot`, `view`, the log | `season-and-stances.md` |
| Regard, finished rivals, schemes | `rivals.md` |
| Leading Ithgar | `arenas-and-influence.md` |
| Agenda steps and culminations | `agendas.md` |
| Scrutiny in challenges | `challenges.md` |
| Limits of Prestige; display names and tokens | `wizard-and-origins.md` (W4, D1, D3) |
| Layout, final wording of reasons and log lines, ending text | `play-screen.md` |

## What the player sees and does

1. Scrutiny is always on screen, from 0 to 6. Each change is in the log with its cause.
2. Before a Magery roll they see the chance of Backlash and what it would cost. If it happens, they are told, whether or not the roll worked.
3. At 4 they are warned that they are close. At 5 or more they are warned that a tribunal is due, how much Scrutiny they must lose to avoid it, and how each colleague would vote today.
4. If Scrutiny is still 5 or more when the next Council begins, there is no motion. The question is whether to expel the player, and they have no vote.
5. They see how each Order will vote, why, and the count. They may spend unused Influence, twice at most, to make a rival abstain.
6. They call the vote. Either the game ends, or Scrutiny falls to 2, they lose 1 Prestige, and the season goes on.

Nothing in a tribunal is rolled. The player can know the result before calling the vote.

## Terms

- **Due:** a tribunal is due when Scrutiny is 5 or more.
- **Sitting:** a tribunal has begun and its votes have not been counted.
- **Survived:** the number of tribunals this game in which the player was not expelled. It starts at 0.
- **For** means for expulsion, and **against** means against it. In counts, votes for come first.
- **Unled Orders**, **finished rival** and **table order** are as in `council-and-motions.md`.

## The fixture

Tests are headless, use fixture **T** unless they say otherwise, and change only what they name.

**Fixture T.** Season 4, Income done, step `council` about to begin. Order `ars`. Potence, Charisma and Foresight 3, so Magery 3. Stance `wary`. 3 actions left, 3 unused Influence. 4 Æther, 1 Ally, 1 Apprenti (free), 2 Prestige, 2 Resources. **Scrutiny 5, survived 0.** The player has 2 Influence in `ars` and none elsewhere. Each rival has 2 in their own Order and none elsewhere, plan 0, Evidence 0, Agenda unfinished. Regard: `verum` 1, `vendex` -1, `rutilis` 0. Motions already drawn: `honour`, `levy`, `roads`.

**T before Income** is T at step `income`, with 0 actions left, 0 unused Influence and 3 Æther. The Stance named is the one in force.

**Chance.** Only Backlash depends on dice. A test gives the faces to `resolve`, as in `dice-and-boosts.md` R9, and applies the result to the state. A test of a whole action finds a seed, as that rule says.

## Rules: Scrutiny

### S1. The number and its limits

Scrutiny is a whole number from 0 to 6. It starts at 0.

- Every change is applied alone, in its own moment, and held to the limits at once. What does not fit is lost, and is not kept for later.
- **At 6,** a rise does nothing. 6 has no effect that 5 does not have.
- **At 0,** a fall does nothing.
- It never changes by itself with time. Only S2 changes it.
- Reaching 5 does nothing at that moment. See T1.
- The log has an entry for a change that was due even if nothing changed, as in `season-and-stances.md` L1.

**Tests:**

| | Scrutiny before | Changes, in order | Scrutiny after each | `amount` of each |
|---|---|---|---|---|
| S1a | 0 (new game) | none | 0 | |
| S1b | 2 | +1 | 3 | 1 |
| S1c | 5 | +2 | 6 | 1 |
| S1d | 6 | +1 | 6 | 0 |
| S1e | 1 | -2 | 0 | -1 |
| S1f | 0 | -1 | 0 | 0 |
| S1g | 6 | +2, -1 | 6, 5 | 0, -1 |
| S1h | 0 | -1, +1 | 0, 1 | 0, 1 |

### S2. Everything that changes it

This list is complete for Stage 1. The amounts are given so that it can be checked; the rule is in the spec named.

| Raises it | Amount | Spec |
|---|---|---|
| Backlash | 1 | B1 to B3 below |
| A rival's scheme that works | 1 | `rivals.md` |
| The motion `inquiry` passes and Scrutiny is 2 or more | 1 | `council-and-motions.md` |
| The motion `vault` passes | 1 | `council-and-motions.md` |
| A step of the Agenda Forbidden Arts | 2 | `agendas.md` |
| A culmination roll that fails | 1 | `agendas.md` |
| A challenge, where its data says so | as written, 1 or 2 | `challenges.md` |

| Lowers it | Amount | Spec |
|---|---|---|
| Lie low | 2 | `season-and-stances.md` A6 |
| Income in Respite | 1 | `season-and-stances.md` S3 |
| Income while leading Ithgar | 1 | `arenas-and-influence.md` |
| A challenge, where its data says so | as written, 1 | `challenges.md` |
| A tribunal the player survives | to 2 | T5 below |

The challenge approaches that change Scrutiny, from `hub/reference/challenges.json`. Approaches are numbered from 1 in the order of the file:

| Challenge | Approach | Trait | On success | On failure |
|---|---|---|---|---|
| `ithgar_restrictions` | 2 | Magery | | +1 |
| `device_of_ars` | 3 | Potence | | +2 |
| `sealed_granary` | 1 | Magery | | +1 |
| `legions_unpaid` | 3 | Potence | +1 | +1 |
| `child_from_lothren` | 1 | Magery | | +1 |
| `vault_of_vendex` | 2 | Foresight | | +1 |
| `vault_of_vendex` | 3 | Magery | +1 | +2 |
| `reality_snaps_back` | 1 | Magery | | +1 |
| `reality_snaps_back` | 2 | none | -1 | |

**Tests:**

- S2a. Play 100 games with seeds 1 to 100, picking commands at random from those available, with a generator of the test's own. After every command Scrutiny is from 0 to 6. Every `scrutiny` entry in the log has a `why` that is `backlash`, `tribunal`, or one that the specs above give to these sources.
- S2b. Read the challenge data: the approaches with `scrutiny` in `success` or `failure` are those in the table, with those amounts.

## Rules: Backlash

### B1. Which rolls

Backlash happens when **a Magery roll made by the player shows two or more 1s**. It adds 1 Scrutiny.

- **Every** Magery roll counts: approaches to events and opportunities, steps of an Agenda, and its culmination.
- Rolls with Potence, Charisma or Foresight never do, whatever they show. Nor does an approach or action without a roll.
- A rival's dice never do, whether the rival is rolling or opposing.
- A roll causes at most one Backlash. Three 1s, or six, still add 1.
- Each roll is judged alone. 1s from two rolls are never added together.

### B2. Which dice

Every die the player rolled for it counts: those from the trait, from modifiers (Order, Stance, arena) and from boosts. A modifier that takes dice away means fewer dice are rolled, and so less risk. With 1 die there can be no Backlash.

Boosting with Æther therefore raises both the chance of success and the chance of Backlash.

### B3. When it happens

It applies **on success and on failure alike**, and does not change which it is. The order for one roll is:

1. The action, the price and the boosts are paid.
2. The dice are rolled.
3. **Backlash:** Scrutiny rises by 1, held to 6.
4. The effects of success or failure are applied, including any change to Scrutiny they bring.

- Scrutiny that is part of a price comes in part 1, before the dice. What belongs to a price is for the spec that owns the action.
- At Scrutiny 6, Backlash still happens and is reported. It adds nothing.
- If the roll completes the player's Agenda, Backlash is applied and logged first, and the game then ends with the Agenda completed, however high Scrutiny is.

**Tests for B1 to B3.** Faces are given. "Needs 2" is the difficulty. Scrutiny is 2 before, unless given.

| | Roll | Faces | Roll succeeds | Backlash | Scrutiny |
|---|---|---|---|---|---|
| B1a | Magery, needs 2 | `[1, 1, 5, 6]` | yes | yes | 3 |
| B1b | Magery, needs 2 | `[1, 1, 5]` | no | yes | 3 |
| B1c | Magery, needs 2 | `[1, 4, 5]` | yes | no | 2 |
| B1d | Magery, needs 2 | `[1, 2, 3]` | no | no | 2 |
| B1e | Magery, needs 2 | `[1, 1, 1, 1, 1]` | no | yes, once | 3 |
| B1f | Charisma, needs 2 | `[1, 1, 5, 6]` | yes | no | 2 |
| B1g | Foresight, needs 2 | `[1, 1, 1]` | no | no | 2 |
| B1h | A rival's 4 dice, needs 2 | `[1, 1, 4, 4]` | yes | no | 2 |
| B1i | Charisma against a rival | `[4, 5, 2]` against `[1, 1, 6, 2]` | yes | no | 2 |
| B1j | Magery twice, needs 2 | `[1, 4, 5]`, then `[1, 4, 5]` | yes, yes | no, no | 2 |
| B2a | Magery 3, `order:indago` +1: the last face is the modifier's | `[1, 4, 5, 1]` | yes | yes | 3 |
| B2b | Magery 3, 2 boosts: the last two faces are the boosts' | `[4, 5, 6, 1, 1]` | yes | yes | 3 |
| B2c | Magery 1, no modifiers, no boosts, needs 1 | `[1]` | no | no | 2 |
| B3a | Magery, needs 2, Scrutiny 6 before | `[1, 1, 5, 6]` | yes | yes | 6. The entry has `due` 1, `amount` 0 |

**Tests for the order**, from T at step `actions` or, for an event, at `diplomacy`:

| | Change to T | Do | Expect |
|---|---|---|---|
| B3b | Scrutiny 2 | `sealed_granary`, approach 1, no boosts, `[1, 1, 5]` | Fails. Æther 4 to 3. Scrutiny 2 to 3 with `why` `backlash`, then 3 to 4 from the challenge |
| B3c | Scrutiny 2 | the same, 1 boost, `[1, 1, 5, 6]` | Succeeds. Æther 2. Scrutiny 3, then Prestige 3 and the rest of the reward |
| B3d | Scrutiny 4 | `vault_of_vendex`, approach 3, no boosts, `[1, 1, 2]` | Fails. Scrutiny 4 to 5, then 5 to 6: the second entry has `due` 2, `amount` 1 |
| B3e | Scrutiny 6 | a made-up Magery approach, needs 2, success `{"scrutiny": -1}`, `[1, 1, 5, 6]` | 6 to 6, then 6 to 5 |
| B3f | Scrutiny 0 | the same as B3e | 0 to 1, then 1 to 0 |
| B3g | Scrutiny 4; Agenda `canto_magica` ready for its culmination | the culmination, 3 boosts, `[1, 1, 4, 4, 5, 6]` | Scrutiny 5, then the ending `agenda_completed` |
| B3h | Scrutiny 2; the same Agenda | the culmination, no boosts, `[1, 1, 4]` | Fails. Scrutiny 2 to 3, then 3 to 4 |

### B4. The chance, and showing it

The chance depends only on the number of dice rolled, `n`:

```
1 - (5/6)^n - n * (1/6) * (5/6)^(n-1)
```

| Dice | Rolls with two or more 1s, of all | Lowest terms | Chance | Shown |
|---|---|---|---|---|
| 1 | 0 / 6 | 0 | 0% | 0% |
| 2 | 1 / 36 | 1/36 | 2.7778% | 3% |
| 3 | 16 / 216 | 2/27 | 7.4074% | 7% |
| 4 | 171 / 1,296 | 19/144 | 13.1944% | 13% |
| 5 | 1,526 / 7,776 | 763/3888 | 19.6245% | 20% |
| 6 | 12,281 / 46,656 | 12281/46656 | 26.3224% | 26% |
| 7 | 92,436 / 279,936 | 7703/23328 | 33.0204% | 33% |
| 8 | 663,991 / 1,679,616 | 663991/1679616 | 39.5323% | 40% |

In Stage 1 Magery is 3, so a pool has from 2 dice (Guarded, no boosts) to 8 (a culmination with Indago, Studious and 3 boosts).

**It is shown before the player commits,** for each number of boosts they can choose. It is `backlash_chance` in the preview, written like any other chance. Beside it stand the effect, +1 Scrutiny, and the Scrutiny it would lead to. At 6 that is 6, and the interface says it can go no higher. Other rolls show nothing about Backlash.

**Tests:**

| | Do | Expect |
|---|---|---|
| B4a | For 1 to 8 dice, `backlash_chance` | The fraction in the table, to within 0.000001 |
| B4b | For 1 to 6 dice, go through every possible roll and count those with two or more 1s | The second column |
| B4c | T at `actions`, `vault_of_vendex` on the table: read the preview of approach 3 | 3, 4 and 5 dice, with Backlash at 2/27, 19/144 and 763/3888 |
| B4d | The same, approach 2 (Foresight) | `backlash_chance` 0 |

## Rules: when a tribunal is held

### T1. When it is due

**When step 2 of a season begins, Scrutiny is looked at once.** If it is 5 or more, there is a tribunal. If it is 4 or less, there is a motion.

- This is after all of Income, so Respite and Ithgar may have lowered it just in time.
- It is not looked at any other time. If a motion or anything later in the season brings Scrutiny to 5, the season goes on, and the player has until the next Council to lower it.
- There is at most one tribunal in a season. There may be one in every season from 2 to 8. In season 1 Scrutiny is 0.
- After season 8 there is none.

**Tests.** From T before Income, run Income and let step 2 begin:

| | Scrutiny before Income | Also | Scrutiny as the Council begins | Expect |
|---|---|---|---|---|
| T1a | 4 | `wary` | **4** | A motion is drawn. No tribunal |
| T1b | 5 | `wary` | **5** | A tribunal sits |
| T1c | 6 | `wary` | 6 | A tribunal sits |
| T1d | 5 | `respite`, gift `allies` | 4 | A motion |
| T1e | 6 | `respite`, gift `allies` | 5 | A tribunal sits |
| T1f | 5 | `wary`, 3 in `ithgar` | 4 | A motion |
| T1g | 6 | `respite`, gift `allies`, 3 in `ithgar` | 4 | A motion |

| | Do | Expect |
|---|---|---|
| T1h | T with Scrutiny 4, every motion but `vault` already drawn: vote `for` | Scrutiny 5. Step `diplomacy`, no tribunal this season |
| T1i | Season 8, step `actions`, Scrutiny 6: end the actions | The game ends without a tribunal |

### T2. It replaces the motion

In a season with a tribunal:

- No motion is drawn, shown or voted on. None is used up: every motion not yet drawn can still be drawn later. The generator is not used.
- **The player's own motion is unavailable.** Bringing Censure is refused with `tribunal`. No Prestige or Evidence is spent.
- An ordinary `vote` is refused with `tribunal` too.
- Afterwards nobody counts as having voted with the player, so next season no lean has that addition.
- The rest of the season is as usual. The tribunal costs no action.

**Tests**, each from T:

| | Do | Expect |
|---|---|---|
| T2a | begin the step | A tribunal sits. The motions drawn are still `honour`, `levy`, `roads`. The generator's `state` is unchanged |
| T2b | with 2 Evidence on `vendex`: bring Censure of `vendex` | Refused with `tribunal`. 2 Prestige, 2 Evidence |
| T2c | vote `against` | Refused with `tribunal`. The tribunal still sits |
| T2d | with `verum` having voted with the player last season: sway `vendex`, call the vote | Survived. `voted_with` is empty. Step `diplomacy`, 3 actions left |
| T2e | T2d, then go on to the next Council | A motion is drawn from the five not drawn before |

### T3. Who votes, and how

The question is whether to expel the player.

| Who | Side | Votes |
|---|---|---|
| The player's Order | none. It has no vote | 0 |
| A rival with Regard **0 or lower** | for | 1, or 2 if finished |
| A rival with Regard **1 or higher** | against | 1, or 2 if finished |
| A rival who has been swayed (T4) | abstains | not counted |
| An unled Order that follows the player | **against** | 1 |
| An unled Order that does not | abstains | not counted |
| Tribunals already survived | for | 1 for each |

- Regard of exactly 0 votes to expel. This differs from Censure, where 0 votes with the player.
- Whether an unled Order follows the player is decided by `follows_player`, as for a motion. It votes against by itself, though the player does not vote.
- A finished rival casts both votes on the same side. If they abstain, neither counts.
- The votes for tribunals survived belong to no Order and cannot be swayed. They do not wear off.
- Leans on motions, and how anyone voted before, play no part.

**Tests.** Sides and count as the tribunal opens, from T:

| | Change to T | For | Against | Count |
|---|---|---|---|---|
| T3a | | `vendex` 1, `rutilis` 1 | `verum` 1 | 2 to 1 |
| T3b | Regard 1, 1, 1 | nobody | three rivals | 0 to 3 |
| T3c | Regard 0, 0, 0 | three rivals | nobody | 3 to 0 |
| T3d | Regard -3, 3, 1 | `verum` 1 | `vendex` 1, `rutilis` 1 | 1 to 2 |
| T3e | `vendex` finished | `vendex` 2, `rutilis` 1 | `verum` 1 | 3 to 1 |
| T3f | `verum` finished | `vendex` 1, `rutilis` 1 | `verum` 2 | 2 to 2 |
| T3g | player has 2 in `indago` | `vendex` 1, `rutilis` 1 | `verum` 1, `indago` 1 | 2 to 2 |
| T3h | player has 2 in `indago`, `verum` also 2 there | as T3a; `indago` abstains | as T3a | 2 to 1 |
| T3i | survived 1 | `vendex` 1, `rutilis` 1, survived 1 | `verum` 1 | 3 to 1 |
| T3j | survived 3 | `vendex` 1, `rutilis` 1, survived 3 | `verum` 1 | 5 to 1 |
| T3k | player has 10 in `ars` | as T3a | as T3a; `ars` has no vote | 2 to 1 |

### T4. Swaying a rival

The player may spend unused Influence to make a rival who would vote to expel **abstain** instead.

- **Price:** 1 unused Influence each, the same as ordinary sway.
- **Limit:** two in one tribunal, the same as at any Council.
- **Who:** any rival who would vote to expel, finished or not. One sway is enough, however low their Regard. With a finished rival it removes both votes.
- It makes a rival abstain and never vote against. A second sway on the same rival is refused.
- A rival who already votes against cannot be swayed, since it could only harm the player. Nor can an unled Order, or the votes for tribunals survived.
- It always works, is paid at once and is final. It changes no Regard and lasts for this tribunal only.

The command is the ordinary `sway(rival, side)` with side `against`. For the log, a rival's lean in a tribunal is 1 for, -1 against, and 0 when swayed. It is unavailable for the first of these reasons that is true:

| Order | Reason id | When |
|---|---|---|
| 1 | `game_over`, `wrong_step` | as in `season-and-stances.md` |
| 2 | `unknown` | there is no such rival or side |
| 3 | `no_sways_left` | two have been used in this tribunal |
| 4 | `no_influence` | the player has no unused Influence |
| 5 | `no_effect` | the side asked is `for`, or the rival does not now vote to expel |

**Tests**, each from T with the tribunal sitting:

| | Change to T | Do | Expect |
|---|---|---|---|
| T4a | | sway `vendex` | `vendex` abstains. 2 unused Influence, 1 sway left. Count 1 to 1. Regard still -1 |
| T4b | | sway `vendex`, then `rutilis` | Count 0 to 1. 1 unused Influence, no sways left |
| T4c | | sway `vendex` twice | The second is refused with `no_effect`. 2 unused Influence, 1 sway left |
| T4d | | sway `verum` | Refused with `no_effect`. 3 unused Influence |
| T4e | | sway `vendex` with side `for` | Refused with `no_effect` |
| T4f | | sway `indago` | Refused with `unknown` |
| T4g | 1 unused Influence | sway `vendex`, then `rutilis` | The second is refused with `no_influence`. Count 1 to 1 |
| T4h | Regard 0, -1, 0 | sway all three in table order | The third is refused with `no_sways_left`. Count 1 to 0 |
| T4i | `vendex` finished, Regard -3 | sway `vendex` | Count 1 to 1. 2 unused Influence |

### T5. The vote and its result

The tribunal waits until the player calls the vote with `call_vote()`, even if nobody can be swayed, so that they can always read it. `call_vote()` is refused with `game_over` or `wrong_step` as usual, and with `no_tribunal` if the meeting is an ordinary one.

Where choices are listed, `call_vote` comes first, then sway for each rival in table order.

The votes are counted with `count`. Each rival and unled Order gives a ballot. If survived is 1 or more there is one more ballot, `{who: "survived", side: "for", votes: survived}`. The player gives none.

**The player is expelled only if there are more votes for than against.** A tie does not expel, 0 to 0 included. Abstentions are on neither side.

**If expelled:** the game ends at once with the ending `expelled`. Scrutiny, Prestige and survived stay as they are. Nothing else in the season happens.

**If not,** in this order:

1. Scrutiny falls to 2, from 5 or from 6.
2. The player loses 1 Prestige. At 0 Prestige they lose nothing, and are still not expelled.
3. Survived rises by 1.
4. Step 2 ends, and the season goes on to step 3.

Influence spent on sway is not returned in either case.

**Tests:**

| | State | Do | Expect |
|---|---|---|---|
| T5a | T | call the vote | 2 to 1: `expelled`, season 4, step `council`. Scrutiny 5, 2 Prestige, survived 0. No challenge drawn |
| T5b | T | sway `vendex`, call the vote | 1 to 1: not expelled. Scrutiny 2, 1 Prestige, survived 1 |
| T5c | T, Regard 1, 1, 1, Scrutiny 6 | call the vote | 0 to 3. Scrutiny 2; the entry has `due` -4, `amount` -4 |
| T5d | T, Regard 1, 1, 1, 0 Prestige | call the vote | Not expelled. 0 Prestige; the entry has `due` -1, `amount` 0. Scrutiny 2, survived 1 |
| T5e | T with Scrutiny 4, a motion on the table | call the vote | Refused with `no_tribunal` |
| T5f | T5a, then any command | | Refused with `game_over` |
| T5g | `count` with no ballot for or against | | 0 to 0, `passes` false: not expelled |
| T5h | T5b, then Scrutiny set to 5 before the next Council, and the same Regards | begin step 2 | A second tribunal, with 1 vote for it having been survived: 3 to 1 |
| T5i | For every Regard from -3 to 3 for each rival, each rival finished or not, 0 to 2 unled Orders following, and survived 0 to 7, without swaying | call the vote | Expelled exactly when the votes for, added up by the test from the table in T3, are more than those against |

## Worked tribunals

Each can be run as a test: set up the state from T, do what it says, and compare. F is for expulsion, A is against, and a dash is no vote or abstaining. The player's own Order never votes. Votes for come first in the count.

| | State, changed from T | Sways | Verum | Vendex | Rutilis | Indago | Aedilis | Survived before | Count and result |
|---|---|---|---|---|---|---|---|---|---|
| W1. The simplest | | none | A 1 | F 1 | F 1 | - | - | 0 | 2 to 1: **expelled** |
| W2. **A swayed rival** | | `vendex` | A 1 | - (swayed) | F 1 | - | - | 0 | 1 to 1: stays. Scrutiny 2, 1 Prestige, 2 unused Influence |
| W3. **A tie, without swaying** | player has 2 in `indago` | none | A 1 | F 1 | F 1 | A 1 (follows) | - | 0 | 2 to 2: stays. Scrutiny 2, 1 Prestige, 3 unused Influence |
| W4. **A second tribunal** | survived 1 | `vendex` | A 1 | - (swayed) | F 1 | - | - | F 1 | 2 to 1: **expelled**. The sway that was enough in W2 no longer is |
| W5. W4 with both sways | survived 1 | `vendex`, `rutilis` | A 1 | - (swayed) | - (swayed) | - | - | F 1 | 1 to 1: stays. 1 unused Influence, survived 2 |
| W6. **A rival with two votes, against the player** | `vendex` finished | `rutilis` | A 1 | F 2 | - (swayed) | - | - | 0 | 2 to 1: **expelled** |
| W7. W6, swaying the right one | `vendex` finished | `vendex` | A 1 | - (swayed) | F 1 | - | - | 0 | 1 to 1: stays. 1 Influence removed two votes |
| W8. A rival with two votes, for the player | `verum` finished | none | A 2 | F 1 | F 1 | - | - | 0 | 2 to 2: stays |
| W9. No friends | Regard 0, -1, 0 | `verum`, `vendex` | - (swayed) | - (swayed) | F 1 | - | - | 0 | 1 to 0: **expelled**. Two sways are not enough against three |
| W10. A third tribunal | survived 2; `verum` finished, Regard 2; player has 3 in `indago` and 2 in `aedilis`, where `vendex` also has 2 | `rutilis` | A 2 | F 1 | - (swayed) | A 1 (follows) | - (tied 2 and 2) | F 2 | 3 to 3: stays. Survived 3 |
| W11. Nothing to lose | Scrutiny 6, 0 Prestige, Regard 1, 1, 1 | none | A 1 | A 1 | A 1 | - | - | 0 | 0 to 3: stays. Scrutiny 2, 0 Prestige |

## What is shown

### V1. The warning

`view()` has the `scrutiny` part of the snapshot (V3), and besides it `tribunal_warning`: `{level, to_lose}`.

| `level` | When | `to_lose` |
|---|---|---|
| `due` | Scrutiny is 5 or 6 | Scrutiny minus 4: how much must go before the next Council begins |
| `near` | Scrutiny is 4 | 0 |
| `""` | Scrutiny is 3 or less; a tribunal is sitting; it is season 8; or the game is over or has not begun | 0 |

- The warning appears in the same moment as the change that causes it, and goes when Scrutiny falls.
- With it the interface says that Income comes before the Council, and what in Income lowers Scrutiny. It makes no promise about next season, because a scheme may still raise Scrutiny.
- With `due`, it also shows how each Order would vote if the tribunal were held now (V2). Courting a rival or gaining an Order's vote changes it at once.
- Choosing a Stance is never stopped by it.

**Tests**, from T at step `actions`:

| | Change to T | `level`, `to_lose` |
|---|---|---|
| V1a | Scrutiny 3 | `""`, 0 |
| V1b | Scrutiny 4 | `near`, 0 |
| V1c | | `due`, 1 |
| V1d | Scrutiny 6 | `due`, 2 |
| V1e | Scrutiny 6, then lie low | `near`, 0 |
| V1f | season 8 | `""`, 0 |
| V1g | at step `council`, the tribunal sitting | `""`, 0 |

### V2. Each vote, and the count as it stands

The rules give the interface one dictionary, `tribunal()`, made again after every command. Reading it changes nothing and draws nothing. Everything in it is public. While a tribunal sits, `meeting()` of `council-and-motions.md` is an empty dictionary.

| Field | Contents |
|---|---|
| `sitting` | true while one sits. Otherwise the rest shows what would happen if it were held now |
| `orders` | six entries, in the order `indago`, `verum`, `ars`, `vendex`, `aedilis`, `rutilis`: `{order, role, side, votes}`. `role` is `player`, `rival`, `follows` or `unled`. `side` is `for`, `against` or `abstain`, and `no_vote` for the player, with 0 votes |
| `rivals` | for each rival, in table order: `{rival, regard, lean, swayed}` |
| `survived_votes` | the votes for tribunals already survived |
| `votes_for`, `votes_against`, `expelled` | the count as it stands, and whether it would expel |
| `changes` | what not being expelled would do now to Scrutiny and Prestige: `{who, what, before, after, amount, due}` |
| `sways_left`, `sway_options` | for each rival: `{rival, available, reason}`. 0 and empty when none sits |

- For each Order the interface shows the side, the number of votes, and why: the rival's Regard, that they have been swayed, that the Order follows the player, or that nobody leads it. Votes for earlier tribunals have a line of their own.
- It shows both totals, and in words whether the player would be expelled as it stands. On a tie it says that a tie does not expel.
- The player sees what each result brings before calling the vote.
- Afterwards the same table stays readable with the result.

**Tests:**

| | State | Expect |
|---|---|---|
| V2a | T, sitting | `orders`: sides `abstain`, `against`, `no_vote`, `for`, `abstain`, `for`. 2 to 1, `expelled` true. `changes`: `scrutiny` 5 to 2, `prestige` 2 to 1. `sways_left` 2. `verum` has reason `no_effect`; the others are available |
| V2b | V2a, then sway `vendex` | `vendex`: `lean` 0, `swayed` true, side `abstain`. 1 to 1, `expelled` false. `sways_left` 1 |
| V2c | T with survived 2 | `survived_votes` 2. 4 to 1 |
| V2d | T at `actions`, then court `rutilis` with a success | `sitting` false, `sway_options` empty. 2 to 1 before, 1 to 2 after |
| V2e | T with 0 unused Influence, sitting | `vendex` and `rutilis` have reason `no_influence`, and `verum` too, because it comes first |
| V2f | For W1 to W11: read `tribunal()`, then call the vote | The count and result are those shown |
| V2g | Read `tribunal()` and `view()` ten times | The state and the generator's `state` are unchanged |

### V3. State and log

`snapshot()` holds, under `scrutiny`:

| Field | Contents |
|---|---|
| `value` | 0 to 6 |
| `survived` | 0 or more |
| `sitting` | true while a tribunal sits |

Sways are kept in `sways` and `sways_used` under `council`, where a swayed rival has -1. After the vote they are cleared and `sitting` is false, whatever the result.

The log gets these kinds besides `change`. All of them are public:

| `kind` | When | `who` | `why` | Also has |
|---|---|---|---|---|
| `tribunal` | a tribunal begins | `player` | `tribunal` | `survived`, as it was before |
| `sway` | a rival is swayed | that rival | `sway:<rival>` | `before` and `after`, the lean: 1 and 0 |
| `verdict` | the votes are counted | `player` | `tribunal` | `ballots` (the five Orders that may vote, in the order of V2, then `survived` if there is one), `votes_for`, `votes_against`, `expelled` |

- Backlash is a `change` of `scrutiny` with `why` `backlash`, straight after the `roll`.
- Influence for a sway is a `change` with `why` `sway:<rival>`, before the `sway`.
- Scrutiny and Prestige after a tribunal have `why` `tribunal`, and follow the `verdict` in that order. After an expulsion the `ending` follows instead, and is the last entry.

**Tests:**

| | Do | Expect |
|---|---|---|
| V3a | W2 | In order: `tribunal` with `survived` 0; `influence` 3 to 2; `sway` of `vendex` 1 to 0; `verdict` 1 to 1, `expelled` false, five ballots; `scrutiny` 5 to 2; `prestige` 2 to 1 |
| V3b | W1 | `tribunal`; `verdict` 2 to 1, `expelled` true; `ending` `expelled`. Nothing after it |
| V3c | W4 | The `verdict` has six ballots, the last `survived` with 1 vote `for` |
| V3d | B3b | `aether` 4 to 3; `roll`; `scrutiny` 2 to 3, `why` `backlash`; `scrutiny` 3 to 4, with the challenge's `why` |

Suggested wording, for `play-screen.md` to settle. `<Name>` comes from `rivals.json`:

| Entry | Line |
|---|---|
| Backlash | `Backlash: two or more 1s. You gain 1 Scrutiny.` |
| Backlash at 6 | `Backlash: two or more 1s. Your Scrutiny is already 6.` |
| A sway | `You spend 1 Influence. <Name> will abstain.` |
| `verdict`, not expelled | `The Council votes 1 to 1 on expelling you. You stay.` |
| `verdict`, expelled | `The Council votes 2 to 1 to expel you.` |

## Data: `assets/data/tribunal.json`

### D1. The whole file

UTF-8 JSON, one object of strings. The text is new. Names, if any, are tokens as in `wizard-and-origins.md` D3; Stage 1 uses none here.

```json
{
  "warning_near": "People have begun to stop talking when you come in. Not all of them, yet.",
  "warning_due": "Somebody has put your name down for the next Council. It is in pencil.",
  "opening": "There is no motion this season. The chairs have been moved so that yours faces the others, and someone has thought to bring you water. The question is whether you should go on sitting here. You are not asked what you think.",
  "opening_again": "Your chair faces the others again. Someone has kept the notes from last time, and has marked the place.",
  "survived": "It is not enough to be rid of you. The chairs are put back where they were. Everyone is pleasant to you on the stairs, which is how you know they will go on talking about it.",
  "expelled": "The count is read once, and nobody asks to hear it again. Your keys are requested, politely. Two people you have never met offer to see you out, and do not say where to.",
  "backlash": "For a moment everything near you leans the wrong way. Then the world remembers what it was supposed to be, rather hard. Somebody will have noticed."
}
```

| Key | Shown |
|---|---|
| `warning_near`, `warning_due` | with the warning of that level (V1) |
| `opening` | when a tribunal begins and survived is 0 |
| `opening_again` | when one begins and survived is 1 or more |
| `survived`, `expelled` | with the result. The ending's own text, in `play-screen.md`, comes after `expelled` |
| `backlash` | with the result of any roll that caused Backlash, before the text of the roll's success or failure |

**Rules for the text,** also if it is changed:

- It must be true however the player came to have Scrutiny, however the votes fell, and whether or not the roll that caused Backlash worked.
- It says what the Magi see and say, and must be true under both readings in `hub/reference/setting-notes.md`. It never says what gods or magic are, or why Backlash happens.
- It names no person, from the timeline or otherwise.
- It gives no numbers of the rules. Those are shown beside it.
- No text is in `scripts/sim/`. The rules give ids and numbers, and the interface finds the text.

### D2. What the loader checks

`names.json` is loaded first. Every fault is reported with the file, the key and what is wrong, and the loader goes on to find the rest. If there is any fault, a new game cannot be started. The checks can be run on parsed data, without a file.

| | Check |
|---|---|
| L1 | The file exists, is valid JSON and is one object |
| L2 | It has exactly the seven keys in D1. Each is a string and not empty |
| L3 | Every token is an id in `names.json`, and no other brace appears |

**Tests:**

| | Do | Expect |
|---|---|---|
| D2a | Load the shipped file | No faults. Equal to D1 |
| D2b | Load faulty copies with one fault each: text that is not JSON (L1); `survived` missing (L2); an extra key `verdict` (L2); `opening` empty (L2); `backlash` a number (L2); `{nowhere}` in `expelled` (L3) | Each is refused with a message naming the fault |
| D2c | Load a copy with `opening` empty and `{nowhere}` in `expelled` | Both are reported |
| D2d | Search `scripts/sim/` for each text in the file | None is found |
| D2e | A person reads the seven texts against the rules above | No fault |

## Numbers in `scripts/sim/balance.gd`

The names are suggestions; the values are not.

| Constant | Value |
|---|---|
| `SCRUTINY_MIN`, `SCRUTINY_MAX`, `SCRUTINY_START` | 0, 6, 0 |
| `BACKLASH_SCRUTINY` | 1 |
| `TRIBUNAL_SCRUTINY` (this or higher is due) | 5 |
| `TRIBUNAL_EXPEL_REGARD` (this or lower votes to expel) | 0 |
| `TRIBUNAL_SURVIVED_VOTES` (for each one survived) | 1 |
| `TRIBUNAL_SCRUTINY_AFTER` | 2 |
| `TRIBUNAL_PRESTIGE_LOSS` | 1 |

The warning levels are worked out from `TRIBUNAL_SCRUTINY`: `near` is one below it. The number of 1s for Backlash is `BACKLASH_ONES` in `dice-and-boosts.md`. The price and limit of sway, and the votes of a finished rival, are the constants in `council-and-motions.md`, so that they are the same everywhere.

**Test:** the constants have these values.

## Code

`RefCounted` classes in `scripts/sim/`, with no scene. Suggested files: `scrutiny.gd` (the number, its limits, Backlash, the warning), `tribunal.gd` (T1 to T5, V2) and `tribunal_text.gd` (D1, D2). Everything that changes Scrutiny goes through one function that applies the limits and writes the log. The interface sends `sway` and `call_vote` and reads `view()` and `tribunal()`. It works out no vote, count or warning itself.

## Cover of `hub/decisions.md`

| Decision | Here |
|---|---|
| Scrutiny from 0 to 6, starting at 0 | S1 |
| The others vote and the player abstains | T3 |
| Held when a Council begins with Scrutiny at 5 or more | T1 |
| The question is expulsion | T3, T5 |
| Regard 0 or lower votes to expel, the rest against | T3 |
| Swayed as usual, which makes them abstain | T4 |
| Orders that vote with the player vote against | T3 |
| One more vote for each tribunal survived | T3 |
| More to expel than not ends the game; otherwise Scrutiny 2 and 1 Prestige lost | T5 |
| Backlash: a Magery roll, two or more 1s, 1 Scrutiny, success or not | B1 to B3 |
| From The season: a tribunal replaces the motion | T2 |
| From Rivals: a second vote for a completed Agenda | T3 |
| From Rolls: consequences are shown before the player commits | B4 |

## Open questions

Each has a default, used above. None stops the work.

1. **Do abstentions count as "not" voting to expel?** Default: no. Only votes for and against are compared, as for a motion and as in the simulation. If they counted, expulsion would be much rarer.
2. **Can a rival who votes against expulsion be swayed?** `hub/decisions.md` says each can be. Default: it is unavailable, because it could only harm the player. Ordinary sway refuses a useless choice in the same way.
3. **Can a second sway turn an abstaining rival against expulsion?** Default: no. The decision says that swaying makes them abstain.
4. **Does one sway silence both votes of a finished rival?** Default: yes, at the same price.
5. **Is the season's motion lost?** Default: no. None is drawn, so none is used up.
6. **Is the chance of Backlash shown before the player commits?** Default: yes, with what it would cost.
7. **Does Backlash come before the roll's other effects?** Default: yes. It matters only at the limits of Scrutiny.
8. **Is anything more added for three or more 1s?** Default: no, always 1.
9. **Does a player with no Prestige pay for surviving in another way?** Default: no, they lose nothing.
10. **Do votes for survived tribunals wear off?** Default: no, they last for the game.
11. **When is the player warned?** Default: at 4 that they are close, and at 5 or more that a tribunal is due, except in season 8, when no Council follows.
12. **Does the game wait if the player can do nothing in a tribunal?** Default: yes, until they call the vote.
13. **The first tribunal is easy to survive.** With the starting Regards, one Influence is enough (W2). The second costs two (W5), and a third needs a friend more. This is the owner's rule and is kept. It fits the simulation, where a player who ignored Scrutiny was seldom expelled unless they chose Forbidden Arts.

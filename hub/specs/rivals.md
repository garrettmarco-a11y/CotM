# Rivals: Regard, Evidence, plans and schemes

The three rivals of Stage 1: what they are, what they do in step 7 of a season,
and what the player can learn about them. The authority is `hub/decisions.md`
(Rivals; Actions, Assess and Court; "The rules keep secrets from the
interface"), which wins over this file.

Rules owned by other specs, and only named here:

| Rule | Spec |
|---|---|
| Dice pools, opposed rolls, boosts, previews, results, how a test fixes a roll | `dice-and-boosts.md` |
| Influence in an arena and its limits, investments by the player and the Regard they cost, leading | `arenas-and-influence.md` |
| Leans, votes, sway, Censure | `council-and-motions.md` |
| Which arenas each Agenda uses and in what order, which Agendas are Scholarly or Actuative, how they are dealt, the Grand Councilor vote | `agendas.md` |
| The steps of a season, Stances and when they are in force, the list of actions, the two logs, `snapshot()` and `view()`, endings | `season-and-stances.md` |
| Limits of Scrutiny, tribunals | `scrutiny-and-tribunals.md` |
| Challenges that change Regard or give Evidence | `challenges.md` |
| Names of peoples, Orders and arenas, tokens in text | `wizard-and-origins.md` |
| Layout, and the final wording of log lines | `play-screen.md` |

## What the player sees and does

1. Three colleagues sit at the table. For each the player always sees the name, people, Order, a description, Regard, how much Evidence they have, and their Influence in every arena.
2. Each rival wants one thing and does not say what. Every season the player sees where each put 1 Influence. They are never told why, or how it is going.
3. For 1 action, the player can **Assess** a rival to gain Evidence. The first piece tells whether the Agenda is Scholarly or Actuative. The second tells which it is.
4. For 1 action, the player can **Court** a rival to raise their Regard.
5. At the end of a season, the rival who likes the player least may scheme against them, if that rival dislikes them. The player sees who it was, the dice on both sides, and what it cost.
6. A rival who finishes their Agenda announces it. The player loses 1 Prestige, that rival has a second vote from then on, and the game continues.

## Terms

- **Rival id:** the id of the Order they lead: `verum`, `vendex` or `rutilis`.
- **Table order:** `verum`, `vendex`, `rutilis`, as in `hub/decisions.md`.
- **Regard:** what a rival thinks of the player. Rivals have none for each other.
- **Plan:** how far a rival's Agenda has gone, 0 to 5.
- **Finished rival:** one whose Agenda is complete.
- **Evidence:** a number for each rival, which the player holds and can spend.
- **Known:** what the player has learned about a rival's Agenda. It is not the same as the Evidence they hold now.
- **Schemer:** the rival who would scheme if step 7 happened now.

## The fixture

Tests use fixture **V** and change only what they name.

**Fixture V.** Season 3, step `actions`, 3 actions left, 3 unused Influence, Stance `wary`. Order `ars`. Potence, Charisma and Foresight 3, so Magery 3. 3 Æther, 2 Allies, 1 Apprenti (free), 2 Prestige, 2 Resources. Scrutiny 2. The player has 2 Influence in `ars` and none elsewhere. The player's Agenda is `imperium`, and they turned down `canto_magica`.

| Rival | Regard | Agenda | Plan | Evidence | Known | Influence |
|---|---|---|---|---|---|---|
| `verum` | 1 | `canto_magica` | 0 | 0 | 0 | 2 in `verum` |
| `vendex` | -1 | `grand_councilor` | 0 | 0 | 0 | 2 in `vendex` |
| `rutilis` | 0 | `forbidden_arts` | 0 | 0 | 0 | 2 in `rutilis` |

The arenas of each Agenda in the tests are those of the table in `hub/decisions.md`, in its order: `canto_magica` `indago`, `ars`; `forbidden_arts` `vendex`, `ocelots`; `imperium` `roth`, `kem`, `ithgar`; `grand_councilor` `aedilis`, `koinon`.

**Given dice and arenas.** The work of step 7 is split in two (see Code): one part draws, the other takes an arena and faces and applies the rules. A test that gives an arena or dice uses the second part, and no generator. "A success" for a test of a whole action is found with a seed, as in `dice-and-boosts.md` R9.

## Rules: the rivals

### V1. What the state holds

One record for each rival, in table order. `snapshot()` holds them as the list `rivals`.

| Field | Values | At the start |
|---|---|---|
| `id` | the rival id, which is also their Order | |
| `regard` | -3 to 3 | from `rivals.json` |
| `evidence` | 0 or more, no maximum | 0 |
| `known` | 0, 1 or 2 | 0 |
| `agenda` | an Agenda id. `""` until the Agendas are dealt | as dealt (`agendas.md`) |
| `plan` | 0 to 5 | 0 |
| `finished` | true or false | false |

- A rival's Order and Agenda never change during a game.
- Once `finished` is true it stays true, and the plan stays at 5.
- Influence in arenas is with the arenas, not here. Names and text are in the data file and not in the state.
- A rival has no traits, Backgrounds, Scrutiny or unused Influence. They roll 4 dice for everything, with no modifiers and no boosts.

**Tests:**

| | Do | Expect |
|---|---|---|
| V1a | New game, Agendas dealt | `verum` Regard 1, `vendex` -1, `rutilis` 0. Each has Evidence 0, known 0, plan 0, not finished, and an Agenda |
| V1b | V: `vendex` contests an investment; `vendex` rolls for their plan; `vendex` schemes | 4 dice each time |
| V1c | V1b with `vendex` leading `koinon` and `ocelots` | Still 4 dice each time |

### V2. Regard

Regard is a whole number from -3 to 3. A change that would pass a limit stops there, and the rest is lost.

Regard changes only by these:

| Cause | Change | Spec |
|---|---|---|
| Court, a success | +1 | A2 below |
| An investment that the rival contests | -1 | `arenas-and-influence.md` |
| Censure that passes, with its target | -2 | `council-and-motions.md` |
| The motion `honour` | +1 | `council-and-motions.md` |
| A challenge | as written | `challenges.md` |

It does not drift back with time. Schemes, Assess, the player's votes and a rival finishing do not change it.

Regard is used by leans and Censure, tribunals, the Grand Councilor vote, schemes (S4) and the rivals' lines (D3).

**Who likes the player least, and most.** The rival with the lowest Regard, and the one with the highest. If several are equal, it is the first of them in table order. Finished rivals count. This one rule serves schemes, motions and challenges, so the rules answer it in one place.

**Tests:**

| | Regard `verum`, `vendex`, `rutilis` | Least | Most |
|---|---|---|---|
| V2a | 1, -1, 0 | `vendex` | `verum` |
| V2b | 0, 0, 0 | `verum` | `verum` |
| V2c | 1, -2, -2 | `vendex` | `verum` |
| V2d | -1, 2, 2 | `verum` | `vendex` |
| V2e | -1, 0, -1 | `verum` | `vendex` |
| V2f | -3, 3, 0, with `verum` and `vendex` finished | `verum` | `vendex` |

| | Do | Expect |
|---|---|---|
| V2g | `vendex` at 2: change of +2 | 3. The entry has `due` 2, `amount` 1 |
| V2h | `vendex` at -2: change of -2 | -3. `due` -2, `amount` -1 |
| V2i | V: one whole step 7, with a scheme that succeeds | Every Regard as before |

## Rules: step 7, the rivals act

### S1. The order

1. `verum`, if not finished: invests (S2), then rolls for the plan (S3).
2. `vendex`, the same.
3. `rutilis`, the same.
4. One scheme at most (S4).

Then the season ends (`season-and-stances.md` S6).

- Each rival is done completely, a finish and its consequences included, before the next begins.
- **A finished rival neither invests nor rolls for a plan,** and nothing is drawn for them. They can still scheme. A rival who finishes in this step has already invested and rolled, and can scheme in the same step.
- All of it happens in season 8 too.
- None of it happens if the game ended earlier in the season.
- Nothing in this step is chosen by the player.

Draws, in order: for each unfinished rival, one `randi_range(0, size - 1)` for the arena and then 4 dice; then, if there is a scheme, the schemer's 4 dice and the player's dice.

**Tests:**

| | Do | Expect |
|---|---|---|
| S1a | V in season 8 at `actions`, seed 1: end the actions. On a second generator with the same `state` at that moment, draw by hand: for each rival a pick from 2 arenas and 4 dice; then 4 dice and 3 dice | The same arenas, plans and scheme, and the same `state` once the game is over |
| S1b | The same with `vendex` finished | By hand: a pick and 4 dice for `verum`, the same for `rutilis`, then 4 and 3. Influence and plan of `vendex` are unchanged. `vendex` still schemes |
| S1c | V in season 8 at `actions`, every Regard 0, all three finished: end the actions | Nothing is drawn: `state` is unchanged. No number changes except actions left and unused Influence |
| S1d | V in season 8 at `actions`, `verum` with plan 4: end the actions, `verum` with a success | `verum` is finished, and a scheme by `vendex` is rolled before the ending |

### S2. The investment

The rival picks one of the arenas their Agenda uses, each with the same chance, and gains 1 Influence there.

- It is a direct change (`arenas-and-influence.md` R5): never contested, and it costs no Regard.
- They do not look at who is strong there, at how much they have, or at what the player does.
- **An arena where they have 10 already can still be picked.** Then they stay at 10 and the 1 is lost. There is no second pick and it goes nowhere else. The plan is rolled as usual.

**Tests**, each on V, with the arena given:

| | Change to V | Do | Expect |
|---|---|---|---|
| S2a | | `verum` invests in `indago` | `verum` has 1 in `indago`, 0 in `ars`, 2 in `verum` |
| S2b | `verum` has 9 in `indago` | the same | 10 |
| S2c | `verum` has 10 in `indago` | the same, then `[4, 5, 1, 2]` for the plan | 10 in `indago` and 0 in `ars`. Plan 1. The public entry has `due` 1, `amount` 0 |
| S2d | The player has 5 in `ars` | `verum` invests in `ars` | The player 5, `verum` 1. No roll for it, Regard still 1 |
| S2e | | Run step 7 with seeds 1 to 200, each on a fresh V. Repeat with each rival having each of the four Agendas | Influence rises only in arenas of that rival's Agenda. Each of those arenas rises at least once |

### S3. The plan

After investing, the rival makes an ordinary roll: 4 dice, difficulty 2. On a success the plan rises by 1. On a failure nothing happens.

**At 5 the Agenda is complete.** Then at once, in this order:

1. The rival becomes finished, and what their Agenda was becomes public (K2).
2. The player loses 1 Prestige, but not below 0.
3. From the next count of votes, the rival has 2 votes. How they are counted is in `council-and-motions.md`.

- Nothing else changes: not Regard, Evidence or Influence in any arena.
- If several finish in the same step, each costs 1 Prestige.
- The game goes on. In season 8 it decides which ending is reached (`season-and-stances.md` E1).
- Only Censure lowers a plan. It cannot be used on a finished rival.

**Tests**, each on V, arena `indago` for `verum`:

| | Change to V | Dice | Expect |
|---|---|---|---|
| S3a | | `[4, 5, 1, 2]` | Plan 1 |
| S3b | | `[6, 1, 2, 3]` | Plan 0 |
| S3c | | `[6, 6, 6, 6]` | Plan 1: extra successes do nothing |
| S3d | `verum` has plan 4 | `[4, 4, 1, 1]` | Plan 5, finished. Prestige 1. Regard 1, Evidence 0. `verum` has 2 votes at the next Council |
| S3e | `verum` has plan 4 | `[4, 3, 1, 1]` | Plan 4, not finished. Prestige 2 |
| S3f | `verum` has plan 4, 0 Prestige | `[4, 4, 1, 1]` | Finished. Prestige 0; the entry has `due` -1, `amount` 0 |
| S3g | `verum` and `rutilis` have plan 4, 2 Prestige; `rutilis` in `ocelots` | `[4, 4, 1, 1]` for both | Both finished, 0 Prestige |

### S4. Schemes

**Who.** After all three have acted, take the rival who likes the player least (V2). If their Regard is **-1 or lower**, they scheme. If it is 0 or higher, nobody does and nothing is drawn. Another rival with low Regard does not act in their place, so there is never more than one scheme in a season.

**The roll.** An opposed roll with the rival as the roller.

- The rival has 4 dice.
- The player has Foresight, with these modifiers in this order: the Stance's dice against schemes (Guarded, +2), and the Koinon's die on Foresight if they lead it. Wary's dice are only for Assess. The pool is never below 1.
- The Stance is the one in force this season and not the one just chosen. The lead is taken as it is now, after the rivals have invested.
- The player cannot boost, and is not asked anything.

**The result.** The roller wins if their successes reach the other side's.

| Rival's successes against the player's | Result |
|---|---|
| more | the scheme works |
| **equal, 0 against 0 included** | **the scheme works** |
| fewer, so always with 0 against 1 or more | the scheme fails |

This is the owner's rule that a roll succeeds if successes reach the difficulty, which is the other side's successes. `testing/simulation/sim.py` gave ties to the player. See open question 1.

**If it works,** in this order:

1. The player loses 1 Influence in their **strongest arena**: the one where they have the most, whether or not they lead it. If several are equal, it is the first in the order of arenas in `arenas-and-influence.md` R1: `kem`, `roth`, `ithgar`, `koinon`, `ocelots`, `alisei`, `indago`, `verum`, `ars`, `vendex`, `aedilis`, `rutilis`. No one gains what is lost.
2. The player gains 1 Scrutiny, up to its limit.

A player with no Influence in any arena loses none, and still gains the Scrutiny.

**If it fails,** nothing changes.

**What the player is told.** Always, in the public log: who schemed, both sides' dice, where the player's dice came from, and whether it worked. If it worked, also which arena was hit, and the Scrutiny. If nobody schemed, nothing is said. None of it has to do with the rival's Agenda. Before the step, `view()` names the schemer, since that follows from Regard, which is public.

**Worked chances that a scheme works** (for checking; not shown to the player):

| The player's dice | For example | Chance | As in the simulation, where the player wins ties |
|---|---|---|---|
| 2 | Foresight 2 | 57/64, 89% | 42/64, 66% |
| 3 | Foresight 3 | 99/128, 77% | 64/128, 50% |
| 4 | Foresight 3, Koinon | 163/256, 64% | 93/256, 36% |
| 5 | Foresight 3, Guarded | 256/512, 50% | 130/512, 25% |
| 6 | Foresight 3, Guarded, Koinon | 386/1024, 38% | 176/1024, 17% |

**Tests, who schemes:**

| | Regard `verum`, `vendex`, `rutilis` | Schemer |
|---|---|---|
| S4a | 1, -1, 0 | `vendex` |
| S4b | 0, 0, 0 | nobody |
| S4c | -1, -1, -1 | `verum`, once |
| S4d | 0, -2, -2 | `vendex`, once |
| S4e | -1, -3, -2 | `vendex`, once |
| S4f | -1, 0, 1, with `verum` finished | `verum` |

**Tests, the result**, each on V, schemer `vendex`, dice given as rival then player:

| | Change to V | Dice | Expect |
|---|---|---|---|
| S4g | | `[4, 5, 1, 2]`, `[6, 1, 2]` | 2 against 1: works. Ars 1, Scrutiny 3 |
| S4h | | `[4, 1, 1, 2]`, `[6, 1, 2]` | 1 against 1, a tie: works |
| S4i | | `[1, 1, 2, 3]`, `[1, 2, 3]` | 0 against 0: works |
| S4j | | `[1, 1, 2, 3]`, `[4, 2, 3]` | 0 against 1: fails. Ars 2, Scrutiny 2 |
| S4k | | `[4, 1, 1, 2]`, `[6, 5, 2]` | 1 against 2: fails |
| S4l | 3 in `kem`, `ars` and `aedilis` | as S4g | Kem 2. The others 3 |
| S4m | 1 in `kem`, 4 in `ars`, 4 in `aedilis` | as S4g | Ars 3. The others unchanged |
| S4n | 4 in `roth`, where `rutilis` has 6; 3 in `ars` | as S4g | Roth 3: the most, though the player does not lead there. `rutilis` still 6 |
| S4o | 0 in every arena | as S4g | 0 everywhere, and no entry for an arena. Scrutiny 3 |
| S4p | Scrutiny 6 | as S4g | Ars 1, Scrutiny 6; the entry has `due` 1, `amount` 0 |

**Tests, the player's dice**, each on V:

| | Change to V | Dice, and their parts |
|---|---|---|
| S4q | | 3: `foresight` 3 |
| S4r | `guarded`, and `wary` chosen for next season | 5: `foresight` 3, `stance:guarded` 2 |
| S4s | `wary`, and `guarded` chosen for next season | 3 |
| S4t | `guarded`, 3 in `koinon` and no rival there | 6: `foresight` 3, `stance:guarded` 2, `arena:koinon` 1 |
| S4u | 3 in `koinon`, `vendex` has 2 there and invests in it this step | 3: nobody leads |
| S4v | Order `indago`; 5 Apprenti | 3. No Apprenti becomes busy |

### S5. One worked step 7

Given: season 5, Order `ars`, Foresight 3, `guarded` in force. The player's Agenda is `grand_councilor`. Nobody is finished and every Evidence is 0.

| | Before | After |
|---|---|---|
| `verum`: Agenda, plan | `forbidden_arts`, 4 | `forbidden_arts`, **5, finished** |
| `verum`: `verum`, `vendex`, `ocelots` | 2, 1, 3 | 2, 1, **4** |
| `vendex`: Agenda, plan | `imperium`, 2 | `imperium`, 2 |
| `vendex`: `vendex`, `roth`, `kem`, `ithgar` | 2, 2, 1, 1 | 2, 2, **2**, 1 |
| `rutilis`: Agenda, plan | `canto_magica`, 3 | `canto_magica`, **4** |
| `rutilis`: `rutilis`, `indago`, `ars` | 2, 2, 2 | 2, **3**, 2 |
| Regard, in table order | -1, -1, 1 | -1, -1, 1 |
| Player: `kem`, `koinon`, `ars` | 3, 2, 3 | **2**, 2, 3 |
| Prestige | 3 | **2** |
| Scrutiny | 2 | **3** |

Influence not listed is 0.

1. **`verum`** picks `ocelots`: 3 to 4. Dice `[4, 6, 2, 5]`, 3 successes: plan 4 to 5. They are finished, and everyone hears that it was Forbidden Arts. Prestige 3 to 2. They have 2 votes from the next Council.
2. **`vendex`** picks `kem`: 1 to 2. Dice `[1, 4, 3, 2]`, 1 success: no progress.
3. **`rutilis`** picks `indago`: 2 to 3. Dice `[5, 5, 1, 3]`, 2 successes: plan 3 to 4.
4. **Scheme.** `verum` and `vendex` tie for lowest Regard at -1. `verum` is first in the table, and being finished does not matter. Dice `[4, 2, 6, 1]`, 2 successes. The player has Foresight 3 and Guarded 2, and does not lead the Koinon: 5 dice, `[5, 3, 1, 4, 2]`, 2 successes. A tie, so the scheme works. The player is strongest in Kem and Ars, with 3 in each. Kem comes first: 3 to 2. Scrutiny 2 to 3. The player no longer leads Kem, where `vendex` also has 2.

**The public log gets, in this order:**

| | `kind` | `who` | `what`, `where` | Numbers | `why` |
|---|---|---|---|---|---|
| 1 | `change` | `verum` | `influence`, `ocelots` | 3 to 4 | `rival:verum` |
| 2 | `agenda_finished` | `verum` | | `agenda` `forbidden_arts` | `rival:verum` |
| 3 | `change` | `player` | `prestige` | 3 to 2 | `rival:verum` |
| 4 | `change` | `vendex` | `influence`, `kem` | 1 to 2 | `rival:vendex` |
| 5 | `change` | `rutilis` | `influence`, `indago` | 2 to 3 | `rival:rutilis` |
| 6 | `roll` | `verum` | | success, 2 against 2 | `scheme:verum` |
| 7 | `change` | `player` | `influence`, `kem` | 3 to 2 | `scheme:verum` |
| 8 | `change` | `player` | `scrutiny` | 2 to 3 | `scheme:verum` |

**The secret log gets, in this order:** the roll of `verum` and their plan 4 to 5; the roll of `vendex`; the roll of `rutilis` and their plan 3 to 4.

**Test:** set up the position, give the arenas and dice above, and compare the state and both logs with the tables. Then read `view()`: the Agenda of `verum` is `forbidden_arts`; those of `vendex` and `rutilis` are `""`, and no plan is there.

## Rules: the two actions

Both cost 1 action and are not limited to once a season. They have one entry for each rival in table order, and the `choice` is the rival id. What makes any action unavailable, and the order of events, are in `season-and-stances.md` A1 and A2. The same rival may be chosen again in the same season.

### A1. Assess a rival

Roll Foresight, difficulty 2. Success: +1 Evidence on that rival (K1). Failure: nothing more.

- Modifiers: the Stance's dice for Assess (Wary, +2), then the Koinon's die if the player leads it. Boosts: Apprenti, with the usual limit of 2.
- The preview has an empty `price` and `on_failure`, and `on_success` `{"clue": 1}`, the id for Evidence in the challenge data.
- The rival does not notice. Regard does not change.
- After the general reasons, it is unavailable with **`finished`** if that rival is finished: there is nothing left to learn, and no Censure to use it for.
- It stays available when the Agenda is already known, since Censure uses Evidence.

**Tests**, each from V:

| | Change to V | Do | Expect |
|---|---|---|---|
| A1a | `guarded` | read the preview for `vendex` | 3 dice, difficulty 2, 1/2. 1 boost available: 4 dice, 11/16 |
| A1b | | read the preview for `vendex` | Parts `foresight` 3, `stance:wary` 2. 5 dice, 26/32. With 1 boost 6 dice, 57/64 |
| A1c | | assess `vendex`, no boosts, success | Evidence 1 on `vendex`, 0 on the others. 2 actions left. Every Regard unchanged |
| A1d | | assess `vendex`, 1 boost, failure | Evidence 0. 1 Apprenti, busy. 2 actions left |
| A1e | `vendex` finished | assess `vendex`; `verum` | Refused with `finished`, nothing drawn; accepted |
| A1f | Evidence 2 on `vendex`, known 2 | assess `vendex`, success | Evidence 3 |
| A1g | | assess `vendex` three times, each a success | Evidence 3, 0 actions left |
| A1h | | assess `indago` | Refused with `unknown` |
| A1i | `vendex` finished, 0 actions left | assess `vendex` | Refused with `no_actions` |

### A2. Court a rival

Roll Charisma, difficulty 2. Success: +1 Regard with that rival. Failure: nothing more, and Regard does not fall.

- Modifiers: the Stance's dice for Charisma. Boosts: Allies, with the usual limit of 2.
- The preview has an empty `price` and `on_failure`, and `on_success` `{"regard": 1}`.
- After the general reasons, it is unavailable with **`at_limit`** if that rival's Regard is 3.
- A finished rival can be courted. They still vote and scheme.

**Tests**, each from V:

| | Change to V | Do | Expect |
|---|---|---|---|
| A2a | | read the preview for `vendex` | 3 dice, 1/2. With boosts 4 dice, 11/16, and 5 dice, 26/32 |
| A2b | `aggressive`; then `studious` | the same | 2 dice, 1/4, each time |
| A2c | | court `vendex`, no boosts, success | Regard 1, 0, 0. 2 actions left. At the end of the season nobody schemes |
| A2d | | court `vendex`, 2 boosts, failure | Regard 1, -1, 0. 0 Allies |
| A2e | `verum` at 3 | court `verum` | Refused with `at_limit`; 3 actions left |
| A2f | `verum` at 2 | court `verum` twice, the first a success | Regard 3; the second is refused with `at_limit` |
| A2g | `vendex` finished | court `vendex`, success | Regard 0 |
| A2h | | court `vendex` twice, each a success | Regard of `vendex` 1, 1 action left |

## Rules: Evidence and what is known

### K1. Evidence

Evidence is counted for each rival separately. It comes from Assess and from challenges. Only Censure uses it (`council-and-motions.md`).

| When Evidence on a rival reaches | The player learns | `known` becomes |
|---|---|---|
| 1 | whether the Agenda is Scholarly or Actuative | 1 |
| 2 | which Agenda it is | 2 |

- It is learned in the moment the Evidence is gained, whatever it came from. If one gain passes both, both are learned, in that order.
- **What is learned is never forgotten.** `known` never falls. After Censure has used the Evidence, the player still knows the Agenda, and new Evidence teaches nothing more.
- **Evidence has no maximum.** More than 2 teaches nothing, and is kept for Censure.
- It is not lost with time. When a rival finishes, the number stays and has no further use.
- A challenge can give Evidence on a finished rival. The number rises and nothing else happens.
- The rules draw no conclusions for the player. If what is known leaves only one Agenda possible, `view()` still shows only what this rule gives.
- Evidence never tells how far the plan has gone.

**Tests**, each from V, with Evidence given directly:

| | Do | Expect |
|---|---|---|
| K1a | +1 on `vendex` | Evidence 1, known 1. `view()`: kind `actuative`, Agenda `""`. Nothing new about the others |
| K1b | +1 on `verum` | Kind `scholarly`, Agenda `""` |
| K1c | +1 on `vendex`, twice | Evidence 2, known 2. Agenda `grand_councilor` |
| K1d | K1c, then Censure uses 2 | Evidence 0, known 2. `view()` still has Agenda `grand_councilor` |
| K1e | K1d, then +1 on `vendex` | Evidence 1, known 2. No `learned` entry |
| K1f | +2 on `vendex` at once | Evidence 2, known 2. Two `learned` entries, for the kind and then the Agenda |
| K1g | +1 on `vendex`, twelve times | Evidence 12, known 2 |
| K1h | `vendex` at plan 3: +2 on `vendex`, then search `view()` | The plan is not there |
| K1i | +2 on `vendex` and +2 on `verum`. The player's own Agenda is `imperium`, so `rutilis` must have `forbidden_arts` | For `rutilis`: kind `""`, Agenda `""` |
| K1j | `vendex` finished with Evidence 1: +1 on `vendex` | Evidence 2, no `learned` entry |

### K2. What can be read

Everything the interface can read about a rival is in `view()`, in the list `rivals`. **Yes** means readable, **no** means that it is not there in any form.

| | Evidence 0, nothing learned | Evidence 1 | Evidence 2 or more | Evidence used, after 2 | Agenda completed | Game over |
|---|---|---|---|---|---|---|
| Name, people, Order, description, line | yes | yes | yes | yes | yes | yes |
| Regard, Evidence, `known`, `schemer` | yes | yes | yes | yes | yes | yes |
| Influence in every arena, and changes to it | yes | yes | yes | yes | yes | yes |
| Whether they are finished, and their number of votes | yes | yes | yes | yes | yes | yes |
| Scholarly or Actuative | **no** | yes | yes | yes | yes | yes |
| Which Agenda | **no** | **no** | yes | yes | yes | yes |
| How far the plan has gone | **no** | **no** | **no** | **no** | that it is complete | yes |
| The rolls for the plan | **no** | **no** | **no** | **no** | **no** | yes |

- "Agenda completed" is the same whatever the Evidence was, 0 included. Completing one reveals that Agenda only, and nothing about the other rivals.
- "Game over" is any of the four endings, and is the same for all three rivals.
- That a rival has a plan, needs 5 successes and has a good chance each season is a rule and not a secret. The help text may say so.

The fields, for each rival:

| Field | Contents |
|---|---|
| `id` | the rival id. The interface finds name, people, description and lines in the data with it |
| `regard`, `evidence`, `known`, `finished` | as in V1 |
| `votes` | 1, or 2 when finished |
| `band` | `low`, `middling` or `high` (D3) |
| `agenda_kind` | `scholarly` or `actuative`. `""` if not readable |
| `agenda` | the id. `""` if not readable |
| `plan` | only there when the game is over |

`view()` also has `schemer`: the id of the rival who would scheme now, or `""`. When the game is over it is `""`.

- `agenda_kind` is readable if `known` is 1 or more, or the rival is finished, or the game is over. `agenda` is readable if `known` is 2, or the rival is finished, or the game is over.
- **A hidden value looks the same whatever it is.** There is no "hidden" list and no length, count or order that depends on it.
- The same holds for everything else the interface can get: the list of actions and its previews, `meeting()` of the Council, the answer to a command, and error messages.

### K3. What the log says

Kinds, fields and the two logs are in `season-and-stances.md` L1 and L2. This is what rivals add:

| What happened | Log | Entry |
|---|---|---|
| A rival invests | public | `change`, `who` the rival, `what` `influence`, `where` the arena, `why` `rival:<id>` |
| The roll for a plan | **secret** | `roll`, `who` the rival, `why` `rival:<id>` |
| The plan advances, the last step included | **secret** | `change`, `what` `plan`, `why` `rival:<id>` |
| A rival finishes | public | kind `agenda_finished`, `who` the rival, `why` `rival:<id>`, and `agenda` |
| The Prestige this costs | public | `change`, `who` `player`, `why` `rival:<id>` |
| The roll for a scheme | public | `roll`, `who` the rival, `why` `scheme:<id>`, and `opponent_parts` from the preview |
| What a scheme costs | public | `change`, `who` `player`, `why` `scheme:<id>` |
| Assess: the action, the roll, the Evidence | public | `why` `action:assess`. The Evidence has `who` the rival and `what` `evidence` |
| Court: the action, the roll, the Regard | public | `why` `action:court` |
| Something is learned | public | kind `learned`, `who` the rival, `what` `agenda_kind` or `agenda`, `value`, and the `why` of the Evidence. Straight after the Evidence |

- A boost for these actions has `why` `boost:assess` or `boost:court`.
- When a plan reaches 5, the order is: roll, plan, `agenda_finished`, Prestige.
- **An investment is worded the same for every Agenda.** It says who, how much and where, and never that it is for, needed by, or expected of anything. It does not point out a pattern. Nothing says that a plan went well or badly, or that something is left unsaid.

Suggested wording, for `play-screen.md` to settle. `<Name>` and `<short>` come from `rivals.json`, and arenas from `names.json`:

| Entry | Line |
|---|---|
| Investment | `<Name> puts 1 Influence into <arena>.` |
| Investment at 10 | `<Name> puts 1 Influence into <arena>, where they can have no more.` |
| `agenda_finished` | `<Name> has finished what they were doing. It was <Agenda>. They have a second vote.` |
| A scheme that works | `<Name> schemes against you, 2 successes to your 2. You lose 1 Influence in <arena> and gain 1 Scrutiny.` |
| A scheme that fails | `<Name> schemes against you, 1 success to your 2. Nothing comes of it.` |
| `learned`, the kind | `What <short> wants is Scholarly.` |
| `learned`, the Agenda | `<short> is working on <Agenda>.` |

**Tests:**

| | Do | Expect |
|---|---|---|
| K3a | V: assess `vendex`, no boosts, success | `log`, in order: `actions` 3 to 2; `roll`; `evidence` of `vendex` 0 to 1; `learned` with `what` `agenda_kind`, `value` `actuative`. All have `why` `action:assess` |
| K3b | V: court `vendex`, 1 boost, success | `actions` 3 to 2; `allies` 2 to 1, `why` `boost:court`; `roll`; `regard` of `vendex` -1 to 0 |
| K3c | V, step 7 with no finish; once with every plan roll a success, and once with every one a failure, the same arenas and the same scheme | The two public logs are equal. The secret logs are not |
| K3d | The scheme of S4r | Its entry has `opponent_parts` `foresight` 3 and `stance:guarded` 2, and 5 faces in `opponent_dice` |
| K3e | S4j | The public log has the `roll` with `success` false, and no change for the player before the end of the season |

### K4. Proving that no secret gets out

"Everything public" means: `view()`, its log included; the list of actions with every preview; the Council's `meeting()`; and the answer to the last command.

**1. Nothing public depends on a secret.** Make copies of a state that differ only in what should be hidden. Everything public must be equal, compared as whole dictionaries.

| | States | Copies | Expect |
|---|---|---|---|
| K4a | V, at each of the steps `council`, `diplomacy`, `delegate`, `actions` and `stance` | The 6 ways to deal the three Agendas to the three rivals, each with plans 0, 0, 0; 4, 4, 4; and 1, 2, 3. 18 copies | All equal |
| K4b | V with known 1 and Evidence 1 on `vendex` | The 4 deals where `vendex` has a Scholarly Agenda, with plans as in K4a | All equal |
| K4c | V with known 1 and Evidence 1 on `vendex` | The 2 deals where `vendex` has `grand_councilor` | Equal to each other. They differ from K4b only in `agenda_kind` of `vendex` |
| K4d | V with known 2 and Evidence 0 on `vendex` | The 2 deals where `vendex` has `canto_magica`, with plans as in K4a | All equal |
| K4e | V with `vendex` finished with `canto_magica`, known 0 | The 2 deals where `vendex` has it, the other plans 0 or 4 | All equal |

These copies are made by changing the records, with no log entries for it.

**2. Nothing is logged early.** Play 100 games for each of the four player Agendas, with seeds 1 to 100. The test picks commands at random from those available, with a generator of its own. After every command, until the game is over:

- For each rival whose `known` is below 2 and who is not finished: `agenda` in `view()` is `""`. No public log entry with that rival's id in `who` or `why` holds any Agenda id.
- If `known` is also 0: `agenda_kind` is `""`, and no such entry holds `scholarly` or `actuative`.
- No rival has a `plan` field. No public entry has `what` `plan`, and no public `roll` has `why` `rival:<id>`.
- `view()` has no `secret_log`, `rng_state` or Agenda of a rival under any other name: every string in it is searched for the Agenda ids, apart from the player's own Agenda, the one they turned down, those revealed above, and lists of rules that are the same in every game.
- The public log holds exactly one `influence` entry with `why` `rival:<id>` for each step 7 in which that rival began unfinished.

Each of these must be seen to work: the test also counts that, over all games, at least one Agenda was learned, one was revealed by finishing, and one was still hidden when the game ended.

**3. The reveal happens when it should.**

| | Do | Expect |
|---|---|---|
| K4f | K1a and K1c, reading `view()` before and after | The value is not there before, and is there after |
| K4g | S3d, reading `view()` before and after | `verum`: `agenda` from `""` to `canto_magica`, `agenda_kind` from `""` to `scholarly`, `votes` 1 to 2, `known` still 0. `vendex` and `rutilis`: still `""` |
| K4h | V at plans 1, 2, 3; end the game by each of the four endings. For `time_up_rival`, `rutilis` is finished at 5 | `view()` has the Agenda, kind and plan of all three, and `secret_log` |
| K4i | V: read the Influence of all three rivals in all twelve arenas through `view()` | Equal to the state. Equal again after any step 7 |

**4. The interface has no other way in.** Search `scripts/ui/` for `snapshot(` and for the class that holds the rivals: none found. It is given the game object and uses its commands, `view()`, `meeting()` and the list of actions.

## Data: `assets/data/rivals.json`

### D1. The format

UTF-8 JSON, one object with one field, `rivals`: an array of three, in table order.

| Field | Type | Meaning |
|---|---|---|
| `id` | string | The rival id |
| `order` | string | The Order they lead, an id of kind `order` in `names.json`. The same as `id` in Stage 1 |
| `name` | string | The full name, the only place it is spelled |
| `short_name` | string | For use in sentences, such as "Casimir's Regard" |
| `people` | string | An id of kind `people` in `names.json` |
| `home` | string, optional | An id of kind `region` or `place`: where they are from |
| `regard` | whole number, -3 to 3 | Starting Regard |
| `description` | string | Who they are, in one or two sentences |
| `lines` | object | `low`, `middling` and `high`, each an array of at least one string (D3) |

- **Leans are not here.** How each rival leans on each motion is stored with the motion, in `assets/data/motions.json` under the rival id (`council-and-motions.md` D1), so that a new motion needs one change.
- Text may use tokens such as `{roth}`, as in `wizard-and-origins.md` D3.
- The file says nothing about Agendas. They are dealt by chance, and no text may hint at one.
- Dice, difficulties and the limits of Regard are the same for all three and are in `balance.gd`.

One complete entry, as it stands in the file:

```json
{
  "rivals": [
    {
      "id": "verum",
      "order": "verum",
      "name": "Ilvaren Tisk",
      "short_name": "Ilvaren",
      "people": "verath",
      "regard": 1,
      "description": "Has corrected the same history for three hundred years, and is nearly happy with it.",
      "lines": {
        "low": [
          "I have made a note of what you said. I have made several.",
          "Three hundred years of records, and you are the first page I have wanted to lose."
        ],
        "middling": [
          "You are in the margins at present. Most people are.",
          "Do tell me what happened. I will tell you where you are wrong."
        ],
        "high": [
          "I have corrected your entry. You come out of it rather well.",
          "Sit down. I have found a very old mistake, and I would like somebody to enjoy it with."
        ]
      }
    }
  ]
}
```

This excerpt alone does not pass the loader, which wants all three.

### D2. All three

| Field | `verum` | `vendex` | `rutilis` |
|---|---|---|---|
| `name` | Ilvaren Tisk | Hesh-Karu | Casimir Drault |
| `short_name` | Ilvaren | Hesh-Karu | Casimir |
| `people` | `verath` | `saurokin` | `human` |
| `home` | left out | left out | `roth` |
| `regard` | 1 | -1 | 0 |
| `description` | as above | Keeps the lower vault. Has never raised their voice, which people mention. | Knows every ambassador's children by name. Asks after them. |

### D3. What they say

Each rival has lines for three bands of Regard:

| Band | Regard | Why there |
|---|---|---|
| `low` | -3 to -1 | They may scheme |
| `middling` | 0 and 1 | |
| `high` | 2 and 3 | They would vote for the player as Grand Councilor |

**Which line.** With `n` lines in the band, it is line `(season - 1) mod n`, counting from 0. Nothing is drawn. If Regard changes during a season, the line changes with the band at once. Where a line is shown is for `play-screen.md`. Lines have no effect and are not logged.

| Rival | Band | Lines, in order |
|---|---|---|
| `verum` | all | as in D1 |
| `vendex` | `low` | "You need not speak up. I heard you the first time." |
| | | "I have counted the keys again. I do that when you visit." |
| | `middling` | "The lower vault is shut. Was there something else?" |
| | | "You may stay. Please touch nothing." |
| | `high` | "I have put a chair out for you. It is the one that does not wobble." |
| | | "If something troubles you, tell me quietly. I will see to it quietly." |
| `rutilis` | `low` | "I asked after your family. Nobody seemed to know them." |
| | | "How good to see you. I was only now explaining you to somebody." |
| | `middling` | "You look well. The ambassador's youngest has a cough, since you did not ask." |
| | | "We must have dinner. I say that to everyone, and some of them come." |
| | `high` | "I told the ambassador's daughter about you. She wants to be you, poor child." |
| | | "Say nothing yet. Let me pour, and then say everything." |

Any text added later keeps to these rules, from `hub/reference/setting-notes.md` and `hub/decisions.md`:

- It does not say what gods or magic really are, and is true under both readings.
- It names nobody from the timeline. People without names, such as an ambassador, are fine.
- It does not hint at an Agenda, a plan or its progress.
- It gives no year. It does not give a rival a pronoun other than "they" unless the owner has.

**Tests:**

| | Do | Expect |
|---|---|---|
| D3a | The band for each Regard from -3 to 3 | `low` three times, `middling` twice, `high` twice |
| D3b | `vendex` at -1 in seasons 1, 2, 3 | The first `low` line, the second, the first |
| D3c | V: read the line of `vendex`, court them with a success, read it again | Season 3: "You need not speak up. I heard you the first time."; then "The lower vault is shut. Was there something else?" The reading draws nothing |
| D3d | Search all text in the file for the names of the four Agendas, "Scholarly", "Actuative", and the people under "Use with care" in the setting notes | None found |
| D3e | A person reads every line and description against the rules above | No fault |

### D4. What the loader checks

`names.json` is loaded first. Every fault is reported with the file, the id and what is wrong, and with any fault a new game cannot be started, as for `origins.json` in `wizard-and-origins.md` D4.

| | Check |
|---|---|
| L1 | The file exists, is valid JSON and is one object |
| L2 | Every required field is there with the right type. Strings and arrays are not empty. There are no unknown fields |
| L3 | There are exactly three, with the ids `verum`, `vendex`, `rutilis` in that order |
| L4 | `order` is an id of kind `order`, and the same as `id` |
| L5 | `people` is an id of kind `people`. `home`, if there, is of kind `region` or `place` |
| L6 | `regard` is a whole number from -3 to 3. Godot reads every JSON number as a float, so 1.0 passes and 1.5 does not. It is stored as an integer |
| L7 | `lines` has `low`, `middling` and `high`, and nothing else |
| L8 | Every token is an id in `names.json`, and there is no other brace |

**Tests:**

| | Do | Expect |
|---|---|---|
| D4a | Load the shipped file | No faults. Equal to D1, D2 and D3 |
| D4b | Load faulty copies with one fault each: text that is not JSON (L1); `description` missing (L2); `regard` renamed `reguard` (L2); `leans` added (L2); two rivals (L3); `vendex` first (L3); `order` `indago` for `verum` (L4); `people` `roth` (L5); `home` `human` (L5); `regard` 4, then 1.5 (L6); `high` missing (L7), then an empty array (L2); `{nowhere}` in a line (L8) | Each is refused with a message naming the fault |
| D4c | Load a copy with the names and descriptions changed, and play one season | The new names are shown, and every rule works as before |
| D4d | Search `scripts/sim/` for each `name`, `short_name`, `description` and line | None found |

## Numbers in `scripts/sim/balance.gd`

The names are suggestions; the values are not.

| Constant | Value |
|---|---|
| `RIVALS` | `verum`, `vendex`, `rutilis`, in table order |
| `RIVAL_DICE` | 4 |
| `REGARD_MIN`, `REGARD_MAX` | -3, 3 |
| `RIVAL_INVEST` | 1 |
| `PLAN_DIFFICULTY`, `PLAN_GAIN`, `PLAN_GOAL` | 2, 1, 5 |
| `FINISHED_RIVAL_PRESTIGE` | -1 |
| `SCHEME_REGARD` (this or lower schemes) | -1 |
| `SCHEME_INFLUENCE`, `SCHEME_SCRUTINY` | -1, 1 |
| `ASSESS_DIFFICULTY`, `ASSESS_GAIN` | 2, 1 |
| `COURT_DIFFICULTY`, `COURT_GAIN` | 2, 1 |
| `EVIDENCE_KIND`, `EVIDENCE_AGENDA` | 1, 2 |
| `REGARD_LOW` (this or lower), `REGARD_HIGH` (this or higher) | -1, 2 |

The second vote of a finished rival is a constant of `council-and-motions.md`, and Guarded's and Wary's dice are in the Stance table of `season-and-stances.md`.

**Test:** the constants have these values.

## Code

`RefCounted` classes in `scripts/sim/`, with no scene. Suggested files:

- `rivals.gd` holds the records and answers: who likes the player least and most, who would scheme, a change of Regard or Evidence, and what is public about each rival. That last answer is the only thing `view()` takes from it while the game goes on, so that a secret is left out in one place.
- `rival_turn.gd` does step 7. One function draws and calls two others that use no generator: one takes a rival, an arena and 4 faces, and the other takes the schemer's and the player's faces. The tests with given dice call these.
- `rival_data.gd` loads and checks the file.

The rules know rivals by id only. The interface works out no band, schemer, vote or secret itself.

## Cover of `hub/decisions.md`

| Decision | Here, or the spec that has it |
|---|---|
| Three rivals; Regard from -3 to 3 | V1, V2 |
| Ilvaren Tisk, Verath, Verum, 1, who they are | D1, D2 |
| Hesh-Karu, Saurokin, Vendex, -1, who they are | D2 |
| Casimir Drault, human of Roth, Rutilis, 0, who they are | D2 |
| A rival rolls 4 dice for everything | V1 |
| 1 Influence in a random arena of their Agenda; difficulty 2; the plan; complete at 5 | S2, S3 |
| Completed: 1 Prestige lost, a second vote, the game goes on | S3; the count in `council-and-motions.md` |
| Schemes: who, the roll, what is lost | S4 |
| Ties for lowest or highest Regard | V2; tests V2b to V2e, S4c, S4d |
| Evidence at 1 and at 2 | K1 |
| Assess a rival | A1 |
| Court a rival | A2 |
| The rules keep secrets from the interface | K2, K3, K4 |
| Rivals are data; names from one place | D1 |
| Each rival has 2 Influence in their Order | `arenas-and-influence.md` |
| Leans; Censure | `council-and-motions.md` |
| The Agendas not chosen go to the rivals | `agendas.md` |
| Each ending tells what became of the rivals | what can be read, K2; text in `play-screen.md` |

## Open questions

Each has a default, used above. None stops the work.

1. **Who wins a tie in a scheme?** Default: the rival. `hub/decisions.md` says a roll succeeds if successes reach the difficulty, and the rival is the one rolling. The simulation gave ties to the player. The difference is large: against Foresight 3 a scheme works 77% of the time and not 50%, so Scrutiny and lost Influence will be heavier than in its results.
2. **What if both sides roll no successes?** Default: that is a tie too, so the scheme works. The owner's words "a rival who rolls none is beaten automatically" are read as being about a player's roll against a rival, where the rival's successes are the difficulty.
3. **Which arena does a scheme hit when several are equally strong?** Default: the first in the order of arenas, as in the simulation.
4. **What does a scheme cost a player with no Influence anywhere?** Default: only the Scrutiny.
5. **Can a finished rival scheme?** Default: yes. The owner's rule names the rival with the lowest Regard and makes no exception, and the simulation did the same.
6. **Is a scheme that fails shown, and who was behind it?** Default: yes, both. It says nothing about an Agenda, and the player can see how well they were defended.
7. **What if a rival picks an arena where they have 10?** Default: the 1 is lost. In eight seasons this can hardly happen.
8. **Is an Agenda revealed when it is completed?** Default: yes, to everyone. The roadmap says it is hidden until "found out or finished".
9. **Does the player ever learn how far a plan has gone?** Default: not before the game is over, even with 2 Evidence. They may find Censure hard to time. Showing the plan at 2 Evidence would be the simplest change.
10. **Is what was learned forgotten when Evidence is used?** Default: no.
11. **Has Evidence a maximum?** Default: no. `council-and-motions.md` uses 2 for Censure and keeps the rest.
12. **Can a finished rival be assessed?** Default: no, since it could gain nothing. Courting them is allowed.
13. **One piece of Evidence is sometimes enough.** The player holds one of the two Agendas of a kind, so only one rival has the other. If that rival turns out to be of the player's own kind, the Agenda is certain. Default: this is left for the player to notice, and the rules do not say it. With twelve Agendas it goes away.
14. **Does a failed Court or Assess cost Regard?** Default: no. The owner names no such cost.
15. **The bands for the lines** are not the owner's. Default: low is where schemes begin, and high is where a rival votes for the player as Grand Councilor.
16. **The lines** are new, and the owner may rewrite any of them.

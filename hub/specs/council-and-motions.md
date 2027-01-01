# The Council, motions and Censure

An ordinary meeting of the Council: step 2 of a season, from the motion being
drawn to its result. The authority is `hub/decisions.md` (The Council), which
wins over this file.

Rules owned by other specs, and only named here:

| Rule | Spec |
|---|---|
| The steps of a season, the order of chance, commands, `snapshot`, `view`, the log | `season-and-stances.md` |
| When a tribunal is due, and how it is decided | `scrutiny-and-tribunals.md` |
| The Grand Councilor vote | `agendas.md` |
| Limits of Regard, gaining Evidence and what it reveals, plans, when a rival finishes | `rivals.md` |
| Influence in an arena and its limits, leading, investing | `arenas-and-influence.md` |
| Gaining, losing and paying Backgrounds; display names and tokens | `wizard-and-origins.md` (W4, W5, D1, D3) |
| Layout, and the wording of reasons, effects and log lines | `play-screen.md` |

## What the player sees and does

1. A motion is on the table, with a few lines about it and exactly what it will do if it passes.
2. Each of the six Orders is shown with how it stands: for, against or abstaining, and why. The player also sees what the count would be for each way they could vote.
3. They may pay 1 Prestige to put Censure of a rival in its place.
4. They may spend unused Influence, twice at most, to move a rival.
5. They vote for, vote against, or abstain. The votes are counted, the result is applied, and the season goes on.

Nothing in the meeting is rolled. Once the motion is drawn, the player can know the result of every choice before making it.

## Terms

- **Ordinary motion:** one of the eight in `motions.json`. Censure is not one.
- **Side:** `for`, `against` or `abstain`.
- **Lean:** a whole number for a rival. It decides their side (C4).
- **Unled Orders:** the two Orders that are neither the player's nor a rival's. With Indago they are `ars` and `aedilis`; with Ars, `indago` and `aedilis`; with Aedilis, `indago` and `ars`.
- **Finished rival:** one who has completed their Agenda.
- **Table order of rivals:** `verum`, `vendex`, `rutilis`. A rival's id is that of their Order.

## Rules

Each rule ends with its tests. Tests are headless, use the fixture unless they say otherwise, and change only what they name.

**Fixture C.** Season 2, Income done, step `council` about to begin. Order `ars`. 3 actions left, 3 unused Influence. 4 Æther, 1 Ally, 1 Apprenti (not busy), 2 Prestige, 2 Resources. Scrutiny 2. The player has 2 Influence in `ars` and none elsewhere. Each rival has 2 in their own Order and none elsewhere, plan 0, Evidence 0, Agenda unfinished. Regard: `verum` 1, `vendex` -1, `rutilis` 0. Nobody voted with the player last season. No motion has been drawn yet.

**Fixing the motion.** "C with `archive`" means: the other seven motions are marked as already drawn, and then the step begins. Only one is left, so every seed draws it. That one draw is the only chance in the meeting.

**After the vote** the game runs on into step `diplomacy`, which may draw a challenge but changes no number used here. Results are read from the state then, or from the log.

### C1. Drawing the motion

- When step 2 begins and no tribunal is due, one motion is drawn from those not yet drawn this game. It is one call to `randi_range(0, size - 1)` on the motions left, in the order of the file. The call is made even when one is left.
- A motion is used up when it is drawn. It is never drawn again, whether it passed, failed or was replaced by Censure.
- In a season with a tribunal nothing is drawn or used up, and nothing else in this file applies to that meeting except where `scrutiny-and-tribunals.md` says so.
- There are eight motions and at most eight draws, so they cannot run out.

**Tests:**

| | Do | Expect |
|---|---|---|
| C1a | C with seed 1: begin the step. On a second generator with seed 1, call `randi_range(0, 7)` | The motion is the one at that place in the file. Both generators have the same `state` |
| C1b | From C, on the Council rules alone and not through the seasons, open and finish eight meetings one after another, with Scrutiny set to 0 before each | Eight different motions. Sizes used for the draws: 8, 7, 6, 5, 4, 3, 2, 1 |
| C1c | C with `archive`, 2 Evidence on `vendex`: bring Censure of `vendex` | `archive` is among the drawn motions. No second draw was made |
| C1d | C with Scrutiny 5: begin the step | No motion drawn, the list of drawn motions is still empty, the generator's `state` is unchanged |

### C2. The order inside the step

1. The motion is drawn (C1).
2. Each rival's lean is worked out (C3).
3. Everything in C10 is shown.
4. The player may bring Censure (C8), once. The leans are then worked out again, for Censure.
5. The player may sway, up to twice (C5).
6. The player votes (C6). This ends the meeting: there is no changing it.
7. All votes are counted at once (C7).
8. If it passed, its effect is applied (C9, or C8 for Censure). If it failed, nothing happens.
9. Who voted with the player is remembered for next season (C3). The step ends.

**Censure must be brought before the first sway.** After one, it is unavailable. Parts 4 and 5 can be skipped by going straight to the vote.

The commands are `bring_censure(rival)`, `sway(rival, side)` with side `for` or `against`, and `vote(side)`. Each answers `{ok, reason}`, as in `season-and-stances.md` A2. A refused command changes nothing and draws nothing. The reasons, the first that is true:

| Order | Reason id | Command | When |
|---|---|---|---|
| 1 | `game_over`, `wrong_step` | all | as in `season-and-stances.md` |
| 2 | `unknown` | all | there is no such rival or side |
| 3 | `tribunal` | `bring_censure`, `vote` | this meeting is a tribunal |
| 4 | see C8 | `bring_censure` | |
| 5 | see C5 | `sway` | |

An ordinary vote is never unavailable.

Where choices are listed, the order is: vote `for`, `against`, `abstain`; Censure of each rival in table order; then sway each rival in table order, `for` before `against`.

**Tests:**

| | Do | Expect |
|---|---|---|
| C2a | C with `archive`: vote `for` at once | Accepted. Step `diplomacy` |
| C2b | C with `archive`, 2 Evidence on `vendex`: sway `vendex` `for`, then bring Censure of `vendex` | The second is refused with `already_swayed`. 2 Prestige, 2 Evidence, `archive` still on the table |
| C2c | C2a, then vote again | Refused with `wrong_step` |
| C2d | C with `archive`: vote `maybe`; sway `indago` `for`; sway `verum` `abstain`; Censure of `ars` | Each refused with `unknown`; nothing changed |
| C2e | C with Scrutiny 5, 2 Evidence on `vendex`, at the tribunal: bring Censure of `vendex`; vote `for` | Both refused with `tribunal` |

### C3. Leans on an ordinary motion

The starting lean is in `motions.json` and must be this table. `+` is 1, `-` is -1.

| Motion | `verum` | `vendex` | `rutilis` |
|---|---|---|---|
| `envoys` | 0 | - | + |
| `levy` | - | + | + |
| `inquiry` | 0 | + | 0 |
| `archive` | + | - | 0 |
| `roads` | - | 0 | + |
| `apprentices` | + | 0 | - |
| `vault` | + | - | 0 |
| `honour` | 0 | 0 | 0 |

**Add 1** if the player voted with that rival last season **and** the rival's Regard is 1 or more now, as this meeting begins.

**Voting with a rival** means that in the meeting of the season just before, the player and the rival both voted `for`, or both voted `against`.

- What counts is the side they took in the end, after any sway.
- It does not matter whether the motion passed.
- A vote on Censure counts in the same way.
- If either abstained it does not count, even if both did.
- Only the season just before counts, and the addition is never more than 1. It is the same for a finished rival.
- After a tribunal nobody has voted with the player. The same is true in season 1.
- The Grand Councilor vote does not count. It is not held in step 2.

The addition is always +1, towards `for`. It does not apply to Censure.

**Tests.** Leans read as the meeting opens:

| | State | Leans `verum`, `vendex`, `rutilis` |
|---|---|---|
| C3a | C with each of the eight motions in turn | The row of the table |
| C3b | C with `honour`, all three voted with the player last season | 1, 0, 0: only `verum` has Regard 1 or more |
| C3c | C3b with Regard 3, 1, 0 | 1, 1, 0 |
| C3d | C with `archive`, `verum` voted with the player | 2, -1, 0 |
| C3e | C with `levy`, `verum` voted with the player | 0, 1, 1 |
| C3f | C3d with `verum` at Regard 0 | 1, -1, 0 |

Who is remembered, read after the vote:

| | Do | Voted with the player |
|---|---|---|
| C3g | C with `archive`: vote `for` | `verum` |
| C3h | C with `archive`: vote `against` (the motion fails) | `vendex` |
| C3i | C with `archive`: `abstain` | nobody |
| C3j | C with `honour`: `abstain` | nobody, though all abstained |
| C3k | C with `archive`: sway `rutilis` `for`, vote `for` | `verum`, `rutilis` |
| C3l | C with `archive`, 2 Evidence on `vendex`: Censure of `vendex`, vote `for` | `verum`, `rutilis` |
| C3m | C3g, then a second meeting with `honour`, `verum` still at Regard 1; vote `against`. Then a third with `inquiry` | In the second, `verum` leans 1. In the third, 0 |
| C3n | C with Scrutiny 5 and `verum` having voted with the player: hold the tribunal and survive it | nobody |

### C4. From a lean to a vote

Above 0 the rival votes `for`, below 0 `against`, and at 0 they abstain. How far from 0 makes no difference to the vote, only to how much sway it takes to change it. A lean has no limit of its own.

**Test:** leans -3, -1, 0, 1 and 4 give `against`, `against`, `abstain`, `for`, `for`.

### C5. Sway

The player spends 1 unused Influence and moves one rival's lean by 1: up with `for`, down with `against`.

- At most twice in a meeting, whatever is on the table. Both may go to the same rival. Sways not used are not kept.
- It always works. There is no roll, and it changes neither Regard nor Influence in any arena.
- It is paid at once and is final. Moving a rival back is another sway, and costs another Influence.
- It lasts for this meeting only.
- It works on rivals only, never on an unled Order.
- It works on Censure too, except on its target.

It is unavailable for the first of these reasons that is true, after those in C2:

| Reason id | When |
|---|---|
| `is_target` | Censure is on the table and this rival is its target |
| `no_sways_left` | two have been used in this meeting |
| `no_influence` | the player has no unused Influence |
| `no_effect` | the rival already leans the way asked: above 0 for `for`, below 0 for `against` |

So Influence cannot be wasted on someone already convinced. A sway that moves a lean from 2 to 1 is permitted although the vote stays the same, because a second can then bring it to 0.

**Tests**, each from C:

| | Motion and change | Do | Expect |
|---|---|---|---|
| C5a | `archive` | sway `vendex` `for` | Lean -1 to 0, abstains. 2 unused Influence, 1 sway left |
| C5b | `archive` | sway `vendex` `for` twice | Lean 1, votes for. 1 unused Influence |
| C5c | `archive` | sway `vendex` `for` twice, then `rutilis` `for` | The third is refused with `no_sways_left`. 1 unused Influence |
| C5d | `archive`, 1 unused Influence | sway `vendex` `for` twice | The second is refused with `no_influence`. Lean 0 |
| C5e | `archive` | sway `verum` `for`; sway `vendex` `against` | Both refused with `no_effect`. 3 unused Influence |
| C5f | `archive`, `verum` voted with the player | sway `verum` `against` twice | Lean 2, 1, 0. After the first `verum` still votes for; after the second, abstains |
| C5g | `archive` | sway `rutilis` `for`, then `against` | Lean 0, 1, 0. 1 unused Influence, no sways left |
| C5h | `archive`, 2 Evidence on `vendex`, Censure of `vendex` brought | sway `vendex` `for` | Refused with `is_target` |
| C5i | `archive`, then a second meeting with `vault` and 3 unused Influence | use both sways on `vendex` in the first | In the second, `vendex` leans -1 and 2 sways are left |

### C6. The player's vote

The player votes `for`, `against` or `abstain`, on any motion, Censure they brought themselves included. Abstaining is always allowed. It costs nothing and nobody thinks less of them for it. The way the player votes changes no one's Regard.

**Test:** C with `honour`: `abstain`. Accepted; 0 to 0, fails. No Regard has changed.

### C7. The votes and the count

| Order | Side | Votes |
|---|---|---|
| The player's | as the player votes | 1 |
| A rival's | from their lean (C4) | 1, or 2 if that rival is finished |
| An unled Order that follows the player | the same as the player | 1 |
| An unled Order that does not | `abstain` | 1, not used |

- **An unled Order follows the player** if the player has 2 or more Influence there and more than every rival. A tie with a rival is not more. This is not the same as leading an arena, which needs 3. When the player abstains, so does an Order that follows them.
- The player's own Order always votes as the player says, even if a rival has more Influence in it.
- A finished rival casts both votes on the same side. If they abstain, neither counts. The second vote counts from the first Council after they finish.
- **The motion passes with more votes for than against.** A tie fails, 0 to 0 included. Abstentions are not counted, and there is no least number of votes.

**For other specs to use.** Counting is separate from deciding who votes how, so that the tribunal and the Grand Councilor vote can share it. Three functions, which change and draw nothing:

| Function | Gives |
|---|---|
| `follows_player(order)` | true if that unled Order follows the player, by the rule above. False for any other Order |
| `rival_votes(rival)` | 2 if the rival is finished, otherwise 1 |
| `count(ballots, needed_for = 0)` | `{votes_for, votes_against, passes}` |

A ballot is `{who, side, votes}`. `passes` is true if `votes_for > votes_against` and `votes_for >= needed_for`. A caller with another rule about who votes passes other ballots: an extra ballot for votes that belong to no Order, no ballot for one that may not vote, and `needed_for` where a least number is asked. An ordinary motion and Censure pass a ballot for each of the six Orders, and leave `needed_for` at 0. (The names are not `for` and `against`, because `for` is a reserved word in GDScript.)

**Tests:**

| | Votes for, votes against | `needed_for` | Passes |
|---|---|---|---|
| C7a | 1, 0 | 0 | yes |
| C7b | 0, 0 | 0 | no |
| C7c | 2, 2 | 0 | no |
| C7d | 3, 2 | 0 | yes |
| C7e | 3, 0 | 4 | no |
| C7f | 4, 0 | 4 | yes |
| C7g | 4, 4 | 4 | no |
| C7h | One ballot of 2 votes `for`, one of 2 votes `abstain`, two of 1 vote `against` | 0 | no: 2 to 2 |

`follows_player("aedilis")` on C, with the player's Influence there and that of `verum`, `vendex`, `rutilis`:

| | Player | Rivals | Follows |
|---|---|---|---|
| C7i | 2 | 0, 0, 0 | yes |
| C7j | 2 | 0, 1, 0 | yes |
| C7k | 2 | 0, 2, 0 | no |
| C7l | 1 | 0, 0, 0 | no |
| C7m | 3 | 2, 2, 2 | yes |
| C7n | 4 | 0, 5, 0 | no |

- C7o. On C with 10 in `verum` and in `ars`: `follows_player` is false for both.
- C7p. C with `honour`, `verum` having 5 in `ars`: vote `for`. Ars votes for; 1 to 0, passes.
- C7q. Every result on C, with no sway. Votes for come first:

| Motion | Vote `for` | Vote `against` | `abstain` |
|---|---|---|---|
| `envoys` | 2 to 1, passes | 1 to 2, fails | 1 to 1, fails |
| `levy` | 3 to 1, passes | 2 to 2, fails | 2 to 1, passes |
| `inquiry` | 2 to 0, passes | 1 to 1, fails | 1 to 0, passes |
| `archive` | 2 to 1, passes | 1 to 2, fails | 1 to 1, fails |
| `roads` | 2 to 1, passes | 1 to 2, fails | 1 to 1, fails |
| `apprentices` | 2 to 1, passes | 1 to 2, fails | 1 to 1, fails |
| `vault` | 2 to 1, passes | 1 to 2, fails | 1 to 1, fails |
| `honour` | 1 to 0, passes | 0 to 1, fails | 0 to 0, fails |

### C8. Censure

**Bringing it.** The player names one rival, the **target**, and Censure takes the place of the season's motion. At that moment they pay 1 Prestige, and then 2 Evidence on the target is used. Neither comes back, whatever the result.

- Only the 2 that Censure needs is used. Any more on the same rival is kept, and so is Evidence on the others.
- What the player has already learned from Evidence is for `rivals.md`.
- It cannot be taken back. The motion it replaced does not happen and is used up (C1).
- The same rival may be censured again in a later season, with new Evidence.

It is unavailable for the first of these reasons that is true, after those in C2:

| Reason id | When |
|---|---|
| `already_brought` | Censure is already on the table |
| `already_swayed` | the player has swayed someone in this meeting |
| `finished` | the target's Agenda is complete |
| `no_evidence` | the player has less than 2 Evidence on the target |
| `no_prestige` | the player has 0 Prestige |

**How the rivals vote.** Their lean is:

| Rival | Lean |
|---|---|
| The target | -1, and cannot be swayed |
| Another, Regard 0 or more | 1 |
| Another, Regard below 0 | -1 |

The addition in C3 does not apply. The others can be swayed as usual, so one sway makes them abstain and two turn them round. Their votes, the unled Orders, the player's vote and the count are as in C7. A target always has 1 vote, because a finished rival cannot be one.

**If it passes,** in this order:

1. The target's plan goes back 2, but not below 0.
2. The player gains 2 Prestige.
3. The player loses 2 Regard with the target, but not below -3.

**If it fails,** nothing more happens. Plan and Regard stay as they were.

How far the plan really went back is secret, like the plan itself. The player is told that it goes back by up to 2. The change is written in `secret_log`.

**Tests**, each from C with `archive` and 2 Evidence on the target:

| | Change to C | Do | Expect |
|---|---|---|---|
| C8a | `vendex` has plan 3 | Censure `vendex`, vote `for` | `verum` and `rutilis` for, `vendex` against: 3 to 1, passes. Plan 1, 3 Prestige (2, 1, 3), Regard with `vendex` -3, Evidence 0. Æther still 4: `archive` did not happen |
| C8b | `rutilis` has plan 3 | Censure `rutilis`, vote `for` | `verum` for, `vendex` and `rutilis` against: 2 to 2, fails. Plan 3, 1 Prestige, Regard 0, Evidence 0 |
| C8c | `rutilis` has plan 1 | Censure `rutilis`, sway `vendex` `for`, vote `for` | `vendex` abstains: 2 to 1, passes. Plan 0, 3 Prestige, Regard -2, 2 unused Influence |
| C8d | 3 Evidence on `vendex`, 2 on `verum` | Censure `vendex`, vote `for` | 1 Evidence on `vendex`, 2 on `verum` |
| C8e | 10 Prestige | Censure `vendex`, vote `for` | 10 Prestige: 10, 9, then 2 due and 1 gained |
| C8f | `verum` voted with the player last season, Regard 1 | Censure `vendex` | `verum` leans 1 and not 2 |
| C8g | | Censure `vendex`, vote `abstain` | 2 to 1, passes, with the effects of passing |
| C8h | | Censure `vendex`, then Censure `vendex` again | The second is refused with `already_brought`. 1 Prestige |
| C8i | 1 Evidence on `vendex` | Censure `vendex` | Refused with `no_evidence` |
| C8j | 0 Prestige | Censure `vendex` | Refused with `no_prestige`; 2 Evidence |
| C8k | `vendex` is finished | Censure `vendex` | Refused with `finished` |

### C9. What each motion does when it passes

It happens at once, after the count, however the player voted. "You" in `hub/decisions.md` is the player alone; rivals have no Backgrounds to change. Each change is made separately, in the order given, and stops at the limit of that number. What does not fit is lost.

| Motion | Effect, in order | Exactly |
|---|---|---|
| `envoys` | Everyone with Influence in Ithgar gains 1 there | The player and each rival, finished ones included, who has 1 or more in `ithgar`. The player first, then table order. Someone with 0 gains nothing. If nobody has any, nothing happens |
| `levy` | The player loses 1 Resource, then gains 1 Prestige | With 0 Resources nothing is lost, and the Prestige is still gained |
| `inquiry` | +1 Scrutiny, if the player's Scrutiny is 2 or more | At 0 or 1 nothing happens |
| `archive` | +2 Æther | Ordo Ars adds nothing |
| `roads` | Whoever has most Influence in Roth gains 1 there | The player and all three rivals are compared in `roth`. If several tie for most, each of them gains 1. If everyone has 0, nothing happens |
| `apprentices` | +1 Apprenti | They arrive free |
| `vault` | +1 Æther, then +1 Scrutiny | The Scrutiny comes even if the Æther was lost at 10 |
| `honour` | +1 Regard with the rival who likes the player most, then +1 Prestige | The highest Regard at that moment, finished rivals included. On a tie, the first in table order. If that is already 3, nothing is gained there and it does not pass to another |

- Influence gained in this way is not an investment: it is never contested, costs no unused Influence and changes no Regard.
- A rise in Scrutiny to 5 or more does nothing more this season. Whether a tribunal is due is decided next season.

**When a motion fails,** no number changes. Influence spent on sway stays spent, and the vote is still remembered (C3).

**Tests.** From C with the motion named: vote `for`. Each passes by the count in C7q. Nothing changes but what is listed.

| | Motion | Change to C | Expect |
|---|---|---|---|
| C9a | `envoys` | In `ithgar`: player 1, `verum` 0, `vendex` 3, `rutilis` 10 | 2, 0, 4, 10. `rutilis` had 1 due and 0 gained |
| C9b | `envoys` | | Nobody has any: no change |
| C9c | `levy` | | 1 Resource, 3 Prestige |
| C9d | `levy` | 0 Resources | 0 Resources, 3 Prestige |
| C9e | `inquiry` | | Scrutiny 3 |
| C9f | `inquiry` | Scrutiny 1 | Scrutiny 1 |
| C9g | `inquiry` | Scrutiny 4 | Scrutiny 5, and the season goes on to `diplomacy` |
| C9h | `archive` | | 6 Æther |
| C9i | `archive` | 9 Æther | 10 Æther; 2 due, 1 gained |
| C9j | `roads` | In `roth`: player 3, `vendex` 2 | Player 4, `vendex` 2 |
| C9k | `roads` | In `roth`: player 3, `verum` 1, `rutilis` 3 | Player 4, `verum` 1, `rutilis` 4 |
| C9l | `roads` | In `roth`: player 1, `vendex` 4 | Player 1, `vendex` 5 |
| C9m | `roads` | | Everyone has 0: no change |
| C9n | `apprentices` | | 2 Apprenti, 0 busy |
| C9o | `apprentices` | 10 Apprenti | 10 Apprenti |
| C9p | `vault` | | 5 Æther, Scrutiny 3 |
| C9q | `vault` | 10 Æther | 10 Æther, Scrutiny 3 |
| C9r | `honour` | | Regard with `verum` 2, 3 Prestige |
| C9s | `honour` | Regard -1, 2, 2 | -1, 3, 2. 3 Prestige |
| C9t | `honour` | Regard 3, 2, 2 | 3, 2, 2. 3 Prestige |
| C9u | each of the eight | vote `against` instead | Fails; no number changes |
| C9v | `levy` | `abstain` instead | Passes; 1 Resource, 3 Prestige |

### C10. What is shown before voting

The rules give the interface one dictionary, `meeting()`, made again after every command. Reading it changes nothing and draws nothing.

| Field | Contents |
|---|---|
| `motion`, `target` | the motion's id, or `censure`; the target's id, or `""` |
| `orders` | six entries, in the order `indago`, `verum`, `ars`, `vendex`, `aedilis`, `rutilis`: `{order, role, side, votes}`. `role` is `player`, `rival`, `follows` or `unled`. The side is `undecided` for `player` and `follows` |
| `leans` | for each rival: `{rival, start, voted_with, sway, lean}`. `start` is the lean from C3's table or from C8, `voted_with` is 0 or 1, `sway` is the sum of the sways, and `lean` is all three added |
| `counts` | for each of `for`, `against` and `abstain`: what `count` gives if the player votes so now |
| `effects` | what it does if it passes, as in the file (D1). For Censure, from `balance.gd` |
| `changes` | what would really change if it passed now: `{who, what, where, before, after, amount, due}`, as in the log. Empty if nothing would |
| `sways_left`, `sway_options` | for each rival and side: `{rival, side, available, reason}` |
| `censure_options` | for each rival: `{rival, available, reason}`. If available, also `price`, and the `leans` and `counts` it would have before any sway |

- All of it is public. The player always sees each lean with its parts and not only the side.
- For the plan of a target, `changes` gives `due` -2 and leaves out `before`, `after` and `amount`.
- The interface shows the motion's title and text, the effect in words, and both `effects` and `changes` where they differ: at Scrutiny 1 `inquiry` reads "+1 Scrutiny if you have 2 or more", and that nothing will change now.
- After the vote the result is shown: each Order's side and votes, the count, and what changed.

**Tests:**

| | State | Expect |
|---|---|---|
| C10a | C with `archive` | `counts`: `for` 2 to 1, passes; `against` 1 to 2; `abstain` 1 to 1. `changes`: one entry, `aether` 4 to 6. `sways_left` 2. Every Censure option unavailable with `no_evidence` |
| C10b | C10a, then sway `rutilis` `for` | `rutilis`: `start` 0, `sway` 1, `lean` 1, side `for`. `counts`: 3 to 1, 2 to 2, 2 to 1. Every Censure option unavailable with `already_swayed` |
| C10c | C with `archive`, player with 2 in `indago` | `indago` has role `follows`, `aedilis` `unled` and side `abstain`. `counts`: 3 to 1, 1 to 3, 1 to 1 |
| C10d | C with `inquiry`, Scrutiny 1 | `effects` has the rule; `changes` is empty |
| C10e | C with `archive`, 2 Evidence on `vendex`, whose plan is 3 | Its Censure option: leans 1, -1, 1; `counts`: 3 to 1, 2 to 2, 2 to 1. After bringing it, the plan's entry in `changes` has no `before`, `after` or `amount` |
| C10f | For each motion and each way to vote, on C: read `counts` and `changes`, then vote | The result and the changes are those shown |
| C10g | Read `meeting()` ten times | The state and the generator's `state` are unchanged |

### C11. State and log

`snapshot()` holds, under `council`:

| Field | Contents |
|---|---|
| `drawn` | ids of the motions drawn so far, in that order |
| `motion`, `target` | as in C10. `""` when no motion is on the table |
| `sways` | for each rival, the sum of the sways in this meeting |
| `sways_used` | 0 to 2 |
| `voted_with` | ids of the rivals who voted with the player in the last meeting, in table order |

After the vote, `motion`, `target`, `sways` and `sways_used` are cleared.

The log gets these kinds besides `change`. Each also has `season`, `step`, `who` and `why` as in `season-and-stances.md` L1:

| `kind` | When | `who` | `why` | Also has |
|---|---|---|---|---|
| `motion` | a motion is drawn; Censure is brought | `""`; `player` | `motion:<id>` | `motion`, `target` |
| `sway` | a rival is swayed | that rival | `sway:<rival>` | `before` and `after`, the lean |
| `vote` | the votes are counted | `""` | `motion:<id>` | `motion`, `target`, `ballots` (six, in the order of C10), `votes_for`, `votes_against`, `passes` |

- The Influence for a sway is a `change` with `why` `sway:<rival>`, before the `sway` entry.
- The effects of a motion have `why` `motion:<id>`. So do the price, the Evidence and the effects of Censure, with `motion:censure`. They follow the `vote` entry, except the price and the Evidence, which follow the `motion` entry for Censure.
- All of it is in the public log, apart from the change to a target's plan.

**Tests:**

| | Do | Expect |
|---|---|---|
| C11a | C with `vault`: sway `vendex` `for`, vote `for` | In order: `motion`; `change` influence 3 to 2; `sway` -1 to 0; `vote` with 2 for, 0 against, passes; `change` aether 4 to 5; `change` scrutiny 2 to 3 |
| C11b | C8a | In `log`: `motion` `archive`; `motion` `censure` with target `vendex`; prestige 2 to 1; evidence 2 to 0; `vote`; prestige 1 to 3; regard -1 to -3. In `secret_log`: plan 3 to 1, `due` -2. Nothing in `log` mentions the plan |
| C11c | C with `archive`: vote `against` | The last entry of step `council` is `vote`, with `passes` false |

## Data: `assets/data/motions.json`

### D1. The format

UTF-8 JSON, one object with two fields:

| Field | Type | Meaning |
|---|---|---|
| `motions` | array | The ordinary motions. Their order is the order for C1 |
| `censure` | object | `title` and `text` for Censure. Its rules are in C8 and its numbers in `balance.gd` |

| Motion field | Type | Meaning |
|---|---|---|
| `id` | string | As in C3 |
| `title`, `text` | string | Shown to the player. Names are tokens such as `{ithgar}`, as in `wizard-and-origins.md` D3 |
| `leans` | object | -1, 0 or 1 for each of `verum`, `vendex`, `rutilis` |
| `effects` | array | At least one, in the order applied |

An effect has `what` and `amount`, a whole number that is not 0, and for some kinds more:

| `what` | Also has | Does |
|---|---|---|
| a Background's id | | The player gains it, or loses it if the amount is negative |
| `scrutiny` | `at_least`, optional | The player's Scrutiny changes. With `at_least`, only if it is that much or more when this effect is applied |
| `influence` | `where`, an arena's id; `who`, `present` or `most` | Influence in that arena changes, for everyone who has 1 or more there, or for everyone who has the most and at least 1 |
| `regard` | `who`, always `highest` | Regard changes with the rival whose Regard is highest, the first in table order on a tie |

The words that describe an effect are made from these fields by the interface, so they cannot differ from what happens. They are not in the file. A new motion made of these effects needs only data.

### D2. The whole file for Stage 1

Every motion here is a complete example of the format. The text is new.

```json
{
  "motions": [
    {
      "id": "envoys",
      "title": "Send envoys to {ithgar}",
      "text": "{ithgar} does not admit Magi, and says so on a sign at every gate. The motion would send envoys regardless, in plain clothes, with gifts.",
      "leans": {"verum": 0, "vendex": -1, "rutilis": 1},
      "effects": [{"what": "influence", "where": "ithgar", "who": "present", "amount": 1}]
    },
    {
      "id": "levy",
      "title": "Levy the Orders",
      "text": "The roof leaks over the council table, and the treasury sends its regrets. Each Order would give something, and be thanked for it by name.",
      "leans": {"verum": -1, "vendex": 1, "rutilis": 1},
      "effects": [{"what": "resources", "amount": -1}, {"what": "prestige", "amount": 1}]
    },
    {
      "id": "inquiry",
      "title": "Inquire into forbidden works",
      "text": "Somebody has been reading what they should not. The motion would have the studies searched, beginning with anyone already being talked about.",
      "leans": {"verum": 0, "vendex": 1, "rutilis": 0},
      "effects": [{"what": "scrutiny", "amount": 1, "at_least": 2}]
    },
    {
      "id": "archive",
      "title": "Open the archive",
      "text": "The old archive has been shut so long that its keepers disagree about who has the key. The motion is to stop looking for it, and take the door off.",
      "leans": {"verum": 1, "vendex": -1, "rutilis": 0},
      "effects": [{"what": "aether", "amount": 2}]
    },
    {
      "id": "roads",
      "title": "Protect the roads of {roth}",
      "text": "The roads of {roth} are straight, well made and full of robbers. The motion would lend the merchants a few magi, in the name of whoever is best known there.",
      "leans": {"verum": -1, "vendex": 0, "rutilis": 1},
      "effects": [{"what": "influence", "where": "roth", "who": "most", "amount": 1}]
    },
    {
      "id": "apprentices",
      "title": "Raise new apprentices",
      "text": "This season's list has more children than usual who can light a candle from across a room. The motion would bring them to the {citadel}. It does not mention asking them.",
      "leans": {"verum": 1, "vendex": 0, "rutilis": -1},
      "effects": [{"what": "apprenti", "amount": 1}]
    },
    {
      "id": "vault",
      "title": "Reopen the lower vault",
      "text": "{vendex} keeps the lower vault shut, and will say only that it is better so. The motion would open one door, for one night, and have somebody take notes.",
      "leans": {"verum": 1, "vendex": -1, "rutilis": 0},
      "effects": [{"what": "aether", "amount": 1}, {"what": "scrutiny", "amount": 1}]
    },
    {
      "id": "honour",
      "title": "Honour a colleague",
      "text": "The Council owes one of its members a dinner and a speech. The motion settles the dinner. It leaves a blank for whoever will give the speech, and people are looking at you.",
      "leans": {"verum": 0, "vendex": 0, "rutilis": 0},
      "effects": [{"what": "regard", "who": "highest", "amount": 1}, {"what": "prestige", "amount": 1}]
    }
  ],
  "censure": {
    "title": "Censure a colleague",
    "text": "You lay a colleague's private work on the table, with as much of it as you can prove. They will be asked to explain it. Everyone will remember who asked."
  }
}
```

**Rules for the text,** also for later motions:

- It says what the Magi see and say, and must be true both if they are right about the world and if `hub/reference/setting-notes.md` is. It never says what gods, magic or the things in the vault are.
- It names no person. The name of a target comes from the rivals' data and is shown beside the text.
- It promises no effect that the motion does not have, and gives no numbers of the rules.

### D3. What the loader checks

`names.json` is loaded first. Every fault is reported with the file, the id and what is wrong, and the loader goes on to find the rest. If there is any fault, a new game cannot be started. The checks can be run on parsed data, without a file.

| | Check |
|---|---|
| L1 | The file exists, is valid JSON and is one object |
| L2 | Every required field is there with the right type. Strings and arrays are not empty. There are no unknown fields |
| L3 | Ids use only `a` to `z`, `0` to `9` and `_`, are unique, and none is `censure` |
| L4 | There are at least as many motions as seasons (`SEASONS`) |
| L5 | `leans` has exactly the three rivals, each -1, 0 or 1 |
| L6 | Each effect is one of the kinds in D1, with exactly the fields of that kind. `where` is an arena in `names.json`. `amount` is a whole number and not 0. `at_least` is a whole number of 1 or more |
| L7 | Every token is an id in `names.json`, and no other brace appears |

**Tests:**

| | Do | Expect |
|---|---|---|
| D3a | Load the shipped file | No faults. Equal to D2. The leans are those of C3 |
| D3b | Load faulty copies with one fault each: text that is not JSON (L1); `text` missing (L2); `leans` renamed `lean` (L2); `effects` an empty array (L2); two motions `levy` (L3); a motion `censure` (L3); seven motions (L4); `leans` without `rutilis` (L5); a lean of 2 (L5); `what` `fame` (L6); `where` `nowhere` (L6); `influence` without `who` (L6); `amount` 0 (L6); `{nowhere}` in a text (L7) | Each is refused with a message naming the fault |
| D3c | Load a copy with a lean of 2 in `levy` and `{nowhere}` in `roads` | Both are reported |
| D3d | Load a copy with a ninth motion, `test`, leans 0, 0, 0, effect `{"what": "allies", "amount": 1}`. On C with the other eight drawn: vote `for` | It is drawn and passes 1 to 0. 2 Allies. No change to the rules was needed |
| D3e | Search `scripts/sim/` for each title and text in the file | None is found |
| D3f | Show the title of `envoys` | "Send envoys to Ithgar" |
| D3g | A person reads the nine texts against the rules for the text above | No fault |

## Worked counts

Each can be run as a test: set up the state from C, do what it says, and compare. F is for, A is against, and a dash abstains. Votes for come first in the count.

| | State, changed from C | The player | Indago | Verum | Ars | Vendex | Aedilis | Rutilis | Count |
|---|---|---|---|---|---|---|---|---|---|
| W1. The simplest | `apprentices` | votes `for` | - | F 1 | F 1 (player) | - | - | A 1 | 2 to 1, passes: 2 Apprenti |
| W2. **A tie** | `levy` | votes `against` | - | A 1 | A 1 (player) | F 1 | - | F 1 | 2 to 2, fails: 2 Resources, 2 Prestige |
| W3. **One unled Order with the player, one abstaining** | Order `indago`; `vault`. Player: 2 in `indago`, 3 in `ars`, 2 in `aedilis`. `vendex` has 2 in `aedilis` | votes `against` | A 1 (player) | F 1 | A 1 (follows) | A 1 | - (tied 2 and 2) | - | 1 to 3, fails: 4 Æther, Scrutiny 2 |
| W4. **A rival with two votes** | `inquiry`; `vendex` is finished | votes `against` | - | - | A 1 (player) | F 2 | - | - | 2 to 1, passes: Scrutiny 3 |
| W5. W4 with one sway | as W4 | sways `vendex` `against`, votes `against` | - | - | A 1 (player) | - (lean 0) | - | - | 0 to 1, fails: Scrutiny 2, 2 unused Influence |
| W6. W4 with two sways | as W4 | sways `vendex` `against` twice, votes `against` | - | - | A 1 (player) | A 2 (lean -1) | - | - | 0 to 3, fails: Scrutiny 2, 1 unused Influence |
| W7. Having voted together | `envoys`; `verum` voted with the player last season, Regard 1 | votes `against` | - | F 1 (lean 0 + 1) | A 1 (player) | A 1 | - | F 1 | 2 to 2, fails |
| W8. Abstaining with a follower | `archive`; player has 3 in `indago` | abstains | - (follows) | F 1 | - (player) | A 1 | - | - | 1 to 1, fails: 4 Æther |
| W9. **Censure passes** | 2 Evidence on `vendex`, plan 3 | Censure of `vendex`, votes `for` | - | F 1 (Regard 1) | F 1 (player) | A 1 (target) | - | F 1 (Regard 0) | 3 to 1, passes: plan 1, 3 Prestige, Regard with `vendex` -3, Evidence 0 |
| W10. **Censure fails** | 2 Evidence on `verum`, plan 3; `rutilis` is finished, Regard -1; player has 2 in `aedilis` | Censure of `verum`, votes `for` | - | A 1 (target) | F 1 (player) | A 1 (Regard -1) | F 1 (follows) | A 2 (Regard -1) | 2 to 4, fails: plan 3, 1 Prestige, Regard with `verum` 1, Evidence 0 |

## Numbers in `scripts/sim/balance.gd`

The names are suggestions; the values are not. The leans and effects of the eight motions are in `motions.json`, because motions are data.

| Constant | Value |
|---|---|
| `ORDER_VOTES`, `FINISHED_RIVAL_VOTES` | 1, 2 |
| `FOLLOW_INFLUENCE` | 2 |
| `VOTED_WITH_LEAN`, `VOTED_WITH_REGARD` | 1, 1 |
| `SWAYS_PER_COUNCIL`, `SWAY_PRICE`, `SWAY_LEAN` | 2, 1, 1 |
| `CENSURE_PRICE`, `CENSURE_EVIDENCE` | 1, 2 |
| `CENSURE_REGARD_FOR` (this or higher votes for) | 0 |
| `CENSURE_PLAN_LOSS`, `CENSURE_PRESTIGE`, `CENSURE_REGARD_LOSS` | 2, 2, 2 |

**Test:** the constants have these values.

## Code

`RefCounted` classes in `scripts/sim/`, with no scene. Suggested files: `votes.gd` (`count`, and nothing about motions), `council.gd` (C1 to C11) and `motion_data.gd` (D1 to D3). The interface sends the three commands and reads `meeting()`. It works out no lean, count or effect itself.

## Cover of `hub/decisions.md`, The Council

| Decision | Here |
|---|---|
| Six Orders | C7, C10; names in `names.json`, colours in `play-screen.md` |
| One vote each; the player's; three rivals'; the other two | C7 |
| More for than against; a tie fails | C7 |
| Leans, and 1 for having voted publicly together | C3, C4 |
| Sway | C5 |
| Your own motion: 1 Prestige for Censure | C2, C8 |
| Censure: needs, votes, effects, Evidence | C8 |
| Drawn without repeats | C1 |
| `envoys`, `levy`, `inquiry`, `archive`, `roads`, `apprentices`, `vault`, `honour`: leans | C3 |
| The same eight: effects | C9 |
| From Rivals: a second vote for a completed Agenda; ties in Regard | C7; C9 |

`hub/gdd.md` says the two other Orders vote with whoever has most Influence in them. `hub/decisions.md` has them vote with the player or abstain, and that is what this spec follows. `hub/gdd.md` also counts putting yourself forward as a motion of your own; that is the Grand Councilor vote, in `agendas.md`.

## Open questions

Each has a default, used above. None stops the work.

1. **What happens to a motion replaced by Censure?** Default: it is used up and never comes back.
2. **May the player abstain?** Default: yes, at no cost. Orders that follow them abstain too.
3. **What counts as voting with a rival?** Default: both for or both against in last season's meeting, Censure included, after any sway. Abstaining together does not count.
4. **Which Regard counts for the addition to a lean?** Default: this season's, as the meeting begins.
5. **Which way does sway go?** Default: either, as the player chooses.
6. **Can Influence be spent to push a rival further the way they already lean?** Default: no, it is unavailable, since it could gain nothing.
7. **Can Censure be swayed?** Default: yes, as at any Council, but not its target, who is said to vote against.
8. **Can Censure be brought after swaying?** Default: no. It comes first, so that no sway is spent on a motion that then disappears.
9. **How much Evidence does Censure use?** Default: the 2 it needs, and any more is kept. The simulation used all of it.
10. **When is the Evidence used?** Default: with the Prestige, when Censure is brought.
11. **Who gains from `roads` on a tie?** Default: everyone who ties for most, if they have at least 1.
12. **Must the player vote for a Censure they brought?** Default: no, they vote as on any motion.
13. **The player decides most votes.** With nobody finished and no addition for last season's vote, every motion passes if the player votes for it and fails if they vote against, without a sway (C7q). Sway then matters only to a player who abstains. It matters more once a rival has a second vote or has been voted with. The numbers are the owner's and are kept. If votes should be harder to win, stronger leans are the first thing to try.

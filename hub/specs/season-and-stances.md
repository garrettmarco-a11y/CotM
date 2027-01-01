# The season, Stances, general actions and endings

The frame every other rule runs inside: the steps of a season, what a Stance
gives, the list of actions, when the game ends, the log, and the use of chance.
The authority is `hub/decisions.md` (The season, in order; Stances; Actions;
Length and endings), which wins over this file.

Rules owned by other specs, and only named here:

| Rule | Spec |
|---|---|
| Dice pools, boosts, previews, results | `dice-and-boosts.md` |
| Traits, Backgrounds and their limits, free and busy Apprenti, what an Order gives | `wizard-and-origins.md` |
| Invest, leading an arena and its benefit | `arenas-and-influence.md` |
| Motions, votes, sway, Censure | `council-and-motions.md` |
| Assess, Court, Regard, Evidence, what rivals do in step 7 | `rivals.md` |
| Further your Agenda, offering and dealing Agendas | `agendas.md` |
| Limits of Scrutiny, Backlash, when a tribunal is due and how it is decided | `scrutiny-and-tribunals.md` |
| Events, opportunities, lasting income from a challenge | `challenges.md` |
| Layout, wording of reasons and log lines, ending text | `play-screen.md` |

## What the player sees and does

1. A season opens with its Income already counted and a motion on the table. The log says where each number came from.
2. They deal with the Council, then with whoever has called.
3. They may send one Apprenti to earn something.
4. They spend their actions one at a time. Every action is listed. One that cannot be used is shown with the reason.
5. They end the season when they like, with actions left or not, and choose a Stance for the next one.
6. The rivals act, the log says what could be seen of it, and the next season opens.
7. After the eighth season, or sooner, the game ends in one of four ways.

## Terms

- **Actions left:** how many actions the player can still take this season.
- **Unused Influence:** Influence that has arrived this season and has not been invested or spent. It is separate from Influence in an arena.
- **Stance in force:** the Stance whose numbers and dice count now.
- **Next Stance:** the one chosen in step 6, not yet in force.
- **Gift:** the 1 Ally or 1 Resource that Respite gives.

## Rules: the season

Each rule ends with its test. Tests are headless. They use the fixture below unless they say otherwise, and change only what they name.

**Fixture F.** A game in season 2, about to begin Income. Order `ars`. Potence, Charisma, Foresight 3 (so Magery 3). 3 Æther, 1 Ally, 1 Apprenti (not busy), 2 Prestige, 2 Resources. Scrutiny 2. Actions left 0, unused Influence 0. The player has 2 Influence in `ars` and none elsewhere. Rivals have their starting Influence and Regard, plans at 0, no Evidence. Stance in force `wary`. No opportunities and no lasting income.

**Outcomes that use chance** are fixed as `dice-and-boosts.md` R9 says: the test tries seeds 1, 2, 3 and so on, on a fresh copy of the state each time, and keeps the first that gives the wanted outcome.

### S1. The steps and who moves them on

A season has seven steps, always in this order. The game is always at one of them.

| | Step id | What the game does | What the player may do | The next step begins when |
|---|---|---|---|---|
| 1 | `income` | S3 | nothing | Income is finished |
| 2 | `council` | If a tribunal is due, holds it. Otherwise draws a motion | as in `council-and-motions.md`, or `scrutiny-and-tribunals.md` for a tribunal | the vote is counted and its effects applied, and the player is not expelled |
| 3 | `diplomacy` | Draws one challenge. An opportunity goes on the table | An event: answer it for 1 action, or decline it for nothing. An opportunity: nothing yet | the event is fully resolved or declined, or the opportunity is on the table |
| 4 | `delegate` | nothing | Delegate one Apprenti (S4), or skip | either is done |
| 5 | `actions` | nothing | Take actions (A1), or end the actions | the player ends them, and the game is not over |
| 6 | `stance` | nothing | Choose the next Stance (S5) | it is chosen. In season 8 nothing is asked; see S5 |
| 7 | `rivals` | The rivals act, then S6 | nothing | season `n + 1` begins with Income, or the game ends |

- A step cannot be returned to, and nothing from a later step can be done early.
- Steps that need nothing from the player run by themselves. One command from the player therefore carries the game on to the next point where a choice is needed. Choosing a Stance runs step 7, the end of the season, the next Income, and the opening of the next Council.
- Whether a tribunal is due is decided when step 2 begins, so after Income has lowered Scrutiny.
- Answering an event uses one of this season's actions. At least 2 are always left at that point, because the lowest Stance gives 2 and nothing before step 3 spends any.
- The player always ends step 5 themselves, even with 0 actions left. Ending with actions left is allowed and has no penalty. What is left is lost: actions left becomes 0.
- A command that does not belong to the current step is refused (A2) and changes nothing.

**Tests:**

| | Do | Expect |
|---|---|---|
| S1a | Play one season from F, recording the step each time it changes | `income`, `council`, `diplomacy`, `delegate`, `actions`, `stance`, `rivals`, then `income` of season 3 |
| S1b | F at `delegate`: send an action, a Stance, and "end actions" | Each refused with `wrong_step`; the state is the same |
| S1c | F at `actions` with 3 left: end the actions | Accepted. Actions left 0, step `stance` |
| S1d | F at `actions` with 0 left | The step is still `actions`. Ending is accepted |
| S1e | F at `diplomacy` with an event and 3 actions: decline it | 3 actions left, step `delegate`, no dice drawn |
| S1f | The same with the event `reality_snaps_back`, answering with its approach that needs no roll | 2 actions left, 1 Resource, Scrutiny 1, step `delegate` |
| S1g | F at the end of `council`, with an opportunity next | Step `delegate`, 3 actions left, the opportunity on the table |
| S1h | F with Scrutiny 5 and `respite` in force, gift `allies`: run Income | Scrutiny 4, and step 2 is a motion and not a tribunal |

### S2. Seasons and the start of the game

- There are 8 seasons, numbered from 1.
- Season 1 uses `wary`. It has all seven steps, Income included.
- Before season 1 begins, actions left, unused Influence and lasting income are 0.

**Test:** a new game with Order `ars` starts with 3 Æther. At the first choice it is at season 1, step `council`, Stance `wary`, with 3 actions, 3 unused Influence, 4 Æther, 1 Ally, 2 Resources, Scrutiny 0.

### S3. Income

Income happens in this exact order:

1. Every busy Apprenti returns.
2. Actions left is set to the Stance's number.
3. Unused Influence is set to the Stance's number.
4. The Stance's Æther is gained.
5. Respite only: the gift is gained, 1 Ally or 1 Resource.
6. Respite only: Scrutiny falls by 1.
7. Arena benefits that arrive each season are applied, for the arenas the player leads at this moment, in the order `kem`, `roth`, `ithgar`, `alisei`. Roth's Influence is added to the number set in 3. The benefits are in `arenas-and-influence.md`.
8. Lasting income from challenges is gained (`challenges.md`).

- "The Stance" is the one in force, which is the one chosen last season.
- **Each gain or loss is applied alone and held to its limit at once.** What does not fit is lost. It is not saved for later and nothing is given instead. So at 10 Æther the player gains none, and the rest of Income goes on as usual.
- Within Income, Backgrounds only rise and Scrutiny only falls. The final numbers therefore do not depend on the order. The order decides which log entry shows the loss.
- Unused Influence has no maximum. In Stage 1 it is never above 4.
- Dice from the Koinon and the Ocelots are not income. They count whenever a roll is made while the player leads there.

**Tests**, each running Income on F:

| | Change to F | Expect |
|---|---|---|
| S3a | 3 Apprenti, 2 busy | 3 Apprenti, 0 busy |
| S3b | 10 Æther | 10 Æther. Actions 3, unused Influence 3 |
| S3c | 9 Æther, `studious` | 10 Æther; the entry says 3 was due and 1 was gained |
| S3d | 10 Resources, `respite` with gift `resources`, Scrutiny 0 | 10 Resources, 1 Ally, Scrutiny 0 |
| S3e | Leads `kem` and `alisei` with 3 in each, 9 Resources | 10 Resources. The entry for `kem` shows 1 gained, the one for `alisei` 0 |
| S3f | Leads `roth` with 3, `respite` with gift `allies` | Unused Influence 3, in two entries: 2, then 1 more |
| S3g | Leads `ithgar` with 3, `respite` with gift `allies`, Scrutiny 1 | Scrutiny 0; the entry for `ithgar` shows 0 |
| S3h | 8 Æther, lasting income of 1 Æther | 10 Æther: 8 to 9 from the Stance, 9 to 10 from the lasting income |
| S3i | Every source at once: `respite` with gift `resources`; leads `kem`, `roth`, `ithgar`, `alisei` with 3 in each; lasting income 1; 1 busy Apprenti | In log order: busy 1 to 0; actions 0 to 2; unused Influence 0 to 2; Æther 3 to 5; Resources 2 to 3; Scrutiny 2 to 1; Resources 3 to 4; unused Influence 2 to 3; Scrutiny 1 to 0; Resources 4 to 5; Æther 5 to 6 |

### S4. Delegate

In step 4 the player may choose `aether` or `resources`. They gain 1 of it, and then one free Apprenti becomes busy. It costs no action and there is no roll. It can be done once a season, and only in this step.

- Ordo Ars's extra Æther does not apply; that is for the Gather action.
- The Apprenti cannot boost a roll this season, and returns at the next Income.
- Skipping is always allowed and changes nothing.
- When an option is unavailable, the first of these reasons that is true is given:

| Reason id | When |
|---|---|
| `none_held` | the player has no Apprenti |
| `all_busy` | they have some, and none is free |
| `at_limit` | they have 10 of what would be earned |

- With no free Apprenti both options are shown as unavailable, and the step waits for the player to skip. This can happen when the Apprenti were used to boost an event in step 3.

**Tests**, each from F at `delegate`:

| | Change to F | Do | Expect |
|---|---|---|---|
| S4a | | delegate `aether` | 4 Æther, 1 Apprenti, 1 busy, actions left unchanged, step `actions` |
| S4b | | delegate `resources` | 3 Resources, 1 busy |
| S4c | 2 Apprenti, 2 busy | delegate `aether` | Refused with `all_busy`; 3 Æther, still at `delegate`. Skipping is accepted |
| S4d | 0 Apprenti | delegate `aether` | Refused with `none_held` |
| S4e | 10 Æther | delegate `aether`, then `resources` | Refused with `at_limit`; then accepted, 3 Resources |
| S4f | 3 Apprenti | delegate `aether` twice | 4 Æther, 1 busy. The second is refused with `wrong_step` |
| S4g | | skip | Nothing changed, step `actions` |

### S5. Choosing a Stance, and which is in force

- In step 6 the player picks any of the five Stances. The same one may be chosen again, without limit.
- **Respite's gift is chosen at the same time:** `allies` or `resources`. Nothing in step 7 changes either number, so waiting would tell the player nothing new. It is received in step 5 of the next Income. A gift already at 10 may still be chosen, and is lost.
- Respite without a gift, or another Stance with one, is refused with `unknown`.
- Each Stance is shown with all its numbers before it is chosen. The choice is final.
- **The Stance in force does not change until the season has ended.** All through step 7 it is still this season's Stance. A player in Guarded has its 2 dice against a scheme at the end of this season, whatever they have just chosen for the next. A player who has just chosen Guarded does not have them yet.
- In season 8 there is no next season, so step 6 asks nothing. Ending the actions goes straight on through step 7 to the ending.

**Tests:**

| | Do | Expect |
|---|---|---|
| S5a | F in `guarded` at `stance`, Hesh-Karu at Regard -1: choose `aggressive`. Read the scheme's result | The player rolled 5 dice: Foresight 3, `stance:guarded` 2. Season 3 then has `aggressive` and 4 actions |
| S5b | The same in `aggressive`, choosing `guarded` | The player rolled 3 dice. Season 3 has `guarded` |
| S5c | F in `wary` at `stance`: choose `wary` | Accepted |
| S5d | F at `stance`: choose `respite` with no gift; `wary` with gift `allies`; `calm` | Each refused with `unknown`; still at `stance` |
| S5e | Season 8 at `actions`, all plans at 0: end the actions | The game is over, and no Stance was asked for |

### S6. The end of a season

After the rivals have finished acting in step 7, in this order:

1. Unused Influence becomes 0. Influence in arenas is untouched.
2. Opportunities whose third season this was leave the table (`challenges.md`).
3. In season 8 the game ends (E1). Otherwise the season number rises by 1, the next Stance comes into force, the limits of once a season are cleared, and Income begins.

Unused Influence is not lost earlier. It can be spent in steps 2, 3 and 5.

**Tests:**

| | Do | Expect |
|---|---|---|
| S6a | F at `stance` with 2 unused Influence: choose `wary` | The log has unused Influence 2 to 0 in season 2, step `rivals`, after every entry for the rivals. Then 0 to 3 in season 3 |
| S6b | F at `actions` with 3 unused Influence: end the actions | Still 3 at step `stance` |
| S6c | F at `stance` with 0 unused Influence: choose `wary` | No entry for losing Influence |

## Rules: Stances

### T1. The table

| Stance | Actions | Influence | Æther | Gift | Scrutiny | Dice |
|---|---|---|---|---|---|---|
| `respite` | 2 | 2 | 2 | 1 Ally or Resource | -1 | none |
| `studious` | 3 | 2 | 3 | | | Magery +1, Charisma -1 |
| `guarded` | 3 | 3 | 1 | | | against rivals' schemes +2, Potence -1, Magery -1 |
| `wary` | 3 | 3 | 1 | | | Assess +2 |
| `aggressive` | 4 | 2 | 1 | | | Potence +1, Charisma -1 |

- The dice apply to **every** roll the player makes with that trait while the Stance is in force: actions, challenges, contested investments and Agendas.
- Guarded's +2 applies only to the player's Foresight dice when a rival schemes against them. Wary's +2 applies only to the Assess action. Neither applies to other Foresight rolls.
- They change the roll and never the trait. Guarded's -1 on Potence does not lower Magery.
- They are passed to `dice-and-boosts.md` as modifiers with the source `stance:<id>`. For every player roll the modifiers are given in this order: Order, Stance, arena.
- The numbers are in `balance.gd`, so that no rule names a Stance in order to find its dice.

**Tests.** Income on F with each Stance in force:

| | Stance | Actions | Unused Influence | Æther | Allies | Resources | Scrutiny |
|---|---|---|---|---|---|---|---|
| T1a | `respite`, gift `allies` | 2 | 2 | 5 | 2 | 2 | 1 |
| T1b | `respite`, gift `resources` | 2 | 2 | 5 | 1 | 3 | 1 |
| T1c | `studious` | 3 | 2 | 6 | 1 | 2 | 2 |
| T1d | `guarded` | 3 | 3 | 4 | 1 | 2 | 2 |
| T1e | `wary` | 3 | 3 | 4 | 1 | 2 | 2 |
| T1f | `aggressive` | 4 | 2 | 4 | 1 | 2 | 2 |

Dice before boosts on F, where every trait is 3 and `ars` adds none:

| | Stance | Potence | Charisma | Foresight | Magery | Assess | Against a scheme |
|---|---|---|---|---|---|---|---|
| T1g | `respite` | 3 | 3 | 3 | 3 | 3 | 3 |
| T1h | `studious` | 3 | 2 | 3 | 4 | 3 | 3 |
| T1i | `guarded` | 2 | 3 | 3 | 2 | 3 | 5 |
| T1j | `wary` | 3 | 3 | 3 | 3 | 5 | 3 |
| T1k | `aggressive` | 4 | 2 | 3 | 3 | 3 | 3 |

## Rules: actions

### A1. The list

Every action costs 1 action. They are listed in this order.

| Action | Id | Choices | Once a season | Defined in |
|---|---|---|---|---|
| Invest | `invest` | arena, amount | no | `arenas-and-influence.md` |
| Take an opportunity | `take_opportunity` | opportunity, approach | no | `challenges.md` |
| Further your Agenda | `further_agenda` | as its spec says | **yes** | `agendas.md` |
| Assess a rival | `assess` | rival | no | `rivals.md` |
| Court a rival | `court` | rival | no | `rivals.md` |
| Gather Æther or Resources | `gather` | `aether`, `resources` | no | A3 |
| Gather Allies | `gather_allies` | none | no | A4 |
| Do a public service | `public_service` | `charisma`, `foresight` | no | A5 |
| Lie low | `lie_low` | none | no | A6 |

An action goes in this order:

1. It is checked (A2). If refused, nothing is spent and nothing is drawn.
2. Actions left falls by 1. For an action limited to once a season, that use is now spent.
3. The rest follows `dice-and-boosts.md` R6: price, boosts, dice, Backlash, then success or failure.

The action is spent whether or not a roll succeeds. An action without a roll always works. An action may be repeated as often as actions are left, apart from Further your Agenda.

**Tests:**

| | Do | Expect |
|---|---|---|
| A1a | F at `actions` with 3 left: gather `resources` three times | 8 Resources, 0 actions left |
| A1b | F at `actions`: `gather_allies`, outcome failure, no boosts | 1 Ally, 1 action fewer, nothing else changed |
| A1c | F with an Agenda ready to advance: further it, then again | The second is refused with `already_done`, also when the first failed. Next season it is available again |
| A1d | Ask for the list on F | Nine actions, in the order above |

### A2. Unavailable actions

The list can be read at any time. Reading it changes nothing and draws nothing. Each action has one entry for each choice, with:

| Field | Contents |
|---|---|
| `id`, `choice` | the action, and what was chosen, or `""` |
| `available` | true or false |
| `reason` | `""`, or the id of why not |
| `preview` | for a roll, the preview from `dice-and-boosts.md` R8 |
| `gives`, `after` | without a roll: what the rule gives, and the numbers it would leave, both as dictionaries by id. At 9 Æther, gathering gives `{"aether": 2}` and leaves `{"aether": 10}` |

The reason is the first of these that is true:

| Order | Reason id | When |
|---|---|---|
| 1 | `game_over` | the game has ended |
| 2 | `wrong_step` | the game is not at step `actions` |
| 3 | `unknown` | the action or choice does not exist |
| 4 | `no_actions` | 0 actions are left |
| 5 | `already_done` | it is limited to once a season and has been done |
| 6 | any id from the action's own spec | as that spec says |
| 7 | `at_limit` | `gather`, `gather_allies`, `public_service`: what it gives is already at 10 |
| 8 | `no_scrutiny` | `lie_low`: Scrutiny is 0 |

- An action in A3 to A6 that could gain nothing is unavailable, so that an action is not wasted by mistake. One that would gain only part is available.
- A command for an unavailable action is refused with the same reason. With an impossible number of boosts it is refused with `bad_boosts`, after all the reasons above.
- Every command answers `{ok, reason}`. `reason` is `""` when `ok` is true. Commands of steps 4 and 6 use reasons 1 to 3 in the same way, then their own.
- The ids are for the rules. The sentence the player reads is in `play-screen.md`. An unavailable action stays in the list and is never hidden.

**Tests:**

| | Change to F at `actions` | Do | Expect |
|---|---|---|---|
| A2a | 0 actions left | read the list | Every entry unavailable with `no_actions` |
| A2b | 0 actions left, 10 Æther | gather `aether` | Refused with `no_actions`, not `at_limit` |
| A2c | | gather `prestige`; then the action `dance` | Both refused with `unknown` |
| A2d | 1 Ally | `gather_allies` with 2 boosts | Refused with `bad_boosts`; 1 Ally, actions left and the generator's `state` unchanged |
| A2e | at step `stance` instead | read the list | Every entry unavailable with `wrong_step` |
| A2f | the game is over | read the list, and gather `aether` | `game_over` each time |

### A3. Gather Æther or Resources

No roll. The player chooses one and gains 2 of it. With Ordo Ars, `aether` gives 1 more, as `wizard-and-origins.md` says. What passes 10 is lost.

**Tests**, from F at `actions`:

| | Change to F | Do | Expect |
|---|---|---|---|
| A3a | Order `indago` | gather `aether` | 5 Æther |
| A3b | | gather `aether` | 6 Æther (Ordo Ars) |
| A3c | | gather `resources` | 4 Resources |
| A3d | 9 Resources | gather `resources` | 10 Resources; the log says 2 was due and 1 gained |
| A3e | 10 Æther | gather `aether` | Refused with `at_limit`; `resources` is still available |

### A4. Gather Allies

Roll Charisma, difficulty 1. Success: gain 2 Allies. Failure: nothing more.

It can be boosted with Allies as any Charisma roll can. Boosts are paid first, so 1 Ally with 1 boost goes to 0, and then to 2 on a success.

**Tests**, from F at `actions`:

| | Change to F | Do | Expect |
|---|---|---|---|
| A4a | | read the preview | 3 dice, difficulty 1, 1 boost available. Chances 7/8 and 15/16, shown as 88% and 94%. `on_success` `{"allies": 2}`, `on_failure` and `price` empty |
| A4b | | do it, no boosts, success | 3 Allies |
| A4c | | do it, 1 boost, success | 2 Allies |
| A4d | | do it, 1 boost, failure | 0 Allies |
| A4e | `aggressive` | read the preview | 2 dice, chance 3/4 with no boosts |
| A4f | 9 Allies | do it, no boosts, success | 10 Allies; the log says 2 was due and 1 gained |
| A4g | 10 Allies | do it | Refused with `at_limit` |

### A5. Do a public service

The player chooses Charisma or Foresight, and rolls it against difficulty 2. Success: gain 1 Prestige. Failure: nothing more. Both choices are shown with their chances.

**Tests**, from F at `actions`:

| | Change to F | Do | Expect |
|---|---|---|---|
| A5a | `studious` | read both previews | Charisma 2 dice, 1/4. Foresight 3 dice, 1/2 |
| A5b | | `foresight`, 1 boost, success | 3 Prestige, 1 Apprenti, 1 busy |
| A5c | | `charisma`, no boosts, failure | 2 Prestige, 1 action fewer |
| A5d | `wary` | read the `foresight` preview | 3 dice: Wary's dice are only for Assess |
| A5e | 10 Prestige | read both entries | Both unavailable with `at_limit` |

### A6. Lie low

No roll. Scrutiny falls by 2, but not below 0.

**Tests**, from F at `actions`:

| | Scrutiny before | Expect |
|---|---|---|
| A6a | 6 | 4 |
| A6b | 2 | 0 |
| A6c | 1 | 0; the log says 2 was due and 1 removed |
| A6d | 0 | Refused with `no_scrutiny` |

## Rules: endings

### E1. The four endings

| Ending id | When it is checked | It applies if |
|---|---|---|
| `expelled` | Step 2, at the moment a tribunal's votes are counted | The tribunal expels the player |
| `agenda_completed` | Step 5, at the moment the culmination of the player's Agenda is decided | It succeeds |
| `time_up_rival` | The end of season 8, after all of S6.1 and S6.2 | At least one rival has completed their Agenda, in any season |
| `time_up_seated` | The same moment | No rival has |

**The first ending reached is the ending.** Two can never be reached at the same moment, because each is checked at its own point. So:

- A rival who finishes in step 7 of season 8 counts: `time_up_rival`. The loss of 1 Prestige and everything else in step 7 happens first.
- A player who completes their Agenda in season 8 gets `agenda_completed`. The rivals do not act again, so a rival who was about to finish does not.
- A player who completes their Agenda after a rival has completed theirs still gets `agenda_completed`.
- A player expelled in season 8 gets `expelled`, whether or not a rival has finished.
- A culmination that succeeds with Backlash gets `agenda_completed`, however high Scrutiny goes. The Backlash is applied and logged first.
- Scrutiny of 5 or more after season 8 does nothing. There is no Council left to act on it.
- A rival finishing before the end of season 8 ends nothing. The game goes on.

**Tests.** "Canto ready" means: the player's Agenda is Canto Magica, all 4 steps done, 2 Influence in `indago` and in `aedilis`, 9 Æther, step `actions`.

| | State | Do | Ending |
|---|---|---|---|
| E1a | Season 5, Canto ready | further it, 3 boosts, success | `agenda_completed`, season 5, step `actions` |
| E1b | Season 8 at `actions`, all plans at 0 | end the actions | `time_up_seated`, season 8, step `rivals` |
| E1c | Season 8 at `actions`, first rival's plan at 4, the others at 0 | end the actions, with that rival's roll a success | `time_up_rival`. Prestige 1 lower than before |
| E1d | The same, with that rival's roll a failure | end the actions | `time_up_seated` |
| E1e | Season 8 at `actions`, one rival finished in season 5, the other plans at 0 | end the actions | `time_up_rival` |
| E1f | F with Scrutiny 5 and every Regard -1 | run Income, and let the tribunal vote with no sway | `expelled`, season 2, step `council` |
| E1g | As E1f in season 8, with one rival finished | the same | `expelled` |
| E1h | Season 8, Canto ready, first rival's plan at 4 | further it, 3 boosts, success | `agenda_completed`. That plan is still 4 |
| E1i | Season 8, Canto ready, one rival finished | the same | `agenda_completed` |
| E1j | Season 8 at `actions`, Scrutiny 6, all plans at 0 | end the actions | `time_up_seated`, and no tribunal in the log |
| E1k | Season 5 at `stance`, first rival's plan at 4 | choose `wary`, with that rival's roll a success | No ending; season 6 begins |

### E2. Stopping in the middle of a season

When an ending is reached, the game stops there.

- The change that caused it is finished and logged, and then one log entry gives the ending. Nothing else happens: no later step, no rival acts, no Income.
- Numbers stay as they are. Actions left and unused Influence are not cleared.
- The state keeps `ending`, and the season and step it was reached in.
- Every later command is refused with `game_over`, changes nothing and draws nothing.
- Everything secret may now be read (L2), so the ending can tell what became of each of the three rivals: their Agenda, whether it was completed, and how far their plan had gone. The text is in `play-screen.md`.

**Tests:**

| | Do | Expect |
|---|---|---|
| E2a | E1a with 3 actions left and 2 unused Influence | 2 actions left, 2 unused Influence, season 5. Every rival's Influence and plan as before. The last log entry is the ending |
| E2b | E1f | After Income: 3 actions left, 3 unused Influence, 4 Æther. No challenge drawn |
| E2c | After each of E1a, E1b and E1f, send one command from every step | Each refused with `game_over`; the state is the same, the generator's `state` included |

## Rules: chance, state and log

### R1. One generator, one order

All randomness comes from one `RandomNumberGenerator`, passed in when the game is made. Its seed is set by whoever made it, before that. The rules never make another, never set a seed, and never use the global functions. That rules out `randi()`, `Array.shuffle()` and `Array.pick_random()`, which use the global generator.

Draws happen at these points, in this order, and nowhere else:

| When | What is drawn | Spec |
|---|---|---|
| New game, after the wizard is finished | The two Agendas offered | `agendas.md` |
| When the player has picked one | Which rival gets which of the other three | `agendas.md` |
| Step 2 begins, no tribunal due | The season's motion, from those not yet drawn | `council-and-motions.md` |
| Step 3 begins | The season's challenge, from those not yet drawn | `challenges.md` |
| Steps 3 and 5, when the player commits | That roll's dice, the roller's first and then the opponent's | `dice-and-boosts.md` |
| Step 7, for each unfinished rival in the order `verum`, `vendex`, `rutilis` | The arena it invests in, then its dice for its plan | `rivals.md` |
| Step 7, after all three | If there is a scheme, the rival's dice, then the player's | `rivals.md` |

- Picking one thing from a list is one call to `randi_range(0, size - 1)` on what is left of the list, kept in the order of its data file or table.
- Motions and challenges are drawn when they are needed, and not shuffled at the start. In a season with a tribunal no motion is drawn.
- Previews, lists, reading the state and refused commands draw nothing.

**Tests:**

| | Do | Expect |
|---|---|---|
| R1a | From F at `actions`, note the generator's `state`. Read the list and every preview, send a refused command, gather `aether`, and end the actions | `state` unchanged |
| R1b | Season 8 at `actions`, plans at 0, no Regard below 0, seed 1: end the actions. Repeat by hand on a second generator with seed 1: for each rival, one pick from its arenas and 4 dice | The same arenas and the same plans, and the same `state` at the end |
| R1c | Search `scripts/sim/` for `randi()`, `randf()`, `randomize`, `.shuffle(`, `.pick_random(` and `RandomNumberGenerator.new` | None found |

### R2. The same seed and choices give the same state

`snapshot()` returns the whole state as a dictionary of plain values: numbers, strings, booleans, arrays and dictionaries. It is a copy, so changing it does not change the game. It holds everything that can affect what happens later, and the logs.

| Field | Contents |
|---|---|
| `season`, `step` | 1 to 8, and a step id. 0 and `setup` before that |
| `stance`, `next_stance`, `next_gift` | ids. The last two are `""` until chosen and again once the next season begins |
| `gift` | the gift of the Stance in force, or `""` |
| `actions_left`, `influence` | actions left, and unused Influence |
| `done_this_season` | ids of the once-a-season actions already done |
| `ending`, `ending_season`, `ending_step` | `""`, 0 and `""` while the game goes on |
| `rng_state` | the generator's `state` |
| `log`, `secret_log` | L1 and L2 |
| `wizard`, `arenas`, `council`, `rivals`, `agenda`, `scrutiny`, `challenges` | one each, with the contents given by its own spec. They include busy Apprenti, the motions and challenges already drawn, opportunities with the seasons they have left, lasting income, and tribunals survived |

- Lists are in a fixed order, and nothing in them depends on the clock, memory addresses or the computer.
- `snapshot()` contains secrets. It is for tests. The interface reads through `view()` instead (L2).
- Two games are the same if `snapshot() == snapshot()`.

**Tests:**

| | Do | Expect |
|---|---|---|
| R2a | Twice, with seed 12345: make a wizard (`urchin`; `unguarded`, `haggle`, `examiners`; `indago`), take the first Agenda offered, and play to the end. At each choice take the first available option in the order listed, with 0 boosts; in step 5, until no action is available, then end; Stances in the order of T1, one after another and then from the top again, with gift `allies` for Respite. Compare snapshots after every command | Equal every time |
| R2b | Keep the commands of R2a in a list and send them to a third game with seed 12345 | Every one is accepted, and the final snapshot is equal |
| R2c | Play the first season of R2a with seed 12346 | `rng_state` differs from that of R2a |
| R2d | Change a number in a snapshot | The game is unchanged |

### L1. The log

**Every change to a number is recorded**, in the order the changes happen, in the same moment as the change. This covers actions left, unused Influence, Backgrounds, busy Apprenti, traits, Scrutiny, Influence in an arena, Regard, Evidence, plans, Agenda steps and lasting income. Numbers that are worked out from others, such as Magery and free Apprenti, are not recorded, nor are the season number and the generator's state.

An entry for a change has these fields:

| Field | Contents |
|---|---|
| `kind` | `change` |
| `season`, `step` | when. Before season 1 begins they are 0 and `setup` |
| `who` | whose number it is: `player`, or a rival's id |
| `what` | `actions`, `influence`, a Background's or trait's id, `busy`, `scrutiny`, `regard`, `evidence`, `plan`, `agenda_steps` or `aether_income` |
| `where` | for Influence in an arena, the arena's id. `""` for unused Influence and everything else |
| `before`, `after` | the number before and after |
| `amount` | `after - before` |
| `due` | what the rule asked for, before any limit |
| `why` | the id of the cause |

- **How much:** `amount` and `due` differ when a limit was met. An entry is written even if `amount` is 0, as long as `due` is not. If `due` is 0 there is no entry.
- When a rule sets a number, as Income sets actions, `due` is the same as `amount`.
- Starting values have no entries. What is added to them while the wizard is made does: each trait raised (`origin:<choice id>`), and Aedilis's Apprenti.
- **Why:** `<group>:<id>`, such as `stance:respite`, `arena:kem`, `motion:archive`, `challenge:sealed_granary`, `action:gather`, `boost:gather_allies`, `order:aedilis`, `rival:vendex`. Causes that stand alone are `delegate`, `apprenti_return`, `backlash`, `tribunal`, `actions_ended` and `season_end`. Each spec names its own causes in this form.
- Two causes make two entries. Ars's extra Æther is part of the Gather action's amount and has no entry of its own.

Things that are not a change to a number have entries too. They have `kind`, `season`, `step`, `who` and `why` as above, and:

| `kind` | When | Also has |
|---|---|---|
| `roll` | dice were rolled | `result`, as in `dice-and-boosts.md` R10 |
| `stance` | a season begins, before its Income | `stance` |
| `ending` | the game ends; always the last entry | `ending` |

Other specs may add kinds, such as a vote.

For an action with a roll the order is: actions left, price, boosts, the roll, Backlash, then its effects.

Entries hold ids and numbers and never sentences or display names. Entries are never changed or removed.

**Tests:**

| | Do | Expect |
|---|---|---|
| L1a | A new game with Order `ars`, up to the first choice of season 1 | Three entries for traits in season 0. Then, in season 1: `stance` `wary`; actions 0 to 3; influence 0 to 3; aether 3 to 4. The last three have `why` `stance:wary` |
| L1b | F at `actions` with 3 left and 9 Æther: gather `aether` | Two entries. `actions` 3 to 2, `amount` -1, `due` -1. `aether` 9 to 10, `amount` 1, `due` 3. Both `why` `action:gather` |
| L1c | F at `actions` with 3 left: `gather_allies`, 1 boost, success | In order: `actions` 3 to 2, `why` `action:gather_allies`; `allies` 1 to 0, `why` `boost:gather_allies`; a `roll`; `allies` 0 to 2, `why` `action:gather_allies` |
| L1d | F at `delegate`: delegate `resources` | `resources` 2 to 3, then `busy` 0 to 1, both `why` `delegate` |
| L1e | Play R2a. For each number listed above, start from its value at the beginning and follow its entries in both logs | Each `before` is the last `after`, each `amount` is `after - before`, and the last `after` is the number in the final snapshot |
| L1f | F at `actions` with 2 left: end the actions | `actions` 2 to 0, `why` `actions_ended` |

### L2. Secrets

Something is secret if the spec that owns it says so. In Stage 1 that is at least each rival's Agenda until it is known, and how far their plan has gone.

- A change or roll that is secret is written to `secret_log` and **not** to `log`. The fields are the same.
- If a change is public but its cause is secret, it goes in `log` with a `why` that gives only what the player may know. A rival's investment says `rival:verum`, and not which Agenda it serves.
- The public log gives no sign that something was left out: no blank entry, and no numbering with gaps.
- When a secret becomes known, old entries do not move. The spec that owns the secret adds a public entry saying what was learned.
- `view()` is the only way the interface reads the state. It is the snapshot without `secret_log`, `rng_state`, and anything another spec marks as secret. When the game is over it also gives `secret_log` and the secrets.

**Tests:**

| | Do | Expect |
|---|---|---|
| L2a | Play R2a. After every command, take `view()` and look at everything in it about rivals, and at log entries with a rival's id in `who` or `why` | No Agenda id of a rival whose Agenda is neither known nor completed, as long as the game is not over |
| L2b | F at `stance`: choose `wary`, with the first rival's roll a success | `secret_log` has that rival's `plan` 0 to 1 and the roll. `log` has neither. `log` has its Influence in an arena going up by 1, with `why` `rival:verum` |
| L2c | F: read `view()` | No `secret_log` and no `rng_state` |
| L2d | After E1b: read `view()` | It has `secret_log`, and the Agenda and plan of all three rivals |

## Worked example

One season from start to end. Rules of other specs are used as `hub/decisions.md` gives them. Dice are given, not drawn.

**The position.** Season 4, Guarded in force. Order Ars; Potence 2, Charisma 4, Foresight 3, so Magery 3. The player's Agenda is Imperium, with no step done. The device from `device_of_ars` gives 1 Æther every season. No opportunities are on the table. Last season the player did not vote with Ilvaren. Rivals: Ilvaren (`verum`) has Canto Magica, Hesh-Karu (`vendex`) has Grand Councilor, Casimir (`rutilis`) has Forbidden Arts.

Each column gives the numbers after that step, which are also the numbers before the next. **Bold** is a change.

| | Before | 1 Income | 2 Council | 3 Diplomacy | 4 Delegate | 5 Actions | 6 Stance | 7 Rivals, end |
|---|---|---|---|---|---|---|---|---|
| Actions left | 0 | **3** | 3 | **2** | 2 | **0** | 0 | 0 |
| Unused Influence | 0 | **3** | 3 | 3 | 3 | **1** | 1 | **0** |
| Æther | 9 | **10** | 10 | **8** | 8 | 8 | 8 | 8 |
| Allies | 2 | 2 | 2 | 2 | 2 | **4** | 4 | 4 |
| Apprenti | 2 | 2 | **3** | 3 | 3 | 3 | 3 | 3 |
| of them busy | 1 | **0** | 0 | 0 | **1** | 1 | 1 | 1 |
| Prestige | 3 | 3 | 3 | **4** | 4 | 4 | 4 | 4 |
| Resources | 1 | **2** | 2 | 2 | **3** | 3 | 3 | 3 |
| Scrutiny | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 |
| Player in Ars | 4 | 4 | 4 | 4 | 4 | 4 | 4 | 4 |
| Player in Kem | 3 | 3 | 3 | **5** | 5 | 5 | 5 | 5 |
| Player in Roth | 0 | 0 | 0 | 0 | 0 | **2** | 2 | 2 |
| Ilvaren: Verum, Indago, Ars | 2, 2, 1 | 2, 2, 1 | 2, 2, 1 | 2, 2, 1 | 2, 2, 1 | 2, 2, 1 | 2, 2, 1 | 2, **3**, 1 |
| Hesh-Karu: Vendex, Aedilis, Koinon | 2, 2, 1 | 2, 2, 1 | 2, 2, 1 | 2, 2, 1 | 2, 2, 1 | 2, 2, 1 | 2, 2, 1 | 2, 2, **2** |
| Casimir: Rutilis, Vendex, Ocelots | 2, 1, 2 | 2, 1, 2 | 2, 1, 2 | 2, 1, 2 | 2, 1, 2 | 2, 1, 2 | 2, 1, 2 | 2, 1, **3** |
| Regard: Ilvaren, Hesh-Karu, Casimir | 1, -1, 0 | 1, -1, 0 | 1, -1, 0 | 1, -1, 0 | 1, -1, 0 | 1, -1, 0 | 1, -1, 0 | 1, -1, 0 |
| Plans (secret), same order | 2, 1, 2 | 2, 1, 2 | 2, 1, 2 | 2, 1, 2 | 2, 1, 2 | 2, 1, 2 | 2, 1, 2 | **3**, 1, **3** |
| Stance in force | guarded | guarded | guarded | guarded | guarded | guarded | guarded | guarded |
| Next Stance | | | | | | | **respite** | respite |

Influence not listed is 0. These stay the same throughout: the traits, Evidence 0 on every rival, 0 Agenda steps, lasting income 1.

1. **Income.** The busy Apprenti returns. Guarded gives 3 actions, 3 Influence and 1 Æther (9 to 10). The player leads Kem with 3: 1 Resource (1 to 2). The device gives 1 Æther, but there are already 10: the entry has `due` 1 and `amount` 0.
2. **Council.** Scrutiny is 2, so there is a motion: Raise new apprentices. The player votes for, and so does Verum. Vendex abstains at 0, and Rutilis votes against. Indago and Aedilis abstain, because the player has no Influence there. 2 to 1, it passes: 1 Apprenti.
3. **Diplomacy.** The event is The Sealed Granary. The player answers for 1 action and chooses Magery, difficulty 2, price 1 Æther. Magery 3, Guarded -1, 1 boost: 3 dice, 50%. Price and boost take 2 Æther (10 to 8). `[5, 2, 4]` is 2 successes and no Backlash: 1 Prestige, and 2 Influence in Kem.
4. **Delegate.** One of 3 free Apprenti earns 1 Resource and is busy.
5. **Actions.** Gather Allies: Charisma 4, no boosts, difficulty 1, 94%. `[1, 3, 6, 2]` is 1 success: 2 Allies. Then Invest: 2 Influence into Roth, where no rival has any, so there is no contest. Unused Influence goes from 3 to 1. The player ends the actions.
6. **Stance.** Respite, with a Resource as the gift. Guarded is still in force.
7. **Rivals.** Ilvaren puts 1 in Indago and rolls `[4, 5, 1, 2]`: 2 successes, plan 2 to 3. Hesh-Karu puts 1 in the Koinon and rolls `[3, 6, 2, 1]`: 1 success, no progress. Casimir puts 1 with the Ocelots and rolls `[4, 4, 6, 1]`: plan 2 to 3. Hesh-Karu has the lowest Regard, -1, and schemes: `[5, 4, 2, 1]`, 2 successes. The player defends with Foresight 3 and Guarded 2: `[4, 6, 3, 1, 5]`, 3 successes. The scheme fails. Had Respite already been in force, the player would have had only the first three dice and 2 successes, and the scheme would have worked. **End:** the 1 unused Influence is lost.

**The next Income**, season 5, with Respite in force:

| | Before | After | Why |
|---|---|---|---|
| Busy Apprenti | 1 | 0 | they return |
| Actions left | 0 | 2 | Respite |
| Unused Influence | 0 | 2 | Respite |
| Æther | 8 | 10 | Respite |
| Resources | 3 | 4 | Respite's gift |
| Scrutiny | 2 | 1 | Respite |
| Resources | 4 | 5 | Kem |
| Æther | 10 | 10 | the device; 1 due, 0 gained |

**Test:** set up the position, and send the choices above. Before each command that draws, find a seed that gives the outcomes named: which motion, which challenge, success or failure of each roll, each rival's arena, and the scheme failing. The numbers after each step are those of the table, and the next Income's entries are those above in that order. The faces themselves need not match.

## Numbers in `scripts/sim/balance.gd`

The names are suggestions; the values are not.

| Constant | Value |
|---|---|
| `SEASONS` | 8 |
| `FIRST_STANCE` | `wary` |
| `STANCES` | the table in T1, by Stance id |
| `DELEGATE_GAIN` | 1 |
| `ACTION_COST`, `EVENT_ACTION_COST` | 1, 1 |
| `GATHER_GAIN` | 2 |
| `GATHER_ALLIES_DIFFICULTY`, `GATHER_ALLIES_GAIN` | 1, 2 |
| `PUBLIC_SERVICE_DIFFICULTY`, `PUBLIC_SERVICE_GAIN` | 2, 1 |
| `LIE_LOW_SCRUTINY` | 2 |

The maximum of 10 is `BACKGROUND_MAX` in `wizard-and-origins.md`. Limits of Scrutiny are in `scrutiny-and-tribunals.md`.

**Test:** the constants have these values.

## Code

The rules are `RefCounted` classes in `scripts/sim/` and need no scene. Suggested files: `season.gd` (the steps, commands, endings, `snapshot` and `view`), `actions.gd` (the list and A3 to A6) and `game_log.gd`. The interface sends commands and reads `view()` and the list of actions. It does not work out a number, a reason or the next step itself.

## Cover of `hub/decisions.md`

| Decision | Here, or the spec that has it |
|---|---|
| Season step 1, Income | S3; benefits in `arenas-and-influence.md` |
| Step 2, Council | place in the order S1; `council-and-motions.md`, `scrutiny-and-tribunals.md` |
| Step 3, Diplomacy | place and cost in actions S1; `challenges.md` |
| Step 4, Delegate | S4 |
| Step 5, Actions | S1, A1, A2 |
| Step 6, Stance | S5 |
| Step 7, rivals act; unused Influence lost | `rivals.md`; S6 |
| Stances: every cell; Wary first | T1, S3, S5; S2 |
| Invest | `arenas-and-influence.md` |
| Take an opportunity | `challenges.md` |
| Further your Agenda | once a season A1; `agendas.md` |
| Assess a rival, Court a rival | Wary's dice T1; `rivals.md` |
| Gather Æther or Resources; Gather Allies; Do a public service; Lie low | A3; A4; A5; A6 |
| Eight seasons, each a turn | S2 |
| The game's ends and the four endings | E1, E2; text in `play-screen.md` |
| One injected generator | R1 |
| The rules keep secrets from the interface | L2 |

## Open questions

Each has a default, used above. None stops the work.

1. **Which Stance counts while the rivals act?** Default: this season's. The Stance chosen in step 6 is "for next season". The simulation used the newly chosen one, so its results differ a little here.
2. **When is Respite's gift chosen?** Default: together with the Stance, so that Income needs no input.
3. **Can the player delegate later in the season?** Default: no, only in step 4, which is where the owner's order has it.
4. **Can an action that would gain nothing be taken,** such as lying low at Scrutiny 0? Default: no, it is unavailable with a reason.
5. **Is a Stance asked for in the last season?** Default: no, since it could not matter.
6. **Does the season finish after an Agenda is completed or the player is expelled?** Default: no, the game stops at once.
7. **Does a rival who finishes in step 7 of season 8 count?** Default: yes. The season is not over until the rivals have acted.
8. **Is there a last tribunal after season 8?** Default: no, whatever the Scrutiny.
9. **Are unused actions kept?** Default: no, they are lost, as unused Influence is.
10. **Does Wary or Guarded help with other Foresight rolls?** Default: no, only with what the table names.
11. **Can Gather Allies be boosted with Allies?** Default: yes, like any Charisma roll.
12. **Are the secret log entries shown after the game?** Default: they can be read. Whether the screen shows them is for `play-screen.md`.

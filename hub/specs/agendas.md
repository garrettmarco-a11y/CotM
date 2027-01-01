# The four Agendas and the simulated players

How Agendas are offered, advanced and completed, the data they are made of, and
the headless players that measure them. The authority is `hub/decisions.md`
(Agendas), which wins over this file.

Rules owned by other specs, and only named here:

| Rule | Spec |
|---|---|
| Dice pools, boosts, chances, previews, results, how a test fixes a roll | `dice-and-boosts.md` |
| The steps of a season, the list of actions and its general reasons, once a season, the order of chance, the log, `snapshot()` and `view()`, endings | `season-and-stances.md` |
| Counting ballots, which Orders follow the player, how many votes a rival has | `council-and-motions.md` (C7) |
| Influence in an arena, its limits, investing | `arenas-and-influence.md` |
| Rivals' plans, how they use their arenas, Regard, Evidence, secrecy, what a rival's finish costs | `rivals.md` |
| Limits of Scrutiny, what Backlash does, tribunals | `scrutiny-and-tribunals.md` |
| Prices and limits of Backgrounds, tokens in text | `wizard-and-origins.md` (W4, D3) |
| Resolving challenges | `challenges.md` |
| Layout, and the final wording of reasons and log lines | `play-screen.md` |

## What the player sees and does

1. The wizard is finished. Two Agendas are offered, one Scholarly and one Actuative, each with what it needs from start to end. The player picks one. A colleague will have the other.
2. The player lays the Agenda's **foundation**: enough Influence in the right place, or enough Prestige.
3. Once a season, for 1 action, they advance it by a **step**. Each step is a roll with a price.
4. When all steps are done, the next advance is the **culmination**: a hard roll, or for Grand Councilor a vote.
5. If it succeeds, the game ends and the Agenda is completed. If it fails, they pay for it and may try again next season.

Everything about the player's own Agenda is always shown: the foundation and how much of it is there, the steps done, and the next roll or vote with its chance or count.

## Terms

- **Advance:** use the action Further your Agenda, for a step or for the culmination.
- **Foundation in place:** the test in G3 is true now.
- **Steps done:** successful steps, from 0 to the number the Agenda has.
- **Price:** what an attempt costs, apart from boosts.
- **Magic Agendas:** `canto_magica` and `forbidden_arts`. In Stage 1 these are also the two Scholarly ones.

## The four Agendas

| Id | Kind | Foundation | Trait, each step | Price of each step | Steps | Culmination | Arenas a rival uses |
|---|---|---|---|---|---|---|---|
| `canto_magica` | `scholarly` | 2 Influence in each of two Orders that are not the player's | Magery 2 | 1 Æther | 4 | Magery 4 | `indago`, `ars` |
| `forbidden_arts` | `scholarly` | 3 Influence in `vendex` | Magery 2 | 1 Æther, and +2 Scrutiny | 4 | Magery 4 | `vendex`, `ocelots` |
| `imperium` | `actuative` | 4 Influence in one region | Charisma 2 or Potence 2 | 1 Resource | 4 | Charisma 4 or Potence 4 | `roth`, `kem`, `ithgar` |
| `grand_councilor` | `actuative` | 4 Prestige | Charisma 2 | 1 Ally | 4 | A vote (G7) | `aedilis`, `koinon` |

They are always listed in this order. A rival's arenas are in the order given, which is the order `rivals.md` picks from. Rivals have no foundation, steps, prices or culmination: how their plans advance is in `rivals.md`.

## The fixture

Tests use fixture **N** and change only what they name.

**Fixture N.** Season 4, step `actions`, 3 actions left, 3 unused Influence, Stance `wary`. Order `ars`. Potence, Charisma and Foresight 3, so Magery 3. 5 Æther, 5 Allies, 1 Apprenti (free), 4 Prestige, 5 Resources. Scrutiny 1. The player has 2 Influence in `ars` and none elsewhere. Each rival has 2 in their own Order and none elsewhere, plan 0, Evidence 0, not finished. Regard: `verum` 1, `vendex` -1, `rutilis` 0. No opportunities. 0 steps done, and the Agenda has not been advanced this season. Each test names the player's Agenda; the rivals hold the other three in the order of the table.

"N with a foundation" adds, for the Agenda named:

| Agenda | Added to N |
|---|---|
| `canto_magica` | the player has 2 in `indago` and 2 in `verum` |
| `forbidden_arts` | the player has 3 in `vendex` |
| `imperium` | the player has 4 in `kem` |
| `grand_councilor` | nothing: 4 Prestige are there |

**Given dice.** The action is split in two (see Code): one part draws, the other takes faces and applies the rules. A test that gives faces uses the second part, and no generator. **"Next season"** in a test of the Agenda rules alone means: the mark of once a season is cleared and actions left is set to 3, and nothing else happens.

## Rules

### G1. The offer

**When.** Once, after the Order is chosen and the wizard is finished, and before season 1 begins. The season is 0 and the step `setup`. The origin itself draws nothing; the offer is made by the game that receives the finished wizard.

1. One Scholarly Agenda is drawn, then one Actuative. Each is one call to `randi_range(0, size - 1)` on the Agendas of that kind, in file order.
2. Both are shown, Scholarly first, each with its title, kind, text, foundation, steps with prices, and culmination. The player is told that the one they leave goes to a colleague.
3. The player picks one with `choose_agenda(id)`. It cannot be changed, declined or put off.

The command is refused, and nothing is changed or drawn, for the first of: `game_over`; `wrong_step`, when no offer is open; `unknown`, when the id is not one of the two offered.

**Tests:**

| | Do | Expect |
|---|---|---|
| G1a | New games with seeds 1 to 200, up to the offer | Each offers two: first `canto_magica` or `forbidden_arts`, then `imperium` or `grand_councilor`. All four pairs occur |
| G1b | Seed 1: make the wizard, then the offer. On a second generator with seed 1, call `randi_range(0, 1)` twice | The Agendas at those places in their kinds. The same `state` |
| G1c | The same seed with two different origins and Orders | The same offer |
| G1d | At an offer of `canto_magica` and `imperium`: choose `grand_councilor`; then `dance` | Both refused with `unknown`; the offer is still open, `state` unchanged |
| G1e | Choose at season 1; choose before the Order is set | Both refused with `wrong_step` |

### G2. Dealing the other three

At the moment the player has picked, the three Agendas not chosen go to the rivals, one each. For `verum`, then `vendex`, then `rutilis`: one call to `randi_range(0, size - 1)` on those left, in file order. The third call is made though one is left.

- So all four are always in play, no two magi have the same one, and the one the player turned down always belongs to a rival.
- Who got which is secret (`rivals.md`). The player knows only which three are out there.
- Then season 1 begins with its Income.

**Tests:**

| | Do | Expect |
|---|---|---|
| G2a | Seeds 1 to 200, choosing the first offered | The four magi hold the four Agendas, one each, every time. Over all games each rival has held each of the three Agendas left by a player with `canto_magica` |
| G2b | G1b, choose the first. On the second generator call `randi_range(0, 2)`, `(0, 1)`, `(0, 0)` | The same deal, and the same `state` |
| G2c | After choosing, read `view()` | The player's Agenda and the one turned down are there. No rival has one |

### G3. Foundations

The foundation is checked **every time the Agenda is advanced**, for each step and for the culmination, on the numbers at that moment.

| Agenda | In place when |
|---|---|
| `canto_magica` | At least two of the five Orders that are not the player's have 2 or more of the player's Influence each. A rival's Order counts. The player's own never does |
| `forbidden_arts` | The player has 3 or more in `vendex` |
| `imperium` | At least one of `kem`, `roth` and `ithgar` has 4 or more of the player's. It must all be in the same region |
| `grand_councilor` | The player has 4 or more Prestige |

- Only the amount counts. The player need not lead the arena, and a rival may have more there.
- Unused Influence does not count.
- The foundation is never spent. Prestige at 4 stays at 4 when a step is done.
- **If it is lost after steps are done,** the steps stay done. The Agenda cannot be advanced until the foundation is in place again, and then goes on from where it was. Nothing else is lost.
- It may be lost and laid again any number of times, and it need not be the same two Orders or the same region as before.
- It is not checked between advances. Losing it in step 7 and mending it before the next advance has no effect.

**Tests**, on N with the Agenda named:

| | Agenda | The player's Influence or Prestige | In place |
|---|---|---|---|
| G3a | `canto_magica` | `indago` 2, `verum` 2 | yes |
| G3b | `canto_magica` | `indago` 2, `verum` 1 | no |
| G3c | `canto_magica` | `indago` 10, `ars` 5 (their own) | no |
| G3d | `canto_magica` | `rutilis` 2, where `rutilis` has 9, and `vendex` 3 | yes |
| G3e | `forbidden_arts` | `vendex` 3, where `vendex` has 6 | yes |
| G3f | `forbidden_arts` | `vendex` 2 | no |
| G3g | `imperium` | `roth` 4, where `rutilis` has 7 | yes |
| G3h | `imperium` | `kem` 3, `roth` 3, `ithgar` 3 | no |
| G3i | `imperium` | `koinon` 6 | no |
| G3j | `grand_councilor` | 4 Prestige; then 3 | yes; no |

| | Do | Expect |
|---|---|---|
| G3k | N with `forbidden_arts`, 3 in `vendex`, 2 steps done; a scheme takes 1 from `vendex`; read the action. Then a direct change of +1, and read it again | Unavailable with `no_foundation`, 2 steps done. Then available, still 2 steps done |
| G3l | N with a foundation for `imperium`: step, success. Next season `kem` is 3 and `roth` 4: step, success | 2 steps done |

### G4. Advancing: once a season

Further your Agenda costs 1 action. What it does follows from the steps done: a step while any is left, otherwise the culmination.

- **Once a season, culmination included.** The last step and the culmination can therefore never be in the same season, and a failed attempt uses up the season too.
- It has one choice, `""`, for every Agenda but Imperium. Imperium has two, `charisma` and `potence`, in that order.
- A step or culmination may be tried with any chance, 0 included.
- A season may pass without advancing. Nothing is lost by it.

The fewest seasons in which each can be completed, if nothing fails:

| Agenda | Seasons with an advance |
|---|---|
| `canto_magica`, `forbidden_arts`, `imperium` | 5 |
| `grand_councilor` | 3 |

**Tests:**

| | Do | Expect |
|---|---|---|
| G4a | N with a foundation for `canto_magica`, 3 steps done: step `[4, 5, 1]`, then further it again | 4 steps done; the second is refused with `already_done`. 2 actions left |
| G4b | The same with `[1, 2, 3]` | 3 steps done; the second is refused with `already_done` |
| G4c | List the entries of `further_agenda` on N for each Agenda | One with choice `""`; for `imperium` two, `charisma` and `potence` |

### G5. A step

In this order:

1. Actions left falls by 1, and the season's advance is used.
2. The price is paid: 1 Æther, 1 Resource or 1 Ally. For `forbidden_arts`, Scrutiny then rises by 2.
3. Boosts are paid.
4. The roll is made: the Agenda's trait, difficulty 2. The usual limit of 2 boosts applies.
5. Backlash, if it was Magery and came up.
6. On a success, steps done rises by 1. On a failure nothing more happens.

- **The price is paid whether or not the roll succeeds,** the 2 Scrutiny of Forbidden Arts included. It is never given back.
- Extra successes do not give extra steps. Steps done never fall.
- Modifiers are those of any roll with that trait: Order, Stance, arena. So Ordo Indago, Studious and Guarded count for magic, and leading the Ocelots for Imperium with Potence.
- The price comes first where it is paid from the boosting Background: Æther for Magery, Allies for Grand Councilor's Charisma, Resources for Imperium's Potence. Imperium's Charisma is boosted with Allies and priced in Resources, so the two do not compete.
- Scrutiny of 5 or more does not stop a step or interrupt the season. It matters at the next Council.

**Imperium's trait** is chosen anew at every advance, steps and culmination alike. Both are shown with their chances.

**Imperium's region** is never chosen. Any region with 4 or more will do, and it may be a different one each time.

**Tests:** previews on N with a foundation:

| | Agenda, change | Expect |
|---|---|---|
| G5a | `canto_magica` | `price` `{"aether": 1}`, difficulty 2, parts `magery` 3, 2 boosts available. Chances 4/8, 11/16, 26/32. Backlash 2/27, 19/144, 763/3888. `on_success` `{"agenda_steps": 1}`, `on_failure` empty |
| G5b | `canto_magica`, Order `indago` with 2 there, and 2 in `verum` and in `ars`; `studious` | Parts `magery` 3, `order:indago` 1, `stance:studious` 1. 5 dice: 26/32 with no boosts |
| G5c | `canto_magica`, 1 Æther | Available. 0 boosts, `needed_for_price` |
| G5d | `forbidden_arts` | As G5a, with `price` `{"aether": 1, "scrutiny": 2}` |
| G5e | `imperium`, `aggressive`, leading `ocelots` with 3 | `charisma`: 2 dice, 1/4, boosted by `allies`. `potence`: 5 dice, 26/32, boosted by `resources`. Both with `price` `{"resources": 1}` |
| G5f | `imperium`, 1 Resource | Both available. `charisma` has 2 boosts, `potence` 0 with `needed_for_price` |
| G5g | `grand_councilor`, 2 Allies | `price` `{"allies": 1}`; 1 boost available |

**Tests:** steps with given dice, each on N with a foundation:

| | Agenda, change | Boosts, dice | Expect |
|---|---|---|---|
| G5h | `canto_magica` | 0, `[4, 5, 1]` | 1 step, 4 Æther, Scrutiny 1 |
| G5i | `canto_magica` | 1, `[6, 2, 1, 3]` | 0 steps, 3 Æther, Scrutiny 1 |
| G5j | `canto_magica` | 1, `[1, 1, 5, 6]` | 1 step, 3 Æther, Scrutiny 2 (Backlash) |
| G5k | `forbidden_arts` | 0, `[4, 5, 6]` | 1 step, 4 Æther, Scrutiny 3 |
| G5l | `forbidden_arts` | 0, `[1, 1, 4]` | 0 steps, 4 Æther, Scrutiny 4: 2 as price, 1 for Backlash |
| G5m | `forbidden_arts`, Scrutiny 5 | 0, `[4, 5, 2]` | 1 step, Scrutiny 6; the entry has `due` 2, `amount` 1. The step is still `actions` |
| G5n | `imperium`, `potence` | 1, `[4, 2, 3, 6]` | 1 step, 3 Resources, 5 Allies |
| G5o | `imperium`, `charisma` | 1, `[1, 1, 3, 6]` | 0 steps, 4 Resources, 4 Allies, Scrutiny 1: no Backlash without Magery |
| G5p | `grand_councilor` | 0, `[6, 6, 6]` | 1 step, 4 Allies, 4 Prestige |

### G6. A culmination by roll

For `canto_magica`, `forbidden_arts` and `imperium`, once all 4 steps are done. The same trait or traits, difficulty 4, and **up to 3 boosts** in place of 2. It has **no price**: no Æther, no Resource, and no Scrutiny for Forbidden Arts. Only boosts are paid.

1. Actions left falls by 1, and the season's advance is used.
2. Boosts are paid, the roll is made, and Backlash is applied.
3. **Success:** the Agenda is completed and the game ends (G8).
4. **Failure:** gain 1 Scrutiny. Steps done stay. It can be tried again next season, if the foundation is in place then.

Backlash and the Scrutiny for failing are separate, so a failed Magery culmination can give 2. A failure in season 8 leaves no next season, and the game ends as time running out.

**Tests:** on N with a foundation, 4 steps done:

| | Agenda, change | Do | Expect |
|---|---|---|---|
| G6a | `canto_magica` | read the preview | Difficulty 4, `price` empty, 3 boosts available. Chances 0, 1/16, 6/32, 22/64. `on_success` `{"agenda_completed": 1}`, `on_failure` `{"scrutiny": 1}` |
| G6b | `canto_magica`, Order `indago` with 2 there, and 2 in `verum` and in `ars`; `studious` | read the preview | With 3 boosts 8 dice, 163/256, shown as 64% |
| G6c | `forbidden_arts` | read the preview | As G6a, with no Scrutiny in `price` |
| G6d | `imperium`, 0 Allies | read both previews | `charisma` 0 boosts, chance 0. `potence` 3 boosts, 22/64 |
| G6e | `canto_magica`, 0 Æther | read the action | Available, chance 0, `none_held` for boosts |
| G6f | `canto_magica` | 4 boosts | Refused with `bad_boosts` |

### G7. Grand Councilor's vote

The culmination of `grand_councilor`, once all four steps are done. It is held at once, in step 5, as the season's advance, and costs 1 action and nothing else. It is not a meeting of the Council in step 2: no motion is drawn or replaced, no one is remembered as having voted with the player, and it can be held in a season that had a tribunal.

**Who votes, and how:**

| Order | Side | Votes |
|---|---|---|
| The player's | `for`, always. The player is not asked | 1 |
| A rival's, Regard 2 or 3 | `for` | `rival_votes`: 1, or 2 if finished |
| A rival's, Regard 0 or 1 | `abstain` | the same, not used |
| A rival's, Regard below 0 | `against` | `rival_votes`: 1, or 2 if finished |
| An Order without a rival that follows the player (`follows_player`) | `for` | 1 |
| An Order without a rival that does not | `abstain` | 1, not used |

- It passes with **at least 5 votes for, and more for than against**: `count(ballots, 5)` from `council-and-motions.md` C7.
- **There is no swaying.** Unused Influence has no use here. Leans on motions play no part, nor does what the rival's own Agenda is.
- Votes follow from public numbers as they are now, so there is no chance and nothing is drawn. The player sees every Order's side and the result before committing. If it would fail it can still be held.
- Without a rival's vote the player has at most 3. So two rivals must be at Regard 2 or more, or one who has finished.
- With 5 for, at most 4 can be against, so a tie is no danger any more. The rule stays, in case the numbers change.

**If it passes,** the Agenda is completed and the game ends (G8). **If it fails,** the player loses 1 Prestige and nothing else: no Scrutiny, no Regard, and the steps stay done. They may try again next season, if they then have 4 Prestige. A player who had exactly 4 has lost the foundation and must earn 1 back first.

**Worked votes.** N with `grand_councilor`, 4 steps done. "Inf." is the player's Influence in `indago` and in `aedilis`, where no rival has any unless stated. F is for, A is against, a dash abstains. Regard is in the order `verum`, `vendex`, `rutilis`.

| | Inf. | Regard, and who is finished | Ars (player) | Indago | Aedilis | Verum | Vendex | Rutilis | Count | Result |
|---|---|---|---|---|---|---|---|---|---|---|
| G7a. **Exactly 5 for** | 2, 2 | 2, -1, 2 | F 1 | F 1 | F 1 | F 1 | A 1 | F 1 | 5 to 1 | passes |
| G7b. **A majority, but fewer than 5** | 2, 0 | 2, 0, 0 | F 1 | F 1 | - | F 1 | - | - | 3 to 0 | fails: Prestige 3 |
| G7c. A second vote helps | 2, 2 | 2, -1, 0; `verum` finished | F 1 | F 1 | F 1 | F 2 | A 1 | - | 5 to 1 | passes |
| G7d. 4 for, and a tie | 2, 2 | 2, -1, -2; `vendex` and `rutilis` finished | F 1 | F 1 | F 1 | F 1 | A 2 | A 2 | 4 to 4 | fails: Prestige 3 |
| G7e. Tied Influence does not follow | 2, 2, and `vendex` 2 in `aedilis` | 2, -1, 2 | F 1 | F 1 | - | F 1 | A 1 | F 1 | **4 to 1** | fails: Prestige 3 |
| G7f. Three friends and one Order | 2, 0 | 2, 3, 2 | F 1 | F 1 | - | F 1 | F 1 | F 1 | 5 to 0 | passes |
| G7g. Regard 1 is not enough | 2, 2 | 1, 0, 1; `verum` finished | F 1 | F 1 | F 1 | - | - | - | 3 to 0 | fails: Prestige 3 |

**Tests:** each row, set up from N: read the entry, then hold the vote. The entry shows the same sides, count and result as the vote then has. Unused Influence stays 3 and the generator's `state` is unchanged every time. And:

| | Do | Expect |
|---|---|---|
| G7h | G7b, then next season read the action; gain 1 Prestige; read it again | `no_foundation` at 3 Prestige; then available. 4 steps done throughout |
| G7i | G7b with 6 Prestige; next season `verum`, `vendex`, `rutilis` at 2, 2, 2: hold it again | 5 Prestige after the first. The second: 5 to 0, passes |
| G7j | G7b: try `sway(vendex, for)` | Refused with `wrong_step` |
| G7k | G7b, then play on to the next Council with every Regard 1 or more | No lean has the addition for voting together |

### G8. Completing it

At the moment the culmination succeeds the game ends with `agenda_completed` (`season-and-stances.md` E1 and E2). Nothing else is gained: no Prestige, no vote. Backlash in the same roll is applied first and changes nothing about the ending.

For `imperium` the region gained is the one where the player has most Influence, and on a tie the first of `kem`, `roth`, `ithgar`. It is used only to tell the ending.

A rival completing an Agenda is in `rivals.md`. It does not stop the player from completing theirs.

**Tests, from a stated state to completion.** The Agenda rules alone, on N with a foundation and 0 steps done, one advance each season. Each entry is the number of boosts and the dice, and numbers in the last column are those after each advance.

| | Agenda, change | Season by season: choice, boosts, dice | Expect |
|---|---|---|---|
| G8a | `canto_magica`, 10 Æther | 0 `[4, 5, 1]`; 0 `[6, 2, 1]` (fails); 0 `[4, 4, 4]`; 0 `[5, 6, 2]`; 0 `[3, 4, 5]`; culmination 3 `[4, 5, 6, 4, 1, 2]` | Steps 1, 1, 2, 3, 4. Æther 9, 8, 7, 6, 5, then 2. Scrutiny 1. `agenda_completed` |
| G8b | `forbidden_arts`, 8 Æther, Scrutiny 0 | four times 0 `[4, 5, 2]`; culmination 3 `[4, 4, 5, 6, 2, 3]` | Steps 1 to 4. Scrutiny 2, 4, 6, 6. Æther 7, 6, 5, 4, then 1. `agenda_completed`, Scrutiny 6. (No Council is held here; in a game there would have been tribunals) |
| G8c | `imperium` | `charisma` 0 `[4, 5, 1]`; `potence` 1 `[4, 2, 3, 6]`; then set `kem` 3 and `roth` 4; `charisma` 0 `[5, 5, 5]`; `potence` 0 `[6, 4, 1]`; culmination `charisma` 3 `[4, 5, 6, 4, 1, 1]` | Steps 1 to 4. Resources 4, 2, 1, 0. Allies 5, then 2. Scrutiny 1. `agenda_completed`, region `roth` |
| G8d | `grand_councilor`, the player has 2 in `indago` and in `aedilis`, `verum` and `rutilis` at Regard 2 | 0 `[4, 5, 1]`; 0 `[6, 6, 2]`; 0 `[1, 4, 4]`; 0 `[5, 3, 6]`; the vote | Steps 1 to 4. Allies 4, 3, 2, 1. The vote is G7a: 5 to 1. `agenda_completed`, 4 Prestige |

**Tests, the culmination fails.** N with a foundation and all steps done:

| | Agenda | Do | Expect |
|---|---|---|---|
| G8e | `canto_magica` | 3 boosts, `[4, 5, 6, 2, 3, 1]` | 3 successes, fails. Æther 2, Scrutiny 2, 4 steps done, 2 actions left. Again this season: `already_done`. Next season: available |
| G8f | `forbidden_arts` | 3 boosts, `[4, 5, 6, 1, 1, 2]` | Fails with Backlash. Æther 2, Scrutiny 3, in two entries of 1. 4 steps done |
| G8g | `imperium` | `potence`, 3 boosts, `[4, 4, 4, 1, 1, 2]` | Fails. Resources 2, Scrutiny 2, 4 steps done. `charisma` is refused this season with `already_done` |
| G8h | `grand_councilor` | G7b | Fails. 3 Prestige, Scrutiny 1, 4 steps done, 2 actions left |
| G8i | `canto_magica`, season 8, plans at 0 | G8e, then end the actions | The ending is `time_up_seated` |

**In a whole game,** through the game's commands, with seeds found as in `dice-and-boosts.md` R9 in place of given dice. Each starts from N with a foundation and one step left to do. Every Regard is 0 or more, so that nobody schemes. For `grand_councilor` the player also has 2 in `indago` and in `aedilis`. In between, the player abstains at the Council, declines an event, skips delegating, ends the actions and chooses `wary`:

| | Agenda | Do | Expect |
|---|---|---|---|
| G8j | each of the four; `verum` and `rutilis` at Regard 2 | In season 4 the last step, a success. In season 5 the culmination, a success (3 boosts for a roll) | `agenda_completed`, season 5, step `actions` |
| G8k | each of the four; `verum` at Regard 1, and with the motion `honour` already drawn | The same, with a culmination that fails | No ending. All steps still done. 1 Scrutiny more for a roll, and 1 more again if there was Backlash; 1 Prestige less for the vote |

### G9. When the action is unavailable

The general reasons of `season-and-stances.md` A2 come first, in its order: `game_over`, `wrong_step`, `unknown`, `no_actions`, `already_done`. Then the first of these that is true:

| Reason id | When |
|---|---|
| `no_foundation` | the foundation is not in place |
| `no_aether` | a step of a magic Agenda, and the player has 0 Æther |
| `no_resources` | a step of `imperium`, and the player has 0 Resources |
| `no_allies` | a step of `grand_councilor`, and the player has 0 Allies |

A culmination has no price, so only the first applies to it. A vote that would fail, a chance of 0, high Scrutiny, and too few seasons left to finish are not reasons. Both of Imperium's choices always have the same reason.

Suggested wording, for `play-screen.md` to settle. Numbers come from the rules:

| Reason | Shown |
|---|---|
| `game_over` | "The game is over." |
| `wrong_step` | "You can do this when you take your actions." |
| `no_actions` | "You have no actions left this season." |
| `already_done` | "You have already worked on your Agenda this season." |
| `no_foundation`, `canto_magica` | "You need 2 Influence in each of two Orders besides your own. You have that in 1." |
| `no_foundation`, `forbidden_arts` | "You need 3 Influence in Ordo Vendex. You have 2." |
| `no_foundation`, `imperium` | "You need 4 Influence in one region. The most you have in any is 3." |
| `no_foundation`, `grand_councilor` | "You need 4 Prestige. You have 3." |
| `no_aether`, `no_resources`, `no_allies` | "This step costs 1 Æther. You have none." And so on |

`unknown` is a mistake by the caller and is never shown.

**Tests**, on N with a foundation:

| | Agenda, change | Expect |
|---|---|---|
| G9a | `canto_magica`, `verum` 1, 0 Æther | `no_foundation` |
| G9b | `canto_magica`, 0 Æther | `no_aether` |
| G9c | `imperium`, 0 Resources | `no_resources` for both choices |
| G9d | `grand_councilor`, 0 Allies; then the same with 4 steps done | `no_allies`; then available |
| G9e | `canto_magica`, 0 Æther, 0 actions left | `no_actions` |
| G9f | `canto_magica` already advanced, then `verum` set to 1 | `already_done` |
| G9g | `canto_magica`, choice `charisma`; `imperium`, choice `""` | `unknown` |
| G9h | `canto_magica`, at step `council` | `wrong_step` |
| G9i | Each of the above: send the command | Refused with the same reason; the whole state is unchanged |

### G10. State, what is shown, and the log

`snapshot()` holds under `agenda`:

| Field | Contents |
|---|---|
| `offered` | the two ids, Scholarly first. Empty before the offer |
| `id` | the player's Agenda, or `""` until chosen |
| `steps` | steps done |
| `completed` | true or false |

That it was advanced this season is in `done_this_season`. The rivals' Agendas are in `rivals`.

`view()` gives the same four, none of them secret, and these, worked out when read:

| Field | Contents |
|---|---|
| `steps_needed` | 4 |
| `next` | `step`, `roll` or `vote` |
| `foundation` | `{met, have, need, where}` |

| Agenda | `have` | `need` | `where` |
|---|---|---|---|
| `canto_magica` | how many Orders besides the player's have 2 or more | 2 | those Orders |
| `forbidden_arts` | Influence in `vendex` | 3 | `["vendex"]` |
| `imperium` | the most in any region | 4 | the regions with 4 or more |
| `grand_councilor` | Prestige | 4 | empty |

`where` is in the order of arenas. The entry in the list of actions has the fields of `season-and-stances.md` A2. For the vote there is no `preview`, and it has `vote`: `{ballots, votes_for, votes_against, needed_for, passes}`, with six ballots in the order `indago`, `verum`, `ars`, `vendex`, `aedilis`, `rutilis`, and `on_success` `{"agenda_completed": 1}` and `on_failure` `{"prestige": -1}`.

In `price`, `scrutiny` is the one thing that is gained and not paid out. It is positive, as in `on_success`.

**The log:**

| What happened | Log | Entry |
|---|---|---|
| The offer | public | kind `agenda_offered`, `who` `player`, `why` `agenda:offer`, and `offered` |
| The choice | public | kind `agenda_chosen`, `who` `player`, `why` `agenda:offer`, and `agenda` |
| The deal | **secret** | kind `agenda_dealt`, once for each rival in table order, `who` the rival, `why` `agenda:offer`, and `agenda` |
| Action, price, roll, steps, and what failing costs | public | `why` `action:further_agenda` |
| Boosts | public | `why` `boost:further_agenda` |
| The vote | public | kind `vote` with the fields of `council-and-motions.md` C11, `motion` `grand_councilor`, `target` `""`, `why` `action:further_agenda` |
| Completion | public | kind `agenda_completed`, `who` `player`, `why` `action:further_agenda`, `agenda`, and `region`, which is `""` except for `imperium`. The `ending` follows |

**Tests:**

| | Do | Expect |
|---|---|---|
| G10a | G5l | In order: `actions` 3 to 2; `aether` 5 to 4; `scrutiny` 1 to 3; `roll`; `scrutiny` 3 to 4 with `why` `backlash` |
| G10b | G5n | `actions` 3 to 2; `resources` 5 to 4; `resources` 4 to 3 with `why` `boost:further_agenda`; `roll`; `agenda_steps` 0 to 1 |
| G10c | G8f | `actions`; `aether` 5 to 2; `roll`; `scrutiny` 1 to 2, `why` `backlash`; `scrutiny` 2 to 3, `why` `action:further_agenda` |
| G10d | G7a; then G7b | `actions`, `vote`, `agenda_completed`, `ending`; then `actions`, `vote`, `prestige` 4 to 3 |
| G10e | N with `canto_magica` and 2 in `verum`: read `foundation` | `met` false, `have` 1, `need` 2, `where` `["verum"]` |
| G10f | A new game up to season 1 | `agenda_offered` and `agenda_chosen` in `log`; three `agenda_dealt` only in `secret_log` |
| G10g | Read `view()` and the entry ten times | The state and the generator's `state` are unchanged |

## Data: `assets/data/agendas.json`

### D1. The format

UTF-8 JSON, one object with one field, `agendas`: an array of four, in the order of the table above.

| Field | Type | Meaning |
|---|---|---|
| `id` | string | As in the table |
| `kind` | string | `scholarly` or `actuative` |
| `title` | string | The display name, the only place it is spelled |
| `text` | string | What it is |
| `rival_text` | string | What it is, written about a colleague who is working on it. Shown on a rival's card once the player knows that this is their Agenda (`play-screen.md` 7.3) |
| `foundation` | string | What must be in place, in words. Shown with the numbers from the rules |
| `rival_arenas` | array of strings | Arenas a rival with this Agenda uses, in order |
| `steps` | array | One object for each step, in order: `text` before it, `success` and `failure` after it |
| `culmination` | object | `text` before it, and `failure` |
| `completed` | object | `player`, shown when the player completes it, which is also the culmination's success; and `rival`, shown when a rival does |

- **The file has no numbers.** Foundations, traits, difficulties, prices and the number of steps are in `balance.gd`, by Agenda id, because the owner tunes them there. The interface adds them beside the text.
- A failed step shows the `failure` of the step that was tried, and the same `text` again next time.
- Text may use tokens such as `{vendex}`, as in `wizard-and-origins.md` D3.
- `text` speaks to the player, and is shown where the player chooses an Agenda. `rival_text` speaks about a rival, and is shown only on a rival's card, directly after `They are working on <title>.` Neither is ever shown in place of the other.
- `rival` text names nobody. It says "they", and the interface shows the rival's name beside it. For Imperium the region is shown beside the text in the same way, for the player.

### D2. The whole file for Stage 1

Each entry is a complete example of the format. The text is new.

```json
{
  "agendas": [
    {
      "id": "canto_magica",
      "kind": "scholarly",
      "title": "Canto Magica",
      "text": "Somebody began a great working before the {citadel} had a roof, and did not write down why they stopped. Most of it is in the archive, filed under music. You mean to finish it.",
      "rival_text": "It is a great working, begun before the {citadel} had a roof and never finished. Nobody wrote down why. They mean to finish it all the same.",
      "foundation": "No single Order has all the pages. You need friends in more Orders than your own.",
      "rival_arenas": ["indago", "ars"],
      "steps": [
        {
          "text": "Collect the pages, and put them in an order that does not give you a nosebleed.",
          "success": "It begins in the middle. Once you see that, the rest sits down and behaves.",
          "failure": "You have read it aloud backwards. The candles will not speak to you."
        },
        {
          "text": "Perform the first part, quietly, with the door shut.",
          "success": "Every glass in the building hums one note, and then is polite about it.",
          "failure": "The door opens by itself, and the porter asks whether you called."
        },
        {
          "text": "Write the part that was never written.",
          "success": "Your hand knows it before you do. You choose not to think about that until spring.",
          "failure": "It is very beautiful, and by morning it is a list of groceries."
        },
        {
          "text": "Join the old part to the new.",
          "success": "You cannot find the seam. Neither can the cat, who has looked.",
          "failure": "They will not touch. There is a gap one breath wide, and something breathes in it."
        }
      ],
      "culmination": {
        "text": "All of it, once, from beginning to end, without stopping.",
        "failure": "You stop. Anyone would have. Several people in the building have begun to ask what that was."
      },
      "completed": {
        "player": "It ends, and for a moment everything in the room is exactly where it ought to be. You had not known that it wasn't.",
        "rival": "They have finished an old piece of work. The lamps of the {citadel} all burned one colour that evening, and the last of them will not go out."
      }
    },
    {
      "id": "forbidden_arts",
      "kind": "scholarly",
      "title": "Forbidden Arts",
      "text": "There are things the Council has agreed not to know. It keeps them in the lower vault, with a list, and the list is forbidden too. You would like to read it.",
      "rival_text": "The lower vault is for what the Council has agreed not to know. They would like to know it. They have not mentioned this at the table.",
      "foundation": "You need to be a familiar face in {vendex}, the sort that nobody signs in.",
      "rival_arenas": ["vendex", "ocelots"],
      "steps": [
        {
          "text": "Borrow the list.",
          "success": "It is short. Somebody has underlined one entry, and the ink is fresh.",
          "failure": "It is the wrong list. Somebody now knows that you wanted the right one."
        },
        {
          "text": "Copy what is written on the inside of the third door.",
          "success": "It is a set of instructions. They are for the door.",
          "failure": "The writing has moved by the time you find your pen."
        },
        {
          "text": "Try the smallest of them, on something you can spare.",
          "success": "You could spare it. You are less sure that it could spare you.",
          "failure": "Nothing happens, for rather a long time, in every room but yours."
        },
        {
          "text": "Ask it a question.",
          "success": "It answers in your own voice, and it is right.",
          "failure": "It asks you one instead. You leave without your coat."
        }
      ],
      "culmination": {
        "text": "Go down, open the last door, and stay on your feet.",
        "failure": "You are found on the stairs, smiling. You say that you slipped. It is written down that you say so."
      },
      "completed": {
        "player": "Now you know why it was forbidden. You lock the door behind you and keep the key, and the thing behind it wishes you good night.",
        "rival": "They have been down to the lower vault and come back up. They seem well. They no longer blink at the same time as other people."
      }
    },
    {
      "id": "imperium",
      "kind": "actuative",
      "title": "Imperium",
      "text": "The Council advises rulers. It has never said that a councilor may not own one. Somewhere there is a country that would hardly notice the difference.",
      "rival_text": "The Council advises rulers. It has never said that a councilor may not own one. They have noticed this, and would like a country of their own.",
      "foundation": "You need to matter somewhere, more than a guest should.",
      "rival_arenas": ["roth", "kem", "ithgar"],
      "steps": [
        {
          "text": "Find out who really signs things.",
          "success": "It is a clerk. The clerk has a mother, and the mother likes you.",
          "failure": "Everyone signs things. You now have a great many things, all signed."
        },
        {
          "text": "Make yourself useful to the garrison.",
          "success": "They have begun to salute you by mistake, and then to stop calling it a mistake.",
          "failure": "They thank you warmly and change the locks."
        },
        {
          "text": "Settle a quarrel that you may have started.",
          "success": "Both sides are grateful, and both are in your debt. It is a very quiet street now.",
          "failure": "They have made it up without you, and are comparing notes."
        },
        {
          "text": "See that the next ruler is nobody in particular.",
          "success": "The cousins withdraw, one after another, for their health.",
          "failure": "A seventh cousin is found, in excellent health."
        }
      ],
      "culmination": {
        "text": "Walk into the palace by the front door, and sit down.",
        "failure": "Somebody is already sitting there. You say that you came about the curtains."
      },
      "completed": {
        "player": "There is a ruler, and a flag, and a great deal of ceremony. When anything has to be decided, they look at you. You nod. It is done by supper.",
        "rival": "They have a country now. Nothing has been announced, but the new coins have arrived, and the profile on them is familiar."
      }
    },
    {
      "id": "grand_councilor",
      "kind": "actuative",
      "title": "Grand Councilor",
      "text": "There are six chairs at the table, all the same height. This was a compromise. There is an older chair in the cellar, and you have measured it.",
      "rival_text": "The chairs at the table are all the same height, which was a compromise. There is an older one in the cellar, a little taller. They would rather sit in that.",
      "foundation": "You need a name that people lower their voices for.",
      "rival_arenas": ["aedilis", "koinon"],
      "steps": [
        {
          "text": "Have someone else suggest it.",
          "success": "By the end of dinner three people believe that it was their idea.",
          "failure": "Your friend suggests it beautifully, and is asked whether they would like the post."
        },
        {
          "text": "Find out what each of them is afraid of.",
          "success": "It is mostly each other. You promise each of them to be somebody else.",
          "failure": "They compare what you asked. It makes a short list, and you are at the top of it."
        },
        {
          "text": "Find the old rule that permits it.",
          "success": "It was never repealed. It was only put where nobody would be unhappy about it.",
          "failure": "There is an old rule. It permits it on a date that has passed."
        },
        {
          "text": "Have the old chair mended.",
          "success": "The carpenter asks who it is for. You say that it is for the table.",
          "failure": "The carpenter is proud of the work, and tells everyone."
        }
      ],
      "culmination": {
        "text": "Put it to the table, and count the hands.",
        "failure": "There are not enough hands. Everyone is very kind about it, and that is the worst of it."
      },
      "completed": {
        "player": "The old chair is brought up from the cellar. It is not comfortable. You find that you can see everybody from it, and that they have all stopped talking.",
        "rival": "They hold a second vote now, and a title to go with it. The chair came up from the cellar overnight. It was a little too tall for the table, so the table has been raised."
      }
    }
  ]
}
```

**Rules for the text,** also for later Agendas:

- It says what the Magi see and say, and is true both if they are right about the world and if `hub/reference/setting-notes.md` is. It never says what gods, magic or the things in the vault are.
- It names nobody, and gives no year.
- It gives no numbers of the rules and promises no effect that the Agenda does not have. The second vote in the last text is what every finished rival has.
- The `rival` text does not tell how far anyone else's plan has gone.
- The `rival_text` is one to three short sentences that can stand directly after `They are working on <title>.` It calls the rival "they", and never says "you" of someone who wants the Agenda. It is true for each of the three rivals, whatever their Order, and at any point of their plan, and does not say how far they are.

### D3. What the loader checks

`names.json` is loaded first. Every fault is reported with the file, the id and what is wrong, and with any fault a new game cannot be started. The checks can be run on parsed data, without a file.

| | Check |
|---|---|
| L1 | The file exists, is valid JSON and is one object |
| L2 | Every required field is there with the right type. Strings and arrays are not empty. There are no unknown fields |
| L3 | Ids are unique, and are exactly those that have rules in `balance.gd` |
| L4 | `kind` is `scholarly` or `actuative`, and there is at least one of each |
| L5 | There is one Agenda more than there are rivals, or more |
| L6 | Each of `rival_arenas` is an arena in `names.json`, and none is there twice |
| L7 | `steps` is as long as the number of steps in `balance.gd` |
| L8 | Every token is an id in `names.json`, and no other brace appears |

`rival_text` is checked like the other texts: it is required, a string and not empty (L2), and its tokens and braces are checked (L8).

**Tests:**

| | Do | Expect |
|---|---|---|
| D3a | Load the shipped file | No faults. Equal to D2. Kinds and arenas are those of the table of Agendas |
| D3b | Load faulty copies with one fault each: text that is not JSON (L1); `foundation` missing (L2); `rival_text` missing (L2); `completed` without `rival` (L2); `text` renamed `txt` (L2); two `imperium` (L3); an Agenda `apotheosis` (L3); kind `secret` (L4); `imperium` and `grand_councilor` both `scholarly` (L4); `grand_councilor` left out (L3, L5); `rival_arenas` with `solei` (L6); three steps for `canto_magica` (L7); `{nowhere}` in a text (L8) | Each is refused with a message naming the fault |
| D3c | Load a copy with two faults | Both are reported |
| D3d | Search `scripts/sim/` for each title and text in the file | None is found |
| D3e | Search the text for the people under "Use with care" in the setting notes, and for "machine" and "god" | None found |
| D3f | A person reads every text against the rules above | No fault |

## The headless players

Two players play whole games with no screen. They show that every game can be finished without an error, and how often each Agenda succeeds.

### H1. What a player is

- A player is a class with one function: it is given the open decision and what a person could see, and it answers with one command.
- **What it is given:** `view()`, the Council's `meeting()`, the list of actions with its previews, the offer, and the open event or opportunities with the previews of their approaches. It is never given the game object, `snapshot()`, the generator or `secret_log`.
- It may know every rule and every number in `balance.gd` and the data files, as a person who has read the help text would.
- It remembers nothing between decisions. What it needs is in what it is given.
- "In order" below means: take the first that applies. A choice that is unavailable never applies.
- Ties go to the first in the order in which the game lists the choices, unless stated.

They are in `tests/players/`, because they are not part of the game.

**Test:** for each decision of H2 and of H4, take a state, and copies that differ only in the rivals' hidden Agendas and plans, as in `rivals.md` K4. Each player answers the same for all the copies. For the random one, its own generator is reset before each answer.

### H2. The sensible player: words it uses

**The goal arena:** where it wants Influence now.

| Agenda | The goal arena | There is none when |
|---|---|---|
| `canto_magica` | Of the five Orders not its own where it has less than 2, the best | the foundation is in place |
| `forbidden_arts` | `vendex` | the foundation is in place |
| `imperium` | The region where its Influence minus that of the strongest rival is largest; then where it has most | the foundation is in place |
| `grand_councilor` | Of the two Orders without a rival that do not follow it, the best | both follow it |

"Best" is where the strongest rival has least, then where it has most itself, then the order of arenas. The last also settles ties for `imperium`.

**The stock:** the Background it saves for its Agenda, and wants 3 of. It is `aether` for the magic Agendas and `allies` for `grand_councilor`. For `imperium` it is `resources` until all steps are done, and `allies` after.

**How many boosts:** the fewest that bring the chance to 80% or more, or as many as it may use if none does.

- For its Agenda it may use all that are available.
- For anything else it keeps 3 of the stock: it may use no more than what it has of that Background, less the price, less 3.

**Worth:** how it compares effects. Each point counts as:

| Effect | Worth |
|---|---|
| `aether` | 0.4 |
| `allies` | 0.8 |
| `apprenti` | 0.6 |
| `resources` | 0.6 |
| `prestige` | 0.5, or 1.2 with `grand_councilor` |
| `scrutiny` | -0.9 |
| `regard` | 0.5 |
| `clue` (Evidence) | 0.4 |
| `aether_income` | 1.5 |
| `influence` (unused) | 0.25 |
| `invest` (Influence in an arena) | 0.9 in the goal arena, otherwise 0.25 |

The worth of several effects is their sum. A loss counts as negative. For a challenge, amounts are those written, without regard to limits.

**The value of an approach** to a challenge, with a number of boosts:

```
chance * worth(success) + (1 - chance) * worth(failure) - worth(price) - worth(boosts)
```

The price includes what the challenge itself costs, unused Influence too. The chance is 1 without a roll. Boosting with Apprenti is worth 0, since they come back. It tries each number of boosts that it may use, and for each challenge takes the approach and number with the highest value: on a tie the first approach, then the fewest boosts. Approaches it cannot pay for are left out.

### H3. The sensible player: every decision

**Before the seasons**

| Decision | Choice |
|---|---|
| Name | Types nothing |
| Origin | `urchin` |
| Scenes | `company`, `haggle`, `examiners`. So Potence 2, Charisma 4, Foresight 3 |
| Order | `indago` |
| Agenda | The one being measured |

It is the same for every Agenda, because a player has not seen the offer yet.

**Council, an ordinary motion.** In order:

1. **Censure.** From season 3 on, take the rivals with 2 or more Evidence, most Evidence first, then table order. Bring Censure of the first whose option is available and whose `counts` say that it passes if the player votes `for`. Then vote `for`, with no sway.
2. **What it wants.** Add up the worth of everything in `changes` that is the player's, or Regard for the player, with the real `amount`. Above 0 it wants the motion to pass and will vote `for`. Below 0 it wants it to fail and will vote `against`. At 0 it votes `abstain` at once.
3. **Sway,** only if its foundation is in place. While `counts` for its vote do not give the result it wants, and a sway is available: sway a rival who does not yet lean its way, towards its way. First one leaning against it by exactly 1, then one at 0, then one further away; on a tie, table order.
4. **Vote.**

**Council, a tribunal.** While more would vote to expel than not, and a sway is available: sway one who would vote to expel, a finished rival first, then table order. Then let the votes be counted, as `scrutiny-and-tribunals.md` has it.

**Diplomacy, an event.** If the best approach has a value above 0.7, answer with it. Otherwise decline. An opportunity asks for nothing in this step.

**Delegate.** `resources` if it has fewer than 2 or its Agenda is `imperium`, otherwise `aether`. If that is at its limit, the other. If neither is available, skip.

**Actions.** After each action it starts again from 1:

1. **The Agenda,** if its foundation is in place and it has not been advanced this season:
   1. A step is next and its price cannot be paid: gather that Background. (Allies with Gather Allies, here and below.)
   2. A step is next, the season is not 8, and Scrutiny plus the step's Scrutiny would be 5 or more: lie low.
   3. A step is next: take it. For `imperium`, with the trait that has the better chance with its boosts.
   4. The vote is next and would pass: hold it. If it would fail, go on to 2.
   5. A culmination roll is next. For `imperium`, take the trait with the better chance with every boost available. If fewer than 3 boosts are available and 2 or more actions are left, gather the Background that boosts it. Otherwise roll, if the chance is not 0.
2. Scrutiny is 3 or more and the season is not 8: lie low.
3. The Agenda is `grand_councilor` and it has fewer than 4 Prestige: do a public service, with the trait that has the better chance with its boosts.
4. An opportunity is on the table whose best approach has a value above 1.2: take the one with the highest value.
5. There is a goal arena and unused Influence: invest all of it there, up to 3.
6. The Agenda is `grand_councilor` and the vote would fail as things stand, whatever the number of steps done: court a rival whose Regard is below 2. A finished one first, then the highest Regard, then table order.
7. It has fewer than 3 of its stock: gather it.
8. The lowest Regard is -1 or less: court that rival.
9. The season is not 8, and there is an unfinished rival with less than 2 Evidence: assess the one with the most Evidence, then table order.
10. There is unused Influence: invest all of it, up to 3, in its own Order.
11. Gather `aether`, or if that is at its limit `resources`.
12. End the actions.

It also ends them when no action is left. Where a rule gives an action that is unavailable, it goes on to the next rule.

**Stance.** In order:

1. Scrutiny is 4 or more: `respite`. The gift is `allies` if it has fewer than 3, otherwise `resources`.
2. A magic Agenda with its foundation in place: `studious`.
3. The lowest Regard is -1 or less: `guarded`.
4. `wary`.

**Differences from `testing/simulation/sim.py`.** That player saw hidden plans when it chose whom to assess and censure, and had another origin and Order for each Agenda. This one does neither. It also boosts contests, reads real motions, invests in its own Order when there is Influence to spare, and uses Guarded earlier, since ties now go to a scheming rival.

**Tests**, each on N at the step named, with "a foundation" where stated. The player is asked once.

| | State | Expect |
|---|---|---|
| H3a | `canto_magica` with a foundation | Further the Agenda with 2 boosts: 50%, 69%, 81% |
| H3b | `canto_magica` with a foundation, 4 steps done, 2 Æther | Gather `aether` |
| H3c | H3b with 1 action left | Further the Agenda with 2 boosts |
| H3d | `forbidden_arts` with a foundation, Scrutiny 3; then the same in season 8 | Lie low; then further the Agenda |
| H3e | `canto_magica` | Invest `indago:3`: no rival is in `indago` or `aedilis`, and `indago` comes first |
| H3f | `imperium` | Invest `kem:3` |
| H3g | `grand_councilor`, 3 Prestige | Public service with `charisma` and 2 boosts: 81%, against 69% for `foresight` with its one Apprenti |
| H3h | G7a | Hold the vote |
| H3i | G7b; then G7b with 0 unused Influence | Invest `aedilis:3`; then court `vendex` with 2 boosts |
| H3j | `imperium`, 1 in `roth`, `legions_unpaid` on the table | Take it, paying the arrears: 3.6 - 1.2 - 0.5 = 1.9 |
| H3k | `canto_magica`, event `sealed_granary` at `diplomacy` | Decline. The best is Potence with no boosts: 0.5 * 0.85 - 0.5 * 0.6 = 0.125 |
| H3l | `grand_councilor`, event `child_from_lothren` at `diplomacy` | Answer with Charisma and no boosts: 0.5 * (0.6 + 1.2) = 0.9 |
| H3m | Step `council`, motion `vault`, `canto_magica` | Vote `against`: 0.4 - 0.9 is below 0 |
| H3n | Step `council`, motion `archive`, 2 Evidence on `vendex`; the same in season 2 | Censure of `vendex`; then vote `for` the motion |
| H3o | Step `stance`: Scrutiny 4; `canto_magica` with a foundation; `imperium`; `imperium` with every Regard 0 | `respite` with gift `resources`; `studious`; `guarded`; `wary` |
| H3p | Step `delegate`: `canto_magica`; `imperium`; 0 Apprenti | `aether`; `resources`; skip |

### H4. The random player: every decision

It has a generator of its own, never the game's. "One of" means each with the same chance: one call to `randi_range(0, size - 1)` on the choices in the order listed. Only available choices are in a list.

| Decision | Choice |
|---|---|
| Name | Types nothing |
| Origin, each scene, Order | One of those offered |
| Agenda | The one being measured |
| Council, Censure | One of: none, and each Censure available. If one is brought, it goes on to sway |
| Council, sway | One of: stop, and each sway available. Repeated until it stops or none is available |
| Council, vote | One of `for`, `against`, `abstain` |
| Tribunal | Sways as above, then lets the votes be counted |
| Event | One of: decline, and each approach that can be paid for. Then boosts as below |
| Delegate | One of: skip, and each option available |
| Actions | One of the actions in A1 of `season-and-stances.md` that have an available choice; then one of its available choices; then boosts as below. It ends the actions only when none is left or nothing is available |
| Boosts, for any roll | One of the numbers from 0 to those available |
| Stance | One of the five. For `respite`, then one of the two gifts |

**Tests:**

| | Do | Expect |
|---|---|---|
| H4a | 1,000 answers at step `stance` from one generator with seed 1 | Each Stance between 150 and 250 times |
| H4b | N, 1,000 first actions | `invest` is not chosen more than twice as often as `gather`, though it has more choices |
| H4c | The same seed for the game and the player, twice | The same game |

### H5. The run of 500 games

For each of the four Agendas and each of the two players: 500 games. 4,000 in all.

**Seeds.**

1. For each Agenda, try game seeds 1, 2, 3 and so on. The offer depends on the seed alone (G1c), so a seed is used if that Agenda is offered, and otherwise passed over. Nothing is forced, and every game is one that a person could have had.
2. Stop at 500 games. About 1,000 seeds are needed. If 3,000 do not give 500, the run fails.
3. Both players use the same 500 seeds for an Agenda.
4. The random player's generator has the game's seed plus 1,000,000.

So two runs on the same code print the same.

**What is printed.** One line for each player and Agenda, eight in all, the sensible player first, Agendas in table order:

```
player    agenda           games  completed  seated  rival   expelled  season  steps  rivals done  seeds
sensible  canto_magica       500      00.0%   00.0%  00.0%      00.0%     0.0    0.0          0.0  1-0000
```

| Column | Contents |
|---|---|
| `completed`, `seated`, `rival`, `expelled` | the share of games with the ending `agenda_completed`, `time_up_seated`, `time_up_rival`, `expelled`. They add up to 100%, apart from rounding |
| `season` | the mean season in which it was completed, over those games, or `-` if there were none |
| `steps` | the mean steps done at the end, over all games |
| `rivals done` | the mean number of rivals who finished |
| `seeds` | the first and last seed used |

**What makes it fail.** Any of these, in any game:

- A script error, or a command that answers with a reason: both players choose only from what is available.
- A game that is not over after 300 commands, or has no ending, or has one that is not among the four.
- After any command: a Background outside 0 to 10, more busy Apprenti than there are, Scrutiny outside 0 to 6, Regard outside -3 to 3, Influence in an arena outside 0 to 10, a plan outside 0 to 5, or unused Influence or actions left below 0.
- Steps done that fall, rise by more than 1 in a season, or are more than the Agenda has. An advance logged twice in a season, or without its foundation.
- An offer that is not one of each kind, or four Agendas that are not held by four different magi.
- The first 10 games of each of the eight sets, played a second time, that do not end in an equal `snapshot()`.
- Fewer than 500 games found for an Agenda.

A failure stops the run and names the player, Agenda, seed, season, step and last command, so that it can be repeated.

**What does not make it fail: how often anyone succeeds.** Success rates are printed for the owner to read, and no value is required. Not even 0% fails the test. That each Agenda can be completed is shown by G8 and not by this.

**Results.** These are added here by a later spec order, once the run exists:

| Completed | Sensible player | Random player |
|---|---|---|
| `canto_magica` | PENDING: after order for the 500-game run | PENDING: after order for the 500-game run |
| `forbidden_arts` | PENDING: after order for the 500-game run | PENDING: after order for the 500-game run |
| `imperium` | PENDING: after order for the 500-game run | PENDING: after order for the 500-game run |
| `grand_councilor` | PENDING: after order for the 500-game run | PENDING: after order for the 500-game run |

They will differ from the table in `hub/decisions.md`, which comes from the simulation and its simpler rules.

**Tests of the run itself:**

| | Do | Expect |
|---|---|---|
| H5a | Run it with 5 games in place of 500, twice | Eight lines, equal both times |
| H5b | Run it with 5 games and a player that always sends `dance` | It fails, and names the seed and the command |
| H5c | Run it with 5 games, with Scrutiny set to 7 after one command | It fails, and names the limit |

## Numbers in `scripts/sim/balance.gd`

The names are suggestions; the values are not.

| Constant | Value |
|---|---|
| `AGENDAS` | by id: the foundation's numbers, traits, price, step Scrutiny and number of steps of the table of Agendas |
| `CANTO_ORDERS`, `CANTO_INFLUENCE` | 2, 2 |
| `FORBIDDEN_INFLUENCE` | 3 |
| `IMPERIUM_INFLUENCE` | 4 |
| `COUNCILOR_PRESTIGE` | 4 |
| `AGENDA_STEP_DIFFICULTY`, `AGENDA_CULMINATION_DIFFICULTY` | 2, 4 |
| `AGENDA_STEP_PRICE` | 1 |
| `FORBIDDEN_STEP_SCRUTINY` | 2 |
| `AGENDA_STEPS`, `COUNCILOR_STEPS` | 4, 4 |
| `CULMINATION_FAIL_SCRUTINY` | 1 |
| `COUNCILOR_VOTES_NEEDED` | 5 |
| `COUNCILOR_REGARD_FOR` (this or higher), `COUNCILOR_REGARD_AGAINST` (below this) | 2, 0 |
| `COUNCILOR_FAIL_PRESTIGE` | -1 |

`CULMINATION_BOOST_LIMIT`, 3, is in `dice-and-boosts.md`. The numbers of the headless players are in their own files and not here.

**Test:** the constants have these values.

## Code

`RefCounted` classes in `scripts/sim/`, with no scene. Suggested files:

- `agenda.gd`: G1 to G10. It asks the arenas for Influence, `votes.gd` for the count, and the dice for the roll. One function draws the dice and calls another that takes a result and applies it, so that a test can give faces.
- `agenda_data.gd`: loads and checks the file.

In `tests/`: `players/sensible.gd`, `players/random.gd`, and `test_full_games.gd`, which the ordinary test command runs. The number of games is a constant at its top.

The interface shows the offer, `view()` and the action's entries, and works out no foundation, count or reason itself.

## Cover of `hub/decisions.md`, Agendas

| Decision | Here |
|---|---|
| One Scholarly and one Actuative at random; the player picks one | G1 |
| Four in Stage 1; the other three to the rivals at random, one each | G2 |
| A foundation in place whenever it is advanced | G3 |
| A Work of several steps and a culmination; once a season, culmination included | G4, G5, G6 |
| Costs are paid whether or not the roll succeeds | G5 |
| Canto Magica: kind; foundation; step; 4 steps; culmination; arenas | table; G3a to G3d; G5a to G5c; G8a; G6; D2 |
| Forbidden Arts: the same | table; G3e, G3f; G5d, G5k to G5m; G8b; G6; D2 |
| Imperium: the same | table; G3g to G3i; G5e, G5f, G5n, G5o; G8c; G6; D2 |
| Grand Councilor: the same | table; G3j; G5g, G5p; G8d; G7; D2 |
| What each Agenda is | D2 |
| 3 boosts for a culmination; 1 Scrutiny and again next season if it fails | G6 |
| The vote: 5 for, more for than against; Regard 2 and below 0; no swaying; 1 Prestige if it fails | G7 |
| From Actions: Further your Agenda, once a season | G4, G9 |
| From Rivals: a second vote for a finished rival | G7c, G7d |
| From Working decisions: data in JSON, numbers in `balance.gd`, secrets | D1; Numbers; G2, G10 |

## Open questions

Each has a default, used above. None stops the work.

1. **When is the offer made?** Default: after the Order is chosen, before season 1. The player therefore picks an Order without knowing the Agendas.
2. **Must Imperium be built in one region?** Default: no. Any region with 4 will do at each advance, and no region is ever named as the target. Fixing it at the first step would be stricter and closer to the story.
3. **Is Imperium's trait chosen once or each time?** Default: each time.
4. **Must the player lead where the foundation is?** Default: no, the amount is enough, even with a rival above them.
5. **What becomes of the steps when a foundation is lost?** Default: they are kept.
6. **Does a culmination have a price?** Default: no, only boosts. The owner's table gives none. So Forbidden Arts' last door costs no Scrutiny unless it fails.
7. **When does Forbidden Arts' Scrutiny come?** Default: with the price, before the roll, as in the simulation.
8. **Does a failed vote also give 1 Scrutiny?** Default: no. That is read as the price of failing a culmination roll, and 1 Prestige as that of failing the vote.
9. **Can a vote that is sure to fail be held?** Default: yes, as a roll with a chance of 0 can be made. The player is shown the count first.
10. **Does the player's own Order have to vote for?** Default: yes, and the player is not asked.
11. **Does the vote count as voting with a rival** for next season's leans? Default: no.
12. **Where are an Agenda's numbers?** Default: in `balance.gd` and not in the JSON, as this order asks. Motions have theirs in the JSON. An Agenda needs code for its foundation in any case.
13. **Should the sensible player be built for its Agenda?** Default: no. It has the same origin and Order every time, since the offer comes later. The simulation gave each Agenda the best Order for it. Ordo Indago helps the two magic Agendas and does nothing for the other two.
14. **May the headless players use the Agenda being measured to skip seeds?** Default: yes. A game where it is not offered is not played.
15. **The worths in H2** are estimates, most of them from the simulation. They decide only how well the sensible player plays.
16. **The texts in D2** are new, and the owner may rewrite any of them.
17. **Grand Councilor was too easy.** With 2 steps and 4 votes the sensible player completed it in 98.8% of 500 games. Settled by the owner on 2027-01-01 after playing: 4 steps, and 5 votes needed.

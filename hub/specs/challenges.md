# Challenges and their data format

How a challenge is drawn, answered and resolved, and the data format that lets a
new one be added with no new code. The authority is `hub/decisions.md`
(Challenges; The season, in order; Actions, Take an opportunity), which wins over
this file. The data is `hub/reference/challenges.json`; its readable form is
`hub/reference/stage-1-challenges.md`.

Rules owned by other specs, and only named here:

| Rule | Spec |
|---|---|
| Dice pools, boosts, chances, previews, results, how a chance is written | `dice-and-boosts.md` |
| The steps of a season, Stance dice, the list of actions and its general reasons, `snapshot()`, `view()`, the log | `season-and-stances.md` |
| Gaining, losing and paying Backgrounds; free and busy Apprenti; an Order's bonus; display names and tokens | `wizard-and-origins.md` |
| The arenas, limits of Influence, direct changes, leading and its dice | `arenas-and-influence.md` |
| Regard and Evidence, their limits, what Evidence teaches, who likes the player least | `rivals.md` |
| Limits of Scrutiny, Backlash, tribunals | `scrutiny-and-tribunals.md` |
| Layout and wording | `play-screen.md` |

## What the player sees and does

1. Each season one challenge arrives: a title, a few lines of text, a place, and two or three approaches.
2. An **event** is happening now. The player answers it with one approach, for 1 action, or declines it for nothing.
3. An **opportunity** goes on the table and stays for three seasons, this one included. The player can take it for 1 action in the action step of any of them, or let it pass.
4. Every approach shows its chance and where the dice come from, its full price, and what success and failure bring. One that cannot be paid for is shown with what is missing, and cannot be chosen.
5. The player chooses an approach and how many boosts to add, and commits. They see the dice, the text of the outcome, and every number that changed.

A challenge that has been drawn does not come again in the same game.

## Terms

- **Drawn:** has arrived in this game, whatever happened to it afterwards.
- **On the table:** an opportunity that has arrived and has been neither taken nor lost.
- **Shared cost:** the challenge's own `cost`, paid whichever approach is chosen.
- **Price:** the shared cost and the approach's `cost` added together, apart from the action and any boosts.
- **Approach number:** the place of an approach in its challenge, counting from 0. `legions_unpaid:0` is the first approach of `legions_unpaid`. Approaches have no id in the data.
- **The place:** the arena in which the challenge's Influence changes (H7).
- **The rival concerned:** the one whose Regard or Evidence changes (H7).

## The fixture

Tests are headless. They use fixture **K** and change only what they name.

**Fixture K.** Season 2, 3 actions left, 3 unused Influence, Stance `wary`. Order `ars`. Potence, Charisma and Foresight 3, so Magery 3. 3 Æther, 2 Allies, 1 Apprenti (free), 2 Prestige, 2 Resources. Scrutiny 2. Lasting income 0. The player has 2 Influence in `ars` and none elsewhere. Each rival has 2 in their own Order and none elsewhere. Regard: `verum` 1, `vendex` -1, `rutilis` 0. `vendex` has the Agenda `grand_councilor`. Every Evidence and plan is 0. Nothing is on the table.

- **"K with" an opportunity:** all twelve challenges are marked as drawn, that one is on the table with 3 seasons left, and the step is `actions`.
- **"K with" an event:** all twelve are marked as drawn, that event waits for an answer, and the step is `diplomacy`.
- **Given dice.** The work is split in two (see Code): one part draws, the other takes faces and applies the rules. Unless a test gives faces, a **success** has every die at 4 and a **failure** every die at 2, so there is no Backlash. No generator is needed.
- Where a test needs the generator, a seed is found as in `dice-and-boosts.md` R9.

## Rules

### H1. Drawing

When step 3 begins, one challenge is drawn from those not yet drawn. It is one call to `randi_range(0, size - 1)` on the challenges left, in the order of the data file. The call is made even when one is left.

- It is marked as drawn at once. It is never drawn again, whether it is answered, declined, taken, lost or still on the table.
- Events and opportunities are in the same pool. Nothing balances them.
- All challenges can be drawn in any season, whatever the player's Order, numbers or Agenda.
- A season with a tribunal has its challenge too, unless the player was expelled.
- If none is left, nothing is drawn from the generator and the game goes on to step `delegate`. With eight seasons and twelve challenges this cannot happen in play.

**Tests:**

| | Do | Expect |
|---|---|---|
| H1a | K at the start of step `diplomacy`, none drawn, seed 1. On a second generator with seed 1, call `randi_range(0, 11)` | The challenge is the one at that place in the file, counting from 0. Both generators have the same `state` |
| H1b | On the challenge rules alone, with none drawn, draw twelve times, declining each event | Twelve different ids. The sizes used are 12, 11, 10 and so on to 1 |
| H1c | H1b with seeds 1 to 200, looking at the first draw only | Every one of the twelve occurs at least once |
| H1d | K at the start of step `diplomacy`, all drawn | Step `delegate`, 3 actions left, the generator's `state` unchanged |
| H1e | Play 100 whole games, seeds 1 to 100, with commands picked at random from those available by another generator | No id is drawn twice in a game. One is drawn in every season that reached step 3 |

### H2. Events

An event waits in step `diplomacy` until it is answered or declined. It cannot be kept for later.

- **Answer:** the player commits to one approach. It costs 1 action and is resolved as in H5. Then step `delegate` begins.
- **Decline:** costs nothing, changes no number and rolls nothing. Then step `delegate` begins. Declining is always possible.
- The choices are listed in this order: each approach in the order of the data, then decline.
- **When no approach can be paid for,** the event is still shown, with every approach unavailable and the reason. The step does not skip itself: the player has to decline, which costs nothing. In the Stage 1 data every event has an approach with no price, so this needs new data.
- Only one approach can be tried. A failure does not open the others.

**Tests:**

| | Do | Expect |
|---|---|---|
| H2a | K with `sealed_granary`: decline | Every number of the wizard, arenas and rivals as before. 3 actions left. Step `delegate`. `state` unchanged |
| H2b | K with `reality_snaps_back`: answer with approach 1 | 2 actions left, 1 Resource, Scrutiny 1, step `delegate` |
| H2c | K with `sealed_granary`: answer with approach 1, a failure; then answer again with approach 0 | Apprenti 0, 2 actions left. The second is refused with `wrong_step` |
| H2d | K with the event `test_bridge` of D5 and 0 unused Influence | Both approaches unavailable with `cannot_pay`, `missing` `{"influence": 1}`. Still step `diplomacy`. Declining is accepted, 3 actions left |
| H2e | K with `sealed_granary`: answer with approach 2, with -1, and then with an approach of `ocelot_contract` | Each refused with `unknown`; the state is unchanged |
| H2f | For each of the six shipped events, K with 0 in every Background and 0 unused Influence | At least one approach is available |

### H3. Opportunities

Drawing an opportunity puts it on the table, and step `delegate` begins at once. It costs nothing until it is taken.

**How long it stays.** On arrival it has 3 seasons left, or as many as the game has left if that is fewer: 2 in season 7 and 1 in season 8. This season counts as one. At the end of every season, in the place given by `season-and-stances.md` S6, the number falls by 1, and at 0 the opportunity leaves.

| Arrives in season | Can be taken in step 5 of seasons | Leaves at the end of season |
|---|---|---|
| 1 | 1, 2, 3 | 3 |
| 6 | 6, 7, 8 | 8 |
| 7 | 7, 8 | 8 |
| 8 | 8 | 8 |

- **Taken:** it leaves the table the moment the player commits, before anything is paid. It is gone whether the roll succeeds or fails.
- **Lost:** leaving at the end of a season has no penalty.
- At most three are on the table at once, in the order they arrived. They cannot be declined or sent away.
- It is taken with the action `take_opportunity`, only in step `actions`, and as many may be taken in a season as there are actions. One that arrived this season can be taken this season.
- Nothing about it is fixed when it arrives. Prices, chances and the rival concerned are worked out when they are read and again when the player commits.

**Tests:**

| | Do | Expect |
|---|---|---|
| H3a | K with `alisei_ledger` (3 left): play on to seasons 3, 4 and 5 without taking it | At step `actions` of season 3 it has 2 left, of season 4 it has 1, and both approaches are on the list each time. In season 5 it is not there. No number changed because of it |
| H3b | H3a, looking at the log of season 4 | `challenge_lost` comes after the entry for unused Influence and is the last of that season |
| H3c | On arrival in season 6, 7 and 8 | 3, 2 and 1 seasons left |
| H3d | K with `vault_of_vendex`: take approach 0, a failure; then take it again | Off the table. The second is refused with `unknown`. It is still marked as drawn |
| H3e | K with `legions_unpaid`, and `koinon_price` put on the table after it: take `legions_unpaid:0`, and read the list | 2 actions left; only `koinon_price` is on the table, and its approach 0 is unavailable with `cannot_pay`: 1 unused Influence is enough, but there are 0 Resources |
| H3f | K at the start of step `diplomacy`, all drawn except `legions_unpaid` | Step `delegate`, 3 actions left, `legions_unpaid` on the table with 3 left |
| H3g | H3f, then skip delegating and take `legions_unpaid:0` | Accepted in the season it arrived |
| H3h | K with `legions_unpaid` at step `delegate` and at step `stance`: take approach 0 | Refused with `wrong_step` each time |

### H4. The price, and whether it can be paid

The price is the shared cost plus the approach's cost. If both name the same thing, the amounts are added.

- `influence` in a cost is **unused** Influence. Influence in an arena pays for nothing, and what is paid does not go into the place.
- The player can pay if they have all of it. Exactly enough is enough. It is paid in full or not at all.
- **Something spent as a cost cannot also be used as a boost.** The price is set aside first, and only what is left can boost (`dice-and-boosts.md` R5). One Ally cannot be both the price of "Ask the right Journeyman" and a die on its roll.
- What a success would give cannot pay for the attempt.

After the general reasons in `season-and-stances.md` A2, an approach is unavailable with **`cannot_pay`** if the price cannot be paid. The entry says what is `missing`: each thing of which there is too little, and by how much. That is the only reason of its own. In particular:

- An approach with a chance of 0 can be chosen. It is shown as `0%`.
- An approach whose success would gain nothing, because a number is at its limit, can be chosen. The player is shown that first (H10).

For an event the general reasons are used in the same order: `game_over`, `wrong_step`, `unknown`, `no_actions`. An impossible number of boosts is refused last, with `bad_boosts`. Refusing changes nothing and draws nothing.

**Tests:**

| | Do | Expect |
|---|---|---|
| H4a | K with `ithgar_restrictions`, 2 unused Influence: read the list | All three approaches unavailable with `cannot_pay`. `missing` `{"influence": 1}` each time |
| H4b | K with `ithgar_restrictions`, 1 unused Influence, 0 Æther, 1 Ally: read approach 1 | `missing` `{"influence": 2, "aether": 1}` |
| H4c | K with `ithgar_restrictions`, 3 unused Influence, 1 Ally, 1 Æther: take approach 1 with 0 boosts | Accepted. After a failure: 0 unused Influence, 0 Allies, 0 Æther, 1 Resource, Scrutiny 3 |
| H4d | K with `device_of_ars`: read approach 0 with 2 Allies; with 1; with 0 | 1 boost available; none, `needed_for_price`; unavailable with `cannot_pay`, `missing` `{"allies": 1}` |
| H4e | K with `device_of_ars`, 1 Ally: take approach 0 with 1 boost | Refused with `bad_boosts`; 1 Ally, 3 actions left, still on the table |
| H4f | A copy of the data where `vault_of_vendex` has the shared cost `{"influence": 2, "aether": 1}`; K with it: read approach 2 | `price` `{"influence": 2, "aether": 2}`. With 3 Æther 1 boost is available; with 1 Æther `missing` is `{"aether": 1}` |
| H4g | K with `legions_unpaid`, 0 unused Influence, 5 in `roth` | `cannot_pay`, `missing` `{"influence": 2}` |
| H4h | K with `legions_unpaid`, 0 actions left, 0 unused Influence | `no_actions`, not `cannot_pay` |
| H4i | K with `ithgar_restrictions`, 0 Allies: read approach 2 | Available. 3 dice against difficulty 5, chance 0 |

### H5. The order of resolution

Once the player commits to an approach and a number of boosts:

1. **Check.** The general reasons, then the price, then the boosts. If anything is wrong, the command is refused and nothing below happens.
2. **Action.** Actions left falls by 1. An opportunity leaves the table. The rival concerned is settled (H7).
3. **Price.** The shared cost is paid, then the approach's cost, each in the order written in the data.
4. **Boosts** are paid.
5. **Roll.** The dice are rolled. Then Backlash, if any, is applied.
6. **Effects.** The success or the failure is applied, in the order written in the data. Each change is held to its limit before the next.
7. **Text.** The outcome is reported, and the interface shows `success_text` or `failure_text` with the dice and the changes.

- The action, the price and the boosts are gone whether or not the roll succeeds.
- The player can back out at any time before committing, for nothing.
- Everything happens within one command. Showing the text is not a step: the rules do not wait for the player to have read it.
- Backlash can come with a success. Both are applied.
- Scrutiny of 5 or more does nothing at this moment. What follows from it is in `scrutiny-and-tribunals.md`.

**Tests:**

| | Do | Expect |
|---|---|---|
| H5a | K with `vault_of_vendex`: take approach 2 with 2 boosts, dice `[4, 4, 4, 1, 1]` | Success with Backlash. Æther 3 to 2 to 0, then to 5. Scrutiny 2 to 3 by Backlash, then to 4. Log in that order |
| H5b | The same with dice `[1, 1, 2, 2, 2]` | Failure with Backlash. Æther 0. Scrutiny 3, then 5. Still step `actions`, and no tribunal |
| H5c | K with `ithgar_restrictions` and 3 Allies: take approach 2 with 3 boosts, a failure | Allies 3 to 0, then the loss of 1 has `due` -1 and `amount` 0 |
| H5d | K with `legions_unpaid`: read every approach, then end the actions | Nothing was paid. It is still on the table |
| H5e | Both worked resolutions below | Every number and every log entry as given there |

### H6. Approaches with a roll and without

**With a roll.** An ordinary roll of `trait` against `difficulty`. The modifiers are those of every roll the player makes: Order, Stance, arena, in that order. The challenge itself adds none. A lead gained by the outcome does not help the roll that gained it.

**Without a roll.** `trait` is `none`. There are no dice, no boosts and no Backlash, and nothing is drawn. If the price can be paid, the success always happens. It costs 1 action like any other.

**The limit on boosts** is the usual one, unless the approach has `boost_limit`. Then that number is used in its place and not added to it. In the Stage 1 data one approach has it: `ithgar_restrictions:2`, "Seek an audience with the King", with 5. So up to 5 Allies can be used there, if the player has them.

**Tests:**

| | Do | Expect |
|---|---|---|
| H6a | K with `legions_unpaid`: take approach 0 | Success. `state` unchanged, no `roll` in the log |
| H6b | The same with 1 boost | Refused with `bad_boosts`; still on the table |
| H6c | K with `ithgar_restrictions` and 7 Allies: read approach 2 | 5 boosts available, 3 to 8 dice. Chance 0 with no boosts, 93/256 (`36%`) with 5 |
| H6d | The same with 4 Allies; then approach 2 with 7 Allies and 6 boosts | 4 boosts available; refused with `bad_boosts` |
| H6e | K with `legions_unpaid`, 5 Allies: read approach 1 | 2 boosts available |
| H6f | K with `sealed_granary`, Order `indago`, Stance `studious`: read approach 0 | Parts `magery` 3, `order:indago` 1, `stance:studious` 1. 5 dice, difficulty 2, 26/32 |
| H6g | K with `legions_unpaid`, Stance `aggressive`: read approaches 1 and 2 | 2 dice and 4 dice |
| H6h | K with `reality_snaps_back`, Stance `wary`: read approach 2 | 3 dice: Wary's dice are only for Assess |

### H7. Where, and who

**The place** comes from the challenge's `arena`. It is one of the twelve arena ids, or one of two values that are not arena ids:

| `arena` | The place |
|---|---|
| `kem`, `roth`, `ithgar`, `koinon`, `ocelots`, `alisei`, `indago`, `verum`, `ars`, `vendex`, `aedilis`, `rutilis` | that arena |
| `own_order` | the arena of the player's own Order: `indago`, `ars` or `aedilis` |
| `rival` | also the arena of the player's own Order. It also says that the challenge is about one rival, so the rival concerned is shown with the challenge |

The place has two uses: it is shown, and it is where `invest` changes Influence. It gives no dice and makes nothing contested.

**The rival concerned.** No challenge names a rival. Regard and Evidence always go to **the rival who likes the player least**: the lowest Regard, and on a tie the first of `verum`, `vendex`, `rutilis` (`rivals.md` V2). Finished rivals count.

- This holds for every challenge, whatever its `arena`. `koinon_price` is set in `koinon`, and its Evidence is about that rival.
- It is not the rival who leads the place, nor the one whose Order it is.
- It is settled when the player commits, before any effect. All effects of one approach go to the same rival, even if the first changes who is lowest.

**Tests:**

| | Do | Expect |
|---|---|---|
| H7a | K with `test_bridge` (D5): answer with approach 0, a success. Repeat with Order `indago` and with `aedilis`, the player having 2 in that Order | 4 in the player's own Order each time, and the other arenas unchanged |
| H7b | K with `colleague_dines`: read it | Place `ars`, rival concerned `vendex` |
| H7c | K with `colleague_dines`: approach 0, a success. Repeat with Regard 0, 0, 0; with 1, -2, -2; with -1, 2, -1; with -1, 0, 1 and `verum` finished | `vendex` -1 to 1; `verum` 0 to 2; `vendex` -2 to 0; `verum` -1 to 1; `verum` -1 to 1. Only that rival changes |
| H7d | K with `koinon_price`, `verum` with 5 in `koinon`: take approach 0 | Evidence 1 on `vendex`, 0 on `verum` |
| H7e | K with `koinon_price`; then court `vendex` with a success, twice; then take approach 0 | Regard 1, 1, 0 before it is taken. Evidence 1 on `rutilis` |
| H7f | K with `test_bridge`: answer with approach 1 | `vendex` Regard -1 to 2, and then Evidence 1 on `vendex`, though `rutilis` is now lowest |

### H8. What each effect does

`success` and `failure` use the same keys. These are all there are:

| Key | Meaning | Above the limit | Below the limit |
|---|---|---|---|
| `aether`, `allies`, `prestige`, `resources` | The player gains that many, or loses them if negative | Stops at 10; the rest is lost | Stops at 0; the rest is forgiven |
| `apprenti` | The same. New ones arrive free; free ones are lost first | Stops at 10 | Stops at 0 |
| `scrutiny` | The player's Scrutiny changes | Stops at its maximum, 6 | Stops at 0 |
| `invest` | The player's Influence **in the place** changes | Stops at 10; the rest is lost | Stops at 0; the rest is forgiven |
| `clue` | The player gains that much Evidence on the rival concerned, and learns what it teaches | No maximum | Never negative |
| `regard` | Regard of the rival concerned changes | Stops at 3 | Stops at -3 |
| `aether_income` | The player gains that much Æther in every later Income (H9) | No maximum | Never negative |

- An empty object, `{}`, changes nothing. The text is still shown.
- **`invest` is not an investment.** The name is from the data. It is a direct change (`arenas-and-influence.md` R5): never contested, no roll against a rival, no loss of Regard, and it does not come from unused Influence. It happens in full, whoever is stronger there. Only the limits of 0 and 10 hold.
- Nothing is given or taken elsewhere in place of what does not fit, and it is not saved for later.
- A loss is not a price. It never makes an approach unavailable.
- No effect gives or takes unused Influence, actions or traits.

**Tests:**

| | Do | Expect |
|---|---|---|
| H8a | K with `vault_of_vendex`, 9 Æther: take approach 2, a success | 8 after the price, then 10; `due` 5, `amount` 2 |
| H8b | K with `ithgar_restrictions`, 8 in `ithgar`: approach 2 with 2 boosts, a success. Repeat with 2 in `ithgar` and a failure | 10, `due` 6, `amount` 2. Then 0, `due` -4, `amount` -2 |
| H8c | K with `legions_unpaid`, `rutilis` with 5 in `roth`: take approach 0 | Player 4, `rutilis` 5 in `roth`. No dice; Regard of `rutilis` still 0 |
| H8d | K with `master_and_apprentice`, 0 Prestige: approach 1 with 1 boost, a failure | The one Apprenti was busy and is lost: 0, with 0 busy. Prestige 0, `amount` 0 |
| H8e | K with `master_and_apprentice`, 10 Allies and 10 Apprenti: approach 0, a success | 10 and 10; both entries have `due` 1, `amount` 0 |
| H8f | K with `vault_of_vendex`, Scrutiny 5: approach 2, a failure | Scrutiny 6, `due` 2, `amount` 1 |
| H8g | K with `reality_snaps_back`, Scrutiny 0: approach 1 | Accepted. 1 Resource, Scrutiny 0, `due` -1, `amount` 0 |
| H8h | K with `colleague_dines`, Regard 3, 2, 3: approach 0, a success. Repeat with -3, -3, -3 and a failure | `vendex` 3, `due` 2, `amount` 1. Then `verum` -3, `due` -1, `amount` 0 |
| H8i | K with `ocelot_contract`: approach 2, a success | Evidence 1 on `vendex`; the player learns that the Agenda is Actuative |
| H8j | K with `colleague_dines`, `vendex` finished: approach 1, a success | Evidence 1 on `vendex`, and nothing is learned |

### H9. Lasting income

`aether_income` raises one number, which starts at 0. In every later Income the player gains that much Æther, in the place given by `season-and-stances.md` S3.

- The first arrives at the next Income. Nothing arrives at the moment of success.
- It lasts for the rest of the game. Nothing in Stage 1 lowers it.
- Several sources add up to one number and one gain.
- At 10 Æther the gain is lost, like any other.
- In season 8 it brings nothing, since there is no later Income. The approach can still be chosen.
- The gain is not the Gather action, so Ordo Ars adds nothing to it.

**Tests:**

| | Do | Expect |
|---|---|---|
| H9a | K with `device_of_ars`: approach 0, a success. Play on with `wary` and no other Æther through two Incomes | Æther 3 at once, lasting income 1. Then 5, then 7 |
| H9b | H9a with 10 Æther before the next Income | 10. The entry with `why` `aether_income` has `due` 1, `amount` 0 |
| H9c | K with `device_of_ars`: approach 0, a failure; then an Income | Lasting income 0, 4 Æther, no entry with `why` `aether_income` |
| H9d | K with lasting income 2, and `device_of_ars`: approach 0, a success | 3 |

### H10. What is shown before committing

Each challenge that waits or is on the table can be read, with:

| Field | Contents |
|---|---|
| `id`, `kind` | as in the data. The interface finds title and text with the id |
| `place` | the arena's id, never `own_order` or `rival` |
| `rival` | the rival concerned if `arena` is `rival`, otherwise `""` |
| `seasons_left` | for an opportunity, this season included. 0 for an event |
| `cost` | the shared cost |

Each approach has one entry, in the form of `season-and-stances.md` A2. For an opportunity the entries are in the list of actions under `take_opportunity`, in the order of the table and then of the data. For an event they are in a list of their own, with the id `answer_event`, and a last entry `decline_event`, whose `choice` is `""`.

| Field | Contents |
|---|---|
| `id`, `available`, `reason` | as in A2, with `cannot_pay` from H4 |
| `choice` | `<challenge>:<approach number>`, such as `legions_unpaid:1` |
| `missing` | H4. Filled in whenever the price cannot be paid, even if another reason comes first. Otherwise `{}` |
| `price` | the whole price, added together. The action is not in it |
| `preview` | with a roll: as in `dice-and-boosts.md` R8, with this `price`, and `on_success` and `on_failure` copied from the data. It has the dice by source, the boosts available or why there are none, and the chance and the chance of Backlash for each number of boosts |
| `gives`, `after` | without a roll: `gives` is the `success` of the data. `after` is the number left of each thing in the price and then in `gives`, by id. `influence` is unused Influence, `invest` the player's Influence in the place, `clue` the Evidence and `regard` the Regard of the rival concerned |
| `outcomes` | one item for each number of boosts, from 0. Each has `success` and `failure`: the changes in order. Without a roll there is one item, with `success` only |

- **A change in `outcomes`** has the fields `who`, `what`, `where`, `before`, `after`, `amount` and `due` of a `change` in the log. It starts from the numbers after the price and those boosts are paid, so the player sees when a gain would be lost to a limit, and which rival is concerned. Backlash is not in it: its chance is shown beside it.
- **An approach that cannot be paid for** has all of this too. For `after` and `outcomes`, what is missing counts as paid and leaves 0.
- What Evidence would teach is not shown. Only the number is.
- **With nothing on the table,** `take_opportunity` has one entry with `choice` `""`. After the general reasons it is unavailable with `none_on_table`. So the action stays in the list. Its `missing` and `price` are `{}`, and it has no preview.
- Reading changes nothing and draws nothing.

What the player must be able to see for every approach, whatever the layout: label, chance and the parts of the dice, price, boosts available, success, failure, and the reason if it cannot be chosen. The success and failure **texts** are not shown until it is resolved.

**Tests:**

| | Do | Expect |
|---|---|---|
| H10a | K with `legions_unpaid`: read `legions_unpaid:1` | Available. `price` `{"influence": 2}`. Parts `charisma` 3; 2 boosts available; chances 1/8, 5/16 and 1/2. `on_success` `{"invest": 4, "allies": 1}`, `on_failure` `{"prestige": -1}`. Success with 0 boosts: `influence` in `roth` 0 to 4, `allies` 2 to 3. With 2 boosts: `allies` 0 to 1. Failure: `prestige` 2 to 1 |
| H10b | K with `legions_unpaid`: read `legions_unpaid:0` | No `preview`. `gives` `{"invest": 4}`, `after` `{"influence": 1, "resources": 0, "invest": 4}` |
| H10c | K with `legions_unpaid`, 1 Resource: read `legions_unpaid:0` | Unavailable, `cannot_pay`, `missing` `{"resources": 1}`. `gives` and `after` as in H10b |
| H10d | K with `colleague_dines`: read it | `place` `ars`, `rival` `vendex`, `seasons_left` 0. Three entries, the last `decline_event`. Approach 0: `regard` of `vendex` -1 to 1, or to -2 |
| H10e | K with `vault_of_vendex`: read `vault_of_vendex:2` | `price` `{"influence": 2, "aether": 1}`; 2 boosts available; 3, 4 and 5 dice with chances 1/8, 5/16 and 1/2, and Backlash 2/27, 19/144 and 763/3888 |
| H10f | K with nothing on the table: read the list, then take `""` | One entry for `take_opportunity`, `none_on_table`. Refused with the same. With 0 actions left: `no_actions` |
| H10g | For every row of "Every approach, both ways", compare `outcomes` with the changes that then happen after the boosts | Equal |
| H10h | Read every entry for all twelve challenges; compare the state before and after | The same, `state` of the generator included |

### H11. State and log

`snapshot()` holds, under `challenges`:

| Field | Contents |
|---|---|
| `drawn` | ids in the order drawn |
| `event` | the id of the event that waits, or `""` |
| `table` | a list of `{id, seasons_left}`, in the order of arrival |
| `aether_income` | H9 |

Nothing here is secret, so `view()` has the same.

The log gets these kinds besides `change` and `roll`. Each has `who` `player`, `why` `challenge:<id>`, and `challenge`, the id:

| `kind` | When | Also has |
|---|---|---|
| `challenge_drawn` | it is drawn | |
| `challenge_declined` | an event is declined | |
| `challenge_done` | the last effect has been applied | `approach`, its number, and `success`. Without a roll `success` is true |
| `challenge_lost` | an opportunity leaves at the end of a season | |

- All changes and the roll have `why` `challenge:<id>`, the action included, with three exceptions: boosts have `boost:<id>`, Backlash has `backlash`, and the gain each season in H9 has `aether_income`.
- `invest` is logged as `what` `influence` with `where` the place. `clue` is logged as `evidence` and `regard` as `regard`, both with `who` the rival.
- The interface finds the text of the outcome from `challenge_done`. The log itself holds no text.

**Tests:**

| | Do | Expect |
|---|---|---|
| H11a | K with `legions_unpaid`: approach 1 with 1 boost, a success | In order: `actions` 3 to 2; `influence` 3 to 1; `allies` 2 to 1, `why` `boost:legions_unpaid`; `roll`; `influence` in `roth` 0 to 4; `allies` 1 to 2; `challenge_done` with `approach` 1, `success` true |
| H11b | H2a; H3f | `challenge_declined`, and no `change`; `challenge_drawn`, and no `change` |
| H11c | K with `alisei_ledger`: approach 1, a failure | `actions`, `influence` 3 to 2, `roll`, `challenge_done` with `success` false. No other entry |

## Worked resolutions

### With a roll

`ithgar_restrictions:1`, "Bend a church official's mind": Magery 3. Shared cost 3 Influence, own cost 1 Ally and 1 Æther.

Season 4, step `actions`, Order Indago, Stance Wary. Potence, Charisma and Foresight 3, so Magery 3. The opportunity arrived last season and has 2 seasons left. In Ithgar, `rutilis` has 2. The player leads no arena.

**Shown before committing.** Price: 3 Influence, 1 Ally, 1 Æther, and all of it is there. Dice: Magery 3, Indago +1, so 4. Of 4 Æther, 1 is set aside for the price, and the limit allows 2 of the other 3 as boosts.

| Boosts | Dice | Chance | Backlash |
|---|---|---|---|
| 0 | 4 | 5/16, 31% | 19/144, 13% |
| 1 | 5 | 1/2, 50% | 763/3888, 20% |
| 2 | 6 | 42/64, 66% | 12281/46656, 26% |

Success: +1 Ally, +4 Influence in Ithgar. Failure: -1 Resource, +1 Scrutiny.

**The player commits with 2 boosts.** Dice `[1, 5, 4, 1, 6, 2]`: 3 successes, which is enough, and two 1s, so Backlash.

| | Before | Action | Price | Boosts | Backlash | Effects, after |
|---|---|---|---|---|---|---|
| Actions left | 3 | **2** | 2 | 2 | 2 | 2 |
| Unused Influence | 3 | 3 | **0** | 0 | 0 | 0 |
| Æther | 4 | 4 | **3** | **1** | 1 | 1 |
| Allies | 1 | 1 | **0** | 0 | 0 | **1** |
| Scrutiny | 2 | 2 | 2 | 2 | **3** | 3 |
| Player in Ithgar | 1 | 1 | 1 | 1 | 1 | **5** |
| On the table | yes | **no** | no | no | no | no |

Apprenti 1, Prestige 2, Resources 2, `rutilis` in Ithgar 2 and every Regard stay the same. The Influence was not contested. With 5 against 2 the player now leads Ithgar.

**The log:** `actions` 3 to 2; `influence` 3 to 0; `allies` 1 to 0; `aether` 4 to 3; `aether` 3 to 1, `why` `boost:ithgar_restrictions`; `roll`; `scrutiny` 2 to 3, `why` `backlash`; `allies` 0 to 1; `influence` in `ithgar` 1 to 5; `challenge_done` with `approach` 1, `success` true. The rest have `why` `challenge:ithgar_restrictions`.

**Text:** "As soon as you are sure of your privacy, you unleash a powerful spell that bends his mind to your will."

Had it failed without Backlash, for example with `[2, 5, 4, 3, 1, 2]`: 2 actions left, 0 unused Influence, 1 Æther, 0 Allies, 1 Resource, Scrutiny 3, and still 1 in Ithgar.

### Without a roll

`koinon_price:0`, "Buy all three": no roll. Shared cost 1 Influence, own cost 2 Resources.

Season 5, step `actions`, Order Ars. Regard is 0 for `verum` and -1 for both `vendex` and `rutilis`. `vendex` has the Agenda Grand Councilor and 4 Influence in the Koinon. Nothing has been learned about anyone.

**Shown before committing.** Price: 1 Influence and 2 Resources. No roll. Gives +2 Influence in the Koinon and +1 Evidence, about Hesh-Karu: two rivals tie for lowest Regard, and `vendex` is first.

| | Before | After |
|---|---|---|
| Actions left | 2 | **1** |
| Unused Influence | 2 | **1** |
| Resources | 2 | **0** |
| Player in the Koinon | 2 | **4** |
| `vendex` in the Koinon | 4 | 4 |
| Evidence on `vendex` | 0 | **1** |
| Known about `vendex` | nothing | **Actuative** |
| Regard, all three | 0, -1, -1 | 0, -1, -1 |
| On the table | yes | **no** |
| The generator's `state` | | unchanged |

Nothing else changes. At 4 against 4 nobody leads the Koinon. That `vendex` was stronger there made no difference: this is no contest.

**The log:** `actions` 2 to 1; `influence` 2 to 1; `resources` 2 to 0; `influence` in `koinon` 2 to 4; `evidence` of `vendex` 0 to 1; `learned` (`rivals.md` K3) with `value` `actuative`; `challenge_done` with `approach` 0, `success` true. All have `why` `challenge:koinon_price`.

**Text:** "Two are laundry lists. The third is worth the price of the other two."

## Data: `assets/data/challenges.json`

The game loads `assets/data/challenges.json`. A later code order copies it unchanged from `hub/reference/challenges.json`. The game never reads `hub/`.

### D1. The format

UTF-8 JSON: one array of challenges. Their order is the order for H1.

**A challenge:**

| Field | Type | Required | Default | Permitted values and meaning |
|---|---|---|---|---|
| `id` | string | yes | none | `a` to `z`, `0` to `9` and `_`. Unique in the file |
| `title` | string | yes | none | Not empty. Shown |
| `kind` | string | yes | none | `event` or `opportunity` |
| `arena` | string | yes | none | An arena id, `own_order` or `rival` (H7) |
| `source` | string | yes | none | Not empty. Who wrote it: `Garrett` or `Claude` so far. For the writers; not shown, and without effect |
| `cost` | object | yes | none | The shared cost. `{}` for none. Keys in D2 |
| `text` | string | yes | none | Not empty. The situation. Shown |
| `approaches` | array | yes | none | 2 or 3 approaches, in the order shown |

**An approach:**

| Field | Type | Required | Default | Permitted values and meaning |
|---|---|---|---|---|
| `label` | string | yes | none | Not empty. What the player does. Different from the others in the same challenge |
| `trait` | string | yes | none | `potence`, `charisma`, `foresight`, `magery`, or `none` for no roll |
| `difficulty` | whole number | yes | none | 1 or more with a roll. 0 with `none` |
| `cost` | object | yes | none | This approach's own cost. `{}` for none. Keys in D2 |
| `boost_limit` | whole number | no | the usual limit, `BOOST_LIMIT` in `dice-and-boosts.md`, now 2 | 0 to 10. Not permitted with `none` |
| `success` | object | yes | none | Effects. `{}` for none. Keys in D2 |
| `success_text` | string | yes | none | Not empty. Shown after a success |
| `failure` | object | yes | none | Effects. `{}` for none. With `none` it must be `{}` |
| `failure_text` | string | yes | none | Shown after a failure. Not empty with a roll. With `none` it must be `""` |

Only `boost_limit` may be left out. Everything else is written even when it is empty, so that a misspelled field is found.

### D2. Cost and effect keys

Every amount is a whole number. A key with nothing to do is left out and not written as 0.

| Key | In a cost | In `success` and `failure` | Meaning |
|---|---|---|---|
| `influence` | 1 to 10 | not permitted | Unused Influence, paid (H4) |
| `aether`, `allies`, `prestige`, `resources` | 1 to 10 | -10 to 10, not 0 | The Background, paid (H4); gained or lost (H8) |
| `apprenti` | not permitted | -10 to 10, not 0 | H8. Apprenti are never paid (`wizard-and-origins.md` W4) |
| `scrutiny` | not permitted | -10 to 10, not 0 | H8 |
| `invest` | not permitted | -10 to 10, not 0 | Influence in the place, by a direct change (H8) |
| `clue` | not permitted | 1 to 10 | Evidence on the rival concerned (H7, H8) |
| `regard` | not permitted | -10 to 10, not 0 | Regard of the rival concerned (H7, H8) |
| `aether_income` | not permitted | 1 to 10 | Æther in every later Income (H9) |

- A cost is written as a positive number and is taken. A loss in an effect is written as a negative number.
- `influence` and `invest` are different things. The first is unused and is paid; the second is in an arena and is a result.
- The Stage 1 data uses `influence` only in shared costs, and only `aether`, `allies` and `resources` in an approach's cost. `prestige` is permitted as a cost, and is not used yet.
- The order of the keys is the order in which they are paid or applied.

### D3. Text

What the player reads is the text of the file. A name in `title`, `text`, `label`, `success_text` or `failure_text` may be written as a token, such as `{roth}`, as in `wizard-and-origins.md` D3. The Stage 1 file has no tokens and no braces: its names are written out, and it is copied as it is. See open question 1.

The words for costs and effects, such as "+1 Prestige", are made by the interface from the numbers and are not in the file.

### D4. What the loader checks

`names.json` is loaded first. The checks run on parsed data, so a test can pass in a faulty copy without writing a file.

| | Check |
|---|---|
| L1 | The file exists, is valid JSON and is one array |
| L2 | Every required field is there with the right type. Strings are not empty, except `failure_text` where D1 says so. There are no unknown fields |
| L3 | Every `id` has only the characters in D1, and is unique |
| L4 | There are at least as many challenges as seasons (`SEASONS`) |
| L5 | `kind` is `event` or `opportunity` |
| L6 | `arena` is an id of kind `region`, `affiliation` or `order` in `names.json`, or `own_order` or `rival` |
| L7 | There are 2 or 3 approaches, with different labels |
| L8 | `trait` is one of the five values. `difficulty` is a whole number of 1 or more with a roll, and 0 with `none` |
| L9 | With `none`: `failure` is `{}`, `failure_text` is `""`, and there is no `boost_limit` |
| L10 | `boost_limit`, if there, is a whole number from 0 to 10 |
| L11 | Each cost has only the cost keys of D2, each a whole number in its range |
| L12 | `success` and `failure` have only the effect keys of D2, each a whole number in its range |
| L13 | Every token is an id in `names.json`, and no other brace appears |

Godot reads every JSON number as a float. So 2.0 passes as 2 and is stored as an integer, and 2.5 is a fault.

**How a bad entry is reported.** One message for each fault, with the file, the challenge, the field and what is wrong:

```
assets/data/challenges.json: sealed_granary: approaches[0].trait: "luck" is not a trait
assets/data/challenges.json: sealed_granary: approaches[1].success.gold: unknown effect
assets/data/challenges.json: challenges[3]: id: missing
```

- If the `id` is missing or is not a string, its place in the file is given, counting from 0. A second challenge with the same `id` is reported as `challenges[<place>]` too.
- The loader goes on and reports every fault it can, not only the first. A fault of the file as a whole (L1, L4) has no challenge in its message.
- With any fault, a new game cannot be started. The messages are shown and are written to the error output, as for `origins.json`. Nothing is repaired, and no bad entry is skipped silently.

**Tests:**

| | Do | Expect |
|---|---|---|
| D4a | Load the shipped file | No faults. 12 challenges, 6 of each kind, 30 approaches. Its parsed data is equal to that of `hub/reference/challenges.json` |
| D4b | Load faulty copies with one fault each: text that is not JSON (L1); an object in place of the array (L1); `text` missing (L2); `cost` missing (L2); `failure_text` renamed `fail_text` (L2); `title` `""` (L2); `success_text` `""` (L2); `cost` an array (L2); an id `Granary` (L3); two with the id `sealed_granary` (L3); seven challenges (L4); `kind` `quest` (L5); `arena` `solei` (L6); `arena` `player` (L6); one approach, then four (L7); two equal labels (L7); `trait` `luck` (L8); `difficulty` 0 with `charisma`, 2 with `none`, 2.5, and -1 (L8); `none` with a `failure`, with a `failure_text`, and with a `boost_limit` (L9); `boost_limit` -1, and 11 (L10); a cost of `{"apprenti": 1}`, `{"scrutiny": 1}`, `{"allies": -1}`, `{"allies": 0}`, and `{"allies": 1.5}` (L11); an effect `{"gold": 1}`, `{"influence": 1}`, `{"invest": 0}`, `{"clue": -1}`, `{"aether_income": -1}`, and `{"regard": 11}` (L12); `{nowhere}` in a text, and a lone `{` (L13) | Each is refused with a message that names the file, the challenge (except L1 and L4), the field and the fault |
| D4c | Load a copy with `trait` `luck` in `sealed_granary` and `{"gold": 1}` in `ocelot_contract` | Both are reported, and no game can be started |
| D4d | Load a copy with the `id` of the fourth challenge removed | The message says `challenges[3]` |
| D4e | Load a copy with every `difficulty` written as a float, such as `2.0` | No faults. Previews as with the shipped file |
| D4f | Search `scripts/sim/` for every `id`, `title`, `text`, `label`, `success_text` and `failure_text` in the file | None is found |
| D4g | Show every text of the shipped file | The same characters as in the file. Every one can be drawn with the game's font, æ included |

### D5. Adding a challenge by data alone

Add this object to the end of the array in a copy of the file. It uses what the Stage 1 data does not: an event with a shared cost, Influence in `own_order`, a small `boost_limit`, two effects on a rival in one approach, and a token.

```json
{
  "id": "test_bridge",
  "title": "The Bridge at {roth}",
  "kind": "event",
  "arena": "own_order",
  "source": "test",
  "cost": {"influence": 1},
  "text": "A bridge your Order built is leaning. It has asked for you by name.",
  "approaches": [
    {
      "label": "Hold it up",
      "trait": "potence",
      "difficulty": 1,
      "cost": {},
      "boost_limit": 1,
      "success": {"invest": 2},
      "success_text": "It stands. It would like you to visit more.",
      "failure": {"invest": -3},
      "failure_text": "It was a good bridge."
    },
    {
      "label": "Ask a colleague to hold it up",
      "trait": "none",
      "difficulty": 0,
      "cost": {"resources": 2},
      "success": {"regard": 3, "clue": 1},
      "success_text": "They talk the whole time, and mean some of it.",
      "failure": {},
      "failure_text": ""
    }
  ]
}
```

**Tests:**

| | Do | Expect |
|---|---|---|
| D5a | Load the copy | No faults, 13 challenges. The title is shown as "The Bridge at Roth" |
| D5b | K at the start of step `diplomacy`, the other twelve drawn | `test_bridge` is drawn and waits. Place `ars`, `rival` `""` |
| D5c | K with `test_bridge`: read approach 0 | `price` `{"influence": 1}`, 3 dice, difficulty 1, 1 boost available, chances 7/8 and 15/16 |
| D5d | Answer with approach 0, a success; on a fresh copy, a failure | 2 unused Influence and 4 in `ars`; 2 unused and 0 in `ars`, `due` -3, `amount` -2. 2 actions left each time |
| D5e | Answer with approach 1 | 2 unused Influence, 0 Resources. `vendex`: Regard 2, Evidence 1, known to be Actuative. 2 actions left |
| D5f | Compare the files in `scripts/` before and after D5a to D5e | No difference: only data was added |

## Every approach, both ways

**Test H12.** For each row, and each of success and failure, take a fresh K with that challenge and resolve that approach with given dice: every die 4 for a success, every die 2 for a failure. Use no boosts, except 2 in `ithgar_restrictions:2`, which cannot succeed with 3 dice. Expect the numbers in the row, 2 actions left in every case, and every other number as in K. The outcome text is the one in the data for that outcome.

The numbers are those afterwards, not the changes. "Unused" is unused Influence, and an arena's id is the player's Influence there. Where a price and a gain cancel out, the number is not listed.

| Approach | Roll | After a success | After a failure |
|---|---|---|---|
| `ithgar_restrictions:0` | `foresight` 2 | unused 0, `ithgar` 3 | unused 0 |
| `ithgar_restrictions:1` | `magery` 3 | unused 0, Æther 2, `ithgar` 4 | unused 0, Æther 2, Allies 1, Resources 1, Scrutiny 3 |
| `ithgar_restrictions:2` | `charisma` 5 | unused 0, Allies 1, Prestige 4, Resources 3, `ithgar` 6 | unused 0, Allies 0, Prestige 1 |
| `master_and_apprentice:0` | `charisma` 2 | Allies 3, Apprenti 2 | nothing |
| `master_and_apprentice:1` | `foresight` 3 | Allies 3, Apprenti 2, Prestige 4 | Apprenti 0, Prestige 1 |
| `device_of_ars:0` | `charisma` 3 | unused 1, Allies 1, lasting income 1, `ars` 4 | unused 1, Allies 1, Prestige 1 |
| `device_of_ars:1` | `charisma` 3 | unused 1, Allies 1, Prestige 3, Resources 4, `ars` 4 | unused 1, Allies 1, Prestige 1 |
| `device_of_ars:2` | `potence` 2 | unused 1, Æther 6 | unused 1, Scrutiny 4 |
| `sealed_granary:0` | `magery` 2 | Æther 2, Prestige 3, `kem` 2 | Æther 2, Scrutiny 3 |
| `sealed_granary:1` | `potence` 2 | Resources 3, `kem` 1 | Apprenti 0 |
| `legions_unpaid:0` | none | unused 1, Resources 0, `roth` 4 | no roll |
| `legions_unpaid:1` | `charisma` 3 | unused 1, Allies 3, `roth` 4 | unused 1, Prestige 1 |
| `legions_unpaid:2` | `potence` 3 | unused 1, Scrutiny 3, `roth` 5 | unused 1, Allies 1, Scrutiny 3 |
| `koinon_price:0` | none | unused 2, Resources 0, `koinon` 2, Evidence on `vendex` 1 | no roll |
| `koinon_price:1` | `foresight` 2 | unused 2, `koinon` 1, Evidence on `vendex` 1 | unused 2, Resources 1 |
| `ocelot_contract:0` | none | Resources 0, `ocelots` 2 | no roll |
| `ocelot_contract:1` | `potence` 3 | Prestige 3, `ocelots` 3 | Allies 1, Apprenti 0 |
| `ocelot_contract:2` | `charisma` 3 | Evidence on `vendex` 1 | Prestige 1 |
| `alisei_ledger:0` | `charisma` 2 | unused 2, Resources 4, `alisei` 2 | unused 2, Resources 1 |
| `alisei_ledger:1` | `foresight` 3 | unused 2, Resources 3, `alisei` 4 | unused 2 |
| `child_from_lothren:0` | `magery` 2 | Apprenti 2, `aedilis` 1 | Æther 2, Scrutiny 3 |
| `child_from_lothren:1` | `charisma` 2 | Apprenti 2, Prestige 3 | nothing |
| `colleague_dines:0` | `charisma` 2 | Regard of `vendex` 1 | Regard of `vendex` -2 |
| `colleague_dines:1` | `foresight` 2 | Evidence on `vendex` 1 | Regard of `vendex` -2 |
| `vault_of_vendex:0` | `potence` 2 | unused 1, Prestige 3, `vendex` 3 | unused 1, Resources 1 |
| `vault_of_vendex:1` | `foresight` 3 | unused 1, Æther 5, `vendex` 2 | unused 1, Scrutiny 3 |
| `vault_of_vendex:2` | `magery` 3 | unused 1, Æther 7, Scrutiny 3 | unused 1, Æther 2, Scrutiny 4 |
| `reality_snaps_back:0` | `magery` 3 | Æther 2, Prestige 4 | Æther 1, Scrutiny 3 |
| `reality_snaps_back:1` | none | Resources 1, Scrutiny 1 | no roll |
| `reality_snaps_back:2` | `foresight` 2 | Æther 5 | Prestige 1 |

There are 30 approaches: 26 with a roll, tested twice, and 4 without, tested once. That is 56 resolutions.

**Test H13.** The same through the whole game and the generator: for each of the 26 with a roll and each outcome, find a seed that gives it, send the command, and compare with the row. For Magery, use a seed without Backlash. `ithgar_restrictions:2` with 2 boosts succeeds once in 32, so a seed is soon found.

**Test H14.** The test reads the list of approaches from the data and fails if a row is missing here for one in the shipped file, so that no approach is left out.

## The two reference files

`hub/reference/challenges.json` and `hub/reference/stage-1-challenges.md` were compared field by field for all twelve challenges: title, id, kind, arena, author, shared cost, text, and for each of the 30 approaches the label, trait, difficulty, limit on boosts, cost, effects and both texts. **They agree for all twelve. There are no differences.**

| Challenge | Agree |
|---|---|
| `ithgar_restrictions` | yes |
| `master_and_apprentice` | yes |
| `device_of_ars` | yes |
| `sealed_granary` | yes |
| `legions_unpaid` | yes |
| `koinon_price` | yes |
| `ocelot_contract` | yes |
| `alisei_ledger` | yes |
| `child_from_lothren` | yes |
| `colleague_dines` | yes |
| `vault_of_vendex` | yes |
| `reality_snaps_back` | yes |

The readable file also states rules that the data cannot hold: what `rival` and `own_order` mean, that Evidence is about the rival with the lowest Regard, and how long an opportunity stays. This spec follows them in H3 and H7.

## Numbers in `scripts/sim/balance.gd`

The names are suggestions; the values are not.

| Constant | Value |
|---|---|
| `OPPORTUNITY_SEASONS` | 3 |
| `APPROACHES_MIN`, `APPROACHES_MAX` | 2, 3 |
| `CHALLENGE_AMOUNT_MAX` (for the loader) | 10 |
| `CHALLENGE_BOOST_LIMIT_MAX` (for the loader) | 10 |

The cost of 1 action, the limits of every number and the usual limit on boosts are constants of the specs that own them. The numbers of each challenge are in the data.

**Test:** the constants have these values.

## Code

`RefCounted` classes in `scripts/sim/`, with no scene. Suggested files:

- `challenge_data.gd` loads and checks the file (D4).
- `challenges.gd` holds the state in H11 and does the rest. One function checks the command, draws the dice and calls another, which takes the faces and applies H5. The tests with given dice call the second.

The rules know challenges by id and number only, and contain no id, name or text of any challenge. No rule asks which challenge it is. The interface shows the entries in H10 and works out no price, chance, place, rival or limit itself.

## Cover of `hub/decisions.md`

| Decision | Here |
|---|---|
| One challenge is drawn each season | H1 |
| An event is answered for 1 action or declined for nothing | H2 |
| An opportunity is on the table for three seasons, this one included | H3 |
| Take an opportunity: 1 action, roll as written | H3, H5, H6 |
| An approach that cannot be paid for is shown and cannot be chosen | H4, H10 |
| The chance, rewards and consequences are shown before the player commits | H10 |
| Boosts; what is spent | H4, H6; `dice-and-boosts.md` |
| Challenges are data, in JSON | D1 to D5 |
| Rules and interface are separate; randomness is injected | Code; H1 |
| The three examples from the proposal, and nine more | the data; "Every approach, both ways" |

## Open questions

Each has a default, used above. None stops the work. The two reference files do not disagree, so there is no difference to list.

1. **Names are written out in the challenge texts.** `hub/decisions.md` says every name comes from one place, and the data is to be copied unchanged. The names are Ithgar and Ithgari, Solei, Ordo Ars, Nilarian, Roth, the Koinon, the Obsidian Ocelots, i Alisei, Lothren, Ordo Aedilis, and Vendex with and without "Ordo". Default: copied unchanged, so a changed spelling in `names.json` must be changed here too. The format accepts tokens, so the owner can have them put in later.
2. **Does an opportunity go when it is tried and fails?** Default: yes. It is taken when the player commits, as in the simulation.
3. **Does the event wait when no approach can be paid for?** Default: yes, and the player declines it. They then see what they missed. It cannot happen with the Stage 1 data.
4. **Can an approach be chosen that would gain nothing,** such as keeping the man comfortable at Scrutiny 0? Default: yes, and the lost gain is shown first. General actions are unavailable in that case, but a challenge will not come back, and the player may want its story.
5. **Which rival does a clue concern in `koinon_price`?** The broker "will not say which", but the rule makes it known. Default: the rival is shown before the player commits, because consequences are shown.
6. **Is the rival concerned fixed when an opportunity arrives or when it is taken?** Default: when it is taken.
7. **What is the place of a challenge with `rival`?** Default: the player's own Order, as the readable file says. No such challenge changes Influence yet, so it is only shown.
8. **Challenges about an Order that may be the player's own.** `device_of_ars` speaks of "their Order", and `child_from_lothren` says Ordo Aedilis "finds her another teacher". Both read oddly if the player leads that Order. Default: they are drawn all the same, with the same text.
9. **Is an opportunity that arrives late shown with the seasons that are left?** Default: yes, 2 in season 7 and 1 in season 8, so that the number is never more than the game allows.
10. **Is there a balance between events and opportunities?** Default: no. One game may have six of one and two of the other.
11. **Can lasting income be lost?** Default: no.
12. **Are the texts of success and failure hidden until the roll?** Default: yes. The effects are shown beforehand, and the story is not.
13. **How many approaches may a challenge have?** Default: 2 or 3, as `hub/gdd.md` says. More would need only a changed constant.

# The rules code: how it fits together, and who builds which file

How the classes in `scripts/sim/` share one game, what each offers to the others,
and how the work divides into code orders. The authority is `hub/decisions.md`,
which wins over this file.

This file restates no rule. It names the spec and the rule id. Because ids repeat between specs, a short name of the spec stands before them:

| Short name | Spec |
|---|---|
| `dice` | `dice-and-boosts.md` |
| `wizard` | `wizard-and-origins.md` |
| `season` | `season-and-stances.md` |
| `arenas` | `arenas-and-influence.md` |
| `council` | `council-and-motions.md` |
| `rivals` | `rivals.md` |
| `agendas` | `agendas.md` |
| `scrutiny` | `scrutiny-and-tribunals.md` |
| `challenges` | `challenges.md` |
| `screen` | `play-screen.md` |

Where one of them suggests a file or a function and this file says otherwise, follow this file. Where it gives a rule, a number or a test, follow that spec, except as section 11 says.

Tests of this file have ids that begin with `Q`.

## What the player sees and does

Nothing of this is seen. What the player can tell is that every number that changes has a line in the log, that what is shown before a choice is what then happens, and that no secret gets out. The form below is chosen so that each of these is made in one place.

## 1. The whole in short

```
the screen, the headless players
        |  commands, and what may be read
      Game  --------------------------  GameView (what may be read)
        |
      Season (which step comes next), Actions (the list)
        |
      rule classes: Income, Delegate, GeneralActions, Invest, ArenaReport, Council,
                    Tribunal, RivalTurn, RivalActions, Agenda, Challenges, OriginFlow
        |
      shared helpers: Rolls, Effects, Votes, Answers
        |
      GameState: one game.  Holds Wizard, Arenas, Rivals, Scrutiny, CouncilState,
                 AgendaState, ChallengeState, the log, the generator, the data
```

Each level calls only its own level and those below it. Four rules hold everywhere:

1. **State and rules are apart.** `GameState` and its parts hold numbers. Rule classes hold nothing: all their functions are static, and take the `GameState` as their first argument, named `state`.
2. **The state holds the parts, never the other way round.** A part keeps no reference to the state or to another part. Two `RefCounted` objects that hold each other are never freed, and the 500-game run makes thousands of games.
3. **Only `GameState` writes a `change` entry.** Every number in the log (`season` L1) changes through a function in section 2.3, which applies the limit and writes the entry.
4. **A rule class never knows what comes next.** When its step is finished it sets `state.step_over` to true. `Season` alone goes on from there.

All classes are `RefCounted`, need no scene, and have a `class_name`. None names anything in `scripts/ui/` or `scenes/`.

A script that names a class that does not exist does not load. So a class may name only classes of earlier orders of work and of its own (section 9).

## 2. The state

### 2.1 `GameState`

One object for one game. `GameState.make(data, rng)` makes it: `data` is a `GameData` without faults, `rng` the one generator. It makes the parts at their starting values, rivals and their starting Influence included (`arenas` R1, `rivals` V1), and sets season 0 and step `setup`. It draws nothing and logs nothing.

| Field | Contents | Written by |
|---|---|---|
| `data` | the `GameData`. Never changed during a game | `make` |
| `rng` | the generator that was passed in | `make`. Only `Rolls`, `RivalTurn`, `Council`, `Challenges` and `Agenda` draw from it |
| `game_log` | the `GameLog` | `make` |
| `season`, `step` | as in `season` R2 | `enter` |
| `step_over` | true when the present step is finished and nobody has moved on. Always false between two commands of a whole game. Not in the snapshot | the rule class of the step; cleared by `enter` |
| `stance`, `gift`, `next_stance`, `next_gift` | `season` R2 | `Season` |
| `actions_left`, `influence` | actions left; unused Influence | the functions in 2.3 |
| `done_this_season` | ids of once-a-season actions done. In Stage 1 only `further_agenda` | `spend_action`; cleared by `Season` |
| `ending`, `ending_season`, `ending_step` | `season` R2 | `finish` |
| `setup` | `{step, origin, scene}`: the step of `wizard` O1, the origin's id, and the place of the scene, counting from 0. At the start `choose_origin`, `""`, 0 | `OriginFlow` |
| `wizard` | `Wizard`, or null until an origin is chosen | `OriginFlow` makes it |
| `arenas`, `rivals`, `scrutiny` | `Arenas`, `Rivals`, `Scrutiny` | see 2.2 |
| `council`, `agenda`, `challenges` | `CouncilState`, `AgendaState`, `ChallengeState` | see 2.2 |

`STEPS` is a constant with the seven step ids in order.

### 2.2 The parts

A part has fields, answers questions about them, and can copy them. Functions marked * change numbers and are called only by `GameState` (and by tests of the part). They apply the limit, log nothing, and give `{ok, amount}`: `ok` is false if the change is refused, and `amount` is what really changed, `after - before`.

| Part | Fields | Functions |
|---|---|---|
| `Wizard` | `name`, `people`, `order`, `potence`, `charisma`, `foresight`, `aether`, `allies`, `apprenti`, `prestige`, `resources`, `busy` | `value(trait_id)`, for `magery` too; `magery()`; `held(id)`; `free_apprenti()`, how many are not busy; `order_dice(trait_id)` and `gather_bonus()` (`wizard` W7); `can_pay(price)`. * `change_trait(id, amount)`, `gain(id, amount)`, `lose(id, amount)`, `pay(price)`, `make_busy(count)`, `return_all()` |
| `Arenas` | `influence`, arena to magus to number; `this_start`, `last_start`, the same as they were when this season and the one before began | `of(who, arena)`; `leader(arena)` (`arenas` R6), also from a table given as a second argument; `strongest_rival(arena)`, the first in table order on a tie, or `""` if none has 1; `dice(trait_id)`, a list of modifiers (R7); `benefits_due()`, a list of `{arena, what, amount}` for the arenas the player leads, in the order of `season` S3; `ids_of_kind(state, kind)`, the arenas of that kind in the order of `Balance.ARENAS`, with the kind read from `state.data.names` (R1); `strongest_arena(who)` (`rivals` S4), or `""`; `begin_season()`: `last_start` becomes `this_start`, then `this_start` a copy of `influence`. * `change(who, arena, amount)`; `place_start(who, arena, amount)`, which adds the amount to `influence`, `this_start` and `last_start` alike |
| `Rivals` | the records of `rivals` V1, in table order | `ids()`; `of(id)`, the record; `least()`, `most()` (V2); `schemer()` (S4), or `""`; `band(id)`, one of `low`, `middling`, `high` (D3); `line(state, id)`, the place of the line they say now within that band, counting from 0 (D3); `public_part(state)` (K2). * `change_regard`, `change_evidence`, `change_plan`, each `(id, amount)` |
| `Scrutiny` | `value`, `survived`, `sitting` | `is_due()` (`scrutiny` T1); `warning(state)` (V1). * `change(amount)` |
| `CouncilState` | `council` C11 | `clear_meeting()` |
| `AgendaState` | `offered`, `id`, `steps`, `completed` (`agendas` G10) | |
| `ChallengeState` | `challenges` H11 | |

- Every part has `snapshot()`, which gives its fields as a copy of plain values.
- Four functions of parts are given the state, because they need what the part does not hold. They read it and do not keep it:
  - `Arenas.ids_of_kind` needs `names.json`.
  - `Rivals.line` needs the season, and from `state.data.rivals` how many lines that rival has in the band. So `rivals` D3b is `Fixtures.state("V", {"season": n})` for `n` 1, 2, 3, and `line(state, "vendex")` gives 0, 1, 0. The text is the line at that place in the data.
  - `Rivals.public_part` and `Scrutiny.warning` need the season, the ending and the data.
- **Season 1.** Starting Influence counts as having always been there, the player's own included. So `begin_season()` needs no exception for season 1: `this_start` and `last_start` are then equal, and the report shows no change (`arenas` R10, tests R10a and Q17).
- **No function may have the name of a method of Godot's `Object` or `RefCounted`,** such as `free`, `get`, `set` or `call`. Such a script does not load. That is why it is `free_apprenti()`; `free` in `view().wizard` is only a key.
- No other function of a part needs the data. Numbers of the rules come from `Balance`, and what `rivals.json` says of the start (Regard) is put into the records by `GameState.make`.
- `public_part` asks `Votes.rival_votes` for the number of votes. That is the only call from a part upwards.
- Fields that are not numbers in the log are written by one rule class each, directly:

| Field | Written by |
|---|---|
| all of `council` (`drawn`, `motion`, `target`, `sways`, `sways_used`, `voted_with`) | `Council` in an ordinary meeting, `Tribunal` in a tribunal |
| `scrutiny.survived`, `scrutiny.sitting` | `Tribunal` |
| `agenda.offered`, `agenda.id`, `agenda.completed`; the `agenda` of each rival | `Agenda` |
| `finished` of a rival | `RivalTurn` |
| `challenges.drawn`, `event`, `table` | `Challenges` |
| `wizard.name`, `wizard.people` | `OriginFlow` |
| `wizard.order` | `GameState.take_order` |
| `arenas.this_start`, `last_start` | `Arenas.begin_season`, called by `Season`; before season 1 `Arenas.place_start`, called by `GameState.make` and `GameState.take_order` |

### 2.3 Every change to a number

Functions of `GameState`. Each holds the number to its limit, writes one `change` entry with the `why` it is given, and returns the amount that really changed. With a `due` of 0 it does nothing and writes nothing. There is no other way to change these numbers.

| Function | Number | Limits | Entry: `who`, `what`, `where` |
|---|---|---|---|
| `change_trait(id, amount, why)` | a trait, not `magery` | `TRAIT_MIN`, `TRAIT_MAX` | `player`, the id |
| `change_background(id, amount, why)` | one of the five Backgrounds. Losing Apprenti follows `wizard` W5; if `busy` falls with it, that is a second entry with the same `why` | 0 to `BACKGROUND_MAX` | `player`, the id |
| `make_busy(count, why)` | busy Apprenti. Gives 0 and changes nothing if too few are free | 0 to the total | `player`, `busy` |
| `return_apprenti(why)` | busy Apprenti to 0 | | `player`, `busy` |
| `change_scrutiny(amount, why)` | Scrutiny | `SCRUTINY_MIN`, `SCRUTINY_MAX` | `player`, `scrutiny` |
| `change_regard(rival, amount, why)` | Regard | `REGARD_MIN`, `REGARD_MAX` | the rival, `regard` |
| `change_evidence(rival, amount, why)` | Evidence. A rise also sets `known` and adds the `learned` entries of `rivals` K1 and K3 | 0 up | the rival, `evidence` |
| `change_plan(rival, amount, why)` | the plan. **The entry is always secret** | 0 to `PLAN_GOAL` | the rival, `plan` |
| `change_arena(who, arena, amount, why)` | Influence in an arena | `ARENA_MIN`, `ARENA_MAX` | `who`, `influence`, the arena |
| `change_influence(amount, why)` | unused Influence | 0 up | `player`, `influence`, `""` |
| `set_influence(number, why)`, `set_actions(number, why)` | set to a number. `due` is the difference | 0 up | `player`, `influence` or `actions` |
| `change_agenda_steps(amount, why)` | steps of the player's Agenda | 0 up | `player`, `agenda_steps` |
| `change_aether_income(amount, why)` | lasting income | 0 up | `player`, `aether_income` |

Rule classes write entries of the other kinds (`roll`, `vote`, `motion` and so on) themselves, with `state.game_log.add`.

### 2.4 Other functions of `GameState`

| Function | Does | Gives | Logs |
|---|---|---|---|
| `make(data, rng)`, static | 2.1 | `GameState` | |
| `enter(season, step)` | sets both here and in `game_log`, and `step_over` to false. The only place where they are written | | |
| `take_order(order)` | `wizard` W7 and `arenas` R1: sets the Order, puts the starting Influence there with `arenas.place_start`, gives Ordo Aedilis its Apprenti | | `apprenti`, `why` `order:aedilis`. Nothing for the starting Influence, which is a starting value |
| `missing(price)` | what there is too little of, and by how much (`challenges` H4) | dictionary, `{}` if it can be paid | |
| `pay(price, why)` | pays all of it in the order written, or nothing. `influence` is unused Influence. `scrutiny` in a price is gained and is never missing (`agendas` G10) | true or false | one `change` for each thing |
| `spend_action(cost, why, once = "")` | takes the cost from actions left, and adds `once` to `done_this_season` if it is not `""` | | `actions` |
| `hold(what, where, value)`, static | the value held to the limits of that number. Used by every function in 2.3 and by `Effects.foresee` | number | |
| `value(who, what, where)` | the number as it is now, named as in the log | number | |
| `finish(ending)` | sets `ending`, `ending_season` and `ending_step`, and clears `step_over` | | `ending`, `who` `player`, `why` `ending:<id>`. Always the last entry |
| `snapshot()` | `season` R2 | dictionary | |

### 2.5 `snapshot()`

The fields of `season` R2, and `setup`. Each of `wizard`, `arenas`, `council`, `rivals`, `agenda`, `scrutiny` and `challenges` is what `snapshot()` of that part gives. `wizard` is `{}` before it is made. So a part that gets a new field adds it in its own file.

Two contents are in no other spec: `wizard` holds the fields in 2.2, and `arenas` holds `influence`, `this_start` and `last_start`.

## 3. Shared helpers

All static.

### 3.1 `Answers`: what a command answers, and the general reasons

| Function | Gives |
|---|---|
| `ok()` | `{ok: true, reason: ""}` |
| `refuse(reason)` | `{ok: false, reason: reason}` |
| `general(state, step, known, cost = 0, once = "")` | the first reason of `season` A2, orders 1 to 5, or `""`: `game_over` if there is an ending; `wrong_step` if `state.step` is not `step`, or `step_over` is true; `unknown` if `known` is false; `no_actions` if `cost` is more than the actions left; `already_done` if `once` has been done |
| `entry(id, choice, reason)` | `{id, choice, available, reason}`, to which the caller adds the rest |

Every command of every class begins with `general`, then its own reasons, then `bad_boosts`. The entry for a choice and the command for it call the same function for the reason, so they cannot differ.

### 3.2 `Rolls`: every roll the player makes, and what follows from it

| Function | Does | Gives | Logs |
|---|---|---|---|
| `modifiers(state, trait_id, purpose = "")` | the modifiers in force, in the order Order, Stance, arena, without zeros. `purpose` is `""`, `assess` or `scheme`; it adds the Stance's `assess_dice` or `scheme_dice` to its dice for the trait, in one modifier | list of `{source, amount}` with sources `order:<id>`, `stance:<id>`, `arena:<id>` | |
| `preview(state, trait_id, need, extra = {})` | fills in a request (`dice` R9) with the trait, `modifiers`, held and busy, and calls `Dice.preview`. `need` is `{difficulty}` or `{opponent}`. `extra` may have `purpose`, `boost_limit`, `price`, `on_success`, `on_failure` | the preview of `dice` R8, and `backlash_scrutiny` | |
| `boosts_ok(preview, boosts)` | whether that number can be used. With an empty preview, for something without a roll, only 0 can | true or false | |
| `roll(state, preview, boosts)` | `Dice.roll` with the game's generator | the result of `dice` R10 | |
| `settle(state, result, id, why, extra = {})` | what follows from a roll by the player, in this order: pays the boosts from `spent` and `made_busy`; logs the roll; applies Backlash (`scrutiny` B1 to B3) | | `change` with `why` `boost:<id>`; `roll` with `why`, `result` and the fields of `extra`; `scrutiny` with `why` `backlash` |

`backlash_scrutiny` is `{before, after}` for a Magery roll: Scrutiny once the price has been paid, and that after a Backlash, both within the limits. For any other roll it is `{}`.

`id` is what stands after `boost:`, such as `gather_allies` or `sealed_granary`.

A rival's own roll uses `Dice` directly, with `base` `RIVAL_DICE` and no modifiers.

### 3.3 `Effects`: one way to apply what something gives

General actions, challenges and the Agenda write effects as a dictionary from id to amount. Motions write a list. Both become a list of **steps**: `{what, amount, where, who}`, and `at_least` where there is one. `what` is a name from the log.

| Function | Does |
|---|---|
| `steps(effects, place = "", rival = "")` | turns a dictionary into steps, in its order. `invest` becomes `influence` with `where` the place; `clue` becomes `evidence` and `regard` stays, both with `who` the rival; anything else is the player's. `{"influence": n}` does not occur here (`challenges` D2) |
| `motion_steps(effects)` | the same from the `effects` of a motion. `who` is then `present`, `most` or `highest` (`council` D1) |
| `apply(state, steps, why)` | applies them one after another through the functions in 2.3. Whom `present`, `most` or `highest` means, and whether `at_least` is met, is decided when that step's turn comes |
| `foresee(state, steps, paid = {})` | what `apply` would do, without doing it: a list of `{who, what, where, before, after, amount, due}`, in order. `paid` is what is taken first, by id, down to 0 at the least. It changes and logs nothing |

- `foresee` and `apply` find the magi concerned with the same function, and hold numbers with `GameState.hold`, so they cannot differ. Test Q3 checks it.
- `foresee` leaves out what Evidence would teach, and a fall of `busy` when a busy Apprenti is lost.
- Ending the game is no effect. `Agenda` does that itself.

### 3.4 `Votes`: counting, for three kinds of vote

| Function | Gives |
|---|---|
| `count(ballots, needed_for = 0)` | `council` C7 |
| `follows_player(state, order)` | `council` C7. False before the player has an Order |
| `rival_votes(state, rival)` | 1, or 2 for a finished rival |
| `role(state, order)` | `player`, `rival`, `follows` or `unled` |

`Council`, `Tribunal` and `Agenda` each make their own ballots and pass them to `count`. Orders are always taken from `state.arenas.ids_of_kind(state, "order")`, which is in the order that all three specs ask for.

### 3.5 Drawing and applying are two functions

Every class with a roll splits it as follows. The first half draws and changes nothing. The second changes and draws nothing.

| Half | Name and arguments | Does |
|---|---|---|
| draws | the command, such as `act(state, id, choice, boosts)` | finds the reason; checks the boosts; makes the preview; `Rolls.roll`; calls the second half with the result; gives the answer |
| applies | `apply(state, id, choice, result)` | takes the action, the price, `Rolls.settle`, then success or failure. `result` is `{}` where there is no roll |

The dice are thus drawn before the price is taken. Nothing can be seen of that: the log and the numbers are in the order of `dice` R6, because everything is written by the second half, and no price uses chance.

A test that gives faces makes the result with `Dice.resolve(preview, boosts, dice, opponent_dice)` and calls `apply`.

## 4. The rule classes

All static. Every function takes `state` first; it is left out below. "Command" means: gives `{ok, reason}`, and changes and draws nothing when refused.

**The five classes with actions** have the same three functions, so that `Actions` can treat them alike:

| Function | |
|---|---|
| `entries()` | the entries of `season` A2 for all its actions and choices, in order |
| `act(id, choice, boosts)` | command, draws |
| `apply(id, choice, result)` | 3.5 |

They are `Invest` (`invest`), `Challenges` (`take_opportunity`), `Agenda` (`further_agenda`), `RivalActions` (`assess`, `court`) and `GeneralActions` (`gather`, `gather_allies`, `public_service`, `lie_low`).

| Class | Other functions | What they do | Logs besides `change` |
|---|---|---|---|
| `OriginFlow` | `choose_origin(typed, origin)`, `choose(choice)`, `continue_on()`, `choose_order(order)` | commands of `wizard` O1. An unknown id gives `unknown`; a command that the step does not accept gives `wrong_step`. `choose_order` ends the step | |
| | `read()` | `{step, default_name, origins, scene, choices, orders}`: ids, and for each choice its `id`, `trait_id` and `amount` | |
| `Income` | `run()` | `season` S3, and ends the step | |
| `Delegate` | `run(what)`, `skip()` | commands of `season` S4. Both end the step | |
| | `entries()` | one for `aether`, one for `resources`, with `id` `delegate`, `gives` and `after` | |
| `GeneralActions` | the three above | `season` A3 to A6 | `roll` |
| `Invest` | the three above | `arenas` R3, R4, R9, R11 | `roll`, `invest` |
| | `contested_by(arena)` | the rival of R4, or `""` | |
| `ArenaReport` | `read()` | the twelve reports of `arenas` R10 | |
| `Council` | `begin()` | draws the motion (`council` C1) | `motion` |
| | `bring_censure(rival)`, `sway(rival, side)`, `vote(side)` | commands of C2. `vote` ends the step | `motion`, `sway`, `vote` |
| | `meeting()` | C10. `{}` if the step is not `council` or a tribunal sits | |
| `Tribunal` | `begin()` | `scrutiny` T2: sits, and clears the last meeting | `tribunal` |
| | `sway(rival, side)`, `call_vote()` | commands of T4 and T5. `call_vote` ends the step, or the game | `sway`, `verdict` |
| | `read()` | V2. `{}` before the player has an Order | |
| `RivalTurn` | `run()` | `rivals` S1: draws, calls the next two, and ends the step | |
| | `act(rival, arena, dice)` | S2 and S3 for one rival, from a given arena and 4 faces | secret `roll`; `agenda_finished` |
| | `scheme(rival, dice, player_dice)` | S4, from given faces | `roll` |
| `RivalActions` | the three above | `rivals` A1, A2 | `roll` |
| `Agenda` | `offer()` | `agendas` G1: draws two | `agenda_offered` |
| | `choose(id)` | command of G1. Deals the rest (G2) and ends the step `setup` | `agenda_chosen`; secret `agenda_dealt` |
| | the three above | G4 to G9. For the vote, `act` holds it without a draw | `roll`, `vote`, `agenda_completed` |
| | `foundation()` | `{met, have, need, where}` (G10) | |
| | `public_part()` | the seven fields of G10 for `view()` | |
| `Challenges` | `begin()` | `challenges` H1. Ends the step unless an event waits | `challenge_drawn` |
| | `answer(choice, boosts)`, `decline()` | commands of H2. Both end the step. `wrong_step` also if no event waits | `roll`, `challenge_done`, `challenge_declined` |
| | the three above | H3 to H8 for opportunities | `roll`, `challenge_done` |
| | `resolve(challenge, approach, result)` | H5 from part 2 on, for both kinds. `apply` calls it | |
| | `end_season()` | H3: counts down and removes | `challenge_lost` |
| | `event()` | the waiting event, or `{}` | |
| | `table()` | the opportunities, in order | |

- `event()` and each item of `table()` have the fields of `challenges` H10 and `entries`, the entries of its approaches. For an event the last entry is `decline_event`. `Challenges.entries()` takes the entries of `table()`, or the one entry for an empty table.
- **Each `roll` entry of an opposed roll also has `opponent`:** the rival's id, or `player` for a scheme. For a scheme it has `opponent_parts` too (`rivals` K3).
- Every entry of `further_agenda` has `foundation`, whether or not it is in place.

**What one rule class calls of another: nothing,** except `Season` and `Actions`. What they share is in the state and in the helpers. For example, `Tribunal` and `Council` both clear `council` by `CouncilState.clear_meeting()`, and `Income` reads `state.challenges.aether_income`.

### 4.1 `Season`: what comes next

| Function | Does | Logs |
|---|---|---|
| `run_on(state)` | while `step_over` is true and there is no ending: goes to the next step by the table below | |
| `end_actions(state)` | command. Actions left to 0, and ends the step | `actions`, `why` `actions_ended` |
| `choose_stance(state, stance, gift)` | command of `season` S5. Sets `next_stance` and `next_gift`, and ends the step | |
| `stance_entries(state)` | six entries with `id` `choose_stance`, in the order of `season` T1. `choice` is the Stance, and for Respite `respite:allies` and `respite:resources` | |

| The step that is over | `run_on` then does |
|---|---|
| `setup`, no offer made | `step_over` to false, `Agenda.offer`. It waits for a choice, still at `setup` |
| `setup`, an Agenda chosen | begins season 1 with `FIRST_STANCE` |
| `income` | `enter(n, "council")`, then `Tribunal.begin` if `scrutiny.is_due()`, otherwise `Council.begin` |
| `council` | `enter(n, "diplomacy")`, `Challenges.begin` |
| `diplomacy` | `enter(n, "delegate")` |
| `delegate` | `enter(n, "actions")` |
| `actions` | `enter(n, "stance")`. In season 8 straight to the next line |
| `stance` | `enter(n, "rivals")`, `RivalTurn.run` |
| `rivals` | `season` S6: unused Influence to 0, `why` `season_end`; `Challenges.end_season`; then in season 8 `finish`, otherwise begins season `n + 1` |

**Beginning a season:** `enter(n, "income")`; the next Stance and gift come into force and are cleared as the next; `done_this_season` is emptied; `arenas.begin_season()`; the entry `stance`, with `who` `player` and `why` `stance:<id>`; `Income.run`.

A step at which the player chooses does not set `step_over`, so the loop stops there by itself.

### 4.2 `Actions`: the list

| Function | Does |
|---|---|
| `list(state)` | the entries of `Invest`, `Challenges`, `Agenda`, `RivalActions`, `GeneralActions`, one after another. That is the order of `season` A1 |
| `act(state, id, choice, boosts)` | passes it to the class that has the id. An unknown id is answered by `Answers.general` with `known` false |

## 5. `Game`: what the interface and the headless players use

`Game.start(data, rng)` gives a new game, or null if `data` has faults. The caller makes the generator and sets its seed before. `Game.from_state(state)` wraps a state that already exists. It is for tests, `use_game` of `screen` 12.5 included. The state is in `_state`, and only tests touch it.

### 5.1 Commands

Each answers `{ok, reason}`. Each works in the same way: note the number of public entries; call the function below; if it was accepted, keep that number for `log_from()` and call `Season.run_on`. Running on is part of the same command.

| Command (`screen` 12.3) | Calls | Step |
|---|---|---|
| `choose_origin(name, origin)` | `OriginFlow.choose_origin` | `setup` |
| `choose(choice)` | `OriginFlow.choose` | `setup` |
| `continue_origin()` | `OriginFlow.continue_on` | `setup` |
| `choose_order(order)` | `OriginFlow.choose_order` | `setup` |
| `choose_agenda(id)` | `Agenda.choose` | `setup`, with an offer open |
| `bring_censure(rival)` | `Council.bring_censure` | `council` |
| `sway(rival, side)` | `Tribunal.sway` while a tribunal sits, otherwise `Council.sway` | `council` |
| `vote(side)` | `Council.vote` | `council` |
| `call_vote()` | `Tribunal.call_vote` | `council` |
| `answer_event(choice, boosts = 0)` | `Challenges.answer` | `diplomacy` |
| `decline_event()` | `Challenges.decline` | `diplomacy` |
| `delegate(what)` | `Delegate.run` | `delegate` |
| `skip_delegate()` | `Delegate.skip` | `delegate` |
| `act(id, choice = "", boosts = 0)` | `Actions.act` | `actions` |
| `end_actions()` | `Season.end_actions` | `actions` |
| `choose_stance(stance, gift = "")` | `Season.choose_stance` | `stance` |

The names are those the screen uses, so the session passes each one on unchanged. `Game.COMMANDS` is the list of these sixteen names. Tests and headless players use it.

### 5.2 What can be read

Reading changes nothing and draws nothing. Everything given is a copy.

| Function | Gives | From | Key in `screen` 12.3 |
|---|---|---|---|
| `setup()` | the origin's step and what can be chosen | `OriginFlow.read` | `setup` |
| `view()` | 5.3 | `GameView.read` | `view` |
| `arenas()` | twelve reports | `ArenaReport.read` | `arenas` |
| `meeting()` | `council` C10, or `{}` | `Council.meeting` | `meeting` |
| `tribunal()` | `scrutiny` V2 | `Tribunal.read` | `tribunal` |
| `event()` | the waiting event with its entries, or `{}` | `Challenges.event` | `event` |
| `table()` | the opportunities with their entries | `Challenges.table` | `table` |
| `delegate_options()` | two entries | `Delegate.entries` | `delegate` |
| `stances()` | six entries | `Season.stance_entries` | `stances` |
| `actions()` | the list of actions | `Actions.list` | `actions` |
| `log_from()` | how many public entries there were before the last accepted command. 0 before the first | `Game` | for `page_entries` |
| `snapshot()` | 2.5. For tests only. It has secrets | `GameState.snapshot` | never |

### 5.3 `view()`, and how secrets stay out

`GameView.read(state)` **builds** the dictionary from what may be known. It never takes the snapshot and removes things, because then a new secret would be public until somebody remembered it.

| Key | From | Differs from the snapshot |
|---|---|---|
| `season`, `step`, `stance`, `next_stance`, `gift`, `next_gift`, `actions_left`, `influence`, `done_this_season`, `ending`, `ending_season`, `ending_step`, `setup` | the state | no |
| `log` | `game_log.public_entries()` | no |
| `wizard` | `Wizard.snapshot()` | adds `magery`, `free` (from `free_apprenti()`), and `modifiers`: for each of the four traits the list of `Rolls.modifiers`. `{}` before the wizard is made |
| `arenas`, `council`, `scrutiny`, `challenges` | `snapshot()` of the part | no. Nothing in them is secret |
| `agenda` | `Agenda.public_part` | adds `steps_needed`, `next`, `foundation`. Before an Agenda is chosen only the four fields of the snapshot |
| `rivals` | `Rivals.public_part` | `rivals` K2, and `line`: the place of the line they say now within its band (D3), counting from 0 |
| `schemer` | `Rivals.schemer`, `""` when the game is over | added |
| `tribunal_warning` | `Scrutiny.warning` | added |
| `secret_log` | `game_log.secret_entries()` | only there when the game is over |

`rng_state` is never there.

**The one place for each secret:**

| Secret | Held back in |
|---|---|
| a rival's Agenda, its kind, the plan | `Rivals.public_part` |
| the plan's entries in the log | `GameState.change_plan` |
| the rolls for a plan | `RivalTurn.act` |
| how far Censure set a plan back | `Council.meeting`, by leaving the numbers out of `changes` |
| who was dealt what | `Agenda.choose` |
| the generator | `GameView.read` |

A class that is given the state can read a secret. So everything in the table of 5.2 but `snapshot()` is under `rivals` K4, and no other public function may read `agenda` or `plan` of a rival.

## 6. What the screen needs: N1 to N8

| | Supplied by | In the form |
|---|---|---|
| N1 | `GameView` | `view().wizard`: `name`, `people`, `order`, `potence`, `charisma`, `foresight`, `magery`, the five Backgrounds, `busy`, `free` |
| N2 | `Rolls.modifiers`, through `GameView` | `view().wizard.modifiers[trait_id]`: list of `{source, amount}`. Dice against schemes and for Assess belong to no trait here and are read from `Balance.STANCES` |
| N3 | `Rolls.preview` | `preview.backlash_scrutiny`: `{before, after}`, `{}` if the roll is not Magery |
| N4 | `Delegate.entries` | `delegate_options()`: entries with `id` `delegate` and `choice` `aether` or `resources`, `gives` and `after` |
| N5 | `Challenges.event`, `Challenges.table` | `event()` and `table()`: `id`, `kind`, `place`, `rival`, `seasons_left`, `cost` and `entries`, each with `price` and `missing`. The title is found in the data with `id` |
| N6 | `Agenda.entries` | `foundation` in each entry: `{met, have, need, where}`. Also `view().agenda.foundation` |
| N7 | `Game` | `log_from()`. The new entries are `view().log` from that place on |
| N8 | `GameData.load_all` | `faults`, a list of messages. See section 7 |

## 7. Loading the data

`GameData` has the fields `names`, `origins`, `motions`, `rivals`, `agendas`, `tribunal`, `challenges`, each the `data` of its loader, and `faults`.

`GameData.load_all(replaced = {})`, static, gives a `GameData`:

1. It loads `assets/data/names.json` with `Names`.
2. It loads the others, each with the names and its limits, in this order:

| File in `assets/data/` | Loader | `limits` |
|---|---|---|
| `origins.json` | `OriginData` | `origin_scenes`: `ORIGIN_SCENES`; `name_max_length`: `NAME_MAX_LENGTH` |
| `motions.json` | `MotionData` | `seasons`: `SEASONS`; `rivals`: `RIVALS` |
| `rivals.json` | `RivalData` | `rivals`: `RIVALS`; `regard_min`: `REGARD_MIN`; `regard_max`: `REGARD_MAX` |
| `agendas.json` | `AgendaData` | `agenda_steps`: for each id in `AGENDAS` its `steps`; `rivals`: `RIVALS` |
| `tribunal.json` | `TribunalText` | `{}` |
| `challenges.json` | `ChallengeData` | `seasons`: `SEASONS`; `approaches_min`: `APPROACHES_MIN`; `approaches_max`: `APPROACHES_MAX`; `amount_max`: `CHALLENGE_AMOUNT_MAX`; `boost_limit_max`: `CHALLENGE_BOOST_LIMIT_MAX` |

3. `faults` has all messages, in that order. A fault in one file does not stop the others. Only if `names.json` gives no data at all do the others not run, since every one of their tokens would be reported.

- `replaced` is for tests: a file's name without `.json`, and a text to parse in place of the file.
- With any fault, `Game.start` gives null, and so no game begins. The messages are also written to the error output.
- `Names.load_file` is used in the form it has. If that is not `{data, faults}`, `GameData` adapts to it.
- `endings.json` belongs to the screen, and the rules may not name its loader (`screen` M2). The session calls it after `load_all` and adds its messages.
- The data is loaded once and shared by every game. Nothing may change it.

## 8. Two paths, call by call

Test Q12 follows both through `Game`.

### 8.1 An event answered with a boosted Magery roll that causes Backlash

This is `scrutiny` B3c: fixture T at step `diplomacy`, Scrutiny 2, 4 Æther, the event `sealed_granary`. The player sends approach 0 with 1 boost; `scrutiny` calls it approach 1, because it counts from 1 (section 11, row 24). The dice are `[1, 1, 5, 6]`.

| | Call | Does | Log entry |
|---|---|---|---|
| 1 | `Game.answer_event("sealed_granary:0", 1)` | notes the number of public entries | |
| 2 | `Challenges.answer(state, "sealed_granary:0", 1)` | | |
| 3 | `Answers.general(state, "diplomacy", true, 1)` | `""` | |
| 4 | `state.missing({"aether": 1})` | `{}` | |
| 5 | `Rolls.preview(state, "magery", {"difficulty": 2}, {"price": {"aether": 1}, ...})` | `Rolls.modifiers` gives an empty list; `Dice.preview`: 3 dice, 2 boosts available. `backlash_scrutiny` 2 to 3 | |
| 6 | `Rolls.boosts_ok(preview, 1)` | true | |
| 7 | `Rolls.roll(state, preview, 1)` | `Dice.roll` draws 4 dice. `success` true, `backlash` true, `spent` 1 | |
| 8 | `Challenges.resolve(state, "sealed_granary", 0, result)` | the rival concerned is settled: `state.rivals.least()` | |
| 9 | `state.spend_action(1, "challenge:sealed_granary")` | then `event` becomes `""` | `actions` 3 to 2, `why` `challenge:sealed_granary` |
| 10 | `state.pay({}, ...)`, `state.pay({"aether": 1}, ...)` | the shared cost, then the approach's | `aether` 4 to 3, `why` `challenge:sealed_granary` |
| 11 | `Rolls.settle(state, result, "sealed_granary", "challenge:sealed_granary")` | `change_background("aether", -1, ...)` | `aether` 3 to 2, `why` `boost:sealed_granary` |
| 12 | | `game_log.add` | `roll`, `why` `challenge:sealed_granary` |
| 13 | | `change_scrutiny(1, "backlash")` | `scrutiny` 2 to 3, `why` `backlash` |
| 14 | `Effects.apply(state, Effects.steps({"prestige": 1, "invest": 2}, "kem", "vendex"), ...)` | `change_background` | `prestige` 2 to 3, `why` `challenge:sealed_granary` |
| 15 | | `change_arena("player", "kem", 2, ...)` | `influence` in `kem` 0 to 2, `why` `challenge:sealed_granary` |
| 16 | `Challenges.resolve` | `game_log.add`; `step_over` is set to true | `challenge_done`, `approach` 0, `success` true |
| 17 | `Season.run_on(state)` | `enter(4, "delegate")`. That step waits | |
| 18 | `Game` | keeps the number from 1 for `log_from()` | |

The answer is `{ok: true, reason: ""}`. All eight entries are public, of season 4 and step `diplomacy`.

### 8.2 From choosing a Stance to the opening of the next Council

The position is that of `rivals` S5, at step `stance` of season 5, and besides: 0 actions left, 1 unused Influence, 4 Æther, 1 Ally, 1 Apprenti who is busy, 2 Resources, no lasting income, nothing on the table, and every motion drawn but `archive`. The player chooses `respite` with the gift `allies`. Arenas and dice are those of S5.

| | Call | Does | Log entries, in order |
|---|---|---|---|
| 1 | `Game.choose_stance("respite", "allies")` | notes the number of public entries | |
| 2 | `Season.choose_stance` | `Answers.general(state, "stance", true)`; sets `next_stance`, `next_gift`, `step_over` | |
| 3 | `Season.run_on` | `enter(5, "rivals")`, `RivalTurn.run` | |
| 4 | `RivalTurn.run`, `verum` | draws a place in `["vendex", "ocelots"]` and 4 dice, then `RivalTurn.act` | 1. `influence` of `verum` in `ocelots` 3 to 4. *Secret: `roll`; `plan` 4 to 5.* 2. `agenda_finished`. 3. `prestige` 3 to 2. All `rival:verum` |
| 5 | the same, `vendex` | draws a place in `["roth", "kem", "ithgar"]` and 4 dice | 4. `influence` of `vendex` in `kem` 1 to 2. *Secret: `roll`* |
| 6 | the same, `rutilis` | draws a place in `["indago", "ars"]` and 4 dice | 5. `influence` of `rutilis` in `indago` 2 to 3. *Secret: `roll`; `plan` 3 to 4* |
| 7 | `state.rivals.schemer()` | `verum`. Draws 4 dice, then the player's 5: Foresight 3 and `Rolls.modifiers(state, "foresight", "scheme")`, with Guarded still in force | |
| 8 | `RivalTurn.scheme("verum", ...)` | `arenas.strongest_arena("player")` is `kem`. Then `step_over` is set to true | 6. `roll`, `opponent` `player`. 7. `influence` in `kem` 3 to 2. 8. `scrutiny` 2 to 3. All `scheme:verum` |
| 9 | `Season.run_on`, end of the season | `state.set_influence(0, "season_end")`; `Challenges.end_season` has nothing to do | 9. `influence` 1 to 0, `season_end` |
| 10 | `Season.run_on`, season 6 begins | `enter(6, "income")`; `respite` comes into force; `arenas.begin_season()` | 10. `stance` `respite` |
| 11 | `Income.run` | `season` S3, parts 1 to 6. The player no longer leads Kem, so `arenas.benefits_due()` is empty | 11. `busy` 1 to 0, `apprenti_return`. 12. `actions` 0 to 2. 13. `influence` 0 to 2. 14. `aether` 4 to 6. 15. `allies` 1 to 2. 16. `scrutiny` 3 to 2. 12 to 16 have `stance:respite` |
| 12 | `Season.run_on` | `enter(6, "council")`. `scrutiny.is_due()` is false, so `Council.begin` draws one of the one motion left | 17. `motion` `archive` |
| 13 | `Season.run_on` | `step_over` is false. It stops | |

Entries 1 to 9 are of season 5, step `rivals`; 10 to 16 of season 6, step `income`; 17 of season 6, step `council`. The public log numbers nothing and shows no gap where a secret entry was written.

## 9. Files and order of work

### 9.1 The files that are there first

Being built now, and not changed by any order below: `balance.gd`, `dice.gd`, `game_log.gd`, `names.gd`, `wizard_name.gd`, `origin_data.gd`, `motion_data.gd`, `rival_data.gd`, `agenda_data.gd`, `tribunal_text.gd`, `challenge_data.gd`, the files in `assets/data/` that they load, and `tests/find_seed.gd`. They are called **Base** below.

### 9.2 Every file in `scripts/sim/`, and its order

An order has the name in bold. It owns the files beside it and no others. Godot writes a `.uid` file beside each script; it goes with the script.

| Order | File | Class | One purpose |
|---|---|---|---|
| **Core** | `game_state.gd` | `GameState` | One game: holds the parts, and is the one place where numbers change and are logged |
| | `wizard.gd` | `Wizard` | Traits, Backgrounds, Apprenti, what the Order gives |
| | `arenas.gd` | `Arenas` | Influence of every magus in every arena, and who leads |
| | `rivals.gd` | `Rivals` | The records of the three rivals, and what may be known of them |
| | `scrutiny.gd` | `Scrutiny` | Scrutiny, when a tribunal is due, the warning |
| | `council_state.gd` | `CouncilState` | The motion, sways and who voted together |
| | `agenda_state.gd` | `AgendaState` | The player's Agenda and how far it is |
| | `challenge_state.gd` | `ChallengeState` | What was drawn, what waits, what is on the table, lasting income |
| | `answers.gd` | `Answers` | The form of answers and entries, and the general reasons |
| | `rolls.gd` | `Rolls` | Modifiers, previews, boosts and Backlash of the player's rolls |
| | `effects.gd` | `Effects` | Applies and foresees what something gives |
| | `votes.gd` | `Votes` | Counts votes, and says who follows the player |
| | `game_data.gd` | `GameData` | Loads and checks every data file |
| **Origins** | `origin_flow.gd` | `OriginFlow` | The steps from a name to a finished wizard |
| **Income** | `income.gd` | `Income` | Step 1 |
| | `delegate.gd` | `Delegate` | Step 4 |
| | `general_actions.gd` | `GeneralActions` | Gather, Gather Allies, public service, Lie low |
| **Invest** | `invest.gd` | `Invest` | The action Invest and its contests |
| | `arena_report.gd` | `ArenaReport` | What is shown of each arena |
| **Council** | `council.gd` | `Council` | An ordinary meeting, Censure included |
| **Tribunal** | `tribunal.gd` | `Tribunal` | A tribunal |
| **Rivals** | `rival_turn.gd` | `RivalTurn` | Step 7 |
| | `rival_actions.gd` | `RivalActions` | Assess and Court |
| **Agenda** | `agenda.gd` | `Agenda` | The offer, the deal, steps, culminations, the vote |
| **Challenges** | `challenges.gd` | `Challenges` | Events and opportunities |
| **Join** | `season.gd` | `Season` | Which step comes next, the Stance, the end of a season and of the game |
| | `actions.gd` | `Actions` | The list of actions |
| | `game_view.gd` | `GameView` | `view()` |
| | `game.gd` | `Game` | The one object that the interface is given |

Where the specs suggested something else:

| Suggested | Here | Why |
|---|---|---|
| `season.gd` has the commands, `snapshot` and `view` | `game.gd`, `game_state.gd`, `game_view.gd` | The first orders need `snapshot`, and the last one needs the commands |
| `arenas.gd` says who would contest, and makes the report | `invest.gd`, `arena_report.gd` | So that the shared core stays small |
| `council.gd`, `agenda.gd`, `challenges.gd` hold their own state | three small files in Core | Tribunals, Income and the fixtures need that state before those rules exist |
| `scrutiny.gd` applies Backlash and writes the log | `rolls.gd`, `game_state.gd` | Backlash follows from a roll, and every change is logged in one place |
| `votes.gd` only counts | it also has `follows_player` and `rival_votes` | Three orders that are built side by side need them |

### 9.3 The order of work

```
Base  ->  Core  ->  Origins, Income, Invest, Council, Tribunal,   ->  Join  ->  Proof, Players  ->  Run
                    Rivals, Agenda, Challenges (side by side)                   (side by side)
```

| Order | Test files it owns, in `tests/` | Needs |
|---|---|---|
| **Core** | `fixtures.gd`, `test_game_state.gd`, `test_wizard.gd`, `test_arenas.gd`, `test_rivals.gd`, `test_scrutiny.gd`, `test_rolls.gd`, `test_effects.gd`, `test_votes.gd`, `test_game_data.gd` | Base |
| **Origins** | `test_origin_flow.gd` | Core |
| **Income** | `test_income.gd`, `test_delegate.gd`, `test_general_actions.gd` | Core |
| **Invest** | `test_invest.gd`, `test_arena_report.gd` | Core |
| **Council** | `test_council.gd` | Core |
| **Tribunal** | `test_tribunal.gd` | Core |
| **Rivals** | `test_rival_turn.gd`, `test_rival_actions.gd` | Core |
| **Agenda** | `test_agenda.gd` | Core |
| **Challenges** | `test_challenges.gd` | Core |
| **Join** | `game_fixtures.gd`, `test_season.gd`, `test_endings.gd`, `test_actions.gd`, `test_game.gd`, `test_game_view.gd` | all eight |
| **Proof** | `test_secrets.gd`, `test_whole_games.gd`, `test_worked_season.gd` | Join |
| **Players** | `players/sight.gd`, `players/sensible.gd`, `players/random.gd`, `test_players.gd` | Join |
| **Run** | `test_full_games.gd` | Players, Proof |

- **Proof** has no file of the game. It holds the tests that play many or long games, which would make Join too large for one session.
- **Run** plays the 500 games of `agendas` H5. The table of results in `agendas.md` is filled in by a spec order after it.
- No order touches the placeholder (`scripts/counter.gd`, `scripts/main.gd`, `tests/test_counter.gd`).
- **Faults in a finished file.** An order of the eight that misses something in Core does not change Core. It writes what it needs in its own file, and says so in its report. Join, Proof and Run may repair a fault in any file of `scripts/sim/` that their own tests show, and name it in the report. Players may not, because Proof works beside it.
- **Tests of Base.** If Core finds that a test given to Base in section 10.2 was not written, it says so in its report, and the planner plans it.

**Time.** The checks stop after 15 minutes in all (`.github/workflows/checks.yml`), and the 500-game run is part of them from then on. Run measures the whole test command and reports the time. If it is over 10 minutes, the planner must know. The number of games is not lowered. In the run the limits are checked on the state directly, and `snapshot()` is taken only for the games that are played twice.

## 10. Who covers what

### 10.1 Every rule

| Spec | Rule | File in `scripts/sim/` | Order |
|---|---|---|---|
| `dice` | R1 to R5, R7 to R10 | `dice.gd` | Base |
| | R6 | `rolls.gd` | Core |
| `wizard` | W1 to W5, W7 | `wizard.gd`; the changes in `game_state.gd` | Core |
| | W6 | `wizard_name.gd` | Base |
| | O1 | `origin_flow.gd` | Origins |
| | O2, O3, D2, D3, D4 | `origin_data.gd`, `names.gd` | Base |
| | D1 | `names.gd` | Base |
| `season` | S1, S2, S5, S6 | `season.gd` | Join |
| | S3 | `income.gd` | Income |
| | S4 | `delegate.gd` | Income |
| | T1 | `rolls.gd`; the numbers are in `balance.gd` | Core |
| | A1 | `actions.gd` | Join |
| | A2 | `answers.gd` | Core |
| | A3, A4, A5, A6 | `general_actions.gd` | Income |
| | E1, E2 | `season.gd`; `finish` in `game_state.gd` | Join |
| | R1 | `game.gd`, which is given the generator | Join |
| | R2, L1 | `game_state.gd` | Core |
| | L2 | `game_view.gd` | Join |
| `arenas` | R1, R6, R7, R8 | `arenas.gd`. Income benefits arrive in `income.gd` | Core |
| | R2 | `game_state.gd` | Core |
| | R3, R4, R9, R11 | `invest.gd` | Invest |
| | R5 | `effects.gd`, `game_state.gd` | Core |
| | R10 | `arena_report.gd` | Invest |
| `council` | C1 to C6, C8 to C11 | `council.gd` | Council |
| | C7 | `votes.gd` | Core |
| | D1, D2, D3 | `motion_data.gd` | Base |
| `rivals` | V1, V2, K1, K2, D3 | `rivals.gd`; the changes in `game_state.gd` | Core |
| | S1 to S5, K3 | `rival_turn.gd` | Rivals |
| | A1, A2 | `rival_actions.gd` | Rivals |
| | K4 | no file: `tests/test_secrets.gd` | Proof |
| | D1, D2, D4 | `rival_data.gd` | Base |
| `agendas` | G1 to G10 | `agenda.gd` | Agenda |
| | D1, D2, D3 | `agenda_data.gd` | Base |
| | H1 | `tests/players/sight.gd` | Players |
| | H2, H3 | `tests/players/sensible.gd` | Players |
| | H4 | `tests/players/random.gd` | Players |
| | H5 | `tests/test_full_games.gd` | Run |
| `scrutiny` | S1, V1 | `scrutiny.gd` | Core |
| | S2 | `game_state.gd` | Core |
| | B1, B2, B3 | `rolls.gd` | Core |
| | B4 | `dice.gd` | Base |
| | T1 | `season.gd`; `is_due` in `scrutiny.gd` | Join |
| | T2, T3, T4, T5, V2, V3 | `tribunal.gd` | Tribunal |
| | D1, D2 | `tribunal_text.gd` | Base |
| `challenges` | H1 to H7, H10, H11 | `challenges.gd` | Challenges |
| | H8 | `effects.gd` | Core |
| | H9 | `income.gd` | Income |
| | D1 to D5 | `challenge_data.gd` | Base |

The tables of numbers in every spec are in `balance.gd`, by Base.

### 10.2 Every headless test

Each test id is given to one order, which writes it. A test without an id is named by its rule. "Numbers" is the test that the constants have their values.

Many tests expect the game to be at the next step afterwards. An order of the eight cannot move on, because `Season` does not exist yet. It writes those tests with `Fixtures.at(state, step)` (section 10.4), which is right before and after.

**`dice`**

| Order | Tests |
|---|---|
| Base | R1, R2, R3, R4, R5, R7, R8, R9, R10, Numbers |
| Core | R6 |

**`wizard`**

| Order | Tests |
|---|---|
| Base | T12 to T20, T41 to T48, T50 |
| Core | T1 to T11, T21 to T23 |
| Income | T24 |
| Origins | T25 to T40, T49 |

**`season`**

| Order | Tests |
|---|---|
| Base | Numbers |
| Core | T1g to T1k, R2d |
| Income | S3a to S3i, S4a to S4g, T1a to T1f, A1a, A1b, A2b, A2d, A3a to A3e, A4a to A4g, A5a to A5e, A6a to A6d, L1b to L1d |
| Join | S1a to S1h, S2, S5a to S5e, S6a to S6c, A1c, A1d, A2a, A2c, A2e, A2f, E1a to E1k, E2a to E2c, R1a to R1c, R2a to R2c, L1a, L1f, L2b to L2d |
| Proof | L1e, L2a, Worked example |

**`arenas`**

| Order | Tests |
|---|---|
| Base | Numbers |
| Core | R1a to R1e, R2a, R6, R7i |
| Income | R7a to R7e, R7j to R7m, R8d, R11d |
| Invest | R2b, R3a to R3j, R4a to R4j, R8e, R9a to R9e, R10b to R10g, R11a to R11c |
| Council | R5c |
| Rivals | R5d, R7f, R7g, R8g |
| Challenges | R2c, R5a, R5b, R7h, R8f |
| Join | R1f, R7n, R8a to R8c, R10a |

The worked investments W1 to W12 are run by R4a and R9e, in Invest.

**`council`**

| Order | Tests |
|---|---|
| Base | D3a to D3c, D3e, D3f, Numbers |
| Core | C7a to C7o |
| Council | C1a to C1c, C2a to C2e, C3a to C3m, C4, C5a to C5i, C6, C7p, C7q, C8a to C8k, C9a to C9v, C10a to C10g, C11a to C11c, D3d, W1 to W10 |
| Tribunal | C3n |
| Join | C1d |

**`rivals`**

| Order | Tests |
|---|---|
| Base | D3d, D4a, D4b, D4d, Numbers |
| Core | V2a to V2h, S4a to S4f, K1a to K1j, D3a, D3b |
| Rivals | V2i, S2a to S2e, S3a to S3g, S4g to S4v, S5, A1a to A1i, A2a to A2h, K3a to K3e, D3c |
| Join | V1a to V1c, S1a to S1d |
| Proof | K4a to K4i, D4c, and the two parts of K4 without ids: 100 games for each Agenda, and the search of `scripts/ui/` |

**`agendas`**

| Order | Tests |
|---|---|
| Base | D3a to D3e, Numbers |
| Agenda | G1a to G1e, G2a, G2b, G3a to G3l, G4a to G4c, G5a to G5p, G6a to G6f, G7a to G7i, G8a to G8h, G9a to G9i, G10a to G10e, G10g |
| Join | G2c, G7j, G8i, G10f |
| Proof | G7k, G8j, G8k |
| Players | H1, H3a to H3p, H4a to H4c |
| Run | H5a to H5c, and the run itself |

**`scrutiny`**

| Order | Tests |
|---|---|
| Base | D2a to D2d, Numbers |
| Core | S1a to S1h, S2b, B1a to B1j, B2a to B2c, B3a, B4a, B4b, V1a to V1d, V1f, V1g |
| Income | V1e |
| Agenda | B3g, B3h |
| Challenges | B3b to B3f, B4c, B4d, V3d |
| Tribunal | T2a, T2d, T3a to T3k, T4a to T4i, T5a to T5e, T5g to T5i, V2a to V2c, V2e to V2g, V3a to V3c, W1 to W11 |
| Join | T1a to T1i, T2b, T2c, T2e, T5f, V2d |
| Proof | S2a |

The approach numbers in S2b, B3b to B3d, B4c and B4d count from 1. Section 11, row 24, gives them as the code has them.

**`challenges`**

| Order | Tests |
|---|---|
| Base | D4a to D4d, D4f, D4g, Numbers |
| Challenges | H1a to H1d, H2a to H2f, H3c to H3f, H3h, H4a to H4i, H5a to H5c, H5e, H6a to H6h, H7a to H7d, H7f, H8a to H8j, H9d, H10a to H10h, H11a to H11c, H12, H14, D4e, D5a to D5f |
| Join | H3a, H3b, H3g, H5d, H7e, H9a to H9c |
| Proof | H1e, H13 |

**Read by a person,** and given to no code order: `council` D3g, `rivals` D3e, `agendas` D3f, `scrutiny` D2e.

Tests that search `scripts/sim/` for texts read the folder when they run. So those of Base go on guarding every later file.

### 10.3 What waits, and for what

These tests concern the rules of one of the eight orders, but more than one rule class takes part in them. That order does not write them, and does not report them as missing. A test may stand in more than one row. What section 10.2 gives to Join or Proof and is not here is about how the rules join, and belongs to none of the eight:

| Rules of | Tests that wait for Join | Tests that wait for Proof |
|---|---|---|
| Income | `season` S1h, S6a to S6c, A2c, R1a; `arenas` R7n, R8a to R8c | `season` Worked example |
| Invest | `arenas` R1f, R8a to R8c, R10a; `rivals` V1b, V1c | |
| Council | `council` C1d; `season` S1h; `scrutiny` T1a, T1d, T1f to T1h, T2b, T2c, T2e | `agendas` G7k |
| Tribunal | `season` S1h, E1f, E1g, E1j, E2b; `scrutiny` T1a to T1i, T2b, T2c, T2e, T5f, V2d | `scrutiny` S2a |
| Rivals | `rivals` V1a to V1c, S1a to S1d; `season` S5a, S5b, S6a, E1b to E1e, E1k, R1b, L2b, L2d; `arenas` R1f, R7n, R8b, R8c; `scrutiny` V2d; `challenges` H7e | `rivals` K4, D4c; `season` L2a |
| Agenda | `season` A1c, E1a, E1h, E1i, E2a; `agendas` G2c, G7j, G8i, G10f; `rivals` V1a | `agendas` G7k, G8j, G8k |
| Challenges | `season` S1e to S1g; `challenges` H3a, H3b, H3g, H5d, H7e, H9a to H9c | `challenges` H1e, H13; `scrutiny` S2a |
| Origins | `season` S2, L1a | |

### 10.4 The helper: `tests/fixtures.gd`

Class `Fixtures`, all static, made by Core. It names no class of a later order.

| Function | Gives |
|---|---|
| `data(replaced = {})` | the shipped `GameData`, loaded once and kept; with `replaced`, a fresh one from `GameData.load_all` |
| `state(name, changes = {})` | a `GameState` in the fixture of that name, with the changes made |
| `given(preview, boosts, dice, opponent_dice = [])` | the result for given faces, from `Dice.resolve`. It reports an error if that is empty |
| `all_of(preview, boosts, face)` | the same with every die showing that face (`challenges`, fixture K) |
| `at(state, step)` | true if the game is at that step and waits there, or if the step before it is over. So "step `delegate`" can be tested before `Season` exists, and the test still holds afterwards |
| `entries(state, from = 0)` | the public entries from that place on, each as one short line, such as `aether 4 to 3 challenge:sealed_granary`, for comparing with the lists in the specs |
| `seed_where(run)` | calls `run(seed)` with 1, 2, 3 and so on up to 10,000, and gives the first for which it is true, or 0. `run` makes a fresh state each time. It is used where more is drawn than one roll. For one roll there is `find_seed.gd` |

**The fixtures:**

| Name | Spec |
|---|---|
| `F` | `season`, before "S1" |
| `G` | `arenas`, "The fixture" |
| `C` | `council`, "Rules" |
| `V` | `rivals`, "The fixture" |
| `N` | `agendas`, "The fixture". The change `foundation: true` adds the foundation |
| `T` | `scrutiny`, "The fixture". The change `step: "income"` gives "T before Income" |
| `K` | `challenges`, "The fixture". The changes `table` and `event` give "K with" |

**`changes`** is a dictionary. Everything in it is set directly, with no log entry, and the log begins empty. `rng` has seed 1.

| Key | Sets |
|---|---|
| `season`, `step`, `stance`, `gift`, `next_stance`, `next_gift`, `done`, `actions`, `influence` | the field of the state |
| `order` | the Order, and moves the player's starting 2 Influence there. Apprenti are not added |
| a trait, a Background, `busy` | that number |
| `scrutiny`, `survived`, `sitting` | that field |
| an arena's id | `[player, verum, vendex, rutilis]` |
| `regard`, `evidence`, `known`, `plan`, `finished`, `agendas` | a list of three, in table order. `finished` also sets the plan to 5 |
| `agenda`, `steps` | the player's Agenda, and steps done |
| `motions_drawn`, `motion`, `target`, `voted_with` | the field of `council` |
| `challenges_drawn`, `event`, `table`, `aether_income` | the field of `challenges`. `table` is a list of ids, each with 3 seasons left, or of `{id, seasons_left}` |
| `seed` | the seed of the generator |
| `data` | a `GameData` in place of the shipped one |

**What the fixtures leave open** is the same for all of them:

- The player's Agenda is `imperium`, `canto_magica` was turned down, and the rivals hold the others as in fixture V. Where a test names the player's Agenda with `agenda`, the rivals hold the other three in the order of the table, as in fixture N, and the one turned down is the first of the other kind.
- The name is the default, the people `human`, `setup` is at `done`, and nothing is drawn, on the table, finished or known.
- `this_start` and `last_start` are equal to the Influence of the fixture after the changes.
- **Fixture F at a later step** keeps every number of F, except that there are 3 actions left at each step after `income`. Income is not run first. So "F at `delegate`" has 3 Æther and 0 unused Influence.

**`tests/game_fixtures.gd`,** class `GameFixtures`, made by Join:

| Function | Gives |
|---|---|
| `game(name, changes = {})` | `Game.from_state(Fixtures.state(name, changes))` |
| `new_game(seed, origin, choices, order, agenda = "")` | a game sent through the setup commands. Without `agenda`, the first one offered |
| `first_available(game)` | the command of `season` R2a for the present state |
| `random_command(game, rng)` | a command picked from those available |

### 10.5 Testing a rule before the rules around it exist

1. **Put the game in the stated state** with `Fixtures.state`. Never play up to it.
2. **Call the rule class,** not `Game`. `Council.vote(state, "for")` ends with `step_over` true and goes no further.
3. **Give the faces** with `Fixtures.given` and call `apply`, `resolve`, `act` of `RivalTurn`, or `scheme`.
4. **In place of a rule that does not exist yet, use the change it would make.** A scheme that takes 1 Influence in Kem is `state.change_arena("player", "kem", -1, "scheme:vendex")`. Evidence used by Censure is `state.change_evidence("vendex", -2, "motion:censure")`.
5. **Read secrets and `view()`** through the part: `Rivals.public_part` and `Agenda.public_part` are what `view()` will hold.
6. **"Next season"** is what `agendas.md` says under "Given dice"; for arenas also `state.arenas.begin_season()`.
7. **A second meeting or draw** is `state.enter(season + 1, "council")` and `Council.begin(state)`.
8. A made-up challenge, motion or origin comes through `Fixtures.data(replaced)`, and the change `data` passes it to `Fixtures.state`.

### 10.6 Tests of this file

| | Order | Do | Expect |
|---|---|---|---|
| Q1 | Core | Each function in 2.3: once within the limits, once past each limit that there is, once with 0 | The right `before`, `after`, `amount`, `due`, `who`, `what`, `where`, `why`. No entry for 0. A plan only in the secret log |
| Q2 | Core | Search `scripts/sim/` for `game_log.change(` | Only in `game_state.gd` |
| Q3 | Core | For the success and the failure of every approach in the data, and the effects of every motion, on fixtures K and C and again with every number at its highest and at its lowest: `foresee`, then `apply` | The changes foreseen are the entries logged, `learned` and `busy` left out |
| Q4 | Core | Make one state and let it go. Then make 1,000 and let them go. Compare `Performance.get_monitor(Performance.OBJECT_COUNT)` before and after | Equal |
| Q5 | Core | `snapshot()` of a new state and of each fixture | The keys of 2.5, and only plain values. Equal for two states made alike |
| Q6 | Core | `load_all()`; then with a fault in `motions` and one in `tribunal`; then with `names` that is not JSON | No faults; both messages, in that order; the message about `names` only |
| Q7 | Core | `Rolls.preview` for Magery with Scrutiny 2, 5 and 6, with a price of 2 Scrutiny at 1 and at 5; for Charisma | `backlash_scrutiny` 2 to 3, 5 to 6, 6 to 6, 3 to 4, 6 to 6; `{}` |
| Q8 | Join | A new game: each of the sixteen commands at each step where it does not belong | `wrong_step`, and the same snapshot and `log_from()`. `COMMANDS` has the sixteen names of 5.1 and each is a function of `Game` |
| Q9 | Join | Set `step_over` at each step, in season 2 and in season 8, and call `run_on` | The steps of the table in 4.1 are gone through in its order, up to the next one where the player chooses, or to the ending. `step_over` is false |
| Q10 | Join | `log_from()` after an accepted command and after a refused one | The number of public entries before the accepted one, both times |
| Q11 | Join | `Game.start` with data that has a fault | null |
| Q12 | Join | The two paths of section 8 through `Game`, each with a seed from `seed_where` that gives the outcomes named. The faces need not match | Every entry named there, in that order, and nothing else in the public log |
| Q13 | Join | `view()` before the wizard is made, at each step, and after the game | The keys of 5.3, `wizard` with the fields of N1 and N2. `secret_log` only after the game |
| Q14 | Join | Each function in 5.2 but `snapshot()`: change everything in what it gives, and read it again | As before. The state is unchanged |
| Q15 | Join | 200 whole games by `first_available`, let go one by one; compare the object count as in Q4 | Equal |
| Q16 | Proof | Search `scripts/ui/` for `_state`, `GameState` and `secret_entries` | None found, also when the folder is not there |
| Q17 | Core | A new state with a new `Wizard` put into it: `take_order("ars")`, then `arenas.begin_season()`. Then `change_arena("player", "kem", 1, "test")` and `begin_season()` again | After the first, `influence`, `this_start` and `last_start` are equal in every arena, with `player` 2 in `ars`. After the second, `kem` has `player` 1 in `this_start` and 0 in `last_start`, and the two are equal everywhere else |

## 11. Differences between the specs

Where two specs say different things, or one says nothing that another needs. The last column is what to follow.

| | Where | The difference | Follow |
|---|---|---|---|
| 1 | `season` L1; `challenges` H11 | The first says an action's `why` is `action:<id>`. The second gives `challenge:<id>` to the action spent on an event or an opportunity | `challenge:<id>` for both. `action:take_opportunity` is never written |
| 2 | `season` L1, `arenas` R11, `rivals` K3; `screen` 8.2 | The line for an opposed roll names the rival. No spec puts the rival in the `roll` entry | The entry also has `opponent` (section 4) |
| 3 | `season` L1 | `stance` and `ending` have `who` and `why`, but no spec says which | `player`; `stance:<id>` and `ending:<id>` |
| 4 | `challenges` H10; `arenas` R9 | Both have a field `outcomes`. For challenges it is a list with one item for each number of boosts, each with lists of changes. For Invest it is one dictionary with `goes_in` and the rest | Each as written. They are told apart by the entry's `id` |
| 5 | `council` C10; `scrutiny` V2 | `changes` has `where` in the first and not in the second | `where` in both, `""` for Scrutiny and Prestige, as in the log |
| 6 | `season` R2 | The snapshot is said to hold everything that affects what comes later, but its table has no place for a half-played origin | One more field, `setup` |
| 7 | `season` R2; `wizard`, `arenas` | The contents of `wizard` and `arenas` are left to specs that do not give them | Section 2.5 |
| 8 | `wizard` O1 | Commands are refused, without a reason id | `wrong_step` and `unknown`, as everywhere |
| 9 | `wizard` O1; `screen` 12.3 | `continue`, and `continue_origin()` | `continue_origin()` |
| 10 | `season` A2; its test L1b and `wizard` W7 | The example in A2 has gathering give `{"aether": 2}`. Fixture F is Ordo Ars, where it gives 3 | `gives` includes the Order's extra. The example is another Order |
| 11 | `season`, fixture F | F is "about to begin Income", but most tests use it at a later step, and do not say whether Income was run | It was not. 3 actions left (section 10.4) |
| 12 | fixtures F, G, C, T, K | They do not say which Agendas are held, though rivals act in some of their tests | The deal of fixture V |
| 13 | `rivals` K2; `screen` 7.3 | The line a rival says now is readable, but is in no field, and the screen may not work it out | `line` in `view().rivals`: a place in the band, and no text |
| 14 | `scrutiny` B4; `screen` N3 | Scrutiny after a Backlash is to be shown. The preview of `dice` R8 has no field for it | `backlash_scrutiny`, added by `Rolls.preview` |
| 15 | `rivals` K2, `scrutiny` V1 | `schemer` and `tribunal_warning` stand beside the parts of `view()`, not in them | Top level of `view()` |
| 16 | `dice` R8, R9; `agendas` G10 | A price is something that is paid. In a price of Forbidden Arts, `scrutiny` is gained | `GameState.pay` raises it, and `missing` never names it |
| 17 | `council` C7; its section Code | `votes.gd` has `count` "and nothing about motions", but C7 lists three functions for others to use | All three are in `votes.gd` |
| 18 | `council` C5; `scrutiny` T4 | Sway moves a lean by 1 either way, or makes a rival abstain. The command, price and limit are the same | Two classes. `Game.sway` picks by whether a tribunal sits. `sways` holds -1 for a rival swayed in a tribunal |
| 19 | `season` A2, E2c; `wizard` O1 | After the end every command gives `game_over`; the origin's commands at `done` are only "refused" | `game_over` comes first for those too, then `wrong_step` |
| 20 | `season` L1 | Losing Apprenti can lower the number busy (`wizard` W5). No spec says whether that is logged | It is a changed number, so it has an entry, after the one for `apprenti` and with the same `why` |
| 21 | `challenges` D4c and the other loaders; `season` | "No game can be started" is given to the loaders, which start none | `Game.start` gives null (Q11). The tests of the loaders check the messages |
| 22 | `testing/simulation/sim.py`; `dice` R3, `rivals` S4 | The simulation gives a tie in a scheme to the player | The rival wins it. `hub/decisions.md`: a roll succeeds if successes reach the difficulty |
| 23 | `screen` N8; `screen` 9.3, M2 | One call is to run every loader, but that of `endings.json` is part of the screen | `GameData.load_all` runs those of the rules; the session adds the last |
| 24 | `scrutiny` S2, B3, B4; `challenges`, "Approach number" | `scrutiny` counts approaches from 1, in its table in S2 and in the tests S2b, B3b to B3d, B4c and B4d. `challenges` counts from 0 | `challenges`. Approach `n` in `scrutiny` is `<challenge>:<n-1>`, as listed below |
| 25 | `arenas` R1; its section Numbers | The kind of an arena stands in the table of R1, and comes from `names.json`. `Balance.ARENAS` has the ids only | The kind is read from `names.json`, by `Arenas.ids_of_kind`. The table is what test R1b compares with |

**Row 24 in full.** The tests of `scrutiny` that name an approach by number:

| Test | There | In the code | Trait |
|---|---|---|---|
| B3b, B3c | `sealed_granary`, approach 1 | `sealed_granary:0` | Magery |
| B3d, B4c | `vault_of_vendex`, approach 3 | `vault_of_vendex:2` | Magery |
| B4d | `vault_of_vendex`, approach 2 | `vault_of_vendex:1` | Foresight |
| S2b | each row of the table in S2 | one less than its column "Approach" | as in the table |

None of these goes against `hub/decisions.md`. Numbers were compared as well, and no two specs give a different value for the same one.

## 12. Cover of `hub/decisions.md`

| Decision | Here |
|---|---|
| Rules are in `scripts/sim/`, are `RefCounted`, and never need a scene | 1 |
| The interface calls the rules and implements none | 5; every reason, count and next step is given |
| One generator is passed in | 2.1, 5. Where it is used is `season` R1 |
| Balance numbers in one script | 9.1. No class here has a number of the rules |
| Names from one place; challenges, origins, motions, Agendas and rivals are data | 7. The rules know ids only |
| The rules keep secrets from the interface | 5.3; Q13, Q16, and `rivals` K4 |
| The season, in order | 4.1 |

## Open questions

Each has a default, used above. None stops the work.

1. **Are rules static functions, or objects?** Default: static functions on one state. They can be built side by side without knowing each other, and nothing has to be kept in step.
2. **Who moves the game on?** Default: `Season` alone, when a rule class says that its step is over.
3. **Are dice drawn before the price is taken?** Default: yes, inside one command, where it cannot be noticed. The log has the order of the rules.
4. **Is the state of the Council, the Agenda and the challenges part of the first order?** Default: yes, as three small files, because other orders and the fixtures need it.
5. **One joining order, or two?** The plan asked for one that joins and then the headless players. Default: a further order, Proof, takes the tests that play many games. It makes nothing new.
6. **Is Core one order?** Default: yes. Its classes are small, but there are thirteen, and it is the largest order with Join. If it must be split, the parts, `game_state.gd`, `answers.gd`, `game_data.gd` and `fixtures.gd` come first, with `votes.gd`, which `rivals.gd` calls. Then `rolls.gd` and `effects.gd` follow, each with its tests.
7. **Who repairs a fault found later?** Default: Join, Proof or Run, in the file where it is. The eight orders side by side change no file but their own.
8. **What if `names.json` cannot be read?** Default: only that is reported, since everything else would seem wrong too.
9. **May `view()` say which line a rival speaks?** Default: yes, as a number. It follows from Regard and the season, which are public.
10. **How long may the tests take?** Default: 10 minutes for everything, of the 15 that the checks allow. Whether the 500-game run fits is known only when it exists. If it does not, running it apart from the other checks is for the owner to decide.

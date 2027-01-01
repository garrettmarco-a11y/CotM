# Order 4: Spec: the season, Stances, general actions and endings

- Type: spec
- Maker: analyst-1

- Type: spec

## Goal
`hub/specs/season-and-stances.md` defines the frame that every other rule runs inside. Sources: `hub/decisions.md` (The season, in order; Stances; Actions; Length and endings), which wins, and `hub/gdd.md`.

It covers:
- The seven steps of a season in order, what the player may do in each, and what must happen before the next begins. Income needs its own exact internal order, because gains and limits interact.
- The five Stances and their numbers, Wary in the first season, and the choice Respite gives. State which Stance is in force during step 7, after next season's has been chosen.
- Delegate: once a season, no action, one free Apprenti.
- The action list: cost, once-a-season limits, and how an unavailable action is reported with its reason. Fully define Gather Æther or Resources, Gather Allies, Do a public service and Lie low. For the others, name the spec that defines them.
- When unused Influence is lost, and that ending the season with actions left is allowed.
- The four endings, exactly when each is checked, and which applies when two could, such as a rival finishing in the eighth season.
- What the state must expose so that two runs with the same seed and choices can be compared, and the rule that all randomness comes from one injected `RandomNumberGenerator`, drawn in a stated order.
- Log entries: every change to a number is recorded with what changed, by how much and why. Give the fields of an entry and the rule for secret information.

Leave to other specs, naming the file and not restating the rule: `dice-and-boosts.md`; `wizard-and-origins.md`; `arenas-and-influence.md` (Invest, arena benefits); `council-and-motions.md`; `rivals.md` (Assess, Court, what rivals do in step 7); `agendas.md` (Further your Agenda); `scrutiny-and-tribunals.md`; `challenges.md` (events and opportunities); `play-screen.md` (ending text). These are being written at the same time and may not exist yet.

Ids: Stances `respite`, `studious`, `guarded`, `wary`, `aggressive`; Backgrounds `aether`, `allies`, `apprenti`, `prestige`, `resources`. Rules live in `scripts/sim/` and numbers in `scripts/sim/balance.gd`.

## Scope
`hub/specs/season-and-stances.md` only.

## Done when
- Only that file is changed.
- The season order, every cell of the Stance table and every row of the action table in `hub/decisions.md` is covered or assigned to a named spec, and none is contradicted.
- One worked example follows a full season with every number before and after each step.
- Every rule has a test description with fixed inputs and an expected result, including one per Stance, one per ending, and the same seed and choices giving the same state.
- Edge cases covered: income at a limit of 10, no free Apprenti to delegate, and the game ending in the middle of a season.
- Choices the owner did not settle are listed under "Open questions" with the default taken.

# Order 8: Spec: the four Agendas and the simulated players

- Type: spec
- Maker: analyst-1

- Type: spec

## Goal
`hub/specs/agendas.md` defines how Agendas are offered, advanced and completed, and the headless players used to measure them. Sources: `hub/decisions.md` (Agendas), which wins, `hub/gdd.md`, and `testing/simulation/` for the sensible player.

It covers:
- The offer: one Scholarly and one Actuative at random, the player picks one, and the other three go to the rivals at random, one each. State when in the game this happens.
- Foundations, checked whenever the Agenda is advanced: the exact test for each of the four, and what happens when a foundation is lost after steps are done.
- Each step: roll, price, Scrutiny, number of steps, and the once-a-season limit with the culmination included. Prices are paid whether or not the roll succeeds.
- Imperium's choice of trait, and whether the region may change between steps.
- Culminations: the roll, the limit of 3 boosts, and the result of failing.
- Grand Councilor's vote: who votes and how, at least 4 votes for and more for than against, no swaying, a rival's second vote, and the result of failing.
- When the action is unavailable, with the reason shown for each case.
- The arenas a rival with each Agenda uses.
- The JSON format in `assets/data/agendas.json` with one complete example, and short text for each Agenda: what it is, its foundation, each step, success and failure, and completion by the player and by a rival. Text must not state what gods or magic really are and must name nobody from the timeline; see `hub/reference/setting-notes.md`.
- The headless players: a simple sensible player and a random one, each described as an ordered list of choices for every decision in a season, using only information a player could see. Define the run of 500 games for each Agenda with each player: seeds, what is printed, and what makes it fail. Success rates are printed, not required to reach a value.

Leave to other specs, naming the file and not restating the rule: rolls (`dice-and-boosts.md`), general vote counting (`council-and-motions.md`), rival plans and secrecy (`rivals.md`), endings (`season-and-stances.md`), Scrutiny limits (`scrutiny-and-tribunals.md`). These are being written at the same time and may not exist yet.

Ids: `canto_magica`, `forbidden_arts`, `imperium`, `grand_councilor`; arenas `kem`, `roth`, `ithgar`, `koinon`, `ocelots`, `alisei`, `indago`, `verum`, `ars`, `vendex`, `aedilis`, `rutilis`. Rules live in `scripts/sim/` and numbers in `scripts/sim/balance.gd`.

## Scope
`hub/specs/agendas.md` only.

## Done when
- Only that file is changed.
- Every bullet and every cell of the Agenda table in `hub/decisions.md` is covered and none is contradicted.
- For each Agenda there is a test description that completes it from a stated state with fixed outcomes, and one where the culmination fails.
- At least three worked Grand Councilor votes are given, including one with 4 votes for and one that has a majority but fewer than 4.
- Every decision in a season has a rule for both headless players.
- Choices the owner did not settle are listed under "Open questions" with the default taken.

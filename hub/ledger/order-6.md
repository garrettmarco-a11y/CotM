# Order 6: Spec: the Council, motions and Censure

- Type: spec
- Maker: analyst-1

- Type: spec

## Goal
`hub/specs/council-and-motions.md` defines an ordinary Council meeting from the motion being drawn to its result. Sources: `hub/decisions.md` (The Council), which wins, and `hub/gdd.md`.

It covers:
- Drawing a motion without repeats, and what happens to a drawn motion that the player replaces with Censure.
- The order inside the step: motion shown with every lean, own motion, sway, the player's vote, the count, the effect.
- Leans: the table, the addition for having voted publicly with a rival last season, exactly what counts as voting with them, and how a lean becomes a vote.
- Whether the player may abstain.
- Sway: twice per Council, its cost, its direction, and when it is unavailable.
- Votes: the player's Order, the three rival Orders, the two Orders without a rival, a second vote for a rival who has completed their Agenda, and a tie failing.
- The exact effect of each of the eight motions when it passes, including who counts in `envoys` and `roads`, ties for most Influence, ties for highest Regard, and losses at zero. State what happens when a motion fails.
- Censure: requirements, price, how each rival votes, the effects of passing and failing, whether it can be swayed, and how much Evidence is used.
- The JSON format in `assets/data/motions.json` with one complete example, and new short descriptive text for each motion. The rules contain no motion text.
- What the player is shown before voting: the leans, the count as it stands, and the effect.

Text must be true both for the Magi's beliefs and for the setting's hidden truth, must not state what gods or magic really are, and must name nobody from the timeline. See `hub/reference/setting-notes.md`.

Leave to other specs, naming the file and not restating the rule: tribunals (`scrutiny-and-tribunals.md`), the Grand Councilor vote (`agendas.md`), Regard and gaining Evidence (`rivals.md`), Influence (`arenas-and-influence.md`). Define vote counting so those two votes can reuse it. These specs are being written at the same time and may not exist yet.

Ids: motions as in `hub/decisions.md`; Orders `indago`, `verum`, `ars`, `vendex`, `aedilis`, `rutilis`. Rules live in `scripts/sim/` and numbers in `scripts/sim/balance.gd`.

## Scope
`hub/specs/council-and-motions.md` only.

## Done when
- Only that file is changed.
- Every bullet and every motion row under The Council in `hub/decisions.md` is covered and none is contradicted.
- At least five worked counts are given, including a tie, an Order without a rival voting with the player and one abstaining, a rival with two votes, and a Censure.
- Every rule has a test description with fixed inputs and an expected result, including one for each motion passing.
- Choices the owner did not settle are listed under "Open questions" with the default taken.

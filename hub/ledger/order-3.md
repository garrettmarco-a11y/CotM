# Order 3: Spec: the wizard and origins

- Type: spec
- Maker: analyst-1

- Type: spec

## Goal
`hub/specs/wizard-and-origins.md` defines the player's wizard, the two origins and their data format. Sources: `hub/decisions.md` (The wizard), which wins, `hub/reference/stage-1-origins.md` for the text, and `hub/reference/setting-notes.md`.

It covers:
- Starting traits and Backgrounds, their limits, and what happens when a change would pass a limit.
- Magery as the rounded average of the other three traits, kept apart from bonuses such as Indago's die.
- Free and busy Apprenti as state: what counts toward the total, and what happens if Apprenti are lost while some are busy.
- The wizard's name: default, permitted length, and what happens when it is empty.
- Origin flow: choose `urchin` or `devotee`, play three scenes with one choice each (+1 to the named trait), read the text after the last choice, then choose Indago, Ars or Aedilis. Include the devotee text that follows its second choice.
- What each of the three Orders gives the player, and when it applies.
- The JSON format for origins in `assets/data/origins.json`, with the shared third scene stored once, a complete example of one scene, and the checks a loader makes.
- `assets/data/names.json`: the single source for display names of places, peoples, Orders and arenas, keyed by id. Use the spellings in `hub/decisions.md`. Rival names are in `rivals.md`.

Leave to other specs, naming the file and not restating the rule: rolls (`dice-and-boosts.md`), Influence (`arenas-and-influence.md`), when Apprenti return (`season-and-stances.md`), layout (`play-screen.md`). These are being written at the same time and may not exist yet.

Ids: traits `potence`, `charisma`, `foresight`, `magery`; Backgrounds `aether`, `allies`, `apprenti`, `prestige`, `resources`; arenas `kem`, `roth`, `ithgar`, `koinon`, `ocelots`, `alisei`, `indago`, `verum`, `ars`, `vendex`, `aedilis`, `rutilis`. Rules live in `scripts/sim/`, contain no origin text, and keep numbers in `scripts/sim/balance.gd`.

## Scope
`hub/specs/wizard-and-origins.md` only.

## Done when
- Only that file is changed.
- Every bullet under The wizard in `hub/decisions.md` is covered and none is contradicted.
- Every scene and choice in `hub/reference/stage-1-origins.md` for the two origins is mapped to an id and a trait. Owner text is quoted unchanged or referred to by scene.
- A table gives the Magery value for at least five trait combinations, including one that rounds up and one that rounds down.
- Every rule has a test description with fixed inputs and an expected result, including playing both origins to each of the three Orders.
- Choices the owner did not settle are listed under "Open questions" with the default taken.

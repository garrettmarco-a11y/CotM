# Order 10: Spec: challenges and their data format

- Type: spec
- Maker: analyst-1

- Type: spec

## Goal
`hub/specs/challenges.md` defines how challenges are drawn and resolved, and the data format that lets a new one be added with no new code. Sources: `hub/decisions.md` (Challenges; the season; Take an opportunity), which wins, `hub/reference/challenges.json` as the data and `hub/reference/stage-1-challenges.md` as its readable form.

It covers:
- Drawing one challenge each season, each at most once per game.
- Events: answered for 1 action or declined for nothing, in the season they arrive. State what happens when no approach can be paid for.
- Opportunities: on the table for three seasons including the one they arrive in, taken for 1 action in the action step, and exactly when they leave.
- The order of resolution: check it can be paid, pay the shared cost and the approach's cost, boost, roll, apply the effects, show the text. State whether something spent as a cost can also be used as a boost.
- Approaches with no roll, and approaches with their own boost limit.
- Every field of the JSON format: type, whether it is required, its default and permitted values. Every cost and effect key found in the data, with its exact meaning, including `invest`, `clue`, `regard` and `aether_income`.
- What the arena values that are not arena ids mean, and which rival is meant when none is named, with ties.
- That Influence from an effect is a direct change and not a contested investment, and what happens at each limit.
- The checks a loader makes, and how it reports a bad entry.
- What an approach shows before the player commits: chance with its parts, price, success and failure effects, and the reason when it cannot be chosen.
- Where the data lives: the game loads `assets/data/challenges.json`, which a later code order copies unchanged from `hub/reference/challenges.json`.

Leave to other specs, naming the file and not restating the rule: rolls and chance (`dice-and-boosts.md`), the season's steps (`season-and-stances.md`), Influence limits (`arenas-and-influence.md`), Evidence and Regard (`rivals.md`), Backlash (`scrutiny-and-tribunals.md`). These are being written at the same time and may not exist yet.

Ids: traits `potence`, `charisma`, `foresight`, `magery`; Backgrounds `aether`, `allies`, `apprenti`, `prestige`, `resources`. Rules live in `scripts/sim/`, contain no challenge text, and keep numbers in `scripts/sim/balance.gd`.

## Scope
`hub/specs/challenges.md` only. If `challenges.json` and `stage-1-challenges.md` disagree, do not change them; list the difference under "Open questions".

## Done when
- Only that file is changed.
- Every key and every distinct arena and trait value that occurs in `hub/reference/challenges.json` is defined. A verifier can list them with a short script and find each in the spec.
- The spec states whether the two reference files agree for all twelve challenges, with any differences listed.
- Two worked resolutions are given in full, one with a roll and one without, with the state before and after.
- Every rule has a test description with fixed inputs and an expected result, including one that resolves every approach of every challenge both ways, and one that adds a challenge by data alone.
- Choices the owner did not settle are listed under "Open questions" with the default taken.

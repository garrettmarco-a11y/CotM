# Order 7: Spec: rivals, Regard, Evidence and schemes

- Type: spec
- Maker: analyst-1

- Type: spec

## Goal
`hub/specs/rivals.md` defines what the three rivals are, what they do each season, and what the player can learn about them. Sources: `hub/decisions.md` (Rivals; the Assess and Court actions; the rule that secrets are kept from the interface), which wins, and `hub/gdd.md`.

It covers:
- Rival state: Order, Regard from -3 to 3, plan, Evidence, assigned Agenda, whether it is complete.
- What rivals do in step 7, in exact order: which rival goes first, investing 1 Influence in a random arena of their Agenda, the plan roll, completion at 5 and its consequences, then schemes. State what happens when the chosen arena is already at 10.
- Schemes: which rival, the condition, the opposed roll, the modifiers that apply to the player's side, the result of a tie and of no successes, which arena is hit when several are equally strong, and what the player is told. The owner's wording and `testing/simulation/sim.py` may differ on ties: follow `hub/decisions.md` and list the difference as an open question.
- Assess and Court a rival: roll, effect, limits, and when each is unavailable.
- Evidence: what is revealed at 1 and at 2, whether knowledge stays after Evidence is spent, and whether Evidence has a maximum.
- Secrecy: exactly what the interface can read about a rival at each level of knowledge, how the log words a rival's actions without revealing their Agenda, and how a test proves that no secret can be read or logged early. Influence in every arena is always visible.
- The JSON format in `assets/data/rivals.json` with one complete example: id, name, people, Order, starting Regard, description and motion leans or a reference to them. The rules contain no rival names.
- Short lines for each rival to use when Regard is low, middling and high. Text must not state what gods or magic really are and must name nobody from the timeline; see `hub/reference/setting-notes.md`.

Leave to other specs, naming the file and not restating the rule: rolls (`dice-and-boosts.md`), contested investments by the player (`arenas-and-influence.md`), votes and Censure (`council-and-motions.md`), which arenas each Agenda uses and how Agendas are dealt (`agendas.md`), Stances (`season-and-stances.md`). These are being written at the same time and may not exist yet.

Ids: Orders `verum`, `vendex`, `rutilis`; Agendas `canto_magica`, `forbidden_arts`, `imperium`, `grand_councilor`. Rules live in `scripts/sim/` and numbers in `scripts/sim/balance.gd`.

## Scope
`hub/specs/rivals.md` only.

## Done when
- Only that file is changed.
- Every bullet and every rival row under Rivals in `hub/decisions.md` is covered and none is contradicted.
- A table states, for Evidence 0, 1 and 2, for a completed Agenda and for the end of the game, what can be read.
- One worked step 7 shows all three rivals acting, with given dice and the resulting state.
- Every rule has a test description with fixed inputs and an expected result, including the secrecy rule and ties in Regard.
- Choices the owner did not settle are listed under "Open questions" with the default taken.

# Order 11: Spec: the play screen, from title to ending

- Type: spec
- Maker: analyst-1

- Type: spec

## Goal
`hub/specs/play-screen.md` defines everything the player sees and clicks, from launch to starting over. Sources: `hub/decisions.md`, which wins, `hub/gdd.md` (The screen; Pillars), and the acceptance lines in `hub/roadmap.md`.

It covers:
- The flow: name a wizard, choose an origin, three scenes, choose an Order, choose one of two Agendas, eight seasons, the ending, start over.
- The layout: centre table with a seat for each Order, left panel for the wizard, right panel for the arenas, log along the bottom. Give the window size, the smallest supported size, and what scrolls.
- Each step of a season as a screen state: what is shown in the centre, which controls exist, and what moves to the next step. Include ordinary motions, sway, Censure, tribunals, events, opportunities, Delegate, each action, the Stance choice, and a summary of what rivals visibly did.
- The roll panel used everywhere: chance, its parts, difficulty or the opponent's dice, price, rewards and consequences, and boost controls that update the chance before the player commits. Then the dice and the result.
- Unavailable actions and approaches: shown, disabled, with the reason readable.
- The arenas panel: the player's and every rival's Influence in each, who leads, the benefit, and what changed last season.
- What is shown about each rival at each level of knowledge, using only what the rules allow the interface to read.
- The log: every changed number with its reason, grouped by season.
- The ending: which of the four it is, what became of the wizard and of each rival, all Agendas revealed, and a control to start over. Write this text and give the format of `assets/data/endings.json` that holds it. Text must not state what gods or magic really are and must name nobody from the timeline; see `hub/reference/setting-notes.md`.
- Colours for each Order as in `hub/gdd.md`, readable in both text and markers, and never the only way to tell Orders apart.
- The font: use the engine's default font unless it lacks a needed letter, with a test that every character in the game's data, including Æ and æ, has a glyph.
- How the work divides into separate scenes under `scenes/` and scripts under `scripts/ui/`, so that later code orders can build them side by side without sharing files. The interface calls the rules in `scripts/sim/` and implements none.

Leave to other specs, naming the file and not restating the rule: `dice-and-boosts.md`, `wizard-and-origins.md`, `season-and-stances.md`, `arenas-and-influence.md`, `council-and-motions.md`, `rivals.md`, `agendas.md`, `scrutiny-and-tribunals.md`, `challenges.md`. These are being written at the same time and may not exist yet. Where the screen needs information from the rules, say what it needs, not how it is calculated.

## Scope
`hub/specs/play-screen.md` only.

## Done when
- Only that file is changed.
- Every bullet under The screen in `hub/gdd.md` is covered, and nothing contradicts `hub/decisions.md`.
- Each of the seven season steps in `hub/decisions.md` has a screen state with its controls and its way forward, and no state is without a way forward.
- There is a simple text sketch of the main layout, and a list of scenes and scripts with one purpose each.
- Ending text exists for all four endings and for each rival with their Agenda finished and unfinished.
- Each requirement is marked as checked by a headless test or by a person, with the steps. They include playing from launch to an ending and starting over with no state left from the last game.
- Choices the owner did not settle are listed under "Open questions" with the default taken.

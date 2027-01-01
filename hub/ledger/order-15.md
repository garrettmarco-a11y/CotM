# Order 15: Spec: how the rules code fits together, and who builds which file

- Type: spec
- Maker: analyst-1

- Type: spec

## Goal
`hub/specs/rules-code.md` says how the classes in `scripts/sim/` share one game state, which functions each offers to the others, and how the work divides into code orders that can be built side by side. The ten merged specs say what each rule does, and each suggests its own files, but none says how they meet. This file settles that. It does for the rules what section 12 of `hub/specs/play-screen.md` does for the screen.

It covers:
- **The state.** Which object holds the wizard, arenas, Council, rivals, Agenda, Scrutiny, challenges, season, log and generator, and how a rule class reaches the parts it does not own. Who may change each number, so that limits and log entries are applied in one place.
- **Files.** Every file in `scripts/sim/` with its class name, its one purpose and the spec rules it covers. Start from the files the specs suggest and settle any clash.
- **Functions between files.** For each class, the functions other classes call, with arguments, return value and what they log. Include: a change to a Background, Scrutiny, Regard, Evidence, Influence in an arena and unused Influence; paying a price; paying boosts from a roll result; the list of dice modifiers for a player's roll in the order Order, Stance, arena; applying a dictionary of effects, which general actions, motions and challenges share; counting votes; and the split into a part that draws and a part that takes given faces.
- **The game object.** The full list of commands with arguments and answers, matching section 12.3 of `play-screen.md`; what can be read (`view()`, `snapshot()`, `meeting()`, `tribunal()`, the arenas report, the list of actions, the waiting event and the table); how each class adds its part to `snapshot()` and leaves its secrets out of `view()`; and how steps that need no input run on.
- **The needs N1 to N8** in section 12.4 of `play-screen.md`: which class supplies each, in what form.
- **Loading the data.** One call that loads `names.json` first, then every other data file, passes each loader its limits from `Balance`, and returns all messages.
- **Tests.** One helper under `tests/` that builds the fixtures of the specs (F, G, K, V, T, N and the one in `council-and-motions.md`), how a test puts a game into a stated state, and how a rule is tested before the rules around it exist.
- **Order of work.** A first order with the shared core, then orders that can be built at the same time, each owning its files and sharing none, then the order that joins them into a whole game, then the headless players and the 500-game run. Each should fit one session. For each, list its files, the spec rules and test ids it covers, and the tests that must wait for a later order. Every test marked as headless in the specs of the rules is given to exactly one order.
- **Differences between specs.** Anything two specs say differently about the same number, name, order of events or field, with the reading to follow. `hub/decisions.md` wins.

These parts are being built now and are fixed. Use them as they are:
- `Balance` (`scripts/sim/balance.gd`): every constant of the specs, by the names in their tables. `STANCES[id]` is `{actions, influence, aether, gift, scrutiny, dice, scheme_dice, assess_dice}`. `ARENA_BENEFITS[id]` is `{income, dice}`. `AGENDAS[id]` is `{foundation, traits, price, step_scrutiny, steps}`.
- `Dice` (`scripts/sim/dice.gd`): static functions as in R9 of `dice-and-boosts.md`. `tests/find_seed.gd` finds a seed for an outcome.
- `GameLog` (`scripts/sim/game_log.gd`): `season`, `step`, `change(who, what, where, before, after, due, why, secret = false)`, `add(kind, who, why, extra = {}, secret = false)`, `public_entries()`, `secret_entries()`, `public_count()`.
- `Names` (`scripts/sim/names.gd`): static `parse(text)`, `check(data)`, `load_file(path)`, `display(names, id)`, `in_text(names, id)`, `fill(names, text)`. `WizardName.clean(typed, default_name, max_length)` in `scripts/sim/wizard_name.gd`.
- Loaders `OriginData`, `MotionData`, `RivalData`, `AgendaData`, `TribunalText` and `ChallengeData`, in `origin_data.gd`, `motion_data.gd`, `rival_data.gd`, `agenda_data.gd`, `tribunal_text.gd` and `challenge_data.gd`. Each has static `parse(text, names, limits)` and `load_file(path, names, limits)`, which return `{data, faults}`, and `check(data, names, limits)`, which returns the list of faults. Keys of `limits`: origins `origin_scenes`, `name_max_length`; motions `seasons`, `rivals`; rivals `rivals`, `regard_min`, `regard_max`; agendas `agenda_steps` (id to number of steps), `rivals`; tribunal none; challenges `seasons`, `approaches_min`, `approaches_max`, `amount_max`, `boost_limit_max`. `rivals` is the list of rival ids.

Do not restate rules. Name the spec and the rule id.

## Scope
`hub/specs/rules-code.md` only. If another spec has a fault, list it under differences and do not change that spec.

## Done when
- Only that file is changed.
- Every rule id in the nine specs of the rules (all but `play-screen.md`) is assigned to a file and to an order of work.
- No file is owned by two orders of work, and no order that is to be built side by side with another needs a file that the other makes.
- Every command in section 12.3 and every need N1 to N8 in section 12.4 of `play-screen.md` has a function or field that supplies it.
- Two paths are traced call by call, with the log entries in order: answering an event with a boosted Magery roll that causes Backlash, and choosing a Stance up to the opening of the next Council.
- Nothing contradicts `hub/decisions.md`: rules are `RefCounted` and need no scene, one generator is passed in, and the interface cannot read a secret.
- Choices made here are listed under "Open questions" with the default taken.

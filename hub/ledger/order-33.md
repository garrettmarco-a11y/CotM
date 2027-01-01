# Order 33: Rules: the player's Agenda, from the offer to its completion

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/agendas.md (G1 to G10), with hub/specs/rules-code.md (sections 1 to 4, 10 and 11)

## Goal
The order called **Agenda** in section 9 of `hub/specs/rules-code.md` is built: two Agendas are offered, one is chosen, the other three are dealt to the rivals in secret, and the player's own is advanced step by step to its culmination.

`scripts/sim/agenda.gd`, `class_name Agenda`, has `offer`, `choose`, `entries`, `act`, `apply`, `foundation` and `public_part`, with exactly the arguments and return values of section 4. All are static and take the `GameState` first. Read `rules-code.md` first. Where specs differ, follow its section 11.

Keep in mind:
- The offer is always one Scholarly and one Actuative.
- Who was dealt what is written only to the secret log.
- Drawing and applying are two functions (section 3.5). The Grand Councilor vote draws nothing.
- The price is paid whether or not the roll succeeds. Scrutiny in a price is gained (section 11, row 16).
- The Agenda is advanced once a season at most, culmination included, and only with its foundation in place. Every entry of `further_agenda` has `foundation`, in place or not.
- Completing it ends the game with `GameState.finish("agenda_completed")`, after any Backlash and after the `agenda_completed` entry.
- `choose` sets `state.step_over` and goes no further. `Season` does not exist yet. Name no class of another order.
- Numbers change only through the functions of `GameState`, and the numbers of the rules come from `Balance`.

## Scope
New files only: `scripts/sim/agenda.gd`, `tests/test_agenda.gd`, and the `.uid` files Godot makes for them. Other orders are being built at the same time, so change nothing else. If Core lacks something, write it in your own file and say so in the report.

## Done when
- The import and the tests in the top-level README pass.
- These tests exist and pass, each found by its spec and id:
  - `agendas.md`: G1a to G1e, G2a, G2b, G3a to G3l, G4a to G4c, G5a to G5p, G6a to G6f, G7a to G7i, G8a to G8h, G9a to G9i, G10a to G10e, G10g
  - `scrutiny-and-tribunals.md`: B3g, B3h
- A test completes each of the four Agendas from its first step with given dice, or for Grand Councilor with its vote, and finds the ending `agenda_completed`.
- A test shows that `entries`, `foundation` and `public_part` change nothing and draw nothing.
- A test shows that every refused command leaves `snapshot()`, the generator's state and the log as they were.
- No file outside the scope is changed.
- Tests that section 10.3 lists as waiting for Join or Proof are not written and are not missing.

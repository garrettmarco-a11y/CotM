# Order 54: Spec: what a rival's card says about their Agenda

- Type: spec
- Maker: analyst-1

- Type: spec

## Goal
Once the player has found out which Agenda a rival has, the rival's card shows a text that speaks about the rival. Now it shows the text written for the player, so the card of a rival reads "There is an older chair in the cellar, and you have measured it" or "You mean to finish it".

Settled: each Agenda gets a second text, written about a colleague who is working on it. The text for the player stays as it is and is still shown on the card where the player chooses an Agenda.

Change these places and nothing else:
- `hub/specs/agendas.md`:
  - D1: a new required field of an Agenda, a string named `rival_text`, and when it is shown.
  - D2: the four new texts, in the whole file as it stands there, directly after `text`.
  - The rules for the texts: what holds for the new one.
  - D3: that the loader checks it like the other texts, and a row among the faulty copies in D3b for it being missing.
- `hub/specs/play-screen.md`:
  - 7.3: the row for a known Agenda says `They are working on Canto Magica.` and its `rival_text`.
  - F4: that no card speaks to the player about what the rival wants.
  - If `Library` needs a function for it, name it, so that the code order does not have to choose: `agenda_rival_text(agenda)`.

Each new text:
- is one to three short sentences in the voice of the others, and can stand directly after `They are working on <title>.`
- calls the rival "they", names nobody, and never says "you" of someone who wants the Agenda
- is true for each of the three rivals, whatever their Order, and at any point of their plan. It does not say how far they are
- gives no numbers of the rules, and promises no effect that the Agenda does not have
- never says what gods, magic or the things in the vault are, and is true under both readings in `hub/reference/setting-notes.md`
- does not use "god" or "machine" (D3e), and uses only characters that section 11 of `play-screen.md` says the font has

## Scope
`hub/specs/agendas.md` and `hub/specs/play-screen.md`. The data, the loader, `library.gd` and the card are changed by a code order after this one.

## Done when
- Both specs agree with each other on the field's name, where it is shown and what the loader checks.
- The JSON in D2 is still valid, has `rival_text` in all four Agendas, and is otherwise the same as before.
- Each of the four texts has been read against every rule above, for each of the three rivals, and the report says so.
- No other rule, number or text has changed. The table of results with `PENDING` is untouched.
- The checks in the top-level README pass, since some tests read `play-screen.md`, and their output is in the report.

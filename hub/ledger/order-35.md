# Order 35: Screen: every log entry as a line of text

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/play-screen.md (8, 8.1, 8.2, 8.3, 12.1)

## Goal
Every entry of the public log can be turned into the one line the player reads, so that the log can say why each number changed. The panel that shows the lines comes in a later order.

`scripts/ui/log_lines.gd`, `class_name LogLines`, a script without a scene, with static functions:
- `line(library: Library, entries: Array, index: int) -> String`: the line for the entry at that place. It is given the whole public log because some lines need an earlier entry. For example, a change with `why` `motion:censure` names its target, which stands in the `motion` entry before it.
- `heading(season: int) -> String`: `Before the first season` for 0, otherwise `Season 1` and so on.

A comment at the top explains both, so that later orders can use them without reading the code.

The fields of the entries are in these specs:
- `season-and-stances.md` L1: changes, `roll`, `stance`, `ending`
- `arenas-and-influence.md` R11: `invest`
- `council-and-motions.md` C11: `motion`, `sway`, `vote`
- `rivals.md` K1 and K3: `learned`, `agenda_finished`, schemes
- `agendas.md` G10: the Agenda's entries, and a `vote` with `motion` `grand_councilor`
- `challenges.md` H11: the entries of challenges
- `scrutiny-and-tribunals.md`: `tribunal`, `verdict`
- `rules-code.md` section 4 and section 11, rows 1 to 3: `opponent` and `opponent_parts` of a roll, and the `who` and `why` of `stance` and `ending`

The result inside a `roll` entry is that of `dice-and-boosts.md` R10.

Keep in mind:
- Names and titles come from `Library`, and words and every written chance from `Words`. Both are merged and are not changed here. Phrases that only the log uses, such as `they are back`, are in `log_lines.gd`.
- It names no class of `scripts/sim/` except `Balance` (check M1). The rule classes that write most of these entries are being built at the same time, so the tests use made-up entries.
- An unknown `kind`, `what` or `why` is shown as its id, and an error is reported.
- Use only characters that section 11 of the spec says the font has.
- If a line needs a field that no spec gives, take the safest default and report it.

## Scope
New files only: `scripts/ui/log_lines.gd`, `tests/test_ui_log_lines.gd`, and the `.uid` files Godot makes for them. Other orders are being built at the same time, so change nothing else.

## Done when
- The import and the tests in the top-level README pass, M1 and the font check included.
- G1 of 8.3 exists and passes: every row of the tables in 8.1 and 8.2, with a made-up entry, gives the line of the spec, filled in.
- G2 exists and passes with made-up entries: `Actions left 3 to 2 (-1): Gather Æther or Resources.` and `Æther 9 to 10 (+1 of +3): Gather Æther or Resources.`
- Tests cover a change that did nothing (`stays`), a rival's own investment both below and at the limit, a roll that fails, an opposed roll, a scheme, and a `vote` for Grand Councilor.
- A test shows that two Censures in one log each name their own target.
- No line in these tests has a brace, an id with an underscore or an empty reason, except in the test of unknown ids.
- A test shows that the entries given are unchanged.
- G3 to G5 need whole games and are for a later order.

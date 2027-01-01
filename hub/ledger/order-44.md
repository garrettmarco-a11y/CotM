# Order 44: Screen: the roll panel, the result, and the pages for challenges

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/play-screen.md (3.2, 3.3, 4.3, 6.5, 6.9, 6.10, 12.1 to 12.3, 12.5), with hub/specs/dice-and-boosts.md (R8 to R10) and hub/specs/challenges.md (H10)

## Goal
Every roll can be shown before it is made, with its exact chance, its parts, price and consequences, and afterwards with its dice and what changed. Events and opportunities use it. Five scenes exist, each of which can be shown alone:
- `roll_panel`: one roll, or one thing without a roll, before committing (6.9).
- `result_panel`: dice, text and changes afterwards (6.9).
- `approach_list`: the approaches of one challenge, with the roll panel opening under the one pressed.
- `event_page`: `event` and `event_result`.
- `opportunity_page`: an opportunity that has arrived, to read only.

The main scene that places the pages, and the actions page, come in later orders. The actions page will use the first three for every action, so they must not know that they are about a challenge. A comment at the top of each says what it is given and what it sends, so that it can be used without reading the code.

Settled for these scenes:
- Each has `present(picture: Dictionary)` and `signal command(id: String, args: Array)`. Pages get the picture of 12.3 with `library`, a `Library`. The three components get a smaller picture from their page, which has `library` and what they show.
- The roll panel is given an entry of the rules with its `preview` and `outcomes`, or `gives` and `after`; a title; and the price in actions. Its caller can replace the lines for success and failure and add lines, which a contested investment will need. Roll and Do it send `commit` with the number of boosts, and Back sends `back`. Choosing boosts sends nothing.
- The approach list sends `commit` with the entry's `choice` and the boosts. The event page turns it into `answer_event`, and sends `decline_event` for Decline.
- The picture of a reading page has one more key, `page_from`: the place in `view.log` of the first of `page_entries`. So a changed number is written with `LogLines.line(library, view.log, page_from + i)`. The session will supply it; tests set it by hand. The result panel is given the log and the places it tells of.
- Continue sends `next_page`, and reads **See how it ends** if `ends_next` is true. Controls that are a way forward are in the node group `forward` (4.3).
- Every chance is written by `Words.chance`. Nothing is worked out here: chances, dice, Backlash, limits and reasons are in the entry.
- Scripts name no class of `scripts/sim/` except `Balance` (check M1). Phrases that only one scene uses are in its own script.

## Scope
New files only: `scenes/ui/roll_panel.tscn`, `scenes/ui/result_panel.tscn`, `scenes/ui/approach_list.tscn`, `scenes/ui/event_page.tscn`, `scenes/ui/opportunity_page.tscn`, their scripts of the same names in `scripts/ui/`, one test file for each named `tests/test_ui_<scene>.gd`, and the `.uid` files Godot makes for them. Other orders are being built at the same time, so change nothing else, `library.gd`, `words.gd`, `log_lines.gd` and the theme included.

## Done when
- The import and the tests in the top-level README pass, M1 and the font check included.
- Tests may make pictures from `Fixtures.state` and the merged rule classes, such as `Challenges`, `GeneralActions`, `RivalActions`, `Invest` and `Agenda`. They do not use `Game`, `GameView`, `Season` or `Actions`, which are being built at the same time.
- E7 of 6.10 exists and passes for events through the event page and for opportunities through the approach list: every approach of every challenge, both ways. Before: label, chance, price, success and failure. After: the right text, and the changes that were logged.
- E8: Decline sends `decline_event`, and is enabled also with 0 actions left.
- E13 exists and passes for an approach, Assess, Court, Gather Allies, a public service, an Agenda step, a culmination and a contested investment: for each number of boosts the chance, dice and Backlash are those of the preview's `options`, the parts add up, and the generator's `state` is unchanged.
- An opposed roll shows how many dice the rival has before committing.
- E14 and E15 exist and pass.
- Tests cover a chance of 0%, a change cut short by a limit, each reason why nothing can be added, and something without a roll.
- An approach that cannot be chosen is dimmed with its reason, can be opened, and has Roll disabled. A click on it through the window sends nothing (B6).
- For each scene, a test calls `present` twice with one picture and finds the same texts, then with another picture and finds nothing left of the first, a chosen boost included.
- At 660 by 492, with the longest texts in the data and an open roll panel, no control of a page is wider than the page and the foot is in sight. The roll and result panels also work at a width of 400.
- Every enabled button can be reached with Tab.

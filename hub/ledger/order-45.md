# Order 45: Screen: the Council and the tribunal

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/play-screen.md (3.1 to 3.3, 4.3, 6.3, 6.4, 6.10, 12.1 to 12.3, 12.5), with hub/specs/council-and-motions.md (C10, C11) and hub/specs/scrutiny-and-tribunals.md (V2, V3)

## Goal
The player can read how each Order will vote and why, sway rivals, bring Censure, vote, and face a tribunal. Three scenes exist, each of which can be shown alone:
- `vote_table`: six seats with side, votes and reasons, and room for the question in the middle.
- `council_page`: `council` and `council_result`.
- `tribunal_page`: `tribunal` and `tribunal_result`.

The main scene that places the pages comes in a later order. The Grand Councilor vote on the actions page, also a later order, will use `vote_table`. So the table knows nothing of motions or tribunals, and a comment at its top says what it is given and what it sends.

Settled for these scenes:
- Each has `present(picture: Dictionary)` and `signal command(id: String, args: Array)`. Pages get the picture of 12.3 with `library`, a `Library`. The table gets a smaller picture from its page.
- `meeting` is what `Council.meeting` gives, and `tribunal` what `Tribunal.read` gives. Sides, votes, leans, counts, changes and reasons are read from them and never worked out.
- The pages send `sway`, `bring_censure`, `vote` and `call_vote`, as in 12.3. At a tribunal, Make them abstain sends `sway` with the rival and `against`.
- Opening the terms of Censure and going back send nothing.
- The result pages read `page_entries`. The picture of a reading page has one more key, `page_from`: the place in `view.log` of the first of `page_entries`. So a changed number is written with `LogLines.line(library, view.log, page_from + i)`. The session will supply it; tests set it by hand.
- Continue sends `next_page`, and reads **See how it ends** if `ends_next` is true. Controls that are a way forward are in the node group `forward` (4.3).
- Nothing on these pages says how far a rival's plan has gone. Censure says only that it goes back by up to 2.
- Scripts name no class of `scripts/sim/` except `Balance` (check M1). Phrases that only one scene uses are in its own script.

## Scope
New files only: `scenes/ui/vote_table.tscn`, `scenes/ui/council_page.tscn`, `scenes/ui/tribunal_page.tscn`, their scripts of the same names in `scripts/ui/`, `tests/test_ui_vote_table.gd`, `tests/test_ui_council_page.gd`, `tests/test_ui_tribunal_page.gd`, and the `.uid` files Godot makes for them. Other orders are being built at the same time, so change nothing else, `library.gd`, `words.gd`, `log_lines.gd` and the theme included.

## Done when
- The import and the tests in the top-level README pass, M1 and the font check included.
- Tests may make pictures from `Fixtures.state`, `Council` and `Tribunal`, and carry out a command that a page sent by calling those classes. They do not use `Game`, `GameView`, `Season` or `Actions`, which are being built at the same time.
- E1 to E6 of 6.10 exist and pass, each found by its id. In E6, that `tribunal_result` has See how it ends is tested with `ends_next` set by hand.
- Each reason for a sway or a Censure that is not available is in sight under its button as the sentence of 3.3, and a click on the button through the window sends nothing (B6).
- Tests cover a rival with two votes, an Order that follows the player, a tie on the button, a tribunal with a vote from one survived before, and both opening texts.
- The player has no way to vote at a tribunal, and the page says so at their seat.
- For each scene, a test calls `present` twice with one picture and finds the same texts, then with another picture and finds nothing left of the first, open terms of Censure included.
- At 660 by 544, with the longest motion and every option unavailable with its longest reason, no control is wider than the page and the three votes, or Call the vote, are in sight. What is longer scrolls in the body.
- Every enabled button can be reached with Tab.

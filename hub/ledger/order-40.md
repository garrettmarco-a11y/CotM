# Order 40: Screen: the choice of an Agenda, and the Delegate page

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/play-screen.md (3.2, 3.3, 4.3, 5.1, 5.2, 6.6, 6.10, 12.1 to 12.3, 12.5), with hub/specs/agendas.md (G1 to G3) and hub/specs/season-and-stances.md (S4)

## Goal
Two pages exist, each as a scene that can be shown alone: `agenda_page`, where the player takes one of the two Agendas offered, and `delegate_page`, where a free Apprenti may earn something. The main scene that places them comes in a later order.

Settled for these pages:
- Each has `present(picture: Dictionary)` and `signal command(id: String, args: Array)`. The picture has the keys of 12.3 and `library`, a `Library`.
- The Agenda page reads `view.agenda.offered`, which is always the Scholarly one and then the Actuative one. Its numbers come from `Balance`, the titles and texts from `Library`. It sends `choose_agenda` with the id.
- The Delegate page reads `delegate`, which is what `Delegate.entries` gives, and sends `delegate` with `aether` or `resources`, or `skip_delegate`.
- Controls that are a way forward are in the node group `forward` (4.3). Skip is always enabled.
- Scripts name no class of `scripts/sim/` except `Balance` (check M1). Reasons come from `Words.reason`. Phrases that only one page uses are in its own script.

## Scope
New files only: `scenes/ui/agenda_page.tscn`, `scenes/ui/delegate_page.tscn`, `scripts/ui/agenda_page.gd`, `scripts/ui/delegate_page.gd`, `tests/test_ui_agenda_page.gd`, `tests/test_ui_delegate_page.gd`, and the `.uid` files Godot makes for them. Other orders are being built at the same time, so change nothing else, `library.gd`, `words.gd` and the theme included.

## Done when
- The import and the tests in the top-level README pass, M1 and the font check included.
- Tests may make the picture with `Fixtures.state`, `Agenda` and `Delegate`. They do not use `Game`, `GameView`, `Season` or `Actions`, which are being built at the same time.
- D6 of 5.2: for seeds 1 to 20 the page after `Agenda.offer` has two cards, Scholarly first, each with the numbers of `Balance` for that Agenda. A test covers all four Agendas: the card of Canto Magica has the four lines of the example in 5.1, Forbidden Arts says that each step brings Scrutiny, Imperium names both traits, and Grand Councilor ends in a vote.
- The page says that the one left goes to a colleague, and does not say to whom.
- E9 of 6.10: S4c, S4d and S4e of `season-and-stances.md` give the sentences for `all_busy`, `none_held` and `at_limit`, and Skip is enabled each time.
- An option that is not available has a disabled button with its reason in sight, and a click on it through the window sends nothing (B6).
- For each page, a test calls `present` twice with one picture and finds the same texts, then with another picture and finds nothing left of the first.
- With the longest text in the data, no control is wider than the page and everything in the foot is in sight, at 660 by 684 for `agenda_page` and 660 by 492 for `delegate_page`.
- Every enabled button can be reached with Tab, and each sends its command once when clicked through the window.

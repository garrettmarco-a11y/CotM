# Order 42: Screen: the arenas panel and the strip of six seats

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/play-screen.md (2.2, 2.3, 3.1, 3.2, 6.1, 7.2, 7.4, 12.1 to 12.3, 12.5), with hub/specs/arenas-and-influence.md (R7, R10)

## Goal
The panel on the right and the council table as a strip exist, each as a scene that can be shown alone: `arenas_panel`, which shows every magus's Influence in all twelve arenas, and `seats`, the six seats across the top of the centre. The main scene that places them comes in a later order.

Settled for these scenes:
- Each has `present(picture: Dictionary)` and `signal command(id: String, args: Array)`. The picture has the keys of 12.3 and `library`, a `Library`.
- The panel reads `arenas`, which is what `ArenaReport.read` gives, and sends nothing. Whether an Order without a rival votes with the player is read from a part of the picture in which the rules say so. During a Council that is `role` `follows` in `meeting.orders`, and at any time it is `role` `follows` in `tribunal.orders`. It is never worked out here.
- The strip reads `view.rivals` for Regard and votes, and the same `role`. Clicking a rival's seat sends `open_card` with the rival's id. The main scene opens the card. The other seats are not buttons.
- Every rival's number is always shown, and nothing marks an arena as one that a rival's Agenda uses.
- Scripts name no class of `scripts/sim/` except `Balance` (check M1). Badges are the merged scene `order_badge`. Phrases that only one scene uses are in its own script.

## Scope
New files only: `scenes/ui/arenas_panel.tscn`, `scenes/ui/seats.tscn`, `scripts/ui/arenas_panel.gd`, `scripts/ui/seats.gd`, `tests/test_ui_arenas_panel.gd`, `tests/test_ui_seats.gd`, and the `.uid` files Godot makes for them. Other orders are being built at the same time, so change nothing else, `library.gd`, `words.gd` and the theme included.

## Done when
- The import and the tests in the top-level README pass, M1 and the font check included.
- Tests may make the picture from `Fixtures.state` and the merged rule classes, such as `ArenaReport.read`, `Rivals.public_part` and `Tribunal.read`. They do not use `Game`, `GameView`, `Season` or `Actions`, which are being built at the same time.
- F3 of 7.4 exists and passes, with states made by hand for R10a to R10d of `arenas-and-influence.md`: twelve arenas in the order of `Balance.ARENAS`, 48 numbers, and the changes, leaders and benefits as reported.
- A change is shown in brackets only if it is not 0, and the leader's number alone has a frame.
- The strip shows the six seats in the order of 6.1. Tests cover a rival with a second vote, the player's own seat in each of the three Orders, and an Order without a leader that follows the player and one that does not.
- The panel's combined minimum height is at most 544 at a width of 350, with every number at its highest and changes everywhere. The strip fits in 660 by 52 with Regard -3 and a second vote at every rival.
- For each scene, a test calls `present` twice with one picture and finds the same texts, then with another picture and finds nothing left of the first.
- The three seats of the rivals can be reached with Tab, and each sends `open_card` once when clicked through the window or pressed with Enter.

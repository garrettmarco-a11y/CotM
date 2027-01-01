# Order 41: Screen: the wizard panel and the Stance page

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/play-screen.md (2.2, 2.3, 3.2, 4.3, 6.8, 6.10, 7.1, 7.4, 12.1 to 12.3, 12.5), with hub/specs/scrutiny-and-tribunals.md (V1) and hub/specs/season-and-stances.md (T1, S5)

## Goal
The panel on the left and the page that asks for the next Stance exist, each as a scene that can be shown alone: `wizard_panel` and `stance_page`. They are one order because both show the warning about Scrutiny. Its words are made in one place, a static function of `wizard_panel.gd` (`class_name WizardPanel`), which the Stance page calls. The main scene that places them comes in a later order.

Settled for these scenes:
- Each has `present(picture: Dictionary)` and `signal command(id: String, args: Array)`. The picture has the keys of 12.3 and `library`, a `Library`. The panel sends nothing.
- The fields of `view` are those of `hub/specs/rules-code.md` 5.3 and section 6 (N1, N2, N6).
- Bonuses stand beside a trait and are never added into the number.
- The panel also works before the seasons: without an Order, without an Agenda, and with an empty `tribunal`.
- The Stance page reads `stances`, six entries in which `choice` is the Stance, and for Respite `respite:allies` and `respite:resources`. It sends `choose_stance` with the Stance and the gift, which is empty for the other four. What each Stance gives is read from `Balance.STANCES`. Its buttons are in the node group `forward`.
- Scripts name no class of `scripts/sim/` except `Balance` (check M1). Phrases that only these two use are in their own scripts.
- A name is shown as plain text, never as markup.

## Scope
New files only: `scenes/ui/wizard_panel.tscn`, `scenes/ui/stance_page.tscn`, `scripts/ui/wizard_panel.gd`, `scripts/ui/stance_page.gd`, `tests/test_ui_wizard_panel.gd`, `tests/test_ui_stance_page.gd`, and the `.uid` files Godot makes for them. Other orders are being built at the same time, so change nothing else, `library.gd`, `words.gd` and the theme included.

## Done when
- The import and the tests in the top-level README pass, M1 and the font check included.
- Tests may make the picture from `Fixtures.state` and the merged rule classes, such as `Rolls.modifiers`, `Agenda.public_part`, `Scrutiny.warning`, `Tribunal.read` and `ArenaReport.read`. They do not use `Game`, `GameView`, `Season` or `Actions`, which are being built at the same time. The six Stance entries are made by hand.
- F1 of 7.4 exists and passes: fixture F with each Stance and each Order.
- F2 exists and passes: V1a to V1g of `scrutiny-and-tribunals.md`, with the count of `tribunal()` when a tribunal is due.
- E16 of 6.10 exists and passes: every number of T1 is on the cards, Respite has two buttons, and the Stance in force is marked.
- D3 of 5.2, for the panel: the name `{kem} [b]x[/b]` is shown exactly so.
- Tests cover each of the four Agendas with the foundation in place and not, with steps done, with the last roll or the vote next, and already advanced this season.
- The same warning gives the same words in both scenes.
- For each scene, a test calls `present` twice with one picture and finds the same texts, then with another picture and finds nothing left of the first.
- At 270 by 544 the panel never scrolls sideways, also with a name of 24 letters `W`, and without a warning it does not scroll at all. At 660 by 492 every button of the Stance page is in sight or can be scrolled to, and no control is wider than the page.
- Every enabled button can be reached with Tab, and each sends its command once when clicked through the window.

# Order 16: Spec: correct two checks of the play screen

- Type: spec
- Maker: analyst-1

- Type: spec

## Goal
`hub/specs/play-screen.md` no longer has two checks that would fail a correct interface. Both were reported in the review of order 11.

1. **Check C5** plays 20 games by clicking any enabled button in sight. That includes **Quit** on the title page, which ends the test run, and **Start over** in the top bar, which throws the game away. Change C5 so that it never clicks Quit, Start over or the two buttons of its confirmation. Say that each game stops when `ending` is reached. Checks that reuse the games of C5 (C6, G3, G4, G5, M5) must still make sense; correct their wording if they do not.
2. **Check M1** forbids naming any class of `scripts/sim/` in `scripts/ui/` outside `session.gd`, apart from the exceptions it lists. Section 6.9 wants chances written by the rules' own function, and the log lines in 8.2 show a chance too. Settle it this way: `scripts/ui/words.gd` may call `Dice.percent_text` and nothing else of `Dice`. Every page, panel and `log_lines.gd` gets a written chance from `words.gd`. Add this exception to M1, and say the same in sections 6.9, 8.2 and 12.1 and in the purpose of `words.gd` in 12.2, as far as each needs it.

Change nothing else about what the player sees or does.

## Scope
`hub/specs/play-screen.md` only.

## Done when
- Only that file is changed, and the diff touches only text that concerns these two points.
- C5 names the controls it leaves out, and no check that depends on C5 asks for one of them to be clicked in those games.
- M1, 6.9, 8.2, 12.1 and 12.2 agree on who writes a chance. Reading them together, a builder can pass M1 and still write chances with `Dice.percent_text`.
- All check ids are as before.

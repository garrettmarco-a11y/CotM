# Order 14: The game log, public and secret

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/season-and-stances.md (L1 and L2)

## Goal
`scripts/sim/game_log.gd` records every change to a number and every event, with the fields of L1, and keeps secret entries apart as L2 says. Every later rule writes its entries through it.

`class_name GameLog`, a `RefCounted`:
- `season: int = 0` and `step: String = setup`, which the season rules will set. Every entry copies them when it is added.
- `change(who: String, what: String, where: String, before: int, after: int, due: int, why: String, secret: bool = false) -> void`: adds an entry of kind `change` with the fields of L1. `amount` is worked out as `after - before`. If `due` is 0 no entry is added. If `amount` is 0 and `due` is not, one is added.
- `add(kind: String, who: String, why: String, extra: Dictionary = {}, secret: bool = false) -> void`: adds any other entry, with the fields in `extra` beside the common ones. `extra` is copied deeply. A field in `extra` cannot replace a common field: that is a caller's mistake, which is reported with `push_error`, and the common field is kept.
- `public_entries() -> Array` and `secret_entries() -> Array`: deep copies, in the order added.
- `public_count() -> int`: how many public entries there are, so that a caller can find those added since.

A secret entry goes only to the secret list. The public list gives no sign that something was left out. There is no function that changes or removes an entry. The class uses no clock, no randomness, no scene and no other class of the game.

## Scope
New files only: `scripts/sim/game_log.gd`, `tests/test_game_log.gd`, and their `.uid` files. Other orders are being built at the same time, so change nothing else.

## Done when
- The import and the tests in the top-level README pass.
- A test writes the entries of L1b by hand (`actions` 3 to 2, and `aether` 9 to 10 with 3 due) and checks every field of both.
- Tests cover: `due` 0 gives no entry; `amount` 0 with `due` 1 gives one; season and step are those of the moment the entry was added, also after they change; an event with extra fields; an extra field that clashes with a common one.
- A test adds public, secret and public entries, and finds exactly two in the public list and one in the secret list, with no field that shows the gap.
- A test changes a returned entry, and a dictionary that was passed in as `extra`, and finds the log unchanged.
- The tests L1a to L1f and L2a to L2d, which need a running game, are not part of this order.

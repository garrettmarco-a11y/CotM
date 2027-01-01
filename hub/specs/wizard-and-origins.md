# The wizard and origins

The player's wizard: traits, Backgrounds, Apprenti, name and Order; the two
Stage 1 origins that create it; and the data files `assets/data/origins.json`
and `assets/data/names.json`.

`hub/decisions.md` (The wizard) is the authority. The story text is in
`hub/reference/stage-1-origins.md`, called "the reference" below.

Not here:

| Subject | Spec |
|---|---|
| Rolls, boosts, how bonus dice are added | `dice-and-boosts.md` |
| Influence, including the player's starting Influence in their Order | `arenas-and-influence.md` |
| When busy Apprenti return, delegating, the Gather action, Stances | `season-and-stances.md` |
| Rival names | `rivals.md` |
| Layout of every screen mentioned here | `play-screen.md` |

Nothing in this spec uses chance. None of it draws from the random number
generator, so every test below has one fixed result.

## 1. What the player sees and does

1. Types a name for their wizard, or leaves the default.
2. Chooses an origin from two, each shown with its name and one-line summary.
3. Plays three scenes. Each shows its text and three choices, and each choice shows what it gives, such as "+1 Potence". Choosing is final; there is no way back.
4. Where a scene has closing text, reads it and continues. The devotee's second scene and the shared third scene have some.
5. Chooses one of three Orders, each shown with its name and what it gives.
6. Sees the finished wizard. The eight seasons can begin.

Starting over makes a new wizard. Nothing is carried over from the old one.

## 2. Ids and numbers

Traits: `potence`, `charisma`, `foresight`. `magery` is worked out from them.
Backgrounds: `aether`, `allies`, `apprenti`, `prestige`, `resources`.
Influence is the sixth Background in the 2020 list. It works differently and is
not held in the wizard; see `arenas-and-influence.md`.

These constants are in `scripts/sim/balance.gd`. The names are suggestions; the
values are not.

| Constant | Value |
|---|---|
| `TRAIT_START` | 2 |
| `TRAIT_MIN`, `TRAIT_MAX` | 1, 10 |
| `BACKGROUND_MIN`, `BACKGROUND_MAX` | 0, 10 |
| `START_AETHER` | 3 |
| `START_ALLIES` | 1 |
| `START_APPRENTI` | 1 |
| `START_PRESTIGE` | 2 |
| `START_RESOURCES` | 2 |
| `ORIGIN_SCENES` | 3 |
| `ORIGIN_TRAIT_GAIN` | 1 |
| `PLAYER_ORDERS` | `indago`, `ars`, `aedilis`, in that order |
| `INDAGO_MAGERY_DICE` | 1 |
| `ARS_GATHER_AETHER` | 1 |
| `AEDILIS_APPRENTI` | 2 |
| `NAME_MAX_LENGTH` | 24 |

## 3. Rules: the wizard

### W1. Starting values

A new wizard has Potence, Charisma and Foresight at 2, and 3 Æther, 1 Ally,
1 Apprenti (free), 2 Prestige and 2 Resources. It has no Order until one is
chosen.

### W2. Traits

- A trait is a whole number from 1 to 10. A change that would pass a limit stops at the limit, and the rest is lost.
- In Stage 1 only origin choices change traits: three choices, +1 each. So a finished wizard's three traits are each from 2 to 5 and total 9.
- Dice added or removed by Stances, arenas, Orders and boosts are never written into a trait.

### W3. Magery

Magery is the average of the other three traits, rounded to the nearest whole
number. With whole numbers: `(potence + charisma + foresight + 1) / 3`, dropping
the remainder. A sum of three whole numbers divided by three never ends in
exactly one half, so no rule for halves is needed.

- It is worked out whenever it is read and is never stored. It therefore changes in the same moment as the trait under it.
- It cannot be changed directly. A request to change `magery` is refused and changes nothing.
- It is kept apart from bonuses. Indago's die, a Stance's dice and boosts are added to the roll in `dice-and-boosts.md`. The Magery shown to the player is the average, with any bonus shown beside it as a separate part, never added in.
- A Stance's penalty to Potence applies to Potence rolls. It does not lower the Potence used for the average.

| Potence | Charisma | Foresight | Sum | Average | Magery | |
|---|---|---|---|---|---|---|
| 2 | 2 | 2 | 6 | 2.00 | 2 | exact; the starting wizard |
| 3 | 2 | 2 | 7 | 2.33 | 2 | rounds down |
| 3 | 3 | 2 | 8 | 2.67 | 3 | rounds up |
| 3 | 3 | 3 | 9 | 3.00 | 3 | exact |
| 5 | 2 | 2 | 9 | 3.00 | 3 | exact |
| 4 | 3 | 3 | 10 | 3.33 | 3 | rounds down |
| 4 | 4 | 3 | 11 | 3.67 | 4 | rounds up |
| 1 | 1 | 1 | 3 | 1.00 | 1 | lowest |
| 10 | 10 | 10 | 30 | 10.00 | 10 | highest |

### W4. Backgrounds

Each is a whole number from 0 to 10. There are three ways to change one:

| | When | At the limit |
|---|---|---|
| **Gain** | a reward, income, a benefit | Stops at 10. The rest is lost, not saved for later |
| **Lose** | a consequence | Stops at 0. The shortfall is forgiven and nothing else is taken instead |
| **Pay** | a price or a spent boost | Refused unless the wizard has all of it. Nothing is taken when refused |

- A price in several Backgrounds is paid in full or not at all.
- A wizard with exactly the price can pay it, and is left with 0.
- Gaining and losing report the amount that actually changed, so the log can say what happened: a wizard with 9 Æther who gains 3 gained 1.
- The amount is 0 or more. A negative amount is refused and changes nothing.
- Having 0 of a Background has no effect of its own.
- Apprenti are gained and lost by this rule and W5. They are never paid: using them makes them busy.

### W5. Free and busy Apprenti

The wizard keeps two numbers: the **total** (`apprenti`) and how many of them are
**busy**. Free = total - busy. Always `0 <= busy <= total <= 10`.

- **The total includes the busy ones.** It is what the sheet shows as Apprenti, what the maximum of 10 applies to, and what any rule means by "Apprenti" unless it says "free".
- **Becoming busy.** Only a free Apprenti can be made busy. A request for more than are free is refused and changes nothing. The total does not change.
- **Gaining.** New Apprenti arrive free, including while others are busy.
- **Losing.** Free Apprenti are lost first. If more are lost than are free, busy ones go too, so busy becomes the smaller of its old value and the new total.
- **Returning.** The wizard offers one operation that makes every busy Apprenti free. When it is called is in `season-and-stances.md`. An Apprenti lost while busy does not return.
- Apprenti are made busy by a boost (`dice-and-boosts.md`) and by delegating (`season-and-stances.md`). Both use the same count, so one used for a boost cannot be delegated that season.

| Before: total, busy, free | Change | After: total, busy, free |
|---|---|---|
| 3, 0, 3 | 2 become busy | 3, 2, 1 |
| 3, 2, 1 | 2 become busy | refused; 3, 2, 1 |
| 3, 2, 1 | gain 1 | 4, 2, 2 |
| 3, 2, 1 | lose 1 | 2, 2, 0 |
| 3, 2, 1 | lose 2 | 1, 1, 0 |
| 1, 1, 0 | lose 1 | 0, 0, 0 |
| 1, 1, 0 | lose 2 | 0, 0, 0 (1 was lost) |
| 9, 4, 5 | gain 2 | 10, 4, 6 (1 was gained) |
| 3, 2, 1 | return | 3, 0, 3 |

### W6. The name

The name is settled before the origin is chosen and does not change after that.
The field starts filled with the default, which is `default_name` in
`origins.json`: **Maren Tallis**.

The rules turn whatever was typed into the name in this order:

1. Each control, space or invisible character becomes an ordinary space. These are the code points 0 to 32, 127 to 160, 8192 to 8207, 8232, 8233, 12288 and 65279.
2. Spaces at both ends are removed.
3. If nothing is left, the name is the default. Stop here.
4. If more than 24 characters are left, only the first 24 are kept, and spaces at the end are removed again.

So a name has 1 to 24 characters. Characters are Unicode code points, as
`String.length()` counts them: Æ is one. Any other character is permitted,
including digits and punctuation. Spaces inside the name are kept as typed. The
field itself accepts no more than 24 characters, so the player normally never
meets step 4.

An empty name is not an error and shows no warning. The name is always shown as
plain text: `[b]` or `{kem}` in a name appears exactly as typed, and is neither
formatting nor a token (D3).

### W7. What the Order gives

The player chooses `indago`, `ars` or `aedilis`. The other three cannot be
chosen. The choice lasts the whole game.

| Order | Gives | When it applies | Words shown |
|---|---|---|---|
| Ordo Indago | +1 die on Magery rolls | Every Magery roll the player makes, from the first season on: actions, challenges, each step and the culmination of an Agenda. It is a bonus and not a boost: it costs nothing and does not count toward the limit on boosts | "+1 die on Magery" |
| Ordo Ars | 1 more Æther when gathering | Each time the player takes the Gather action and chooses Æther, so it gives 3 and not 2. It does not apply to gathering Resources, to delegating, or to Æther from a Stance, motion, arena or challenge. The maximum of 10 still holds | "Gathering Æther gives 1 more" |
| Ordo Aedilis | 2 more Apprenti | Once, at the moment the Order is chosen. They arrive free, so the wizard starts the first season with 3 | "Start with 2 more Apprenti" |

The wizard answers two questions for other rules: how many bonus dice its Order
gives on a named trait (1 for Indago and `magery`, otherwise 0), and how much
more Æther its Order gives when gathering (1 for Ars, otherwise 0). No other rule
needs to ask which Order it is for these benefits. The numbers in the words shown
come from the constants in section 2.

The Order also receives the player's starting Influence
(`arenas-and-influence.md`) and is the Order whose vote the player casts.

## 4. Rules: playing an origin

### O1. The steps

The origin is always at one of these steps. Each accepts one command; any other
is refused and changes nothing.

| Step | Accepts | Then |
|---|---|---|
| `choose_origin` | a typed name and an origin id | Settles the name (W6), makes the wizard (W1), goes to `scene` 1 |
| `scene` | the id of one of the scene's choices | Raises that choice's trait by 1. Goes to `after` if the scene has closing text, otherwise as from `after` |
| `after` | continue | Goes to the next `scene`; after the third, to `choose_order` |
| `choose_order` | `indago`, `ars` or `aedilis` | Sets the Order and applies W7. Goes to `done` |
| `done` | nothing | The wizard is ready |

- An unknown origin, choice or Order id is refused. So is a choice from a different scene.
- The trait rises at the moment of choosing, so it is already higher while the closing text is read.
- At `after`, only the closing text and a way to continue are needed. The choices can no longer be made.
- Each scene is played once. A choice has no effect other than its trait, and does not change which scene comes next.
- The interface shows the step it is given. It does not work out the next one.

### O2. The origins

Both are shown in this order. Name and summary are as written in the reference.

| Origin | Scenes | Reference |
|---|---|---|
| `urchin` | `urchin_city`, `urchin_alley`, `citadel_years` | Kemish Street Urchin |
| `devotee` | `devotee_gate`, `devotee_infirmary`, `citadel_years` | Serral Devotee |

Both make a human wizard, `human`.

### O3. The scenes and choices

Scene text, choice text and closing text are those of the reference, unchanged.
The "(+1 Potence)" at the end of a choice in the reference is not part of its
text; it comes from the choice's trait.

| Scene | In the reference | Choice id | Choice | Trait |
|---|---|---|---|---|
| `urchin_city` | Urchin, 1. The city | `unguarded` | Help yourself to what's unguarded | `potence` |
| | | `company` | Work your way into generous company | `charisma` |
| | | `others` | Let others do the stealing | `foresight` |
| `urchin_alley` | Urchin, 2. The alley | `rope` | Work the rope off your wrists | `potence` |
| | | `haggle` | Haggle | `charisma` |
| | | `notice` | Notice that they need you more than they are saying | `foresight` |
| `devotee_gate` | Devotee, 1. The gate | `voices` | Voices only you can hear have led you this far | `potence` |
| | | `truth` | You want to spread religious truth | `charisma` |
| | | `monastic` | You wish to devote yourself to monastic life | `foresight` |
| `devotee_infirmary` | Devotee, 2. The infirmary | `stand` | Stand up to answer them | `potence` |
| | | `hope` | Tell them what they seem to hope for | `charisma` |
| | | `ask` | Ask how they knew about the voices | `foresight` |
| `citadel_years` | The Citadel, 3. Years | `refuse` | Refusing to break | `potence` |
| | | `missed` | The people who would have missed you | `charisma` |
| | | `examiners` | Working out what the examiners were afraid of | `foresight` |

Closing text, shown whichever choice was made:

| Scene | Closing text |
|---|---|
| `devotee_infirmary` | "Whatever answers you give, you are taken into their custody." |
| `citadel_years` | "And one winter there is an empty chair at the Council, and your Order looks round the room, and it is you." |

The other three scenes have none. The reference's own notes, such as the
sentence about gray robes and Ordo Aedilis, are for the writers and are not shown.

## 5. Data

Both files are UTF-8 JSON. The rules read them and contain none of their text.

### D1. `assets/data/names.json`

The single source for the display names of places, peoples, Orders and arenas.
One object, keyed by id. Rival names are in `rivals.md`.

- `name` is the display name.
- `kind` is `region`, `affiliation`, `order`, `place`, `people`, `trait` or `background`. An **arena** is anything of kind `region`, `affiliation` or `order`; an Order and its arena share an id and are stored once.
- `in_text` is optional: the name as it stands inside a sentence, where that differs ("You lead the Koinon"). Without it, `name` is used.

The whole file for Stage 1:

```json
{
  "kem": {"kind": "region", "name": "Kemish Lowlands", "in_text": "the Kemish Lowlands"},
  "roth": {"kind": "region", "name": "Roth"},
  "ithgar": {"kind": "region", "name": "Ithgar"},
  "koinon": {"kind": "affiliation", "name": "Koinon", "in_text": "the Koinon"},
  "ocelots": {"kind": "affiliation", "name": "Obsidian Ocelots", "in_text": "the Obsidian Ocelots"},
  "alisei": {"kind": "affiliation", "name": "i Alisei"},
  "indago": {"kind": "order", "name": "Ordo Indago"},
  "verum": {"kind": "order", "name": "Ordo Verum"},
  "ars": {"kind": "order", "name": "Ordo Ars"},
  "vendex": {"kind": "order", "name": "Ordo Vendex"},
  "aedilis": {"kind": "order", "name": "Ordo Aedilis"},
  "rutilis": {"kind": "order", "name": "Ordo Rutilis"},
  "nilarian": {"kind": "place", "name": "Nilarian"},
  "seral": {"kind": "place", "name": "Serral"},
  "gao_atua": {"kind": "place", "name": "North Wind"},
  "citadel": {"kind": "place", "name": "Citadel", "in_text": "the Citadel"},
  "lothren": {"kind": "place", "name": "Lothren"},
  "verli": {"kind": "place", "name": "Verli"},
  "solei": {"kind": "place", "name": "Solei"},
  "human": {"kind": "people", "name": "Human"},
  "verath": {"kind": "people", "name": "Verath"},
  "saurokin": {"kind": "people", "name": "Suaruken"},
  "ashmedai": {"kind": "people", "name": "Ashmedai"},
  "mechanoman": {"kind": "people", "name": "Mechanoman"},
  "potence": {"kind": "trait", "name": "Potence"},
  "charisma": {"kind": "trait", "name": "Charisma"},
  "foresight": {"kind": "trait", "name": "Foresight"},
  "magery": {"kind": "trait", "name": "Magery"},
  "aether": {"kind": "background", "name": "Æther"},
  "allies": {"kind": "background", "name": "Allies"},
  "apprenti": {"kind": "background", "name": "Apprenti"},
  "prestige": {"kind": "background", "name": "Prestige"},
  "resources": {"kind": "background", "name": "Resources"}
}
```

Asking for the name of an id that is not in the file returns the id itself and
reports an error, so the mistake is visible and the game goes on.

### D2. `assets/data/origins.json`

One object with three fields:

| Field | Type | Meaning |
|---|---|---|
| `default_name` | string | The wizard's default name (W6) |
| `origins` | array | The origins, in the order shown |
| `scenes` | array | Every scene, each stored once. Order does not matter |

An origin lists its scenes by id. `citadel_years` is stored once in `scenes` and
named by both origins.

| Origin field | Type | Meaning |
|---|---|---|
| `id` | string | `urchin` or `devotee` in Stage 1 |
| `name`, `summary` | string | Shown when choosing |
| `people` | string | An id of kind `people` in `names.json` |
| `scenes` | array of 3 strings | Scene ids, in the order played |

| Scene field | Type | Meaning |
|---|---|---|
| `id` | string | See O3 |
| `title` | string | The scene's title in the reference, such as "The infirmary" |
| `text` | array of strings | One string for each paragraph |
| `choices` | array | In the order shown. Each has `id`, `text` and `trait` |
| `after` | array of strings, optional | Closing text, one string for each paragraph. Left out when there is none |

The file holds no numbers: how much a choice gives is `ORIGIN_TRAIT_GAIN`.

The shape of the file, with one scene complete. The other four scenes have the
same form and are left out here, so this excerpt alone does not pass the loader:

```json
{
  "default_name": "Maren Tallis",
  "origins": [
    {
      "id": "urchin",
      "name": "Kemish Street Urchin",
      "summary": "A run-in with an infamous Magi leads to false criminal charges and a back alley bargain for a way out.",
      "people": "human",
      "scenes": ["urchin_city", "urchin_alley", "citadel_years"]
    },
    {
      "id": "devotee",
      "name": "{seral} Devotee",
      "summary": "There is a higher calling that draws you to magic, perhaps the whisper of a god or an ideological imperative.",
      "people": "human",
      "scenes": ["devotee_gate", "devotee_infirmary", "citadel_years"]
    }
  ],
  "scenes": [
    {
      "id": "devotee_infirmary",
      "title": "The infirmary",
      "text": [
        "A kind face offers directions and inexpensive lodgings, but you are soon face down in street muck while men violently prod your person for anything valuable.",
        "You wake in a crowded infirmary, surrounded by the sick and dying. The attendants don't speak your language, and your body is broken. It's several days of agony before a pair of gray-robed strangers appear. They get rid of the attendants then question you about the voices you've been hearing."
      ],
      "choices": [
        {"id": "stand", "text": "Stand up to answer them", "trait": "potence"},
        {"id": "hope", "text": "Tell them what they seem to hope for", "trait": "charisma"},
        {"id": "ask", "text": "Ask how they knew about the voices", "trait": "foresight"}
      ],
      "after": [
        "Whatever answers you give, you are taken into their custody."
      ]
    }
  ]
}
```

### D3. Names inside the text

So that a name is spelled in one place only, text in `origins.json` writes it as
a token: its id in braces. `{nilarian}` is replaced by the `name` of `nilarian`
before the text is shown. Tokens work in `name`, `summary`, `title`, `text` (of a
scene or a choice) and `after`. What the player reads is the reference's wording,
unchanged.

Stage 1 needs four: `{seral}` in the devotee's name, `{nilarian}` in
`urchin_city`, `{gao_atua}` in `devotee_gate`, and `{citadel}` in `citadel_years`
("Friends leave the {citadel}"). "Kemish" is an adjective with no entry and is
written out. Braces have no other use in the text.

### D4. What the loader checks

`names.json` is loaded first. Each check that fails gives a message with the
file, the id concerned and the fault. The loader goes on and reports every fault
it can, not only the first.

| | Check |
|---|---|
| L1 | The file exists, is valid JSON and is one object |
| L2 | Every required field is there with the right type. Strings and arrays are not empty, including `after` when present. There are no unknown fields, so a misspelled `after` is caught |
| L3 | Every id uses only `a` to `z`, `0` to `9` and `_` |
| L4 | `names.json`: each `kind` is one of the seven. The twelve arenas, four traits, five Backgrounds and the peoples used by origins are there, with the right kind |
| L5 | Origin ids are unique. Scene ids are unique. Choice ids are unique within their scene |
| L6 | Each origin names exactly 3 scenes, all different, and all in `scenes` |
| L7 | Every scene is used by at least one origin |
| L8 | Each scene has at least 2 choices |
| L9 | Each choice's `trait` is `potence`, `charisma` or `foresight`. `magery` is a fault |
| L10 | Every token is an id in `names.json`, and no other brace appears |
| L11 | `default_name` comes through W6 unchanged |

If anything fails, no origins are offered and a new game cannot be started. The
messages are shown in place of the origins and written to the error output.
Nothing is repaired or skipped silently.

The checks run on parsed data and not only on a path, so that a test can pass in
a faulty copy without writing a file. An origin made only of new data, with new
ids, plays without a change to the rules.

## 6. Code

Everything here is `RefCounted`, in `scripts/sim/`, and needs no scene. Suggested
files: `wizard.gd` (W1 to W7), `origin_flow.gd` (O1), `origin_data.gd` (D2 to D4)
and `names.gd` (D1). The interface reads from them and sends commands. It works
out no trait, limit, name or next step itself.

## 7. Tests

Headless, in `tests/`. "New wizard" means W1 with no Order.

### The wizard

| | Do | Expect |
|---|---|---|
| T1 | Make a new wizard | Potence, Charisma, Foresight 2; Magery 2; Æther 3, Allies 1, Apprenti 1 with 0 busy, Prestige 2, Resources 2; no Order |
| T2 | Set traits to each row of the table in W3 | The Magery in that row |
| T3 | New wizard; raise Potence by 1, then Charisma by 1, reading Magery after each | 2, then 3 |
| T4 | New wizard; try to raise `magery` by 1 | Refused; all traits 2, Magery 2 |
| T5 | Potence 10, raise by 1. Separately, Potence 1, lower by 1 | 10, and 0 changed. 1, and 0 changed |
| T6 | For each of the five Backgrounds: at 9, gain 3. Then lose 12 | 10, with 1 gained. Then 0, with 10 lost |
| T7 | Æther 3: pay 3. Then pay 1 | Accepted, 0 left. Then refused, still 0 |
| T8 | Allies 1, Æther 0: pay 1 Ally and 1 Æther together | Refused; Allies still 1, Æther still 0 |
| T9 | Æther 3: gain -1, lose -1, pay -1 | Each refused; still 3 |
| T10 | Each row of the table in W5, from its starting state | The result in that row, and `0 <= busy <= total <= 10` |
| T11 | Apprenti 3: make 1 busy, lose 1, then return | Total 2, busy 1, free 1; then total 2, busy 0, free 2 |

### The name

| | Typed | Name |
|---|---|---|
| T12 | nothing | Maren Tallis |
| T13 | three spaces; separately, a tab and a line break; separately, only U+00A0 | Maren Tallis each time |
| T14 | `"  Ada  "` | `Ada` |
| T15 | `A` | `A` |
| T16 | 24 times `a`; separately, 25 times `a` | 24 times `a` both times |
| T17 | 23 times `a`, a space, then `b` | 23 times `a` |
| T18 | `Æthelæd` | `Æthelæd`, 7 characters |
| T19 | `{kem} [b]x[/b]` | Exactly that, in the rules and as displayed |
| T20 | `Ada`, a line break, `Byron` | `Ada Byron` |

### The Orders

| | Do | Expect |
|---|---|---|
| T21 | Traits 3, 3, 3 with `indago` | Magery is 3. Bonus dice: 1 for `magery`, 0 for the other three. More when gathering: 0 |
| T22 | The same with `ars` | Magery 3; bonus dice 0 for all four; more when gathering: 1 |
| T23 | New wizard, choose `aedilis` | Apprenti 3, busy 0. Magery bonus dice 0; more when gathering 0 |
| T24 | With `ars`, take Gather for Æther at 3 Æther; at 9 Æther; then Gather for Resources at 2 Resources | 6; 10; 4. With `indago`, 3 Æther becomes 5. (Needs the Gather action) |
| T25 | At `choose_order`, try `verum`, `vendex`, `rutilis` and `nobody` | Each refused; still at `choose_order`, no Order |

### Playing an origin

Each starts from a new game and ends with Magery 3 and with 3 Æther, 1 Ally,
2 Prestige and 2 Resources. "P, C, F" are Potence, Charisma and Foresight.

| | Origin | Choices | P, C, F | Order | Apprenti | Bonus dice on Magery | More when gathering Æther |
|---|---|---|---|---|---|---|---|
| T26 | `urchin` | `unguarded`, `haggle`, `examiners` | 3, 3, 3 | `indago` | 1 | 1 | 0 |
| T27 | `urchin` | `unguarded`, `rope`, `refuse` | 5, 2, 2 | `ars` | 1 | 0 | 1 |
| T28 | `urchin` | `others`, `haggle`, `missed` | 2, 4, 3 | `aedilis` | 3 | 0 | 0 |
| T29 | `devotee` | `voices`, `stand`, `examiners` | 4, 2, 3 | `indago` | 1 | 1 | 0 |
| T30 | `devotee` | `truth`, `hope`, `missed` | 2, 5, 2 | `ars` | 1 | 0 | 1 |
| T31 | `devotee` | `monastic`, `ask`, `refuse` | 3, 2, 4 | `aedilis` | 3 | 0 | 0 |

| | Do | Expect |
|---|---|---|
| T32 | Play all 162 combinations: 2 origins, 27 sets of choices, 3 Orders | Each reaches `done`. Each choice raises only the trait in O3, by 1. Traits total 9, Magery 3 |
| T33 | Record the steps of `urchin` | `choose_origin`, `scene`, `scene`, `scene`, `after`, `choose_order`, `done` |
| T34 | Record the steps of `devotee` | `choose_origin`, `scene`, `scene`, `after`, `scene`, `after`, `choose_order`, `done`. The first closing text is the infirmary's, the second the Citadel's |
| T35 | `urchin`, scene 1: send `haggle` (from scene 2), an unknown id, continue, and an Order | Each refused; still in scene 1, traits 2, 2, 2 |
| T36 | `devotee`, choose `voices` then `stand`; at `after`, send `stand` again | Refused; Potence is 4 and not 5 |
| T37 | At `choose_origin`, send the origin `verath` | Refused; still at `choose_origin` |
| T38 | At `done`, send a choice, continue and an Order | Each refused; the wizard is unchanged |
| T39 | Finish a game as T27, start a new one | The new wizard is as T1 |
| T40 | Note the state of a seeded random number generator, play T26, compare | The state has not changed |

### The data

| | Do | Expect |
|---|---|---|
| T41 | Load the two shipped files | No faults. Origins are `urchin` then `devotee`. Five scenes, with `citadel_years` once |
| T42 | Compare every scene, choice id and trait with O3 | Equal; each scene has one choice for each of the three traits |
| T43 | Compare every name, summary, scene text, choice and closing text, tokens replaced, with the reference | The same characters. Paragraphs match, and choices are compared without "(+1 ...)" |
| T44 | Compare `names.json` with D1 | Equal |
| T45 | Change the name of `nilarian` to `Testville` in a copy and show `urchin_city` | Begins "Testville is a city without comparison" and has no "Nilarian" |
| T46 | Ask for the name of `nowhere` | `nowhere`, and an error is reported |
| T47 | Load faulty copies with one fault each: text that is not JSON (L1); `after` renamed `afer` (L2); `text` an empty array (L2); an origin id `Urchin` (L3); `kem` missing from names (L4); a second scene `urchin_city` (L5); two choices `rope` in one scene (L5); an origin with 2 scenes (L6); an origin naming `no_such` (L6); an origin with the same scene twice (L6); a sixth scene nobody uses (L7); a scene with 1 choice (L8); trait `magery` (L9); `{nowhere}` in a text (L10); `default_name` of 25 letters (L11) | Each is refused with a message naming the fault, and no origins are offered |
| T48 | Load a copy with two faults: trait `magery` in `urchin_city` and `{nowhere}` in `devotee_gate` | Both are reported |
| T49 | Load a copy with a third origin, `test`, with two new scenes and `citadel_years`, and play it | It loads and reaches `done` |
| T50 | Search `scripts/sim/` for each paragraph, choice and origin name in `origins.json` | None is found |

## 8. Cover of `hub/decisions.md`, The wizard

| Decision | Here |
|---|---|
| Three traits; Magery their rounded average | W2, W3 |
| Traits start at 2; an origin adds three, one per scene and choice | W1, W2, O1, O3 |
| The six Backgrounds | Section 2, W4; Influence in `arenas-and-influence.md` |
| Starting Backgrounds, maximum 10 | W1, W4 |
| Three Orders and what they give | W7 |

## Open questions

Each has a default, used above. None stops the work.

1. **Every finished wizard has Magery 3.** This follows from the settled numbers: the traits always total 9. Origin choices therefore never affect Magery in Stage 1, and only Indago makes a wizard better at magic from the start. Is that wanted? Default: yes, as decided.
2. **Limits for traits.** The owner gave none. Default: 1 to 10. Stage 1 never gets near them.
3. **Which Apprenti are lost first?** Default: free ones. The player then has fewer to use this season. Losing busy ones first would be kinder.
4. **The default name.** Default: Maren Tallis, made up for this spec. It is not among the timeline names listed in `hub/reference/setting-notes.md`, but that list is not complete, so the owner should check it.
5. **The length of a name.** Default: 1 to 24 characters, longer ones cut.
6. **Characters the font lacks.** A player can type a letter the game's font does not have. Default: permitted, and shown however the font shows a missing letter. All text written for the game is still covered by the font.
7. **Does Ars's extra Æther apply outside the Gather action?** Default: no, only to that action.
8. **Going back in an origin.** Default: not possible; the player can start over.
9. **Trait and Background names in `names.json`.** The order asked for places, peoples, Orders and arenas. Default: these nine are there too, so that Æther is also spelled in one place.
10. **Solei** is named in one of Garrett's challenges and not in `hub/decisions.md`. Default: listed as a place with the spelling used there.

# Art, sound and font list

Everything Council of Magi will want that is not code or writing. Drafted by
Claude on 2027-01-01 and approved by Garrett the same day.

**Stage 1 needs none of this.** The roadmap leaves sound and final art out of it,
and the screen is built from text, colour and plain shapes. This list is for a
look-and-sound stage straight after Garrett has played Stage 1.

| Group | What it is for | Art | Sound | Font |
|---|---|---|---|---|
| **A. First look** | Makes it look like a game and not a form | 23 | | 1 |
| **B. Atmosphere** | A picture for every story moment, and sound | 46 | 18 | |
| **C. If there is appetite** | Nice, and easy to do without | 18 | | |

## Rules for every asset

- **The game must work without it.** If a file is missing, the screen shows what it shows now: letters for an Order, words for a number, no picture. So pieces can arrive one at a time.
- **Icons stand beside words and never replace them.** Colour is never the only sign.
- **Art keeps the secret.** Nothing may show outright that gods are machines or that magic is old technology. It should look right to a magus, and a little odd to someone who knows.
- **Nobody from the timeline appears.** No art of Sonal, Roland Grey and the others.
- **No words inside pictures,** apart from the title lettering.
- **File names are the ids in the game's data,** so that code finds them without a list.
- **Write down where each came from** in `assets/CREDITS.md`: maker, licence, and how it was made.
- **The repository is public.** Many bought asset packs may be used in a game but not uploaded where anyone can download them. Check the licence before committing one.

## Style

**Ink and one colour.** Drawings like old book engravings: dark ink lines, warm
off-white, on the game's near-black. Each picture gets one accent, taken from the
Order or place it is about. It suits a game about scholars, it lets many pieces
by different hands look like one set, and it can leave things in shadow, which
this setting needs.

| Use | Colour |
|---|---|
| Background, panels | `#17181C`, `#23252B` |
| Ink highlights, text | `#ECE8DE` |
| Edges | `#C9C3B4` |
| Warning | `#F0B35A` |
| Indago, Verum, Ars | `#D9A92F`, `#F4F1E8`, `#2C7A48` |
| Vendex, Aedilis, Rutilis | `#0B0B0D`, `#8E9297`, `#B3312C` |

These are the colours already in the game.

## Sizes and formats

The window is laid out at 1280 by 720. Pictures are made at twice the size shown,
so that they stay sharp on a large screen.

| Kind | Shown at | Make at | Format |
|---|---|---|---|
| Emblem, icon | 16 to 48 high | one colour, square, readable at 16 | SVG |
| Story picture | 660 by 220, across the top of the page | 1320 by 440 | PNG or WebP |
| Portrait | 160 by 200 on the rival's card; 44 by 44 cut from the face, in their seat | 640 by 800 | PNG, clear background |
| Full background | the whole window | 2560 by 1440, calm in the middle | PNG or WebP |
| Sound effect | | under 1 second, unless noted | WAV |
| Music, ambience | | loops without a gap | OGG |

## A. First look

### Title and window (3)

| File | What |
|---|---|
| `assets/art/title/wordmark.svg` | "Council of Magi" in lettering |
| `assets/art/title/background.png` | The council table from the empty chair, seen before anyone has arrived |
| `assets/art/title/app_icon.png` | 512 by 512. Six seats round a table, seen from above. Readable at 32 |

### Order emblems (6)

These replace the two letters on each badge. In `assets/art/orders/`.

| File | Order | Idea |
|---|---|---|
| `indago.svg` | Indago, the Philosophers | An open eye with a question where the pupil should be |
| `verum.svg` | Verum, the Historians | A quill crossing a line out |
| `ars.svg` | Ars, R&D | A compass and a spark |
| `vendex.svg` | Vendex, the Shield | A shield that is also a shut door |
| `aedilis.svg` | Aedilis, the Knight | A lantern held out |
| `rutilis.svg` | Rutilis, the Sword | A sword worn as a pen, or the other way round |

### Number icons (10)

In `assets/art/icons/`.

| File | Idea |
|---|---|
| `aether.svg` | A drop that falls upward, with lines trailing below |
| `allies.svg` | Two people, side by side |
| `apprenti.svg` | A small hooded figure. Also needs to read as "busy" when dimmed |
| `prestige.svg` | A laurel |
| `resources.svg` | A purse |
| `influence.svg` | A seal pressed in wax |
| `scrutiny.svg` | A half-open eye |
| `actions.svg` | An hourglass |
| `regard.svg` | Two cups, touching |
| `evidence.svg` | A folded letter |

### Rivals (3)

In `assets/art/rivals/`. Each is waist up, looking at the player across a table.

| File | Who | Notes |
|---|---|---|
| `verum_middling.png` | Ilvaren Tisk, Verath | Ageless and exact. Ink on the cuffs, a pen about to correct something |
| `vendex_middling.png` | Hesh-Karu, suaruken | Large, very still, hands folded over a ring of keys |
| `rutilis_middling.png` | Casimir Drault, human of Roth | Well dressed, leaning in, smiling slightly too soon |

**Needs the Lore Master first:** what a Verath and a suaruken look like. The answers of 2027-01-01 do not say.

### The chamber (1)

| File | What |
|---|---|
| `assets/art/places/council.png` | A full background. Six stone chairs round a table under a dome of coloured glass, and a bucket under the leak in it |

### Heading font (1)

A serif with some age to it, for titles only. Body text stays in Open Sans.
It must have `Æ` and `æ`, curly quotes, `…` and `×`, and a licence that allows it
in a public repository, such as the SIL Open Font License. It goes in
`assets/fonts/`.

## B. Atmosphere

### Challenge pictures (12)

In `assets/art/challenges/`.

| File | Challenge | What to show |
|---|---|---|
| `ithgar_restrictions.png` | The Restrictions in Ithgar | A gate with a long sign, and a crowd of the devout in front of it |
| `master_and_apprentice.png` | Master and Apprentice | A full desk, an empty stool beside it |
| `device_of_ars.png` | The Device in Ordo Ars | Something under a cloth, with too many people guarding it |
| `sealed_granary.png` | The Sealed Granary | A great shut door, dust rising from the floor in rings |
| `legions_unpaid.png` | The Unpaid Legion | A tidy camp with patched tents, and a general at a table with two chairs |
| `koinon_price.png` | What the Koinon Knows | Three sealed letters on a table, a gloved hand on one |
| `ocelot_contract.png` | A Contract with Your Name | Someone at ease in your chair, face in shadow, a paper held out |
| `alisei_ledger.png` | The Second Ledger | Two identical books, one held behind a clerk's back |
| `child_from_lothren.png` | A Child from Lothren | A small figure on a dock, with a scorched trunk |
| `colleague_dines.png` | Dinner with a Colleague | A long table, two places laid, far too many candles |
| `vault_of_vendex.png` | The Vault Beneath Vendex | Carts at night, every cover tied down, one cover not quite still |
| `reality_snaps_back.png` | What Was Mended | A man at the door whose shadow is healthier than he is |

### Origin scenes (5)

In `assets/art/origins/`.

| File | Scene | What to show |
|---|---|---|
| `urchin_city.png` | The city | Nilarian from street height: endless, grand, and crowded |
| `urchin_alley.png` | The alley | A purse on the ground, a smoking hand, guards at both ends |
| `devotee_gate.png` | The gate | North Wind: white temples, hooded lines of people, dirty streets |
| `devotee_infirmary.png` | The infirmary | Rows of beds, two figures in gray robes at the end |
| `citadel_years.png` | Years | One Citadel window in four seasons |

### Endings (4)

In `assets/art/endings/`.

| File | Ending | What to show |
|---|---|---|
| `agenda_completed.png` | What you came for | The player's chair, turned away from the table |
| `time_up_seated.png` | Still at the table | Six at dinner, someone passing the salt |
| `time_up_rival.png` | Somebody else's turn | The same dinner, with everyone turned to one guest |
| `expelled.png` | Seen out | Inside a carriage. The doors have no handles |

### Rivals' other faces (6)

`low` and `high` for each of `verum`, `vendex` and `rutilis`, named like
`verum_low.png`. The game already tells three bands of Regard apart. Same pose,
different expression. Low is polite, which is worse. High is unguarded.

### Arena crests (6)

In `assets/art/arenas/`, as SVG: `kem`, `roth`, `ithgar`, `koinon`, `ocelots`,
`alisei`. The six Orders use their emblems. **Ask the Lore Master** whether any of
these has a known symbol. Without one: a river city, a marching column, a barred
gate, a coin with an ear, a cat of black glass, and a wind in a sail.

### Trait, Stance and Agenda icons (13)

As SVG, in `assets/art/icons/`.

| Set | Files |
|---|---|
| Traits (4) | `potence`, `charisma`, `foresight`, `magery` |
| Stances (5) | `respite`, `studious`, `guarded`, `wary`, `aggressive` |
| Agendas (4) | `canto_magica`, `forbidden_arts`, `imperium`, `grand_councilor` |

### Sound effects (12)

In `assets/audio/sfx/`. Dry, small and physical: paper, wood, wax, brass. Magic
should sound slightly wrong.

| File | When |
|---|---|
| `press` | Any button |
| `page` | A new page |
| `dice` | A roll |
| `success`, `failure` | The result of a roll |
| `backlash` | Two or more 1s on Magery. Up to 2 seconds |
| `influence` | Influence goes into an arena: a seal pressed into wax |
| `vote` | The votes are counted |
| `verdict` | A tribunal decides. Up to 2 seconds |
| `scrutiny` | Scrutiny rises |
| `scheme` | A rival schemes against you |
| `agenda` | A step of your Agenda succeeds |

### Music (4) and ambience (2)

In `assets/audio/music/` and `assets/audio/ambience/`. Small ensemble, low
strings and one plucked instrument. A run lasts 30 to 40 minutes, so the main
piece must bear repeating.

| File | For | Length |
|---|---|---|
| `title` | Title and origin | 1 to 2 minutes |
| `seasons` | Most of the game | 4 to 6 minutes |
| `tribunal` | A tribunal | 1 to 2 minutes |
| `ending` | Any ending | 1 to 2 minutes, no loop |
| `council_room` | Under the council pages: a draught, a drip, distant bells | 1 minute |
| `study` | Under the action pages: a fire, paper | 1 minute |

Sound also needs volume controls, which the game does not have yet.

## C. If there is appetite

| Set | Files | Why it can wait |
|---|---|---|
| Motion pictures (8) | `assets/art/motions/`: `envoys`, `levy`, `inquiry`, `archive`, `roads`, `apprentices`, `vault`, `honour` | The council page is already full |
| Tribunal chamber (1) | `assets/art/places/tribunal.png`: the chamber again, with five chairs drawn up and one apart | The first chamber will do |
| Action icons (9) | `assets/art/icons/`: `invest`, `take_opportunity`, `further_agenda`, `assess`, `court`, `gather`, `gather_allies`, `public_service`, `lie_low` | The names are clear |

## Not needed

- **3D models or animation.** The game is pages and panels.
- **A portrait of the player.** They name their own wizard, and a fixed face would contradict it.
- **Dice art.** The game draws them, so that successes are marked in the same way everywhere.
- **A world map.** Regions are places where you have friends. It may earn its place in Stage 4, with all the regions.

## Later stages

| Stage | Will want |
|---|---|
| 3: Other peoples | Two or three pictures for each new origin, and portraits of Ashmedai and Mechanoman |
| 4: The rest of the map | A crest for each new region and Affiliation, a picture for each new challenge, perhaps a map |
| 5: Twelve Agendas | 8 more Agenda icons |
| 6: Spells and things | An icon for each spell and item |
| 7: The Order is yours | Small portraits for named Apprenti, made so that parts can be combined |

## Getting it into the game

1. Play Stage 1 first. What feels bare is a better guide than this list.
2. Garrett opens a look-and-sound stage in `hub/roadmap.md`, before Stage 2.
3. Files go in by pull request into `factory/main`, in the folders above.
4. The factory builds what shows and plays them: emblems on badges, a picture slot on story pages, portraits on cards and seats, and volume controls.

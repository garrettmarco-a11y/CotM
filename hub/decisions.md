# Decisions and open questions

The owner's word on anything a spec could get wrong. This file overrides every
spec. Add a dated line whenever you settle something.

## Working decisions

- **Engine:** Godot 4.8, GDScript.
- **Development style:** a small complete playable loop first, then systems added in stages.
- **Rules and interface are separate.** Rules live in `scripts/sim/` as `RefCounted` classes and never need a scene. Interface code in `scripts/ui/` calls the rules and shows the result; it does not implement rules.
- **Randomness is injected.** One `RandomNumberGenerator` is passed into the rules, so a test can fix the seed.
- **Balance numbers live in one script** (`scripts/sim/balance.gd`) as named constants, so the owner can tune them after playing.
- **Display names and internal ids are distinct.** Every name of a place, people, Order or rival comes from one place, because several spellings are not settled.
- **Challenges, origins, motions, Agendas and rivals are data,** in JSON.
- **The rules keep secrets from the interface.** A rival's Agenda can be read by the interface only once it is known to the player or the game is over, so it cannot be shown by accident.
- **The font must include** Æ and æ.
- **Dependencies:** no addons without a concrete need.

## Decisions for this game

Where each rule comes from: **[owner]** said by Garrett on the date shown,
**[proposal]** Garrett's *Council of Magi* proposal, **[2020]** their later
wizard RPG, *In This Scenario, You're the Wizard*, **[guide]** their Crystal Isles
campaign guide, **[timeline]** their Crystal Isles timeline, **[proposed]** suggested by Claude on 2026-12-30 to fill a gap.
Garrett approved everything marked [proposed] in this file on 2026-12-30, so the
tag now only records where a rule came from.

- 2026-12-30 [owner] It is a video game RPG for one player, with computer rivals.
- [proposed] The two documents become one game: the wizard RPG is its opening, the proposal is the rest. They share the Orders, the peoples and most of the traits.
- [proposed] Where they differ, the 2020 document wins, because it is later. It has three traits with Magery as their average, where the proposal had five with Spirit; and Contacts, Mentor and Fame are folded into Allies and Prestige.

The proposal has no numbers, by its own account, so nearly all of the numbers
here are new. They were tried in a simulation of 3,000 games for each Agenda.
The script and its full output are in `testing/simulation/`, beside this hub.

| Agenda completed within eight seasons | A sensible player | The same, ignoring Scrutiny | Choosing at random |
|---|---|---|---|
| Canto Magica | 72% | 66% | 0% |
| Forbidden Arts | 73% | 35% | 0% |
| Imperium | 43% | 49% | 0% |
| Grand Councilor | 64% | 65% | 0% |

The simulation replaces ordinary motions with a small random gain, and its
player cannot read a rival or bluff. Treat the numbers as a sensible start, not
as balance. Imperium is probably too hard, and Scrutiny only really threatens a
player who chooses Forbidden Arts.

### Length and endings

- [proposal] Five to ten turns. [proposed] Stage 1 is eight, and each is a season.
- [proposed] The game ends when the player completes their Agenda, is expelled, or finishes the eighth season.
- [proposed] There are four endings: Agenda completed; time runs out with you still seated; time runs out with a rival's Agenda completed and yours not; expelled. Each also tells what became of the three rivals.

### The wizard

- [2020] Traits are Potence, Charisma and Foresight. Magery is their average. [proposed] Rounded to the nearest whole number.
- [proposed] Each trait starts at 2. An origin adds three points in all, one per scene. [2020] One point per choice.
- [2020] Backgrounds are Æther, Allies, Apprenti, Influence, Prestige and Resources.
- [proposed] Start with 3 Æther, 1 Ally, 1 Apprenti, 2 Resources and 2 Prestige. Each has a maximum of 10. Influence works differently and is described below.
- [proposed] The player leads one of three Orders. Indago: +1 die on Magery. Ars: gathering Æther gives 1 more. Aedilis: start with 2 more Apprenti.

### Rolls

- [proposal] Roll six-sided dice equal to the trait plus modifiers. Each 4, 5 or 6 is a success. The roll succeeds if successes reach the difficulty. An opposed roll's difficulty is the other side's successes. [proposed] So a rival who rolls none is beaten automatically.
- [proposed] **Boosts:** before rolling, add up to 2 dice, one for each matching Background used: Allies for Charisma, Æther for Magery, Resources for Potence, Apprenti for Foresight. The proposal did this for Allies in one example; here every trait has its own.
- [proposed] Boosts are spent, except Apprenti, who are only busy until next season. A busy Apprenti cannot be used again.
- [proposal] The chance, the rewards and the consequences are shown before the player commits.
- [proposed] A roll never has fewer than 1 die.
- [proposed] **Backlash:** a Magery roll with two or more 1s adds 1 Scrutiny, whether or not it succeeded. [guide] "Reality snaps back."

### The season, in order

1. **Income.** [proposal] The Stance chosen last season sets actions, Influence and Æther. [proposed] Busy Apprenti return. Benefits from arenas arrive.
2. **Council.** [proposal] A motion is discussed and voted on. If a tribunal is due, it replaces the motion.
3. **Diplomacy.** [proposal] [proposed] One challenge is drawn. An event is answered for 1 action or declined for nothing. An opportunity is put on the table for three seasons, this one included.
4. **Delegate.** [proposal] [proposed] Once a season, for no action, one free Apprenti earns 1 Æther or 1 Resource and is then busy.
5. **Actions.**
6. **Stance** for next season. [proposal]
7. **Rivals act.** [proposed] Then unused Influence is lost, and the season ends.

### Stances

[proposal] for the names and what each is good and bad at, [proposed] for the
numbers. The first season uses Wary.

| Stance | Actions | Influence | Æther | Also |
|---|---|---|---|---|
| Respite | 2 | 2 | 2 | +1 Ally or Resource, your choice; 1 less Scrutiny |
| Studious | 3 | 2 | 3 | +1 die on Magery, -1 on Charisma |
| Guarded | 3 | 3 | 1 | +2 dice against rivals' schemes, -1 on Potence and Magery |
| Wary | 3 | 3 | 1 | +2 dice when you Assess |
| Aggressive | 4 | 2 | 1 | +1 die on Potence, -1 on Charisma |

### Actions

Each costs 1 action. All [proposed] unless marked.

| Action | Roll | Effect |
|---|---|---|
| Invest [proposal] | none, unless contested | Put up to 3 unused Influence into one arena |
| Take an opportunity [proposal] | as written | See `hub/reference/stage-1-challenges.md` |
| Further your Agenda | as written | See Agendas. Once a season |
| Assess a rival [proposal] | Foresight 2 | +1 Evidence on that rival |
| Court a rival | Charisma 2 | +1 Regard with that rival |
| Gather Æther or Resources | none | +2 of it |
| Gather Allies | Charisma 1 | +2 Allies |
| Do a public service | Charisma 2 or Foresight 2 | +1 Prestige |
| Lie low | none | 2 less Scrutiny |

### Arenas and Influence

- [proposal] Three kinds: Regions, Affiliations and the Council's Orders. [proposed] Stage 1 has twelve: Kem, Roth and Ithgar; the Koinon, the Obsidian Ocelots and i Alisei; and all six Orders.
- [proposed] Influence in an arena runs from 0 to 10. The player starts with 2 in their own Order, and each rival with 2 in theirs.
- [proposed] An investment is **contested** if a rival has at least 1 there and at least as much as you. Roll Charisma against the strongest such rival. If you lose, only half goes in, rounded down, and the rest is wasted. Win or lose, their Regard falls by 1.
- [proposed] You **lead** an arena with 3 or more there and more than every rival. Leading gives:

| Arena | Benefit |
|---|---|
| Kem, i Alisei | +1 Resource each season |
| Roth | +1 Influence each season |
| Ithgar | 1 less Scrutiny each season |
| The Koinon | +1 die on Foresight |
| The Obsidian Ocelots | +1 die on Potence |

- [proposed] Orders give no such benefit. Influence in an Order without a rival gives its vote.

### The Council

- [proposal] Six Orders: Indago (Philosophers, gold), Verum (Historians, white), Ars (R&D, green), Vendex (The Shield, black), Aedilis (The Knight, gray), Rutilis (The Sword, red).
- [proposed] Each has one vote. The player's Order votes as the player says. Three have rivals. Each of the other two votes with the player if the player has 2 or more Influence there and more than every rival; otherwise it abstains.
- [proposed] A motion passes with more votes for than against. A tie fails.
- [proposed] A rival's lean on an ordinary motion is in the table below: for (+), against (-) or undecided (0). Add 1 if you voted publicly with them last season and their Regard is 1 or more. Above 0 they vote for, below 0 against, and at 0 they abstain.
- [proposed] **Sway:** twice per Council, spend 1 unused Influence to move one rival's lean by 1.
- [proposed] **Your own motion:** spend 1 Prestige to replace the season's motion with Censure.
- [proposed] **Censure:** needs 2 Evidence on a rival whose Agenda is unfinished. The target votes against. The others vote for if their Regard for you is 0 or more, against if it is lower. If it passes, the target's plan goes back 2, and you gain 2 Prestige and lose 2 Regard with them. The Evidence is used either way.

The motions, drawn without repeats. All [proposed]:

| Motion | Verum | Vendex | Rutilis | If it passes |
|---|---|---|---|---|
| Send envoys to Ithgar `envoys` | 0 | - | + | Everyone with Influence in Ithgar gains 1 there |
| Levy the Orders `levy` | - | + | + | You lose 1 Resource and gain 1 Prestige |
| Inquire into forbidden works `inquiry` | 0 | + | 0 | +1 Scrutiny if you have 2 or more |
| Open the archive `archive` | + | - | 0 | +2 Æther |
| Protect the roads of Roth `roads` | - | 0 | + | Whoever has most Influence in Roth gains 1 there |
| Raise new apprentices `apprentices` | + | 0 | - | +1 Apprenti |
| Reopen the lower vault `vault` | + | - | 0 | +1 Æther, +1 Scrutiny |
| Honour a colleague `honour` | 0 | 0 | 0 | +1 Regard with the rival who likes you most, +1 Prestige |

### Rivals

- [proposed] Three in Stage 1. Regard runs from -3 to 3.

| Rival | Order | Starting Regard | Who they are |
|---|---|---|---|
| Ilvaren Tisk, Verath | Verum | 1 | Has corrected the same history for three hundred years, and is nearly happy with it |
| Hesh-Karu, Suaruken | Vendex | -1 | Keeps the lower vault. Has never raised their voice, which people mention |
| Casimir Drault, human of Roth | Rutilis | 0 | Knows every ambassador's children by name. Asks after them |

- [proposed] A rival rolls 4 dice for everything.
- [proposed] Each season, each rival whose Agenda is unfinished puts 1 Influence into one of the arenas that Agenda uses, chosen at random, and rolls against difficulty 2. On a success their plan advances by 1. At 5 it is complete.
- [proposed] A completed rival Agenda costs the player 1 Prestige and gives that rival a second vote. The game goes on.
- [proposed] **Schemes:** each season the rival with the lowest Regard, if it is -1 or lower, makes an opposed roll against the player's Foresight. If they win, the player loses 1 Influence in their strongest arena and gains 1 Scrutiny.
- [proposed] When two rivals tie for lowest or highest Regard, the first in the table counts.
- [proposed] **Evidence:** at 1 the player learns whether the Agenda is Scholarly or Actuative. At 2 they learn which it is.

### Agendas

- [proposal] Each player is given one Scholarly and one Actuative Agenda at random and picks one.
- [proposed] Stage 1 has four, and the three not chosen go to the three rivals at random, one each. So the one the player turns down is always in play. The proposal lets Agendas overlap; that comes back when there are twelve.
- [proposed] Each has a foundation that must be in place whenever it is advanced, a Work of several steps, and a culmination. It can be advanced once a season, culmination included. Costs are paid whether or not the roll succeeds.

| Agenda | Foundation | Each step | Steps | Culmination | Arenas a rival uses |
|---|---|---|---|---|---|
| **Canto Magica**, Scholarly: complete a great work of magical understanding | 2 Influence in each of two Orders that are not yours | Magery 2, costs 1 Æther | 4 | Magery 4 | Indago, Ars |
| **Forbidden Arts**, Scholarly: uncover the secrets of dangerous magic | 3 Influence in Ordo Vendex | Magery 2, costs 1 Æther, +2 Scrutiny | 4 | Magery 4 | Vendex, the Ocelots |
| **Imperium**, Actuative: place yourself in control of a region | 4 Influence in one region | Charisma 2 or Potence 2, costs 1 Resource | 4 | Charisma 4 or Potence 4 | Roth, Kem, Ithgar |
| **Grand Councilor**, Actuative: take control of the Council | 4 Prestige | Charisma 2, costs 1 Ally | 4 | A vote, below | Aedilis, the Koinon |

- [proposed] A culmination roll may be boosted by 3 dice. If it fails, gain 1 Scrutiny and try again next season.
- 2027-01-01 [owner] Grand Councilor takes 4 steps and 5 votes. It had 2 and 4, and a sensible player completed it in 98.8% of 500 games.
- [proposed] Grand Councilor's vote needs at least 5 votes for, and more for than against. Rivals with Regard 2 or more vote for, below 0 against, and the rest abstain. There is no swaying. If it fails, lose 1 Prestige.

### Scrutiny and tribunals

- [proposed] Scrutiny runs from 0 to 6 and starts at 0.
- [proposal] When a player's conduct comes before the Council, the others vote and that player abstains. [proposed] That is a **tribunal**, held when a Council begins with Scrutiny at 5 or more. The question is expulsion.
- [proposed] Rivals with Regard 0 or lower vote to expel, the rest against. Each can be swayed as usual, which makes them abstain. Orders that vote with the player vote against. Every tribunal the player has already survived counts as one more vote to expel.
- [proposed] If more vote to expel than not, the game ends. Otherwise Scrutiny falls to 2 and the player loses 1 Prestige.

### Challenges

- [proposal] The three examples in the proposal are in Stage 1. [proposed] Their numbers are rescaled to these rules, and their Contacts and Fame follow the 2020 list.
- [proposed] Nine more are new. An approach that cannot be paid for is shown and cannot be chosen.

### Setting and names

- 2026-12-30 [owner] The game takes place on Earth during the reign of the New Gods, in the Crystal Isles world. What that means is in `hub/reference/setting-notes.md`.
- [timeline] The Council exists in the Stellar Dark Age, about 1000 to 3000 NC. [proposed] The game is set generations before the New Gods fall, so that it cannot contradict the people and events of Garrett's timeline. No exact year is shown.
- [timeline] The gods are ancient machine intelligences, and magic is what the Ancillians left behind. [proposed] Stage 1 never says so. Text uses the Magi's own words, and must be true under both readings.
- [proposed] Nobody named in the timeline appears.
- **Names, 2027-01-01.** These replace the spellings chosen on 2026-12-30. **[owner]** is Garrett's decision, **[canon]** is their Lore Bible, **[lore]** is a suggestion from their lore keeper, approved by Garrett.

| Id | Shown as | In a sentence | From |
|---|---|---|---|
| `kem` | Kemish Lowlands | the Kemish Lowlands | [owner] The Kem are a people. This is their home on Earth |
| `seral` | Serral | | [owner] |
| `gao_atua` | North Wind | | [owner] One city. Gao Atua is its old name, from before the True Faith |
| `saurokin` | Suaruken | | [canon] |
| default player name | Maren Tallis | | [lore] Wren is the surname of a councilor in the timeline |

- Only what is shown changed. The ids stay, and some specs still say "Kem" for the arena `kem` in their tables.
- Nilarian, Nilinthium, Lothren, Verli, Solei, Verath, Ashmedai, Mechanoman and the Citadel stay as they are. Nilarian is a city-state in the Lowlands, and the Citadel stands on top of it. "Kemish" is the word for the people's language and cities, so "Kemish Street Urchin" stays.
- [lore] The game is set at about 2800 to 2850 NC. No year is ever shown.
- [lore] The six Orders are the proposal's. Later ages rename and reshuffle them.
- [lore] An Order's Masters nominate its head, and the other five heads confirm. So every head starts in debt to rivals.
- [lore] The Obsidian Ocelots take Council contracts on renegades. They do not kill anyone for being born gifted.
- [lore] Solei is Ithgar's royal city, where the court sits.
- [lore] The Backlash text in `tribunal.json` becomes: "For a moment everything near you leans the wrong way. Then the world remembers what it was supposed to be, rather hard. Somebody will have noticed."
- [proposed] An older shared copy of the proposal lists more regions and Affiliations, a Game Master, and other notes. Nothing that appears only there is used.

### Look

- 2027-01-01 [owner] The next stage goes ahead without new pictures. The style and the asset list in `hub/reference/assets.md` are approved.
- [proposed] The heading font is IM FELL English, a revival of a 17th century book type, to go with the engraving style. It is for titles and headings only.
- [proposed] An emblem takes the place of the two letters on an Order's badge. If its file is missing, the letters are shown.

## Not yet decided

The planner plans nothing listed here. None of it is needed for Stage 1 or 1.5.

- **How much of the truth the player can uncover** about the gods, the Ancillians and magic, and at which stage.
- **Whether the player can change what the Council is.** Garrett's timeline makes it cruel as well as learned.
- **What each of the other peoples can do,** beyond one line each.
- **What a completed Agenda changes in the world,** for the player or a rival, beyond a vote. The lore keeper has suggestions, which the owner has not ruled on.
- **How the other eight Agendas work:** A New Order, The Artifact, Anathema, Apotheosis, Coup d'état, Secret Society, Diplomancer and Robber Baron.
- **Whether a wizard's origin comes back later** as people, debts or enemies.
- **Platforms** beyond a Windows desktop build.

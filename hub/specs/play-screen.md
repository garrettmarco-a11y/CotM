# The play screen, from title to ending

Everything the player sees and clicks, from launch to starting over: the layout,
the pages and what moves each one on, the roll panel, the side panels, the log,
the endings and their text, and how the work divides into files. The authority
is `hub/decisions.md`, which wins over this file. The design is "The screen" and
"Pillars" in `hub/gdd.md`.

Rules are owned by other specs and only named here:

| Rule | Spec |
|---|---|
| Chances, dice pools, boosts, previews, results, how a chance is written | `dice-and-boosts.md` |
| Name, traits, Backgrounds, origins, Orders, display names and tokens | `wizard-and-origins.md` |
| Steps, Stances, the list of actions, endings, commands, `view()`, the log's fields | `season-and-stances.md` |
| Arenas, investing, leading, the report on each arena | `arenas-and-influence.md` |
| Motions, leans, sway, Censure, `meeting()` | `council-and-motions.md` |
| Regard, Evidence, schemes, what may be read about a rival, the rivals' lines | `rivals.md` |
| The offer, foundations, steps, culminations, the Grand Councilor vote | `agendas.md` |
| Scrutiny, Backlash, the warning, `tribunal()` | `scrutiny-and-tribunals.md` |
| Events, opportunities, approaches | `challenges.md` |

**The look** is in `art-on-screen.md`: the heading font, the emblems, the icons beside numbers, and every place for a picture, with its size and what is shown when its file is missing.

Where this file gives a number of the rules, it is an example. The screen takes it from the rules or from `scripts/sim/balance.gd`.

**Who checks.** Each check has an id. **H** is a headless test in `tests/`. **P** is a person, with the steps to take.

## 1. What the player sees and does

1. The game opens on a title. The player types a name or keeps the one there.
2. They choose an origin, play its three scenes, choose an Order, and choose one of two Agendas.
3. They play eight seasons. The wizard is on the left, the arenas on the right, the log along the bottom. In the centre is the council table, which gives way to whatever is being decided.
4. Every roll shows its chance, price and consequences first. Everything that cannot be done is shown with the reason.
5. The game ends in one of four ways. They read what became of the wizard and of each rival, with every Agenda revealed, and start over.

## 2. The frame

### 2.1 Window

| | |
|---|---|
| Opens at | 1280 by 720 |
| Smallest supported | 1024 by 576. The window cannot be made smaller |
| Scaling | `project.godot`, under `[display]`: `window/size/viewport_width=1280`, `window/size/viewport_height=720`, `window/stretch/mode="canvas_items"`, `window/stretch/aspect="expand"` |

With these settings the layout always has at least 1280 by 720 units. A smaller or larger window draws everything smaller or larger, and a window of another shape gives the centre and the log more room. All sizes below are in these units.

### 2.2 The main layout

```
+------------------------------------------------------------------------------+
| Season 3 of 8   Income Council Diplomacy Delegate [Actions] Stance Rivals    |
|                 Actions left 2   Influence 3   Scrutiny 2 of 6  (Start over) |
+-----------------+---------------------------------------+--------------------+
| MAREN TALLIS    | [In]      [Ve]     [Ar]  [Vx] [Ae] [Ru]|      You  Ve Vx Ru |
| Human, Ordo Ars | No leader Ilvaren  You   ...  the table| Kem   3(+1) 0  0  1|
|                 +---------------------------------------+  +1 Resource each   |
| Potence   3     |                                       |  season. You lead. |
| Charisma  3     |  The page: what is being decided      | Roth  0  0  0  2   |
| Foresight 3     |                                       | Ithgar ...         |
| Magery    3     |  text, approaches, the roll panel,    |                    |
|                 |  dice, results                        | Koinon             |
| AEther 3 ...    |                                       | Obsidian Ocelots   |
| Stance          |                                       | i Alisei           |
| Scrutiny        |                                       |                    |
| Agenda          |  ( way forward )                      | six Orders         |
+-----------------+---------------------------------------+--------------------+
| Season 3                                                          (Larger)   |
| Influence 0 to 3 (+3): Wary.                                                 |
| AEther 3 to 4 (+1): Wary.                                                    |
+------------------------------------------------------------------------------+
```

(The sketch writes AEther to keep its columns straight. The game writes Æther. The top bar is one line on the screen.)

| Part | Size at 1280 by 720 | Scrolls |
|---|---|---|
| Top bar | 1280 by 36 | no |
| Wizard panel, left | 270 by 544 | down, if its text is longer. Without a Scrutiny warning it fits |
| Centre: the table, and the page under it | 660 by 544. The table is 52 high and the page has the rest | The page's **body** scrolls down if needed. On `event`, `event_result`, `opportunity` and `ending` the title is part of the body. Its **foot**, which holds the way forward, never does |
| Arenas panel, right | 350 by 544 | no. All twelve arenas always fit |
| Log, bottom | 1280 by 140 | down, by whole lines: no line is ever shown cut. It jumps to the newest line when one is added |

- Nothing ever scrolls sideways. Long text wraps.
- Body text is 16 units high. Side panels and the log may use 14, and so does the strip of seats while it shows a rival's face (`art-on-screen.md` 6.2). Nothing is smaller. Titles and headings are 20, 28 or 72 high, in a font of their own (`art-on-screen.md` 1).
- **Larger** makes the log 420 high, over the centre. The button then reads **Smaller**.
- **Setup pages** use the same frame. The wizard panel appears once the wizard exists, at the first scene. The top bar shows only Start over. The table, the arenas panel and the log appear with the first season.

**The top bar** has the season, the seven steps with the present one in a frame, actions left, unused Influence, Scrutiny, and **Start over**. Start over asks first: "Leave this game? It is not saved." with **Start over** and **Go on playing**.

**Input.** Everything can be done with the mouse alone. Every control can also be reached with Tab and pressed with Enter or Space, and the one in focus has a visible frame. Nothing depends on a tooltip, a hover or a right click. Hovering over a badge that stands without its Order's name says the name, and so does giving it the focus (`art-on-screen.md` 2.2). Such a badge can be reached with Tab, but it is not a button and does nothing.

### 2.3 The numbers at the sides are always now

The top bar's numbers and the side panels show what the rules say at this moment, read again after every command. The rules run on to the next choice by themselves, so at the page "How season 2 ended" the sides already have the numbers of season 3. That page says so. The top bar's season and step are those of the page.

### 2.4 Checks

| | By | Do | Expect |
|---|---|---|---|
| A1 | H | Load the main scene, set the root window's size to 1280 by 720, then 1024 by 576, 1024 by 768, 1920 by 1080 and 2560 by 1080. Wait two frames each time | The layout is never below 1280 by 720 units. The five parts do not overlap and lie inside the window |
| A2 | H | On every page with the longest content the data can give (see 9.4), at 1280 by 720 | No control is wider than its part. The arenas panel's combined minimum height is at most 544. Every control in the foot is inside the window |
| A3 | H | Read the window's minimum size once the main scene is ready | 1024 by 576 |
| A4 | H | On every page, move the focus with Tab until it returns | Every enabled button in sight had it once |
| A5 | P | Play one season at 1280 by 720 and one at 1024 by 576 | All text can be read, nothing is cut off, and nothing but page, wizard panel and log scrolls |
| A6 | P | Play one season with the keyboard only | Possible. It is always clear what has the focus |
| A7 | H | Press Start over in a season, then Go on playing; then Start over twice | The same page and state; then the title |

## 3. Orders, words and reasons

### 3.1 The colours of the Orders

An Order is always shown by its **badge**: a small plate with the Order's emblem, tinted in the badge's ink. If the emblem's file is missing, the plate has two letters in its place. Sizes and places are in `art-on-screen.md` 2. The colour is never the only sign.

| Order | Colour in `hub/gdd.md` | Plate | Letters if there is no emblem, and ink | Ink on plate |
|---|---|---|---|---|
| `indago` | gold | `#D9A92F` | `In`, `#14151A` | 8.4 to 1 |
| `verum` | white | `#F4F1E8` | `Ve`, `#14151A` | 16.1 to 1 |
| `ars` | green | `#2C7A48` | `Ar`, `#FFFFFF` | 5.3 to 1 |
| `vendex` | black | `#0B0B0D` | `Vx`, `#FFFFFF` | 19.7 to 1 |
| `aedilis` | gray | `#8E9297` | `Ae`, `#14151A` | 5.8 to 1 |
| `rutilis` | red | `#B3312C` | `Ru`, `#FFFFFF` | 6.2 to 1 |

- Every plate has an edge of 1 unit in `#C9C3B4`, so that black stands out from the dark panels.
- **In text,** an Order's name in its colour is the whole name on its plate, in its ink. It is never coloured words on the panel, where black could not be read. In running text and in the log the name has the ordinary colour, and a badge may stand before it.
- A rival has the badge of their Order, and their name beside it. Where a rival's seat shows their face, the badge lies on the face (`art-on-screen.md` 6.2). In the arenas panel each Order's row has its badge and full name, so the meaning of every badge is always on screen.
- Panels are `#23252B`, the background `#17181C`, text `#ECE8DE`, quieter text `#A9ABB2`, warnings `#F0B35A`.

### 3.2 Amounts in words

Made in one place from ids and numbers, so that they cannot differ from what happens. A gain has `+` and a loss `-`.

| Id | Words |
|---|---|
| `aether`, `prestige`, `apprenti` | `+2 Æther`, `-1 Prestige`, `+1 Apprenti` |
| `allies`, `resources` | `+1 Ally`, `+2 Allies`; `-1 Resource`, `+2 Resources` |
| `influence` | `3 unused Influence` in a price; `+1 unused Influence` |
| `invest` | `+3 Influence in <arena>` |
| `scrutiny` | `+1 Scrutiny` |
| `regard`, `clue` | `+1 Regard with <short>`, `+1 Evidence on <short>` |
| `aether_income` | `+1 Æther every season from now on` |
| `agenda_steps`, `agenda_completed` | `1 step of your Agenda done`, `Your Agenda is completed, and the game ends` |
| `foresight_dice`, `potence_dice` | `+1 die on Foresight`, `+1 die on Potence` |
| nothing | `Nothing` |

`<short>` is a rival's `short_name`. Names come from `names.json`, `rivals.json` and the other data files. Names that are in no data file (Stances, steps, actions, `Scrutiny`, `Regard`, `Evidence`, `Influence`) are in `scripts/ui/words.gd` and nowhere else.

**The effects of a motion** are made from the fields of `motions.json`:

| Effect | Words |
|---|---|
| `influence`, `present` | `Everyone with Influence in Ithgar gains 1 there` |
| `influence`, `most` | `Whoever has most Influence in Roth gains 1 there` |
| `scrutiny` with `at_least` | `+1 Scrutiny if you have 2 or more` |
| `regard`, `highest` | `+1 Regard with the colleague who likes you most` |
| a Background, or plain `scrutiny` | as in the table above |
| Censure | `Their plan goes back by up to 2. +2 Prestige. -2 Regard with <short>` |

### 3.3 Why something cannot be done

An option that is unavailable stays in its place, dimmed, with its reason in words under it. Its button is disabled: pressing it does nothing. It can still be looked at, so an opportunity that cannot be paid for can be opened and read.

Numbers and names in the sentences come from the rules.

| Reason id | The player reads |
|---|---|
| `game_over` | The game is over. |
| `wrong_step` | You can do this when you take your actions. |
| `no_actions` | You have no actions left this season. |
| `already_done` | You have already worked on your Agenda this season. |
| `at_limit`, gathering, service, delegating | You have 10 Æther, and can have no more. |
| `at_limit`, investing | You have 10 Influence in the Kemish Lowlands, and can have no more. |
| `at_limit`, courting | Ilvaren could not like you better. |
| `no_scrutiny` | Nobody is watching you. Your Scrutiny is 0. |
| `no_influence` | You have no unused Influence. |
| `not_enough` | You have 2 unused Influence, and this is 3. |
| `cannot_pay` | You are short of 1 Ally and 2 unused Influence. |
| `none_on_table` | There is no opportunity on the table. |
| `finished`, assessing | Ilvaren has finished. There is nothing left to find out. |
| `finished`, Censure | Ilvaren has finished. It is too late for Censure. |
| `no_foundation`, `canto_magica` | You need 2 Influence in each of 2 Orders besides your own. You have that in 1. |
| `no_foundation`, `forbidden_arts` | You need 3 Influence in Ordo Vendex. You have 2. |
| `no_foundation`, `imperium` | You need 4 Influence in one region. The most you have in any is 3. |
| `no_foundation`, `grand_councilor` | You need 4 Prestige. You have 3. |
| `no_aether`, `no_resources`, `no_allies` | This step costs 1 Æther, and you have none. (`1 Resource`, `1 Ally`) |
| `no_evidence` | You need 2 Evidence on Ilvaren. You have 1. |
| `no_prestige` | Censure costs 1 Prestige, and you have none. |
| `already_brought` | You have already brought Censure. |
| `already_swayed` | Censure has to be brought before you sway anyone. |
| `tribunal` | There is a tribunal this season, and no motion. |
| `no_tribunal` | There is no tribunal this season. |
| `is_target` | Ilvaren is the one being censured, and will not be moved. |
| `no_sways_left` | You have swayed twice, which is all there is time for. |
| `no_effect`, at a motion | Ilvaren already leans that way. |
| `no_effect`, at a tribunal | Ilvaren does not vote to expel you. |
| `none_held`, delegating | You have no Apprenti. |
| `all_busy`, delegating | All your Apprenti are busy until next season. |
| `none_held`, boosting | You have no Allies to add. |
| `all_busy`, boosting | All your Apprenti are busy until next season. |
| `needed_for_price`, boosting | What Æther you have goes on the price. |
| `not_allowed`, boosting | Nothing can be added to this roll. |

`unknown` and `bad_boosts` are mistakes of the caller and the screen cannot cause them. An id with no sentence is shown as the id, and an error is reported. If the rules ever refuse a command that the screen offered, the page is read again and shows the reason.

### 3.4 Checks

| | By | Do | Expect |
|---|---|---|---|
| B1 | H | For each Order: work out the contrast of ink on plate, and of the edge on the panel, by the WCAG formula | At least 4.5 to 1, and at least 3 to 1 |
| B2 | H | Compare the six pairs of letters | All different |
| B3 | P | Look at a picture of the table and arenas panel in grayscale | Every Order and rival can still be told apart |
| B4 | H | Each row of the tables in 3.2, with amounts 1, 2 and -1 where allowed | The words given, with the right singular and plural |
| B5 | H | Every reason id in the specs named above, except `unknown` and `bad_boosts`, in each place it can be given | A sentence as in 3.3, without the id in it and without a brace |
| B6 | H | For every kind of option: make it unavailable, and click its button by sending a mouse click to the window | The reason is in sight, nothing was sent, and the state is the same |

In a headless test, `pressed.emit()` runs even on a disabled button. Tests therefore send clicks through the window, or check `disabled` first.

## 4. The pages, and what follows what

### 4.1 Two kinds of page

- A **choice page** belongs to the step the rules are at. It stays until the player's choice moves the rules on.
- A **reading page** tells what has just happened. Its one way forward is **Continue**, which sends nothing to the rules.

After each command, the public log entries it added are looked at in order. They give the reading pages to show first, in that order. Then comes the choice page of the present step.

| A new log entry | Reading pages |
|---|---|
| `challenge_done`, for an event | `event_result` |
| `vote` on a motion or Censure | `council_result` |
| `verdict` | `tribunal_result` |
| `challenge_drawn`, for an opportunity | `opportunity` |
| `stance`, in season 1 | `income` |
| `stance`, in a later season | `rivals` for the season before, then `income` |
| `agenda_completed` | `action_result` |
| `ending` `agenda_completed` or `expelled` | `ending` |
| `ending` `time_up_rival` or `time_up_seated` | `rivals`, then `ending` |

| The rules are at | Choice page |
|---|---|
| before the wizard is made | `title`, `origin` |
| an origin's `scene`, `after`, `choose_order` | `scene`, `scene` showing the closing text, `order` |
| an open offer | `agenda` |
| `council`, no tribunal sitting | `council` |
| `council`, a tribunal sitting | `tribunal` |
| `diplomacy` | `event` |
| `delegate` | `delegate` |
| `actions` | `actions` |
| `stance` | `stance` |
| game over | none. `ending` stays until the player starts over |

Entries not listed bring no page. Everything is in the log.

### 4.2 The seven steps

| Step | Page | Controls | What moves on |
|---|---|---|---|
| 1 Income | `income` | Continue | Continue, to `council` or `tribunal` |
| 2 Council | `council`, or `tribunal`; then its result | sway, Censure, three votes; or sway and call the vote | a vote, or calling it; then Continue |
| 3 Diplomacy | `event`, then `event_result`; or `opportunity` | approaches, boosts, decline | committing or declining, then Continue; for an opportunity, Continue |
| 4 Delegate | `delegate` | two options, skip | any of the three. Skip is always enabled |
| 5 Actions | `actions` | nine actions, boosts, commit | **End your actions**, always enabled; or completing the Agenda |
| 6 Stance | `stance` | five Stances, the gift | choosing one. Not asked in season 8 |
| 7 Rivals act | `rivals` | Continue | Continue, to the next `income` or to `ending` |

### 4.3 The way forward on every page

| Page | Way forward |
|---|---|
| `fault` | **Quit** (see 5.1) |
| `title` | **Begin** |
| `origin` | either origin. **Back** returns to `title` |
| `scene` | any of its choices; **Continue** after closing text |
| `order` | any of the three Orders |
| `agenda` | either Agenda |
| `council` | **Vote for**, **Vote against**, **Abstain**: always enabled |
| `tribunal` | **Call the vote**: always enabled |
| `event` | **Decline**: always enabled |
| `delegate` | **Skip**: always enabled |
| `actions` | **End your actions**: always enabled |
| `stance` | every Stance |
| `income`, `rivals`, `opportunity`, `event_result`, `council_result`, `tribunal_result`, `action_result` | **Continue**, or **See how it ends** if `ending` is next |
| `ending` | **Start over** |

These controls are in the page's foot, except choices that are cards in the body, and are in the node group `forward`.

### 4.4 Checks

| | By | Do | Expect |
|---|---|---|---|
| C1 | H | Give the function that chooses pages each row of both tables in 4.1, with hand-made entries | The pages named, in that order |
| C2 | H | A vote, after which an opportunity is drawn | `council_result`, `opportunity`, `delegate` |
| C3 | H | Choose a Stance in season 2, with no rival doing anything that shows | `rivals`, `income`, then `council` or `tribunal` |
| C4 | H | End the actions in season 8 | `rivals`, `ending`. No `stance` |
| C5 | H | Play 20 games, seeds 1 to 20, each in a new main scene, only by clicking enabled buttons in sight, chosen by a generator of the test's own. Never click **Quit**, **Start over** in the top bar or on `ending`, or the two buttons of the top bar's question, **Start over** and **Go on playing**. Where buttons outside the group `forward` are left to choose from, one in `forward` is taken one time in three. Each game stops when `ending` is reached, with nothing clicked there | At every moment at least one button in `forward` is in sight and enabled. Every game reaches `ending`. No error |
| C6 | H | In C5, count the pages seen | Every page in 4.3 except `fault`, `tribunal`, `tribunal_result` and `action_result` was seen. D5, E6 and J2 cover those |

## 5. Before the seasons

### 5.1 The pages

**`title`.** The game's title, large and the first thing seen (`art-on-screen.md` 1), a field with the default name in it, **Begin** and **Quit**. The field accepts as many characters as a name may have. What the rules make of the typed name is in `wizard-and-origins.md` W6. An empty field is not an error. The page has a full background if its file is there (`art-on-screen.md` 7).

**`origin`.** Both origins as cards, each with name, summary and a button **Choose**. Back keeps the typed name. Choosing sends the typed name and the origin together.

**`scene`.** The scene's picture across the top, if its file is there (`art-on-screen.md` 5), its title and text, then its choices as buttons. Each has its text and what it gives, such as `+1 Potence`. After a choice, if there is closing text, the choices go and the closing text and Continue take their place. The wizard panel shows the trait already raised. There is no way back.

**`order`.** Three cards with badge (the emblem is 32 high here), full name, and the words for what it gives.

**`agenda`.** The finished wizard is in the left panel. Two cards side by side, Scholarly first. Each has title, kind, text, the foundation in words and numbers, the steps with their number, trait, difficulty and price, the culmination, and **Choose this**. Under both: "The one you leave goes to a colleague. You will not be told which."

Example of a card's numbers, for Canto Magica:

```
Needs       2 Influence in each of 2 Orders besides your own
4 steps     Magery, 2 successes. Each costs 1 Æther, also if it fails
At the end  Magery, 4 successes, with up to 3 boosts
Once a season, for 1 action
```

For Forbidden Arts the steps also say `and +2 Scrutiny`. For Grand Councilor the end is `A vote: at least 5 for, and more for than against`.

**`fault`.** If a data file fails its checks, no game can begin. This page takes the place of `title`, lists every message of the loaders, and has Quit.

### 5.2 Checks

| | By | Do | Expect |
|---|---|---|---|
| D1 | H | Launch and press Begin, then Back, with `Ada` typed | `origin`, then `title` with `Ada` still there |
| D2 | H | For both origins: click through `title` to `agenda`, taking the first choice each time | The pages in order, closing text where `wizard-and-origins.md` O3 has it. The texts are those of the data, with tokens replaced |
| D3 | H | Type `{kem} [b]x[/b]` as the name, and go on to the first scene | The wizard panel shows exactly that |
| D4 | H | At each scene, compare the words on each choice with the trait raised by choosing it | The same |
| D5 | H | Start with a copy of `endings.json` that has a fault | `fault`, with the message. No Begin |
| D6 | H | Seeds 1 to 20: open `agenda` | Two cards, Scholarly first. Each has the numbers of `balance.gd` for that Agenda |

## 6. The seasons

### 6.1 The table

A strip across the top of the centre, always there except on `council`, `tribunal` and their results, where the page shows a larger table. It has six seats, in the order `indago`, `verum`, `ars`, `vendex`, `aedilis`, `rutilis`:

| Seat | Line 1 | Line 2 |
|---|---|---|
| A rival's | badge, short name | `Regard -1` with its icon, and `×2` if they have a second vote |
| The player's | badge, `You` | |
| An Order without a leader | badge, `No leader` | `With you` if it follows the player, otherwise nothing |

If the file of a rival's portrait is there, their seat shows the face at the left with the badge on it. `×2` is then on line 1, and Regard has no icon. Sizes and widths are in `art-on-screen.md` 3.1 and 6.2.

Clicking a rival's seat opens their card (7.3) over the page.

### 6.2 `income`

Title: "Season 3 begins". The Stance in force, then every number that Income changed, in log order, in the words of the log (8). A gain that was lost at a limit is there too. Continue reads **To the Council**.

If a tribunal is next, a line says so: "There is no motion this season. It is about you."

### 6.3 `council`

```
+--------------------+--------------------+--------------------+
| [In] No leader     | [Ve] Ilvaren       | [Ar] You           |
| Abstains           | For, 1 vote        | 1 vote             |
| Nobody leads it    | Lean +2: +1 on     |                    |
|                    | this, +1 you voted |                    |
|                    | together           |                    |
|                    | (For) (Against)    |                    |
+--------------------+--------------------+--------------------+
|  OPEN THE ARCHIVE                                            |
+--------------------+--------------------+--------------------+
| [Vx] Hesh-Karu ... | [Ae] No leader ... | [Ru] Casimir ...   |
+--------------------+--------------------+--------------------+
  The old archive has been shut so long that ...
  If it passes: +2 Æther. Now: Æther 4 to 6.
  Sway a colleague for 1 Influence: 2 left. You have 3 Influence.
  Instead, for 1 Prestige: (Censure Ilvaren) (Hesh-Karu) (Casimir)
  ------------------------------------------------------------
  (Vote for: 2 to 1, passes) (Vote against: 1 to 2, fails) (Abstain: 1 to 1, fails)
```

- **The badges** in this table, and in the same table on other pages, say their Order's name on hover or focus (`art-on-screen.md` 2.2). The sketch has letters where the emblems are. Behind `council` and `council_result` there is a picture of the chamber if its file is there (`art-on-screen.md` 7).
- **Each seat** says its side, its votes, and why. For a rival that is the lean with each of its parts that is not 0: on this motion, for having voted together, from sway. An Order that follows the player says `Votes as you do`.
- **If it passes** gives the effects in words, and then the changes it would really make now. If nothing would change it says `Now: nothing would change.`
- **The three votes** each show the count they would lead to, and whether the motion would pass. A tie is written `a tie, fails`.
- **Sway** is two buttons on each rival's seat, **For** and **Against**. One press pays and is final. The page is read again at once, with new leans and counts.
- **Censure** is three buttons. Pressing one opens its terms in place of the motion's text: the price, the Evidence it uses, how each would vote, the count for each vote, and what happens if it passes. **Bring Censure** does it; **Back** costs nothing. Afterwards the page is the same, with Censure and its target in the middle.
- The reason for an unavailable sway or Censure is under its button. Where all three Censure buttons have the same kind of reason, each still has its own line.

**`council_result`.** The same table with how each Order voted, the count, `The motion passes` or `The motion fails`, and what changed, in the words of the log.

### 6.4 `tribunal`

The text `opening` from `tribunal.json`, or `opening_again` if one was survived before, and the same table with the question in the middle: "Shall <name> be expelled?"

- Each seat says `To expel you`, `Against it`, `Abstains` or, for the player, `No vote`, with the number of votes and why: the Regard, that they have been swayed, that the Order follows the player, or that nobody leads it.
- Votes for tribunals survived have a line of their own: "Last time still counts: 1 vote to expel you."
- Each rival has one button, **Make them abstain**, for 1 Influence.
- Under it stands what each result brings: "If you are expelled, the game ends. If you stay: Scrutiny 5 to 2, Prestige 2 to 1."
- The foot has **Call the vote: 2 to 1, you are expelled**, or `1 to 1, a tie does not expel you`, or `0 to 1, you stay`.

**`tribunal_result`.** The table, the count, the text `survived` or `expelled`, and what changed.

### 6.5 `event` and `opportunity`

**`event`.** The challenge's picture across the top, if its file is there (`art-on-screen.md` 5). Then title, where it takes place, the text, and if the challenge is about one rival, who. Then the **approaches** and, in the foot, **Decline: costs nothing**.

Each approach is a row:

| Shown | Example |
|---|---|
| Label | `Unpick whatever is in the walls` |
| The chance without boosts, or that there is no roll | `Magery, 50%`, `Always works` |
| The whole price, the action included | `1 action, 1 Æther` |
| Success, failure | `+1 Prestige, +2 Influence in the Kemish Lowlands`; `+1 Scrutiny` |
| If it cannot be chosen, why | `You are short of 1 Æther.` |

Pressing a row opens the roll panel (6.9) under it. Only one is open at a time.

**`event_result`.** The same picture and title, and the result (6.9), with Continue.

**`opportunity`.** The same as `event`, picture included, to read only: no row opens and nothing can be paid. It says "This stays on the table for 3 seasons, counting this one. Take it when you take your actions." Continue.

### 6.6 `delegate`

"One free Apprenti can earn you something this season. It costs no action." Two buttons, each with its result: `+1 Æther, 3 to 4` and `+1 Resource, 2 to 3`. Under both: "They are busy until next season, and cannot boost a roll." The foot has **Skip**. With no free Apprenti both are disabled with the reason.

### 6.7 `actions`

Two columns: the nine actions on the left, 240 wide, in the order of the rules; what is chosen on the right. The foot has **End your actions**, and with actions left `End your actions: 2 left will be lost`.

- **An action's row** has its name. If none of its choices is available it is dimmed, with the reason of its first choice. It can still be opened.
- **With 0 actions left** every row is dimmed with that reason, and the page waits for the player to end.

What the right column shows:

| Action | Choices | Shown before committing |
|---|---|---|
| Invest | the twelve arenas, then 1, 2 or 3 | Without a contest: what goes in, what is wasted, the number there after, and who would lead. Contested: below |
| Take an opportunity | each one on the table with its seasons left, then its approaches | as `event`, without a picture |
| Further your Agenda | none; for Imperium, Charisma or Potence with both chances | The step's or culmination's text, steps done of how many, the roll panel. For a vote: below |
| Assess a rival | the three rivals, with Evidence and what is known | the roll panel |
| Court a rival | the three rivals, with Regard | the roll panel |
| Gather Æther or Resources | the two | `+2 Æther, 3 to 5` |
| Gather Allies | none | the roll panel |
| Do a public service | Charisma or Foresight, with both chances | the roll panel |
| Lie low | none | `-2 Scrutiny, 2 to 0` |

- An action without a roll has one button, **Do it**, with its price: `1 action`. For investing that is `1 action, 3 unused Influence`.
- **A contested investment** is the roll panel with these lines for success and failure:

```
Contested by Casimir, who has 2 there
If you win     3 go in, 1 becomes 4. You lead Roth: +1 Influence each season
If you lose    1 goes in, 1 becomes 2. 2 are wasted
Either way     Casimir's Regard falls from 0 to -1
```

- **The Grand Councilor vote** shows the table of six seats with each side and why, the count, `It needs at least 5 for`, and whether it would pass. Then: "If it passes, your Agenda is completed and the game ends. If it fails: -1 Prestige." The button is **Put it to the table: 5 to 1, passes**. A vote that would fail can still be held.
- **After committing,** the result (6.9) takes the right column, and the left column is read again. Choosing any action replaces it. No Continue is needed, unless the game has ended.

### 6.8 `stance` and `rivals`

**`stance`.** "How will you spend next season?" Five cards in the order of the rules. Each has the name, actions, Influence, Æther, what else it gives, and its dice, in words: `+1 die on Magery`, `-1 die on Charisma`, `+2 dice against schemes`, `+2 dice when you Assess`. The one in force says `Now`. The button is **Choose**. Respite has two, **Choose, with 1 Ally** and **Choose, with 1 Resource**. If Scrutiny has a warning it is here too (7.1).

**`rivals`.** Title: "How season 2 ended". What could be seen of each rival, in log order and in the words of the log:

- each investment: who, how much, where, from what to what;
- a rival who finished: the name, the Agenda's title, its `completed.rival` text, the second vote, and the Prestige it cost;
- a scheme: who, both sides' dice, where the player's dice came from, whether it worked, and what was lost;
- unused Influence that was lost, and opportunities that left the table;
- arenas where the lead passed from one to another last season: `You no longer lead the Kemish Lowlands. Nobody does.` This comes from the arenas' report for the season before. It is left out when the game has ended, since no new season has begun.

If a rival did nothing that shows, nothing is said about them. The page never says why a rival invested, that anything was left out, or how a plan is going. It ends with "The numbers at the sides are already those of season 3.", or, when the game is over, without it.

### 6.9 The roll panel and the result

One component for every roll the player makes: approaches, Assess, Court, Gather Allies, public service, Agenda steps and culminations, contested investments.

```
Win over the officers                                  Chance 31%
Charisma 3                                               3 dice
+ Allies 1                                               1 die
Needs 3 successes. Each 4, 5 or 6 is one
Boost with Allies     [ 0 ]  [*1*]  [ 2 ]     spends 1 Ally
Price                 1 action, 2 unused Influence
If it works           +4 Influence in Roth, +1 Ally
If it fails           -1 Prestige
( Roll: 31% )   ( Back )
```

| Line | Contents |
|---|---|
| Chance | For the number of boosts now chosen, written by the rules' own function, `Dice.percent_text`, which the panel reaches through `words.gd` (12.1). Also on the button |
| Dice | The trait and each modifier on its own, by name: `Magery 3`, `Ordo Indago +1`, `Studious +1`, `the Koinon +1`, `at least one die +1`. Then the boosts. Then the sum |
| Difficulty | `Needs 2 successes. Each 4, 5 or 6 is one`. Opposed: `Against Casimir's 4 dice. Reach their successes; a tie is yours` |
| Boosts | One button for each number from 0 to what is available, with the chosen one framed. What they cost: `spends 2 Allies`; for Apprenti `keeps 1 Apprenti busy until next season`. If none is available, the reason |
| Price | All of it, the action included. Boosts are not in it |
| If it works, if it fails | In words. Where a limit would cut a change, the real change too: `+5 Æther (only 2 fit)`. Nothing is written `Nothing` |
| Backlash | Magery only: `Backlash 13%: two or more 1s. +1 Scrutiny, from 2 to 3, whether or not it works`. At the highest Scrutiny: `+1 Scrutiny, but it is 6 and can go no higher`. A price that raises Scrutiny is counted in first |

- It opens with 0 boosts chosen. Choosing another number changes the chance, the dice, the cost of boosts and Backlash at once. It sends nothing to the rules and draws nothing.
- **Roll** commits. There is no second question. **Back** closes the panel and costs nothing.
- A chance of `0%` can be committed. A line says `This cannot succeed.`
- An unavailable roll shows all of this, with Roll disabled and the reason beside it.
- Without a roll the panel has no dice, difficulty, boosts or Backlash. It says `No roll. This always works`, and the button is **Do it**.

**The result** takes the panel's place:

1. Every die, in the order rolled, as a square with its number: first those of the pool, then, after the word `Boosts`, those of the boosts. A success is a filled square. Any other is an outline. In a Magery roll each 1 is also underlined. For an opposed roll the other side's dice are in a row of their own, with the rival's name.
2. `2 successes of 2 needed: it works.` Opposed: `2 successes to Casimir's 1: it works.`
3. Backlash, if any: the text `backlash` of `tribunal.json`.
4. The story, where the data has one: `success_text` or `failure_text` of the approach; `success`, `failure` or the completed text of the Agenda.
5. Every number that changed, in the words of the log.

The dice appear at once. Nothing has to be waited for.

### 6.10 Checks

"From" names a fixture or test of another spec. The state is made there and given to the screen.

| | By | Do | Expect |
|---|---|---|---|
| E1 | H | From `council-and-motions.md` C10a: read the page | Six seats in order with sides and votes as in `meeting()`. The three buttons have 2 to 1, 1 to 2 and 1 to 1. `Æther 4 to 6` is there. Each Censure is disabled with the reason for `no_evidence` |
| E2 | H | E1, press For at Casimir | 2 unused Influence, `Lean +1`, the buttons have 3 to 1, 2 to 2 and 2 to 1. Each Censure has the reason for `already_swayed` |
| E3 | H | Each of the eight motions, each way to vote | The count, the result and the changes on the button and page before are those on `council_result` after |
| E4 | H | From C10d | `+1 Scrutiny if you have 2 or more`, and `Now: nothing would change.` |
| E5 | H | From C10e: open Censure of Hesh-Karu, press Back; open it again and bring it | After Back the state is the same. Before bringing it the page has the price, 2 Evidence and 3 to 1, and no number for the plan |
| E6 | H | From `scrutiny-and-tribunals.md` V2a: read the page; make Hesh-Karu abstain; call the vote. Then V2a again, calling at once | 2 to 1, expelled; 1 to 1, stays; `tribunal_result` with Scrutiny 5 to 2. Then `tribunal_result` with See how it ends |
| E7 | H | Every approach of every challenge, as an event or from the table, both ways (`challenges.md`) | Label, chance, price, success and failure before; the right text and the same changes after |
| E8 | H | Any event: Decline | No dice, no cost, `delegate` |
| E9 | H | From `season-and-stances.md` S4c, S4d, S4e at `delegate` | The reasons for `all_busy`, `none_held`, `at_limit`. Skip is enabled each time |
| E10 | H | On fixture F there, at `actions`: read the rows | Nine, in the order of A1. With 0 actions left all have the reason for `no_actions`, and End your actions is enabled |
| E11 | H | From `arenas-and-influence.md` W4: open Roth, 3 | The lines of 6.7. 50%, 64% and 75% for 0, 1 and 2 boosts. Nothing changed by looking |
| E12 | H | From `agendas.md` G7a and G7b: open the action | 5 to 1, passes; 3 to 0, fails, and the button is enabled |
| E13 | H | For each kind of roll in 6.9: open the panel, choose each number of boosts | Chance, dice and Backlash are those of that entry in the preview's `options`. The dice parts add up. The generator's `state` is unchanged until Roll |
| E14 | H | A Magery roll with Scrutiny 2; with 6; a step of Forbidden Arts with Scrutiny 1 | `from 2 to 3`; `can go no higher`; `from 3 to 4` |
| E15 | H | `dice-and-boosts.md` R10, each row with a player's roll, as a result | Every face in order, the successes and the needed number, 1s underlined only for Magery |
| E16 | H | At `stance`: read the cards | Every number of T1 in `season-and-stances.md`. Respite has two buttons |
| E17 | H | From `rivals.md` S5, its worked step 7, the player leading Kem when that season began: open `rivals` | The three investments, Ilvaren's finish with Forbidden Arts, the scheme with 4 and 5 dice, Kem 3 to 2, Scrutiny 2 to 3, Prestige 3 to 2, and that the player no longer leads Kem. Not the word Imperium or Canto Magica, and nothing about a plan |
| E18 | P | Play three seasons. Before each commitment say aloud what it costs, its chance, and what can go wrong | Always possible from the page alone |
| E19 | P | In the same seasons, look at every page for a wait, a page with nothing to do, or a surprise | None |

## 7. The side panels and the rival's card

### 7.1 The wizard, left

From top to bottom. Each of the five Backgrounds and Scrutiny has its icon before its word (`art-on-screen.md` 3), as have actions left, Influence and Scrutiny in the top bar.

| Part | Shown |
|---|---|
| Name | as plain text, wrapped if long, also inside a word |
| People and Order | `Human`, and the Order's name on its plate |
| Traits | Potence, Charisma, Foresight, Magery. Beside each, apart from the number, every bonus or penalty in force: `Magery 3   Ordo Indago +1, Studious +1`. Bonuses are never added into the number |
| Backgrounds | Æther, Allies, Apprenti, Prestige, Resources. For Apprenti also `1 busy` |
| Lasting gain | `+1 Æther every season`, if there is one |
| Stance | its name, and its dice that belong to no trait: `+2 dice when you Assess`, `+2 dice against schemes` |
| Scrutiny | `Scrutiny 2 of 6`, and the warning if there is one |
| Agenda | title; the foundation with what is there: `Foundation: 1 of 2 Orders`, then `in place` or `not in place`; `Steps 2 of 4`; what is next: a step, the last roll, or the vote; `Done for this season` if it was advanced |

**The warning** uses the text of its level in `tribunal.json`. Under it, for `near`: "At 5 the next Council is a tribunal." For `due`: "Lose 1 before the next Council, or it is a tribunal." Both add what Income lowers: "Income comes first: Respite takes 1, leading Ithgar takes 1." With `due` there is also how it would go today: each side with its badges, and the count, `Today: 2 to 1, you would be expelled`.

### 7.2 The arenas, right

A heading with four columns: `You` with the player's badge, and the badges of the three rivals. These four say their Order's name on hover or focus (`art-on-screen.md` 2.2). Then the twelve arenas in the order of the rules, with a small gap between regions, Affiliations and Orders. Each arena has two lines:

```
Kemish Lowlands        3 (+1)     0      1     2 (+1)
  +1 Resource each season. You lead.
```

- **Line 1:** the name, with a badge before an Order's, and each magus's Influence. In brackets is what changed last season, only if it is not 0.
- **Line 2:** the benefit, or `No benefit` for an Order, then who leads: `You lead`, `Casimir leads`, or nothing. For an Order without a rival that follows the player: `Votes with you`.
- The leader's number has a frame around it.
- Every rival's number is always there. Nothing marks an arena as one that a rival's Agenda uses.
- In season 1 there are no changes. What changed this season so far is in the log.

### 7.3 A rival's card

Opened from their seat. It lies over the page, and **Close** or Escape takes it away. Opening it sends nothing.

If the file of the rival's portrait is there, it stands at the left under the name, with the text beside it. Without it the text has the whole width (`art-on-screen.md` 6.3). Regard, Evidence and Influence have their icons (`art-on-screen.md` 3).

It shows the name, people and home (`Human, of Roth`), Order, description, the line they say now, Regard from -3 to 3, Evidence, votes, Influence in every arena where they have some, and:

- **What you know,** from the table below.
- **What you have seen them do:** one line for each season, oldest first, from the public log: `Season 2: 1 Influence into Ordo Indago`. It is a plain list. It counts nothing and points nothing out.
- If they are the one who would scheme now: "Likes you least. As things stand they will scheme against you at the end of this season."
- For one who has not finished: "Each season they may come one step nearer to what they want. It takes them 5." This is a rule and the same for all.

| What the rules let be read | The card, under What you know |
|---|---|
| nothing learned | `You do not know what they want.` |
| the kind | `What they want is Scholarly.` or `Actuative` |
| which Agenda, also after the Evidence was used | `They are working on Canto Magica.` and its `rival_text` |
| finished | `They have finished Canto Magica. They have 2 votes.` |
| the game is over | `Canto Magica, 3 of 5.` or `Canto Magica, completed.` |

If the same Evidence leaves only one Agenda possible, the card does not say so. Until the game is over nothing says how far a plan has gone. The screen reads `agenda_kind`, `agenda` and `plan` and never works out one of them.

### 7.4 Checks

| | By | Do | Expect |
|---|---|---|---|
| F1 | H | On fixture F with each Stance and each Order | Traits as in the state, with each bonus beside them and never added. Busy Apprenti shown |
| F2 | H | `scrutiny-and-tribunals.md` V1a to V1g | No warning, `near`, `due` 1, `due` 2, `near`, none, none. With `due` the count is that of `tribunal()` |
| F3 | H | `arenas-and-influence.md` R10a to R10d | Twelve arenas, 48 numbers, changes, leaders and benefits as reported |
| F4 | H | For each row of the table in 7.3, and for `rivals.md` K1a to K1i | The words given. For K1i nothing about `rutilis`. No card speaks to the player about what the rival wants: for each of the four Agendas, once known, the card has its `rival_text` and not its `text`, and no "you" or "your" from `They are working on` to the end of the `rival_text` |
| F5 | H | `rivals.md` K4a to K4e: for each set of copies, collect every text on the whole screen, with each card opened | Equal within the set, wherever that spec says the copies are equal |
| F6 | H | Search `scripts/ui/` and `scenes/` for `snapshot(`, `secret_log` and `rng_state` | None found |
| F7 | H | A rival invests in seasons 1, 2 and 3; open the card in season 4 | Three lines, in that order, as logged |
| F8 | P | After four seasons, guess what each rival wants from their cards and the arenas panel alone. Look at the ending | What was seen gave grounds for a guess, and nothing on the screen gave it away |

## 8. The log

Every entry of the public log has one line, in the order they were added, under a heading for its season: `Before the first season`, `Season 1`, and so on. Nothing is left out, and nothing is put together from several entries. Lines are never changed.

### 8.1 Lines for a changed number

```
<thing> <before> to <after> (<amount>): <reason>.
```

If less happened than was due: `Æther 9 to 10 (+1 of +3): Gather Æther or Resources.` If nothing did: `Æther stays 10 (0 of +1): a lasting gain.`

| `what` | Thing |
|---|---|
| `actions`, `influence` without a place | `Actions left`, `Unused Influence` |
| `influence` in an arena, the player's; a rival's | `Your Influence in the Kemish Lowlands`; `Ilvaren's Influence in the Kemish Lowlands` |
| a Background, a trait, `scrutiny` | its name |
| `busy` | `Busy Apprenti` |
| `regard`, `evidence` | `Regard of Ilvaren`, `Evidence on Ilvaren` |
| `agenda_steps` | `Steps of your Agenda` |
| `aether_income` | `Lasting Æther each season` |

| `why` | Reason |
|---|---|
| `origin:<choice>` | the choice's text |
| `order:<id>` | the Order's name |
| `stance:<id>` | the Stance's name |
| `arena:<id>` | `you lead the Kemish Lowlands` |
| `apprenti_return` | `they are back` |
| `aether_income` | `a lasting gain` |
| `motion:<id>`, `motion:censure` | the motion's title; `Censure of Ilvaren` |
| `sway:<rival>` | `you sway Ilvaren` |
| `tribunal` | `the tribunal` |
| `challenge:<id>` | the challenge's title |
| `action:<id>` | the action's name |
| `boost:<id>` | `a boost for`, then the action's name or the challenge's title |
| `backlash` | `Backlash, two or more 1s` |
| `delegate` | `an Apprenti at work` |
| `actions_ended` | `you end your actions` |
| `season_end` | `the season is over` |
| `rival:<id>`, for the player's Prestige | `Ilvaren has finished` |
| `scheme:<id>` | `Ilvaren's scheme` |

**One exception:** a rival's own investment reads `Ilvaren puts 1 Influence into Ordo Indago: 2 to 3.` At the limit: `Ilvaren puts 1 Influence into Ordo Indago, where they can have no more: 10.`

### 8.2 Lines for everything else

| `kind` | Line |
|---|---|
| `stance` | `Your Stance is Wary.` |
| `roll`, the player's | `You roll Charisma: 4, 5, 1. 2 successes of 2 needed, a chance of 50%: it works.` Or `it fails` |
| `roll`, opposed | `You roll Charisma: 4, 5, 1, against Casimir's 6, 2, 1, 1. 2 successes to 1, a chance of 50%: it works.` |
| `roll`, a scheme | `Hesh-Karu schemes against you: 4, 5, 1, 2, against your 6, 1, 2 (Foresight 3). 2 successes to 1: it works.` |
| `invest` | `You invest 3 in Roth: 3 go in.` With a contest: `You invest 3 in Roth, against Casimir, and lose: 1 goes in, 2 are wasted.` |
| `motion` | `On the table: Open the archive.` or `You bring Censure of Ilvaren.` |
| `sway` | `Ilvaren's lean 0 to +1.` At a tribunal `Ilvaren will abstain.` |
| `vote` | `Open the archive: 2 for, 1 against. It passes.` or `It fails` |
| `tribunal` | `A tribunal: shall you be expelled?` |
| `verdict` | `The Council votes 1 to 1 on expelling you. You stay.` or `The Council votes 2 to 1 to expel you.` |
| `challenge_drawn`, `challenge_declined` | `The Sealed Granary.`; `You decline: The Sealed Granary.` |
| `challenge_done` | `The Sealed Granary, "Unpick whatever is in the walls": it works.` or `it fails` |
| `challenge_lost` | `Gone from the table: The Second Ledger.` |
| `agenda_offered`, `agenda_chosen` | `You are offered Canto Magica and Imperium.`; `You choose Imperium.` |
| `agenda_completed` | `You complete Imperium, in Roth.` Without a region, `You complete Canto Magica.` |
| `learned` | `What Ilvaren wants is Scholarly.`; `Ilvaren is working on Canto Magica.` |
| `agenda_finished` | `Ilvaren has finished what they were doing. It was Canto Magica. They have a second vote.` |
| `ending` | `The game ends: Still at the table.` with the ending's title |

The chance in a `roll` line is written by `words.gd`, as on the roll panel (12.1). `log_lines.gd` does not call `Dice`.

The secret log is not shown, not even after the game. An unknown `kind`, `what` or `why` is shown as its id and an error is reported.

### 8.3 Checks

| | By | Do | Expect |
|---|---|---|---|
| G1 | H | Each row of the tables in 8.1 and 8.2, with a made-up entry | The line, filled in |
| G2 | H | `season-and-stances.md` L1b | `Actions left 3 to 2 (-1): Gather Æther or Resources.` and `Æther 9 to 10 (+1 of +3): Gather Æther or Resources.` |
| G3 | H | In the 20 games of C5, after every command | As many lines as public entries, under the heading of their season. No id, brace or empty reason in any. No error |
| G4 | H | In the same games, for each number in the top bar and the side panels: take the last line about it | If there is one, it ends at the number shown |
| G5 | H | In the same games, until each is over | No line names the Agenda of a rival that `view()` does not give, or says anything about a plan |
| G6 | P | After a whole game, pick five numbers in the panels and explain each from the log | Always possible |

## 9. The ending

### 9.1 The page

From top to bottom. The side panels stay and the log can be read. Above the title is the ending's picture, if its file is there (`art-on-screen.md` 5).

1. The ending's **title**, large.
2. For `agenda_completed`: the `completed.player` text of the Agenda in `agendas.json`. For Imperium also the region: `It is Roth.`
3. The ending's **text**.
4. **The wizard:** name, Order, the season it ended in, the Agenda and how far it got: `Maren Tallis of Ordo Ars, in season 8. Canto Magica, 3 of 4 steps.` With all steps done: `all steps done, and not completed`. Then `You turned down Imperium.`
5. **Each rival,** in table order: badge, name, the Agenda with its kind, and `completed` or `3 of 5`; whether it was the one the player turned down, `the one you turned down`; then their text, finished or unfinished.
6. In the foot: **Start over** and **Quit**.

All of it is the same for every ending apart from the text. Everything needed is readable once the game is over (`season-and-stances.md` L2, `rivals.md` K2).

### 9.2 The data: `assets/data/endings.json`

UTF-8 JSON, one object:

| Field | Type | Meaning |
|---|---|---|
| `endings` | object | Exactly the four ending ids. Each has `title`, a string, and `text`, an array of one string for each paragraph |
| `rivals` | object | Exactly the three rival ids. Each has `finished` and `unfinished`, both strings |

Names are tokens, as in `wizard-and-origins.md` D3. The whole file:

```json
{
  "endings": {
    "agenda_completed": {
      "title": "What you came for",
      "text": [
        "You wanted one thing, and you have it. Your colleagues are going back over the seasons to see when it began. They are rather good at it, now that it is no use.",
        "The council room has the same draught it always had. You catch yourself, in the quiet after supper, wondering what you want now."
      ]
    },
    "time_up_seated": {
      "title": "Still at the table",
      "text": [
        "The seasons went by, and you are still in your chair. Better people than you have asked for more than that, and been shown the stairs.",
        "What you wanted is still there to be wanted. Nobody else has got what they came for either. You can tell from the way they pass the salt."
      ]
    },
    "time_up_rival": {
      "title": "Somebody else's turn",
      "text": [
        "The seasons went by, and not everyone at the table went without. Somebody has what they came for, and it is not you. You were there for all of it. You may even have voted for some of it.",
        "You have kept your chair, your keys and your papers, which are in the drawer, in order. You will have to go on dining with people who got what they wanted. They have become so much easier to talk to."
      ]
    },
    "expelled": {
      "title": "Seen out",
      "text": [
        "A carriage has been sent, which is kind. The two people you had never met sit across from you and admire the view. Some way along the road you notice that the doors have no handles on the inside.",
        "What you were working on is in your desk. By evening somebody will have opened it, and by winter somebody will have gone on with it. There is an empty chair at the Council. They will be looking round the room."
      ]
    }
  },
  "rivals": {
    "verum": {
      "finished": "They have made one last correction to the history, and it is themselves. It runs to a chapter. They have asked several people whether it is too long, and have written down who said yes.",
      "unfinished": "They have gone back to the history. There is a page in it now that says only \"see below\", and there is nothing below. They do not seem hurried. They never have."
    },
    "vendex": {
      "finished": "The lower vault is shut, and they still count the keys. They no longer count them twice. Asked whether anything has changed, they say so, quietly, and wait for the next question.",
      "unfinished": "They still keep the lower vault, and count the keys each evening. Some evenings they count them again. Nobody has ever heard them raise their voice, but lately a door has been closed rather hard."
    },
    "rutilis": {
      "finished": "Every ambassador's child has been sent a present, with a card in a good hand. The ambassadors were sent cards too. They read theirs several times, and then came to call, one at a time, by the back stairs.",
      "unfinished": "They still know every child's name. At dinner they asked after one who has been grown for years, and for a moment did not know where to look. Then they poured for everybody."
    }
  }
}
```

**Rules for the text,** also if it is changed:

- It is true however the game went. An ending's text fits every Agenda, Order and number. A rival's text fits all four Agendas and every ending, the player having been expelled included.
- It never says what gods, magic or the things in the vault are, and is true under both readings in `hub/reference/setting-notes.md`.
- It names nobody, from the timeline or otherwise, and gives no year. The page shows the names beside it. A rival is "they".
- It gives no numbers and names no Agenda.

### 9.3 What the loader checks

`names.json` is loaded first. Every fault is reported with the file, the id and what is wrong. With any fault a new game cannot be started. The checks can be run on parsed data.

| | Check |
|---|---|
| L1 | The file exists, is valid JSON and is one object |
| L2 | `endings` has exactly `agenda_completed`, `time_up_seated`, `time_up_rival`, `expelled`, and `rivals` exactly `verum`, `vendex`, `rutilis`, each with exactly its fields of the right type. Nothing is empty |
| L3 | Every token is an id in `names.json`, and no other brace appears |

### 9.4 Checks

"The longest content" in A2 means: a name of 24 letters `W`; for each page the longest title, text and labels in the data; every number at its limit; every option unavailable with its longest reason; and a tribunal due.

| | By | Do | Expect |
|---|---|---|---|
| H1 | H | Load the shipped file | No faults. Equal to 9.2 |
| H2 | H | Load copies with one fault each: text that is not JSON (L1); `expelled` missing (L2); a fifth ending (L2); `vendex` without `finished` (L2); `text` an empty array (L2); `title` a number (L2); `{nowhere}` in a text (L3). Then one with two faults | Each refused with a message naming the fault; both reported |
| H3 | H | `season-and-stances.md` E1a, E1b, E1c and E1f, each through the screen | The title and text of `agenda_completed`, `time_up_seated`, `time_up_rival` and `expelled`. All four Agendas named, each with its holder. Each rival's plan as in the state |
| H4 | H | For each rival, finished and not, with each of the three Agendas left | The right text, Agenda and number |
| H5 | H | In H3, the page before the rules had ended the game, and after | No hidden Agenda before; all after |
| H6 | H | E1a with `imperium` and most Influence in `roth` | `It is Roth.` |
| H7 | H | Search the file for digits, the titles in `agendas.json`, `god`, `machine`, and the people under "Use with care" in the setting notes | None found |
| H8 | H | Search `scripts/` and `scenes/` for each text in the file | None found |
| H9 | P | Read the ten texts against the rules in 9.2, thinking of each ending and each Agenda in turn | No fault |

## 10. Starting over

Start over, from `ending` or the top bar, throws the game and its generator away, makes new ones, and opens `title`. Nothing is carried over: not the typed name, the log, a larger log, an open card, a chosen boost, or a page still waiting to be read.

**Seeds.** Each game's generator is made by the screen and seeded at random, once, before the wizard is made. Started with `-- --seed=123`, the first game uses that seed, and each later one the next number: 124, 125. Without it a new random seed is taken every time. The seed is written to the output when a game begins, so that a fault can be played again.

| | By | Do | Expect |
|---|---|---|---|
| J1 | H | In a new main scene, play seed 7 to its end by a fixed rule for what to click, and note everything on the screen and everything the rules give to read after each click. In another main scene play seed 6 to its end and press Start over, which gives seed 7. Play it by the same rule | The same as noted, after every click |
| J2 | H | For each of the four endings: reach it as in H3, press Start over, and begin a game | `title` with the default name. The new game has an empty log, no opportunity, Scrutiny 0, 0 Evidence, and no Agenda chosen |
| J3 | H | Press Start over in the middle of: a scene, an open roll panel with 1 boost, a reading page with another waiting, an open rival's card | `title` each time, and a new game goes as usual |
| J4 | H | Start over 20 times | The number of nodes in the tree is the same after each |
| J5 | P | Launch the game. Name a wizard, play an origin and all eight seasons to an ending, with no help. Press Start over and play the first season with the other origin | It can be done. It takes about 30 to 40 minutes. Nothing from the first game is left |
| J6 | P | Play until the ending is another one than in J5, for example by using Magery and never lying low | The page fits what happened |

## 11. The font

Body text, buttons, numbers and the log use the engine's default font (`ThemeDB.fallback_font`, Open Sans). Titles and headings use `assets/fonts/im_fell_english.ttf`, which the theme names. Which labels those are, and the check that the heading font has every letter, are in `art-on-screen.md` 1. If K1 below ever fails, a font that has the letters, with a licence that allows it to be shipped, goes into `assets/fonts/` for the body too.

In a trial with Godot 4.7.2 the default font had `Æ`, `æ`, `…`, `×`, curly quotes and the accented letters of western Europe. It had no arrows, stars, triangles or ticks, so the screen uses none of these. The test decides for 4.8.

| | By | Do | Expect |
|---|---|---|---|
| K1 | H | Collect every character from code 32 up in all files of `assets/data/`, `scripts/ui/` and `scenes/`. Add `Æ` and `æ`. Ask the font the theme gives for a `Label`, a `Button` and a `LineEdit` whether it has each, with `has_char` | It has all. A failure names the character and the file |
| K2 | H | Run K1 on a text with `★` added | It fails and names it |
| K3 | P | Look at the wizard panel, the `delegate` page and `device_of_ars` ("excess æther") | Æ and æ look like the letters around them |

A letter the player types that a font lacks is allowed, and is shown however the engine shows it.

## 12. Files, and who builds what

### 12.1 Rules for the code

- The screen calls the rules in `scripts/sim/` and implements none. It never works out a chance, count, limit, lead, reason, secret or next step. What it may do itself: put ids and numbers into words, pick the entry for the boosts chosen, and choose the page (4.1).
- **Only `scripts/ui/session.gd` touches the game.** It makes the generator and the game, sends commands, and gathers everything that may be read into one dictionary, the **picture**. In this section the word means that dictionary. Pictures to look at are in `art-on-screen.md`.
- **Only `scripts/ui/words.gd` writes a chance.** For that it may call `Dice.percent_text`, which turns a chance the rules have given into text, and nothing else of `Dice`. Every page, every panel and `log_lines.gd` gets each written chance, that of a Backlash included, from `words.gd`.
- **Every page and panel has the same two things:** a function `present(picture)`, which shows it, and a signal `command(id, args)`, which asks for something. They know neither the game nor each other. So each can be built and tested alone with a hand-made picture.
- `present` may be called again at any time, and then shows only the new picture.
- The main scene has all pages from the start, as empty scenes. Later orders fill their own and never change the main scene.

### 12.2 The files

Each scene has one script with the same name, in `scripts/ui/`. An order owns the files of one letter. These are the orders of Stage 1. Stage 1.5 adds no scene. The scripts it adds, and the files here that it changes, are in `art-on-screen.md` 11.

| Order | Scene under `scenes/` | Purpose |
|---|---|---|
| A | `main.tscn` | The frame: places the parts, shows the page that is due, passes commands to the session |
| A | `ui/top_bar.tscn` | Season, steps, actions left, Influence, Scrutiny, Start over and its question |
| A | `ui/order_badge.tscn` | One Order's badge or name plate, and the tag that says its name |
| A | `ui/fault_page.tscn` | Lists the faults in the data |
| B | `ui/title_page.tscn` | Name field, Begin, Quit |
| B | `ui/origin_page.tscn` | The two origins |
| B | `ui/scene_page.tscn` | One scene, its choices, its closing text |
| B | `ui/order_page.tscn` | The three Orders |
| B | `ui/agenda_page.tscn` | The two Agendas offered |
| C | `ui/wizard_panel.tscn` | The left panel |
| C | `ui/arenas_panel.tscn` | The right panel |
| C | `ui/seats.tscn` | The strip with six seats |
| C | `ui/rival_card.tscn` | One rival, and what is known of them |
| C | `ui/log_panel.tscn` | The log with its headings and its larger size |
| D | `ui/roll_panel.tscn` | One roll before it is made, with its boosts |
| D | `ui/result_panel.tscn` | Dice, text and changes after it |
| D | `ui/approach_list.tscn` | The approaches of one challenge, with the roll panel |
| D | `ui/event_page.tscn` | `event` and `event_result` |
| D | `ui/opportunity_page.tscn` | An opportunity that has arrived |
| D | `ui/delegate_page.tscn` | Delegate or skip |
| E | `ui/vote_table.tscn` | Six seats with sides and reasons, for motions, tribunals and the Grand Councilor vote |
| E | `ui/council_page.tscn` | `council` and `council_result` |
| E | `ui/tribunal_page.tscn` | `tribunal` and `tribunal_result` |
| F | `ui/actions_page.tscn` | `actions` and `action_result` |
| F | `ui/stance_page.tscn` | The five Stances |
| G | `ui/income_page.tscn` | What Income brought |
| G | `ui/rivals_page.tscn` | What the rivals visibly did |
| G | `ui/ending_page.tscn` | The ending |

Scripts without a scene, and other files:

| Order | File | Purpose |
|---|---|---|
| A | `scripts/ui/session.gd` | The one link to the rules: new game, commands, the picture |
| A | `scripts/ui/pages.gd` | Which pages follow a command (4.1). Needs no scene |
| A | `scripts/ui/library.gd` | Finds display names and texts by id, tokens replaced, through the loaders of the rules. `agenda_rival_text(agenda)` gives an Agenda's `rival_text`, for the rival's card |
| A | `scripts/ui/words.gd` | Amounts, effects and reasons in words (3.2, 3.3), and every written chance, by `Dice.percent_text` (12.1). Needs no scene |
| A | `scripts/ui/log_lines.gd` | One log entry to one line (8). Needs no scene |
| A | `scripts/ui/order_style.gd` | Colours of the Orders, and their letters for when an emblem is missing (3.1) |
| A | `scripts/ui/ending_data.gd`, `assets/data/endings.json` | The ending texts and their checks (9) |
| A | `assets/ui/theme.tres`, `project.godot` | Font sizes, the heading font and colours; window, scaling, and the theme as `gui/theme/custom` |
| A | `tests/run_tests.gd` | Lets a test wait for a frame (12.5) |
| Stage 1.5 | `scripts/ui/art.gd` | Finds a picture by folder and id, or says there is none |
| Stage 1.5 | `scripts/ui/number_icon.gd` | Puts an icon before a word |
| Stage 1.5 | `scripts/ui/story_picture.gd` | The picture across the top of a page |
| Stage 1.5 | `scripts/ui/backdrop.gd` | The picture behind a page, and the veil over it |
| Stage 1.5 | `tests/art_fixtures.gd` | Small pictures for tests, made in memory |

**Order of work.** A comes first, after the rules and the data. B, C, D, E and G can then be built side by side, since they share no file. F comes after D and E, because its page uses `roll_panel`, `result_panel`, `approach_list` and `vote_table`. Last is an order that runs the checks of the whole game (C5, C6, G3 to G5, J1 to J4). A removes nothing of the placeholder except that `scenes/main.tscn` gets new contents; `scripts/main.gd` and `Counter` go with their own order (`hub/roadmap.md`, item 5).

Each order writes its tests in files of its own, `tests/test_ui_<scene>.gd`.

### 12.3 The picture

| Key | Contents | From |
|---|---|---|
| `page`, `page_season`, `page_entries` | the page being shown, its season, and the log entries it tells of | `pages.gd` |
| `ends_next` | true if `ending` is the next page | `pages.gd` |
| `setup` | the origin's step, the origins or scene to show, the Orders, the default name | `wizard-and-origins.md` O1, D2 |
| `view` | `view()`, with the public log | `season-and-stances.md` L2 |
| `arenas` | the twelve reports | `arenas-and-influence.md` R10 |
| `meeting`, `tribunal` | `meeting()`, `tribunal()` | `council-and-motions.md` C10; `scrutiny-and-tribunals.md` V2 |
| `event`, `table` | the event that waits; the opportunities with seasons left; for each its place, the rival concerned, and an entry for each approach | `challenges.md` |
| `delegate`, `stances` | an entry for each option | 12.4 |
| `actions` | the list of actions | `season-and-stances.md` A2 |

A part that does not apply now is an empty dictionary or list.

**Commands** the pages may send: `choose_origin(name, origin)`, `choose(choice)`, `continue_origin()`, `choose_order(order)`, `choose_agenda(id)`, `bring_censure(rival)`, `sway(rival, side)`, `vote(side)`, `call_vote()`, `answer_event(choice, boosts)`, `decline_event()`, `delegate(what)`, `skip_delegate()`, `act(id, choice, boosts)`, `end_actions()`, `choose_stance(stance, gift)`. The session passes each to the rules under whatever name they give it. Two go to the main scene and not to the rules: `next_page()` and `start_over()`.

### 12.4 What the screen needs from the rules

Most of it is in the specs named in 12.3. These needs are not stated there, or only in part. The order that builds the rules should supply them, so that the screen does not work them out:

| | Needed | Used for |
|---|---|---|
| N1 | In `view()`, of the wizard: name, people, Order, the four traits, the five Backgrounds, busy Apprenti | 7.1 |
| N2 | For each trait, the modifiers in force now as `{source, amount}`: Order, Stance, arena | 7.1 |
| N3 | For a Magery roll, Scrutiny before and after a Backlash, within its limits and with Scrutiny in the price counted first | 6.9 |
| N4 | For step 4, an entry for `aether` and one for `resources`, in the form of `season-and-stances.md` A2 | 6.6 |
| N5 | For each challenge that waits or is on the table: title by id, place, rival concerned, seasons left, and for each approach an entry in the form of A2 with the whole price and, if it cannot be paid, what is missing | 6.5 |
| N6 | For Further your Agenda without a foundation, `have` and `need` as in `agendas.md` G10 | 3.3 |
| N7 | The public log entries added by the last command, or the number of entries before it | 4.1 |
| N8 | One call that runs every data loader and gives all their messages | 5.1 |

Numbers that are the same in every game, such as what each Stance gives or an Agenda's foundation, are read from `balance.gd`.

### 12.5 Headless tests of the screen

The runner calls tests from `_initialize`. At that moment a scene added to the root is not yet in the tree and its `_ready` has not run. So order A changes `tests/run_tests.gd` in two ways: it waits for one `process_frame` before the first test, and it calls each test with `await`. A test that returns at once works as before. Both were tried with Godot 4.7.2.

- A test of one page adds its scene to the root, calls `present` with a hand-made picture, waits a frame, and reads texts and buttons.
- A test of the whole screen gives the session a game that is already in the wanted state. The session has a function for this, used only by tests: `use_game(game)`.
- The root window is 64 by 64 in a headless run until the test sets its size. A click is two mouse button events pushed into the root window at the button's place, with the window's final transform applied.

| | By | Do | Expect |
|---|---|---|---|
| M1 | H | Search `scripts/ui/` except `session.gd` for names of classes in `scripts/sim/`, other than the one with the balance numbers, in `library.gd` the loaders, and in `words.gd` `Dice` where it calls `Dice.percent_text`, and for `RandomNumberGenerator` | None found |
| M2 | H | Search `scripts/sim/` for `scripts/ui` and `scenes/` | None found |
| M3 | H | Load every scene in 12.2 alone and call `present` with a picture for its page, twice | No error, and the same texts both times |
| M4 | H | Compare the files under `scenes/` with the table, once all orders are done | The same |
| M5 | H | Read every page, panel and card in each state of C5 without clicking | The rules' state and the generator's are unchanged |

## 13. Cover

**The screen, in `hub/gdd.md`:**

| Bullet | Here |
|---|---|
| Centre: the table with a seat for each Order; gives way to the event or action, with each approach's chance and price | 2.2, 6.1, 6.3 to 6.9 |
| Left: traits, Backgrounds, Stance, Scrutiny, Agenda | 7.1 |
| Right: the arenas, everyone's Influence, what changed last season | 7.2 |
| Bottom: a log of what happened and why | 8 |
| Each Order has its colour | 3.1; its emblem, `art-on-screen.md` 2 |

**The season, in `hub/decisions.md`:** the seven steps are in 4.2, with their pages in 6.2 to 6.8.

| From `hub/roadmap.md` or `hub/decisions.md` | Here |
|---|---|
| The chance shown with its parts before the player commits; an opposed roll shows the other side's dice | 6.9; E11, E13 |
| An action that cannot be used is shown with the reason | 3.3; B5, B6, E10 |
| Every rival's Influence in every arena can be seen | 7.2; F3 |
| A rival's Agenda is never shown before it is found out or finished | 7.3; F4 to F6, G5, H5 |
| Name a wizard, play an origin, play eight seasons, read why each number changed | 4, 5, 6, 8; C5, G4, J5 |
| Every letter shows, Æ and æ included | 11; K1, and HF3 of `art-on-screen.md` for headings |
| What became of the wizard and each rival, Agendas revealed, start over | 9, 10; H3, J1, J2 |
| No text says what gods or magic are; nobody from the timeline | 9.2; H7, H9 |
| Four endings, each telling what became of the three rivals | 9; H3, H4 |
| Rules and interface are separate; randomness is injected | 12.1, 10; M1, M2 |
| One place for every name | 3.2, 12.2 |

`hub/gdd.md` says the council table "gives way". It does so by shrinking to a strip, because `rivals.md` has each rival's Regard always in sight.

## Open questions

Each has a default, used above. None stops the work.

1. **Window and smallest size.** Default: 1280 by 720, and 1024 by 576 with everything drawn smaller.
2. **Is the table ever gone?** Default: no. It is a strip of seats while something else is decided.
3. **Is Income a page of its own?** Default: yes, one click. It could be joined to `rivals` if two reading pages in a row feel slow.
4. **Is there a second question before a commitment?** Default: no. The button has the chance or the count on it. Only leaving a game asks.
5. **Are dice animated?** Default: no, they appear at once.
6. **Does a rival's card list what they were seen to do?** Default: yes, as a plain list. It is all in the log already, and working it out is the point of the game.
7. **Does the card say that a plan takes 5 steps?** Default: yes. `rivals.md` calls it a rule and not a secret.
8. **Is the secret log shown at the end?** Default: no. The ending says what each rival wanted and how far they got.
9. **Does the ending say who got the Agenda the player turned down?** Default: yes.
10. **The exact colours.** The owner named the colours and not their shades. Default: those in 3.1, chosen so that they can be read. Black is a black plate with a light edge.
11. **Two letters for each Order.** Settled: a badge shows the Order's emblem (`hub/decisions.md`, `art-on-screen.md` 2). `In`, `Ve`, `Ar`, `Vx`, `Ae`, `Ru` are shown only when the emblem's file is missing.
12. **The singular of Allies and Resources.** `names.json` has only the plural. Default: `Ally` and `Resource` are in `words.gd`.
13. **Leaving a game halfway.** Default: Start over is always there and asks first. Nothing is saved, since saving is for Stage 2.
14. **The ending texts** are new, and the owner may rewrite any of them. The carriage without handles hints at the Council's prison in the setting notes, and says no more than that.
15. **Should the ending differ with how the rivals feel about the player?** Default: no. One text for finished and one for unfinished is enough for Stage 1.

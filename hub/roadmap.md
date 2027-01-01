# Roadmap

The planner works on the earliest stage that is not finished, and only that one.
A stage is finished when every acceptance line is covered by a merged order in
`hub/ledger/`. The owner opens each stage by writing it here.

## Stage 1: Eight seasons (finished 2027-01-01)

**Goal:** Play one human wizard from origin story to the end of eight seasons on
the Council, against three rivals with secret Agendas. This proves that the
story half and the political half belong in one game, and that working out what
a rival wants is fun, before more peoples, Orders and Agendas are written. One
run should take about 30 to 40 minutes.

Order of work:

1. Specs first: dice and boosts; the wizard and origins; the season and Stances; arenas and Influence; the Council and motions; rivals; Agendas; Scrutiny, Backlash and tribunals; challenges and their data format; the play screen.
2. The rules, with no interface, covered by headless tests.
3. The data: challenges from `hub/reference/challenges.json`, origins from `hub/reference/stage-1-origins.md`, motions and rivals from `hub/decisions.md`.
4. The interface that shows them.
5. Remove the placeholder `Counter` script, its test and the placeholder scene.

All rules and numbers are in `hub/decisions.md`.

Acceptance (each line is something a test or a person can check):

- With a fixed seed and the same choices, two runs end in the same state.
- An origin plays through its three scenes, each choice raises the trait it names, and the last scene ends in one of the three Orders open to the player.
- Magery is always the rounded average of the other three traits, before bonuses.
- The chance shown for a roll is the exact chance, matches the dice actually rolled over 10,000 seeded rolls to within two points, and is shown with its parts before the player commits.
- An opposed roll shows how many dice the other side has before the player commits.
- Each season runs in the order written in `hub/decisions.md`.
- Each Stance gives the actions, Influence, Æther and dice written for it, and uninvested Influence is lost at the end of the season.
- Every action changes the state as written, and one that cannot be used is shown as unavailable with the reason.
- Backgrounds, Prestige, Scrutiny, Regard and Influence never leave their limits.
- The two Agendas offered are always one Scholarly and one Actuative, and the three not chosen are held by the three rivals, one each.
- A rival invests only in arenas its Agenda uses, and the player can see every rival's Influence in every arena.
- A rival's Agenda is never shown or logged before it is found out or finished.
- The Agenda can be advanced once a season at most, and only after its foundation is laid.
- Votes are counted as written, including the two Orders without a rival, and a tie fails.
- Scrutiny of 5 or more turns the next Council into a tribunal, and the player has no vote there.
- Each challenge appears at most once per game, and every approach of every challenge can be resolved in a headless test, both ways.
- The rules contain no challenge text, origin text or rival names: adding a challenge means adding only data.
- All four Agendas can be completed, and every ending reached, in a headless test.
- A headless test plays 500 full games for each Agenda with a simple sensible player and with a random one, without an error, and prints how often each succeeds.
- The game launches to a screen where the owner can name a wizard, play an origin, play all eight seasons, and read in the log why each number changed.
- Every letter used shows correctly in the game's font, including Æ and æ.
- When the game ends, the owner sees what became of the wizard and of each rival, with their Agendas revealed, and can start over.
- Every name shown is spelled as in `hub/decisions.md`: no text in the game has Saurokin, Seral, Gao Atua or Wren Tallis, and the arena `kem` is shown as the Kemish Lowlands.
- No text in the game says outright what the gods or magic really are, and nobody named in Garrett's timeline appears.

Out of scope for this stage: peoples other than human, the other eight Agendas,
spells and items, bargaining with rivals, named Apprenti, the regions and
Affiliations not listed in `hub/decisions.md`, saving, sound, and final art.

## Stage 1.5: First look (current)

**Goal:** Make the finished rules look like a game and not a form, before
anything is added to them. Almost no pictures exist yet, and the owner cannot
make more for now. So this stage uses what is in the repository, and builds the
places where pictures go, so that each one appears by itself when its file
arrives. The game must look finished without any of them.

What exists: six Order emblems in `assets/art/orders/`, ten number icons in
`assets/art/icons/`, and a heading font in `assets/fonts/im_fell_english.ttf`.
File names, sizes, colours and rules are in `hub/reference/assets.md`.

Order of work:

1. Specs first: a new spec for art on the screen, and the lines of `hub/specs/play-screen.md` that it changes.
2. The heading font and the emblems.
3. The number icons.
4. The places for pictures: title, story pages, rivals.
5. A last pass over every page for spacing, alignment and text that is cut.

Acceptance (each line is something a test or a person can check):

- Titles and headings use the heading font. Body text, numbers and the log keep the font they have.
- The title page says "Council of Magi" in the heading font, large, as the first thing seen.
- Every Order badge shows its emblem in the badge's own ink colour, and the emblem can be told apart at the smallest size used. Wherever a badge stands without its Order's name, hovering over it or giving it the focus says the name.
- Æther, Allies, Apprenti, Prestige, Resources, Influence, Scrutiny, actions left, Regard and Evidence each show their icon beside their word, never instead of it.
- A story page (origin scene, challenge, ending) shows its picture across the top when the file is there. When it is not, the page is laid out as if there were no such place: no gap, no frame, no message.
- A rival's card and seat show the portrait when the file is there, and today's layout when it is not.
- The title page and the council page show a full background when the file is there. Text over it is as readable as without it.
- Adding a picture means adding only its file, under the name in `hub/reference/assets.md`, as PNG or WebP. No list and no script changes.
- Headless tests cover both cases, file there and file missing, for every place, with small pictures made by the test itself. No placeholder picture is committed.
- With and without pictures, nothing overlaps or is cut, and the way forward is in sight on every page without scrolling, at every window size the play screen spec names.
- No rule, number or game text changes, and all tests of Stage 1 still pass.
- Every file in `assets/art/` and `assets/fonts/` has a line in `assets/CREDITS.md`.

Out of scope for this stage: drawing or generating pictures, sound and volume
controls, animation, the other icons and crests in `hub/reference/assets.md`,
new rules, and saving.

## Later stages

- Sound (effects, music and volume controls), when there are sound files. It can come between any two stages
- Stage 2: Bargains (trading votes, favours and secrets with rivals; save and load)
- Stage 3: Other peoples (Verath, Suaruken, Ashmedai, Mechanoman, and their origins)
- Stage 4: The rest of the map (all regions and Affiliations, more challenges)
- Stage 5: Twelve Agendas (the remaining eight, with rivals able to share one)
- Stage 6: Spells and things (named magic, unique items, the Æther Transfuser)
- Stage 7: The Order is yours (Apprenti with names, a longer game, playing on after an Agenda)

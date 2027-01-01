# Roadmap

The planner works on the earliest stage that is not finished, and only that one.
A stage is finished when every acceptance line is covered by a merged order in
`hub/ledger/`. The owner opens each stage by writing it here.

## Stage 1: Eight seasons (current)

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
6. Change the names the owner settled on 2027-01-01, listed in `hub/decisions.md` under "Setting and names", in the data, the specs and the tests. Only what is shown changes. Every id stays as it is (`kem`, `seral`, `gao_atua`, `saurokin`). The Backlash text changes with them.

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

## Later stages

- Stage 2: Bargains (trading votes, favours and secrets with rivals; save and load)
- Stage 3: Other peoples (Verath, Suaruken, Ashmedai, Mechanoman, and their origins)
- Stage 4: The rest of the map (all regions and Affiliations, more challenges)
- Stage 5: Twelve Agendas (the remaining eight, with rivals able to share one)
- Stage 6: Spells and things (named magic, unique items, the Æther Transfuser)
- Stage 7: The Order is yours (Apprenti with names, a longer game, playing on after an Agenda)

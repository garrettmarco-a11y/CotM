# Art on the screen

The heading font, the emblems, the number icons, and the places where pictures
go: what each looks like, how big it is, and what the screen does when a file is
missing. It covers all of Stage 1.5 in `hub/roadmap.md`. The authority is
`hub/decisions.md`, which wins over this file.

| For | See |
|---|---|
| The pages, their texts and parts, sizes of the frame, colours | `play-screen.md`. Where the two speak of the same thing, they agree |
| File names, folders, formats, colours of a picture | `hub/reference/assets.md` |
| Who made each file | `assets/CREDITS.md` |

Nothing here changes a rule, a number of the game, or a text. Sizes are in the units of `play-screen.md` 2.1. Names with a slash, such as `Parts/Body/Lines`, are nodes of the scenes as they are now.

**Who checks.** As in `play-screen.md`: **H** is a headless test in `tests/`, **P** is a person. The ids here have two letters, so that they are never those of `play-screen.md`. "The five sizes" are the window sizes of its check A1. "The longest content" is that of its 9.4.

**Measured.** The widths and heights were measured with Godot 4.8 on a trial copy of the game with everything below built in, once with no pictures and once with one in every place.

**One rule for all of it: a missing file is an ordinary case.** The screen is then laid out as if there were no such place. There is no gap, no frame, no message to the player and no error in the output.

## 1. The heading font

The font is `assets/fonts/im_fell_english.ttf`. `assets/ui/theme.tres` gives it to three variations of `Label`, and to nothing else:

| Variation | Size | One line is | |
|---|---|---|---|
| `GameTitleLabel` | 72 | 93 high | new |
| `TitleLabel` | 28 | 37 high | there now, in the body font |
| `HeadingLabel` | 20 | 27 high | new |

Every title and heading, by page or part:

| Page or part | Label | Size |
|---|---|---|
| `title` | "Council of Magi" | 72 |
| `fault`, `origin`, `scene`, `order`, `agenda`, `income`, `event`, `event_result`, `opportunity`, `delegate`, `stance`, `rivals`, `ending` | the page's title | 28 |
| `council_result` | `The motion passes`, `The motion fails` | 28 |
| `tribunal_result` | the outcome, such as `2 to 1, you are expelled` | 28 |
| A rival's card | the rival's name | 28 |
| `origin` | the name of each origin, on its card | 20 |
| `agenda` | the title of each Agenda, on its card | 20 |
| The table of six seats, on `council`, `tribunal`, their results and the Grand Councilor vote | the question in the middle: the motion's title, or "Shall <name> be expelled?" | 20 |
| The roll panel | its title, such as `Win over the officers`. Not the chance beside it | 20 |
| The result panel | its title | 20 |
| `ending` | the name of each rival | 20 |

- **Everything else keeps the font it has:** body text, buttons, the whole log with its season headings, the top bar, the wizard panel, the arenas panel, the seats, the name field, every number beside a word, and small lead-ins such as `What you know`.
- `actions`, `council` and `tribunal` have no page title, and get none.
- **"Council of Magi"** is the first thing in the middle column of `title` and by far the largest thing on the page. It is 489 wide and 93 high, in a page of 1280 by 684.
- **A number inside a heading** is drawn in the heading font with the words around it: "How season 2 ended", "Season 3 begins". One line never mixes two fonts on purpose.
- **A letter the player types** can reach a heading only in "Shall <name> be expelled?". If the heading font lacks it, the engine draws that letter from another font. The import setting `allow_system_fallback` is already on and stays on. This is the rule of `play-screen.md` 11 for the body font.
- A heading too long for its line wraps, as now.

| | By | Do | Expect |
|---|---|---|---|
| HF1 | H | Go through the table above with a picture for each page and part, and ask each label for its font and size | The heading font, and the size given |
| HF2 | H | On every page with the longest content, with a card open and with the log made larger, collect every other `Label`, `Button`, `LineEdit` and `RichTextLabel` | None has the heading font. Each has the font it would have without a theme |
| HF3 | H | Do K1 of `play-screen.md` with the font of each of the three variations | It has every character. A failure names the character and the file |
| HF4 | H | Do HF3 on a text with `★` added | It fails and names it |
| HF5 | H | At `title`, at the five sizes | "Council of Magi" is inside the page on one line, has the largest size on the page, and no text is above it |
| HF6 | H | Give the table of six seats a tribunal with the player's name `Ж Ada` | The text is unchanged, and the font's `.import` file has `allow_system_fallback=true` |
| HF7 | P | Start the game. Look at the title for a second and look away. Then play the first season | "Council of Magi" is what was seen first. Every title is in the old book letter, and no button, number beside a word, or log line is |

## 2. Emblems

### 2.1 The badge

A badge keeps its plate, edge and colours (`play-screen.md` 3.1). In place of the two letters it shows the emblem of the Order: `assets/art/orders/<order>.svg`, one of `indago`, `verum`, `ars`, `vendex`, `aedilis`, `rutilis`. The drawings are white, and are tinted with the badge's **ink** from 3.1.

- **The file is missing:** the two letters are shown, as before.
- **The letters' label stays in the badge** when there is an emblem, with its text, but fully transparent (`self_modulate.a = 0`, not hidden). So a badge is as high with an emblem as with letters, and tests that read the letters go on working. They prove which Order is meant. EM1 and EM2 prove what is seen.
- **A plate with the whole name** of an Order, as in the wizard panel, has the name and no emblem. It needs nothing more.
- Space at the left and right inside the plate: 2 beside an emblem or letters, 5 beside a whole name.
- The size is a setting of the badge, `emblem_size`, 16 unless the place says otherwise:

| Place | Emblem | The Order's name |
|---|---|---|
| Seats in the strip | 16 | not there: 2.2 |
| Heading of the arenas panel | 16 | not there: 2.2 |
| An Order's row in the arenas panel | 16 | beside it |
| The sides of a tribunal that is due, in the wizard panel and on `stance` | 16 | not there: 2.2 |
| The table of six seats, all five uses | 20 | not there: 2.2 |
| Each rival on `ending` | 20 | not there: 2.2 |
| Head of a rival's card | 28 | not there: 2.2 |
| The three cards on `order` | 32 | beside it. The space kept for the badge grows from 34 to 36 |

No emblem is ever smaller than 16. At 16 by 16 the two most alike, `aedilis` and `rutilis`, differ by 0.19 in a mean over all points, where 0 is the same picture and 1 its opposite.

### 2.2 Saying the name

Wherever a badge stands without its Order's name, **hovering over it or giving it the focus** shows a small tag with the whole name.

- **The tag** is a panel with the name in body text, 16 high. It appears 4 under the badge with its left edge on the badge's. If there is no room below, it is 4 above. It is moved sideways as far as needed to lie inside the window. It lies over everything else, takes no mouse clicks, and moves nothing.
- It appears at once, and goes when the mouse and the focus have both left, or when the page changes. Only the badges that are hovered over or have the focus show a tag, so there are never more than two.

| Place | What takes the hover and the focus |
|---|---|
| A rival's seat in the strip | the seat's button. The whole seat counts, and Enter still opens the card |
| The other three seats in the strip | the badge itself |
| The table of six seats | each badge itself |
| Heading of the arenas panel, four badges | each badge itself |
| A tribunal's sides, in the wizard panel and on `stance` | each badge itself |
| Head of a rival's card | the badge itself |
| Each rival on `ending` | the badge itself |

- **A badge that takes the focus itself** can be reached with Tab. It has the theme's focus frame, drawn 3 outside the plate. Enter and Space do nothing there. It is not a button, so A4 of `play-screen.md` is as before: every enabled button in sight gets the focus once, now with these badges in between.
- **A page or a card never opens with the focus on a badge.** `main.gd` chooses the first control to have the focus and passes badges over.
- On `stance`, a badge in the warning that gets the focus brings the top of the page into sight.
- **Nothing depends on a hover** (`play-screen.md` 2.2): the focus says the same as the mouse, and during the seasons the arenas panel always shows each emblem with its Order's full name.

### 2.3 Checks

"Without files" means with an empty stand-in folder (4.3).

| | By | Do | Expect |
|---|---|---|---|
| EM1 | H | For each Order and each place in 2.1, with the real files | The badge has that Order's emblem in sight, tinted with the ink of 3.1, of the size given, and its letters have alpha 0 |
| EM2 | H | EM1 without files | No emblem. The two letters in sight in the ink |
| EM3 | H | Draw the six emblems at 16 by 16 and compare the alpha of every pair, point by point | The mean difference of each pair is at least 0.15 |
| EM4 | H | At each place in 2.2 with the real files: move the mouse over what takes the hover, then away. Then the same with the focus. Do both again without files | The tag with the Order's full name from `names.json` is there, and then gone, every time |
| EM5 | H | At the five sizes, on a page with the strip, on `council`, on `ending`, and with a card open: give each badge of 2.2 the focus in turn | Each tag is inside the window. No other control has moved |
| EM6 | H | Open every page and a rival's card | The focus is not on a badge |
| EM7 | H | Show a tag, then go to the next page | No tag is in sight |
| EM8 | H | Give a wizard's Order plate and a card's Order plate each Order | The whole name, and no emblem |
| EM9 | P | At 1024 by 576, look at the seats and the heading of the arenas panel in colour and in a grayscale picture | The six emblems can be told apart |
| EM10 | P | With the keyboard only, go to `council` and find out which Order is in each of the six seats | Possible, and it is always clear what has the focus |

## 3. Number icons

The ten files are `assets/art/icons/<id>.svg`. Each icon is **16 by 16**, stands left of its word with 4 between, is centred on the height of the line, and has **the colour of its word**.

| Place | Icons | Colour |
|---|---|---|
| Top bar | `actions` (Actions left), `influence`, `scrutiny` | `#ECE8DE` |
| Wizard panel, Backgrounds | `aether`, `allies`, `apprenti`, `prestige`, `resources` | `#ECE8DE` |
| Wizard panel, Scrutiny | `scrutiny` | `#ECE8DE` |
| A rival's seat in the strip, before `Regard` | `regard`. Only while that seat shows no face (6.2) | `#ECE8DE` |
| A rival's card, its table of numbers | `regard`, `evidence`, `influence` | `#A9ABB2`, as the words there |

- **Nowhere else:** not in sentences, prices, effects, buttons, the log, the Agenda part, or the warning. The icon never replaces the word.
- **The file is missing:** the word begins where the icon would have begun.
- The icon is a child of the word's label, which makes room for it with its left margin. So every label keeps its place in the scene and its text. The icon's node is made once, when the part is ready, and hidden if there is no file. So the number of nodes does not change during play (J4 of `play-screen.md`).
- The icon takes no mouse clicks.
- `apprenti` is not dimmed when some are busy. The words say it.

### 3.1 The widths

**Top bar,** at its longest, in one line:

| Part | Width |
|---|---|
| Season and steps: 102 and 518 | 620 |
| `Actions left 4`: 101 and 20 for the icon | 121 |
| `Influence 10`: 95 and 20 | 115 |
| `Scrutiny 6 of 6`: 110 and 20 | 130 |
| Four gaps of 20 between these five | 80 |
| Gap 20 and Start over 97 | 117 |
| Margins, 8 and 8 | 16 |
| **Together** | **1199 of 1280** |

**Wizard panel.** Its inside is 254 wide. The Backgrounds are in two columns. The right one is as wide as `Prestige 10` with its icon, 95. The gap goes from 12 to **6**, which leaves 153 for the left one. `Resources 10` with its icon needs 109. Only `Apprenti 10, 10 busy` can need more, so that label may wrap. To make up for that line, the gap between the panel's parts goes from 6 to **5**.

**The strip of seats,** 660 wide, with no faces and each word at its widest. The space at a seat's sides goes from 4 to **3**, the gap between seats from 3 to **2**, and the gap before `×2` from 8 to **4**:

| Seat | Width |
|---|---|
| A rival: 3, icon and gap 20, `Regard -3` 73, 4, `×2` 19, 3 | 122 each, 366 |
| Indago, `No leader`: 3, badge 20, 4, 76, 3 | 106 |
| Aedilis, `No leader`: 3, badge 24, 4, 76, 3 | 110 |
| Ars, the player's, `You`: 3, badge 22, 4, 30, 3 | 62 |
| Five gaps of 2 | 10 |
| **Together** | **654 of 660** |

The first line of a rival's seat is never the wider one: for Hesh-Karu it is 3 + 23 + 4 + 81 + 3 = 114. With the player in Indago or Aedilis the three other seats are together 278 as well.

### 3.2 Checks

| | By | Do | Expect |
|---|---|---|---|
| NI1 | H | At each place in the table of 3, with the real files | The icon is in sight beside its word, 16 by 16, in the word's colour. The word is there, unchanged |
| NI2 | H | NI1 without files | No icon. The word begins at the label's left edge, and the label is 20 narrower |
| NI3 | H | Top bar and strip with their widest content, for each of the player's three Orders, at 1280 by 720, with and without files | The top bar is one line and at most 1280 wide. The strip is at most 660 wide and 52 high |
| NI4 | H | Wizard panel with every Background at 10, 10 busy Apprenti, a lasting gain and a name of 24 `W` | Nothing is wider than 254. Without a warning and with the default name the panel does not scroll |
| NI5 | H | Look for the ten icons on every other page and part | None |
| NI6 | P | Look at the top bar, the wizard panel, a seat and a card at 1024 by 576 | Every icon is sharp enough to know again, level with its word, and quieter than the number |

## 4. Finding a picture

### 4.1 The one way

`scripts/ui/art.gd`, class `Art`, is the only script that opens a file in `assets/art/`. It knows no list of pictures.

- **`Art.find(folder, id)`** returns the picture `assets/art/<folder>/<id>`, or `null`.
- It tries the endings `svg`, `png`, `webp`, in this order, and returns the first picture it can use. **If there is a PNG and a WebP, the PNG wins.**
- It asks `ResourceLoader.exists(path)` and then loads the path as a `Texture2D`. It never uses `FileAccess`. In an exported game only the imported file exists: there `FileAccess.file_exists` says no, and `ResourceLoader.exists` says yes.
- **There, but unreadable,** or not a picture: the same as missing. It goes on to the next ending, and then returns `null`. The engine may write an error of its own to the output in this case. The player sees nothing.
- It is asked each time a page or part is shown. Godot keeps what is loaded, so nothing has to be stored.
- **`Art.rival(id, band)`** and **`Art.face(portrait)`** are in 6.

### 4.2 Adding a picture

Put the file in its folder under its name from `hub/reference/assets.md`, let Godot import it (opening the project does that), and give it a line in `assets/CREDITS.md`. Nothing else changes: no list, no scene, no script. Godot writes an `.import` file beside it, which goes into the repository with it, like those of the emblems.

### 4.3 Pictures in tests

`Art.root` is a static variable with the value `res://assets/art`. `tests/art_fixtures.gd` uses it:

- `begin()` sets `Art.root` to `res://tests/no_art`, a folder that does not exist. Now every file is missing.
- `add(folder, id, ending, size, colour)` makes a small picture in memory with `Image.create`, turns it into an `ImageTexture`, and gives it the path it would have had with `take_over_path`. `ResourceLoader` then finds it like a file. Nothing is written and nothing is imported. The helper holds on to the picture, since a path is free again once nobody holds it.
- `add_broken(folder, id, ending)` does this with an empty `Resource`, which is not a picture.
- `end()` lets the pictures go and sets `Art.root` back. Every test that calls `begin()` calls `end()` before it returns, also when it fails.

So a test says itself which files are there, and gives the same result after real pictures have arrived. Tests of emblems and icons "with the real files" do not call `begin()`.

### 4.4 Checks

| | By | Do | Expect |
|---|---|---|---|
| PF1 | H | Ask for a stand-in as `svg`, as `png` and as `webp`, each alone | That picture |
| PF2 | H | Ask with a PNG and a WebP of different colours there | The PNG |
| PF3 | H | Ask for a name that is not there, and for an empty name | `null`, and no error |
| PF4 | H | Ask with something at the PNG's path that is not a picture; then with a WebP as well | `null`; then the WebP |
| PF5 | H | `begin()`, `add`, `end()`, `begin()`, and ask again | `null`. After the last `end()` the real `orders/ars` is found |
| PF6 | H | Ask for each of the six emblems and ten icons by its id | All found |
| PF7 | H | Search `scripts/` except `art.gd`, and `scenes/`, for `assets/art`, `.png`, `.webp` and `.svg`. Search `tests/` for picture files | None found |
| PF8 | P | Put any picture at `assets/art/origins/urchin_city.webp`, open the project, and play the Urchin. Then export the game with that picture in it and do the same. Delete the picture and its `.import` file | It is there both times, with no other change. After that the page is as before |

## 5. Story pictures

### 5.1 Which page has which

| Page | File | If it is missing |
|---|---|---|
| `scene`, with its closing text too | `origins/<scene id>`: `urchin_city`, `urchin_alley`, `devotee_gate`, `devotee_infirmary`, `citadel_years` | no picture |
| `event`, `event_result`, `opportunity` | `challenges/<challenge id>`, one of the twelve ids in `challenges.json` | no picture |
| `ending` | `endings/<ending id>`: `agenda_completed`, `time_up_seated`, `time_up_rival`, `expelled` | no picture |

**`event_result`** keeps the picture of its event, so that the page does not jump. **`opportunity`** has one, since it is the first sight of that challenge. **A challenge opened on `actions`** has none, and neither has `action_result`. The column there is 396 wide, the picture was seen when the opportunity came, and the roll panel needs the room.

### 5.2 Size and place

- The picture is as wide as the inside of the page and **215 high**. On the smallest layout that is **644 by 215**, a shape of 3 to 1, like a file of 1320 by 440. With a scroll bar beside it, it is 636 wide.
- **Another shape, or a wider window:** the picture fills its place and keeps its proportions. What is too much is cut off equally on both sides, or above and below. It is never stretched. At 2560 by 1080 the place is 1070 by 215, and about 60% of the height of a 3 to 1 picture is seen.
- It is the first thing on the page, above the title, with nothing drawn over it.
- **On `scene`** picture and title stay in place, and the text between title and choices scrolls if it has to.
- **On the other four** the picture and the title are the first two things in the scrolling body, `Parts/Body/Lines`, so that they move up with the text. Only the foot stays. Otherwise an open roll panel could not be seen whole. The title moves there from `Parts/Title` whether or not there is a picture, so that there is one layout.
- Each page opens with its body at the top.

### 5.3 The heights

`scene` is 684 high. With the longest foot, three choices:

| Part | Height |
|---|---|
| Margins 8 and 8 | 16 |
| Picture | 215 |
| Title, one line | 37 |
| Text | 265 |
| Foot: three choices of 33 and two gaps of 8 | 115 |
| Three gaps of 12 | 36 |
| **Together** | **684** |

The longest text with choices is that of `devotee_infirmary`, 161 of the 265. The longest closing text is 207, with a foot of 33 and so 347 to stand in. Nothing scrolls. The foot ends at 36 + 684 - 8 = 712 of 720.

The other four are 492 high: margins 16, body **435**, gap 8, foot 33. The foot ends at 36 + 52 + 492 - 8 = 572, where the log begins at 580. The bodies with a picture, of which 435 is in sight at once:

| Body | Height |
|---|---|
| `master_and_apprentice`: picture 215, title 37, text 102, approaches 206, three gaps of 8 | 584 |
| The longest event, `reality_snaps_back` | 687 |
| The longest opportunity | 721 |
| The longest ending | 963 |

These scroll inside the body, as `play-screen.md` 2.2 allows, and the way forward stays in sight.

### 5.4 Checks

"Picture" is a stand-in of 1320 by 440, unless another size is named.

| | By | Do | Expect |
|---|---|---|---|
| SP1 | H | `scene` for each of the five ids, before and after the choice, with a picture | It is in sight, across the page above the title, 215 high |
| SP2 | H | SP1 without files | No picture in sight. The title is at the top margin. Every control has the place and size it has on a page where the picture's node was taken out |
| SP3 | H | `event` for each of the twelve ids, with a picture, then without | As SP1 and SP2 |
| SP4 | H | `event_result`, with a picture, then without | As SP1 and SP2, with the picture of the same challenge |
| SP5 | H | `opportunity` for each of the twelve ids, with a picture, then without | As SP1 and SP2 |
| SP6 | H | `ending` for each of the four ids, with a picture, then without | As SP1 and SP2 |
| SP7 | H | The pages of SP1 to SP6 with the longest content, at the five sizes, with and without | Every control in the foot is inside the page and the window. Nothing in the body is wider than it |
| SP8 | H | A picture of 400 by 400, one of 2000 by 200, and one of 1320 by 440 in the window of 2560 by 1080 | The place keeps its height, and the picture covers it without being stretched |
| SP9 | H | On an event with a picture, open each approach that has a roll, and bring its roll panel into sight | The panel is seen whole above the foot, if it is at most 435 high |
| SP10 | H | `actions` with a challenge from the table open, and `action_result`, with a picture for that challenge | No picture on the page |
| SP11 | H | Present a page with a picture, then the same page with an id that has none | The picture is gone, and the page is as in SP2 |
| SP12 | P | With a picture in each place, play an origin, an event and an ending at 1280 by 720 | The picture is seen first and the title under it. Reading on by wheel or keys feels natural |

## 6. Rivals

### 6.1 Which file

`assets/art/rivals/<rival>_<band>`, for `verum`, `vendex` and `rutilis`. The band is `low`, `middling` or `high`. `view()` already gives it for each rival, and the screen does not work it out.

`Art.rival(id, band)` returns the picture for the present band. If there is none, it returns `<rival>_middling`. If that is missing too, there is none. Card and seat always use the same file.

### 6.2 The face in a seat

**The cut.** `Art.face(portrait)` cuts a square. Its side is half the picture's width, or the picture's height if that is less. It is centred from left to right and begins one twentieth of the height from the top, or higher if it would not fit. For the 640 by 800 of `assets.md` it is the square of **320 by 320 at 160 from the left and 40 from the top**. The face must lie inside it.

**The size is 44 by 44.** It fits only with these changes to the strip, which hold while at least one of the three rivals has a picture:

- The whole strip is written at **14** and not 16, so that all six seats match. 14 is the smallest text `play-screen.md` 2.2 allows.
- **The seat of a rival with a face:** the face is at the left, 3 from the edge, and 4 from top and bottom. The badge lies on its lower left corner and is no longer on line 1. Line 1 has the name, and `×2` if they have a second vote. Line 2 has `Regard -1`, without the icon.
- **A rival without a picture** and the other three seats keep their layout, at 14. The icon stays with that rival's Regard.

The seat is 52 high: 4 + 44 + 4. Widths, each at its widest, with three faces:

| Seat | Width |
|---|---|
| Ilvaren: 3, face 44, 4, `Ilvaren` 47 with 4 and `×2` 16, 3 | 121 |
| Hesh-Karu: the same with 71 | 145 |
| Casimir: the same with 52 | 126 |
| Indago and Aedilis, `No leader` | 97 and 99 |
| Ars, the player's | 56 |
| Five gaps of 2 | 10 |
| **Together** | **654 of 660** |

`Regard -3` is 64 wide, less than any of the three first lines with `×2`. At 16 the strip would hold faces of about 26 at most.

**No picture for any of the three:** the strip is as in 3.1, at 16, with badge and name on line 1 and icon, Regard and `×2` on line 2.

### 6.3 The portrait on the card

- It is **160 by 200,** shown whole and centred in that place, so that a picture of another shape is smaller and never cut. Its clear background shows the card.
- It is at the left, just under the head with the name, and stays while the card's text scrolls. The text begins 12 to the right of it. The column for the text is then about 461 wide and not 644, over the card's whole height.
- The heights are as before: the card is 544, with margins 16, head 37, gap 8 and body 483. Of that the portrait takes 200.
- **The file is missing:** the card is as it was, with the text across its whole width.

### 6.4 Checks

Stand-ins are 640 by 800, each file in a colour of its own.

| | By | Do | Expect |
|---|---|---|---|
| RP1 | H | The card of each rival with its `middling` file | The portrait is in sight, 160 by 200, under the head. No text lies under it or is cut |
| RP2 | H | RP1 without files | No portrait. The text begins at the card's left margin, as in Stage 1 |
| RP3 | H | The strip with all three files | Each rival's seat has a face of 44 by 44 with the badge on it, the name, and Regard without an icon. All text in the strip is 14 |
| RP4 | H | The strip without files | No face. Badge, name, Regard with its icon. All text is 16 |
| RP5 | H | The strip with only `vendex_middling` | One face. The other two rivals have badge, name, and Regard with its icon. All text is 14 |
| RP6 | H | RP3 to RP5 with Regard -3, a second vote for all three, and the player in each of the three Orders, at the five sizes | The strip is at most 660 wide on the smallest layout, and 52 high. Nothing overlaps but badge and face |
| RP7 | H | `verum` with Regard in each band: with all three files; then without `low` and `high`; then with only `low` | The file of the band; `middling` each time; `low` for the low band and otherwise none. Card and seat agree |
| RP8 | H | `Art.face` of 640 by 800, 400 by 400 and 800 by 300 | The squares 320 at (160, 40), 200 at (100, 20), and 300 at (250, 0) |
| RP9 | H | Click the face in a seat, and the badge on it | The rival's card opens, once each time |
| RP10 | P | With a portrait in place, look at seat and card at 1024 by 576 and 1920 by 1080 | The face in the seat is a whole face. Name and Regard are easy to read |

## 7. Backgrounds

### 7.1 Where

| File | Pages | Part of the window |
|---|---|---|
| `title/background` | `title` | the page: all but the top bar, 1280 by 684 |
| `places/council` | `council`, `council_result` | the page: the centre without the strip, 660 by 544 |

- **Top bar, side panels and log keep their own background.** They are full of small text, and a picture behind them would help nobody.
- **`tribunal` and `tribunal_result` have none.** Their picture is in group C of `assets.md`.
- **The picture fills the page's area** and keeps its proportions. What is too much is cut off equally on both sides, or above and below. Of a picture of 2560 by 1440 this is seen:

| Window | `title` | `council` |
|---|---|---|
| 1280 by 720, 1024 by 576, 1920 by 1080 | 95% of the height | the middle 68% of the width |
| 1024 by 768 | 78% of the width | 47% of the width |
| 2560 by 1080 | 71% of the height | 89% of the height |

### 7.2 What lies between picture and text

A **veil** in the colour of the background, `#17181C`, with alpha **0.86**.

- **On `title`** there are two: one behind title, `Your wizard's name` and the field, 24 larger on every side, and one behind **Begin** and **Quit**, 8 larger. The rest of the picture is clear.
- **On `council` and `council_result`** one veil lies over the whole picture, because there is text everywhere. The chamber is a dim presence. Where the veil lies over the page's own panel now, the picture takes the panel's place.

Veils follow their contents when the window changes. The contrast of text on the veil, in the worst two cases:

| Colour | Over all white | Over all black |
|---|---|---|
| Text `#ECE8DE` | 9.5 to 1 | 15.0 to 1 |
| Quieter text `#A9ABB2` | 5.1 to 1 | 8.0 to 1 |
| Warning `#F0B35A` | 6.3 to 1 | 9.9 to 1 |
| Text on a pressed button | 5.5 to 1 | more |

At alpha 0.82 the quieter text would have 4.4 to 1 over white, which is too little.

**The file is missing:** no picture and no veil. The page has its panel as before.

Picture and veils are in a `Node2D` that is the page's first child, because the page is a container and would otherwise give them a place among its parts. None of them takes mouse clicks.

### 7.3 Checks

A headless run draws nothing, so BG3 works the colours out.

| | By | Do | Expect |
|---|---|---|---|
| BG1 | H | `title` with `title/background`, then without | The picture covers the page exactly, behind everything else. Then no picture and no veil, and every control has the place it had |
| BG2 | H | `council` and `council_result` with `places/council`, then without | As BG1 |
| BG3 | H | On the three pages with an all white picture, then an all black one, with the longest content: for each text in sight, take the veil and every box behind it, lay them over the picture's colour in order, and work out the contrast by the WCAG formula | At least 4.5 to 1 for every text. No text lies partly outside what protects it |
| BG4 | H | BG1 and BG2 at the five sizes, changing the size while the page is open | The picture covers the page each time and is not stretched. The veils still hold their contents |
| BG5 | H | `tribunal`, `tribunal_result`, `event` and `origin` with both files there | No background |
| BG6 | H | On each of the three pages with a picture, click each enabled button | It works as without the picture |
| BG7 | P | With a light, busy picture in both places, read `title` and a whole `council` page | As easy to read as without. On `title` the picture can be made out well |

## 8. The last pass

The last order goes over every page. "Every page" is each page in the table of 4.3 in `play-screen.md`, the same with a rival's card open, and with the log made larger. "Every case" is the five sizes, each without files and with a stand-in in every place, with the longest content. It repairs what it finds.

| | By | Do | Expect |
|---|---|---|---|
| LP1 | H | In every case, compare the parts of the frame and, on each page, the visible siblings in each container | None overlap, apart from a badge on a face |
| LP2 | H | In every case, for each label and button: compare its size with its smallest size, and its rectangle with the scrolling part or page it is in | No text is cut, sideways anywhere, or in height outside a part that scrolls. No text ends in `…` that is not in its words |
| LP3 | H | In every case, look at each control in the group `forward` that is in a foot | Whole inside page and window, without scrolling |
| LP4 | H | In every case, compare the left edges of title, text and foot on each page | All at the page's margin of 8, or all centred as on `title` |
| LP5 | H | In every case, measure the gaps between title, body and foot | At least 8, and the same with and without pictures |
| LP6 | H | In every case, compare the middle of each icon with the middle of its word's first line, and each badge with the line it stands in | At most 2 apart |
| LP7 | H | In every case, look for anything that takes up room and shows nothing: a label without text, a picture without a texture | None, apart from an empty cell that keeps the columns of a table in line |
| LP8 | H | Run all tests of Stage 1 | All pass. Only those named in 11.3 were changed |
| LP9 | P | At 1280 by 720 and again at 1024 by 576, go through every page with no pictures. Look for uneven gaps, lines that do not line up, and a page that looks unfinished | None. Nothing tells the player that a picture could be there |
| LP10 | P | The same with a picture in every place | None |

LP1 to LP7 look at many cases. They share one pass over the pages, which takes each measurement once.

## 9. Credits

Every file in `assets/art/` and `assets/fonts/`, in all folders under them, is covered by a line of the table in `assets/CREDITS.md`.

- **A path counts** if it stands in a table row in backticks, seen from `assets/`: `art/orders/*.svg`. `*` stands for any part of a name, but not for a `/`. So no line covers a whole tree by accident.
- **`.import` files are left out.** Godot makes them, and they belong to the file whose name they carry.
- **The licence file** `fonts/im_fell_english_OFL.txt` counts like any other. It is covered because the font's row names it under Licence.
- **No placeholder is committed.** A picture that is there has a maker and a licence.

| | By | Do | Expect |
|---|---|---|---|
| CR1 | H | Compare every file in the two folders with the paths in the table | Each is covered. A failure names the file |
| CR2 | H | Do CR1 on a made-up list with `art/orders/new/x.svg`, `art/title/background.png` and `art/orders/ars.svg.import` added | The first two are named. The third is not |
| CR3 | H | For each row with a path, look at the other columns; for each path without `*`, look for the file | No column is empty. Every file is there |

## 10. Not built

- `title/wordmark.svg` and `title/app_icon.png`. The title stays text, and the window keeps its icon.
- Sound, music, volume controls and animation.
- The icons of traits, Stances, Agendas and actions, the arena crests, the motion pictures, and the tribunal chamber. If such a file arrives, nothing shows it.
- Any picture. None is drawn, generated or committed by these orders, and no stand-in leaves the memory of a test.

## 11. Files and order of work

### 11.1 The files

All scenes are in `scenes/ui/`, scripts in `scripts/ui/`. There is **no new scene**. A new script comes with the `.uid` file Godot makes for it.

| File | New | Order | What |
|---|---|---|---|
| `assets/ui/theme.tres` | | 1 | The three variations of 1 |
| `agenda_page.tscn`, `ending_page.tscn`, `vote_table.tscn`, `result_panel.tscn`, `roll_panel.tscn`, `title_page.tscn`, `origin_page.gd` | | 1 | The headings of 1 in place of a font size of their own |
| `art.gd` | yes | 2 | `Art`: 4.1, 6.1, and the cut of 6.2 |
| `number_icon.gd` | yes | 2 | `NumberIcon`: puts an icon into a label (3) |
| `tests/art_fixtures.gd` | yes | 2 | 4.3 |
| `order_badge.tscn`, `order_badge.gd` | | 3 | Emblem, `emblem_size`, the tag, `say_name(full_name, asked)` |
| `seats.gd`, `arenas_panel.gd`, `wizard_panel.gd`, `vote_table.tscn`, `vote_table.gd`, `rival_card.tscn`, `rival_card.gd`, `ending_page.tscn`, `ending_page.gd`, `order_page.gd`, `stance_page.gd`, `main.gd` | | 3 | Sizes and names of 2. A line or two in each |
| `top_bar.gd`, `wizard_panel.tscn`, `wizard_panel.gd` | | 4 | Their icons, and the gaps of 3.1 |
| `seats.tscn`, `seats.gd`, `rival_card.tscn`, `rival_card.gd` | | 5 | Their icons, face and portrait |
| `story_picture.gd` | yes | 6 | `StoryPicture`: the picture of 5.2 |
| `scene_page`, `event_page`, `opportunity_page`, `ending_page`, each `.tscn` and `.gd` | | 6 | Its place, and where the title goes |
| `backdrop.gd` | yes | 7 | `Backdrop`: picture and veils of 7 |
| `title_page`, `council_page`, each `.tscn` and `.gd` | | 7 | Their background |
| what LP1 to LP10 find, in `scenes/ui/`, `scripts/ui/` and `assets/ui/theme.tres` | | 8 | Repairs |

### 11.2 The orders

Each fits one session. An order owns its files only while it runs; where a file is in two orders, one comes after the other.

| Order | After | Side by side with | Its tests, new | Checks |
|---|---|---|---|---|
| **1. Heading font** | | 2 | `test_ui_heading_font.gd` | HF |
| **2. Finding a picture** | | 1 | `test_ui_art.gd`, `test_credits.gd` | PF, CR, RP8 |
| **3. Badges** | 1, 2 | | `test_ui_badge_names.gd` | EM |
| **4. Number icons** in top bar and wizard panel | 3 | 5, 6, 7 | `test_ui_number_icons.gd` | NI, but not seats and card |
| **5. Rivals**, with the icons of seats and card | 3 | 4, 6, 7 | `test_ui_rival_pictures.gd` | RP, and NI1 to NI3 for seats and card |
| **6. Story pictures** | 3 | 4, 5, 7 | `test_ui_story_pictures.gd` | SP |
| **7. Backgrounds** | 3 | 4, 5, 6 | `test_ui_backdrops.gd` | BG |
| **8. The last pass** | 4, 5, 6, 7 | | `test_ui_last_pass.gd` | LP, NI5 |

The P checks are done by a person after order 8. Nothing here needs a change to `project.godot`.

### 11.3 Tests of Stage 1 that change

Only these, and only as far as the reason goes. What each test proves stays the same. If another one fails, the order has a fault, and the test is not changed.

| Order | File in `tests/` | What changes | Because |
|---|---|---|---|
| 3 | `test_ui_agenda_page.gd`, `test_ui_council_page.gd`, `test_ui_roll_panel.gd` | The helper `unreached` presses Tab once more for each badge it finds. In the council's it reads the name of what has the focus, not its text | Badges without a name can be reached with Tab (2.2) |
| 3 | `test_ui_seats.gd` | `test_tab_reaches_each_rival_and_enter_sends_once` presses Tab twice to get from one rival to the next | The seat between them has a badge that takes the focus (2.2) |
| 3 | `test_ui_stance_page.gd` | `test_tab_reaches_every_button` goes past the badges of the warning | the same |
| 5 | `test_ui_seats.gd` | `_open` calls `begin()` and `_close` calls `end()` of `art_fixtures.gd` | It tests the strip without faces, and must go on doing so after portraits arrive (6.2) |
| 6 | `test_ui_event_page.gd`, `test_ui_ending_page.gd`, `test_ui_endings.gd` | The title is at `Parts/Body/Lines/Title` and no longer at `Parts/Title` | It scrolls with the text (5.2) |
| 6 | `test_ui_event_page.gd` | `_plays` and `test_presenting_again_leaves_nothing_of_the_first` bring a row into sight before they click it | With a picture it can lie lower than the body shows (5.3) |

Orders 1, 2, 4, 7 and 8 change no test of Stage 1.

## 12. Cover

Every acceptance line of Stage 1.5 in `hub/roadmap.md`:

| Line | Here | Checks |
|---|---|---|
| Titles and headings in the heading font; body text, numbers and log keep theirs | 1 | HF1 to HF4, HF6, HF7 |
| "Council of Magi" in the heading font, large, seen first | 1 | HF1, HF5, HF7 |
| Every badge shows its emblem in its ink, to be told apart at the smallest size. Without the Order's name, hover or focus says it | 2 | EM1, EM3 to EM7, EM9, EM10 |
| Each of the ten numbers shows its icon beside its word, never instead of it | 3 | NI1, NI3, NI4, NI6 |
| A story page shows its picture across the top; without the file there is no gap, frame or message | 5 | SP1 to SP12 |
| A rival's card and seat show the portrait, and without it today's layout | 6 | RP1 to RP10 |
| Title page and council page show a background, and text over it is as readable | 7 | BG1 to BG7 |
| Adding a picture is adding its file, PNG or WebP; no list or script changes | 4 | PF1, PF2, PF7, PF8 |
| Headless tests cover there and missing, for every place, with pictures the test makes; no placeholder is committed | 4.3, 9 | the table below; PF5, PF7, CR1 |
| With and without pictures nothing overlaps or is cut, and the way forward is in sight, at every size | 5.3, 8 | LP1 to LP7, LP9, LP10, SP7, RP6, NI3, BG4 |
| No rule, number or text changes; all tests of Stage 1 pass | 11.3 | LP8 |
| Every file in `assets/art/` and `assets/fonts/` has a line in the credits | 9 | CR1 to CR3 |

Every place, with its file there and missing:

| Place | There | Missing |
|---|---|---|
| Emblem on a badge | EM1, EM4 | EM2, EM4 |
| Number icon | NI1, NI3 | NI2, NI3 |
| `scene` | SP1 | SP2 |
| `event` | SP3 | SP3 |
| `event_result` | SP4 | SP4 |
| `opportunity` | SP5 | SP5 |
| `ending` | SP6 | SP6 |
| A rival's card | RP1 | RP2 |
| A rival's seat | RP3, RP5 | RP4, RP5 |
| A rival's other faces | RP7 | RP7 |
| `title` | BG1 | BG1 |
| `council`, `council_result` | BG2 | BG2 |

## Open questions

Each has a default, used above. None stops the work.

1. **Is the heading font used for small headings inside a page too,** such as an Agenda's title on its card? Default: yes, at 20. Labels for numbers and short lead-ins are not headings.
2. **Is a number in a heading drawn in the heading font?** Default: yes. Two fonts in one line look like a mistake.
3. **Does a plate with an Order's whole name get the emblem as well?** Default: no. The name says it all, and the wizard panel has no width to spare.
4. **Can badges be reached with Tab?** Default: yes, those without a name, since the roadmap asks for hover or focus. It costs up to ten more presses to go round a page during the seasons, and more on `council`, `ending` and with a card open.
5. **Is the `apprenti` icon dimmed while some are busy?** `assets.md` has the idea. Default: no. There is one icon for all of them, and the words say how many are busy.
6. **Does a seat with a face keep the Regard icon?** Default: no, there is no width for it. The word stays, and the rival's card has the icon.
7. **Is the strip smaller with faces?** Default: yes, text of 14 and not 16. The other way would be a face of about 26.
8. **Does the title scroll away on `event`, `opportunity` and `ending`?** Default: yes, with the picture. If both stayed, 167 would be left for everything else.
9. **Has a challenge on `actions` a picture?** Default: no.
10. **Does the background fill the whole window?** `assets.md` says so. Default: it fills the page. The panels round it are opaque and would hide the rest.
11. **How dim is the chamber behind the council page?** Default: alpha 0.86. Anything clearer makes the quieter text too hard to read over a light picture.
12. **Which wins, PNG or WebP?** Default: PNG. Nobody should have both.

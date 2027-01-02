# Order 71: Story pictures across the top of scene, event, opportunity and ending pages

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/art-on-screen.md (4.3, 5, 11.1 to 11.3; this is order 6 of 11.2), with hub/specs/play-screen.md (2.1, 2.2, 5.1, 6.5, 9.1, 9.4)

## Goal
An origin scene, an event, its result, an opportunity and an ending show their picture across the top of the page when its file is there. When it is not, the page is laid out as if there were no place for one: no gap, no frame, no message.

- New `scripts/ui/story_picture.gd`, class `StoryPicture`: a picture as wide as the inside of the page and 215 high, which fills its place without being stretched and is cut equally on both sides (5.2). Without a picture it takes no room. A comment at its top says how to use it.
- The files are those in the table of 5.1, found with `Art.find(folder, id)` from `scripts/ui/art.gd`.
- On `scene`, picture and title stay in place and the text scrolls if it must.
- On `event`, `event_result`, `opportunity` and `ending`, picture and title are the first two things in `Parts/Body/Lines`, whether or not there is a picture. So the title's path there becomes `Parts/Body/Lines/Title`. Each of these pages opens with its body at the top.

Keep in mind:
- `event_result` shows the picture of its event. `actions` and `action_result` show none, even if there is one for that challenge.
- The gap between the title and the text below it is now made by `Lines`. In `ending_page.tscn` its separation differs from that of the page's parts. No text may touch another, and the layout with and without a picture differs only by the picture and one gap.
- A page that is shown again with an id that has no picture must lose the picture it had.
- The number of nodes does not change during play (J4 of `play-screen.md`).
- No story picture exists in the repository. None is made or committed.
- No script but `art.gd` may contain `assets/art`, `.svg`, `.png` or `.webp`, not even in a comment (PF7).
- Three other orders are built at the same time: the icons of top bar and wizard panel, the rivals' seats and card, and the backgrounds of `title` and `council`. Do not touch their files.

## Scope
Changed:
- in `scenes/ui/` and `scripts/ui/`: `scene_page`, `event_page`, `opportunity_page`, `ending_page`, each `.tscn` and `.gd`
- `tests/test_ui_event_page.gd`, `tests/test_ui_ending_page.gd`, `tests/test_ui_endings.gd`, only as the rows for order 6 in 11.3 say
- `tests/test_ui_heading_font.gd`, only this: in the constant `PLACES`, the key `Parts/Title` becomes `Parts/Body/Lines/Title` for `EventPage`, `OpportunityPage` and `EndingPage`. This test was written after 11.3, which is why 11.3 does not name it. The sizes stay, and so does everything else in the file

New: `scripts/ui/story_picture.gd`, `tests/test_ui_story_pictures.gd`, and their `.uid` files.

No other present test is changed. If another one fails, the fault is in this order's work. Change no game text, rule or number, no picture, and nothing in `hub/`.

## Done when
- The import and the tests in the top-level README pass, and their output is in the report.
- SP1 to SP11 of `art-on-screen.md` exist in `tests/test_ui_story_pictures.gd`, each found by its id, and pass.
- SP1 and SP2 go through all five scene ids, SP3 and SP5 through the twelve challenge ids as 5.4 says, and SP6 through the four ending ids. A challenge that the game would only draw as the other kind may be given to the page directly.
- SP2 and its like compare place and size of every control with a page from which the picture's node was taken out.
- SP7 passes at the five window sizes of check A1, with the longest content, with and without a picture: every control in the foot is inside the page and the window.
- SP8 shows that a picture of another shape covers its place and is not stretched.
- The stand-ins are made with `ArtFixtures`. Every test that calls `begin()` calls `end()`, also when it fails.
- The report lists each change to a present test, and each is one that the scope names. What each test proves is the same.
- `git diff --stat` and `git status` show only files in the scope, and no picture file.
- SP12 is for a person and is done after the last order of the stage. The report says that it was not done.

# Flecker: SwiftUI port spec

For the engineer porting the chosen HTML prototypes in `design/ui/` to SwiftUI. Written 6 December 2026 from the code of
the pages below, measured in a browser at 402 by 874. Where the prototypes don't settle something, it says `[?]` and
what differs. Every `[?]` is listed again at the end.

The product rules come from `CLAUDE.md`: two rolls of 12 a week, each with its own film, chosen before its first frame;
Lab Day is Monday at 8 am local time; the films are Blush, Mono and Color, in that order (engine ids `day`, `mono`,
`digi`); EB Garamond, upright only, never italics; three type sizes, 15, 18 and 28; words written out.

---

## 0. What is being ported

| Piece | Chosen version | Prototype | Notes |
|---|---|---|---|
| Camera | v10 "Two rolls" | `camera.html?roll=2&film=Mono&left=5` | On the desk v10 itself carries no chosen mark; it is Camera v9 · A (chosen Dec 3, "Blush") with Two rolls v1 · B (chosen Dec 5, "B, faint"). With no `?v` and no `?buy`, camera.html runs exactly this (code path `v = 'm'`, `TWO = 'b'`). |
| Counter for two rolls | Two rolls v1 · B "Faint" | `rolls.html?v=b` (shows `camera.html?v=m&warm=blush&rolls=b…`) | The 12 with two dots, and the chip. |
| Film sheet | from Camera v7 (`sheet7`) | inside camera.html | Opens from the empty shutter and from "Choose your film". |
| Out of film | v2 "One caption" | `out-of-film-v2.html` | That page frames `camera.html?v=h&out=…` (an older camera). Play uses the same message (`MSG2`) inside Camera v10, with the two-roll counter. Port the message from MSG2 and everything around it from Camera v10. |
| Library | v10 · C "Rubber band" | `library.html?week=words&settings=top&back=stretch&from=m&pull=band` | Logic in `library.js`, `library.css`, `data.js`. |
| Photo | v8 · A "Straight, Move at 400" | `photo-v8.html` | Default parameters: Save is automatic (`save=auto`), 8 between frames (`edge=line`, Photo v7 · A). |
| Reveal | v11 "Like the rolls" | `reveal-v11.html` (with `?full` it plays the whole thing) | Happens inside the library. In Play it is driven by `library.js` with `RV = 10`. |
| Flow and state rules | | `play.html`, `play-state.js` | How the pieces run together on one real roll. |

Not chosen, so not ported (section 11 says where each attaches): the two purchases (`buy.js`, `purchases.html`), Sending
(`send.html`, `send.js`), the weekly page icon (Library v11), and the content of settings.

Also decided on the desk and relevant here: Flecker runs on iOS 26 and later; the store app's first build has only the
chosen pieces; photos are saved to Photos automatically.

---

## 1. Ground rules for the port

### 1.1 Coordinates

- The prototypes are drawn at 402 by 874. CSS px = points. Every position below is measured from the top left of the
  screen.
- The prototype draws its own status bar, 54 tall, and nothing else above content. Its status bar is a stand-in for the
  system one (section 12). The prototype's 54 is not necessarily the real top safe-area inset on device: check it there.
- The bottom 34 points are left clear on every screen (the home indicator).
- Only 402 wide is drawn. Behaviour on other widths is not designed `[?]`. Things that are clearly relative: the
  viewfinder is full width at 3:4; words sit 20 from each edge; photos sit 8 from each edge.

### 1.2 Colour

| Token | Value | Use |
|---|---|---|
| Black | `#000000` | Every ground. |
| Ink 1 | `#d6d2cb` | Words that matter. Never white, so the photos stay brightest. |
| Ink 2 | `#8f8b84` | Second words, icons. |
| Ink 3 | `#5d5a55` | Labels, what isn't chosen. |
| Rule | `#1f1e1c` | 1 point lines that set a section apart. |
| Wash | `rgba(214,210,203,0.085)` | Button fill on the delete sheet. |

Other fixed colours that appear in the chosen screens (not tokens in `ui.css`, but used as literals):

| Value | Where |
|---|---|
| `#0c0c0b` | Sheet ground (film sheet, delete sheet, settings sheet, filter menu). |
| `rgba(0,0,0,0.6)` | Scrim behind a sheet. |
| `rgba(214,210,203,0.14)` | Pill button fill ("Load one more roll"). |
| `rgba(214,210,203,0.62)` | The shutter's ring. |
| `#3a3834` | A used roll's dot. |
| `rgba(0,0,0,0.5)` + 14 point background blur | The counter's chip. |
| `#b3afa8` | The chip's second line. |
| `#0b0b0a` | Behind a photo while it loads (library grid and photo view). |
| `#e0a39a` | "Delete" on the delete sheet. |

### 1.3 Type

- EB Garamond, the variable font already in `app/Flicker/Fonts/EBGaramond.ttf`. Upright only. No italic or oblique
  anywhere, ever.
- Every word in the chosen screens is regular (400). Medium (500) is allowed by the system but not used in these screens.
- Lining figures everywhere (`font-variant-numeric: lining-nums` on the body). EB Garamond's default figures are
  old-style, so turn on OpenType `lnum`. Do not synthesise bold or italic.
- Three sizes only:

| Name | Size | Line height in the prototype | Use |
|---|---|---|---|
| Large | 28 | 1.15 (32.2), or 1.0 for the frames counter | The title, the one number that matters, "That’s the roll." |
| Body | 18 | 1.4 (25.2) | Everything you read. |
| Small | 15 | 1.4 (21); 1.3 in the chip; 1.75 in the photo's details | Labels, dates at the edges of things, the filter. |

- Letter spacing: "Library" title −0.005 em (−0.14 pt). The frames counter −0.01 em (−0.28 pt). Everything else 0.
- SwiftUI sizes a `Text` by the font's own ascent and descent, not by CSS line height, so this spec gives the baseline
  (y of the text's baseline from the top of the screen) for each line of words. Align on baselines.
- Use the typographic apostrophe `’` (U+2019) where the prototype does: "That’s", "can’t".

### 1.4 Space

4, 8, 12, 20, 32. 4 between photos; 8 photos to the edge of the glass and a label to its line; 12 inside a section; 20
words to the edge of the glass and a section's padding; 32 between sections. A few measured values below are not in this
scale (the 44 point hit areas, the 46 point camera icon box, the 52 point rows); they are as drawn.

### 1.5 Motion

Two curves, four lengths.

| Curve | Value | SwiftUI |
|---|---|---|
| Move | cubic-bezier(0.65, 0, 0.35, 1) | `.timingCurve(0.65, 0, 0.35, 1, duration: d)` |
| Fade | linear | `.linear(duration: d)` |

| Length | ms | Meant for |
|---|---|---|
| Quick | 200 | A touch answered. |
| Move | 400 | A sheet, the details, a photo sliding. |
| Fade | 500 | A photo coming in. |
| Open | 1600 | A new roll (or the week's section) opening in the library. |

Rule of thumb from `system.html`: anything that moves, opens or slides uses the Move curve; anything that appears or goes
(opacity, colour) uses Fade (linear). There is no spring anywhere in the chosen screens, and no third curve.

---

## 2. Words: how dates, counts and countdowns are written

Copy these exactly. Numbers stay numbers; words are written out.

| What | Format | Examples | Source |
|---|---|---|---|
| A roll's name | Month, then day with an ordinal; no weekday (it's always a Monday) | `December 7th`, `November 30th`, `November 23rd`, `November 16th`. Ordinals: 11, 12, 13 take `th`; otherwise 1 `st`, 2 `nd`, 3 `rd`, else `th` (so 21st, 22nd, 23rd, 31st). | `devDay()` in data.js |
| A day in the details | Weekday, day, month | `Thursday 26 November` | data.js, `dayName()` in play-state.js |
| A time | 12-hour clock, no leading zero on the hour, two-digit minutes, a space, lowercase am or pm | `3:09 pm`, `9:55 am`, `12:05 pm`, `12:05 am` | `timeName()` in play-state.js |
| When a frame was taken | day, comma, time | `Thursday 26 November, 3:09 pm` | photo-v8.html |
| When a roll developed | roll name, comma, `8 am` | `November 30th, 8 am` | photo-v8.html |
| The countdown | `Develops in ` + at most two units, written out, rounded down | see below | `waitText()` in play-state.js |
| Frames left this week, in the library | `{n} of 12 left`; once every roll is used, `All {total} taken` (total = 12 × rolls this week, so `All 24 taken`) | `7 of 12 left`, `12 of 12 left`, `All 24 taken` | `PLAY.m.left` |
| Frames left on a roll that is developing | `{12 − n} of 12 left`, or `All 12 taken` when all 12 were shot | `All 12 taken`, `5 of 12 left` | `playLeft()` in library.js |
| A voucher's last day | `until {Weekday} {day} {Month}` | `until Thursday 10 December` | `PLAY.voucherDay` |

The countdown, from the time left until the next Monday at 8 am (`d` days, `h` hours, `m` minutes, each rounded down):

- `d > 0` and `h > 0`: `{d} day(s) and {h} hour(s)` — `3 days and 23 hours`, `1 day and 10 hours`
- `d > 0` and `h = 0`: `{d} day(s)` — `3 days` (minutes are dropped)
- `d = 0`, `h > 0`, `m > 0`: `{h} hour(s) and {m} minute(s)` — `5 hours and 12 minutes`
- `d = 0`, `h > 0`, `m = 0`: `{h} hour(s)`
- `d = 0`, `h = 0`, `m > 0`: `{m} minute(s)` — `1 minute`, `12 minutes`
- otherwise: `less than a minute`

Singular for 1 (`1 day`, `1 hour`, `1 minute`), plural otherwise. The line reads `Develops in 3 days and 23 hours`, with
no full stop. In Play it is recomputed every 5 seconds; keep it current (once a minute is enough, since its smallest unit
is a minute).

---

## 3. State and flow (from play-state.js and play.html)

The camera, the library and the photo view share one state. This is how Play runs it; port these rules.

### 3.1 The week

- A week runs from Monday 8:00 am local time to the next Monday 8:00 am. (Engine: `LabClock.week(containing:)`; Lab Day
  is 8 am in the person's own time zone, through `Calendar`, so daylight saving keeps it at 8 am.)
- Each week has two free rolls of 12 (`FREE = 2`, `PER_ROLL = 12`). One more roll (bought, or loaded on a voucher) adds a
  roll of 12 to the week; that is purchases (section 11).
- One roll is in the camera at a time. The roll you're on is the first roll that isn't full.
- Each roll has its own film. A roll's film can be chosen and changed until that roll's first frame; after its first
  frame it stays until Monday (Noah, Dec 3 and Dec 5).
- At the start of the week no film is chosen. When roll 1 is full, roll 2 starts with no film chosen either, even
  though roll 1 had one: you choose the second roll's film the way the week starts.
- Frames left on the roll you're on: `12 − (frames taken on that roll)`. Once every roll this week is full, the camera
  is out of film.
- Each frame belongs to the roll it was taken on.

This maps onto `engine/Sources/FlickerRoll`: choosing a film when the camera is empty is `Shelf.load(…, source: .weekly)`
(allowed while `canLoadWeeklyRoll`), changing it before the first frame is `Roll.changeFilm`, a frame is `Roll.expose`,
and "no film chosen" is `Shelf.current(at:) == nil` with a weekly roll still available.

### 3.2 Monday at 8 am

- Every roll shot this week goes to the lab. Each roll with at least one frame becomes its own developed roll, named by
  that Monday (`December 7th`), with its own film. A partly shot roll develops with the frames it has. A roll with no
  frames develops nothing.
- Unused frames do not carry over in the prototype: the week starts again with two empty rolls and no film. Whether
  unused frames carry over is still an open question in `docs/03` (and, for paid rolls, question 3 in `docs/04`) `[?]`.
- The camera starts again in its start state (4.2 A).
- If the app is open at 8 am, Play notices within 5 seconds and reloads the page it is on. The camera simply comes back
  in its start state. No transition at 8 am is designed `[?]`.
- A developed roll is not shown in the library until it has been revealed (section 6). The reveal plays the first time
  the library is opened after Monday 8 am, however much later that is.

### 3.3 What the library knows about this week

- This week's section exists only once at least one frame has been taken this week (`PLAY.taken > 0`). Before the first
  frame there is no section at all.
- The first time you open the library after your first frame of the week, the section opens in (5.4). After that it is
  simply there. Track "seen this week" per week.
- The section shows the roll you're on: its film and its frames left. Roll 1, once full, isn't mentioned separately.
  How the library shows two rolls of one week is not decided (`rolls.html`: "Still to come … how the library names two
  rolls that develop on the same Monday") `[?]`.
- Between rolls (roll 1 full, roll 2's film not chosen yet) the prototype's section shows `12 of 12 left` and, for the
  film, data.js's placeholder `Blush` (`THIS_WEEK.stock`), whatever roll 1 was. That is a prototype artefact, and what the
  section should say there isn't designed `[?]`.

### 3.4 Developed and revealed

- Developed rolls that haven't been revealed are "pending". When the library opens with something pending, this week's
  section first shows the newest pending roll as `Developing`, then opens into it (section 6). Then every pending roll is
  marked revealed.
- With two rolls developing the same Monday, Play reveals only the newer one (roll 2) in the animation. Roll 1 of that
  week is not on the page during the reveal and appears, as an ordinary roll, the next time the library loads. Both then
  carry the same heading, `December 7th`, roll 2 above roll 1 `[?]`.
- If several weeks are pending (the library wasn't opened for weeks), only the newest roll animates; the rest just
  appear next time `[?]`.

---

## 4. Camera (Camera v10, with Two rolls v1 · B)

The camera never scrolls. Top to bottom:

| Element | Frame (x, y, w, h) | Notes |
|---|---|---|
| Status bar | 0, 0, 402, 54 | System. |
| Empty black | 0, 54, 402, 38 | Nothing here in v10 (older versions had settings dots; settings moved to the library). |
| Viewfinder | 0, 92, 402, 536 | Exactly 3:4, full width. Black behind. |
| Edge print | x 20, text box y 642, 21 tall | One line, left aligned. |
| Deck | 20, 700, 362, 80 | Three items, centred vertically on y 740. |
| Film word | 0, 796, 402, 44 | Centred. The whole 402 by 44 is the tap area. |
| Home indicator | 0, 840, 402, 34 | Clear. |

### 4.1 The parts

**Viewfinder.** 402 by 536 at y 92, the live camera, aspect-fill. In the prototype it's a still placeholder photo
(`../photos/lab/live.jpg`) with a slight warm CSS filter (`saturate(0.94) sepia(0.05)`). What the live preview shows for
each film is not designed in the prototype; `docs/03` says "The plain scene, maybe a faint hint of the stock, never the
real result" `[?]`.

**Edge print.** `Develops Monday at 8 am`. Small (15), Ink 3, left at x 20, baseline y 657.5. It never changes, on any
day, in any state.

**Library icon** (left of the deck). Hit area 96 by 44 at (20, 718), content left aligned. The icon is drawn 31 by 26 at
(22, 727), centre (37.5, 740), stroke Ink 2. Path in section 10 (viewBox 27 by 23, drawn at 31 by 26). Tap: go to the
library.

**Shutter** (centre of the deck). 78 by 78 at (162, 701), centre (201, 740).
- Ring: a circle 78 across with a 1.5 point stroke `rgba(214,210,203,0.62)`, drawn inside the 78 (outer edge at 78).
- Disc: a filled circle 63 across, Ink 1, centred. Its scale is the state: 1 is loaded, 0 is empty.
- Empty (no film chosen for the roll you're on): disc scale 0, so only the ring shows. VoiceOver label
  `Choose your film`.
- Loaded: disc scale 1. VoiceOver label `Take a photo`.
- Out of film: the whole shutter at opacity 0.3, not tappable.

**Frames counter** (right of the deck). Hit area 96 by 44 at (286, 718), content right aligned to x 382.
- The number: frames left on the roll you're on. Large (28), Ink 1, line height 1.0, letter spacing −0.28. Baseline
  y 748.4; its right edge at x 382.
- Under it, one dot per roll this week (two, normally). Each dot is a 5 by 5 circle, 6 apart, the row centred under the
  number's width (not under x 382), top of the dots at y 758.1 (about 9.7 below the number's baseline). With a narrow
  number such as `5` the dots row reaches 1.4 points past x 382; that is how it's drawn.
- A dot is Ink 1 while its roll is still to be used or in use, and `#3a3834` once its roll is used. A roll's dot turns
  used the moment its twelfth frame is taken. When out of film, every dot is used.
- VoiceOver label: the chip's two lines joined, the second starting lowercase, for example
  `5 frames left on this roll, your last roll this week`.
- Tap: shows the chip (4.4).

**Film word.** Body (18), Ink 1, centred in 0, 796, 402, 44; baseline y 823.9.
- No film chosen: `Choose your film`, then 8 points, then a small up chevron (12 by 8, stroke 1.3, Ink 3; path in
  section 10). Text and chevron are centred together as one group.
- Film chosen, no frame yet: `{Film} film` (`Blush film`, `Mono film`, `Color film`), with the chevron. Tappable.
- After the roll's first frame (locked): the same words, the chevron gone, the words centred alone. Not tappable.
- Tap (when not locked): opens the film sheet (4.3). VoiceOver label `This week’s film`.

### 4.2 States

**A. Start of the week, roll 1, no film chosen.** Viewfinder live. `Develops Monday at 8 am`. Library icon. Shutter
empty (ring only). Counter `12`, two Ink 1 dots. `Choose your film` with the chevron. Tapping the shutter or the film
word opens the film sheet. The counter's chip reads `12 frames on this roll` / `1 more roll after this`.

**B. Film chosen, no frame taken yet.** As A, but the shutter is loaded and the film word reads `{Film} film` with the
chevron. The film can still be changed from the film word. The shutter takes a photo.

**C. Shooting (first frame taken).** The film word is locked (no chevron, not tappable). Counter counts down.

**D. Roll 1 full, between rolls.** After roll 1's twelfth frame: the first dot is used, the counter is back to `12`, the
shutter is empty again, the film word reads `Choose your film` with the chevron, and no film is highlighted in the sheet.
Same as A otherwise. Chip: `12 frames on this roll` / `Your last roll this week`.

**E. Roll 2 under way.** Dots: first used, second Ink 1. Chip, for example: `5 frames left on this roll` /
`Your last roll this week`. This is the chosen screenshot (`roll=2&film=Mono&left=5`): counter `5`, `Mono film`, locked.

**F. Both rolls full: out of film.** See 4.5.

### 4.3 The film sheet

Opens over the whole screen (it covers the status bar too).

- Scrim: full screen, `rgba(0,0,0,0.6)`. Fades in and out over Move (400) linear.
- Sheet: full width, from the bottom, ground `#0c0c0b`, a 1 point Rule along its top edge, no corner radius. Padding:
  12 top, 20 left and right, 48 bottom. Height with three films: 217 (1 + 12 + 3 × 52 + 48), so its top edge sits at
  y 657 when open. It slides up from fully below the screen (`translateY(100%)` to 0) over Move (400) on the Move curve,
  and back down the same way.
- No title and no explanation. One row per film, in this order:

| Row | Left (Body 18) | Right (Small 15, Ink 3) |
|---|---|---|
| 1 | `Blush` | `Warm, glowing highlights` |
| 2 | `Mono` | `Black and white, soft grain` |
| 3 | `Color` | `Punchy and crisp, little grain` |

- Each row: full width of the sheet's content (x 20 to 382), at least 52 tall, 12 padding top and bottom, name left and
  words right, sharing one baseline 30.5 below the row's top. Rows start at y 670, 722, 774; baselines 700.5, 752.5,
  804.5. A 1 point Rule under rows 1 and 2 (not above row 1, not under row 3).
- The film already chosen for this roll has its name in Ink 1; the others Ink 2. There is no "Chosen" label and no tick.
- VoiceOver label for the sheet: `Choose this week’s film`.

Interactions:
- Tap a row: that film becomes this roll's film, the name in the film word becomes `{Film} film`, and the sheet closes.
  If this was the roll's first choice (the shutter was empty), the shutter fills (below).
- Tap the scrim outside the sheet: closes it with nothing changed.
- No drag to dismiss in the prototype `[?]`.
- A swipe that starts on the sheet or the scrim never goes to the library.

The shutter filling: the disc scales from 0 to 1 over Move (400) on the Move curve, starting after a Quick (200) delay,
so it fills as the sheet goes down. Changing to another film later (before the first frame) changes only the words.

### 4.4 The chip (Two rolls v1 · B, "faint")

Tap the counter and a small chip appears on the viewfinder, by its bottom right corner, above the counter.

- Position when open: right edge at x 390 (12 from the screen edge), bottom edge at y 616 (12 above the viewfinder's
  bottom). Width and height hug the words. With `5 frames left on this roll` / `Your last roll this week` it measures
  159 by 55 at (231, 561).
- Padding 8 top and bottom, 12 left and right. Corner radius 14. Fill `rgba(0,0,0,0.5)` over a 14 point background blur
  of the viewfinder. Words right aligned, Small (15), line height 1.3 (19.5), no wrapping.
- Line 1 in Ink 1, line 2 in `#b3afa8`. Baselines 23 and 42.5 below the chip's top (y 584 and 603.5 when open).
- Closed: opacity 0, moved 4 points down. Opening and closing animate opacity over Quick (200) linear and the 4 point
  move over Quick (200) on the Move curve.
- It closes by itself 4 seconds after opening, on a second tap of the counter, or on a tap anywhere else (including the
  shutter). Each opening restarts the 4 seconds.
- Its words update live as frames are taken.

The words (`chipWords()`):

| Situation | Line 1 | Line 2 |
|---|---|---|
| 12 left on the roll you're on | `12 frames on this roll` | |
| 1 left | `1 frame left on this roll` | |
| otherwise | `{n} frames left on this roll` | |
| more rolls after this one | | `{k} more roll after this` / `{k} more rolls after this` (k = rolls this week − the roll you're on) |
| on the last roll | | `Your last roll this week` |
| every roll used (out of film) | `No frames left` | `Both rolls taken` (with two rolls); `All {n} rolls taken` with more |

For about 620 ms after roll 1's twelfth frame (before roll 2 comes in) the prototype's chip, if open, reads
`0 frames left on this roll` / `1 more roll after this`. That's a side effect of the timing, not a designed state `[?]`.

### 4.5 Out of film (Out of film v2)

After the last frame of the last roll this week:

- The viewfinder dims: brightness 0.16, saturation 0.5, a 9 point blur, scaled to 1.06 (so the blur has no edge). The
  scale and the filter animate over Fade (500) linear, starting 120 ms after the shutter tap (the blink is 80 ms).
- The shutter fades to opacity 0.3 over Fade (500) linear and stops responding.
- The message fades in over Fade (500) linear, in the viewfinder.
- Everything else stays: `Develops Monday at 8 am`, the library icon (still works), the counter `0` with both dots used
  (still tappable; chip `No frames left` / `Both rolls taken`), and the film word locked on the last roll's film (for
  example `Mono film`).
- Opening the camera when already out of film shows all of this at once, with no animation.

The message is a column inside the viewfinder (0, 92, 402, 536), 20 from the left edge, left aligned, the column centred
vertically in the viewfinder. Two versions:

**No voucher** (the normal case):
- `That’s the roll.` Large (28), Ink 1, line height 1.15. Baseline y 343.4.
- 8 below it, a link, 44 tall (y 358.1 to 402.1): `Need one more roll?` Body (18), Ink 2, baseline y 380.1, then 8
  points, then a right chevron 7 by 12, stroke 1.2, Ink 2 (path in section 10). Tap: one more roll, which is a purchase
  (section 11).

**With a voucher** (one more roll, free, until it runs out a week after it's given):
- `That’s the roll.` as above, baseline y 306.2.
- 8 below it: `A voucher for one more roll, until Thursday 10 December.` Body (18), Ink 2, wrapping over two balanced
  lines in the 362 width (`text-wrap: balance`): `A voucher for one more roll,` / `until Thursday 10 December.`, baselines
  y 339.4 and 364.6. The date is the voucher's last day (section 2).
- 20 below it, a pill: `Load one more roll`, Body (18), Ink 1, 48 tall, 20 padding left and right, corner radius 24,
  fill `rgba(214,210,203,0.14)`, width hugging the words (171). Top at y 391.3, baseline 415.3. Tap: loads the voucher's
  roll (section 11).
- What gives someone a voucher is still open (CLAUDE.md).

The words still say "the roll" after two rolls. `rolls.html` lists "Out of film after both rolls (it still says
“That’s the roll.”)" as still to come `[?]`. Whether the live preview keeps running under the blur, or freezes, isn't
specified (the prototype's viewfinder is a still) `[?]`.

### 4.6 Interactions and animations

**Take a photo** (shutter tap, loaded, frames left):
1. The viewfinder goes black for 80 ms, at once (no fade), then comes back at once.
2. The disc presses: it starts toward scale 0.9 over Quick (200) on the Move curve; at 80 ms it is released and goes
   back to 1 over Quick (200) on the Move curve. So it dips only part of the way.
3. The counter number changes at once (no animation).
4. If this was the roll's first frame, the film locks: the chevron fades out over Fade (500) linear while its width
   (12) and the 8 point gap collapse to 0 over Move (400) on the Move curve, so the film's name slides to the centre.
5. If it was the roll's twelfth frame: that roll's dot turns `#3a3834` over Fade (500) linear, then, 120 ms after the
   tap, either the next roll comes in (below) or, if it was the last roll, Out of film (4.5).

**Shutter tap with no film chosen:** opens the film sheet. Nothing is taken.

**Shutter when out of film:** does nothing (opacity 0.3).

**The next roll comes in** (after roll 1's twelfth frame). Measured from the tap:
- 0 ms: the frame blinks; the counter reads `0`; the first dot starts fading to used.
- 620 ms (120 ms, then a further 500 ms): the counter number fades out over Quick (200) linear; the disc scales from 1
  to 0 over Quick (200) on the Move curve (the shutter empties); the film word's text changes at once to
  `Choose your film` and the chevron comes back (opacity over Fade 500 linear, width and gap over Move 400 on the Move
  curve); the sheet no longer highlights a film.
- 820 ms: the number becomes `12` and fades back in over Quick (200) linear.

**Tap the film word** (not locked): opens the film sheet (4.3).

**Tap the counter:** shows or hides the chip (4.4).

**Go to the library:** tap the library icon, or swipe left anywhere on the camera (finger released more than 90 points
left of where it went down, and moved less vertically than horizontally). Swipes that start on the film sheet or its
scrim don't count. The camera doesn't follow the finger during the swipe, and the change of screen has no transition in
the prototype (it's a page load) `[?]`.

### 4.7 Camera edge cases

- No film chosen: the shutter is the way to choose; it never takes a photo without a film.
- Film changed several times before the first frame: allowed; only the words change after the first choice.
- First frame: locks the film for that roll only. Roll 2's film is chosen separately and can differ.
- Roll full: the next roll comes in (4.6). Both rolls full: Out of film.
- Monday arriving: the camera starts again in state A (3.2).
- An app restart between rolls lands in state D (roll 2, `12`, first dot used, no film), since it's computed from the
  frames taken.

---

## 5. Library (Library v10 · C, "Rubber band")

A vertical scroll, no scroll indicator. Ground black. Top padding 54 (under the status bar), bottom padding 64. The
status bar is not part of the page: when the page moves (the pull, 5.6), it stays still. Content scrolls under the status
bar with nothing behind it.

### 5.1 Top to bottom

| Element | Frame | Notes |
|---|---|---|
| Status bar | 0, 0, 402, 54 | System. |
| Top bar | 0, 54, 402, 86 | 20 padding above and below a 46 tall row. |
| Title row | 0, 140, 402, 44 | |
| This week's section | from y 204, 96.2 tall | Only when it exists (3.3). |
| Past rolls | from 32 below the previous element | Newest first. |
| Bottom | | 64 padding below the last roll (68 below its last row of photos). |

**Top bar.**
- Centre: the way back to the camera. A 46 by 46 box centred at (201, 97), the camera icon inside it 25 by 20 at
  (188.5, 87), stroke Ink 2 (path in section 10). Tap: go to the camera (instant in the prototype `[?]`). VoiceOver label
  `Back to the camera`. When the pull passes its threshold the icon turns Ink 1 (over Quick linear), though by then the
  library is already invisible (5.6).
- Right: settings, three dots (20 by 4, Ink 3; path in section 10) centred at (370, 97) in a 44 by 44 button at
  (348, 75). VoiceOver label `Settings`. Opens the settings sheet, whose content isn't chosen (section 11).

**Title row** (44 tall, items centred vertically on y 162).
- `Library`, Large (28), Ink 1, letter spacing −0.14, at x 20, baseline y 171.4.
- Right: the film filter. A 44 by 44 button at (350, 140) holding the filter icon (20 by 14, stroke 1.2, round caps;
  path in section 10), Ink 2, Ink 1 while a film is picked. VoiceOver label `Show one film`.
- While a film is picked, its name sits left of the button, 8 from it (right edge at x 342): Small (15), Ink 2, centred
  on the row (not on the title's baseline).

**The filter menu** (opens from the filter button).
- A panel 160 wide at (230, 186), right edge at x 390. Ground `#0c0c0b`, a 1 point Rule border, no radius, 4 padding
  top and bottom.
- Four items, each 44 tall, Body (18), 20 padding left: `All`, `Blush`, `Mono`, `Color`. The picked one in Ink 1, the
  others Ink 2. `All` is picked at first.
- Opens and closes by fading over Quick (200) linear. Closes on a pick or on a tap anywhere outside it.
- Picking a film hides every past roll of another film. This week's section always stays. `All` shows every roll again.
  Picking a film shows its name by the icon; `All` clears it.

### 5.2 This week's section

Set off by two Rules, one above and one below. 20 below the title row. Layout (y as measured with the section at y 204):

- Top Rule: y 204, 1 point.
- 20 padding.
- Line 1, Body (18): the film of the roll you're on, Ink 1, left at x 20; frames left, Ink 2, right aligned to x 382.
  Shared baseline y 243.5.
- 8 below line 1's box: line 2, Small (15), Ink 2, left at x 20: the countdown, `Develops in 3 days and 23 hours`.
  Baseline y 273.7.
- 20 padding.
- Bottom Rule: y 299.2, 1 point. The section is 96.2 tall in all.

Its states:

| When | Line 1 left | Line 1 right | Line 2 |
|---|---|---|---|
| Before the first frame of the week | (no section) | | |
| Shooting, either roll | `{Film}` | `{n} of 12 left` | `Develops in {countdown}` |
| Between rolls | `Blush` (placeholder) `[?]` | `12 of 12 left` | `Develops in {countdown}` |
| Every roll used | `{last roll's film}` | `All 24 taken` | `Develops in {countdown}`, then the out-of-film line below (purchases) |
| Monday, before the reveal | `{pending roll's film}` | `All 12 taken`, or `{12 − n} of 12 left` for a partly shot roll | `Developing` |

The whole section is one tap target. In the prototype standalone, a tap goes to the camera. In Play, while the roll is
still in the camera (at least one frame, nothing pending), a tap on it is where Develop early opens instead (section 11).
Without purchases ported, whether the tap should go to the camera is not settled `[?]`.

### 5.3 Past rolls

Every revealed roll, newest first (by the Monday it developed). For each:

- 32 above the heading (from the section above's bottom Rule, or from the previous roll's last row of photos).
- Heading line: the roll's name, Body (18), Ink 1, left at x 20; its film, Small (15), Ink 2, right aligned to x 382.
  One shared baseline, 18.5 below the line's top. For example `November 30th` … `Mono`.
- 8 below the heading line's 25.2 box: the photos.

The photos ("true sizes, no space to spare"): rows of photos at one height per row, each row filling the width exactly.
Frames are never cropped.

- Width 386 (8 from each edge: x 8 to 394). 4 between photos in a row. 4 between rows.
- Each photo's aspect ratio is its own (width over height), after any turn set on the photo view: a turn of 90 or 270
  swaps it.
- Row breaks come from this (`justify()` in data.js). Port it exactly:

```
aspects a[0..n-1], width W = 386, gap G = 4, target T = 112
best[0] = 0
for i in 1...n:
    best[i] = +infinity
    for j in max(0, i-5) ..< i:                 // a row holds at most 5 photos
        sum = a[j] + ... + a[i-1]
        h   = (W - G * (i - j - 1)) / sum       // the row's height if it holds photos j..i-1
        cost = best[j] + (h - T)^2 + (h > 1.9 * T ? 1_000_000 : 0)
        if cost < best[i]: best[i] = cost; cut[i] = j
rows: walk back from n through cut[]; each row j..i-1 has height h (as above) and widths a[k] * h
```

- The last row is justified like the others (no ragged last row). Heights and widths are fractional; keep them so the
  rows meet x 394 exactly.
- For the prototype's 4:3 and 3:4 frames this gives, for example, three landscape frames in a row at 126 by 94.5, or
  five portrait frames at 74 by 98.7.
- Each photo shows `#0b0b0a` until it loads.
- Tap a photo: opens the photo view (section 7) on that roll at that frame. A touch that moved more than 8 points is a
  drag, not a tap.

The photos of this week's rolls are never shown before they develop (the section has no photos; it isn't a link to
them).

### 5.4 This week's section opening in

The first time the library is opened after the first frame of the week (and not during a reveal), the section opens as a
new week does in the reveal:

1. The section starts at zero height (clipped), its words at opacity 0, its Rules transparent. The rolls below sit right
   under the title row.
2. 300 ms after the page and its font are ready: the section's height grows from 0 to its full 96.2 over Open (1600) on
   the Move curve, pushing the rolls down. Its contents are pinned to the top of the growing space (they don't slide).
3. The words fade in over Fade (500) linear, starting 960 ms in (Open × 0.6).
4. At 1600 ms the two Rules fade in from transparent over Fade (500) linear.

Mark it seen at the start, so it plays once a week.

### 5.5 Library edge cases

- Nothing developed yet and no frame this week: only the top bar and the title row. No empty state is designed `[?]`.
- Frames this week but nothing developed: the section only.
- Two rolls of the same week: see 3.3 and 3.4 `[?]`.
- Returning from a photo: the prototype reloads the library at the top of the page, losing the scroll position. Whether
  the library should keep its place isn't specified `[?]`.

### 5.6 Back to the camera: the pull (the rubber band)

The camera sits live underneath the library. Pull the library down from the top and it gives like an iOS list pulled past
its top, fading into the camera.

Only when the library is scrolled to the very top, and the finger moves more down than sideways.

- Let `d` = how far the finger has moved down, minus 12 (the pull starts after 12 points, with no jump).
- The library (everything but the status bar) moves down by `band(d) = (1 − 1 / (d × 0.55 / 874 + 1)) × 874`.
  This is iOS's own rubber band (as measured by others; Apple doesn't publish it). It moves about half as far as the
  finger at first and less as it goes. Values: d 20 → 10.9; 40 → 21.5; 80 → 41.9; 160 → 80.0; 300 → 138.8. If a native
  scroll view's bounce is used instead, the finger distance is
  `d = 874 × (1 / (1 − y / 874) − 1) / 0.55` for a displayed offset `y`.
- The library's opacity follows the finger with no lag: `1 − 0.9 × d / 80` while `d < 80`, then 0 once `d ≥ 80`
  ("gone by the line"). So it is down to 0.1 just before 80 and gone at 80. No animation on the opacity during the drag.
- The library doesn't scale. The camera underneath doesn't move or scale.

On release (still a downward, mostly vertical drag at the top):
- If `d ≥ 80`, or it was a flick (speed over 0.8 points per ms, that is 800 points a second, measured over the last
  100 to 120 ms of the drag): go to the camera.
  - Already gone (`d ≥ 80`): switch at once.
  - A flick before 80: what's left of the library keeps going and fades. Over `t = 500 ms × (its current opacity)`,
    linear: opacity to 0, and the offset to `band(d + s × t)`, where `s` is the release speed clamped to 0.4 to 3 points
    per ms. Then switch to the camera.
- Otherwise it goes back: offset to 0 over Move (400) on the Move curve, opacity to 1 over Move (400) linear.

The camera, once shown, is simply the camera in its current state.

**Swipe right** (also back to the camera). While the finger moves right more than 12 points and more sideways than
vertically, the library follows at 0.6 of the finger (`x = dx × 0.6`). Released more than 90 right (and more sideways
than vertically): the library slides to x 402 over Quick (200) on the Move curve and fades to 0 over Quick (200) linear,
then the camera (at 220 ms). Otherwise it slides back over Quick (200) on the Move curve. In the prototype the camera
isn't shown underneath during this swipe (black shows behind the library) `[?]`.

**Tap the camera icon** at the top: the camera, with no transition `[?]`.

---

## 6. The reveal (Reveal v11, "Like the rolls"), inside the library

On Monday, the library opens with this week's section showing the developed roll as `Developing` (5.2). Then it plays,
measured from when the library appears:

| Time | What happens |
|---|---|
| 0 | The section shows `{Film}` … `All 12 taken`, and `Developing`. Nothing moves for 1200 ms. |
| 1200 | The section's words fade out over Fade (500) linear; its two Rules fade to transparent over Fade (500) linear. |
| 1700 | A still beat of 100 ms. |
| 1800 | The section becomes the roll, unseen: its heading line (`December 7th` … `Mono`) at opacity 0, sitting exactly where the section's first line was (the section keeps its top margin, its top Rule, now transparent, and its 20 top padding; its bottom padding goes to 0). The photos are laid out (5.3) but every photo is hidden, with no grey boxes (no `#0b0b0a` behind them here). The section's height then grows from its old height (96.2) to the roll's height plus 22 (20 padding + 2 Rules), over Open (1600) on the Move curve, pushing older rolls down. At the same time the heading fades in over 800 ms (Open ÷ 2) linear. |
| 3400 | Once the height is done and every photo has loaded (the photos are decoded beforehand; give up waiting after 4 s), the photos fade in, in the order they were taken, each over Fade (500) linear, each starting 100 ms after the one before. Twelve photos take 1600 ms (1100 + 500). |
| 5500 | A rest of 500 ms after the last photo is in, then every pending roll is marked revealed. |
| then | If you've already taken a frame this week, the new week's section opens above the revealed roll, exactly as in 5.4 (height from 0 over Open on the Move curve, words in from 960 ms over Fade, Rules from 1600 ms over Fade), and is marked seen. If you haven't, nothing more happens now: the new week's section opens in (5.4) the first time you come to the library after your first frame. (Reveal v6 · B, Noah, Dec 3: "after my first frame".) |

After the reveal, the revealed roll keeps the section's spacing: its heading sits 41 below the new week's section (20
margin + 1 Rule + 20 padding), where an ordinary roll's heading sits 32 below. The next time the library loads it is an
ordinary roll, so the gap changes from 41 to 32 between visits `[?]`.

Edge cases:
- A partly shot roll: the `Developing` line reads `{12 − n} of 12 left`; the roll opens with its `n` photos.
- Two rolls the same Monday, or several weeks pending: only the newest animates (3.4) `[?]`.
- An empty week: nothing develops, so there is no reveal.
- The reveal only plays in the library. The camera knows nothing about it.

`reveal-v11.html` opened on its own (without `?full`) skips to the new week opening, at a fake 9:14, after fading the
page out and in to stand for "you left, took a frame, and came back". That is a desk demo only.

---

## 7. Photo (Photo v8 · A)

One photo of a developed roll, full screen, with the roll's other frames either side. Fixed, no scroll.

### 7.1 Top to bottom

| Element | Frame | Notes |
|---|---|---|
| Status bar | 0, 0, 402, 54 | System. |
| Top bar | 0, 54, 402, 44 | Back, at the left. |
| Stage | 0, 98, 402, 690 | The photos. |
| Details | from y 500 | Only when open. |
| Tool bar | 0, 788, 402, 52 | Four icons. |
| Home indicator | 0, 840, 402, 34 | Clear. |

**Back.** A 44 by 44 button at (10, 54), a left chevron in Ink 2, 1 point stroke: in screen coordinates
`M 34.35 70 L 28.34 76 L 34.35 82` (it's drawn in CSS as a 9 by 9 corner turned 45 degrees). VoiceOver label
`Back to the library`. Tap: back to the library, at once.

**Stage.** The roll as one horizontal strip of frames, the current frame centred on x 201.
- Details closed: each frame is 386 wide (8 from each edge) and as tall as its aspect gives, capped at 660 tall (a
  frame taller than that is 660 tall and narrower). Sizes are rounded to whole points. Each frame is centred vertically
  in the stage. So a landscape 4:3 frame is 386 by 290 at (8, 298), and a portrait 3:4 frame 386 by 515 at (8, 186).
  8 between frames, so the next frame starts exactly at the screen's right edge and is out of sight until you swipe.
- Details open: every frame takes a place in one band centred on y 298 (stage y 200). A frame's width is
  `330 × √(min(1, aspect))`, its height width ÷ aspect, and if that height is over 376 it is held to 376 (width = 376 ×
  aspect). Still 8 between frames. A landscape 4:3 frame is 330 by 247.9 at (36, 174); a portrait 3:4 frame 282 by 376
  at (60, 110), so the band runs y 110 to 486. Slivers of the frames either side show.
- Each frame moves between the two layouts by one transform (a translate and a uniform scale from its top left
  corner), on the same clock as the strip, so it travels in a straight line (Noah, Dec 3: "Should be straight"). Strip
  and frames: Move (400), Move curve.
- Behind a frame while it loads: `#0b0b0a`.

**Tool bar.** Four buttons, each 52 by 48, spread with equal space around them across the width less 14 each side; centres
at x 60.75, 154.25, 247.75, 341.25, all at y 814. Icons 24 by 24, stroke 1.2, round caps and joins, Ink 2 (paths in
section 10):

| Order | Icon | VoiceOver label | Tap |
|---|---|---|---|
| 1 | Share | `Share` | The system share sheet. The prototype passes only a title (the frame's name, or `Frame {n}`); what is shared, presumably the developed photo, isn't specified `[?]`. |
| 2 | Turn | `Rotate 90 degrees` | Turns the frame 90 degrees clockwise (7.3). |
| 3 | Details | `Details` | Opens or closes the details. Ink 1 while they're open (colour over Quick linear). |
| 4 | Delete | `Delete` | Opens the delete sheet (7.4). |

There is no Save button: every photo goes to the camera roll when it develops (Photo v3 · B, "Saved automatically"; and
the Dec 6 decision on where photos live).

### 7.2 The details

Open (from the Details button, or a swipe up):

- At y 500, full width.
- The frame's name: a one-line text field, x 20 to 382 (362 wide), Body (18), Ink 1. When it has no name of its own its
  placeholder shows `Frame {n}` (the frame's number in the roll) in Ink 3, "the same opacity to signal they can be
  changed"; a typed name shows in Ink 1. 8 below the text, a 1 point Rule under the field's full width (the field is
  33.2 tall, so the Rule is at y 532.2). At most 60 characters. Return ends editing. The name is saved per frame, at
  every keystroke. No autocorrect or spellcheck.
- 12 below the field: the facts, six rows, each 26.25 tall (Small 15 at line height 1.75), starting at y 545.2. Key in
  Ink 3 in a column 84 wide from x 20; 12 gap; value in Ink 1 from x 116. Key baselines 18 below each row's top
  (y 563.2, 589.45, 615.7, 641.95, 668.2, 694.45).

| Key | Value |
|---|---|
| `Taken` | `{day}, {time}` — `Thursday 26 November, 3:09 pm` |
| `Place` | the place, for example `McCarren Park, Brooklyn`; or `Location was off` in Ink 3 |
| `Film` | the roll's film — `Mono` |
| `Frame` | `{n} of {frames in the roll}` — `3 of 12` |
| `Developed` | `{roll name}, 8 am` — `November 30th, 8 am` |
| `Photos` | `Saved to your camera roll` |

Where the place comes from depends on location, which `docs/privacy-policy.md` and `docs/04` still mark `[?]` ("location
only if you turn it on").

The details follow the frame: swipe to another frame and the name and facts change at once.

Animation:
- Opening: the frames move to the band over Move (400), Move curve. The details wait until the photo is nearly up: they
  start 300 ms in (Move × 0.75), fading in over Move (400) linear and rising from 28 points lower over Move (400) on the
  Move curve.
- Closing: the frames go back over Move (400), Move curve; the details fade out over Quick (200) linear and drop 28
  points over Quick (200) on the Move curve, both at once.
- Closed, the details take no touches.

### 7.3 Gestures and the turn

Touches start on the stage. The first 8 points of movement decide the axis (whichever is larger), and it stays for that
touch.

Sideways:
- The strip follows the finger one to one, no animation. At the first frame pulling right, or the last frame pulling
  left, it follows at 0.3.
- On release: more than 60 left, or a quick swipe (under 250 ms) more than 20 left, goes to the next frame; the same to
  the right goes to the previous one. Then the strip settles on the current frame over Move (400), Move curve.

Up and down:
- Down with the details closed: the photos (not the bars) follow: down by 0.7 of the finger, and shrinking to
  `1 − min(dy, 400) / 1600` (no smaller than 0.75), about the middle of the stage (y 443).
- Released up more than 60: the details open.
- Released down more than 60 with the details open: they close.
- Released down more than 90 with the details closed: the photos drop away (down by 874 and to scale 0.8, over Move
  (400), Move curve), then the library, at 420 ms. In the prototype black shows behind the dropping photo, not the
  library `[?]`.
- Anything else: the photos go back over Move (400), Move curve.
- With the details open, a downward drag doesn't move the photos.

The turn: each tap turns the current frame 90 degrees clockwise (0, 90, 180, 270, then 0), saved per frame. The frame
redraws at once in its turned shape (a turned frame takes the turned aspect, here and in the library's rows). To soften
it, a copy of the old frame stays on top at opacity 0.15 and fades to 0 over Quick (200) linear while the new frame goes
from 0.85 to 1 over Quick (200) linear. Rotate isn't an animation (Noah, Dec 3: "i like that the rotate isn't an
animation").

### 7.4 Delete

- A sheet over the whole screen: scrim `rgba(0,0,0,0.6)`; sheet ground `#0c0c0b`, 1 point Rule on top, padding 26 top,
  20 sides, 48 bottom. With the sample words it is 282.2 tall (top at y 591.8).
- `Delete frame {n}?` Body (18), Ink 1. Baseline y 637.3.
- 4 below: `It leaves your {Film} roll for good, and from your camera roll too. It can’t be brought back.` Small (15),
  Ink 2, wrapping (two lines at this width, y 648 to 690).
- 22 below: `Delete`, a full-width button 52 tall, corner radius 26, fill Wash, Body (18) in `#e0a39a`.
- 10 below: `Keep it`, the same, in Ink 1.
- VoiceOver label for the sheet: `Delete this photo`.
- The sheet appears and goes at once, with no animation, unlike the film sheet `[?]`.
- `Keep it` closes it. `Delete` in the prototype only goes back to the library; nothing is removed. The words promise
  the frame leaves the roll and the camera roll for good. `docs/03` says "Mistakes: No deleting, no retakes. Accidental
  shots stay, as on film", which doesn't fit a Delete button `[?]`.

### 7.5 Opening and closing

- Open: tap a photo in the library. The photo view opens on that frame with no transition in the prototype (a page load)
  `[?]`.
- Close: the back button (at once) or the swipe down (7.3).

---

## 8. How the screens connect

Two main screens, the camera and the library (Noah, Dec 4). The photo view opens from the library; the film sheet and
Out of film are states of the camera; the reveal happens in the library.

| From | To | How | Transition |
|---|---|---|---|
| Camera | Library | Library icon; swipe left | None designed `[?]` |
| Library | Camera | Pull down from the top (5.6) | The library fades into the live camera underneath |
| Library | Camera | Swipe right | Library slides right and fades, Quick |
| Library | Camera | Camera icon at the top | None designed `[?]` |
| Library | Camera | Tap this week's section | None designed; also where Develop early attaches `[?]` |
| Library | Photo | Tap a photo | None designed `[?]` |
| Photo | Library | Back | None |
| Photo | Library | Swipe down | Photos drop away, Move |
| Camera | Film sheet | Empty shutter; film word | Slides up, Move |

The app's first screen is the camera (Play starts on it, and Reset starts again there).

---

## 9. Timing and state summary for the camera

```
week start         roll 1, no film, 12, dots ●●       shutter empty    "Choose your film" ^
choose film        roll 1, film,    12, dots ●●       shutter fills    "Blush film" ^
first frame        roll 1, film,    11, dots ●●       shutter          "Blush film" (locked)
roll 1, 12th       roll 2, no film, 12, dots ◦●       shutter empties  "Choose your film" ^
choose film        roll 2, film,    12, dots ◦●       shutter fills    "Mono film" ^
roll 2, 12th       out of film,      0, dots ◦◦       shutter 0.3      "Mono film" (locked), "That’s the roll."
Monday 8 am        back to week start
```
`●` Ink 1 dot, `◦` used dot (`#3a3834`), `^` the up chevron.

---

## 10. Icons (SVG path data, for SwiftUI Shapes)

All strokes use the current colour given above, no fill unless noted. Scale the viewBox to the drawn size.

**Library icon** (camera screen). viewBox 0 0 27 23, drawn at 31 by 26 (an even scale of 1.130, centred, so the
effective stroke is about 1.30), stroke 1.15:
```
<rect x="2.6" y="6.6" width="17.8" height="13.8" rx="1.6"/>
<path d="M6.6 3.4h15.8c1.1 0 2 .9 2 2v11.4"/>
```

**Film word chevron** (up). viewBox 0 0 12 8, drawn 12 by 8, stroke 1.3:
```
<path d="M1 6.5 6 1.5l5 5"/>
```

**Out of film link chevron** (right). viewBox 0 0 7 12, drawn 7 by 12, stroke 1.2:
```
<path d="m1 1 5 5-5 5"/>
```

**Camera icon** (library, top centre). viewBox 0 0 25 20, drawn 25 by 20, stroke 1.15:
```
<path d="M2.6 6.6c0-1.1.9-2 2-2h3.2l1.7-2.3h6l1.7 2.3h3.2c1.1 0 2 .9 2 2v9.6c0 1.1-.9 2-2 2H4.6c-1.1 0-2-.9-2-2Z"/>
<circle cx="12.5" cy="11.2" r="3.9"/>
```

**Settings dots** (library, top right). viewBox 0 0 20 4, drawn 20 by 4, filled:
```
<circle cx="2" cy="2" r="1.6"/><circle cx="10" cy="2" r="1.6"/><circle cx="18" cy="2" r="1.6"/>
```

**Filter icon** (library title row). viewBox 0 0 20 14, drawn 20 by 14, stroke 1.2, round caps:
```
<path d="M2 2.5h16M5 7h10M8 11.5h4"/>
```

**Photo tool bar.** Each viewBox 0 0 24 24, drawn 24 by 24, stroke 1.2, round caps and joins.

Share:
```
<path d="M12 3.5v11M8.2 7.2 12 3.5l3.8 3.7"/>
<path d="M8.8 10H7a1.5 1.5 0 0 0-1.5 1.5v8A1.5 1.5 0 0 0 7 21h10a1.5 1.5 0 0 0 1.5-1.5v-8A1.5 1.5 0 0 0 17 10h-1.8"/>
```
Turn:
```
<rect x="4" y="9.5" width="10.5" height="10.5" rx="1.2"/>
<path d="M8.5 5.5H14a4.5 4.5 0 0 1 4.5 4.5v2.5"/>
<path d="m16.3 10.6 2.2 2.2 2.2-2.2"/>
```
Details:
```
<circle cx="12" cy="12" r="8.8"/>
<path d="M12 10.8v5.7"/>
<circle cx="12" cy="7.9" r=".55" fill="currentColor"/>
```
Delete:
```
<path d="M4.5 6.5h15M9.5 6.5V4.8c0-.7.5-1.3 1.2-1.3h2.6c.7 0 1.2.6 1.2 1.3v1.7"/>
<path d="m6.5 6.5.9 12.6c.1.8.7 1.4 1.5 1.4h6.2c.8 0 1.4-.6 1.5-1.4l.9-12.6"/>
<path d="M10 10.5v6M14 10.5v6"/>
```

**Photo back chevron.** CSS-drawn, given in 7.1 as a path in screen coordinates.

The shutter, the dots and the chip are plain circles and rounded rectangles (sizes above). The status bar icons in the
prototypes are stand-ins for the system's and are not ported.

---

## 11. Not chosen yet: where each would attach (leave out for now)

**Purchases** (`buy.js`, `purchases.html`; renditions A straight to Apple, B a shelf first, C in place; none chosen).
- Camera, Out of film, no voucher: `Need one more roll?` opens One more roll ($1.99, consumable).
- Camera, Out of film, with a voucher: `Load one more roll` loads the voucher's roll.
- Library, this week's section, once every roll is used: a line under the section, `Out of film? One more roll`, Small
  (15), Ink 3, 20 from the left, 12 below the countdown line. Tap: One more roll.
- Library, this week's section, while the roll is in the camera with at least one frame: tapping the section opens
  Develop early ($1.99).
- After one more roll in the camera (`relight` in camera.html): the message fades out over Quick, the viewfinder clears
  over Fade, the shutter comes back, the counter reads `12`, a third dot is added, the film stays as the last roll's
  but can change until its first frame. Whether one more roll adds a dot of its own is marked as a stand-in in the code
  `[?]`. In the library the section's frames left changes to `12 of 12 left` and the out-of-film line folds away.
- Develop early (prototype stand-in): the countdown reads `Developing`, then the library reloads and the roll opens as on
  Monday. It takes every roll of the week so far, each as a roll of its own; both of these are marked `[?]` in
  `play-state.js`. The photo view would then still say `{date}, 8 am` for a roll that developed at another time.

**Sending to the weekly page** (Library v11 icon, `send.js`, Sending v1 A/B/C; none chosen). A small icon at the end of
the newest roll's heading line, after the film name, 12 to its right, Ink 2, its touch area reaching 14 above and below
and 12 either side. Only
the newest roll has it. It does nothing until chosen.

**Settings content.** The three dots in the library's top bar open a sheet built like the film sheet (scrim
`rgba(0,0,0,0.6)` fading over Move linear; sheet `#0c0c0b` with a top Rule, padding 32 20 48, sliding up over Move on the
Move curve; a tap on the scrim closes it). Inside, the prototype has a `Settings` label (Small, Ink 3, 8 above a Rule) and
four placeholder rows (`Lab Day notification` On, `Save to Photos` On, `Restore purchases`, `About Flecker` 1.0). The rows
aren't chosen; port the dots and leave the sheet's content out.

---

## 12. Only in the prototype: don't port

- The drawn status bar (its clock `8:14`, `8:00`, `9:14`, its signal, wifi and battery icons). Use the system status
  bar.
- Placeholder photos: Noah's Flicker Lab frames in `design/photos/lab/` (`labNN__day|mono|digi.jpg`), the viewfinder
  still `live.jpg`, and the CSS filters on photos (`.bw`, `.digi`, `.daylook`, and the viewfinder's
  `saturate(0.94) sepia(0.05)`). The real photos come from the engine.
- The made-up data in `data.js`: `ROLLS`, `THIS_WEEK` (including its `Blush` default), `MOMENTS`, the places.
- Are.na photos (`?photos=arena`, `ARENA`, `arena-sheet.html`): other people's photos, desk only, never in the app.
- `play.html` itself: the phone frame, the side panel, `Go to Monday, 8 am` (the clock offset), `Reset`, the purchase
  screen switch A/B/C, `Give me a voucher`, and the note texts. Also `localStorage` (`flicker-play`, `flicker-play-turn:…`,
  `flicker-play-name:…`, `flicker-turn:…`, `flicker-name:…`), the 5 second page reload, and the `CURRENT` link filter.
- Every query parameter and the older versions behind them: camera `?v=a…l`, `?rolls=a|c`, `?roll`, `?left`, `?film`,
  `?chip=open`, `?sheet=open`, `?out`, `?s`, `?name`, `?warm`, `?type=16`; library `?grid=squares`, `?s`, `?count`,
  `?back=icon|word|fade`, `?pull=sheet|photo`, `?gone`, `?spring`, `?settings=foot`, `?submit`, `?send`; photo
  `?edge=sliver`, `?move=300`, `?save=icon`, `?info`; reveal `?full`, `?next`, `?pace`, `?slide`.
- The library's `<iframe class="behind">` (the camera under the library). In the app the real camera is underneath.
  Opened on its own, the library's way back points to an older one-roll camera (`camera.html?v=m&s=during`); in Play it's
  the current one.
- The trackpad version of the pull (the `wheel` handler).
- The `r` key that replays a reveal, and `reveal-v11.html`'s standalone skip to the new week.
- Links to the old Direction B pages (`../b/more.html`, `../b/load.html`, `../b/settings.html`).
- `history.replaceState` on the photo page (the address follows the frame).
- The photo frame assigned to each new shot in Play (`'lab' + …` in `shoot()`).
- The `Saved to Photos` toast and Save button (only with `?save=icon`, not chosen).

---

## 13. Every `[?]`

1. **Other screen sizes.** Only 402 by 874 is drawn (1.1).
2. **The viewfinder's look.** The prototype's live view is a still with a slight warm filter; how much of each film the
   live preview shows isn't designed (`docs/03`: "maybe a faint hint of the stock, never the real result") (4.1).
3. **Unused frames on Monday.** The prototype throws them away; `docs/03` and `docs/04` (question 3) still list
   carrying them over as open (3.2).
4. **No transition at 8 am.** The camera just resets to the start state when Monday comes while it's open (3.2).
5. **The library and two rolls of one week.** This week's section shows only the roll you're on; after Monday both rolls
   show as separate sections with the same heading (`December 7th`), roll 2 above roll 1. `rolls.html` lists it as still
   to come (3.3, 3.4).
6. **Between rolls in the library.** The section shows data.js's placeholder `Blush` and `12 of 12 left`, whatever roll
   1 was (3.3, 5.2).
7. **`All 24 taken`.** Once both rolls are used the library says `All 24 taken` for the week, while a developing roll
   says `All 12 taken`. The library's wording for two rolls is part of 5, still to come (2, 5.2).
8. **The reveal with two rolls, or several weeks pending.** Only the newest pending roll animates; the others appear on
   the next visit (3.4, 6).
9. **Film sheet: no drag to dismiss.** Only a tap outside closes it (4.3).
10. **The chip after roll 1's twelfth frame.** For about 620 ms it can read `0 frames left on this roll` /
    `1 more roll after this` (4.4).
11. **Out of film after two rolls.** It still says `That’s the roll.` (4.5).
12. **Out of film and the live preview.** Whether the preview keeps running under the blur or freezes (4.5).
13. **Camera to library.** No transition designed (the library icon and the swipe left are page loads) (4.6, 8).
14. **Library to camera by the camera icon.** No transition designed (5.1, 8).
15. **Tapping this week's section.** Goes to the camera on its own; in Play it opens Develop early. Without purchases,
    which one (5.2, 11).
16. **The empty library.** Nothing developed and no frame this week leaves only the top bar and the title (5.5).
17. **Coming back from a photo.** The prototype reloads the library at the top, losing the scroll position (5.5).
18. **Swipe right in the library.** Black shows behind it, not the camera (5.6).
19. **After the reveal, a 41 point gap** above the revealed roll that becomes 32 on the next visit (6).
20. **Share.** The prototype shares only a title; what is shared isn't specified (7.1).
21. **Place.** Depends on location, which the privacy draft and `docs/04` mark `[?]` (7.2).
22. **Swipe down to close a photo.** Black shows behind the dropping photo, not the library (7.3).
23. **The delete sheet has no animation,** unlike the film sheet (7.4).
24. **Delete at all.** Photo v8 has Delete (and the prototype doesn't actually delete); `docs/03` says "No deleting, no
    retakes" (7.4).
25. **Opening a photo.** No transition designed (7.5, 8).
26. **One more roll's dot.** Whether a bought or voucher roll adds a third dot is a stand-in in the code (11).
27. **Develop early** takes every roll of the week, and the frames not yet taken go with it, both stand-ins in
    `play-state.js`; and the photo view would say `8 am` for a roll developed at another time (11).

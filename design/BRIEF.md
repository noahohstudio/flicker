# Flicker UI mockups: the brief

Dec 1 2026. Shared by everyone mocking up Flicker's screens. Pages go up on the desk (`desk/`, served at
http://localhost:5207/desk) as three renditions of each screen: A · Gallery, B · Darkroom, C · Object.

## The product

Flicker is an iPhone film camera. **One feature, done extremely well: the roll.**

- You load a roll of 12 frames and pick one of three stocks before you shoot. The stock is fixed for the whole roll.
- You shoot. No retakes, no deleting, no previews of the result. The viewfinder shows the plain scene.
- **Every Monday at 8 am (your time), your photos arrive.** That's Lab Day: last week's roll develops, a fresh roll
  loads, and last week's editorial winners go up.
- Out of film on Saturday? One more roll (~$2), the only purchase. It develops the same Monday.
- No editing, ever. Nobody gets the originals: the developed photo is the photo.
- No feed, no profiles. A library of your rolls, save to Photos, and an optional weekly submission (one photo, to an
  editorial Noah curates; top three each Monday). Community lives on Instagram and TikTok.
- Rear main camera only. Later, a small pro panel (shutter speed) — not in these mockups.

Noah's words (Dec 1): "flicker is about the moment, not so much the technical difficulty and skill. A good mix of
both." "It needs to do its job extremely well." Slogan candidate: *Take photos that matter.*

**Feel:** a photo book or gallery. A clean serif, almost no UI, the photos breathe. Every screen leads back to the
camera and the roll; anything that doesn't serve the roll stays quiet.

## The three stocks

| | Day | Mono | Digi |
|---|---|---|---|
| Look | Everyday colour: warm, gentle, glowing highlights, fine grain | Black and white: soft, glowing, grainy, a warm print | 2000s digicam: punchy, crisp, little grain |
| For | Walks, friends, dinners, golden hour | People, moments, night, mood | Nights out, colour |

## The data to show (make it real)

- Today is Tuesday 1 December 2026, evening. The current roll is **Day**, frame 5 just taken, **7 of 12 left**.
- Lab Day is **Monday 7 December, 8 am** — "6 days", "Monday".
- Submissions for a revealed roll close **Thursday 11:59 pm New York time**, shown in local time.
- Last week's roll (revealed Mon 30 Nov) was **Mono**. The week before, **Digi**.
- Photos: `design/photos/` — `ref01.jpg`…`ref10.jpg` (film-looking, 640 px), and `portrait__day|mono|digi.jpg`,
  `nest__day|mono|digi.jpg` (1200 px, developed by our engine). Use them as developed frames, the viewfinder scene and
  contact sheets. From a page at `design/<dir>/x.html` the path is `../photos/ref01.jpg`.

## The screens

Same file names in every direction: `design/a/…`, `design/b/…`, `design/c/…`.

| File | Screen | What it must do |
|---|---|---|
| `welcome.html` | Welcome | The promise in one line. Begin. |
| `monday.html` | How Monday works | The whole clock on one screen: 12 frames, shoot all week, photos arrive Monday 8 am. |
| `access.html` | Camera access | Our ask before iOS asks: why the camera. Allow. |
| `load.html` | Load a roll | Pick Day, Mono or Digi. Fixed for the roll. A sample of each look. |
| `camera.html` | Camera | **The one feature.** Full viewfinder (plain scene), shutter, "7 of 12" (or the direction's own way of saying it), the stock's name, Monday. Ways out to the Lab and the Library, barely there. |
| `full.html` | Roll full | Just took frame 12. The roll goes to the lab. Monday, or one more roll. |
| `lab.html` | Lab | What's developing (12 frames, hidden), countdown to Monday 8 am. One more roll, tucked away. |
| `more.html` | One more roll | The purchase: ~$2, develops this Monday. Quiet, not pushy. |
| `notify.html` | Monday notification | iPhone lock screen, Mon 7 Dec 8:00, a Flicker notification: your photos are back. Draw the lock screen yourself (time, date, one notification). |
| `reveal.html` | Reveal | Monday's moment: the roll comes back. The first frame arriving, or the roll opening. Make it feel like a ritual. |
| `sheet.html` | Contact sheet | All 12 frames of last week's roll, numbered. Save all. Submit one. Scrolls if it needs to. |
| `photo.html` | Photo | One frame, large. Frame number, stock, date. Save. Submit this one. Nothing to edit. |
| `library.html` | Library | Every roll, week by week (newest first), as contact sheets or the direction's own form. |
| `submit.html` | Submit | This week's pick, your Instagram handle, consent to be featured, send. Closes Thursday 11:59 pm ET. |
| `sent.html` | Submitted | Sent. Top three go up Monday. Back to the camera. |
| `winners.html` | Monday editorial | Last week's top three, with handles. Quiet, editorial. |
| `settings.html` | Settings | The bare minimum: notifications, save to Photos automatically, restore purchases, about. |

Link pages to each other with plain `<a href="camera.html">` along the flows, so clicking through works on the desk:
welcome → monday → access → load → camera; camera → full → lab → more → load; lab → notify → reveal → sheet → photo;
camera → library → sheet; photo → submit → sent → winners; camera → settings.

## Rules for every page

- **Frame: 402 × 874 CSS px** (iPhone 17). Fill it exactly, edge to edge. Don't draw a phone; the desk draws the
  device around it. Leave the top 59 px clear of controls (status bar and Dynamic Island) and the bottom 34 px (home
  indicator). Draw a simple status bar (9:41-style time, signal, battery) only where the screen would show one.
- **Tokens.** Define these on `:root` with these defaults and actually use them, so the desk's sliders move every
  direction at once:
  - `--photo-margin: 20px` — the space around photos
  - `--type-scale: 1` — multiply every font size by it (e.g. `font-size: calc(15px * var(--type-scale))`)
  - `--ui: 0.85` — the opacity of interface chrome (labels, controls), never the photos
  - `--corner: 0px` — photo corner radius
- One `style.css` per direction, shared by its pages. Google Fonts via `<link>` is fine; or system fonts.
- `<meta name="robots" content="noindex">`, a `<title>`, and `<meta name="viewport" content="width=402">`.
- No scrollbars drawn (`scrollbar-width: none` and `::-webkit-scrollbar { display: none }`).
- Never italics (Noah, Dec 2: "Never italics for this project"). The serif stays, upright.
- The typeface is EB Garamond (chosen Dec 3), regular and medium. Few abbreviations: write days and months out
  (Noah, Dec 3: "make sure that there aren't many abbreviations").
- Copy: plain words, short sentences, sentence case, no exclamation marks, no hype. Name things the way the product
  does: roll, frame, stock, Lab Day, Monday, the lab.
- Light interaction is welcome where it shows the idea (the shutter ticking the counter down, the reveal playing),
  but every page must look right as a still.
- Check your pages in the Claude browser pane (Noah, Dec 2: "if possible, just use the claude browser"). Never
  Chrome, headless or not; when it has to be Noah's own browser, use Dia.

## The three directions

All three are minimal and let the photos lead. They differ in what the phone *becomes*.

- **A · Gallery — a photo book.** Off-white paper, ink-black text, a classic book serif, generous margins. Photos
  sit on the page like plates in a monograph, with small captions ("5 · Day · Tuesday 1 December"). The camera is the
  one dark screen: full-bleed viewfinder, the controls set in serif on a quiet band.
- **B · Darkroom — the photos glow.** Everything near-black, so photos are the only light. Small, light-grey type;
  numerals in tabular figures, set like the edge print on film. Reveals fade up like a print in the developer tray.
  No red safelight, no monospace fonts, no frame-strip clichés (Noah turned those down on Dec 1 as too busy).
- **C · Object — the phone becomes a camera.** A restrained camera body: the viewfinder is a window in a matte
  body, the frame counter is a small mechanical dial, the shutter feels like a button you press. Contact sheets are
  real film strips; the library is a shelf of rolls. Leica or Teenage Engineering restraint, never kitsch.

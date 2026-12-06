# Chromagraph Camera: teardown

v0.1 · 1 Dec 2026

**What it is.** Chromagraph Camera (spelled with a C), by Chromatic Applications LLC: cinematographer Steve Yedlin ASC (the Knives Out films), director Rian Johnson and programmer Eric Cameron. It launched in late October 2026 as a one-time $12.99 purchase. When we read the listing it had 4.0★ from 286 ratings and was #2 Top Paid in Photo & Video. One source says it took about ten weeks to build.

**On "digicam":** Chromagraph's look is a film and cinema look (Yedlin's Knives Out pipeline), not a 2000s CCD point-and-shoot look. If you meant a different app, tell me.

---

## What it does (from the listing, version notes and press)

- **Capture:** starts from RAW sensor data and skips Apple's rendering entirely. It warns you when a camera can't shoot RAW (v1.3.0, which names the iPhone 11). That points to **Bayer RAW**, whose availability varies by device and lens. The front camera works, with a mirror option.
- **Aperture:** manual aperture control on the **iPhone 18 Pro's 1x camera** (v1.3.0). So third-party apps can control aperture on that one camera.
- **Archive:** the gallery keeps "full quality scene-linear originals" and applies the look non-destructively. You export a JPEG or HEIC with the look baked in.
- **Look:** "tonality and chromaticity" from Yedlin's feature-film math, "tailored to Apple camera behavior."
  - Grain has amplitude and size controls, plus a "Force Pixel Size Grain" switch.
  - Halation is adjustable.
  - A **Crossover** control sets how differently highlights and shadows are tinted.
  - Exposure, white balance and ISO are described as working like the math of a film camera.
- **UX:** a plain viewfinder. The look shows up only after capture, in the gallery, with grading sliders to adjust it.

## How they did it (my read)

1. **RAW to scene-linear, normalised per iPhone.** "Tailored to Apple camera behavior" most likely means they measured each iPhone sensor's colour response, so every model feeds the same kind of data into the look. That's what keeps one look consistent across phones.
2. **Display prep.** For years Yedlin has argued, in essays and demos on yedlin.net, that a camera's "look" comes from the maths that prepares scene-linear data for display, not from the sensor or the format. He built a film-print transform for features shot digitally. Chromagraph runs that transform on iPhone RAW. It's step 5 of our pipeline (doc 01, section 3).
3. **Exposure and white balance happen in linear light**, the way a film camera exposes and filters light, before the look is applied. It's our steps 2–3.
4. **Texture is a separate layer:** grain sized physically by default, with an option to snap it to pixels, plus halation. It's our steps 4 and 6.
5. **Crossover** means each colour channel gets its own curve, and the curves aren't parallel, so highlights and shadows pick up different casts. That's what our negative/print model with layer crosstalk produces.
6. **A scene-linear archive** lets them re-render old photos when the look improves. That's our "keep originals, versioned stocks."
7. **Why ten weeks was enough:** the colour science already existed. The app itself is thin, and the advantage is the look plus Yedlin's name.

## What it means for Flicker

- **Validation.** A top cinematographer shipped essentially the architecture in doc 01. The plan is sound.
- **Market signal.** People pay $12.99 up front for a look that beats the native Camera. That feeds the pricing question in the form (F1).
- **Where we differ.** We can't out-Yedlin Yedlin on name or colour pedigree. Chromagraph is for people who want to grade their own look; Yedlin says it's for "look authors." Flicker is for people who want the moment:
  - you commit to a stock before you shoot, with no sliders
  - finite rolls
  - a delayed reveal
  - a weekly publication
  - share cards
- **Their reviews show where we can be better:**
  - *"Muddy at 100%", no sharpening.* Use RAW 9's improved demosaic plus a very light detail pass, so photos read crisp on a phone while the grain stays organic.
  - *"The viewfinder looks better than the result."* That's an expectation gap. Either make the plain viewfinder an explicit part of the ritual, or make the preview match. (Form question C4.)
  - Highlights and exposure sometimes blown. Tune metering and highlight protection per stock. The soft shoulder of negative film is the whole point.
  - Skin-tone complaints. The 30-scene reference set needs a wide range of skin tones, and every stock has to pass them before it ships.

## Still unknown (questions for their team, also in the form)

Bayer RAW vs ProRAW per device · how they measured each iPhone sensor · low-light handling · how grain holds up at export sizes and after Instagram compression · why the look appears only after capture.

## Sources

- App Store listing: https://apps.apple.com/us/app/chromagraph-camera/id6803329435
- Newsshooter: https://www.newsshooter.com/2026/10/28/chromagraph-camera-ios-app-by-steve-yedlin-asc/
- CineD: https://www.cined.com/steve-yedlin-and-rian-johnson-release-chromagraph-camera-film-color-pipeline-for-iphone-stills-grain-halation-and-a-raw-gallery/
- No Film School: https://nofilmschool.com/rian-johnson-steve-yedlin-app
- IndieWire interview (paywall redirect, not read directly): https://www.indiewire.com/features/craft/steve-yedlin-interview-chromagraph-camera-app-rian-johnson-1235225234/
- GSMArena (not read directly): https://www.gsmarena.com/we_check_out_chromagraph_rian_johnsons_viral_iphone_camera_app-news-75357.php
- AppleInsider (blocked): https://appleinsider.com/articles/26/10/28/rian-johnsons-chromagraph-camera-app-brings-his-cinematic-style-to-your-iphone-photos

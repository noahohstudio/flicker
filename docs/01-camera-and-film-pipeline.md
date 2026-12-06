# Flicker: camera and film pipeline

v0.1 · 1 Dec 2026 · working draft, built on the Founding Product Brief v2

The brief covers the ritual, the community and the business well. It says much less about the thing everything else depends on: **does a Flicker photo look and feel better than the native Camera?** This doc covers that part: how we capture, how we develop, and what "doing its job extremely well" means in practice.

---

## 1. The short answer: avoid Apple's look, don't reverse it

**There's no API that hands us Apple's look so we can reverse it, and we wouldn't want one.**

The iPhone look doesn't come from one filter. It comes from a stack of computational steps:

- merging several frames into one (Smart HDR, Deep Fusion)
- **local** tone mapping, which brightens shadows and pulls down skies one region at a time
- masks that pick out skin, sky and faces and process each differently
- sharpening and noise reduction
- on top of all that, the user's Photographic Style

Most of these steps act differently on different parts of the image, and they throw information away. Once they're baked into a HEIC there's no clean way to undo them. A single global curve can be inverted; local tone mapping can't, unless you have the per-pixel map that was used.

So we take the photo **before** Apple's look goes on, and then develop it ourselves:

| What you were picturing | What we actually do |
|---|---|
| Get Apple's filter preset through an API | Ask AVFoundation for the **RAW sensor data** instead of the finished photo |
| Reverse it | There's mostly nothing to reverse. Bayer RAW comes before the look. ProRAW stores Apple's local tone map as data in the DNG, and Core Image can switch it off (`localToneMapAmount = 0`). That's the one sanctioned "reverse." |
| Make it look like film | Run the RAW data through our own film model (section 3) |

(Core Image does still include Apple's old built-in filters, the `CIPhotoEffect*` family: Chrome, Fade, Instant, Noir and so on. They're global curves from the iOS 7 era, and they're exactly the "dated filter app" feel the brief wants to get away from. We're not using them.)

---

## 2. Capture paths

We check what each phone supports at runtime and pick the best path per device and lens.

| Path | Devices | What it is | Strengths | Weaknesses |
|---|---|---|---|---|
| **A · Bayer RAW** | Most rear cameras on recent iPhones. Usually not the front camera. Check `availableRawPhotoPixelFormatTypes` per lens. | One frame of raw sensor data, **12MP** for third-party apps (48MP sensors are binned) | Truly unprocessed. Soft and natural. The best base for film. | Noisy in low light, since it's a single frame with no merging |
| **B · ProRAW** | Pro models (iPhone 12 Pro and later), up to 48MP | A linear DNG built from several merged frames, plus Apple's tone map stored as metadata | Much cleaner in low light. We zero out Apple's tone map and boost. | Pro-only. Still uses Apple's noise reduction and frame merging. Bigger files. |
| **C · Processed fallback** | Everything else (front camera, lenses without RAW, failures) | HEIC with `photoQualityPrioritization = .speed`, the least processing on offer | Always works | Apple's tone mapping is baked in. We linearise it and use a gentler version of the stock. |

**Recommendation: shoot RAW plus a processed companion in a single capture** (`AVCapturePhotoSettings(rawPixelFormatType:processedFormat:)`). The companion is a safety net if the RAW develop fails, gives us an instant thumbnail for the contact sheet, and covers low light where single-frame RAW falls apart. We keep both until the roll is developed and the storage policy says otherwise.

**Low light** is where Path A struggles. Two things help:
1. **RAW 9 (iOS 27).** Core Image now has a Neural Engine demosaic and denoise step for DNGs. You turn it on through `CIRAWFilter.decoderVersion` after checking `supportedDecoderVersions`. It's built for exactly this weakness.
2. **Grain covers noise.** A film stock with real grain makes leftover sensor noise read as texture rather than error. Chroma noise (colour speckles) still has to be removed, because film doesn't have it.

Rule to test in spike 4: in bright scenes, use Bayer RAW. In dark scenes, use ProRAW where available, otherwise the processed companion with a darker-stock treatment.

---

## 3. The develop pipeline (why it'll look like film)

Steps run in this order, and **the order matters**:

```
RAW ─► 1 decode to scene-linear ─► 2 film white balance ─► 3 exposure/latitude
    ─► 4 halation (linear light) ─► 5 negative curves + layer crosstalk
    ─► 6 grain (in density) ─► 5b print curve ─► 7 optics ─► 8 output (SDR P3)
```

**1 · Decode to scene-linear.** `CIRAWFilter` with `boostAmount = 0` (no global curve), `localToneMapAmount = 0` (no Apple HDR look), `sharpnessAmount = 0`, our own noise settings, and RAW 9 where supported. We work in a wide-gamut linear space, where highlights above "white" survive. Steps 4 and 5 need those highlight values.

**2 · White balance the way film does it.** This is the biggest single reason phone photos look digital. The iPhone neutralises every light source. Film has a fixed balance (daylight around 5500K, tungsten around 3200K), so lamps stay warm, dusk stays blue, and neon stays strange. Each stock gets a native balance plus **partial adaptation**: we correct only part of the way, for example 50–70%, so some of the scene's colour cast stays. NIGHT 800 is tungsten-balanced, which is where its cool shadows come from.

**3 · Exposure and latitude.** Colour negative film loves extra exposure and rolls highlights off gently. Each stock gets a metering bias (roughly +0.3 to +0.7 EV for colour negative). The curve handles highlights, not HDR merging. Metering should feel centre-weighted, not like a face-HDR algorithm.

Built Dec 2 (`engine/Sources/FlickerDevelop/FilmExposure.swift`). The capture always shoots ⅓ stop under for highlight headroom, and the develop adds it back. The exposure dial is the film's exposure, not the capture's. The scene's brightness comes from each frame's EXIF (shutter, ISO, aperture, bias). The film imagines a simple camera (400 film, f/2.8, 1/30 s), which exposes properly down to about EV 5.9; below that the film is under by the shortfall, with a half-stop soft knee. Like a lab printing a thin negative, only 30% of the brightness change shows on film stocks. The rest becomes character. Under: more and coarser grain, milky lifted blacks, flatter shadows, weaker colour, a cool-green shadow cast on colour film. Over: finer grain, softer highlights, paler colour. Digi behaves like a small sensor: colour noise and smear when under, a harder clip when over. Guardrails, so low light never stops anyone shooting: brightness moves at most −¾ / +½ EV, the character stops at 3 stops under and 2 over, and the shutter never goes slower than 1/15 s. (Noah, Dec 2: "we want to slightly lean into mimicking what happens when you shoot film in low light settings, and how exposure plays with that. Yet, we also want to have strong guardrails that encourage more shooting".)

**4 · Halation.** Highlights above a threshold get a wide, multi-radius blur, tinted red-orange and added back mostly to the red channel. This reproduces light bouncing back through the film base, the glow around streetlights you see in CineStill-style night shots. It **only works properly from RAW**, because it needs to know how far past white a light really was.

**5 · The film model, in two stages, like the real thing.**
- Negative stage: convert to log exposure, then per-channel characteristic curves (toe, straight line, shoulder), then a crosstalk matrix between the colour layers. The crosstalk is where film's particular saturation and colour shifts come from.
- Print stage (5b): a print or scan curve gives the final S-curve, black level and warm/cool split.
- How we build it: tune the model offline in Python (the open-source **spektrafilm** project is the best public reference for modelling film from datasheets; check its licence before reusing code or data), then **bake each stock into a 3D LUT** applied on device with `CIColorCubeWithColorSpace`. A stock becomes a small versioned data file (LUT + grain/halation settings JSON), which matches the brief's "versioned stock pipeline."

**6 · Grain, done properly.** Grain is the most-judged detail and the easiest one to get cheap.
- It goes into the **negative, before the print curve**, so the curve shapes it the way real grain gets shaped. It isn't noise sprinkled on the final JPEG.
- Strength depends on brightness (strongest in midtones). In colour stocks each layer has its own grain, and blue is the coarsest.
- **Grain size is set relative to a 36×24mm frame, not to pixels.** A 12MP and a 48MP photo get the same grain, and a 1080px Instagram export does too.
- **Grain is rendered fresh at export resolution for social.** Shrinking a grainy 12MP image averages the grain away, and Instagram's compression crushes whatever's left. Every share card gets grain rendered at its own size.
- Method: a procedural model based on Newson et al. 2017, with the much faster analytical version from Zhang et al. 2023, or pre-rendered grain plates. Decide in spike 6.

**7 · Optics.** No sharpening. A very slight softening (film resolves less than an oversharpened phone), plus optional subtle vignetting. No fake dust, light leaks or date stamps by default, as the brief says.

**8 · Output.** SDR Display P3: HEIC in the archive, JPEG for export. Film is an SDR medium. In Photos, our images will look calmer next to HDR iPhone shots, and that's on brand.

---

## 4. The lab delay is a compute budget

This is where the ritual and the engineering line up. **No one sees a frame until reveal**, so:

- **Capture** only has to write the DNG and companion to disk atomically, save the metadata and fire a haptic. That makes it fast, and frames don't get lost.
- **Development** runs in the background (`BGProcessingTask`, ideally while charging overnight) with no time pressure. That buys us full-resolution grain, multi-radius halation and RAW 9 denoise, processing a live filter app could never afford.
- **Reveal** is already finished when the notification fires. If background time didn't come through, we render when the Lab opens, behind the reveal animation.

The brief says to avoid fake progress bars, and it's right. But developing really is happening during the wait, so a quiet "frames developed: 14/24" isn't a lie.

---

## 5. Speed: "about the moment"

If the moment is gone by the time the camera is ready, the product has failed. Targets: **lock screen to first shot under 1 s**, and shot to shot under 0.5 s.

- **LockedCameraCapture extension (iOS 18+).** Launch Flicker from the Lock Screen, Control Center or the Action button. Adopting it also lets the **Camera Control button** (iPhone 16 and later) launch Flicker, so the side button works like a film camera's shutter.
- **AVCaptureEventInteraction** makes the volume buttons and Camera Control fire the shutter.
- **Deferred Start (iOS 26+)** brings the session up faster. **`isResponsiveCaptureEnabled`** queues a shot taken while the camera is still starting. Fast capture prioritisation helps too.
- The shutter haptic fires on press, not when the photo finishes saving.

---

## 6. Viewfinder

The brief requires a live preview but doesn't say what it should look like. There are two options:
- **Neutral**, like a real film camera's viewfinder: you see the world and the stock reveals itself later. This is the purest version of the ritual.
- **Tinted**, a cheap real-time approximation of the stock (LUT only, no grain), so you can compose for the look.

This is a product decision. It's one of the questions.

---

## 7. What Apple and the market did this year

- **iOS 27 Photographic Styles 3 adds texture and grain controls** to Apple's own Camera, and iPhone 18 Pro gets Pro Controls (aperture, shutter, white balance). **Grain alone no longer sets anyone apart.** Ours has to be a whole stock (colour, tone, white balance, grain and halation behaving together) plus the ritual.
- **An iOS 27 beta bug applied the user's Photographic Style to third-party captures.** It was reportedly fixed in a later beta, and `.speed` avoided it. We need to confirm on the shipping OS that our processed companion comes out clean.
- **Shared and event disposable-camera apps are crowded** (FLIM, Disposable Life, Rolla, the roll, Once, Snapix, Scene). Shared rolls alone won't stand out. Image quality and the publication side are where Flicker can win.

---

## 8. Advanced panel (later, but plan for it now)

What can really be controlled on iPhone: **shutter speed, ISO, EV compensation, white balance in Kelvin, manual focus and lens choice.** **Aperture is fixed** on every iPhone except the iPhone 18 Pro's main (1x) camera, which third-party apps can control. Chromagraph added it in v1.3.0 (see doc 02). Apple's WWDC26 lab also said manual exposure is only fully respected for speed-prioritised captures. That suits us, since Bayer RAW is single-frame anyway.

Framing it in film language keeps the ritual: **push/pull (+1/+2)**, a shutter-speed dial, exposure lock, a "Sunny 16" mode. Settings are chosen before the shot, and results stay hidden.

**Architecture now:** every capture goes through a single `CaptureSettings` value from day one, so the panel is a UI addition later, not a rewrite.

---

## 9. Tooling: tune on the Mac, ship the same code

- **One Swift package (`FlickerDevelop`)** holds the whole develop pipeline. The iOS app and a small **Mac "Look Lab"** app with sliders both use it, so what you tune on the Mac is exactly what ships.
- A **30-scene reference set**, shot in RAW and with the native Camera at the same moment: daylight, golden hour, overcast, tungsten interior, mixed light, neon night, flash at a party, several skin tones, greenery, sky. Every stock change gets rendered against all 30. The same set becomes the "native vs Flicker" marketing content.

---

## 10. Week-1 spikes (answer on real phones)

1. **RAW availability** on each test phone: every lens, front camera, flash together with RAW.
2. **iOS 27:** confirm no Photographic Style ends up on our processed companion.
3. **RAW 9:** does it accept our Bayer DNGs, and how do quality and render time look on older phones?
4. **Low light:** Bayer RAW + RAW 9 vs ProRAW vs processed `.balanced`. Set the switching rule.
5. **Background development:** how reliable is `BGProcessingTask`, and does the fallback render on Lab-open work?
6. **Grain survives Instagram** at 1080×1350 and 1080×1920.

---

## 11. Flags

- **"Flicker" is one letter away from Flickr**, a major photo-sharing service. That's a trademark and App Store search problem for a photo app, so settle the name before marketing.
- **"GOLD 400" is very close to Kodak Gold**, a real film product, so it's a trademark risk. Rename it or get it cleared. Clear the other names too before marketing.
- **App Store holiday review pause:** Apple usually pauses review for new submissions around 23–27 December (confirm this year's dates). A December launch needs to be submitted with buffer before then.

---

## Sources

- Halide, Process Zero: https://lux.camera/introducing-process-zero-for-iphone · manual: https://www.lux.camera/process-zero-manual
- Apple, About Apple ProRAW: https://support.apple.com/en-us/119916
- Apple, CIRAWFilter `boostAmount`: https://developer.apple.com/documentation/coreimage/cirawfilter/boostamount
- Apple forums, `linearSpaceFilter`: https://developer.apple.com/forums/thread/746573
- WWDC26 305, Enhance RAW image processing with Core Image (RAW 9): https://wwdc.ai/2026/305
- WWDC26 304, Implement high resolution photo capture: https://developer.apple.com/videos/play/wwdc2026/304/
- WWDC26 camera lab Q&A (third-party write-up): https://antongubarenko.substack.com/p/wwdc26-camera-and-photo-technologies
- Responsive capture / Deferred Start write-up: https://blakecrosley.com/blog/responsive-camera-app-ios-27
- Apple forums, iOS 27 styles bug: https://developer.apple.com/forums/thread/837436
- iOS 27 Camera features: https://9to5mac.com/2026/09/15/ios-27-gives-camera-app-on-iphone-three-powerful-new-features/ · https://www.imaging-resource.com/news/apple-ios-27-adds-new-camera-and-photo-editing-features/
- LockedCameraCapture: https://developer.apple.com/documentation/lockedcameracapture · WWDC24 10204: https://developer.apple.com/videos/play/wwdc2024/10204/
- Camera Control: https://developer.apple.com/documentation/avfoundation/enhancing-your-app-experience-with-the-camera-control
- spektrafilm (formerly agx-emulsion): https://github.com/andreavolpato/spektrafilm · thread: https://discuss.pixls.us/t/spectral-film-simulations-from-scratch/48209
- Newson et al., Realistic Film Grain Rendering (IPOL 2017): https://www.ipol.im/pub/art/2017/192
- Zhang et al., Film Grain Rendering and Parameter Estimation (ACM TOG 2023): https://doi.org/10.1145/3592127
- 2026 shared-camera apps: https://apps.apple.com/us/app/flim-disposable-camera/id6786079629 · https://apps.apple.com/us/app/disposable-life-shared-camera/id6757942282 · https://apps.apple.com/us/app/the-roll-shared-camera/id6760239952 · https://apps.apple.com/us/app/once-disposable-camera-event/id6754265953

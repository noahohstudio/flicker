# Flecker v1: what we're building

v0.1 · 1 Dec 2026 · built from your founder-questions answers

**In one line:** a free camera with three film stocks, a 12-frame weekly roll and a weekly reveal. It isn't a social app. The only thing that leaves the phone is an optional submission to the weekly editorial.

**Slogan candidate (yours):** Take photos that matter.

---

## 1. Decisions you've made

These are locked unless you change them.

| Topic | Decision |
|---|---|
| Camera | Rear main camera only. No lens choice, no front camera. |
| Roll | Two rolls of 12 a week, each with its own film, chosen before its first frame (Noah, 5 December: "let's give them a pair of 12"). It started as one roll of 12. |
| Mistakes | No retakes. A photo can be deleted from Flecker; the copy in the camera roll stays, and Flecker only ever asks to add photos (Noah, 6 December: "Delete from Flecker only"). It used to be no deleting at all, as on film. |
| Editing | None, ever. Everything is chosen before the shot. |
| Originals | Not given to users. The developed photo is the photo. |
| Viewfinder | The plain scene, with no hint of the film; the film shows only on Monday (Noah, 6 December: "The plain scene"). |
| Place | Flecker asks for location once, at the first frame. Each photo keeps where it was taken, shown in its details and written into the camera roll copy with the time (Noah, 6 December: "Ask at the first frame"). |
| Social | None in the app: no profiles, no feed. A library, saving to the camera roll, and an optional weekly submission. Community lives on Instagram and TikTok. |
| Money | Free app. At launch only consumables, mainly "one more roll" (~$2), kept out of the way. No subscription at launch. |
| Pro controls | Later, before the shot only. Shutter speed first, maybe f-stop. Everything else (ISO, white balance, focus) is handled for you. |
| Name | Flecker, the working name chosen 4 December (Noah: "I'm honestly fine with staying with Flecker then"). On the App Store it's Flecker: Analog Film Camera, with the subtitle "Two rolls a week, ready Monday" (the name, Noah, 4 December: "Lets go with B, so that the buzzwords stand out"; the subtitle, Noah, 5 December: "Two rolls", choosing B). |
| Feel | A photo book or gallery: a clean serif, almost no UI, the photos breathe. |
| Shipping | TestFlight first, then the App Store after one roll cycle, aiming for two weeks. |
| Building | You design and direct; I write all the code. |

---

## 2. The weekly clock (decided 1 Dec 2026: Monday is Lab Day)

Your answers described two versions: a Monday develop, and a Saturday reveal with Sunday for picking. We chose to put everything on one day so the clock teaches itself:

> **Every Monday your photos arrive, your new roll loads, and the winners are announced.**

| When | What happens |
|---|---|
| **Monday, 8 am local** | Lab Day. Last week's roll develops for everyone at once. A fresh 12-frame roll loads. Last week's top three go up. |
| Mon → Sun | Shoot. Saturday and Sunday come at the end of the roll, so frames run out exactly when people go out. That's the natural, non-pushy moment for "one more roll." |
| Mon → Thu | Send 1 to 3 photos from the rolls that just arrived (Noah, 5 December: "lets do 1-3 per week"). The limit is per person and holds whatever you buy, so a bought roll never adds an entry. A roll developed early counts toward the same three. The three can come from any roll, a bought one included (Noah, 5 December: "Yes, any roll"); Apple's rules allow it, since entry is free and capped and picks are made on merit. Nothing about choosing or sending may suggest that buying a roll or developing early improves anyone's chances. How choosing and sending looks is the Sending piece on the desk (Sending v1: A in the roll, B three places, C the contact sheet). Submissions close Thursday at 11:59 pm ET. |
| Fri → Sun | You pick the top three. |
| Next Monday | Winners announced, alongside everyone's new reveal. |

**Why Monday rather than Saturday:**
- With a Saturday reveal, the new roll starts on the weekend and runs out mid-week, when nobody needs more. That's weaker for the extra-roll moment.
- Monday turns the worst day of the week into a treat.
- Weekend photos come back fastest, in one or two days.

**The trade-off:** a photo taken on a Monday waits a full week. That's the ritual.

**Open, for you to decide:**
- Do unused frames carry over when the roll goes to the lab? (Film says no.)
- Can you switch stocks mid-roll? (Film says no: one roll, one stock.)

---

## 3. The three stocks (working names)

| | **Blush** | **Mono** | **Color** |
|---|---|---|---|
| Look | Everyday colour. Warm, gentle saturation, glowing highlights, fine visible grain, medium-soft contrast | Black and white. Soft, glowing, grainy, lower contrast, a warm-toned print | 2000s digicam. Punchy and vivid, crisp, little grain, no glow |
| For | The everyday documentarian: walks, friends, dinners, golden hour | The quiet observer: people, moments, night, mood | Nights out and colour; flash later |
| Real-world north star | Kodak Portra 400 (skin, latitude) leaning toward Kodak Gold 200 (warmth) | Ilford HP5 Plus (soft, glowy) with Kodak Tri-X grit, on warm fibre paper | Early-2000s CCD compacts (Canon PowerShot/IXUS, Sony Cyber-shot) |
| Your references | 01, 03, 05, 07, 08, 10 | 04, 06, 09 | (none yet; send some) |
| Status | v2: close. Warm, soft, right direction | v2: better contrast. Needs deeper blacks and more glow | v2: crisp, but runs skin too hot under warm light. Needs skin protection |

**What I took from your reference notes:**
- Light that bleeds and glows into the background (01, 08). That's **halation and glow**, already in the engine.
- Grain you can feel but that doesn't overpower (05, 06). Grain is **sized to the frame** and strongest in the midtones.
- Colour that's "not too punchy, just enough vibrance" (07, 10). That's **lower saturation in linear light, warmth from fixed film white balance**, not a saturation slider.
- Lower contrast for B&W that still holds deep blacks (06, 09). That's a **soft shoulder with a firm toe**.
- Motion (10) needs slower shutter speeds, which belongs to the later pro panel.

The first contact sheets are in `lab/v2/`. **They were developed from Apple's processed photos**, the fallback path. The real RAW path will be cleaner and have more highlight latitude, and needs our capture app on your phone.

---

## 4. Screens (as little UI as possible)

1. **Camera:** full-bleed viewfinder, the shutter, frames left ("7 of 12"), the stock's name, days until Lab Day. Nothing else. The Camera Control and volume buttons also fire the shutter, and Flecker can launch from the Lock Screen.
2. **Load a roll:** on Monday, or after buying one more, pick one of three stocks. It's fixed for that roll.
3. **Lab:** what's developing, the countdown to Monday, and (tucked away) one more roll.
4. **Reveal:** Monday's moment. The contact sheet of 12, tap to see each photo, save all to the camera roll (maybe automatic).
5. **Library:** past rolls as contact sheets, week by week.
6. **Submit:** pick one photo, add your handle, give consent, send.
7. **First run:** three screens that teach the Monday clock.
8. **Settings:** the bare minimum.

---

## 5. Engineering

| Part | What it does | Status |
|---|---|---|
| **Develop engine** (`engine/`, Swift + Core Image) | RAW or processed photo → scene-linear light → halation and glow → film LUT (exposure, film white balance, dye crosstalk, per-channel negative-and-print curve, print toning) → softness or sharpness → grain sized to the frame → finished photo. The same code runs on the iPhone and on the Mac. | **v0 built and running** on the Mac and the phone. RAW path verified on the first iPhone 17 roll (Dec 2): highlights hold. **Exposure model** (Dec 2, `FilmExposure.swift`): the capture bias is undone, and the film exposure chosen at capture and dim light show as film would (grain, milky blacks, flatter shadows when under; finer grain and paler colour when over), within guardrails. See `design/engine/exposure.html`. **RAW decode fixed** (Dec 2): it now keeps highlights up to about 2.3 stops above white; before, Core Image clipped it at white. **Skin protection** available per stock. A v3 round of all three stocks is up on the desk for Noah to choose (`lab/v5`). |
| **Look Lab** (`flicker-develop`) | Develops any photo into every stock and lays them side by side, so we can tune quickly. | **Working.** Next: a slider version. |
| **Capture** (AVFoundation) | Rear main camera. Bayer RAW (12MP on iPhone 17) plus a processed safety copy. Responsive, zero-lag capture. Frames written to disk atomically, so none are lost. Volume buttons and Camera Control fire the shutter. Every frame captured at −⅓ EV for highlight headroom (undone in the develop); the shutter never goes slower than 1/15 s. The exposure dial is the film's exposure and never changes the capture. Lock-screen extension later. | **Built in Flicker Lab** (`app/`) and running on Noah's iPhone 17 since Dec 2. Exposure guardrails added Dec 2 |
| **Flicker Lab** (prototype) | Shoots RAW + HEIC, develops at once (no Monday wait), live sliders for every number in a stock, hold to see Apple's photo, save to Photos, copy the tuned stock as JSON, share the RAW to the Mac. A meter line on the camera shows the scene's light; each frame shows its film exposure and low light, with a film exposure slider and a switch for the model. | **On Noah's iPhone 17.** First roll of 10 frames pulled Dec 2. Exposure model added Dec 2 |
| **Roll and clock** (`engine/Sources/FlickerRoll`) | The Monday Lab Day clock (local 8 am; submissions close Thursday 11:59 pm ET), and rolls and frames with their states. Notifications come later, in the app. | **Clock and roll model built and tested** across time zones and daylight-saving changes |
| **Background development** | Frames develop overnight before Monday, hidden until the reveal. The wait pays for heavy, high-quality processing. | Next |
| **Library and export** | Contact sheets; save to Photos. | Next |
| **Store** (StoreKit 2) | One consumable, "one more roll." Event codes later (see the backlog). | Week 2 |
| **Submissions** | A tiny backend or a simple form at first; you curate by hand. | Week 2 |

Everything runs on the phone except submissions.

---

## 6. Timeline

| Day | Goal |
|---|---|
| **Tue 1 Dec** | Plan, engine v0, first three stocks. Monday clock. Desk with the flows and three UI directions. Flicker Lab prototype built. ✅ |
| **Wed 2 Dec** | Xcode installed. App skeleton plus capture engine, first build on your iPhone 17 (free with your Apple ID). **First real RAW shots, then stock tuning on RAW.** |
| **Thu 3 Dec** | Roll, clock, Lab and reveal flow. Background development. Save to Photos. |
| **Fri 4 Dec** | Polish. Developer Program approved. **TestFlight build** for you and friends. |
| 5–13 Dec | Founding testers shoot. Stocks tuned from their shots. One-more-roll purchase and submissions. |
| **Mon 14 Dec** | First Lab Day for testers. |
| ~15–18 Dec | App Store submission, ahead of Apple's usual holiday review pause (around 23–27 Dec; confirm the dates). |

---

## 7. What I need from you

1. **Install Xcode** from the Mac App Store. It's free but large; you have about 50 GB free, and Xcode plus the iOS platform takes roughly 20–30 GB. Open it once and add your Apple ID under Settings → Accounts. That alone lets me put builds on your iPhone 17 for free (they re-sign every 7 days).
2. **Join the Apple Developer Program ($99) by Wednesday** if you want TestFlight on Friday; approval can take a day or two.
3. **React to the `lab/v2` contact sheets:** what feels off in each stock.
4. **Decide** the two open clock questions in section 2.
5. **Send Digi references** (2000s digicam photos you love).

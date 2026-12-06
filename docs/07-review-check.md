# App Store review check

December 6, 2026, 1:40 pm. We couldn't submit today: the store app now exists and passes most of the build checks,
but there's still no developer account (the passport step was turned down on December 5 and Apple's support case is
open), so no App Store record, no purchases and no review, and the pre-order can open only after App Review approves a
first build.

Counts: 23 pass, 0 fail, 17 not yet, 5 unknown. The third check; the second was December 5, 3 pm.

How to read it: this is the first check of the store app, `app/Flicker.xcodeproj` (target and folder `Flicker`,
display name Flecker), built on December 6 from the chosen pieces. The code is judged from that target now, not from
Flicker Lab. The rest is judged through the plan (`docs/03`, `04`, `06`), the privacy draft and the weekly page rules
draft. A Fail is something that exists today and is wrong in a way that would stop review or the upload. Not yet is
something not built or not decided. Unknown needs a fact or a decision we don't have.

---

## What changed since the last check

Since December 5, 3 pm, these moved: the new store app in `app/Flicker/` and `app/Flicker.xcodeproj` (newest file the
app icon, December 6, 1:05 pm), `engine/Sources/FlickerRoll/Roll.swift`, `design/ui/send.html`,
`design/workshops/store/index.html` (round 2 of the subtitle), `docs/03`, `04`, `05`, `06`, `docs/privacy-policy.md`
(now v0.2), the new `docs/weekly-page-rules.md`, and `marketing/facts.md` and `marketing/brand.md`. The desk's rev moved
too.

- **All three fails are gone**, since the store app is what ships:
  - **New pass: the privacy manifest** (old Fail 1). `app/Flicker/PrivacyInfo.xcprivacy` declares no tracking, no
    tracking domains, no collected data, and UserDefaults with reason CA92.1. It's in the built app
    (`app/build-flecker/Build/Products/Internal-iphoneos/Flicker.app/PrivacyInfo.xcprivacy`). A grep of `app/Flicker/`
    and `engine/Sources/` finds UserDefaults (`SettingsScreen.swift`, lines 10, 40 and 41; `Rolls.swift`, lines 97,
    330 and 336, inside `#if INTERNAL`) and no other required reason API: no file timestamps, boot time, disk space or
    keyboard calls. `Darkroom.swift` line 87 sets a Photos asset's creation date, which isn't on Apple's list.
  - **New pass: a privacy policy inside the app** (old Fail 2). Settings has a Privacy policy row
    (`SettingsScreen.swift`, line 86) that opens the policy on a page of its own. The text is `docs/privacy-policy.md`,
    carried in the app through a link in `app/Flicker/Pages/`; the built app holds a real copy of the file, not a
    broken link.
  - **New pass: no typed price in the store app** (old Fail 3). There are no purchases in the store app yet and no
    "$" figure in its Swift. The design pages still carry $1.99 as a US stand-in (`design/ui/buy.js`, line 20;
    `design/ui/purchases.html`, lines 43, 66 and 77), and the camera's Out of film still links to the parked
    `design/b/more.html` outside Play (`design/ui/camera.html`, lines 206 and 212). That's fine on the desk; when the
    purchases join the store app, the price comes from StoreKit's `Product.displayPrice`.
- **Other new passes**: the bundle ID is decided and set (`com.noaoh.flecker` for Release, `.dev` for Debug and
  Internal); the display name is Flecker; the app icon is in the asset catalog at 1024 by 1024 with no transparency;
  `ITSAppUsesNonExemptEncryption` is NO; nothing hidden reaches Release (the clock control is `#if INTERNAL`, no
  launch arguments, no Files sharing); location is decided, asked at the first frame and disclosed (old Unknown 5);
  the RAW is deleted once a photo develops, as the policy says; the subtitle is now "Two rolls a week, ready Monday",
  30 of 30.
- **No new fails.**
- **New not yet: settings rows that do nothing.** The Lab Day notification switch, Restore purchases and About
  Flecker are in the store app but don't work yet (Not yet 6), and the Weekly page rules row shows rules for a page
  the app doesn't have (Not yet 7).
- **The developer account is blocked, not just not started.** On December 5 the Apple Developer app turned down the
  Canadian passport; support case 103034821105 is open (`docs/06-technicals.md`, Where we stand).
- **Apple: no guideline change.** The guidelines still read last updated October 16, 2026, and the upcoming
  requirements page has nothing new. One news item since the last check bears on us: "Upcoming: New age rating
  content descriptors in App Store Connect" (November 2, 2026), not read in full [?] (Unknown 3).
- The desk's Review check piece was not flagged: no new fail and no Apple change that touches Flecker.

**Apple's side, as of today:**

- The App Review Guidelines were last updated October 16, 2026. As recorded on December 4, three of those changes
  touch us: 1.2 (user-generated content, the weekly page), 2.3.14 (no "specific or discounted pricing information" in
  creative assets) and 2.5.19 ("Don't include any hidden, dormant, or undocumented features in your app").
- Upload rules in force: since April 28, 2026, "Apps uploaded to App Store Connect must be built with Xcode 26 or
  later using an SDK for iOS 26"; since September 9, 2026, apps "must target iOS 13 or later"; since May 1, 2024,
  "You'll need to include approved reasons for the listed APIs used by your app's code"; since January 31, 2026, the
  new age rating questions apply.
- Nothing on the upcoming requirements page has a date between now and March 2027, so nothing new lands before our
  submission target of about December 18. Apple's holiday review pause isn't posted there [?].

---

## Fails

None.

---

## Not yet, in the order they block the pre-order

1. **Join the Apple Developer Program.** Blocked: the passport was turned down on December 5, and Apple's support
   case 103034821105 is waiting on their reply (`docs/06`). Nothing else on Apple's side can start until Apple clears
   it. Who: Noah.
2. **The Paid Apps agreement, tax and banking**, the same day Apple clears the account. Without them nothing can be
   sold, not even in sandbox. Who: Noah, with Claude talking through it.
3. **The App Store record**, which reserves "Flecker: Analog Film Camera" and registers `com.noaoh.flecker`. Who:
   Together.
4. **Release signing on the paid team.** Release has `DEVELOPMENT_TEAM = ""` (`project.pbxproj`, line 281) and the
   real bundle ID (line 300); Debug and Internal use the free team and `com.noaoh.flecker.dev` (lines 209, 228, 245
   and 264). That's right until the account exists; then Release gets the paid team. Who: Claude.
5. **The two purchases in the store app.** No StoreKit code yet (`FlickerApp.swift`: "purchases, sending, settings
   and first run join as they're chosen"). Before they're built, the words must say exactly what each does with two
   rolls: whether One more roll adds a third roll, and whether Develop early takes one roll or every roll. Both are
   stand-ins until decided (CLAUDE.md). The price comes from `Product.displayPrice`. Who: Noah decides, Claude builds.
6. **Settings rows that do nothing.** In the store app today:
   - Lab Day notification shows On (`SettingsScreen.swift`, line 82), but the app has no notification code: it never
     asks permission and never schedules anything (no `UNUserNotificationCenter` in `app/Flicker/`). The policy shown
     in the app says notifications tell you when photos arrive (`docs/privacy-policy.md`, line 77). When it's built,
     the notification is local, and asked for in context, not at first launch.
   - Restore purchases has no action (line 85). With consumables only, there's nothing to restore, so it either goes
     or really calls StoreKit.
   - About Flecker shows the version and opens nothing (line 89). That's fine as a plain line.
   A reviewer tapping a switch or row that does nothing is a likely rejection under 2.1, App Completeness [?: exact
   words not reread]. Who: Together.
7. **The weekly page, and its official rules.** Settings already has a Weekly page rules row (line 87), and the draft
   (`docs/weekly-page-rules.md`) says what 5.3.2 asks: "Apple is not a sponsor of the weekly page and is not involved
   in it in any way", and "No purchase is necessary to enter or win". But the store app has no weekly page yet, and
   the draft has `[?]` for the sponsor's name, address and email, who picks, how many, the youngest age and the
   prize. Before submitting, either the weekly page joins with final rules, or the row waits for it. A lawyer reads
   the rules (`docs/04`, part 2). Who: Claude drafts, Noah chooses, then a lawyer.
8. **A domain, and the privacy policy and support pages on it.** App Store Connect needs a privacy policy URL, and
   5.1.1(i) asks for the link "in the App Store Connect metadata field and within the app". The page on the site and
   the copy in the app should be the same text. No domain yet. Who: Noah buys, Claude builds.
9. **The final privacy policy.** v0.2 still has `[?]` for the date, who we are, the address, the email, the retention
   days, the backup days, the hosting provider and the server's country (lines 12, 23, 88, 90, 112, 131 and 140), and
   the app shows those `[?]` to anyone who opens it. It also promises things the store app doesn't have: "Delete
   everything" in Flecker's settings (line 100) and withdrawing a sent photo in the app (line 104). Where it overlaps
   the app, it matches: photos kept on the phone, saved to Photos with time and place unless turned off, the RAW
   deleted once developed (`Rolls.swift`, lines 229 and 230), place names from Apple's map service when details open
   (`PhotoScreen.swift`, line 230), no iCloud switch. Who: Together, then a lawyer.
10. **The App privacy label.** Fills in from the final policy. As built today, nothing reaches us, so it would read
    Data Not Collected; the weekly page and purchase records change that (Unknown 4). Who: Together.
11. **The two purchases in App Store Connect**: One more roll and Develop early, consumable, submitted with the first
    build. Who: Together.
12. **The App Store page.** Screenshots from the real app (2.3.3: "Screenshots should show the app in use"), now
    possible from the store app; a description that says only what `marketing/facts.md` supports (no draft yet); no
    price in any creative asset (2.3.14); the support and marketing links. Who: Claude drafts, Noah chooses.
13. **The review notes.** Not drafted. They should cover Lab Day, both purchases, how to see a reveal with Develop
    early, location asked at the first frame, and that there's no login. Who: Claude.
14. **Develop early in sandbox**, so the reviewer can see a reveal without waiting for Monday. The store app's clock
    control is Internal only, rightly, so Develop early is the reviewer's only way in. Who: Claude.
15. **Try the store build on an iPad** in compatibility mode before submitting (2.4.1: "iPhone apps should run on iPad
    whenever possible"). Who: Claude.
16. **Submit, approval, then publish the pre-order.** Apple: "Once your app has been submitted and reviewed by App
    Review, you can publish your pre-order", and a brand-new app's release day is "2 to 180 days after the pre-order
    is published". Who: Together.
17. **A release date we can keep.** Apple: "people who pre-order your app aren't notified by Apple of date changes or
    if you remove the pre-order from the App Store". Who: Noah.

---

## Unknown

1. **Does a roll someone paid for ever run out?** Rule 3.1.1: purchased credits "may not expire, and you should make
   sure you have a restore mechanism". Question 3 in `docs/04`, part 6 (paid frames not shot by Monday) is still
   open, and so is question 1 (frames left when developing early). If unshot paid frames carry over, this passes.
   Who: Noah.
2. **Where the weekly page lives** (question 6). If other people's photos show inside the app, rule 1.2 applies in
   full: "To prevent abuse, such apps must include:" a filter, a way to report with timely responses, a way to block,
   and published contact information. The rules draft names "Flecker's Instagram and TikTok" and "the weekly page
   [?]". Who: Noah.
3. **The age rating.** The questionnaire asks about social features, so the answer turns on the weekly page, and
   both drafts say 13 or older [?] (`docs/privacy-policy.md`, line 119; `docs/weekly-page-rules.md`, line 39). Apple
   also announced new age rating content descriptors on November 2, 2026; what they ask isn't read yet. Needed: the
   weekly page decision, and a reading of that announcement. Who: Together.
4. **Purchase records: the policy and the plan disagree.** The policy says "We receive Apple's record that a purchase
   happened (what was bought, when, and a transaction number)" (line 59). The plan says "The phone checks each
   purchase with Apple" (`docs/04`, line 24) and "Purchases are checked on the phone, so there's nothing to store there
   either" (line 179). Needed: whether anything of ours receives transactions; then the policy and the label agree.
   Who: Claude proposes, Noah decides.
5. **Trademarks.** Unchanged: no FLECKER mark in the US search; the UK and EU registers not searched; FLICKR is a live
   US mark one letter away; two apps by Flecker LTD are on the store (`docs/06`). Needed before the record is made.
   Who: Noah, or a lawyer.

---

## Pass

1. **Xcode and SDK.** Xcode 27.2 (27B52) with the iOS 27.2 SDK (`xcodebuild -version`); Apple requires Xcode 26 or
   later with an iOS 26 SDK. Deployment target iOS 26.0 (`project.pbxproj`, lines 153, 173, 194, 222, 258 and 294);
   Apple requires iOS 13 or later.
2. **Bundle ID.** Decided (Noah, December 6: "com.noaoh.flecker") and set for Release; `.dev` for the free-team
   builds, so the real ID isn't claimed early. New.
3. **Display name.** `CFBundleDisplayName = Flecker` in every configuration. New.
4. **App icon.** `Assets.xcassets/AppIcon.appiconset/flecker-icon-1024.png`, 1024 by 1024, no alpha channel, as a
   single universal size. It's Noah's own Mono frame (the tree, v18 C), so no question of a generated image. New.
5. **Launch screen.** Generated (`UILaunchScreen_Generation = YES`).
6. **Device family.** iPhone only (`TARGETED_DEVICE_FAMILY = 1`, `SUPPORTS_MACCATALYST = NO`, portrait only).
7. **Export compliance.** `ITSAppUsesNonExemptEncryption = NO` in every configuration (lines 213, 249 and 285). New.
8. **Privacy manifest.** Present, in the built app, matching the code (above). New.
9. **No private APIs, no third-party code.** Apple's frameworks plus the local `engine` package and the EB Garamond
   font, with its licence (`Fonts/OFL.txt`).
10. **Nothing hidden in Release** (2.5.19). The clock control and its saved offset are `#if INTERNAL` only
    (`InternalControls.swift`; `Rolls.swift`, lines 96 and 327), and Release doesn't set INTERNAL (lines 156 and 175
    are Debug and Internal). No launch arguments, no Files sharing, no tuning screens. New.
11. **Background developing.** `BGTaskSchedulerPermittedIdentifiers` and the `processing` background mode are
    declared (`Flicker-Info.plist`), the task asks for power, and it does only what it says: develops frames while
    charging. New.
12. **Camera.** "Flecker uses the camera to take your photos. They develop like film and arrive on Monday." Specific
    and honest; iOS's camera indicator covers 2.5.14's "clear visual and/or audible indication".
13. **Photos, add only.** `NSPhotoLibraryAddUsageDescription` and `requestAuthorization(for: .addOnly)`
    (`Darkroom.swift`, line 74); no full-library key.
14. **Location.** "Flecker notes where each photo is taken, to show the place in its details and in your camera
    roll." When In Use only, asked once after the first frame (`CameraScreen.swift`, line 376; Noah, December 6: "Ask
    at the first frame"), and everything works without it. The policy says so, and says place names go to Apple's map
    service (lines 33, 34 and 43 to 47). New.
15. **The privacy policy inside the app** (5.1.1(i)). A settings row opens it. New. The text itself is Not yet 9.
16. **No accounts.** None in the app or the plan, so 5.1.1(v)'s account deletion doesn't apply.
17. **No typed price in the store app.** New. The price joins from StoreKit with the purchases.
18. **Paid features never depend on a permission.** The policy: "Purchases work the same whether you say yes or no
    to any of these" (line 79). Holds as long as the purchases are built that way.
19. **Vouchers.** Free in-app vouchers may run out after a week; event vouchers are Apple's offer codes, never our own
    (`docs/backlog.md`).
20. **Notifications aren't for marketing.** The only planned one is Lab Day, so 4.5.4's opt-in for promotions isn't
    needed.
21. **Name, subtitle and keywords.** "Flecker: Analog Film Camera", 27 of 30; "Two rolls a week, ready Monday", 30 of
    30, new since December 5; keywords `grain,roll,35mm,disposable,vintage,retro,lab,weekly,photo,slow,nostalgia`, 72 of
    100 (`design/workshops/store/index.html`, line 153). No other app's name, no film brand.
22. **The weekly page stays a contest, not a lottery.** Free to enter, picked by people on merit after Thursday's
    window, 1 to 3 photos a person whatever they buy (`docs/weekly-page-rules.md`, lines 44 to 56). The rules say "No
    purchase is necessary to enter or win" and "Nothing is picked by chance".
23. **Marketing claims.** `marketing/days/` still holds only December 4's research, with no `script.md` or
    `caption.md`. `marketing/facts.md` says "Not live. No App Store record yet [?]" under The pre-order (line 82), and
    keeps the rule that no post ties a purchase to being picked (line 62). The $1.99 in facts (line 39) must never reach
    an App Store asset (2.3.14).

---

## Sources

Read December 6, 2026:

- App Review Guidelines, last updated October 16, 2026: https://developer.apple.com/app-store/review/guidelines/
  (read verbatim for 1.2, 2.3.7, 2.4.1, 2.5.14, 3.1.1 and 4.5.4; the date and 5.1.1 and 5.3 through a fetched
  summary, which agrees with December 4's verbatim reading)
- Apple developer news: https://developer.apple.com/news/ (items since October 16, 2026; the November 2 age rating
  item listed, not opened)
- Upcoming requirements, no entry dated after September 9, 2026: https://developer.apple.com/news/upcoming-requirements/

Read December 4, 2026, and not reread, since nothing on Apple's side changed:

- App Review Guidelines: 2.1, 2.3.3, 2.3.8, 2.3.14, 2.5.19, 5.1.1, 5.2.1, 5.2.2, 5.3
- What changed on October 16, 2026: https://developer.apple.com/news/?id=92th7e5i
- Describing use of required reason API:
  https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api
- Offering apps and games for pre-order: https://developer.apple.com/app-store/pre-orders/
- App information and platform version information in App Store Connect help
- Overview of export compliance:
  https://developer.apple.com/help/app-store-connect/manage-app-information/overview-of-export-compliance

Not checked this time: Apple's holiday review pause dates [?]; the November 2 age rating descriptors [?]; whether
App Review tests iPhone-only apps on an iPad [?].

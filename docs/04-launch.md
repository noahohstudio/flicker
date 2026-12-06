# Flecker: getting to the App Store

v0.1 · 4 December 2026 · from Noah's notes in chat of 4 December

Five parts: the two purchases, submitting to the weekly page, your developer account, Apple's review rules, and where
the photos live. The privacy policy draft is its own file, `docs/privacy-policy.md`. Questions only you can answer are
at the end, and on the desk as Waiting on you tasks.

This is a plan, not legal or tax advice. A lawyer should read the privacy policy and terms before launch.

---

## 1. Money: two purchases, $1.99 each

| Purchase | When it shows | What it does |
|---|---|---|
| **One more roll** | Out of film ("Need one more roll?") and the library's "Out of film? One more roll" | Uses your voucher if you have one. If you don't, Apple's purchase sheet shows $1.99 and loads 12 more frames. |
| **Develop early** | Tap the countdown in the library ("Develops in 3 days and 7 hours") | Apple's purchase sheet shows $1.99, and the roll develops now. |

In your words (Noah, 4 December): "$1.99 should be the price of a film, a new film roll" and "If you click the
developing countdown timer as it's going, maybe there's an option where you can pay to what, again, $1.99 to develop
your film early".

**How it's built:** two consumable in-app purchases (StoreKit 2). The phone checks each purchase with Apple, so
neither needs a server of ours. Apple's rule 3.1.1 says digital goods must be sold through in-app purchase, so there's
no other way to take the money inside the app.

**What you keep:** on a US sale at $1.99, about $1.69 at the 15% Small Business rate, against about $1.39 at the
standard 30%. Other countries have their own prices and taxes, so the amount differs there.

**Apple's rules that shape these two:**

- **A roll someone paid for can't run out.** Rule 3.1.1: "Any credits or in-game currencies purchased via in-app
  purchase may not expire". A free voucher can still run out a week after it's given. A bought roll can't, so frames
  someone paid for and hasn't shot by Monday should carry over, not vanish. This needs your decision (question 3).
- **Vouchers can't be Flecker's own codes.** Rule 3.1.1 doesn't allow apps to unlock content with their own codes or
  QR codes. A voucher Flecker gives you inside the app is fine. A voucher handed out at an event has to be one of
  Apple's offer codes (already in `docs/backlog.md`, Event tokens).
- **No restore button is needed for these.** Consumables are used up, and rule 3.1.1 asks for a restore mechanism
  only for purchases that can be restored. "Restore purchases" in the library's settings can go until there's
  something to restore.
- **Purchases can't depend on permissions.** Rule 5.1.1(ii): paid features must work even if someone says no to
  location, for example.
- **The reviewer needs to be told.** Rule 2.1 asks for non-obvious features and purchases to be explained in the
  review notes. Reviewers can't wait until Monday, but Develop early solves that: in Apple's test environment
  purchases are free, so the reviewer can develop a roll and see the reveal.

**With two rolls a week** (Noah, December 5: "let's give them a pair of 12"), checked December 5:

- **Both purchases still work as they are.** Each stays a consumable at $1.99, checked on the phone. Two answers,
  open in the Product session, change what each one says it does, so the wording waits on them:
  - **One more roll:** does it add a third roll (the stand-in in Play), or refill one of the two?
  - **Develop early:** does it develop the roll you're on, or every roll (the stand-in)? If every roll, say what
    happens to a roll with no frames on it yet.
- **The names and IDs in App Store Connect.** Each purchase gets an ID that can never change, a name and a line
  people see on Apple's purchase sheet. I'd keep the IDs plain (`roll` and `develop.early`, under the bundle ID) so
  they outlast any change to the rolls. The name and line are written once the two answers are in, and say exactly what
  happens, since Apple reviews them (rule 2.3).
- **A bought roll can't run out**, so a third roll that isn't finished by Monday carries over, or its frames do
  (question 3).
- **A bought roll never adds an entry to the weekly page.** The weekly page is free and no purchase improves anyone's
  chance, timing or number of entries (part 2). If entries were one photo per roll, buying a roll would buy an entry.
  So entries are counted per person: 1 to 3 photos a week, whatever you buy (question 9, answered December 5).
- **The review notes** say two rolls a week, both developing Monday at 8 am, and how Develop early shows a reviewer
  the reveal.

**A clash to raise first.** The backlog's note on early development says it "must not help anyone win. The
submission window stays fixed, so an early reveal never gives more time or an earlier spot". Your note says develop
early and "therefore submit it a little earlier". Both can't hold at once (question 2).

---

## 2. Submitting to the weekly page

**A clash to raise first.** On 3 December the weekly editorial was parked (Noah, 3 December: "park it, the weekly
submissions are just a small chip when your photos come out possibly"). This note brings it back, so I've moved it
out of the backlog and into the plan.

**Your idea** (Noah, 4 December): "At the very top of the shelf, along with the dates, maybe there's a small icon that
kind of explains itself. And when you first click it, it explains what you're doing." I read "the shelf" as a roll in
the library, the row with its date ("November 30th") and film at the top. Tell me if you meant something else.

**One atom at a time:**

1. **The icon.** On the desk now as Library v11: three renditions of the icon at the top of the newest roll.
2. The overlay that explains it the first time.
3. Choosing which photo to send.
4. After you've sent it.

**What it needs, whichever way it looks:**

- **The weekly clock stays.** From `docs/03`: you submit one photo from the roll that just arrived, Monday to Thursday
  at 11:59 pm ET. With two rolls a week since December 5, a person sends 1 to 3 photos a week, whatever they buy (question 9). So the icon sits on the newest roll only, and only while the window is open.
- **Permission to show the photo.** Sending a photo means letting Flecker show it on the weekly page and on Flecker's
  Instagram and TikTok, with credit. The overlay says so in a line, and the terms say it in full.
- **Apple's rules for contests (5.3), if photos are picked as winners.** "Sweepstakes and contests must be sponsored
  by the developer of the app" (5.3.1), and "Official rules for sweepstakes, contests, and raffles must be presented in
  the app and make clear that Apple is not a sponsor or involved in the activity in any manner" (5.3.2). The line to
  stay behind is 5.3.4: "Lottery apps must have consideration, chance, and a prize", and lotteries need licenses. So
  the weekly page stays free to enter, picked by people on merit, and no purchase ever improves a chance, the timing
  or the number of entries. A lawyer should read the official rules before launch (Apple's guidelines, read
  December 4, 2026).
- **Apple's rule 1.2, if other people's photos show in the app.** An app that shows what its users post needs a way to
  filter what gets posted, a way to report a photo with a timely answer, a way to block someone, and published contact
  details. Picking the photos by hand covers the filter best, since nothing shows until you choose it. If the weekly
  page lives only on Instagram or a website, the app shows nobody's photos and most of 1.2 doesn't apply.
- **No accounts.** Rule 5.1.1(v) says an app without real account features should work without a login, and any app
  with accounts must let people delete them inside the app. A submission can carry a name or handle typed in for
  that week, and a random number so you can withdraw it.
- **What we keep.** The photo you send goes to our server for the week. Photos not picked are deleted after the
  editorial; picked ones stay while they're shown and come down when you ask. The exact days are question 6.

---

## 3. Your developer account

I can't do these for you: it's your account, your signature and your tax details. I can go through each screen with
you while you do them.

1. **Join the Apple Developer Program: $99 a year.** (The desk's task said by Wednesday. Is it done? Question 4.)
   - **As an individual:** your legal name shows as the seller on the App Store.
   - **As an organization:** you need a legal entity (an LLC, say), a D-U-N-S number, a website and an email on its
     domain. Apple doesn't accept DBAs or trade names. The company's name shows as the seller.
2. **Accept the Paid Apps agreement** in App Store Connect, and fill in tax and banking. Nothing can be sold without it.
3. **Enroll in the Small Business Program.** It isn't automatic. New developers qualify, as do those who made up to
   $1 million in proceeds the year before. You need to be the account holder, accept the Paid Apps agreement, then
   send the short enrollment form (developer.apple.com/app-store/small-business-program/enroll). The 15% rate starts
   15 days after the end of the fiscal month you're approved in, so enroll well before launch.
4. **Trader status in the EU.** Because Flecker sells something, you count as a trader under the EU's Digital
   Services Act, and Apple shows your address, phone number and email on Flecker's EU App Store page. As an
   individual you can give a P.O. Box instead of your home. Or Flecker can leave the EU out at launch and add it later
   (question 5).
5. **The name.** The App Store needs the app's name when you make its record. Another session is choosing the new name
   (the desk's "Choose the new name" task).

---

## 4. Apple's review rules, against Flecker

| Rule | What it asks | Flecker |
|---|---|---|
| 2.1 Completeness | Everything works; non-obvious features and purchases explained in the review notes | Notes explain Lab Day and both purchases. Develop early lets the reviewer see a reveal. |
| 2.3 Metadata | Screenshots of the real app; age rating questions answered honestly | Screenshots from the app itself. The age rating changes if other people's photos show in the app. |
| 2.5.14 Camera | Consent and a clear sign when the camera records | iOS asks once and shows its green dot. Our line: why the camera is needed [?]. |
| 3.1.1 In-app purchase | Digital goods through Apple; no own codes; bought credits never expire | See part 1. |
| 5.1.1(i) Privacy policy | A link in App Store Connect and inside the app | A Privacy line in the library's settings. A public page to host it on [?]. |
| 5.1.1(ii) Permission | Ask for consent; paid features never depend on it | Camera to shoot; add-only Photos access to save; location only if you turn it on [?]. |
| 5.1.1(iii) Minimization | The smallest access that works | Ask to add photos to Photos, never to read the whole library. |
| 5.1.1(v) Accounts | No login unless needed; in-app deletion if there are accounts | No accounts. |
| 1.2 User content | Filter, report, block, contact | Only if the weekly page shows in the app (part 2). |
| Privacy manifest | A file in the app that declares certain system calls, with Apple's reasons | Added to the build, or App Store Connect refuses the upload. |
| App privacy details | The privacy "label" on the App Store page | Filled in from part 5. Without submissions it can say no data collected. |

---

## 5. Where the photos live

**What a photo weighs, measured from your Flicker Lab frames of 3 December** (12 megapixels, 4032 × 3024):

| | Per frame |
|---|---|
| RAW (DNG) | 10.2 MB on average, across 61 frames |
| Apple's processed copy (HEIC) | 1.8 MB on average |
| Developed, full size, as JPEG | 2.8 to 5.5 MB (Color is the largest, its grain is busy) |
| Developed, full size, as HEIC | 1.2 to 2.8 MB |

A year of two rolls a week is 1,248 frames: about 2.2 GB as HEIC, about 4.4 GB as JPEG, and about 17.2 GB if the RAW
is kept as well (twice the one roll a week this was first worked out for, before December 5).

**My recommendation: the photos never come to us.**

1. **The phone holds the roll.** Frames wait as RAW until they develop, then the RAW is deleted, since originals are
   never given out (Decision of 1 December: "The developed photo is the photo"). That's about 1 GB a year.
2. **Their own iCloud keeps the library across phones**, if they turn it on. It's Apple's CloudKit private database:
   it counts against the person's own iCloud storage, Apple doesn't bill the developer for it, and we can't see inside
   it. (From Apple's technical note TN2241 and Apple's forums; worth confirming against Apple's current pages when we
   build it.)
3. **Our server holds only the photos people send to the weekly page**, and only for as long as part 2 says.
4. **Purchases are checked on the phone**, so there's nothing to store there either.

So there's almost nothing on our side to pay for, to lose or to leak.

**The honest version of "it's gone when they delete the app":**

- Deleting the app deletes everything Flecker keeps on the phone. iOS removes the app's folder.
- The app can't tell us it was deleted, so nothing on a server goes with it. That's why our server keeps only
  submissions, and why they expire on their own.
- iCloud copies stay in the person's iCloud until they delete them, in Flecker's settings ("Delete everything") or in
  iOS Settings under iCloud storage [?].
- Photos saved to the Photos app are theirs. Deleting Flecker never touches them.
- Apple keeps its own record of purchases. That's under Apple's privacy policy, not ours.
- A phone's iCloud Backup can include an app's files. When iCloud sync is on, we can leave the library out of the
  backup so it isn't stored twice.

**Two trade-offs for you** (questions 7 and 8):

- If someone loses their phone mid-week with iCloud off, that week's frames are gone, as with a lost film camera.
- Lab Day runs on the phone's clock. Someone could set their clock forward to skip the wait, which also undercuts
  Develop early. The app can check the time against a trusted clock online when a roll is due, without sending
  anything about the person.

---

## 6. Questions for you

1. **Develop early, frames left.** If you develop with 5 of 12 left, do those 5 go with it (as film would), or stay
   for a second roll that week? Since December 5 there are two rolls a week, so this joins the Product session's
   open question of which roll Develop early takes.
2. **Develop early, submissions.** (Contests, part 2: a purchase that helps someone win comes close to a lottery.) Does an early roll still wait for Monday's window, so it never helps anyone win? Or
   can you submit as soon as it develops?
   **Answered, December 4.** Asked "Keep the weekly page free to enter, with no purchase helping anyone win?", Noah:
   "Yes, keep it free". Read as: an early roll can be sent as soon as it develops, into the window that's open or the
   next one (Monday to Thursday, 11:59 pm ET), and picks are made by people, on merit, only after that window closes,
   so sending early never helps. Tell me if
   you meant it differently.
3. **Paid frames not shot by Monday.** Carry them over to next week? (Apple's rule says bought credits can't expire.)
4. **Account.** Did you join the Developer Program? As an individual or as an organization?
5. **The EU at launch.** Show a P.O. Box on the EU page, or leave the EU out for now?
6. **The weekly page.** Where does it live: in the app, on Instagram, on a website? How long do we keep photos that
   weren't picked?
7. **Photos.** Phone plus their own iCloud, as recommended? And a lost phone mid-week means lost frames: all right?
8. **The clock.** Check it against a trusted clock, or let it be?
9. **Entries, with two rolls** (added December 5). One photo a week per person, whichever roll it's from? Or one from
   each of the two free rolls, and none from a bought roll? Either keeps a purchase from adding an entry.
   **Answered, December 5.** Noah: "lets do 1-3 per week, and design what that actually looks like". Read as: 1 to 3
   photos per person in each week's window, from that person's rolls. The limit holds whatever they buy, so a purchase
   never adds an entry, and a roll developed early counts toward the same 3. How choosing and sending looks is
   the Sending piece on the desk.
   **And a bought roll's photos may be among the three** (Noah, December 5, asked whether they may: "Yes, any roll").
   Apple's rules allow it: entry is free and capped, and picks are made by people on merit, so there's no chance,
   which a lottery needs (5.3.4). It does give someone who bought a roll more photos to choose from, so the official
   rules say "No purchase is necessary to enter or win" and never that buying doesn't help, and the marketing never
   pitches a roll as a better shot at being picked. A lawyer reads this with the rest of the rules.

## Sources

- [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) (1.2, 2.1, 2.3, 2.5.14, 3.1.1, 5.1.1)
- [App Store Small Business Program](https://developer.apple.com/app-store/small-business-program/)
- [Enroll in the Apple Developer Program](https://developer.apple.com/programs/enroll/)
- [EU Digital Services Act trader requirements](https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements/)
- [Privacy manifest files](https://developer.apple.com/documentation/bundleresources/privacy-manifest-files)
- [TN2241: Migrating to CloudKit](https://developer.apple.com/library/archive/technotes/tn2241/_index.html) and
  [Apple forums on private database costs](https://developer.apple.com/forums/thread/665612)
- [Account deletion within apps](https://developer.apple.com/news/?id=mdkbobfo)

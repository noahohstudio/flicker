# Technicals: where things stand

v0.17 · December 6, 2026 · Noah, December 4: "Name this session "Technicals", this will be for all things apple dev,
getting our product onto the app store, and everything privacy policy related. Pull from the other sessions the info
thats important to technicals"

This page gathers what the Product and Marketing sessions worked out about the developer account, the App Store and
privacy. The detail lives in the launch plan (`docs/04-launch.md`), the to-do list (`docs/05-launch-todo.md`) and the
privacy draft (`docs/privacy-policy.md`). This page says where each part stands and what waits on whom.

## What the Technicals session owns

- **Your Apple Developer account.** Joining, the Paid Apps agreement, tax and banking, the Small Business Program,
  EU trader status.
- **Building the store app.** The bundle ID, signing, the privacy manifest, the lines that say why the app needs the
  camera and Photos, the two purchases in StoreKit, TestFlight.
- **The App Store page and review.** The record, the name and subtitle, keywords, screenshots, the age rating, the
  privacy label, the review notes, the pre-order.
- **Privacy.** The privacy policy, the terms for the weekly page, the small website that hosts them, and where photos
  live.
- **Passing review and the numbers.** The review check agent, the pre-order, and the dashboard of downloads,
  pre-orders and payments.

The app's look stays with the Product session, one atom at a time on the desk. Marketing stays with the Marketing
session. Where they meet this one is at the end.

---

## Where we stand, Saturday, December 5

- **No developer account yet.** On December 5 the Apple Developer app turned down your Canadian passport, the
  first step of joining. You opened a case with Apple's developer support the same day, case 103034821105, and
  it's waiting on their reply (Your ID, below).
- **The working name is Flecker** (Noah, December 4: "I'm honestly fine with staying with Flecker then", then "yes,
  lets do it"). On the App Store it's **Flecker: Analog Film Camera**, with the subtitle "Two rolls a week, ready
  Monday" (December 5, now that there are two rolls of 12 a week). Under the icon on the home screen it's just Flecker.
- **The store app is built from the chosen pieces and on your phone** (December 6): `app/Flicker.xcodeproj`. It has
  the camera with the two-roll counter and chip, the film sheet, Out of film, the library, the reveal, and the photo
  with its details and delete. The icon is the tree. Location is asked at the first frame. Each photo saves to
  Photos with its time and place. Every screen was checked in the simulator. On your phone it's the Internal build,
  `com.noaoh.flecker.dev`, with the clock control. Settings joined the same day, once you chose Library v12 · A ("A,
  one line each"), with the privacy policy and the weekly page rules each on a page of their own. Still to join once
  chosen: the two purchases and the weekly page icon. The Lab Day notification switch is remembered but sends nothing
  yet; its words and when to ask aren't designed. The 16 gaps Play leaves went to the Product session as atoms. Flicker Lab
  stays the tuning prototype, bundle ID `com.noaoh.flicker.lab`. Both are signed with your free Personal Team for
  now, so each install lasts 7 days.
- **On the desk, Launch level:** the launch plan, the to-do list, the privacy draft and the App Store name piece.
- **The target:** submit by about December 18, so a rejection can be fixed before Apple's holiday pause [?: the
  pause dates].

**A clash to raise first.** CLAUDE.md says you're aiming for the Developer Program and a pre-order this weekend,
December 5 and 6. The Developer Program can start this weekend. The pre-order can't: Apple opens a pre-order only
after it has reviewed and approved the app, so the real app has to be built and submitted first. The earliest
pre-order is the day Apple approves that first submission. What can happen this weekend is joining, and once Apple clears you,
making the App Store record, which reserves the name.

---

## Decided, in your words

- **Get ready for the App Store, keeping almost no data** (Noah, December 4): "Honestly, let's start rounding it up
  and get it ready for submission to the Apple App Store." and "I want to make sure that Flicker or whatever we're
  calling it doesn't keep a lot of data. It actually just loses it as soon as a user doesn't want us to or deletes
  the app."
- **One more roll, $1.99, or a voucher** (Noah, December 4): "$1.99 should be the price of a film, a new film roll."
- **Develop early, $1.99, from the countdown** (Noah, December 4): "If you click the developing countdown timer as
  it's going, maybe there's an option where you can pay to what, again, $1.99 to develop your film early and
  therefore submit it a little earlier."
- **Vouchers run out after a week** (Noah, December 3): "vouchers are also time-sensitive, with maybe a week expiry
  date?" Apple allows that for free vouchers only; a bought roll can never run out (rule 3.1.1).
- **The store name gets a second part** (Noah, December 4): "I think having the second part is actually helpful,
  like Flecker film camera, or, you know, analog film camera." Then, choosing B on the App Store name piece: "Lets go
  with B, so that the buzzwords stand out." So it's Flecker: Analog Film Camera. The subtitle was "12 frames a week,
  ready Monday" until two rolls of 12 a week came in on December 5; it's now "Two rolls a week, ready Monday" (Noah,
  December 5: "Two rolls", choosing B on App Store name v2). The keyword draft drops "analog", since it's in the name
  now, and tries "nostalgia" [?].
- **1 to 3 photos a week to the weekly page, per person, whatever they buy** (Noah, December 5, answering the
  launch plan's question 9): "lets do 1-3 per week, and design what that actually looks like". From any roll, a
  bought one included (Noah, December 5): "Yes, any roll"
- **Two rolls of 12 a week, each with its own film** (Noah, December 5): "let's give them a pair of 12". Both develop
  Monday at 8 am. Both purchases still work as they are; what each says it does waits on two answers in the Product
  session: whether One more roll adds a third roll, and whether Develop early takes one roll or every roll
  (`docs/04`, part 1).
- **Submitting to the weekly page is back**, as a small icon at the top of the newest roll (Noah, December 4): "At
  the very top of the shelf, along with the dates, maybe there's a small icon that kind of explains itself." This is
  the one thing that sends anything to a server of ours, and it decides how much of Apple's rule 1.2 applies.
- **Marketing pushes the pre-order** (Noah, December 4): "As we market, I want to kind of emphasize pre-ordering
  Flicker on the App Store, and I want to get it on there as soon as possible."
- **The pre-order is the punch of everything** (Noah, December 4): "I'm also super interested in pre-orders, and
  having pre-orders be the punch of our marketing workflow - everything should lead to a pre-order on the app store"
- **An agent keeps checking us against Apple's rules** (Noah, December 4): "I need an agent that constantly makes sure
  that the product abides by whatever criteria the app store may have to pass submission"
- **The marketing engine starts with the pre-order** (Noah, December 4): "honestly, as soon as we're in pre-order
  territory you could begin the engine". This session tells the Marketing session the day the pre-order is live.
- **The weekly page is free to enter, and no purchase helps anyone win** (Noah, December 4, asked "Keep the weekly
  page free to enter, with no purchase helping anyone win?"): "Yes, keep it free"
- **The account is US-based, with a W-9 and a US bank account** (Noah, December 4): "im currently living in the US,
  have a us bank account, have a social security, and fill out my own income tax every year. I don't mind filling out
  a w-9"

- **Building the store app, December 6.** Asked four things before starting:
  - The bundle ID, `com.noaoh.flecker`, the one code id that says Flecker (Noah: "com.noaoh.flecker"). Builds on
    your phone use `com.noaoh.flecker.dev` until the paid account exists, so the free team never claims the real one.
  - Only the pieces chosen on the desk; each other piece joins once it's chosen (Noah: "Chosen pieces only").
  - iOS 26 and later (Noah: "iOS 26 and later").
  - Where photos live (Noah: "Yes, as proposed"): frames stay in the app on the phone, so they're in the person's own
    iCloud backup; each photo saves to their Photos as it develops; the RAW is deleted once it develops; nothing goes
    to a server of ours except photos sent to the weekly page.
  - Delete takes a frame out of Flecker only (Noah: "Delete from Flecker only"). The copy in the camera roll stays,
    and Flecker keeps asking only to add photos.
  - Location is asked at the first frame (Noah: "Ask at the first frame"). Each frame keeps where it was taken, for
    its details and its copy in Photos.
  - The viewfinder shows the plain scene (Noah: "The plain scene").
  - Where Play leaves a gap: follow Play, use Move where there's no transition, and send each gap to the Product
    session (Noah: "Follow Play, flag the gaps (Recommended)").

## Proposed, waiting on your yes

- **Enroll as an individual**, in the Apple Developer app on your iPhone. A company needs a legal entity and a
  D-U-N-S number first, and the Small Business Program works either way.
- **Apple's numbers only**, no tracking of our own inside the app (A dashboard for the numbers).

---

## Waiting on you, in order

1. **Join the Apple Developer Program**, $99 a year. Nothing else on the account side can start until Apple clears
   you. The app turned down your Canadian passport on December 5. Your case with Apple's developer support is
   103034821105, opened that day; tell me when they reply (Your ID, below).
2. **Seven questions left** at the end of the launch plan (questions 2 and 9 are answered). Four change what gets
   built: the frames left when you develop early, paid frames not shot by Monday, where the weekly page lives, and the
   clock.
3. **The video on privacy policies for photo apps.** The privacy draft waits on it and on your answers.
4. **Try Flecker on your phone.** It's installed; unlock the phone and open it. Take a few frames, try the volume
   buttons and Camera Control, then hold the edge print under the viewfinder for a second to go to Monday. Tell me
   what feels off.
5. **The weekly page rules, draft v0.1** (Launch level, `docs/weekly-page-rules.md`). Apple asks for official rules
   inside the app. Answer what's open at the top: what a picked photo gets, who picks and how many, the youngest age,
   where the weekly page lives.
6. **Once Apple clears you:** the Paid Apps agreement, then the W-9 and your US bank account the same day, then the
   Small Business Program form, then the EU (a P.O. Box on the EU page, or leave the EU out at launch).

## Open checks, mine

- **A real trademark search on Flecker, before launch.** The Product session's quick check, December 4: the US
  trademark office's search finds no FLECKER mark, live or dead. Not checked yet: the UK and EU registers, which
  matter since Flecker LTD may be British [?]. FLICKR is a live US mark held by Flickr, Inc., one letter away, which
  is why the search should be a real one.
- **Whether Apple takes "Flecker: Analog Film Camera."** Two apps called Flecker are on the store, "Flecker" (Travel)
  and "Flecker Business", both by Flecker LTD, with no ratings. App Store Connect blocks a name that another record
  already uses exactly, and ours is a different string. "Flecker Business" shows a name that starts with Flecker can
  get through, though that's the same developer. Apple publishes no rule on how close a name may be, so we only know
  once the record is made, and making it reserves the name.
- **Domains.** flecker.camera and flecker.app were free on December 4; flecker.com is taken. App Store Connect needs
  a privacy policy link and a support link, so a domain is needed before submitting. Buying it is yours.
- **Instagram and TikTok handles** for Flecker [?]. Not checked.
- **Apple's holiday pause** [?]. The dates, once Apple posts them.
- **iCloud's cost to us.** The plan reads that a person's private iCloud data counts against their own storage and
  isn't billed to us. Confirm against Apple's current pages when it's built.

---

## Your ID, where you live, and where the money lands

Noah, December 4: "does the government id i use affect where i can hold my business for my app launch? For example,
if i use a canadian passport, will that effect who my audience is/who can use my app? where do my payments land if
users pay for my features?" Checked against Apple's help pages, December 4.

**The ID only proves who you are.** Apple asks for a government photo ID and accepts passports "in most regions".
None of Apple's pages ties where you can sell to the ID you show. Whether the app takes a passport from another country
isn't said either, and on December 5 it turned yours down (below). Your legal name is the seller name, whichever ID
you use.

**Who can download Flecker is set in App Store Connect**, country by country, not by your ID. Three places need more
than a tick:

- **China mainland** needs a Chinese government filing (an ICP number). Leave it out at launch.
- **The EU** shows your address, phone and email on the store page, since Flecker sells something (question 5).
- **Some regions under sanctions** aren't offered at all.

**You're based in the US** (Noah, December 4: "im currently living in the US, have a us bank account, have a social
security, and fill out my own income tax every year. I don't mind filling out a w-9"). So:

- **The W-9 is filled in online, in App Store Connect**, under Business, Agreements, Tax Forms. It shows up as
  "U.S. Form W-9, Missing Tax Info" once you've signed the Paid Apps agreement; Add Tax Info opens it. Use your
  legal name as the IRS has it with your Social Security number, and Individual or sole proprietor. Apple says that
  once it's submitted it can't be changed in App Store Connect, only through Apple's support, so check it before
  sending.
- **Income tax:** what Apple pays you is income to report on your own return. A tax professional can say how, for
  example whether it counts as self-employment.
- If you're in the US on a student visa, ask Cooper Union's international student office before earning from the
  app. Visas limit work, and I don't know how app sales count.
- **The Canadian passport** is only for proving who you are. It doesn't change where you're based.

**December 5: the app turned the passport down.** Noah, December 5: "I tried my passport, but then it said that it
couldn't use it because it wasn't right for the region or some of the information was obscured." No US photo ID, and
the Social Security number isn't a photo ID, so the app won't take it.

- **What Apple says.** Its help page: "We accept passports in most regions, and some regions can accept additional
  types of government-issued ID, like a driver's license." It doesn't say which regions, or what happens with a
  passport from another country. Its identity page: "To verify using a method other than the Apple Developer app,
  contact support" (developer.apple.com/contact). Read December 5.
- **What others report** (Apple's forums and Hacker News, not Apple): the app often turns down a passport from a
  country other than the account's, including a Canadian passport on a US account. Support then reviews the passport
  by hand or sends a link to upload it. Some waited days, some weeks.
- **Don't switch your Apple Account to Canada.** The developer account takes its country from your Apple Account, and
  your address there has to be where you live. Switching would mean a Canadian address and payment method you don't
  use, Canadian tax forms instead of the W-9, and a seller record that isn't true.
- **The way through: ask Apple's developer support.** At developer.apple.com/contact, pick membership and program
  enrollment, and ask for a call or write. Say: you live in the US, your Apple Account is set to the United States,
  your only photo ID is a Canadian passport, the Apple Developer app said it isn't accepted for your region, and you'd
  like it reviewed by hand or another way to verify. Keep the case number, and keep to one case.
  **Opened December 5: case 103034821105.** Apple: "We'll review your message and get back to you as soon as
  possible." Any follow-up goes in reply to this case, not a new one.
- **Before you ask, check two things on your iPhone**, since a mismatch also fails: Settings, your name, Personal
  Information, where the name and birthday should match the passport exactly (no nickname, any middle name as the
  passport has it); and Settings, your name, Media & Purchases, View Account, where Country/Region should say United
  States with your US address.
- **Don't keep retrying the photo.** Others report the app locking enrollment for a while after repeated tries.
- **A backup, if support is slow:** a US state ID from your state's DMV. Apple's help page names a driver's license as
  accepted in some regions; whether the US flow takes a state ID card that isn't a driver's license [?].
- **What it does to the date.** I can build the store app now on your free Personal Team. The App Store record, the
  purchases, TestFlight and submitting all need the account, so if verifying takes more than about a week, submitting
  by December 18 slips.

**Where the money lands:**

- The buyer pays Apple. Apple keeps 15% (with the Small Business Program; 30% without) and handles the sale's tax in
  most countries. In Canada it charges GST/HST on Canadian sales.
- The rest goes to the bank account you enter in App Store Connect: the account of "the legal entity or individual
  enrolled", so a personal account in your name, entered exactly as the bank has it. You pick the bank's country and
  currency; Apple converts each country's sales into that currency.
- One payment per currency each fiscal month, within 45 days of the end of Apple's fiscal month the sale fell in. So
  a sale arrives about 45 to 75 days later.
- Your US account in dollars has almost no minimum payout ($0.02), so every month with a sale pays out.
- On a $1.99 sale in the US you keep about $1.69 at 15%, before income tax.

---

## The dashboard

Noah, December 4: "can we have a separate dashboard for anything technical? shown in a much more coherent, minimal
way of showing tasks, agents, and data".

http://localhost:5207/files/technicals/index.html, apart from the desk. One page, three columns:

- **Path to the pre-order:** every step from the name to the pre-order opening, with who does it. A thin line across
  the top fills as steps are done.
- **Tasks:** the desk's tasks marked Technicals, as waiting on you, in progress and next.
- **Agents and data:** the review check's last run and its counts and fails; the facts (store name, bundle ID,
  account, purchases, Xcode, Apple's rules); and the App Store numbers, empty until Flecker is on the store.

It refreshes by itself. The path and facts live in `technicals/status.json`, which this session keeps current.

## Selling "the opportunity to win"

From the Marketing session, December 4: Noah wants to sell "the opportunity to win every single week with your
photos". Apple's rules and the law both care about this wording:

- **If the weekly page picks winners, it's a contest.** Apple asks that the developer sponsors it (5.3.1) and that
  official rules are inside the app, saying Apple isn't a sponsor (5.3.2).
- **If winning can be bought, it gets close to a lottery.** Apple's 5.3.4: "Lottery apps must have consideration,
  chance, and a prize", and lotteries need licenses in every place the app is sold. Paying $1.99 to develop early and
  submit sooner, or for more chances to be picked, is the kind of thing that turns a contest into one.
- **What keeps it safe:** free to enter, picked by people on merit, and no purchase ever helps anyone win. A lawyer
  reads the official rules before launch.

**Decided, December 4.** Asked "Keep the weekly page free to enter, with no purchase helping anyone win?", Noah:
"Yes, keep it free". Read as: an early roll can be sent as soon as it develops, but picks are made by people, on
merit, only after the window closes, so paying never helps (the launch plan's question 2, answered).

**A bought roll never adds an entry.** With two rolls a week (December 5), entries are counted per person, not per
roll; otherwise buying a third roll would buy an entry. Decided, December 5 (Noah, answering question 9): "lets do
1-3 per week, and design what that actually looks like". So 1 to 3 photos per person each week, whatever they buy,
and a roll developed early counts toward the same 3.

**The three can come from any roll, a bought one included** (Noah, December 5, asked whether a bought roll's photos
may be among them: "Yes, any roll"). Apple's rules allow it, since entry stays free and capped and picks are on merit,
not chance. It does give a buyer more photos to choose from, so the official rules say "No purchase is necessary to
enter or win" and never that buying doesn't help, and the marketing never pitches a roll as a better shot at being
picked (`docs/04`, question 9).

**Winning can be said; buying it can't.** The marketing will test "take part" against "win the week" once the page is
built (Noah, December 5: "Maybe this is something we A/B test, you know, advertising kind of these submissions as
taking part of a weekly photo competition or just, you know, having a chance to win at something and have your photos
showcased. Maybe a bit of both, maybe just one. Let's figure it out."). The three wordings are the Marketing session's
"Weekly page, in our videos" piece. The review check flags only what would break the rules: a purchase tied to being
picked, a prize named before it's decided, wording that sounds like luck or a draw, or a winning claim before the
weekly page and its official rules are in the approved app.

## The review check

Noah, December 4: "I need an agent that constantly makes sure that the product abides by whatever criteria the app
store may have to pass submission".

- **The agent:** `.claude/agents/technicals-review.md`. It checks the app, its settings, the screens, the App Store
  page drafts, the privacy policy and the marketing's store claims against Apple's current App Review Guidelines and
  upload rules. Each item gets Pass, Fail, Not yet or Unknown, with the evidence and who fixes it. It only reports;
  this session does the fixes.
- **The report:** `docs/07-review-check.md`, on the desk as Review check (Launch level). A log of every run is in
  `docs/review/log.md`.
- **When it runs:** every morning at 9, as a scheduled task in the Claude app ("Flecker: App Store review check"). If
  nothing changed in the project or in Apple's guidelines, it skips, so most mornings cost little. It runs only while
  the app is open and the Mac is awake; a missed run happens at the next launch.
- **Its real question:** if we submitted today, what would stop approval, and what stands between us and the
  pre-order.

**The first check, December 4:** 11 pass, 4 fail, 20 not yet, 6 unknown. The fails, and who fixes each:

- **No privacy manifest.** Flicker Lab saves settings with UserDefaults, which Apple makes you declare. The store
  app gets a `PrivacyInfo.xcprivacy` with reason CA92.1 from its first build. Mine, when the store app is made.
- **No Privacy line in the library's settings** (Library v10 has Lab Day notification, Save to Photos, Restore
  purchases and About Flecker). Apple's 5.1.1(i) needs the policy linked inside the app. A design atom for the
  Product session and you.
- **A typed "$1.99".** The chosen camera and library link to the parked One more roll page, which says "Buy for
  $1.99". The store app shows the price Apple gives for each country, and the App Store screenshots can't show a
  price either (Apple's new 2.3.14). Mine in the store app; the mockup link is the Product session's.
- **"darkroom" in the keyword draft**, which is also another app's name. Taken out of the draft.

Also from the check, for the store app: Flicker Lab's test switches (`-clearLibrary`, `-openLab`, `-openFirst`) work
in Release builds, and Apple's new 2.5.19 forbids hidden features, so they stay out of the store app. The privacy
draft says we receive purchase records while the plan checks purchases on the phone; that gets settled in the
privacy pass. Upload rules: Xcode 26 or later with the iOS 26 SDK, and our Xcode 27.2 passes.

## Pre-orders: the punch

Noah, December 4: "I'm also super interested in pre-orders, and having pre-orders be the punch of our marketing
workflow - everything should lead to a pre-order on the app store".

**How Apple's pre-orders work** (Apple's pre-order pages, read December 4):

- A pre-order can open only after App Review approves the app. So the store app has to be built, complete, and
  approved first. The earliest pre-order is the day of that approval.
- The release date is 2 to 180 days after the pre-order opens. It can move within those 180 days, but Apple doesn't
  tell the people who pre-ordered, so we'd have to tell them ourselves. Pick a date we can keep.
- We can keep improving the app during the pre-order: each new version goes through review and is what people get
  on release day.
- Flecker is free, so a pre-order costs nothing. On release day it downloads by itself onto their phone, with a
  notification.
- The app can tell who pre-ordered (Apple's `preorder_date`), so it could thank them, for example with a free roll.
  That could answer the open question of what gives you a voucher [?: check it against Apple's rules first].
- App Store Connect counts pre-orders by day, country and source type (search, a website, another app). Campaign
  links show which reel brought people to the store page; Apple doesn't say they count pre-orders themselves [?].

**Written into the marketing:** every reel, caption and reply ends on pre-ordering Flecker (`marketing/brand.md`,
Call to action, and CLAUDE.md). Until `marketing/facts.md` has the pre-order link, no post says Flecker is available,
gives a date or links the store.

**The engine starts the day the pre-order opens** (decided, above). The first approval is about December 18 at the
earliest, if the build is ready by then. That day this session adds the link and date to `marketing/facts.md`, which
is the Marketing session's signal to start.

## A dashboard for the numbers

Noah, December 4: "is there a dashboard i can keep track of current active users, downloads, churn, payments?"

**Yes: App Store Connect has one**, free, on the web (Analytics, Sales and Trends, Payments), and the App Store
Connect app on your iPhone shows sales and downloads. It starts filling in once Flecker is on the store.

| You asked for | What Apple shows | Everyone, or only some |
|---|---|---|
| Downloads | First-time downloads, redownloads, total | Everyone |
| Pre-orders | Pre-orders by day, country and source; cancellations | Everyone |
| Payments | In-app purchases, proceeds, paying users, refunds; payouts under Payments | Everyone |
| Store page | Impressions, product page views, conversion rate, per campaign link | Everyone |
| Active users | Active devices, active in the last 30 days, sessions | Only people who share analytics with developers |
| Churn | Retention after download, deletions | Only people who share analytics with developers |
| Crashes | Crashes | Only people who share analytics with developers |

Apple also hides any number that comes from fewer than five people.

**Exact active users and churn would need our own tracking inside the app.** That goes against keeping almost no
data, and would change the privacy label from "data not collected". So the proposal is Apple's numbers only.

**Later, one page on the desk.** Once Flecker is on the store, a Numbers page could pull Apple's figures every day
(Apple's Analytics Reports, through an App Store Connect API key you create and keep on your Mac) and set them next to
the reels' numbers (`marketing/analytics.csv`): reel views, then store page views, then pre-orders, then downloads,
then purchases. That shows which reels actually lead to a pre-order.

---

## Where Technicals meets the other sessions

**Product** (the Product session and the desk):

- The store app is built from the pieces you've chosen there: the camera, the library, the film sheet, Out of film,
  the reveal, the photo and settings (Library v12 · A). The submit icon (Library v11) and the purchases join once
  they're chosen. Where Play leaves a gap, the Product session puts it up as an atom.
- The film engine, `engine/`, is shared by Flicker Lab and the store app.

**Marketing** (the Marketing session):

- No post may say Flecker is available, give a date or link a store page until `marketing/facts.md` has the
  pre-order link. This session adds the link and the date there once they exist.
- The Instagram professional account and Meta's API: you sign in, the Marketing session connects it.
- Posts made through TikTok's and YouTube's APIs stay private until each platform reviews our app.
- The Marketing session's dashboard is at http://localhost:5207/files/marketing/dashboard/index.html, and finished
  batches reach your phone through `marketing/tools/send.py` (no test sent yet; it waits on your OK).
- From the Marketing session, December 4: Instagram allows trial reels only on professional accounts with at least
  200 followers [?: not checked here], so the Instagram account should open well before the pre-order. The engine
  still starts on the pre-order link this session adds to `marketing/facts.md`.
- What a reel says about privacy should match the privacy policy.

## Files

- `technicals/index.html` and `technicals/status.json`: the dashboard and its data.
- `docs/07-review-check.md`: the review check's latest report; `.claude/agents/technicals-review.md`, the agent.
- `docs/04-launch.md`: the purchases, the weekly page, your account, Apple's rules, where photos live, eight
  questions.
- `docs/05-launch-todo.md`: every step to launch, marked You, Me or Together.
- `docs/privacy-policy.md`: the draft, with every unknown marked [?].
- `docs/backlog.md`: event vouchers through Apple's offer codes.
- `docs/03-product-v1.md`: the Monday clock and the submission window.
- `design/workshops/store/`: the App Store name piece (B chosen), with a keyword draft.
- `app/FlickerLab.xcodeproj` and `engine/`: the prototype and the engine. Build steps are in CLAUDE.md.

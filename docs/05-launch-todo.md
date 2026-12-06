# Getting to launch: your to-do list

v0.1 · December 4, 2026 · Noah, December 4: "Can you give me a working to-do list for everything that I should do
before I launch the product and approve for the small business account?"

The steps are in order, and each one opens the next.

- **You:** only you can do it, because it's your account, your signature or your money.
- **Me:** it's mine to do.
- **Together:** you click while I talk you through it.

Most steps have more detail in the launch plan, `docs/04-launch.md`. Tell me when something is done and I'll tick it
off here.

**Where we stand, Friday, December 4, evening:**

- No developer account yet.
- No name yet.
- The real app isn't built. Flicker Lab is only the prototype.

Two things set the launch date: how fast Apple clears your enrollment, and how fast I build the app. Everything else
fits around them.

---

## Tonight and this weekend (December 4 to 6)

- [ ] **Join the Apple Developer Program, $99 a year.** You. Do this first, tonight if you can. Apple quotes about
  48 hours for an individual, but this year's forum reports range from days to weeks. Nothing below can start until
  it clears.
  - The quickest way is the Apple Developer app on your iPhone. You enroll and verify your identity there.
  - Enroll as an individual. A company needs a legal entity and a D-U-N-S number first, which takes longer. As an
    individual, your legal name shows as the seller.
  - Use an Apple Account you'll keep for years, with two-factor authentication on. Give your legal name exactly as
    it appears on your ID.
- [ ] **Choose the name.** You. Noah, December 4: "Fleck or Flecker is pretty cool." Here is what I found that
  evening. The choice itself is being made in the product brief and launch session.
  - **Store names:** "Fleck" and "Flecker" are both already App Store names, and Apple allows only one app per name.
    So the store name would need more words, like "Fleck: Film Camera", which fits the 30-character limit.
  - **The home screen:** the name under the icon is set separately, so it can still be just Fleck, as long as it's
    close to the store name.
  - **Flecker** is also a company, Flecker LTD, which publishes two apps under that name, for travel and business.
  - **Fleck's** existing apps are small: a utilities app and an AI journal, neither with ratings, and none in
    photography.
  - **Domains free:** fleck.camera, fleckcamera.com, flecker.camera and flecker.app. **Taken:** fleck.com, fleck.app
    and flecker.com.
  - **Instagram and TikTok handles:** not checked [?]. Search them in the apps before you decide.
  - **What waits on it:** the App Store record and the bundle ID. The bundle ID can never change.
- [ ] **Answer the eight questions** at the end of the launch plan (`docs/04-launch.md`, part 6). You. Four of them
  change what I build:
  - the frames left when you develop early
  - paid frames not shot by Monday
  - where the weekly page lives
  - the clock
- [ ] **Make the choices on the desk that the app needs**, in order of what holds up the build. You.
  1. The films: Blush v3, and exposure and low light.
  2. The app icon: chosen December 5, the tree (Brand v18 C), and in the store app since December 6.
  3. Vouchers: what gives you one.
  4. The submit icon (Library v11).

## When Apple clears your enrollment

- [ ] **Accept the Paid Apps agreement, then add tax and banking.** You. It's in App Store Connect, under Business.
  Do it the same day. Without it nothing can be bought, not even a free test purchase in TestFlight. It only counts
  once its status says Active.
- [ ] **Enroll in the Small Business Program.** You. Do it right after the agreement, because it isn't automatic.
  - You need to be the account holder and have accepted the Paid Apps agreement.
  - Then you send Apple's short form (developer.apple.com/app-store/small-business-program/enroll).
  - New developers qualify, and an individual account is enough.
  - The 15% rate starts 15 days after the end of the fiscal month Apple approves you in. Enroll early and sales are
    at 15% from launch: about $1.69 of each $1.99 in the US, instead of $1.39.
- [ ] **Decide the EU, then fill in trader status.** You. Selling anything makes you a trader under the EU's Digital
  Services Act, and Apple then shows your address, phone number and email on the EU App Store page. Either give a
  P.O. Box, or leave the EU out at launch and add it later. This is question 5 in the launch plan.
- [ ] **Make the App Store record.** Together. It holds the name, the bundle ID (`com.noaoh.` and the name), the
  language and a reference number of your choosing. Making the record is what reserves the name.
- [ ] **Set up the two purchases** in App Store Connect: One more roll and Develop early, both consumable and $1.99
  each. Together. I'll have their names, descriptions and review screenshots ready.
- [ ] **Invite the first testers to TestFlight.** Together. Friends join by an invite link once Apple has reviewed
  the first test build. Who the founding testers are is yours to say [?].

## What I'm building meanwhile

- **The real app**, made from the pieces you've chosen:
  - the camera and the library
  - the roll and the Monday clock
  - developing overnight, and the reveal
  - saving to Photos
  - the two purchases
  - settings with the privacy policy
  - the weekly page
- **What Apple checks when a build is uploaded:**
  - the privacy manifest
  - the lines that say why the app needs the camera and Photos
  - the answer on encryption (the app only uses standard secure connections, which don't need export papers)
- **The first TestFlight build**, as soon as your account and the agreement are in.

## Before submitting (the plan says December 15 to 18)

- [ ] **A small website.** You decide; I build it. App Store Connect asks for a privacy policy link and a support
  link. Buying the domain is yours to do, once the name is chosen.
- [ ] **The final privacy policy.** Together. The draft is `docs/privacy-policy.md`. It changes with your answers and
  with the video you're sending. A lawyer should read it before launch, along with the terms for the weekly page.
- [ ] **The App Store page.** I draft each piece and put it on the desk; you choose, one piece at a time:
  - the subtitle (30 characters)
  - the description
  - the keywords
  - screenshots of the real app
  - the category (Photo & Video, I'd suggest)
  - the price: free
- [ ] **Apple's questionnaires.** Together.
  - **The age rating:** this now asks about social features, so where the weekly page lives matters here.
  - **The app privacy details:** the label on the App Store page.
  - **The content rights.**
- [ ] **The review notes.** Me. They explain Lab Day and both purchases. They also show the reviewer how to see a
  reveal without waiting for Monday: use Develop early, since test purchases are free.
- [ ] **Pre-order or straight release.** You. A pre-order can open only once Apple approves the app, and the release
  date can be up to 180 days after that. The marketing wants a pre-order to point at.
- [ ] **Submit.** Together. Apple usually pauses reviews around Christmas [?: confirm the dates]. Submitting by about
  December 18 leaves time for a rejection and a second try before the pause. If it slips much past that, launch
  likely moves to January.

## Before the marketing goes live

From `marketing/README.md`:

- [ ] **An Instagram professional account** under the new name, connected to Meta's API. You sign in; I connect it.
- [ ] **The narrator's voice [?] and the music [?].** You choose from options I put up.
- [ ] **When the evening review reaches you, and how [?].** You.
- [ ] **Trial reels: yes or no** to testing each reel's opening (How we grow, in `marketing/brand.md`). You.
- [ ] **The pre-order link** goes into `marketing/facts.md` once it exists. Me.

## Not needed now

- **A company or a D-U-N-S number.** An individual account covers everything above, the Small Business Program
  included.
- **A subscription.** The first version sells only the two $1.99 purchases.

---

## Sources

- [Apple Developer app: enrolling and verifying](https://developer.apple.com/support/app-account/) and
  [identity verification](https://developer.apple.com/help/account/membership/identity-verification/)
- [Apple Developer Forums: enrollment still pending after two weeks](https://developer.apple.com/forums/thread/816864)
- [Testing in-app purchases with sandbox](https://developer.apple.com/documentation/storekit/testing-in-app-purchases-with-sandbox)
  and [the Paid Apps agreement for sandbox testing](https://developer.apple.com/forums/thread/787758)
- [App information: the name's length](https://developer.apple.com/help/app-store-connect/reference/app-information/app-information)
  and [one app per name](https://www.apple.com/legal/intellectual-property/dispute-forms/app-store/app-name-dispute.html)
- [App Store Small Business Program](https://developer.apple.com/app-store/small-business-program/)
- [EU Digital Services Act trader requirements](https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements/)
- [Apple's age rating updates](https://developer.apple.com/news/?id=ks775ehf) and
  [the questions on social features](https://9to5mac.com/2026/07/09/apple-adds-social-media-questions-to-app-store-connect-age-rating-questionnaire/)
- [Offering apps for pre-order](https://developer.apple.com/app-store/pre-orders)
- Fleck and Flecker: the App Store's search (US store) and the domain registries' records, checked December 4.

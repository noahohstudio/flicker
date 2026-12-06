# Marketing

**Status: standby.** Nothing runs on a schedule and nothing posts. The agents are built and can be run by hand to
test. The engine starts when the pre-order is live (Noah, Dec 4: "honestly, as soon as we're in pre-order territory
you could begin the engine"); the Technicals session puts the link in `facts.md`, and that's the start signal.

**The dashboard:** http://localhost:5207/files/marketing/dashboard/index.html (served by the desk server, in its own
tab). Every step of each day and every finished piece (Noah, Dec 4: "I want a separate dashboard visualizing every
step, and where i can see all the final products"). Every agent records its step there with `tools/day.py`.

**The first study:** `days/2026-12-04/research.md`. **The formats to test:** the Formats piece on the desk,
`design/workshops/formats/`.

**How it will run** (Noah, Dec 4: "its key that you work on a schedule, and are autonomous, up until the point where
you actually send me the final products, and i give you the yes or revise on them during the day. I want a few trial
reels per day, and a few tiktoks too"). The plan, waiting on Noah's yes to the details:

- **On a schedule, on its own.** A scheduled task in the Claude app starts the chain every morning at 6 am Eastern.
  It runs while the app is open and the Mac is awake and online; if the Mac is asleep, it runs when the app next
  opens. Everything from research to the finished videos happens without Noah.
- **Three videos a day, one of each format.** No two of a day's videos share a structure: they differ in length,
  sound, text, pace and how the photographs are used, not only in their opening (Noah, Dec 4: "I also don't want
  trial reels to flag that our videos are identical or spam, so lets change them up structurally in ways that
  overcome that"). Each goes out as an Instagram trial reel and as a TikTok, cut for each: three and three a day.
- **Noah sees only finished videos**, by about 10 am. The batch comes to his phone as a text from Messages on this
  Mac, with one line on how the day's three differ, and the videos attached (`tools/send.py`; the number is in
  `.private/noah.md`, never anywhere else). The same batch is on the dashboard. He answers each one yes or revise,
  with a note; a revision comes back the same day. Where he answers (a reply to the text, or in this session) is
  open [?].
- **On yes, it posts.** Instagram trial reels through Meta's API at their slots. TikToks go to Noah's TikTok inbox as
  drafts, and he posts them there (posting directly needs TikTok's audit [?]). Nothing posts without his yes.
- **Trial reels need 200 followers.** Instagram allows them only for a public professional account with at least
  200 followers. So the account should open before the pre-order, with normal posts, to be ready on day one.

The chain follows Shane Duggan's reel (https://www.instagram.com/reel/DgNXYtEuCxC/, watched Dec 4). We start with
every agent and cut the ones that don't earn their keep (Noah, Dec 4: "Let's start with all of them for now and see
which ones we don't actually need").

## A day

| When | Agent (in `.claude/agents/`) | Reads | Writes |
|---|---|---|---|
| Morning | `marketing-research` | `competitors.md` | `days/<date>/research.md`, updates `competitors.md` |
| | `marketing-hooks` | today's research | adds to `hooks.md` |
| | `marketing-strategy` | `content-map.md`, `lessons.md`, `hooks.md`, research | `days/<date>/plan.md` |
| | `marketing-script` | the plan, `brand.md`, `facts.md` | `days/<date>/script.md`, `days/<date>/shots.json` |
| | `marketing-factcheck` | the script, `facts.md` | `days/<date>/factcheck.md`, sends the script back if it fails |
| | `marketing-video` | the script, the shots | `days/<date>/reel.mp4` (through `tools/render.py`) |
| | `marketing-framecheck` | the reel | `days/<date>/framecheck.md`, sends the video back if it fails |
| | `marketing-caption` | the script, `brand.md` | `days/<date>/caption.md` |
| | `marketing-replies` | new comments on our posts | `days/<date>/replies.md` |
| By 10 am | the main marketing session | the day's folder | sends Noah the finished videos, captions and replies |
| During the day | Noah | each video | yes, or revise with a note (a revision goes back to the script or video agent) |
| Noah says yes | the main marketing session | `days/<date>/approval.md` | posts each video at its slot and sends the replies |
| 3 days later | `marketing-analytics` | the post's numbers | `analytics.csv`, `days/<date>/analytics.md` |
| | `marketing-lessons` | the analytics | adds to `lessons.md` |

Every agent reads this file and `brand.md` first.

## Rules for every agent

- **Nothing leaves this Mac without Noah's yes.** No agent posts, comments, replies, sends a message, follows, likes
  or signs in anywhere. Agents write drafts into `days/<date>/`. The main session posts and sends only after Noah
  says yes to that day's review.
- **Never invent a fact.** Every claim about the iPhone, the app, a competitor or a number comes from `facts.md` or
  has a source written next to it. If there is no source, write `[?]` and leave it for Noah.
- **Writing:** plain words, short sentences, sentence case, no hype, no exclamation marks. No abbreviations (Tuesday,
  not Tue). Never italics, anywhere: scripts, captions, video text.
- **Photographs:** only our own. Noah's frames in `design/photos/lab/` and anything developed from `lab/raw/`, and
  later the reference set in docs/01 (Apple Camera and ours, same moment). Apple's own processed copy of each lab
  frame, taken by the same press of the shutter, is in `design/photos/apple/labNN__apple.jpg`, paired in
  `design/photos/apple/pairs.json`: a true same-moment comparison. Never other people's photos (the Are.na
  photos on the desk are other people's), never AI-generated images, never stock passed off as ours. A photograph
  with a recognisable person in it needs that person's OK before it's posted; mark it `[?]` in the shot list until
  Noah confirms.
- **Other accounts:** read public pages as a visitor would, a few at a time. Don't sign in, don't scrape in loops,
  and stop if a site blocks or asks for a sign-in. Note it in the day's file instead.
- **Other people's words:** learn the shape of a competitor's hook, never copy their words.
- **We never pretend to be someone else.** Anything that mentions Flecker comes from Flecker's own accounts, or from
  Noah saying he makes it. No posing as a customer or a stranger, no fake reviews, no second accounts, on Reddit or
  anywhere. Noah asked on Dec 4 about replies on Reddit written as an ordinary user ("i mean i've been using this thing
  called flecker on the app store"); the answer was no. The FTC's rule on reviews and testimonials (in force since
  October 21, 2024) bans testimonials from people who didn't really use the product, and insider praise without a
  clear disclosure, AI-written ones included. Reddit's own rules ban content manipulation and fake accounts. And a
  film camera that sells honesty can't be caught faking. Reddit is for listening, and for Noah posting as himself
  where a community allows it.

## Before going live

1. The name: Flecker, chosen 4 December (`brand.md`). On the App Store it's Flecker: Analog Film Camera, with the subtitle "Two rolls a week, ready Monday" (chosen 5 December, in place of "12 frames a week, ready Monday" once there were two rolls of 12 a week).
2. Noah's Apple Developer Program membership and the App Store record, so there is a pre-order link.
3. The Instagram account, set up as a professional account, with Meta's API connected. Noah does the sign-ins.
   This gives posting, comment replies, our own numbers, and other business accounts' public numbers.
4. The narrator voice [?]. Until then the video uses the Mac's Daniel voice as a stand-in.
5. Music [?]. None until there's a licensed source.
6. Delivery: a text to Noah's phone from Messages on this Mac, with one line on how the batch differs
   (`tools/send.py`). Not yet tested: the first test text goes only on Noah's OK. Where he answers yes or revise,
   and the posting times, are open [?].
7. TikTok and YouTube: posts made through their APIs stay private until each platform reviews our app. Instagram
   first.
8. EB Garamond for the video's text. Until it's installed, `tools/render.py` uses Georgia.

## Files

- `brand.md` — the name, what the app is, the voice, the call to action.
- `facts.md` — claims we can make, each with its source.
- `competitors.md` — the watch list.
- `hooks.md`, `content-map.md`, `lessons.md` — what the agents learn and plan with.
- `days/<date>/` — one folder per day.
- `analytics.csv` — one row per post.
- `tools/render.py` — turns a shot list and a voice track into a 1080 by 1920 reel.
- `tools/day.py` — records each step and each finished piece for the dashboard (`days/<date>/day.json`).
- `tools/send.py` — texts a finished batch to Noah (`--dry-run` to see it first).
- `dashboard/index.html` — every step and every finished piece.

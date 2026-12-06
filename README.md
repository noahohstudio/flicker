# Flicker

An iPhone film camera. You get twelve frames a week on one film, chosen before your first frame, and the photos arrive
every Monday at 8 am. The engine develops each raw frame into its film: Blush, Mono or Color.

By Noah Oh. Shown as Day 30 of [30 days](https://noahohstudio.github.io/IDC_30_days/#d30), for Interactive Design
Concepts at The Cooper Union.

## What's here

- `app/`: the iPhone app (SwiftUI), and Flicker Lab, the capture app that saves an untouched raw frame (Bayer RAW, DNG).
  `app/SPEC.md` is the spec for porting the chosen prototypes to SwiftUI.
- `engine/`: Flicker's shared Swift package, run by the app and the Mac tools alike. `FlickerDevelop` is the film
  engine (Core Image) and `flicker-develop` runs it on a DNG; `FlickerRoll` is the Monday Lab Day clock, rolls and
  frames, and `flicker-clock` checks its rules.
- `design/`: the HTML prototypes and workshops (camera, film sheet, gallery, brand, typeface, store), and the lab frames
  developed in every film.
- `docs/`: the camera and film pipeline, the product, launch, review and the privacy policy.
- `marketing/`, `technicals/`: launch notes and the technical status page.

Build the engine with `swift build -c release` in `engine/`, then:

```
engine/.build/release/flicker-develop --out OUT --size 2000 --stocks day,mono,digi FRAME.dng
```

Kept off this repo: the raw lab rolls, builds, private notes, other people's photos, and frames where friends' faces show.

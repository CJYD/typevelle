# Typevelle

*Typography in motion.*

Typevelle is a macOS companion app for DaVinci Resolve Studio. It reads the
transcript of the timeline you have open, helps you pick the lines worth
putting on screen, and adds them to Resolve as native, editable Fusion Text+
titles that appear word by word as you speak.

- Make a title from the transcript in three clicks.
- Four layouts (Stack, Line, Column, Cascade), each with one emphasized
  "big word" you can color.
- Motion presets that start fast and settle slowly, with exits that lead
  the eye toward the next title.
- Titles go onto their own "TYPEVELLE — Titles" tracks. Your clips, audio
  and other tracks are never moved or changed.

The full guide to every control is in [docs/MANUAL.md](docs/MANUAL.md).

## Requirements

| | |
|---|---|
| Mac | Apple silicon, macOS 14 or later |
| Resolve | DaVinci Resolve Studio 21.2.1 (other versions are refused until tested) |
| Project | Stored in a local project library (network and cloud libraries are read-only) |
| Python | Python 3 at `/usr/local/bin/python3` (the python.org installer puts it there) |
| Build tools | Xcode Command Line Tools (`xcode-select --install`) |

## Install

1. In Resolve, open **Preferences → System → General** and set
   **External scripting using** to **Local**. Restart Resolve.
2. Clone the repository and build the app:

   ```bash
   git clone <repository-url> typevelle
   cd typevelle
   scripts/build.sh
   ```

   The app is built to `dist/Typevelle.app`.
3. Open `dist/Typevelle.app`, or copy it to your Applications folder first.
   The build is signed for local use only. If macOS blocks it, right-click
   the app and choose **Open**.

To make a versioned ZIP and test a clean install and removal, run
`scripts/package.sh`. The ZIP and its checksum are written to `dist/`.

To uninstall, quit Typevelle and delete the app. Its saved plans, styles
and title records are in `~/Library/Application Support/Typevelle`. Delete
that folder too if you no longer need them.

## Quick start

1. Open your project and timeline in Resolve, then open Typevelle. The top
   bar shows the timeline name, resolution and frame rate when connected.
   No Resolve handy? Choose **Studio → Open White Stack Study** for an
   offline sample.
2. If the **Script** panel is empty, transcribe the clip in Resolve
   (right-click the clip, **Audio Transcription → Transcribe**), then press
   **⌘R** in Typevelle. You can also import SRT, VTT or JSON from the
   **⋯** menu in the Script panel.
3. Make a title: in **Script**, click the first word of a line, click the
   last word, pick a look and press **Make title**. Or press
   **Suggest titles** to have Typevelle pick lines for you.
4. Adjust it in the inspector on the right (**Text**, **Layout**,
   **Motion**) and drag it in the preview. Press **Space** to preview the
   animation.
5. Tick the titles you want in the **Titles** list, press
   **Add to Resolve**, choose **This timeline** or **A copy of this
   timeline**, and press **Add titles**.
6. Save your project in Resolve.

Titles already added are marked **Added to Resolve** and left out of later
reviews, so they are never added twice. To remove one, select it in Resolve
and choose **Studio → Remove Selected Typevelle Title…**.

## Privacy

Typevelle works entirely on your Mac. It sends nothing to the internet and
does not need an account. Transcripts, plans and styles stay in
`~/Library/Application Support/Typevelle`.

## Development

```bash
scripts/test.sh    # Python and Swift tests, no Resolve needed
scripts/build.sh   # builds dist/Typevelle.app
```

- `desktop/` is the SwiftUI app.
- `typevelle/` is the Python bridge that talks to Resolve's scripting API.
  The app starts it for each request and it exits when done.
- `tests/` holds the tests. `AGENTS.md` has rules for AI coding agents
  working in this repository.

## Known limitations

- Only Resolve Studio 21.2.1 has been tested, and other versions are refused.
- Only timelines with square pixels are supported.
- Clips with speed changes, compound clips and nested timelines don't
  provide a usable transcript.
- Layout spacing is measured with Avenir Next. Other fonts may sit a
  little tighter or looser.
- Builds are signed for local use only and are not notarized for
  distribution.

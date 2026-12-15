# Typevelle · 0.3.0

A local Apple silicon desktop companion for DaVinci Resolve Studio. This
build is for the disposable Typevelle lab. Other projects cannot receive
generated titles or removals. [Live checklist](TASKS.md) · [Install and
compatibility](docs/INSTALL.md) · [Specification](docs/SPECIFICATION.md)

## Try the white typography study

1. Open the adjacent Typevelle.app and choose **Studio → Open White Stack
   Study**. This sample works offline. Click the canvas and press Space.
2. Pick the oversized word in the inspector. Edit its text, font, face,
   fill, size, start frame or offsets. Shift-drag moves the selected word.
   Drag without Shift to move the whole group.
3. Change the first title’s exit direction. The next included title
   inherits slide or drift travel in the same plan. Turn off **Follow
   previous exit** for independent control. **Aim exit toward next title**
   uses the two positions and canvas aspect. The study is reset on reopen.
4. Save a preset to reuse the look on the same number of elements.
   Presets store element styles and timing separately from the dialogue.
   Review the [rendered example](../Typevelle-White-Stack.mp4).

## Work with the lab

Open **Typevelle — Motion Lab 01** and a timeline with the synthetic
speech. Keep this checkout and its local media in place. Press ⌘R to
leave the study and load the active timeline. Analyze the transcript or
press ⌘N for manual text. Approve suggestions with Include. Use White stack
for timed words, or enter two labels separated by a vertical bar and use
Build layout. For animated numbers enter an integer from 0 to 9999999 and
enable Count from zero. The inspector also exposes independent stages,
keyframes and render quality.

Review included titles, then generate on a new copy. Keep Resolve idle
during generation. Inspect the resulting native clips on the Edit and
Fusion pages. Save the project in Resolve. Refresh to bind to the copy.
Draft undo stays inside Typevelle. For one unchanged generated title,
select it in Resolve and use the Studio removal command. Review the
displayed track and range before confirming. Avoid removal after external
edits, since some effects may be invisible to the scripting interface.

## Development

Run `scripts/test.sh` for offline Swift and Python tests, `scripts/build.sh`
for a local build or `scripts/package.sh` for tests and a staged install
and removal. Run `python3 -m typevelle.probe` for a redacted local probe.
Live test commands create timelines. Read [test precautions](docs/TESTING.md)
first. [Acceptance](docs/ACCEPTANCE.md) · [API research](docs/RESOLVE_API_RESEARCH.md)
· [Performance](docs/PERFORMANCE.md) · [Roadmap](docs/ROADMAP.md)

## Word motion and portable presets

Watch [individual entrances](../Typevelle-Word-Motion.mp4). Select a word
and turn on **Custom word entrance** to choose its motion, duration, easing
and travel. Duration ends by the group exit. Turn it off to inherit the
group entrance again. Timing is local to the title.

Use **Presets → File** to export or merge local JSON libraries. Existing
preset IDs take priority on import. Right-click to favorite or organize
a preset. Editing a built-in creates a local copy. Imported data is
validated against supported style and motion fields. The library excludes
phrase wording. Names and collection labels are included in exports.

The **Titles** menu includes or excludes drafts in bulk. It can copy the
selected draft’s typography, position, main motion or render profile to
other included titles. Check changed items again before generating.
Jobs are limited to 300 titles. See [release review](docs/RELEASE.md).

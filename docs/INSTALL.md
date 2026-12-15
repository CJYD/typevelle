# Typevelle 0.3.0 · private lab build

## Compatibility

Apple silicon arm64. Compiled with a macOS 14 deployment target, tested
on macOS 27.0.1 on an M3 Max. Live integration accepts Studio 21.2.1.7
only. It uses the locally installed Resolve scripting module and
`/usr/local/bin/python3` (tested with 3.13.5). Resolve must be running,
with external scripting set to Local and an active timeline. The Swift
study can run without those prerequisites. No Intel or Windows build.
No changes to the Resolve bundle, system extensions or startup agents.

## Install, update and remove

Run the adjacent app directly or expand Typevelle-0.3.0-macOS-arm64.zip
and copy Typevelle.app to your user Applications folder. No administrator
access is needed. Keep one running instance. The local signature is ad
hoc. If macOS blocks a transferred copy, use the checkout on the build
machine and rebuild locally. Leave system security settings in place.
The included SHA-256 file checks transfer integrity.

Updates are manual. Quit Typevelle, keep a backup of the previous bundle
and local data, and install the next tested build. To uninstall, quit
and move just the application to Trash. This leaves existing Resolve clips,
media and drafts intact. To retire local data separately, archive
`~/Library/Application Support/Typevelle` first. Removing Jobs loses
receipt-based removal for older titles. Retain the checkout’s .local
directory while Resolve still references its synthetic media.

## Troubleshooting and privacy

- Bridge unavailable — verify the exact interpreter path and Studio build,
  active timeline and local scripting preference. Refresh with ⌘R.
- Missing words — check enabled audio tracks and source transcription.
  Import UTF-8 SRT, VTT or timed JSON using the dialogue import control.
  Repeated clips are mapped individually. Review any warnings about
  ambiguous or unsupported media.
- No generation — offline studies and unbound projects cannot generate.
  Use the bound local lab with square pixels, include at least one valid
  title and check available fonts. Source checkouts without the lab
  binding build with generation disabled.
- Stopped job — inspect the named review copy, new tracks and audio locks.
  Compare verified entries in Jobs with the actual clips. Avoid retrying
  a partial job on the copy. See [recovery](TESTING.md).
- The app has no cloud service, telemetry or background worker. Draft files
  may contain dialogue, including imported cues. Job receipts contain local
  IDs and graph fingerprints. The lab package contains a hash of the bound
  project ID. Keep this package private. Reference stills are made in a
  temporary directory and displayed from memory.

## Plan revisions

Refresh loads an exact saved revision when available. Use Studio →
Recover Previous Drafts to append compatible titles from the most recent
different saved revision on the same lab timeline. An unchanged rate and
origin are required. Inspect word timing and positions manually before
including them. Archive Older Plan Cache moves earlier bound revisions
to an Archived folder in Application Support. It keeps the current plan,
other timelines, presets, receipts and legacy files without identity data.

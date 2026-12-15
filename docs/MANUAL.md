# Typevelle Manual

This manual covers every part of the Typevelle window and every setting.
For installation, see the [README](../README.md).

## Contents

1. [How Typevelle works](#1-how-typevelle-works)
2. [The window](#2-the-window)
3. [Script panel](#3-script-panel)
4. [Titles list](#4-titles-list)
5. [Preview](#5-preview)
6. [Motion strip](#6-motion-strip)
7. [Inspector: Text](#7-inspector-text)
8. [Inspector: Layout](#8-inspector-layout)
9. [Inspector: Motion](#9-inspector-motion)
10. [Editing one word](#10-editing-one-word)
11. [Styles](#11-styles)
12. [Suggesting titles](#12-suggesting-titles)
13. [Adding titles to Resolve](#13-adding-titles-to-resolve)
14. [Removing titles](#14-removing-titles)
15. [Compact mode](#15-compact-mode)
16. [Menus and keyboard shortcuts](#16-menus-and-keyboard-shortcuts)
17. [Plans, saving and undo](#17-plans-saving-and-undo)
18. [Troubleshooting](#18-troubleshooting)

---

## 1. How Typevelle works

Typevelle connects to the timeline that is open in Resolve. It reads the
timeline's resolution, frame rate and the transcript of its dialogue. You
build a **plan**: a list of draft titles, each with its words, look,
position and motion. Nothing is written to Resolve while you work on the
plan.

When you choose **Add to Resolve**, Typevelle adds the titles you included
as native Fusion Text+ clips. Each title is one clip with a separate text
layer for every word, so you can still edit everything in Resolve's
Inspector and Fusion page. The titles keep working after Typevelle is
closed.

Typevelle never moves, trims or changes your existing clips. While it adds
titles, it locks your audio and subtitle tracks briefly so nothing can
ripple, then unlocks them. After every step it checks that the rest of the
timeline is unchanged, and it stops if anything else moved.

## 2. The window

**Top bar**

| Control | What it does |
|---|---|
| Sidebar button | Shows or hides the Script and Titles panels. |
| Status dot | Green when connected to a timeline, amber for the offline sample. |
| Timeline name, size and frame rate | The Resolve timeline Typevelle is working with. |
| Refresh | Reads the timeline again (⌘R). Do this after editing in Resolve. |
| Inspector button | Shows or hides the inspector on the right. |
| Compact button | Switches between the full workspace and compact mode. |

**Bottom bar**

The left side shows status messages, such as what was just added or why
something stopped. On the right, **Add to Resolve · N** opens the review for
the N included titles. While titles are being added, this button becomes
**Cancel**.

## 3. Script panel

The Script panel shows the transcript as readable paragraphs. Each
paragraph starts with its time on the timeline. Words already used in a
title are shaded, and the selected title's words are shaded more strongly.

**Making a title from the script**

1. Click the first word.
2. Click the last word. Clicking outside the selection extends it, and
   clicking inside it starts again from that word.
3. In the box that appears, pick a look (Stack, Line, Column, Cascade or
   a saved style) and press **Make title**, or press Return.

**Clear selection** cancels. Clicking a shaded word with no selection
active selects the title that uses it. Hold Shift to start a new selection
on a shaded word instead.

New titles last at least as long as the spoken words plus about half a
second, and each word appears when it is spoken.

**Search script** filters the paragraphs and highlights matching words.
⌘F jumps to it and Esc clears it.

**⋯ menu**
- **Dialogue source** reads all enabled audio tracks, or one track such as
  A2 if several people are miked separately.
- **Import SRT, VTT or JSON…** uses a subtitle or transcript file instead
  of Resolve's transcript. Files must be UTF-8 and under 8 MB.

**Suggest row**
- The mode menu sets what kind of lines to look for (see
  [Suggesting titles](#12-suggesting-titles)).
- **Suggest titles** adds suggestions to the Titles list (⇧⌘T).
- The sliders button opens **Suggestion settings**.

Where the transcript comes from, in order of preference: Resolve's own
transcription of the source clips, the timeline's subtitle track, then a
file you import. If the Script panel is empty, transcribe the clip in
Resolve and press ⌘R.

## 4. Titles list

The Titles list shows every draft title in timeline order. Each row has:

- **Include circle.** Filled means the title goes into the next
  **Add to Resolve**. Click it to include or leave out the title.
- **Text** of the title.
- **Time** on the timeline and a **reason**:
  - *Transcript*: made from the Script panel.
  - *Manual*: made with the + button.
  - *Number or specification*, *Comparison or opinion* and similar: why
    it was suggested.
  - *Added to Resolve*: already on the timeline, and left out of reviews.
  - *Recovered · verify sync*: brought back after the timeline changed in
    Resolve. Check its timing before including it again.

Click a row to select the title. **+** adds a blank title at Resolve's
playhead (⌘N), and **−** deletes the selected draft.

**⋯ menu** (also in the **Titles** menu bar menu)

| Item | What it does |
|---|---|
| Include valid drafts | Includes every draft that fits on the timeline. |
| Exclude all | Leaves every draft out. |
| Delete titles that aren't included | Deletes drafts that aren't included. Titles already added to Resolve stay in the list. |
| Copy typography | Copies the selected title's fonts and colors to every included title. |
| Copy position | Copies the selected title's position to every included title. |
| Copy motion | Copies the selected title's entrance and exit to every included title. |
| Copy render profile | Copies the selected title's render quality to every included title. |

Titles changed by a copy are left out until you include them again, so you
can check them first.

## 5. Preview

The preview shows the frame at the timeline's resolution and aspect
ratio, with the selected title and any included titles that are on screen
at the same moment.

**Mouse and trackpad**

| Action | Result |
|---|---|
| Click a title | Selects it. |
| Drag a title | Moves the whole title. It snaps to edges, the center and safe areas. Hold ⌥ to place it freely. |
| Double-click a word | Edits that word on its own (see [Editing one word](#10-editing-one-word)). |
| Drag a word while editing words | Moves just that word. ⇧-drag also moves a single word. |
| Drag the square handle | Resizes the title, or the word when editing one word. |
| Drag empty space | Pans the view. |
| Pinch | Zooms. |

**Keyboard** (click the preview first)

| Key | Result |
|---|---|
| Arrow keys | Nudge 1 pixel, or 10 with ⇧. With the grid on, move one grid square. |
| Space | Plays or pauses the preview. |
| F | Fits the frame to the window. |
| Delete | Deletes the selected draft. |
| Esc | Goes back from editing one word to the whole title. |

**Toolbar**

| Control | What it does |
|---|---|
| Camera | Puts the current Resolve frame behind the preview so you can see your footage. |
| Target | Moves Resolve's playhead to the selected title. Use it before the camera to see the right frame. |
| Fit | Fits the whole frame between the side panels (⌘0). Blue when fitted. |
| − / + | Zoom out and in (⌘− and ⌘+). Zoom keeps the selected title in place on screen. |
| Zoom % | The true zoom, where 100% is one screen pixel per timeline pixel. Click it for Fit, Actual pixels (⌘1), 25%, 50% and 200%. |
| Safe areas | Shows the action-safe (outer) and title-safe (inner) dashed boxes. |
| Snap | Snaps titles to edges, the center and safe areas while dragging. |
| Grid | Shows a snapping grid inside the title-safe area. Titles snap to grid points and the arrow keys move one square. The menu next to it sets the size: 2×2, 4×4, 6×6, 8×8 or 12×12. |
| Motion path | Draws the path the selected title travels. |
| Remove frame | Appears when a Resolve frame is shown. Removes it. |

The preview is a close approximation. Resolve's render is the final word
on exact spacing, shading and motion blur.

## 6. Motion strip

The strip under the preview shows the selected title's timing from its
first frame to its last.

| Part | What it does |
|---|---|
| Stack icon | Plays all included titles in sequence instead of only the selected one. |
| Playback buttons | First frame, previous frame, play or pause, next frame, last frame. |
| Timecode | The timeline timecode of the current frame. |
| Frame count | The current frame within the title and its length. |
| Entrance / Hold / Exit | The frame ranges of each stage. |
| Blue bar | Entrance. Drag its edges to change when it starts and ends. |
| Green bar | Exit. Drag its edges to change when it starts and ends. |
| Diamonds | Custom keyframes. |
| Small ticks | When each word appears. |

Click or drag anywhere in the strip to scrub.

## 7. Inspector: Text

The top of the inspector shows the title, the **Style** menu (see
[Styles](#11-styles)) and the **Include** checkbox. For titles with
separate words, a row of word chips follows: **All words** edits the
whole title, and clicking a word edits only that word. Under the chips
are the **Text**, **Layout** and **Motion** tabs.

### Look

Every look shows the words in reading order, emphasizes one big word, and
brings words in one at a time as they are spoken.

| Look | Arrangement |
|---|---|
| Stack | Words before the big word on a line above it, words after it on a line below. |
| Line | All words on one line, with the big word about twice the size. |
| Column | Left-aligned lines, with the big word on its own line. |
| Cascade | Like Column, but each line steps further to the right. |

Switching looks keeps your big word, colors, fonts and word timing. The
title moves inward if needed so every word stays inside the title-safe
area. Titles can have up to 12 words.

**More menu**

| Item | Result |
|---|---|
| Plain text | Removes the separate words. The title becomes one block of text with no big word. |
| Captions with active word | Two-line caption where each word changes color as it is spoken. |
| Stagger letters | Splits a short word (up to 12 characters) into letters that enter one after another. |
| Product comparison | Two labels side by side. Type them separated by a vertical bar, for example `FX5 \| FX3`. |
| Pros and cons | Two labels in green and red. Type them separated by a vertical bar. |
| Chapter heading | A small label over a large heading. Type them separated by a vertical bar. |
| Lower third | A name and description in the lower left. Type them separated by a vertical bar. |

### Plain text titles

A plain text title shows a **Title text** box. If the text is a whole
number, **Count up from zero** animates it counting up during the
entrance, from 0 up to 9,999,999.

### Type

| Control | What it does |
|---|---|
| Font | Fonts installed on your Mac that Resolve's Fusion can use. A warning appears if a style is missing in Resolve. |
| Color well (right) | Text color for every word except a big word with its own color. |
| Face | The weight or style, such as Regular, Bold or Heavy. |
| Size | Text size. For word titles, every word scales together and keeps its proportions. |
| Spacing | Letter spacing. |

### Big word

Colors the emphasized word.

- Click a swatch to use it. The selected swatch has a blue ring.
- The color well on the right picks any color for this title only.
- **+** opens the color picker and saves your pick as a new swatch.
- Right-click a swatch to **Change Color…** or **Remove Swatch**.
- You can keep up to five swatches. They are remembered between sessions.

Changing the font or the other words' color never overwrites the big
word's color.

### Spacing and shading (plain text titles)

| Control | What it does |
|---|---|
| Case | Converts the text to UPPERCASE, lowercase or Title Case. |
| Ink | The color used for outlines, shadows and the highlight box. |
| Lines | Space between lines. |
| Words | Space between words. |
| Outline | Outline thickness. |
| Outline only | Shows only the outline, with a hollow fill. |
| Shadow | Drop shadow strength. |
| Highlight | Opacity of a box behind the text. |

## 8. Inspector: Layout

**Position** (whole title)

| Control | What it does |
|---|---|
| 9-point grid | Moves the title to a corner, an edge center or the middle of the frame, 10% in from the edges. |
| X, Y | Exact position of the title's center. 0 is left or top, 1 is right or bottom. |
| % / px | Shows X and Y as fractions or as timeline pixels. |

For exact, repeatable placement, turn on the grid in the preview toolbar.

**Offset from title** (one word)

X and Y set how far the word sits from the title's center. **Rebuild
stack layout** puts every word back where the current look places it.

## 9. Inspector: Motion

### On screen

**In** and **Out** are the title's first frame and the frame after its
last on the timeline. **Timecode…** opens a sheet where you can enter
these, and the entrance and exit boundaries, in frames, seconds or
timecode, including drop-frame. If a warning appears, **Fit motion to
length** rescales the entrance and exit to fit.

### Entrance

| Control | What it does |
|---|---|
| Continue from previous title | Enters in the direction the previous included title left, so the eye follows from one to the next. On by default. Changing the style or direction turns it off for this title. |
| Style | None, Fade, Slide, Drift and fade, Scale, Pop, Letter spacing, Type on or Turn. |
| Feel | How the motion accelerates (see below). |
| Length | How many frames the entrance takes. |
| Direction | For Slide and Drift. The arrows set the direction of travel, and the slider sets how far it travels as a share of the frame height. A custom angle is shown below when the title points at another title. |

**Feel**

| Feel | Entrance | Exit |
|---|---|---|
| Snappy | Starts fast and settles slowly. | Starts slowly and speeds away. |
| Smooth | A gentle ease. | A gentle ease that speeds up. |
| Bouncy | Overshoots, then settles. | Pulls back, then leaves. |
| Even | Constant speed. | Constant speed. |

Snappy is the default. Because exits mirror entrances, one title's exit and
the next title's entrance read as one continuous movement. **Custom**
appears when you set a curve under Advanced.

### Exit

Exit has the same controls as Entrance. **Point exit at next title** aims
the exit toward the next included title's position, and turns on that
title's **Continue from previous title**, so the movement leads from one to
the other.

### Transition to next title

Links this title to the next included one.

| Type | Result |
|---|---|
| Hard cut | This title ends as the next begins. |
| Sequential fades | This title fades out, then the next fades in. |
| Crossfade | They fade across each other. |
| Synchronized travel | Both move in the same direction during the overlap. |
| Match position | This title travels to where the next one sits. |
| Paired scale | Both scale during the overlap. |

**Length** is the transition's length in frames, and **Delay** shifts the
next title's entrance later within its clip. **Apply to next included
title** creates the link, and **Unlink and keep timing** removes it but
keeps the frames as they are. Overlapping titles go on separate tracks
automatically.

### Advanced

| Control | What it does |
|---|---|
| Entrance and Exit frames | Exact start and end frames, the movement curve, the fade curve and the angle in degrees. |
| Fit motion to length | Rescales both stages to the title's length. |
| Render quality | **Performance** uses a single layer and only works with plain text. **Balanced** is the default. **Cinematic** adds motion blur in Resolve, which the preview doesn't show. Changing quality leaves the title out until you include it again. |
| Custom keyframes | Animate X offset, Y offset, Scale, Rotation, Opacity, Tracking or Text reveal at chosen frames. Pick a property, set the frame (**Here** uses the current frame), set a value and curve, then **Add or replace**. Click a keyframe in the list to move, update or remove it. |

## 10. Editing one word

Click a word chip in the inspector or double-click the word in the
preview. The note under the chips says you're editing one word. Text,
Layout and Motion then apply only to that word:

- **Text** sets the word itself, and **Make this the big word** emphasizes
  it instead. It also has the word's font, face, color, size, spacing and
  shading. Caption titles also show the color the word turns while spoken.
- **Layout** sets the word's offset from the title's center.
- **Motion** has **Appears** (the frame the word comes in) and **Own
  entrance for this word**, which gives the word its own style, feel,
  length and direction. Every word leaves with the title's exit.

Press Esc in the preview, or click **All words**, to go back to the whole
title.

## 11. Styles

A style saves a title's type, position and motion so you can reuse the
look. The words aren't saved.

- **Style → Apply to this title** applies a saved or built-in style.
  Timing scales to the title's length. A style saved from a word title
  needs a title with the same number of words.
- **Style → Save as new style…** saves the selected title's look under a
  name.
- **Style → Manage styles…** opens the style browser:

| Control | What it does |
|---|---|
| Search | Filters by name. |
| Collection | Shows All, Favorites, My presets or one of your collections. |
| File | Import JSON…, Export my presets… and Reset filters. |
| Apply | Applies All, or only the Type, Layout or Motion of a style. |
| Right-click a style | Favorite, Set collection…, Duplicate, Rename or Delete. |

Built-in styles can't be changed. Editing one saves a copy. Imported files
are checked, and anything that isn't a valid style is refused.

## 12. Suggesting titles

**Suggest titles** finds the lines most worth a title in the chosen range.
It skips lines that already have a title, spreads its picks across the
range rather than bunching them up, and trims dangling words like "that"
or "but" from the ends. Suggestions use the look chosen in the Script
panel's selection box, alternate left and right of center so they don't
cover a speaker, and arrive unticked so you can review them.

**Modes**

| Mode | Favors |
|---|---|
| Minimal | Few, complete thoughts. |
| Cinematic | Phrases about light, image and filmmaking. |
| Product Review | Numbers, specifications, comparisons and opinions. |
| Kinetic | Short phrases that pop in. |
| Captions | Every line, as captions at the bottom of the frame. |
| Educational | Explanations, steps and takeaways. |
| Manual | Nothing. Make titles yourself. |

**Suggestion settings**

| Setting | What it does |
|---|---|
| Range | Whole timeline, First minute, Next minute from the playhead, or Custom. |
| Titles per minute | How many titles to aim for. |
| At most N words each | Longest suggested phrase. |
| At least N s between titles | Minimum gap between suggestions. |
| Lines for one-line titles | Wraps plain text titles onto up to four lines. |
| Shortest title | Minimum time on screen, 1.5 seconds by default. |
| Motion strength | Scales how far titles travel. |
| Highlight each word as it's spoken | Captions mode only. |
| Priority words | Comma-separated words, such as product names, to favor. They also become the big word when they appear. |
| Add whole range as one title | Makes one title from all the words in the range. |

The big word is chosen in this order: a priority word, then a number, then
the longest word. You can change it with **Make this the big word**.

## 13. Adding titles to Resolve

Press **Add to Resolve** to open the review. It lists each included title
with its entrance, exit and time, and whether it follows the previous
title's exit. A warning icon marks a title outside the timeline or with
invalid timing, and **Missing font** marks a font Resolve can't use. Both
must be fixed before you can add.

**Add to**
- **This timeline** puts the titles on Typevelle's own
  "TYPEVELLE — Titles" tracks at the top of the open timeline. It reuses
  those tracks where there is room and adds a track only where titles
  overlap. A track counts as Typevelle's only if Typevelle made every clip
  on it.
- **A copy of this timeline** duplicates the timeline first and adds the
  titles to the copy. The original stays exactly as it is.

**Export JSON…** saves the reviewed plan as a file. **Add titles** starts
the job. Keep Resolve idle until the status bar says the titles were
added. If something stops the job, the status bar and an alert say how
many titles were placed and which one to check. Typevelle never retries on
its own.

Before writing, Typevelle checks:
- that the project and timeline are still the same ones,
- that the timeline hasn't changed since the last refresh (press ⌘R if
  asked),
- that video track 1 is unlocked, because Resolve needs it to create
  titles,
- and that Resolve isn't rendering.

Afterwards, the added titles are marked **Added to Resolve**. Save your
project in Resolve.

## 14. Removing titles

1. In Resolve, select one title that Typevelle added.
2. In Typevelle, choose **Studio → Remove Selected Typevelle Title…**.
3. Check the track and frames shown, then click **Remove**.

Typevelle only removes a clip it has a record of adding, and only if the
clip hasn't been changed since. Edited titles are kept. Removing a title
leaves its track in place, and you can delete an empty track in Resolve.
Typevelle's undo can't bring a removed title back.

## 15. Compact mode

Compact mode (⇧⌘M) shrinks the window to a narrow strip that fits beside
Resolve. It has a small preview, **Suggest**, **+** for a new title, a title
picker, play, and the full inspector. Everything is shared with the full
workspace, so switching back loses nothing.

## 16. Menus and keyboard shortcuts

| Shortcut | Action |
|---|---|
| ⌘Z / ⇧⌘Z | Undo or redo a draft change (Typevelle only, not Resolve). |
| ⌘F | Search the script. |
| ⌘S | Save the plan. |
| ⌘R | Refresh from Resolve. |
| ⌘N | New title at Resolve's playhead. |
| ⌘D | Duplicate the selected title. |
| ⇧⌘T | Suggest titles. |
| ⇧⌘M | Toggle compact mode. |
| ⌘+ / ⌘− | Zoom in or out. |
| ⌘0 | Zoom to fit. |
| ⌘1 | Actual pixels. |
| Return | Make title from the script selection, or confirm a sheet. |

**Studio menu** also has:
- **Open White Stack Study**: an offline sample to try the app without
  Resolve.
- **Recover Previous Drafts**: brings back drafts from an earlier version
  of this timeline's plan, unticked.
- **Archive Older Plan Cache…**: moves older saved plans for this timeline
  aside, keeping the current plan and your styles.
- **Remove Selected Typevelle Title…**: see
  [Removing titles](#14-removing-titles).

**Titles menu** has Suggest Titles and the bulk actions from the Titles
list.

## 17. Plans, saving and undo

- Plans save automatically a moment after each change, when you switch
  timelines, and when you quit. ⌘S saves right away.
- Each timeline has its own plan. Reopening a timeline brings its plan
  back.
- If the timeline changes in Resolve, its plan comes back unticked with
  "Recovered · verify sync", because the speech may have moved. Titles
  Typevelle already added are recognized and marked **Added to Resolve**.
- Undo and redo cover draft changes in Typevelle, about 60 steps. They
  don't undo anything in Resolve.
- Everything is stored in `~/Library/Application Support/Typevelle`: plans,
  styles, and the records of titles added (under `Jobs`). The grid,
  zoom options and color swatches are stored in macOS preferences.

## 18. Troubleshooting

| Message or problem | What to do |
|---|---|
| "Open Resolve Studio and check External scripting > Local" | Open Resolve, set **Preferences → System → General → External scripting using** to **Local**, restart Resolve, then press ⌘R. |
| "Bridge unavailable. Check local Python and Resolve scripting." | Make sure Python 3 is installed at `/usr/local/bin/python3` and Resolve is running. |
| "Untested Resolve build" | Typevelle has only been tested with Resolve Studio 21.2.1. |
| Script panel is empty | Transcribe the clip in Resolve and press ⌘R, or import SRT, VTT or JSON. Words from clips with speed changes, compound clips or nested timelines are left out on purpose. |
| "Read-only" project | The project is in a network or cloud library. Typevelle only adds titles to local libraries. |
| "Timeline changed. Refresh before continuing" | Press ⌘R, check the titles, then add again. |
| "Unlock video track 1" | Unlock V1 in Resolve and add again. |
| Text looks different in Resolve | The preview approximates Resolve's text engine. Check the title in Resolve's viewer, and use a font marked as available. |
| A title is hidden behind a graphic | Use the camera button to show your footage in the preview, then move the title. Titles go on top, but white text over a white graphic won't stand out. |

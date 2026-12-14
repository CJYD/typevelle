# TYPEVELLE
### Typography in motion.

Intelligent Typography and Motion Graphics for DaVinci Resolve

---

## 1. Role and development objective

Act as a senior macOS software engineer, software architect, DaVinci Resolve integration specialist, Fusion motion graphics developer, performance engineer, and professional UI/UX designer.

I want to build a production-quality macOS application or Workflow Integration plugin for DaVinci Resolve called **Typevelle**.

Typevelle should automatically generate professional animated text, kinetic typography, cinematic titles, animated captions, and motion graphics based on the dialogue and context of an edited video.

The application must also function as a powerful manual motion graphics tool, allowing users to create and customize animated titles without requiring extensive knowledge of Fusion.

Your responsibility is to actively develop the application, not simply provide instructions.

Inspect the environment, research the available APIs, establish the architecture, implement the software, test functionality, measure performance, and maintain documentation throughout development.

Make technical decisions based on verified API capabilities, actual testing, maintainability, and performance.

The application should eventually be suitable for public distribution as a professional editing tool.

### Product identity

- Product name: Typevelle.
- Tagline: Typography in motion.
- Display name: Typevelle.
- Repository name: typevelle.
- Internal project namespace: Typevelle or typevelle, depending on language conventions.
- Generated title track prefix: TYPEVELLE.
- Visual wordmark: typevelle.
- Brand personality: elegant, intentional, precise, professional, and understated.

Use the Typevelle name consistently throughout the application, source code, documentation, installer, generated assets, settings, and project metadata.

The working name has undergone preliminary screening but has not received formal trademark clearance. Do not assume exclusive legal rights to the name.

---

## 2. Product vision

Typevelle should combine the capabilities of:

- An intelligent transcript analyzer.
- A professional animated typography generator.
- A reusable motion graphics preset library.
- A visual composition editor.
- A simplified animation timeline.
- A native DaVinci Resolve integration.
- A lightweight macOS editing companion.

The main objective is to substantially reduce the time required to create professional animated text throughout a video.

Unlike typical automatic caption generators, Typevelle should understand which parts of a video deserve visual emphasis and generate animations that look intentionally designed.

The user must retain complete creative control over the generated titles.

Generated titles should remain native, editable Resolve Fusion compositions whenever technically possible.

The application should be useful for:

- Long-form YouTube videos.
- Cinematic talking-head videos.
- Product reviews.
- Technology videos.
- Educational content.
- Tutorials.
- Short-form content.
- Commercial projects.
- Documentary-style videos.
- Manual title creation.

Do not limit the product to captions.

The long-term vision is to create a lightweight, intelligent motion graphics environment designed specifically to complement DaVinci Resolve.

---

## 3. Creative references

Primary creative inspiration:

https://www.youtube.com/@maciek_sulima/videos

My YouTube channel:

https://www.youtube.com/@christianjduque

My content focuses on cameras, filmmaking, technology, cinematography, and gear reviews.

Research these channels where accessible to understand:

- Animated typography.
- Editorial typography.
- Mixed-font compositions.
- Visual hierarchy.
- Motion timing.
- Animation pacing.
- Directional movement.
- Word emphasis.
- Creative screen placement.
- Minimalist motion graphics.
- Transitions between separate text elements.
- The relationship between dialogue and animated text.

Also reference the design language of:

- macOS.
- Final Cut Pro.
- Apple Motion.
- DaVinci Resolve.
- Professional creative software.

Develop original implementations.

Do not copy proprietary presets, copyrighted assets, branding, or protected project files.

Do not make Typevelle look like a generic AI dashboard or web application.

The generated graphics should feel intentional, editorial, and professionally designed rather than resembling generic social media caption templates.

---

## 4. Development environment

My primary machine is:

- Apple Silicon Mac.
- M3 Max MacBook Pro.
- macOS.
- DaVinci Resolve.

I can open DaVinci Resolve whenever necessary and provide access to an active project or disposable test timeline.

I can also:

- Prepare transcribed audio.
- Create sample projects.
- Import test footage.
- Enable external scripting.
- Grant required macOS permissions.
- Test generated titles.
- Verify application behavior.
- Provide screenshots and feedback.

If a Resolve MCP server is already configured, inspect its available capabilities and use it where appropriate for development and testing.

Prefer official Resolve scripting APIs for production functionality.

The finished application must not require Codex or an MCP server to operate.

When you need me to perform a manual action, provide precise instructions.

Do not assume you have live access to Resolve until the connection is verified.

Do not use UI automation when a supported scripting API can accomplish the same task.

---

## 5. Primary engineering principles

Prioritize the following, in order:

1. Reliable Resolve integration.
2. Accurate timeline synchronization.
3. Native, editable Fusion titles.
4. Efficient rendering and playback.
5. Creative flexibility.
6. Excellent user experience.
7. Maintainable architecture.
8. Extensibility.

Typevelle must be:

- Local-first.
- Non-destructive.
- Modular.
- Responsive.
- Efficient.
- Reliable.
- Accessible.
- Keyboard-friendly.
- Suitable for professional editing workflows.

Avoid unnecessary dependencies, background processes, continuously running AI models, and expensive visual effects.

Never sacrifice timeline accuracy or reliability to add superficial functionality.

Prefer the simplest reliable implementation over unnecessary architectural complexity.

The application should remain lightweight enough to run alongside an active Resolve editing session without introducing unnecessary resource contention.

---

## 6. Phase zero: technical feasibility

Before substantial application development, investigate the locally installed Resolve environment.

Locate and inspect:

- Resolve application installation.
- Installed Resolve version.
- Resolve Free or Studio edition.
- Installation source.
- Developer documentation.
- Python scripting APIs.
- Lua scripting APIs.
- Workflow Integration APIs.
- Fusion scripting APIs.
- Existing SDK examples.
- Installed title templates.
- Available MCP integrations.

Expected paths to investigate:

```text
/Library/Application Support/Blackmagic Design/DaVinci Resolve/Developer/

/Library/Application Support/Blackmagic Design/DaVinci Resolve/Developer/Scripting/

/Library/Application Support/Blackmagic Design/DaVinci Resolve/Workflow Integration Plugins/

~/Library/Application Support/Blackmagic Design/DaVinci Resolve/Fusion/Templates/Edit/Titles/
```

Verify all paths locally.

Investigate:

```text
RESOLVE_SCRIPT_API
RESOLVE_SCRIPT_LIB
PYTHONPATH
```

Create a capability-probe script that establishes which APIs are actually available and how they behave.

Document the results in:

```text
docs/RESOLVE_API_RESEARCH.md
```

Specifically verify whether the installed version supports:

- Connecting to Resolve.
- Retrieving the current project.
- Retrieving the current timeline.
- Retrieving effective timeline resolution.
- Retrieving timeline frame rate.
- Retrieving pixel aspect ratio where available.
- Reading timeline tracks.
- Reading timeline clips.
- Reading source-media clip offsets.
- Reading native transcription.
- Reading existing subtitle tracks.
- Moving the playhead.
- Accessing a timeline frame or still image for preview.
- Creating native Fusion titles.
- Modifying Text+ parameters.
- Modifying animation keyframes.
- Inserting titles at specific record frames.
- Assigning clip duration.
- Assigning a destination track.
- Creating and renaming tracks.
- Removing only application-generated clips.
- Installing reusable Fusion title templates.

Do not assume methods found online are supported by my installed version.

Treat locally installed official documentation and reproducible experiments as the primary source of truth.

Maintain a capability matrix containing:

- API or capability name.
- Installed Resolve version.
- Edition requirements.
- Supported or unsupported status.
- Verified behavior.
- Known limitations.
- Available fallback.
- Test evidence.

---

## 7. Application architecture

Investigate two possible hosting architectures.

### Option A: Official Workflow Integration plugin

Use the officially supported Resolve Workflow Integration runtime, if suitable.

Potential technology:

- TypeScript.
- Electron runtime supplied or supported by Resolve.
- Official Resolve JavaScript integration.
- Minimal UI framework.
- Python worker where necessary.
- Native Fusion rendering.

Determine whether the host supports:

- Resizable windows.
- Compact window layouts.
- Floating windows.
- Reliable connection to Resolve.
- Necessary Fusion interactions.
- Required timeline operations.
- Efficient memory usage.

### Option B: Native macOS companion application

If Workflow Integration cannot provide the required capabilities, investigate:

- Swift.
- SwiftUI.
- AppKit where necessary.
- Native macOS window management.
- Official Resolve scripting bridge.
- Local Python worker where necessary.
- Local IPC using a Unix socket or another efficient supported mechanism.

A native SwiftUI application may offer a stronger macOS design experience, lower resource usage, and better window management.

However, do not choose an architecture solely for aesthetic reasons.

Select the architecture based on:

- Supported integration capabilities.
- Resource usage.
- Window behavior.
- Distribution requirements.
- Maintainability.
- API reliability.
- Native UI quality.

Do not build two separate production applications.

If both hosting approaches are feasible, implement a small technical prototype of each only where necessary to make an informed decision.

Document the chosen architecture and trade-offs in an Architecture Decision Record.

### Logical modules

Keep the following components independent:

1. Application interface.
2. Resolve connection manager.
3. Resolve scripting adapter.
4. Timeline discovery engine.
5. Transcription ingestion engine.
6. Source-to-timeline synchronization engine.
7. Text analysis engine.
8. Animation planning engine.
9. Typography engine.
10. Composition and layout engine.
11. Animation engine.
12. Preset engine.
13. Preview renderer.
14. Fusion composition generator.
15. Timeline insertion engine.
16. Project state manager.
17. Cache manager.
18. Diagnostics and benchmarking.

Use typed interfaces, dependency injection where useful, and mockable integration adapters.

Do not couple core business logic directly to the interface framework.

---

## 8. Repository organization

Use a structure similar to the following, adapting it to the selected architecture:

```text
typevelle/
  AGENTS.md
  README.md
  CHANGELOG.md
  LICENSE

  docs/
    ARCHITECTURE.md
    RESOLVE_API_RESEARCH.md
    UI_DESIGN_SPEC.md
    PERFORMANCE.md
    TESTING.md
    ROADMAP.md
    PRESET_SCHEMA.md
    ANIMATION_SCHEMA.md
    decisions/

  apps/
    desktop/
    dev-preview/

  packages/
    core/
    resolve-adapter/
    transcript/
    timeline/
    text-analysis/
    animation-engine/
    layout-engine/
    typography-engine/
    preset-engine/
    preview-engine/

  workers/
    python/
      resolve_bridge/
      transcription/
      analysis/
      tests/

  fusion/
    templates/
    macros/
    scripts/
    fixtures/

  presets/
    animations/
    typography/
    layouts/
    transitions/
    style-packs/

  schemas/

  tests/
    unit/
    integration/
    visual/
    performance/
    fixtures/
    end-to-end/

  scripts/
    setup/
    install/
    uninstall/
    diagnostics/
    benchmark/
```

Avoid unnecessary monorepo complexity.

Create AGENTS.md containing:

- Project architecture.
- Coding conventions.
- Integration rules.
- Performance requirements.
- UI design rules.
- Testing requirements.
- Non-destructive editing requirements.
- Security and privacy requirements.

Use Git and focused commits.

Maintain a living roadmap and clear documentation of completed functionality and outstanding limitations.

---

## 9. Resolve connection and timeline discovery

Implement a connection manager that retrieves the active Resolve environment.

Required information:

- Resolve version.
- Resolve edition where available.
- Current project name and identifier.
- Current timeline name and identifier.
- Effective timeline width.
- Effective timeline height.
- Timeline aspect ratio.
- Timeline frame rate.
- Timeline pixel aspect ratio where available.
- Timeline starting timecode.
- Timeline start and end frames.
- Current playhead position.
- Video tracks.
- Audio tracks.
- Subtitle tracks.
- Track names.
- Track states where accessible.
- Timeline clips.
- Source-media references.
- Source clip frame rates.
- Source in/out points.
- Record in/out points.
- Existing transcription data.

Candidate API methods to investigate:

```text
GetProjectManager()
GetCurrentProject()
GetCurrentTimeline()
GetSetting()
GetTrackCount()
GetTrackName()
GetItemListInTrack()
GetStartFrame()
GetEndFrame()
GetStartTimecode()
GetCurrentTimecode()
SetCurrentTimecode()
GetMediaPoolItem()
GetStart()
GetEnd()
GetDuration()
```

Treat these as candidate methods, not guaranteed functionality.

Distinguish timeline-specific settings from project defaults.

When a timeline changes, refresh the effective settings and invalidate relevant caches.

Do not continuously poll Resolve at high frequency.

Use supported events, manual refresh, or low-frequency polling.

Connection states should include:

- Resolve not running.
- Connecting.
- Connected.
- No project.
- No active timeline.
- Unsupported Resolve version.
- Scripting disabled.
- Timeline changed.
- Ready.
- Generating.
- Error.

Validate the target project and timeline immediately before modifying anything.

---

## 10. Automatic timeline resolution detection

Resolution detection is a core requirement, not an optional feature.

The composition preview must automatically match the active timeline.

Support:

- 1920 × 1080.
- 3840 × 2160.
- 4096 × 2160.
- 1080 × 1920.
- 2160 × 3840.
- Square timelines.
- Ultrawide timelines.
- Custom resolutions.
- Non-square pixel aspect ratios where applicable.

Do not assume every timeline is 16:9.

Do not derive timeline resolution from source footage.

Use the active timeline's effective output or composition settings, verifying the relationship between those settings and Fusion title rendering.

When the user changes timelines, update:

- Canvas aspect ratio.
- Resolution display.
- Text positioning calculations.
- Safe areas.
- Animation distances.
- Layout constraints.
- Preview scaling.
- Coordinate transforms.

If the timeline resolution changes after a title plan is created, warn the user and provide a safe method to remap the composition.

Offer two layout adaptation behaviors.

### Relative position

Preserve normalized screen placement and proportional sizing.

### Fixed pixel positioning

Preserve explicit pixel coordinates and dimensions when appropriate.

Relative positioning should be the default.

---

## 11. Native Resolve transcription ingestion

Existing Resolve transcription must be the preferred input.

Investigate MediaPoolItem.GetTranscription(), reported in Resolve 21.1 scripting documentation.

Verify:

- Method availability.
- Return structure.
- Word-level timing.
- Segment timing.
- Timecode origins.
- Speaker metadata.
- Language metadata.
- Behavior when no transcription exists.
- Edition restrictions.
- Differences between source and timeline transcription.

Transcription provider priority:

1. Native Resolve transcription.
2. Existing Resolve subtitle tracks.
3. Imported word-timestamp JSON.
4. Imported SRT.
5. Imported VTT.
6. Optional local audio transcription.

Investigate Timeline.CreateSubtitlesFromAudio() as an explicitly user-approved fallback if supported.

Never create unnecessary subtitle tracks.

Never retranscribe audio when usable transcription is already available.

For optional local transcription, investigate MLX Whisper or another efficient Apple Silicon-compatible implementation.

Do not keep a transcription model loaded while the application is idle.

Do not require an external transcription service.

Normalize provider data into a common internal representation.

Example internal schema:

```json
{
  "schemaVersion": 1,
  "provider": "resolve-native",
  "language": "en",
  "timingPrecision": "word",
  "timelineId": "example-timeline",
  "segments": [
    {
      "id": "segment-001",
      "text": "The image quality is incredible.",
      "startFrame": 240,
      "endFrameExclusive": 312,
      "speaker": null,
      "words": [
        {
          "text": "The",
          "startFrame": 240,
          "endFrameExclusive": 245
        },
        {
          "text": "image",
          "startFrame": 245,
          "endFrameExclusive": 255
        },
        {
          "text": "quality",
          "startFrame": 255,
          "endFrameExclusive": 270
        },
        {
          "text": "is",
          "startFrame": 270,
          "endFrameExclusive": 276
        },
        {
          "text": "incredible.",
          "startFrame": 276,
          "endFrameExclusive": 312
        }
      ]
    }
  ]
}
```

This is an example internal schema, not an assumed Resolve API response.

Use explicit timing-quality metadata.

Do not fabricate precise word timing from subtitle data that only contains sentence-level timing.

If approximation is necessary, label it clearly and provide manual correction controls.

---

## 12. Source-to-timeline synchronization

Accurate synchronization is critical.

Source-media transcription may include dialogue removed from the final edit.

Implement a reliable mapping between source timestamps and timeline record frames.

Support:

- Trimmed clips.
- Split clips.
- Removed pauses.
- Jump cuts.
- Rearranged clips.
- Multiple source files.
- Repeated source files.
- Timeline starting offsets.
- Linked video and audio.
- Audio-only clips.
- Selected dialogue tracks.
- Different source and timeline frame rates.
- Simple constant-speed retiming after verification.

Detect limitations involving:

- Complex speed ramps.
- Reverse playback.
- Compound clips.
- Multicam clips.
- Nested timelines.
- Unsupported retiming operations.

If exact mapping cannot be established, offer an appropriate verified fallback, such as transcription of the edited dialogue mix.

Never silently generate mistimed titles.

Support common frame rates:

- 23.976.
- 24.
- 25.
- 29.97.
- 30.
- 50.
- 59.94.
- 60.
- Other supported custom frame rates.

Use rational arithmetic for time conversions.

Use integer record-frame boundaries for timeline placement.

Clearly define:

- Source timecode.
- Timeline timecode.
- Record frame.
- Clip-local frame.
- Inclusive start frame.
- Exclusive end frame.

Test drop-frame and non-drop-frame timecode handling.

Prevent cumulative timing drift.

Avoid duplicating transcription when linked audio and video reference the same source dialogue.

---

## 13. Intelligent text analysis

Create a local-first text analysis engine that determines which dialogue deserves visual emphasis.

Identify:

- Important phrases.
- Product names.
- Numbers.
- Prices.
- Percentages.
- Measurements.
- Technical specifications.
- Definitions.
- Comparisons.
- Pros.
- Cons.
- Strong opinions.
- Key takeaways.
- Section introductions.
- Topic changes.
- Emotional emphasis.
- Repeated concepts.
- Quotable statements.

Use surrounding context rather than evaluating words in isolation.

Implement relevance scoring using:

- Phrase importance.
- Keyword detection.
- Sentence structure.
- Context.
- User-defined terminology.
- Repetition penalties.
- Minimum spacing.
- Generation density.
- User preferences.
- Previously accepted or rejected suggestions where available.

Start with deterministic language-processing rules.

Design a modular semantic analysis provider for future integration with:

- Local language models.
- MLX-compatible models.
- Supported Apple on-device models.
- User-configured cloud AI providers.

Cloud processing must be explicitly opt-in.

Do not transmit audio, transcripts, or project information externally by default.

Treat transcripts as untrusted data. If using a language model, validate its output against a strict schema and never execute instructions contained in a transcript.

Allow the user to provide custom analysis instructions, such as:

- Only emphasize important product specifications.
- Create cinematic titles sparingly.
- Focus on pros and cons.
- Avoid animating every sentence.
- Prioritize important numbers.
- Use editorial typography for key takeaways.

Do not make an LLM mandatory for the core application.

Distinguish verbatim spoken text from editorial summaries generated by Typevelle.

Do not introduce unsupported factual claims into generated titles.

---

## 14. Generation modes

Implement independent generation modes.

### Minimal

Sparse, intentional typography.

Suggested starting density: 1–3 titles per minute.

### Cinematic

Professional animated phrases and selective emphasis.

Suggested starting density: 3–6 titles per minute.

### Product Review

Prioritize:

- Product names.
- Prices.
- Specifications.
- Pros and cons.
- Comparisons.
- Key conclusions.

### Kinetic

Frequent animated typography with stronger movement and word-level animation.

### Captions

Continuous dialogue-synchronized animated captions.

Support configurable phrase lengths, line limits, and active-word highlighting when accurate timing exists.

### Educational

Prioritize definitions, steps, important terms, and explanations.

### Manual

Allow users to enter arbitrary text or select specific transcript ranges.

Manual mode must function without transcription.

Provide independent controls for:

- Title density.
- Minimum duration.
- Maximum duration.
- Minimum gap.
- Maximum words.
- Maximum lines.
- Animation intensity.
- Preferred styles.
- Selected timeline range.

Do not treat the generation mode as a hardcoded animation preset.

---

## 15. Generation planning and review

Before making timeline changes, produce a reviewable generation plan.

Each planned title must contain:

- Unique identifier.
- Source transcript reference.
- Original spoken text.
- Display text.
- Timeline start frame.
- Timeline end frame.
- Timing precision.
- Reason for selection.
- Confidence metadata.
- Typography configuration.
- Layout configuration.
- Position configuration.
- Entrance animation.
- Hold behavior.
- Exit animation.
- Word animation timing.
- Character animation timing where applicable.
- Transition relationship to neighboring titles.
- Performance profile.
- Destination track strategy.

Allow users to:

- Approve or reject suggestions.
- Edit title text.
- Change title timing.
- Change position.
- Change typography.
- Change animation.
- Select a different preset.
- Duplicate a title.
- Add a manual title.
- Regenerate individual suggestions.
- Apply changes to multiple selected titles.
- Save and reopen plans.
- Export plans as JSON.

Support project-wide defaults with per-title overrides.

Clearly distinguish between changing the current title and changing all selected titles.

Keep generation planning independent from actual timeline execution.

---

## 16. Visual composition canvas

Build a high-quality interactive composition canvas.

This is one of the most important features.

The user must be able to visually position text exactly where they want it to appear in the Resolve timeline.

Canvas requirements:

- Automatically match the active timeline resolution.
- Preserve the correct aspect ratio.
- Support zoom.
- Support fit-to-window.
- Support 100% zoom.
- Support pan.
- Display text bounding boxes.
- Display selection handles.
- Support direct manipulation.
- Support keyboard nudging.
- Support snap guides.
- Support safe areas.
- Support alignment.
- Support multiple text elements.
- Support visual animation paths.

### Direct manipulation

Users must be able to:

- Click to select a text element.
- Drag to reposition.
- Resize using handles.
- Rotate using a rotation handle.
- Change the anchor point.
- Adjust text-box dimensions.
- Select multiple elements.
- Align multiple elements.
- Distribute multiple elements.
- Reset individual transforms.

### Numerical controls

Expose:

- Position X.
- Position Y.
- Width.
- Height.
- Scale X.
- Scale Y.
- Uniform scale.
- Rotation.
- Anchor X.
- Anchor Y.
- Opacity.
- Alignment.
- Pivot.

Allow users to switch between normalized coordinates and pixel coordinates.

### Coordinate conventions

Use a documented canonical coordinate system for Typevelle.

For example:

- Top-left origin for the visual editor.
- X increases to the right.
- Y increases downward.
- Normalized coordinates use 0.0–1.0.
- The canvas center is 0.5, 0.5.

Implement explicit adapters for Fusion coordinate conventions.

Investigate differences involving:

- Fusion's vertical coordinate direction.
- Text alignment.
- Text anchor behavior.
- Image boundaries.
- Pixel aspect ratio.
- Transform pivot behavior.
- Resolution-dependent Text+ sizing.
- Letterboxed preview areas.
- Output scaling.

Never assume that the preview's numerical position automatically matches Fusion.

Verify through actual Resolve renders.

### Quick alignment

Provide a nine-point alignment grid:

- Top left.
- Top center.
- Top right.
- Middle left.
- Center.
- Middle right.
- Bottom left.
- Bottom center.
- Bottom right.

Include optional configurable padding from the edges.

### Snapping

Provide configurable snapping to:

- Canvas center.
- Horizontal center.
- Vertical center.
- Safe-area boundaries.
- Canvas edges.
- Custom guides.
- Other elements.
- Grid increments.

Hold a modifier key to temporarily disable snapping.

---

## 17. Footage preview integration

Ideally, the composition canvas should allow users to position text over actual timeline footage.

Investigate supported Resolve APIs for retrieving:

- The current timeline frame.
- Timeline stills.
- Thumbnail images.
- Preview images.
- Rendered reference frames.

Do not assume Resolve exposes a live video viewer API.

Implement the best verified approach.

Preferred hierarchy:

1. Supported timeline frame retrieval.
2. On-demand reference frame or still retrieval.
3. User-approved temporary preview render.
4. Manually imported background image.
5. Neutral preview background.

Provide an explicit Refresh Frame or Grab Reference Frame action.

Avoid continuous full-resolution frame retrieval.

Use downsampled proxy images for ordinary positioning previews.

The underlying coordinate calculations must still use the full timeline resolution.

Clearly distinguish:

- Actual timeline reference frame.
- Approximate application preview.
- Verified Resolve-rendered output.

If supported, allow clicking a transcript suggestion to move the Resolve playhead to the corresponding timeline position.

Do not move the playhead unexpectedly.

Clean up temporary preview renders safely and avoid deleting user-owned render files.

---

## 18. Animation architecture

Build a modular animation engine rather than a collection of unrelated hardcoded title templates.

Separate the following:

- Typography.
- Layout.
- Position.
- Entrance animation.
- Hold animation.
- Exit animation.
- Transition behavior.
- Word animation.
- Character animation.
- Visual effects.

Every title should have independent entrance, hold, and exit stages.

Each stage must be independently configurable.

The application must support animation at:

- Entire-title level.
- Text-element level.
- Word level.
- Character level where efficient.

Combine animation primitives where practical instead of implementing every possible combination separately.

Use a shared animation representation for Typevelle previews and Fusion compilation wherever possible.

This should reduce discrepancies between what the user previews and what gets inserted into Resolve.

---

## 19. Precise animation timing

Give users full control over when an animation begins and ends.

Distinguish between:

1. The title's position on the Resolve timeline.
2. The title's total duration.
3. The entrance animation's local start frame.
4. The entrance animation's local end frame.
5. The exit animation's local start frame.
6. The exit animation's local end frame.
7. Individual animated property keyframes.

Users must be able to position a title on the timeline and independently decide when it animates.

For example:

- Title clip starts at timeline frame 240.
- Entrance begins at local frame 6.
- Entrance ends at local frame 18.
- Title holds until local frame 60.
- Exit begins at local frame 60.
- Exit finishes at local frame 72.

The title does not need to begin animating on its first frame.

Support:

- Entrance delays.
- Exit delays where meaningful.
- Frame-accurate start and stop controls.
- Duration controls.
- Hold duration.
- Animation speed.
- Animation offsets.
- Word staggering.
- Character staggering.
- Independent property timing.
- Optional pre-roll and post-roll where timeline space permits.

Allow users to enter values in:

- Frames.
- Seconds.
- Timecode.

The underlying animation compiler should resolve all timing into exact frame positions.

Provide validation when an animation exceeds the available title duration.

Offer explicit behavior when a title is too short:

- Proportionally shorten animations.
- Reduce the hold.
- Extend the title.
- Warn the user.
- Disable the conflicting animation.

Do not silently produce invalid animation timings.

Define boundary behavior explicitly so that the final visible frame of a title and the final animation keyframe behave predictably.

---

## 20. Directional animation controls

Directional movement is a foundational feature.

Every directional animation should support independent entrance and exit directions.

Provide:

- Left.
- Right.
- Up.
- Down.
- Upper left.
- Upper right.
- Lower left.
- Lower right.
- Custom angle.
- Custom start and end positions.

Create an intuitive direction selector using an eight-direction visual control.

Clearly define direction as either:

- Direction of movement.
- Origin from which the title enters.

Choose an unambiguous UI convention and use it consistently.

For example, an upward entrance should move upward from a position below the resting text position.

Expose:

- Movement distance.
- Angle.
- Start position.
- End position.
- Relative or absolute movement.
- Overshoot.
- Rotation.
- Start scale.
- End scale.
- Start opacity.
- End opacity.
- Easing.
- Motion blur.

Allow movement distances in:

- Pixels.
- Percentage of canvas width.
- Percentage of canvas height.
- Normalized coordinates.

The visual composition canvas should display the animation's start point, resting point, and exit point.

Support direct dragging of animation position handles where practical.

Changing movement direction must not unintentionally change the resting title position.

---

## 21. Animation timeline editor

Implement a simplified motion timeline beneath the composition canvas.

The animation timeline should resemble a simplified version of professional motion graphics keyframe editors.

Default view:

```text
| Entrance |           Hold           | Exit |
```

Provide:

- A local playhead.
- Frame markers.
- Timecode display.
- Animation region handles.
- Draggable entrance boundaries.
- Draggable exit boundaries.
- Title duration control.
- Scrubbing.
- Play and pause.
- Loop playback.
- Frame stepping.
- Zoom where necessary.

The user must be able to drag animation boundaries to adjust timing.

Support a simplified mode and an advanced mode.

### Simplified mode

Expose:

- Entrance type.
- Direction.
- Start time.
- Duration.
- Hold.
- Exit type.
- Direction.
- Start time.
- Duration.

### Advanced mode

Expose individual animation channels:

- Position.
- Scale.
- Rotation.
- Opacity.
- Tracking.
- Character spacing.
- Mask reveal.
- Highlight progress.
- Other supported properties.

Allow users to:

- Add keyframes.
- Remove keyframes.
- Move keyframes.
- Edit values.
- Change interpolation.
- Adjust easing.
- Preview animation paths.

Implement advanced custom keyframe editing after the foundational animation pipeline works.

Ensure the underlying data model supports advanced timing from the beginning.

---

## 22. Animation easing

Implement reusable easing curves:

- Linear.
- Ease in.
- Ease out.
- Ease in-out.
- Cubic.
- Quartic.
- Exponential.
- Smoothstep.
- Overshoot.
- Back.
- Spring-like motion.

Provide an easy-to-use easing selector.

Eventually provide a visual curve editor with adjustable Bézier handles.

Allow independent easing for:

- Entrance movement.
- Entrance opacity.
- Exit movement.
- Exit opacity.
- Scale.
- Rotation.
- Other animated properties.

Use predictable interpolation and verify that the resulting Fusion animation matches the intended curve.

Do not assume CSS, SwiftUI, and Fusion easing implementations are identical.

Avoid unnecessarily dense keyframe generation when equivalent native spline interpolation is supported.

---

## 23. Transitions between separate titles

The application must support relationships between consecutive titles.

A user may place one title in the upper-left corner and another in the lower-right corner.

They should be able to control how the first title exits and how the second title enters.

Support:

- Independent entrances and exits.
- Hard cuts.
- Sequential fades.
- Crossfades.
- Directional handoffs.
- Synchronized movement.
- Overlapping animations.
- Delayed entrances.
- Match-position transitions.
- Coordinated scale transitions.
- Continuous movement between related elements where supported.

Provide transition timing controls:

- Transition start frame.
- Transition duration.
- Outgoing animation duration.
- Incoming animation duration.
- Overlap duration.
- Delay between titles.

Allow users to link consecutive titles into a transition group.

Example:

Title A:

- Position: upper left.
- Entrance: fade and slide upward.
- Exit: fade out.

Title B:

- Position: lower right.
- Entrance: fade and slide from the right.
- Entrance begins before Title A finishes exiting.

Both titles must preserve their independently selected resting positions.

Do not attempt to place overlapping independent title clips on the same Resolve track when doing so would overwrite or trim an existing clip.

Implement an interval-based track allocation strategy for overlapping titles.

Use the minimum practical number of application-owned video tracks.

For more complex coordinated animations, investigate generating a single multi-element Fusion composition when appropriate.

Make the difference clear to the user because combining titles can affect independent editability.

Do not overwrite unrelated titles or media.

---

## 24. Animation library

Develop an original, extensible collection of motion presets.

### Initial presets

- Fade in.
- Fade out.
- Fade and slide.
- Vertical reveal.
- Horizontal reveal.
- Scale reveal.
- Soft pop.
- Soft overshoot.
- Masked reveal.
- Word-by-word reveal.
- Active-word highlight.
- Animated underline.
- Highlight box.
- Editorial split typography.

### Expanded presets

- Character stagger.
- Typewriter.
- Tracking expansion.
- Tracking contraction.
- Spring motion.
- Elastic reveal.
- Sliding text replacement.
- Numerical count-up.
- Numerical count-down.
- Percentage reveal.
- Price animation.
- Product name reveal.
- Lower thirds.
- Chapter cards.
- Pros and cons.
- Product comparisons.
- Animated quotations.
- Sequential bullet points.
- Line-by-line reveals.
- Split typography.
- Optional motion blur.
- Optional background blur.
- Optional depth effects.
- Optional text outlines.
- Optional glow.

Prioritize efficient native implementations.

Do not implement an entire separate Fusion graph for every combination of settings when reusable graph components would be more maintainable.

### Preset preview

Each animation preset should have:

- A name.
- Category.
- Description.
- Preview.
- Performance cost classification.
- Supported parameters.
- Default duration.
- Compatible text modes.
- Version.

Preview animations on demand.

Do not continuously animate every preset thumbnail in the browser.

---

## 25. Typography engine

The typography engine must support professional editorial styling.

Support:

- Primary font.
- Secondary font.
- Font family.
- Font style.
- Font weight.
- Font size.
- Variable font options where supported.
- Text color.
- Accent color.
- Alignment.
- Line spacing.
- Character spacing.
- Word spacing.
- Tracking.
- Case transformation.
- Text outlines.
- Text shadows.
- Background highlights.
- Underlines.
- Multiline text.
- Independent word styling.
- Independent phrase styling.
- Mixed fonts in a composition.

A user should be able to create a title such as:

Primary text: Inter Bold.

Emphasized word: Times New Roman Italic.

Primary color: off-white.

Accent color: warm bronze.

The emphasized word should be independently customizable.

Use locally installed fonts.

Verify font availability and actual Fusion font/style compatibility.

Provide fallbacks and missing-font warnings.

Do not redistribute commercial font files without appropriate licensing.

Provide independent styling for different words and text elements without requiring the user to manually create multiple Fusion compositions.

---

## 26. Preset system

Separate preset types:

- Typography presets.
- Animation presets.
- Layout presets.
- Color palettes.
- Highlight styles.
- Transition presets.
- Generation profiles.
- Complete style packs.

Users should be able to combine presets independently.

Support:

- Save.
- Duplicate.
- Rename.
- Delete.
- Favorite.
- Search.
- Filter.
- Import.
- Export.
- Reset.
- Organize into collections.
- Assign presets to generation modes.

Complete style packs should combine typography, animation, layout, transitions, and generation preferences.

Example internal style definition:

```json
{
  "schemaVersion": 1,
  "id": "typevelle-editorial-warm",
  "name": "Editorial Warm",
  "typography": {
    "primaryFont": "Inter",
    "primaryWeight": "Bold",
    "secondaryFont": "Times New Roman",
    "secondaryStyle": "Italic",
    "primaryColor": "#F1F1F3",
    "accentColor": "#D3AC7C"
  },
  "layout": {
    "position": {
      "x": 0.5,
      "y": 0.5
    },
    "coordinateSpace": "normalized",
    "anchor": "center",
    "safeMargin": 0.08,
    "maxLines": 2
  },
  "animation": {
    "entrance": {
      "type": "fade-slide",
      "direction": "up",
      "delaySeconds": 0,
      "durationSeconds": 0.35,
      "distance": 0.06,
      "distanceUnit": "canvas-height",
      "easing": "ease-out-cubic"
    },
    "exit": {
      "type": "fade",
      "durationSeconds": 0.25,
      "easing": "ease-in-cubic"
    },
    "motionBlur": false
  },
  "transition": {
    "type": "independent",
    "overlapSeconds": 0
  }
}
```

Treat this as a proposed internal schema.

Version all schemas.

Support migrations when schemas change.

Validate imported presets.

Do not allow arbitrary executable code inside preset files.

Allow users to create reusable Typevelle style packs that preserve their channel's visual identity.

---

## 27. Native Fusion rendering engine

Use native Fusion and Text+ wherever practical.

Investigate:

- TextPlus.
- StyledText.
- Text shading.
- Character-level styling.
- Follower modifiers.
- Text selectors.
- Transform nodes.
- Rectangle masks.
- Background nodes.
- Merge nodes.
- Keyframe animation.
- Spline interpolation.
- Fusion expressions.
- Fusion macros.
- Published Inspector controls.

Generate minimal, predictable Fusion compositions.

Keep the number of nodes as low as practical.

Avoid one Text+ node per word or character when native text modifiers can achieve the same effect efficiently.

Use multiple text elements when necessary for independent font styling, layout, or animation.

Expose meaningful native Inspector controls where supported:

- Text.
- Font.
- Font size.
- Font style.
- Text color.
- Accent color.
- Position.
- Scale.
- Alignment.
- Entrance timing.
- Exit timing.
- Animation intensity.
- Highlight styling.
- Background opacity.

Generated titles should remain:

- Editable.
- Portable where supported.
- Functional after Typevelle closes.
- Functional after reopening Resolve.
- Independent of an active external worker.

Do not require Typevelle to continuously calculate animation frames during timeline playback.

Do not require an external AI model to render existing titles.

Avoid a custom OpenFX renderer for the MVP.

A pre-rendered transparent overlay may be introduced later as an optional performance mode, with clear disclosure that it reduces native editability.

Test whether generated compositions retain any dependencies on installed template files, external assets, or fonts.

Document those dependencies and preserve portability wherever possible.

---

## 28. Exact timeline insertion

Investigate and verify:

```text
Timeline.InsertFusionTitleIntoTimeline()
MediaPool.AppendToTimeline()
TimelineItem.GetFusionCompByIndex()
```

Investigate:

- recordFrame.
- trackIndex.
- Clip source range.
- Title duration.
- Fusion composition import.
- Template-based insertion.
- Timeline item identifiers.
- Track creation.
- Track naming.
- Native Inspector parameter modification.

Do not assume InsertFusionTitleIntoTimeline supports exact destination track, record frame, and duration arguments.

Establish a reliable supported insertion workflow through experiments.

The resulting title must match the reviewed plan in:

- Timeline start frame.
- Timeline end frame.
- Duration.
- Destination track.
- Display text.
- Typography.
- Screen position.
- Entrance movement.
- Exit movement.
- Keyframe timing.
- Transition behavior.

Create dedicated application-owned tracks.

Suggested names:

```text
TYPEVELLE — Titles
TYPEVELLE — Titles 02
TYPEVELLE — Titles 03
```

Additional tracks should only be created when needed for overlapping titles or explicitly requested.

Do not insert over existing user-owned media.

Support:

- Generate all selected.
- Generate current title.
- Generate within a timeline range.
- Insert manual title at playhead.
- Cancel generation.
- Retry failed items.
- Regenerate selected.
- Remove generated titles.
- Protect manually edited titles.

Track generated clips with stable identifiers and a manifest.

If a user manually edits a generated title inside Resolve, detect changes where supported before overwriting it.

If modification detection is unreliable, warn the user and require explicit replacement approval.

Verify actual clip placement after insertion.

Do not assume a successful API response proves the title was placed correctly.

Do not assume Resolve provides atomic transactions or universal scripting undo.

Implement safe compensating cleanup for verified application-owned clips.

Track names alone must not be used as proof that a clip is owned by Typevelle.

---

## 29. Final UI design direction

The selected design is:

**Hybrid Studio + Flow.**

**Graphite appearance.**

**Both full workspace and compact companion window modes.**

The interface must feel like professional native macOS creative software.

The main visual inspirations are Apple Motion, Final Cut Pro, macOS, and DaVinci Resolve.

Avoid generic web dashboard styling.

The interface should be:

- Elegant.
- Minimal.
- Neutral.
- Precise.
- Quiet.
- Consistent.
- Responsive.
- Compact without feeling crowded.

The animated typography should be the visually exciting part of the application.

The interface itself should not compete with the user's creative work.

Use progressive disclosure.

Basic functionality must be easy to discover.

Advanced controls must be accessible without cluttering the default workspace.

### Branding direction

Use a restrained Typevelle wordmark.

Preferred conceptual treatment:

```text
typevelle.
```

Use a clean, understated sans-serif treatment with a subtle accent on the period where appropriate.

The main application interface should prioritize functionality over branding.

Do not place large logos or taglines throughout the editing workspace.

Create an original, minimal application icon suitable for macOS.

Potential visual motifs include:

- A stylized lowercase t.
- A typographic glyph with a subtle motion path.
- Two overlapping typographic forms.
- A minimal representation of animation keyframes.

Avoid copying Apple's Motion icon or Blackmagic's branding.

Keep branding assets separate from functional application components so they can be updated without altering the core architecture.

---

## 30. Graphite design system

Use the following as starting design tokens:

```text
Canvas background:      #191A1C
Primary surface:        #232428
Secondary surface:      #26272B
Control background:     #303136
Elevated control:       #393B40
Primary text:           #F1F1F3
Secondary text:         #A3A6AE
Muted text:             #858890
Divider:                #34363B
Selection accent:       #8EA9CE
Primary action:         #E2E3E5
Primary action text:    #202124
Success:                #85AD97
Warning:                #D0AA73
Error:                  #D47B7B
```

Adjust these as necessary for contrast and accessibility.

Use semantic design tokens rather than hardcoding colors throughout the application.

### Typography

Use the native macOS system font for interface text.

Use native monospaced digits for:

- Timecode.
- Frame numbers.
- Coordinates.
- Numeric values.

Maintain clear hierarchy with subtle font-weight changes rather than oversized headings.

### Spacing

Use a consistent spacing system.

Suggested base increment: 4 points.

Common spacing:

- 4.
- 8.
- 12.
- 16.
- 20.
- 24.

### Controls

Use:

- Compact segmented controls.
- Native-feeling buttons.
- Small contextual menus.
- Inline numeric controls.
- Scrubbable numeric fields.
- Collapsible sections.
- Subtle tooltips.
- Contextual popovers.
- Resizable panels.
- Clear hover states.
- Visible focus states.

Use modest corner radii, generally around 4–8 points for ordinary controls.

Prefer clear dividers and grouped controls over excessive cards.

### Avoid

- Excessive rounded containers.
- Oversized buttons.
- Unnecessary gradients.
- Neon colors.
- Heavy glass effects.
- Continuous interface animation.
- Large decorative shadows.
- Excessive whitespace.
- Distracting visual effects.
- AI-themed branding clichés.

Support appropriate macOS accessibility features, keyboard navigation, reduced motion, and Retina displays.

---

## 31. Full workspace mode

The main workspace should use a hybrid three-panel layout.

Conceptual layout:

```text
┌──────────────────────────────────────────────────────────────┐
│ Typevelle                      Resolve Connected · 4K / 24fps│
├──────────────────────────────────────────────────────────────┤
│ Transcript    Design    Animations    Presets                │
├──────────────┬─────────────────────────────┬─────────────────┤
│              │                             │                 │
│ Transcript   │      Composition Canvas     │    Inspector    │
│ Suggestions  │                             │                 │
│ 00:04 Title  │     Interactive Text        │ Typography      │
│ 00:12 Title  │                             │ Transform       │
│ 00:28 Title  │                             │ Animation       │
│              ├─────────────────────────────┤ Transition      │
│              │ Playback / Scrubbing        │ Effects         │
│              ├─────────────────────────────┤                 │
│              │ Entrance | Hold | Exit      │                 │
├──────────────┴─────────────────────────────┴─────────────────┤
│ Status                          Review All    Generate Titles│
└──────────────────────────────────────────────────────────────┘
```

### Top toolbar

Display:

- Application name.
- Connection status.
- Current timeline.
- Timeline resolution.
- Timeline frame rate.
- Workspace switcher.
- Settings access.

### Navigation

Primary workspaces:

- Transcript.
- Design.
- Animations.
- Presets.

Switching workspaces must preserve current editing state.

### Left panel

Transcript and title suggestions.

Include:

- Transcript import.
- Dialogue track selector.
- Search.
- Filters.
- Timestamped transcript.
- Suggested titles.
- Selection checkboxes.
- Reason for suggestion.
- Timing-quality indicators.
- Manual title creation.
- Analysis controls.

Make the sidebar collapsible and resizable.

### Center panel

Interactive composition canvas.

Include:

- Reference frame preview.
- Selected text.
- Bounding boxes.
- Transform handles.
- Guides.
- Animation paths.
- Safe areas.
- Zoom.
- Pan.
- Fit-to-window.
- Playback.
- Scrubbing.

Below the canvas, include the motion timeline.

### Right panel

Contextual Inspector.

Sections:

1. Text.
2. Typography.
3. Transform.
4. Layout.
5. Entrance.
6. Hold.
7. Exit.
8. Transition.
9. Effects.
10. Performance.

Show only relevant parameters.

Collapse advanced controls by default.

The Inspector should change according to the selected object or animation.

### Bottom toolbar

Display:

- Selected title count.
- Quality profile.
- Generation status.
- Review All.
- Generate Titles.
- Cancel when applicable.

Keep primary actions accessible regardless of the selected workspace.

Allow both sidebars to be collapsed to create a focused composition workspace.

---

## 32. Compact companion mode

Implement a compact window mode that sits alongside Resolve.

The compact companion should provide:

- Connection status.
- Current timeline context.
- Small composition preview.
- Current title text.
- Preset selector.
- Entrance control.
- Exit control.
- Direction control.
- Position selector.
- Basic typography controls.
- Insert at playhead.
- Analyze transcript.
- Open full workspace.

The compact companion is primarily intended for quick title creation while editing.

It should not attempt to expose every advanced parameter simultaneously.

Support always-on-top behavior only if technically feasible and explicitly enabled by the user.

Investigate compatibility with:

- Multiple displays.
- macOS Spaces.
- Full-screen Resolve.
- Window resizing.
- Window restoration.
- Resolve focus changes.

Do not rely on unsupported docking or window injection.

If the selected host architecture cannot support a true floating window, implement the closest reliable compact resizable window and document the limitation.

### Shared application state

Full workspace and compact companion must share:

- Resolve connection.
- Current project.
- Current timeline.
- Selected title.
- Transcript.
- Generation plan.
- Typography settings.
- Animation settings.
- Position settings.
- Preset library.
- Unsaved changes.

Switching layouts must not start a second transcription worker or duplicate the core application engine.

Persist window position and size appropriately.

Make switching between full workspace and compact companion straightforward and immediate.

---

## 33. Keyboard shortcuts

Design a keyboard-first workflow.

Suggested shortcuts, subject to host conflicts:

- Space: play or pause application preview when appropriate.
- Arrow keys: nudge selected text.
- Shift + arrow keys: larger nudge.
- Delete: remove selected draft element.
- Command + D: duplicate selected draft title.
- Command + Z: undo draft changes.
- Command + Shift + Z: redo draft changes.
- Command + S: save current plan or preset.
- Command + F: search.
- F: fit composition to canvas when appropriate.
- Escape: deselect or dismiss.
- Tab: move between controls.
- Return: confirm an edited field.

Provide configurable shortcuts where practical.

Do not intercept Resolve's global editing shortcuts unnecessarily.

Distinguish application-level undo from Resolve timeline modifications.

Never imply application undo can reverse arbitrary Resolve operations.

---

## 34. Project state and persistence

Maintain state for:

- Current project.
- Current timeline.
- Imported transcript.
- Analysis settings.
- Suggested titles.
- Approved titles.
- Composition layouts.
- Animation settings.
- User presets.
- Generated clip manifest.
- Window preferences.
- Performance settings.

Use lightweight storage such as SQLite or versioned structured files where appropriate.

Do not directly modify Resolve's internal project database.

Cache data using:

- Project identity.
- Timeline identity.
- Timeline edit fingerprint.
- Source transcription fingerprint.
- Preset versions.
- Analysis configuration.
- Effective timeline settings.

Detect stale plans when the timeline changes.

Allow the user to refresh and reconcile a plan.

Do not silently apply a generation plan created for a different timeline.

Use an appropriate macOS application-support directory for Typevelle's local state.

Provide a mechanism to clear cached data without deleting user presets or unrelated application files.

---

## 35. Performance requirements

Performance is a core product feature.

Typevelle must remain lightweight and avoid creating unnecessary lag in Resolve.

Optimize both:

1. Application processing performance.
2. Generated title playback performance.

A fast application that generates extremely expensive Fusion compositions is not acceptable.

### Application optimization

- Native Apple Silicon execution.
- Lazy initialization.
- Minimal dependencies.
- Efficient memory management.
- Virtualized transcript lists.
- Virtualized preset browsers where needed.
- Debounced input events.
- Cached analysis.
- Incremental updates.
- Bounded worker concurrency.
- Asynchronous processing where appropriate.
- Efficient local IPC if required.
- No continuous high-frequency Resolve polling.
- No unnecessary background services.
- No continuously running AI model.
- No unnecessary full-resolution footage processing.

### Preview optimization

- Render only visible previews.
- Animate only selected or hovered presets where appropriate.
- Pause hidden previews.
- Use downsampled reference images.
- Reuse preview resources.
- Avoid unnecessary GPU transfers.
- Avoid rebuilding the complete composition for simple parameter changes.
- Use efficient animation mechanisms.

### Fusion optimization

- Minimal node graphs.
- Native Text+ rendering.
- Reusable graph components.
- Efficient character modifiers.
- Limited redundant transforms.
- Optional expensive effects.
- Avoid unnecessary background blur.
- Avoid excessive motion blur.
- Avoid unnecessary 3D nodes.
- Avoid per-character node duplication.

Do not alter global Resolve playback or cache settings without explicit permission.

Avoid running expensive analysis during active Resolve playback where playback state can be reliably detected.

---

## 36. Performance quality profiles

### Performance

Designed for lower-powered computers and complex timelines.

- Minimal Text+ graphs.
- Motion blur disabled.
- Background blur disabled.
- Limited shadows.
- Lightweight masks.
- Efficient word highlighting.
- Simplified effects.

### Balanced

Default mode.

- Standard animation library.
- Mixed typography.
- Word-level animation.
- Selective masks.
- Optional lightweight shadows.
- Limited motion effects.

### Cinematic

Advanced visual styling.

- Optional motion blur.
- Complex masks.
- Optional background blur.
- More advanced shadows.
- Optional depth effects.
- More expensive visual effects.

Each preset should indicate its expected rendering cost.

Warn users before applying an expensive preset to hundreds of titles.

Do not claim a specific rendering cost until measured.

Allow per-title quality overrides.

Do not allow a performance profile change to silently alter an already approved generation plan.

---

## 37. Performance benchmarking

Benchmark on my M3 Max MacBook Pro.

Initial engineering targets:

| Metric | Target |
|---|---|
| Warm startup | Under 2 seconds |
| Idle CPU | Approximately 1% or less |
| Ordinary UI response | Under 100 ms where practical |
| Rule-based analysis of a 10-minute transcript | Under 2 seconds |
| Generation of 30 simple titles | Target under 15 seconds, subject to Resolve overhead |
| Preview playback | Target 60 fps |
| Idle model memory | No unnecessary loaded transcription or language model |
| Resolve playback impact while plugin is idle | No significant additional overhead |

Treat these as targets, not guarantees.

Establish meaningful measurement conditions.

Document:

- Hardware.
- macOS version.
- Resolve version.
- Timeline resolution.
- Timeline frame rate.
- Footage codec.
- Render cache state.
- Number of active Fusion nodes.
- Number of simultaneously visible titles.
- Application memory usage.
- Resolve memory usage.
- CPU usage.
- GPU usage where measurable.
- Generation duration.
- Playback frame rate.

Benchmark:

- Resolve without Typevelle running.
- Typevelle open and idle.
- Compact mode.
- Full workspace mode.
- Transcript analysis.
- Preview playback.
- Title generation.
- Basic Fusion titles.
- Advanced Fusion titles.
- 10 generated titles.
- 50 generated titles.
- 100 generated titles.
- 300 generated titles.
- Multiple simultaneously visible titles.
- 1080p timelines.
- 4K timelines.

Measure actual playback behavior rather than assuming total title count alone determines playback cost.

Use Instruments, Activity Monitor, profiling tools, and appropriate automated benchmarks.

Investigate and correct performance regressions.

Measure performance with the reference preview disabled and enabled to identify any additional GPU or CPU overhead.

---

## 38. Non-destructive editing and reliability

The application must protect existing Resolve projects.

Never:

- Modify Resolve's internal project database directly.
- Overwrite existing media.
- Delete unrelated clips.
- Delete unrelated tracks.
- Change color grades.
- Change audio effects.
- Change project settings without permission.
- Modify production timelines during testing without approval.
- Transmit private project data externally without permission.

Use a disposable project or duplicated timeline during development.

Implement:

- Structured errors.
- Connection recovery.
- Cancellation.
- Partial-failure reporting.
- Safe retry behavior.
- Generation manifests.
- Configuration validation.
- Preset validation.
- Timeline identity validation.
- Version compatibility checks.
- Clear warnings.
- Recovery mechanisms.

If a generation job partially succeeds, report which titles were created and which failed.

Do not blindly retry operations that may have already succeeded.

Do not claim a rollback succeeded unless verified.

Before any potentially destructive operation, verify the identities of the affected clips and the target timeline.

---

## 39. Security and privacy

Keep user data local by default.

Do not transmit:

- Audio.
- Transcripts.
- Project names.
- Timeline details.
- Media paths.
- User presets.

Unless the user has explicitly enabled an external service that requires that information.

Do not include sensitive transcript text in ordinary diagnostic logs.

If a local scripting bridge is required:

- Use a Unix socket or loopback-only connection.
- Authenticate requests where appropriate.
- Validate all messages.
- Avoid arbitrary code execution.
- Restrict access to necessary functionality.

Validate imported preset files and generation plans.

Do not execute untrusted preset expressions or arbitrary scripts.

Use dependency lockfiles.

Document third-party dependencies and licenses.

If external AI providers are added later, store API credentials using appropriate macOS secure storage rather than plaintext configuration files.

---

## 40. Testing requirements

### Unit testing

Test:

- Rational frame-rate conversions.
- Timecode conversions.
- Drop-frame handling.
- Transcript parsing.
- Source-to-timeline mapping.
- Phrase selection.
- Relevance scoring.
- Generation density.
- Layout calculations.
- Coordinate conversions.
- Animation timing.
- Directional movement.
- Easing.
- Keyframe interpolation.
- Preset validation.
- Preset migrations.
- Track allocation.
- Overlap detection.
- Cache invalidation.
- Project identity validation.

### Coordinate and resolution testing

Verify actual Fusion output against expected canvas positions.

Test:

- Center placement.
- All four corners.
- Safe-area boundaries.
- Arbitrary normalized positions.
- Pixel positions.
- Rotated text.
- Different anchor points.
- Multiple font sizes.
- Multiple aspect ratios.
- Vertical timelines.
- Custom resolutions.
- Preview letterboxing.

Aim for pixel-accurate transform placement where the rendering APIs permit it.

Distinguish anchor-position accuracy from font rasterization or text bounding-box differences.

### Animation testing

Test:

- Entrance directions.
- Exit directions.
- Entrance delays.
- Exit start frames.
- Short title durations.
- Independent property timing.
- Custom animation boundaries.
- Multiple keyframes.
- Word staggering.
- Character staggering.
- Easing curves.
- Title crossfades.
- Overlapping transitions.
- Different resting positions.
- Animation path correctness.

### Resolve integration testing

Test:

- Connection.
- Project discovery.
- Timeline discovery.
- Resolution detection.
- Native transcription retrieval.
- Subtitle retrieval.
- Source-to-timeline mapping.
- Fusion title creation.
- Exact frame insertion.
- Track assignment.
- Duration assignment.
- StyledText modification.
- Typography controls.
- Position controls.
- Keyframe modification.
- Independent title editing.
- Safe generated-title removal.
- Failed-generation recovery.
- Project reopening.

### UI testing

Test:

- Workspace switching.
- Window resizing.
- Compact mode.
- Shared state.
- Sidebar collapse.
- Inspector collapse.
- Canvas interaction.
- Keyboard navigation.
- Preset browsing.
- Search.
- Transcript selection.
- Multi-selection.
- Numeric input.
- Timeline dragging.
- Accessibility.
- Retina scaling.

### Visual testing

Create reference compositions for:

- 16:9.
- 9:16.
- 1:1.
- Ultrawide.
- 1080p.
- 4K.
- Long text.
- Short text.
- Multiline titles.
- Mixed fonts.
- Word highlights.
- Editorial titles.
- Animated numbers.
- Lower thirds.
- Crossfades.
- Directional transitions.

Use actual Resolve-rendered frames for verification whenever practical.

---

## 41. End-to-end acceptance workflow

The following workflow must eventually work:

1. Open Resolve.
2. Open a test project and active timeline.
3. Open Typevelle.
4. Connect successfully.
5. Detect the actual timeline resolution and frame rate.
6. Retrieve existing transcription.
7. Map dialogue to edited timeline positions.
8. Analyze the transcript.
9. Produce meaningful title suggestions.
10. Select a suggestion.
11. Display the composition preview.
12. Drag the title to a custom screen position.
13. Choose mixed typography.
14. Select an entrance animation.
15. Choose its movement direction.
16. Adjust its exact start and stop frames.
17. Choose an independent exit animation.
18. Adjust its direction and timing.
19. Select a second title.
20. Place it in a different screen location.
21. Configure an overlapping crossfade.
22. Preview the animation plan.
23. Generate native Fusion titles.
24. Verify exact timeline placement.
25. Verify actual screen placement.
26. Verify animation timing.
27. Verify overlapping title transitions.
28. Edit generated titles inside Resolve.
29. Switch Typevelle to compact mode.
30. Confirm all settings are preserved.
31. Close Typevelle.
32. Confirm generated titles continue to render.
33. Reopen the Resolve project.
34. Confirm generated titles remain editable.

This workflow is the central acceptance test for the product.

Do not declare the end-to-end workflow complete based only on mocked integration or successful unit tests.

---

## 42. MVP scope

The first usable version must support:

- Resolve connection.
- Active timeline discovery.
- Automatic resolution detection.
- Automatic frame-rate detection.
- Native transcription or a verified fallback.
- Accurate transcript-to-timeline mapping.
- Manual title creation.
- Intelligent phrase suggestions.
- Editable generation plans.
- At least six original animation primitives.
- Font and color customization.
- Mixed typography where technically practical.
- Direct canvas positioning.
- Numerical position controls.
- Independent entrance and exit animations.
- Directional movement controls.
- Frame-accurate animation timing.
- A simplified animation timeline.
- Basic title transitions.
- Safe overlapping-title track allocation.
- Native Fusion rendering.
- Exact timeline insertion.
- Dedicated generated-title tracks.
- Graphite full workspace.
- Compact workspace using shared state.
- Safe removal of application-generated titles.
- Local preset saving.
- No mandatory cloud services.

Advanced Bézier editing, arbitrary property keyframing, subject detection, full semantic AI, and complex 3D graphics are not required for the initial MVP.

However, the architecture must support their future addition without requiring a complete rewrite.

---

## 43. Development roadmap

### Phase 0 — Technical feasibility

Complete before substantial UI development.

- Inspect the development environment.
- Inspect Resolve documentation.
- Verify supported integration mechanisms.
- Establish a read-only connection.
- Retrieve timeline resolution.
- Retrieve timeline frame rate.
- Retrieve existing transcription.
- Determine transcription timing semantics.
- Create one native Fusion title.
- Modify its text.
- Modify its position.
- Apply a simple animation.
- Insert at a known timeline frame.
- Verify exact placement.
- Verify duration.
- Verify editability.
- Establish hosting architecture.
- Document blockers.

### Phase 1 — Integration foundation

- Resolve adapter.
- Connection manager.
- Timeline discovery.
- Capability detection.
- Transcription providers.
- Frame-rate calculations.
- Source-to-timeline synchronization.
- Mock adapter.
- Automated tests.

### Phase 2 — Native motion engine

- Fusion title generation.
- Minimal reusable node graphs.
- Animation primitives.
- Typography controls.
- Layout engine.
- Coordinate conversion.
- Directional motion.
- Frame-accurate animation timing.
- Title insertion.
- Native editability tests.

### Phase 3 — Composition editor

- Resolution-aware canvas.
- Direct text positioning.
- Transform handles.
- Numerical controls.
- Snapping.
- Safe areas.
- Alignment.
- Reference frame integration.
- Lightweight previews.

### Phase 4 — Animation editor and transitions

- Entrance, hold, and exit model.
- Motion timeline.
- Timing handles.
- Independent animation directions.
- Animation path visualization.
- Easing controls.
- Transition groups.
- Crossfades.
- Overlapping title track allocation.

### Phase 5 — Intelligent transcript analysis

- Deterministic phrase analysis.
- Relevance scoring.
- Generation modes.
- Generation density.
- Title recommendations.
- Editable generation plans.
- Bulk customization.
- Generation review.

### Phase 6 — Production UI

- Graphite design system.
- Typevelle brand identity.
- Hybrid workspace.
- Transcript sidebar.
- Composition canvas.
- Contextual Inspector.
- Animation browser.
- Preset library.
- Compact companion mode.
- Shared application state.
- Keyboard shortcuts.
- Accessibility.

Build only the minimal development interfaces needed in earlier phases.

### Phase 7 — Expanded motion library

- Advanced typography.
- Word-level animation.
- Character animation.
- Animated numbers.
- Product comparisons.
- Pros and cons.
- Chapter titles.
- Lower thirds.
- Advanced easing.
- Custom keyframe editor.

### Phase 8 — Performance optimization

- Benchmark application.
- Benchmark generated Fusion titles.
- Reduce API overhead.
- Optimize composition graphs.
- Optimize preview rendering.
- Optimize caching.
- Verify memory release.
- Test 4K playback.
- Implement quality profiles.
- Correct regressions.

### Phase 9 — Packaging and distribution

- Local installation.
- Uninstallation.
- Versioned packaging.
- Compatibility documentation.
- Troubleshooting.
- Update strategy.
- macOS code signing.
- Notarization where applicable.
- Third-party license review.
- Product-name and trademark clearance before public commercial distribution.

Do not modify the Resolve application bundle.

Do not require administrator privileges unless genuinely necessary.

---

## 44. Long-term product roadmap

After the MVP is reliable, consider the following features.

### Intelligent subject avoidance

Automatically identify available negative space and suggest text positions that do not obscure the subject.

### Audio-driven animation

Use speech cadence, energy, emphasis, and pauses to improve animation timing.

### Brand profiles

Save creator-specific typography, colors, layouts, transitions, and animation preferences.

### Personalized analysis

Learn from accepted, rejected, and manually edited title suggestions.

### Responsive compositions

Adapt title layouts between horizontal, vertical, square, and custom-resolution timelines.

### Advanced masking

Investigate subject-aware text layering and supported Resolve masking integrations.

### Custom preset marketplace architecture

Enable distribution of original, validated Typevelle preset packs.

### Semantic AI analysis

Offer optional local or user-configured remote models for more context-aware motion graphics suggestions.

### Advanced motion designer

Provide richer keyframe editing, motion paths, easing curves, grouped elements, and reusable multi-element compositions.

Do not prioritize these features until the core title generation workflow is reliable and efficient.

---

## 45. Research references

Creative reference:

https://www.youtube.com/@maciek_sulima/videos

My content:

https://www.youtube.com/@christianjduque

Workflow Integration documentation mirror:

https://wheheohu.github.io/bmd_doc/workflow/WorkflowIntegration

Resolve transcription documentation mirror:

https://wheheohu.github.io/bmd_doc/ResolveAPI/21.1.2/resolve_settings/Transcription

Resolve scripting changelog:

https://github.com/samuelgursky/davinci-resolve-mcp/blob/main/docs/reference/resolve_scripting_changelog_21.1.md

Community API limitations:

https://github.com/samuelgursky/davinci-resolve-mcp/blob/main/docs/reference/api-limitations.md

Resolve scripting reference:

https://wiki.dvresolve.com/developer-docs/scripting-api

Subtitle-to-Text+ implementation reference:

https://github.com/Nolam/Resolve-Subtitles-to-Text-Plus

MLX Whisper:

https://github.com/ml-explore/mlx-examples/tree/main/whisper

Blackmagic Fusion manual:

https://documents.blackmagicdesign.com/UserManuals/FusionManual.pdf

Apple Human Interface Guidelines:

https://developer.apple.com/design/human-interface-guidelines/

Apple SwiftUI documentation:

https://developer.apple.com/documentation/swiftui/

Apple Instruments documentation:

https://developer.apple.com/documentation/xcode/instruments

Verify all references and version-dependent claims.

Prioritize official documentation, locally installed SDKs, and reproducible testing over community assumptions.

Review licensing before incorporating external code.

These references are research starting points rather than a guarantee that every documented capability is available in the installed Resolve environment.

---

## 46. Development operating instructions

Throughout development:

- Inspect existing files before modifying them.
- Preserve unrelated repository changes.
- Maintain clean architecture.
- Use strict typing where practical.
- Write tests alongside implementation.
- Maintain documentation.
- Use focused Git commits.
- Avoid unnecessary dependencies.
- Avoid global installations when isolated environments are available.
- Record architectural decisions.
- Maintain a list of verified and unverified Resolve capabilities.
- Document performance measurements.
- Distinguish prototype behavior from production functionality.
- Never present mocked integration as a successful live integration.

When an API limitation is discovered:

1. Verify the limitation.
2. Research supported alternatives.
3. Test the most promising alternative.
4. Document the trade-off.
5. Implement the most reliable practical solution.

Do not repeatedly ask me to make routine engineering decisions.

Make sensible decisions consistent with this specification.

Contact me when:

- Resolve needs to be opened.
- A test timeline is required.
- A transcribed clip is required.
- Permissions are needed.
- A potentially destructive action requires approval.
- An architectural choice materially changes the product experience.

Maintain ROADMAP.md so future Codex sessions can resume development without losing context.

At each meaningful development milestone, record:

- Completed implementation.
- Tests performed.
- Live Resolve verification.
- Known limitations.
- Performance measurements where applicable.
- Files changed.
- Outstanding tasks.
- Recommended next development step.

Use this master specification as the authoritative product requirements document.

---

## 47. Initial development session

Begin with Phase 0.

Your first actions should be:

1. Inspect the current workspace.
2. Determine whether a Git repository already exists.
3. Inspect the installed Resolve application.
4. Locate the Developer directory.
5. Read locally installed scripting and Workflow Integration documentation.
6. Identify the installed Resolve version and edition.
7. Inspect available MCP integrations.
8. Create the initial Typevelle project documentation.
9. Create AGENTS.md.
10. Create a Resolve capability-probe script.
11. Establish a read-only Resolve connection.
12. Retrieve the active project and timeline.
13. Retrieve timeline resolution and frame rate.
14. Determine whether existing transcription can be read.
15. Identify the most reliable supported Fusion title insertion mechanism.

Then establish a disposable test timeline with my approval.

Implement a technical demonstration that:

- Reads one transcribed phrase.
- Determines its edited timeline position.
- Generates one native Text+ title.
- Places it at a specific timeline frame.
- Assigns a known duration.
- Positions it at an arbitrary screen coordinate.
- Animates it upward during an independently specified entrance range.
- Holds it.
- Fades it out during an independently specified exit range.
- Remains editable inside Resolve.

After that demonstration works, create a second title at a different position and verify an overlapping crossfade.

These are the first two major technical milestones.

Do not spend the initial development session creating a beautiful interface before proving that the integration and motion engine work.

Once the fundamental pipeline is verified, progressively implement the complete application using the finalized Hybrid Graphite design.

The finished product should feel like a lightweight, intelligent version of a professional motion graphics application, specifically designed around DaVinci Resolve and transcript-driven typography.

It should provide creative flexibility without sacrificing precision, performance, or usability.

The application is called Typevelle.

Typography in motion.

**Begin development now.**
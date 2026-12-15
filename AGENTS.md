# Typevelle: rules for coding agents

Read README.md and docs/MANUAL.md before changing behavior. Keep the manual
in step with the app.

- Keep timing and planning pure, typed and independent of the Resolve adapter.
- Use only Resolve's official scripting API. Check project and timeline IDs
  before every write.
- The app writes to a user's project only after they confirm Add to Resolve.
  Never test on a user's real timelines without their approval. Use a
  disposable test project.
- Never infer ownership from track names: use Typevelle's own receipts.
  Stop on mismatches, report partial writes, verify actual placement, and
  never retry uncertain writes or delete automatically.
- Keep media, transcripts and identifiers local and out of logs and Git.
- No network services and no executable content in preset files.
- Keep idle CPU near zero and avoid polling Resolve.
- Run scripts/test.sh before committing.

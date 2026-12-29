# Agent development rules

Work exclusively in this personal project. Never touch another repository or its configuration. No private learner data, company material, secrets, paid services, or automatic publication. Public repository contents must be suitable for public sharing.

## Development loop
1. Read the issue and current branch; agree on acceptance criteria.
2. Add a failing regression or acceptance test before implementing new behavior.
3. Make one scoped change, then run the relevant checks and `bash scripts/verify.sh`.
4. Inspect evidence. On native UI work, run real simulator tests and inspect screenshots/results; Linux checks are not Apple UI verification.
5. Remove only obsolete code and temporary generated files, never user progress; document the outcome and remaining risks. Stop after three failed repairs on the same issue rather than weakening a check.
6. Use a separate branch or worktree per issue. Review the exact green revision before owner-approved merge/release. Do not create deployments or change settings without approval.

Use isolated synthetic tests, deterministic clocks, and injected audio/storage adapters. No production data in test artifacts. Do not log recordings or personal details. Always distinguish actually run tests from planned/skipped checks.

Follow current official adult Goethe B2 format and rubric; create original content and verify each answer key against its text. Mark subjective scoring as unofficial.

Use only standard no-cost GitHub hosted runners, with timeouts and cancellation of superseded runs; stop if costs or approval are required. Do not start additional paid agent tasks.

## Internationalization

The app serves learners globally. German remains the exam language: questions, options, passages and speech are not translated during an exam. Localize UI and post-exam explanations independently using locale keys and String Catalogs; keep stable language-independent IDs and scoring. Start with complete German and English localization, add other reviewed language packs incrementally, and use a documented fallback. Preserve the decisive German evidence in every translation. Never hard-code a Turkish-only or any single learner-language requirement. Test locale switching, missing translations, plural handling, layout expansion and right-to-left layout.

Review [the exam blueprint](docs/exam-blueprint.md) before changing the content schema, timers, scoring or playback rules.

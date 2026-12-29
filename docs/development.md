# Development and release

## Milestones

- [x] Foundation: Swift package, portable tests, CI verification.
- [ ] Internationalization: German and English at launch, extensible locale-keyed UI and explanations; German-only exam content. Add fallback and locale-invariant score tests.
- [ ] Exam domain: validated task formats, scoring, timing, deterministic resume and playback policy.
- [ ] First complete original exam: 5 Lesen parts and 4 Hören parts, 2 Schreiben and 2 Sprechen tasks. Validate keys and verify difficulty and listening scripts against official format.
- [ ] Multiplatform SwiftUI: start/finish, navigation, timer, progress, review; local storage with isolated test state.
- [ ] Audio and speaking: German speech/recording adapters, permissions and interruption handling. Rubric for self-review; AI feedback optional and explicitly approximate.
- [ ] Native E2E: complete a synthetic attempt, restore progress, enforce playback, submit, verify results, and test the recording/permission path; capture .xcresult evidence and screenshots.
- [ ] Release: validate on iPhone and Mac with Xcode, deliver install steps. No App Store publishing.

## Quality gates

Portable checks use Swift Testing with the Swift package. The GitHub Actions `Core checks` job executes the same verification command as local development. For the native milestone, add an actual shared Xcode scheme and simulator UI test target; run `xcodebuild test` on a verified Apple runner, publish short-lived result artifacts, and require green checks for the exact candidate. Native tests are intentionally not a fake check in this initial package.

CI is read-only (no deployment credentials). Any distribution, signing, or merge requires owner approval. A public repo uses standard hosted GitHub runners under the free policy; check current billing constraints before adding other runners. Never commit recordings, history, or keys.

## Official format

Use the adult model and published rubric as reference, not as content to copy. The official durations are Lesen 65 min, Hören about 40 min, Schreiben 75 min, Sprechen pair examination 15 min plus preparation. Use [the exam blueprint](exam-blueprint.md) to implement the domain and test fixtures. Validate any changed rule against the source before coding.
